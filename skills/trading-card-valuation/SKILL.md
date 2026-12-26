---
name: trading-card-valuation
description: "Value graded collectible cards with Assetra, covering sold comps, per-grade estimated values with the sales behind them, live auctions and listings, PSA/CGC/BGS/TAG cert lookups, population reports and set checklists across 10 main categories: Pokémon, Sports (Basketball, Baseball, Football, Soccer, Hockey, Racing, Tennis, Golf, Combat Sports, Multi-Sport), One Piece, Magic, Disney (Disney cards and Lorcana), Marvel, Star Wars, Riftbound, More TCG (Yu-Gi-Oh!, Dragon Ball, Weiss Schwarz, Union Arena, Gundam, Digimon, Naruto, Final Fantasy and more), and Pop Culture (SpongeBob, Garbage Pail Kids, DC, VeeFriends, Fortnite, Nintendo and more). Use when the user asks what a graded card or slab is worth, for recent sales or comps, PSA 10 vs PSA 9 prices, auctions ending soon, a cert number, a set checklist or record sales."
license: MIT
compatibility: Needs network access to assetra.co. Works best with the Assetra MCP server; plain HTTPS GET works too.
metadata:
  author: assetra
  homepage: https://assetra.co
  mcp: https://assetra.co/mcp
  version: "1.6.2"
---

# Collectible card valuation

Assetra records completed sales of graded cards (PSA, BGS, CGC, SGC, TAG) and tracks raw (ungraded) cards alongside open auctions and fixed-price listings from eBay, Goldin, Fanatics Collect, Heritage, ALT and other venues across 10 main categories: Pokémon (English, Japanese, Chinese and other languages), Sports (Basketball, Baseball, Football, Soccer, Hockey, Racing, Tennis, Golf, Combat Sports, Multi-Sport), One Piece (English, Japanese, Chinese), Magic (including Universes Beyond), Disney (Disney cards and Lorcana), Marvel, Star Wars, Riftbound, More TCG (Yu-Gi-Oh!, Dragon Ball, Weiss Schwarz, Union Arena, Gundam, Digimon, Naruto, Final Fantasy and more), and Pop Culture (SpongeBob, Garbage Pail Kids, DC, VeeFriends, Fortnite, Nintendo and more). Every price is in USD and comes with the sales behind it and links to the original listings. No account or API key is needed.

Use it for questions such as:

- "What is this PSA 10 worth?" / "Recent sales of Luffy OP05-119 in PSA 10"
- "PSA 9 vs PSA 10 price gap" / "What does a BGS 10 Black Label add?"
- "Which auctions for this card end today?"
- "Look up PSA cert 63571961"
- "What's in this set?" / "Most expensive cards ever sold"

## Workflow: search, narrow, verify

1. **Find the exact printing.** `search_cards` (or a `type=cards` search). Printings are separate cards: editions, languages, parallels and variants all have different ids and very different prices. Match set, year, number, variety and language to what the user means. When unsure, the printing with far more recorded sales is usually the one people mean, but say which one you chose.
2. **Read the exact grade.** `get_card` with the id plus `grader` and `grade`. Quote the estimated value, how many sales it uses, the latest sale (price, date, venue) and the population.
3. **Verify before quoting.** Prefer the estimate and dated completed sales over a single outlier. If the user asked about buying, add open listings (`search_live_listings` or `view: live`).
4. **Slab in hand?** `lookup_cert` with the cert number gives the grader's record and the matching card, then go to step 2.

Categories & games: pass `brand` on `search_sales` and `search_live_listings` with `pokemon`, `sports` (all sports) or individual sport keys (`basketball`, `baseball`, `football`, `soccer`, `hockey`, `racing`, `tennis`, `golf`, `boxing-wrestling-mma`), `one-piece`, `magic-the-gathering`, `disney-lorcana`, `yu-gi-oh`, `dragon-ball`, `weiss-schwarz`, `union-arena`, `gundam`, `riftbound`, `digimon`, `naruto`, `star-wars`, `disney` (Disney cards and Lorcana), `marvel`, `more-tcg`, or `pop-culture` (SpongeBob, Garbage Pail Kids, DC, VeeFriends, Fortnite, Nintendo). Franchise price guides: `/prices/{brand}` (`pokemon`, `one-piece`, `magic-the-gathering`, `yu-gi-oh`), record sales at `/prices/{brand}/most-expensive`.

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
