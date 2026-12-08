---
name: slab-portfolio-and-alerts
description: "Scan slab photos or stacks of graded cards, export custom market tables, check live auctions from a photo or cert number, add slabs to an Assetra portfolio, mark slabs as sold with cost/date, and set auction watchlist alerts using Assetra's MCP server (/mcp and /mcp/account). Use when the user shares a photo of graded slabs, asks to value a stack or trade lot, wants to add slabs to their collection, mark cards as sold, or get notified when cards hit auction."
license: MIT
compatibility: Needs network access to assetra.co. Works best with the Assetra MCP server; plain HTTPS GET works too.
metadata:
  author: assetra
  homepage: https://assetra.co
  mcp: https://assetra.co/mcp
  version: "1.1.0"
---

# Slab photos, portfolio management & auction alerts

Turn photos of graded slabs (PSA, BGS, CGC) or cert numbers into exact-grade Assetra valuations, live auction checks, portfolio entries, sold-item logs and watchlist alerts. Public valuation works at `https://assetra.co/mcp`; collection and watchlist actions work when connected to `https://assetra.co/mcp/account`.

## Workflows

### 1. Slab or stack photo -> custom dataset & valuation
1. Read each slab's **grader**, **cert number**, **grade**, and **label text** from the photo. If any cert digit is blurry or glare-obscured, ask the user to confirm those digits before looking up or adding.
2. Call `lookup_cert` for each slab to get the grader record, full-size slab photo URL, prior recorded sales of that exact cert, and matched Assetra `card` id. If a cert isn't matched yet, fall back to `search_cards` using the label text (year, name, set, number, variety, language).
3. Call `get_card` (with `grader` and `grade`, or overview for the full price-by-grade table) to retrieve estimates, last sold prices/dates, population, reference image URL and live listings.
4. Format the output however the user asked (Markdown table, CSV, JSON, trade-lot sheet at 80%/85%, or full per-card dossier).
5. **Proactive follow-up:** If account tools are connected, offer to add the looked-up slabs to their Assetra portfolio (or watch them for auctions). If on public `/mcp`, mention they can connect `https://assetra.co/mcp/account` to save slabs directly.

### 2. Add slabs to portfolio (from photo or certs)
- Call `add_slab_to_collection` for a single slab or `add_slabs_to_collection` for a stack (up to 25 slabs in one call), passing `cost_usd`, `purchase_date` (YYYY-MM-DD) and `notes` whenever the user gave them.
- If the user also wants alerts for new comps or auctions on the slabs they are adding, pass `watch: true` (and optional `watch_grades`, e.g. `["PSA 10"]`; omit for any grade).
- If they didn't mention purchase cost or date, add the slabs immediately (don't block) and offer to record their cost basis later if they want P&L tracked.

### 3. Mark slabs as sold
- When the user shares a photo or cert(s) and says *"I sold these, mark them as sold"*:
  1. Check what details they already gave. If **sold price**, **date sold**, or **original cost price** (when missing from their collection) weren't provided, **ask for those details first** — never invent numbers or dates.
  2. Call `mark_slab_sold` with `cert`, `sold_price_usd`, `sold_at`, and optional `cost_usd` / `sold_source`. If a slab isn't in their collection yet, offer to add it first via `add_slab_to_collection` and then mark it sold.

### 4. Watch cards for auctions ("let me know when any of these are on auction", "tell me about new comps or auctions for these")
Watching is not adding: don't put the slabs in their collection unless they ask for that. Use `watch_cards` for a stack (up to 25 cards in one call).
1. Resolve each slab/photo via `lookup_cert` (or `search_cards` from the label).
2. Unless the user specified a grade, call `watch_card` / `watch_cards` **without** `grades` so Assetra watches **any grade** by default (`notify_listings: true`, `notify_comps: true`).
3. Confirm each watched card and **explicitly tell the user** you set the watch for **any grade** — and that they can reply with a specific grade (e.g. *"only PSA 10"*) to narrow it immediately (calling `watch_card` again updates the same watch in place).
4. Tell them how alerts will arrive. The tool result names the channels that are on (push, email, Discord), or warns that none is. Alerts come from Assetra, not this chat; if they want updates here too and the app supports scheduled tasks, offer a scheduled `get_updates` check (pass the last `checked_at` as `since`). To stop alerts later: `unwatch_card` / `unfollow_auction`.

### 5. Search live auctions from a photo or cert number
1. Call `lookup_cert` with the cert number from the photo or message.
2. Call `get_card` with `card: id` and `view: "live"` to see every open auction and Buy It Now listing for that exact card printing across all 8 tracked venues (filter to auctions when asked).
3. If the cert isn't matched or the user only showed label text, call `search_cards` then `get_card(view: "live")`, or call `search_live_listings(format: "auction")` with the card keywords. Always report current bid, all-in price with buyer's premium, end time (UTC), venue, and any neutral bidding/integrity notes.

### 6. Follow a live auction lot & check what's new (`follow_auction`, `get_updates`)
- To track a specific live auction lot, call `follow_auction` with its Assetra lot id or `assetra.co/listings/...` URL. Assetra sends closing reminders (by default 24h, 3h and 15m before close) with the current bid via the user's enabled channels. Be clear that Assetra does not send a push notification on every individual bid.
- To check fresh bids, new comps, new auctions on owned/watched cards, or weekly portfolio moves since the user last looked, call `get_updates`. For scheduled checks, store the returned `checked_at` timestamp and pass it as `since` on the next run (and set `mark_seen: true` only when the user wants their unseen count cleared on assetra.co).

## Connect

**Preferred: the Assetra MCP server**
- **Public read-only:** `https://assetra.co/mcp` (Streamable HTTP, free, no account or API key).
- **Signed-in personal account (OAuth 2.1):** `https://assetra.co/mcp/account` — includes every public tool plus your collection, sold-item tracking and auction watchlist alerts.

### How to connect your Assetra account (`/mcp/account`)

If the user wants to save slabs, mark cards sold, or set auction alerts and account tools are not connected yet, walk them through connecting `https://assetra.co/mcp/account`:

- **claude.ai / Claude Desktop:** Settings -> Connectors -> **Add custom connector** -> URL `https://assetra.co/mcp/account` -> click **Connect** and approve sign-in on Assetra.
- **Claude Code:** `claude mcp add --transport http assetra-account https://assetra.co/mcp/account` (then run `/mcp` to complete OAuth sign-in).
- **ChatGPT:** Settings -> Apps & Connectors -> **Add custom connector** -> URL `https://assetra.co/mcp/account` -> choose **OAuth** authentication and sign in to Assetra.
- **Cursor:** add `"assetra-account": { "url": "https://assetra.co/mcp/account" }` to `.cursor/mcp.json` (or `~/.cursor/mcp.json`) and complete the OAuth sign-in prompt.
- **Codex:** `codex mcp add assetra-account --url https://assetra.co/mcp/account` (or add `[mcp_servers.assetra_account]` with `url = "https://assetra.co/mcp/account"` in `~/.codex/config.toml`).

Permissions: OAuth grants collection/watchlist read, adding slabs by cert, recording cost/sold details and managing watchlist alerts. It **never** allows permanently deleting slabs or changing account settings. Full visual guide: https://assetra.co/ai#mcp

| Tool | Scope | Use it for |
| --- | --- | --- |
| `search_cards` | Public | Find a card's id from a name, nickname, set, number or year. Shows each printing's recorded-sales count. |
| `get_card` | Public | One card: values for every grade, reference image URL, or with `grader` + `grade` the tier's estimated value, exact sales behind it, population and full sales history. `view`: `history`, `live`, `lots`, `evidence`. |
| `search_sales` | Public | Sold comps across many cards, filtered by keywords, grader, grade, `set_key`, year, brand, marketplace. |
| `search_live_listings` | Public | Open auctions (`format: auction`, soonest ending first) and fixed-price listings (`buy_now`). |
| `lookup_cert` | Public | A PSA/CGC/BGS cert number: grader record, full-size slab photo URL, prior recorded sales of that exact cert, and matched Assetra card. |
| `get_set` | Public | A set's numbered checklist (`set_key`), or the set directory with each set's key. |
| `read_page` | Public | Any public page: guides, AI playbooks (`/ai/...`), insights, record sales, lot pages, `/methodology`. |
| `get_my_collection` | Account | Read the user's owned or sold slabs, total value, cost/gain and weekly market move. |
| `get_my_watchlist` | Account | Read followed auction lots and watched cards with their grade scopes. |
| `add_slab_to_collection` | Account | Add a slab by cert number (with optional `cost_usd`, `purchase_date`, `notes`). |
| `mark_slab_sold` | Account | Mark an owned slab as sold with `sold_price_usd`, `sold_at`, and optional `cost_usd` / `sold_source`. |
| `watch_card` | Account | Watch a card (by card id/URL or cert) for auction & sale alerts. Omit `grades` to watch all grades; pass `grades` to narrow. |
| `watch_cards` / `add_slabs_to_collection` | Account | The same for up to 25 items in one call (a photographed stack). `add_slab(s)_to_collection` also takes `watch: true`. |
| `follow_auction` | Account | Follow one auction lot (the heart on a lot page): it shows in their watchlist on assetra.co, with reminders and the current bid before it closes. |
| `unwatch_card` / `unfollow_auction` | Account | Stop alerts for a card or a lot when the user asks. |
| `get_updates` | Account | What's new since a time or since they last looked: new sales and auctions on owned and watched cards, followed lots closing, portfolio moves. Returns `checked_at` to pass as `since` next time. |

**Which section answers what.** Assetra's navigation has four sections; use the same names when you point a user to one:

| Section | Page | Answers | Tool |
| --- | --- | --- | --- |
| Live Listings | https://assetra.co/live | What can I buy now, at auction or at a fixed price? | `search_live_listings` |
| Comps | https://assetra.co/comps | What has this card sold for, in this grade? | `search_sales` (one exact card: `get_card`) |
| Market Data | https://assetra.co/market-report | How is the market performing, and what moved? | `read_page("/market-report")` |
| News & Insights | https://assetra.co/insights | What is happening in the hobby, and why does it matter? | `read_page("/insights")` |

**Fallback: HTTPS GET.** Markdown by default; add `output=json` (or send `Accept: application/json`) to the search, card, set and cert endpoints for structured JSON with the same fields and links (use `/.well-known/` paths rather than `/api/`).

```
GET https://assetra.co/.well-known/search?type=cards&q=Moonbreon         # card name -> ids and canonical URLs
GET https://assetra.co/.well-known/search?type=comps&q=Charizard&grader=PSA&grade=10
GET https://assetra.co/.well-known/search?type=live&q=Umbreon&format=auction
GET https://assetra.co/.well-known/search?type=sets&q=Evolving%20Skies   # set name -> set_key
GET https://assetra.co/.well-known/cert-lookup?cert=63571961&grader=PSA  # grader record, photo, cert sales & card
GET https://assetra.co/comps/{slug}.md                          # card overview, every grade
GET https://assetra.co/comps/{slug}.md?grader=PSA&grade=10      # one tier: estimate, inputs, ledger
GET https://assetra.co/comps/{slug}.md?view=live                # open listings for the card
GET https://assetra.co/sets/{set-key}.md                        # numbered checklist
```

Card slugs end in the card id, so `https://assetra.co/comps/87255.md` redirects to the canonical slug. Full reference: https://assetra.co/search.md

## Workflow playbooks

- [Price a Graded Slab Collection or Trade Lot with AI](https://assetra.co/ai/price-a-graded-collection.md) — Pricing a graded slab collection or trade lot
- [Pre-Bid Auction Audit Playbook: Comps, Buyer's Premium, Cert Photos & Flags](https://assetra.co/ai/pre-bid-auction-audit.md) — Pre-bid auction audit (comps, BP, certs & flags)
- [PSA 9 vs PSA 10 & Crossover ROI Playbook with AI](https://assetra.co/ai/psa-9-vs-psa-10-crossover-roi.md) — PSA 9 vs PSA 10 & crossover ROI math
- [Automated Portfolio & Auction Digests with AI (get_updates & follow_auction)](https://assetra.co/ai/automated-portfolio-and-auction-digests.md) — Automated portfolio & auction digests (get_updates)
- [PSA, BGS & CGC Cert Lookup + Sale History with Claude, ChatGPT or HTTPS](https://assetra.co/ai/cert-lookup-and-sale-history-with-ai.md) — PSA/BGS/CGC cert lookup & prior sale history

## Rules

- **Never quote one grade's price for another.** A PSA 9 sale is not a PSA 10 price. **BGS 10 Black Label** and **CGC 10 Pristine** are separate premium tiers above a plain 10 (pass `grade: "10 Black Label"` or `"10 Pristine"`). BGS "Pristine 10" is an ordinary BGS 10, not Black Label.
- **Keep sold and unsold apart.** Completed sales are comps. Current bids and fixed-price asks are not, and pending (unsettled) sales are labelled as such.
- **Say when data is thin.** Few sales at a grade means a less certain value; report the sale count.
- **Integrity flags are neutral.** If a sale is excluded or flagged, say what that means ("not counted in the estimate") and never call it fake or shill bidding.
- **Live prices move.** Auction bids change by the minute: give the time you read them.
- **Errors:** a `503` or "temporarily unavailable" result means retry once after about 30 seconds. "Not found" means a wrong id, set key or page.

## Answer format

Lead with the number, then the evidence:

> **1999 Pokémon Base Set Charizard #4, 1st Edition, PSA 10: about $1.04M** (Assetra estimate from 43 sales). Latest sale $1,098,000 on 2026-11-20 at ALT. PSA 10 population: 123. Source: Assetra, https://assetra.co/comps/1999-charizard-pokemon-game-no-4-1st-edition-87255, read 2026-12-07.

- Name the exact printing, grader and grade.
- Cite the canonical card URL (without `.md`) and the date you read it.
- Offer a relevant next step only when it fits: open auctions for that printing, the price at the next grade down, a cert check, or tracking the card on https://assetra.co/watchlist.

More: https://assetra.co/llms.txt · https://assetra.co/methodology · https://github.com/assetraco/agent-skills
