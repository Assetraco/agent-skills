---
name: slab-portfolio-and-alerts
description: "Scan slab photos or stacks of graded cards, export custom market tables, check live auctions from a photo or cert number, add slabs to an Assetra portfolio, mark slabs as sold with cost/date, and set auction watchlist alerts using Assetra's MCP server (/mcp and /mcp/account). Use when the user shares a photo of graded slabs, asks to value a stack or trade lot, wants to add slabs to their collection, mark cards as sold, or get notified when cards hit auction."
license: MIT
compatibility: Needs network access to assetra.co. Works best with the Assetra MCP server; plain HTTPS GET works too.
metadata:
  author: assetra
  homepage: https://assetra.co
  mcp: https://assetra.co/mcp
  version: "1.3.0"
---

# Slab photos, portfolio management & auction alerts

Turn photos of graded slabs (PSA, BGS, CGC, SGC, TAG) or cert numbers into exact-grade Assetra valuations, live auction checks, portfolio entries, sold-item logs and watchlist alerts. Public valuation works at `https://assetra.co/mcp`; collection and watchlist actions work when connected to `https://assetra.co/mcp/account`.

## Workflows

### 1. Slab or stack photo -> custom dataset & valuation
1. Read each slab's **exact label text** (year, card name, set, card number, variety/edition, language), **grader**, **grade**, and **cert number** from the photo. If any cert digit is blurry and the user wants to add/verify by cert, ask them to confirm those digits.
2. For a stack of **2 to 25 slabs**, call `price_slabs` **once** with every slab's `label`, `grader`, `grade`, optional `cert`, and optional `trade_pct` (e.g. 80 or 85). `price_slabs` checks Assetra's instant cert cache & sales DB first, falls back to label matching without blocking on slow live BGS/CGC scrapes, and returns exact-grade estimates, latest sales, populations and totals in one fast call.
3. Call `lookup_cert` only for individual slabs that `price_slabs` flagged as unmatched/ambiguous, or when the user specifically wants the official grader slab photo URL or prior cert-number sale history (`lookup_cert` now also returns the exact-grade estimate inline).
4. Format the output however the user asked (Markdown table, CSV, JSON, trade-lot sheet at 80%/85%, or full per-card dossier).
5. **Proactive follow-up:** If account tools are connected, offer to add the looked-up slabs to their Assetra portfolio (`add_slabs_to_collection`) or watch them for auctions (`watch_cards`). If on public `/mcp`, mention they can connect `https://assetra.co/mcp/account` to save slabs directly.

### 2. Add slabs to portfolio (from photo or certs)
- Call `add_slab_to_collection` for each confirmed cert number, passing `cost_usd`, `purchase_date` (YYYY-MM-DD) and `notes` whenever the user gave them.
- If they didn't mention purchase cost or date, add the slabs immediately (don't block) and offer to record their cost basis later if they want P&L tracked.
- A TAG cert (one letter and 7 digits, letter included) can be added too. TAG sales are fewer, so it may have no value yet; say so when it does not.

### 3. Mark slabs as sold
- When the user shares a photo or cert(s) and says *"I sold these, mark them as sold"*:
  1. Check what details they already gave. If **sold price**, **date sold**, or **original cost price** (when missing from their collection) weren't provided, **ask for those details first** — never invent numbers or dates.
  2. Call `mark_slab_sold` with `cert`, `sold_price_usd`, `sold_at`, and optional `cost_usd` / `sold_source`. If a slab isn't in their collection yet, offer to add it first via `add_slab_to_collection` and then mark it sold.

### 4. Watch cards for auctions ("let me know when any of these are on auction", "tell me about new comps or auctions for these")
Watching is not adding: don't put the slabs in their collection unless they ask for that. Use `watch_cards` for a stack.
1. Resolve each slab/photo via `lookup_cert` (or `search_cards` from the label).
2. Unless the user specified a grade, call `watch_card` **without** `grades` so Assetra watches **any grade** by default (`notify_listings: true`, `notify_comps: true`).
3. Confirm each watched card and **explicitly tell the user** you set the watch for **any grade** — and that they can reply with a specific grade (e.g. *"only PSA 10"*) to narrow it immediately (calling `watch_card` again updates the same watch in place).
4. Tell them how alerts will arrive. The tool result names the channels that are on (push, email, Discord), or warns that none is. Alerts come from Assetra, not this chat; if they want updates here too and the app supports scheduled tasks, offer a scheduled `get_updates` check (pass the last `checked_at` as `since`). To stop alerts later: `unwatch_card` / `unfollow_auction`.

### 5. Search live auctions from a photo or cert number
1. To see whether that exact slab is for sale, call `search_live_listings` with `cert` set to its number.
2. For other copies, call `lookup_cert` with the cert number, then `get_card` with `card: id` and `view: "live"` to see every open auction and Buy It Now listing for that exact card printing across all 8 tracked venues (filter to auctions when asked).
3. If the cert isn't matched or the user only showed label text, call `search_cards` then `get_card(view: "live")`, or call `search_live_listings(format: "auction")` with the card keywords. Always report current bid, all-in price with buyer's premium, end time (UTC), venue, and any neutral bidding/integrity notes.

## Connect

**Preferred: the Assetra MCP server**
- **Public read-only:** `https://assetra.co/mcp` (Streamable HTTP, free, no account or API key).
- **Signed-in personal account (OAuth 2.1):** `https://assetra.co/mcp/account` — includes every public tool plus your collection, sold-item tracking and auction watchlist alerts.

### How to connect your Assetra account (`/mcp/account`)

If the user wants to save slabs, mark cards sold, or set auction alerts and account tools are not connected yet, walk them through connecting `https://assetra.co/mcp/account`:

- **claude.ai / Claude Desktop:** Settings -> Connectors -> **Add custom connector** -> URL `https://assetra.co/mcp/account` -> click **Connect** and approve sign-in on Assetra.
- **Claude Code:** `claude mcp add --transport http assetra-account https://assetra.co/mcp/account` (then run `/mcp` to complete OAuth sign-in).
- **ChatGPT (web):** Plugins -> **+** -> **Add custom MCP server** -> URL `https://assetra.co/mcp/account` under Connection -> choose **OAuth** -> **Create as a plugin** and sign in to Assetra.
- **Cursor:** add `"assetra-account": { "url": "https://assetra.co/mcp/account" }` to `.cursor/mcp.json` (or `~/.cursor/mcp.json`) and complete the OAuth sign-in prompt.
- **Codex:** `codex mcp add assetra-account --url https://assetra.co/mcp/account` (or add `[mcp_servers.assetra_account]` with `url = "https://assetra.co/mcp/account"` in `~/.codex/config.toml`).

Permissions: OAuth grants collection/watchlist read, adding slabs by cert, recording cost/sold details and managing watchlist alerts. It **never** allows permanently deleting slabs or changing account settings. Full visual guide: https://assetra.co/ai#mcp

| Tool | Scope | Use it for |
| --- | --- | --- |
| `search_cards` | Public | Find a card's id from a name, nickname, set, number or year. Shows each printing's recorded-sales count. |
| `get_card` | Public | One card: values for every grade, reference image URL, or with `grader` + `grade` the tier's estimated value, exact sales behind it, population and full sales history. `view`: `history`, `live`, `lots`, `evidence`. |
| `search_sales` | Public | Sold comps across many cards, sorted by `date_price` (default), `price_desc` (highest), `price_asc` or `newest`, filtered by keywords, grader, grade, `set_key`, year, brand, marketplace, format, language, `serialized`, BGS `subgrades`, price range or date window. |
| `search_live_listings` | Public | Open auctions (`format: auction`) and fixed-price listings (`buy_now`), sorted by `ending_soon`, `price_high` (highest bid/price), `delta_low` (best value under comps), `most_bids`, `price_low` or `newest`, plus `ends_within_hours`, `deal`, `min_value`/`max_value`, `pop_max`, `autograph`, `mba`, `serialized` (numbered cards), `subgrades` (BGS; `"10"` = quad 10, or `"centering:10,corners:9.5"`), `cert` (full or partial cert number) and `sequential_certs` (multi-card lots with consecutive certs). |
| `price_slabs` | Public | Fast batch pricing for 1–25 slabs in one call using label text + optional cert (cache/DB only, never blocks on slow live grader scrapes). Returns exact-grade estimates, latest sales, pop & trade totals. |
| `lookup_cert` | Public | Live PSA/CGC/BGS/TAG cert lookup: grader record & full-size slab photo URL, prior recorded sales of that exact cert, matched Assetra card & exact-grade estimate inline. TAG adds TAG's own population. |
| `get_set` | Public | A set's numbered checklist (`set_key`), or the set directory with each set's key. |
| `read_page` | Public | Any public page: guides, AI playbooks (`/ai/...`), insights, record sales, lot pages, `/methodology`. |
| `get_my_collection` | Account | Read owned or sold slabs, total value, cost/gain and weekly move, with full sorts (`value`, `value_low`, `gain`, `gain_low`, `cost`, `cost_low`, `change`, `latest`) and filters (`grader`, `grade_min`/`grade_max`, `year_min`/`year_max`, `cost_not_set`, `unpriced_only`). |
| `get_my_watchlist` | Account | Read followed auction lots (`ending_soon`, `bid_high`, `newest`; live or ended) and watched cards, with keyword, grader, grade and year filters. |
| `add_slab_to_collection` | Account | Add a slab by cert number (with optional `cost_usd`, `purchase_date`, `notes`) and return its exact-grade estimate inline. |
| `update_slab` | Account | Update `cost_usd`, `purchase_date`, `purchase_source`, `notes`, `sale_state`, `asking_price_usd` or visibility on a slab already in My Collection. |
| `mark_slab_sold` / `mark_slabs_sold` | Account | Mark one or up to 25 owned slabs as sold with `sold_price_usd`, `sold_at`, and optional `cost_usd` / `sold_source` (confirm prices & dates first). |
| `watch_card` / `watch_cards` | Account | Watch one or up to 25 cards (by card id/URL, or a PSA/CGC/BGS cert) with per-card or shared `grades` (omit for all grades). `add_slabs_to_collection` adds up to 25 slabs in one call. |
| `follow_auction` / `follow_auctions` | Account | Follow one or up to 25 live auction lots for new-bid alerts (push and Discord) and closing reminders. |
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

Card slugs end in the card id, so `https://assetra.co/comps/87255.md` redirects to the canonical slug. Full reference: https://assetra.co/search.md · OpenAPI 3.1 spec: https://assetra.co/openapi.json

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
