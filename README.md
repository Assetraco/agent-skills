# Assetra Agent Skills: Graded Card Market Intelligence

Official [Assetra for AI](https://assetra.co/ai) skills, MCP setup guides, and OpenAPI reference for AI agents ([assetra.co/ai](https://assetra.co/ai) · [assetra.co](https://assetra.co)). They teach Claude, ChatGPT, Cursor, Codex and any agent that loads [Agent Skills](https://agentskills.io) how to value graded cards with real market receipts, audit live auctions, verify PSA/BGS/CGC/TAG cert numbers, price slabs across all 10 main categories, scan slab photos, manage an Assetra portfolio, mark cards as sold, and set auction watchlist alerts.

Assetra records completed sales of graded cards (PSA, BGS, CGC, SGC, TAG) and tracks raw (ungraded) cards across eBay, Goldin, Fanatics Collect, Heritage, ALT, SNKRDUNK, Cardova and PokeColor across 10 main categories:

- **Pokémon:** English, Japanese, Chinese, other languages
- **Sports:** Basketball, Baseball, Football, Soccer, Hockey, Racing, Tennis, Golf, Combat Sports, Multi-Sport
- **One Piece:** English, Japanese, Chinese
- **Magic:** Magic: The Gathering, including Universes Beyond (Marvel, Final Fantasy and others)
- **Disney:** Disney cards, Lorcana
- **Marvel:** Marvel trading cards
- **Star Wars:** Star Wars trading cards
- **Riftbound:** Riftbound TCG
- **More TCG:** Yu-Gi-Oh!, Dragon Ball, Weiss Schwarz, Union Arena, Gundam, Digimon, Naruto, Final Fantasy, Other TCG
- **Pop Culture:** SpongeBob, Garbage Pail Kids, DC, VeeFriends, Fortnite, Nintendo, Stranger Things, The Simpsons, Other

Every price comes with the completed sales behind it.

## Skills

| Skill | Use it when someone asks… |
| --- | --- |
| [`trading-card-valuation`](skills/trading-card-valuation/SKILL.md) | What is this graded or raw card worth (Pokémon, Sports, One Piece, Magic, Disney, Marvel, Star Wars, Riftbound, More TCG or Pop Culture)? Recent comps, cert lookups, set checklists, record sales. |
| [`pokemon-card-prices`](skills/pokemon-card-prices/SKILL.md) | How much is my Pokémon card worth? PSA 10 vs PSA 9? 1st Edition vs Unlimited? Japanese prices? Pokémon auctions ending soon? |
| [`one-piece-card-prices`](skills/one-piece-card-prices/SKILL.md) | How much is a One Piece Manga Rare, Leader Alt Art or SP worth? English vs Japanese comps? PSA 10 vs BGS 10 Black Label or CGC Pristine 10? |
| [`slab-auction-hunter`](skills/slab-auction-hunter/SKILL.md) | Find under-comp graded auctions ending soon across 8 venues, compute max hammer bid with buyer's premium, review neutral bidding/integrity notes, and follow lots. |
| [`slab-cert-verify`](skills/slab-cert-verify/SKILL.md) | Verify a PSA, CGC, BGS or TAG cert number, pull the full-size grader slab photo, inspect prior recorded sales of that exact cert, and check matched card comps. |
| [`slab-portfolio-and-alerts`](skills/slab-portfolio-and-alerts/SKILL.md) | Price a photo of a slab or stack of slabs, export custom CSV/tables, add slabs to My Collection, mark cards as sold (asking for cost/sold price & date), watch cards for auctions at any grade, or check live auctions from a photo/cert. |

## Two MCP endpoints

| Endpoint | Auth | What it gives your AI |
| --- | --- | --- |
| **`https://assetra.co/mcp`** | None (free) | **13 read-only public tools** — card search, per-grade comps & evidence, sold comps feed, live auctions/listings (with cert number search, serialized cards, sequential certs and BGS subgrades), house auction events, market pulse, pre-bid lot audits, Instagram Slab Stories, news & releases, fast batch `price_slabs` (up to 25 slabs by label + cached cert), live cert lookup (with grader photo, prior cert sales & exact-grade estimate), set checklists, and public guides/playbooks. |
| **`https://assetra.co/mcp/account`** | OAuth 2.1 (PKCE) | **All 13 public tools + 14 personal account tools (27 total)** — read & filter your collection & watchlist, update cost basis/notes, batch add/watch/follow/mark-sold up to 25 slabs/lots, and poll unseen changes via `get_updates`. |

> **Account OAuth permissions:** Signing in to `/mcp/account` lets your assistant view your collection & watchlist, add slabs, record purchase cost / mark slabs sold, and set watchlist alerts. It **cannot** permanently delete slabs from your collection, read your email/password, or change account settings. Disconnect any time by removing the connector from your AI client.

## Install & connect

### 0. One-line agent setup (Claude Code, Cursor & Codex)

Send this prompt directly in your agent's chat — it reads [`https://assetra.co/llms.txt`](https://assetra.co/llms.txt), configures the MCP server, installs all 6 Agent Skills, and runs a quick verification check (no API key needed):

```text
Set up Assetra: https://assetra.co/llms.txt
```

Want portfolio, sold-item tracking & auction alerts via OAuth? Send:

```text
Set up Assetra with my account: https://assetra.co/llms.txt
```

### 1. Install Agent Skills (any agent)

```bash
npx skills add assetraco/agent-skills
```

### 2. Connect your AI client (Public `/mcp` or Account `/mcp/account`)

#### claude.ai and Claude Desktop

1. Open **Settings → Connectors → Add custom connector**.
2. Enter:
   - **`https://assetra.co/mcp`** for free read-only market data (no login required), **or**
   - **`https://assetra.co/mcp/account`** to connect your personal Assetra account via OAuth (click **Connect**, sign in to Assetra, and click **Allow**).
3. Optional: upload any `SKILL.md` from `skills/` under **Settings → Capabilities → Skills**.

#### Claude Code

Install the skills + public MCP server together as a plugin:

```
/plugin marketplace add assetraco/agent-skills
/plugin install assetra@assetra
```

Or add the MCP server(s) directly from the terminal:

```bash
# Public read-only market data (no account needed)
claude mcp add --transport http assetra https://assetra.co/mcp

# Personal Assetra account (OAuth: portfolio, mark sold & auction alerts)
claude mcp add --transport http assetra-account https://assetra.co/mcp/account
```

After adding `assetra-account`, run `/mcp` in Claude Code to complete the browser OAuth sign-in.

#### ChatGPT

1. In ChatGPT on the web, open **Plugins → + → Add custom MCP server**.
2. Under Connection, enter:
   - **`https://assetra.co/mcp`** with authentication **None** (public market data), **or**
   - **`https://assetra.co/mcp/account`** with authentication **OAuth** (sign in to your Assetra account to enable portfolio & auction alerts).
3. Choose **Create as a plugin**, then use it in your chat: attach a photo of a slab or stack of slabs to test it immediately.

#### Cursor

Add to `.cursor/mcp.json` (project) or `~/.cursor/mcp.json` (global), then complete the OAuth sign-in prompt if using `assetra-account`:

```json
{
  "mcpServers": {
    "assetra": {
      "url": "https://assetra.co/mcp"
    },
    "assetra-account": {
      "url": "https://assetra.co/mcp/account"
    }
  }
}
```

#### Codex

```bash
# Public read-only market data
codex mcp add assetra --url https://assetra.co/mcp

# Personal Assetra account (OAuth)
codex mcp add assetra-account --url https://assetra.co/mcp/account
```

Or in `~/.codex/config.toml`:

```toml
[mcp_servers.assetra]
url = "https://assetra.co/mcp"

[mcp_servers.assetra_account]
url = "https://assetra.co/mcp/account"
```

Skills: copy the folders in `skills/` to `~/.codex/skills/`.

## MCP tools

### Public tools (`https://assetra.co/mcp` and `/mcp/account`)

| Tool | What it returns |
| --- | --- |
| `search_cards` | Card ids for a name, nickname, set, number or year, with each printing's recorded-sales count |
| `get_card` | A card's value at every grade + reference image URL, or one grade's estimate with the exact sales behind it, population, weekly history, multi-card lots and live listings |
| `search_sales` | Sold comps across the catalogue, by grade, set, year, game, marketplace, format, value range, date window, `serialized` (numbered cards), BGS `subgrades`, or sort (`date_price`, `price_desc`, `price_asc`, `newest`) |
| `search_live_listings` | Open auctions and fixed-price listings, sorted by `ending_soon`, `price_high`, `price_low`, `delta_low`, `most_bids`, or `newest` with value, pop, closing-window and tag filters. `cert` finds listings by full or partial cert number, `serialized` keeps numbered cards, `sequential_certs` keeps multi-card lots with consecutive certs, `subgrades` finds BGS slabs by exact subgrades (`"10"` = quad 10) |
| `get_auction_events` | Closing and recently ended major house auctions (Goldin, Fanatics Collect, ALT, Heritage, Cardova), or one event in detail |
| `get_market_pulse` | Cross-house snapshot: bid wars, lots ending soon, deals below comps, low-pop lots, top 30-day sales and set movers |
| `get_lot_audit` | One lot's pre-bid audit: all-in cost, fair value bands, max hammer for a budget, cert record, other listings with sequential certs, and neutral flags |
| `get_slab_stories` | Private-market asks from Instagram Stories (asking prices, not completed sales) |
| `get_news_and_releases` | Documented card highlights, market insights and upcoming set releases |
| `price_slabs` | Fast batch pricing for 1–25 slabs in one call using label text + optional cert (cache/DB only, never blocks on slow live grader scrapes) |
| `lookup_cert` | Live PSA, CGC, BGS or TAG cert lookup: grader slab photo URL, prior recorded sales of that exact cert, matched Assetra card, and exact-grade estimate inline |
| `get_set` | A set's numbered checklist, or the set directory sorted by `market_cap`, `latest_sale`, `cards`, `clusters`, `population`, `name`, or `year` (plus `view: "specs"`) |
| `read_page` | Guides, AI playbooks (`/ai/...`), record sales, lot pages and methodology as Markdown |

### Personal account tools (`https://assetra.co/mcp/account` · OAuth)

| Tool | What it does |
| --- | --- |
| `get_my_collection` | Read your owned or sold slabs with all 8 sorts (`value`, `value_low`, `gain`, `gain_low`, `cost`, `cost_low`, `change`, `latest`) and grader, grade, year, cost, unpriced & visibility filters |
| `get_my_watchlist` | Read your followed auction lots (live or ended, sorted by `ending_soon`, `bid_high`, or `newest`) and watched cards with grader, grade, year & query filters |
| `get_updates` | What's new since you last looked (or since a time): new sales and auctions on cards you own or watch, followed lots closing, portfolio moves; returns a cursor for scheduled checks |
| `add_slab_to_collection` | Add a slab by cert number with optional `cost_usd`, `purchase_date` (`YYYY-MM-DD`) and `notes` (`watch: true` also watches the card) and get its exact-grade estimate & latest sale inline |
| `add_slabs_to_collection` | The same for a stack: up to 25 slabs in one call |
| `update_slab` | Update `cost_usd`, `purchase_date`, `purchase_source`, `notes`, `sale_state`, `asking_price_usd`, or public visibility on an existing slab |
| `mark_slab_sold` / `mark_slabs_sold` | Mark one owned slab or a batch of up to 25 slabs as sold with `sold_price_usd`, `sold_at` and optional `cost_usd`, venue and notes (agents confirm price & date with you first) |
| `watch_card` / `watch_cards` | Watch one card or up to 25 cards at once (with optional per-item `grades` overrides) for new auctions and sales, without adding them to your collection |
| `follow_auction` / `follow_auctions` | Follow one auction lot or a batch of up to 25 lots for new-bid alerts (push and Discord) and closing reminders |
| `unwatch_card` / `unfollow_auction` | Stop alerts for a card or a lot |

Alerts are sent by Assetra (push, email or Discord, per your notification settings), not by the chat app.

## AI + Collector Workflow Playbooks

Concrete prompt → MCP tool call → real Assetra output playbooks (each available as HTML and Markdown `.md`):

- [Price a Graded Slab Collection or Trade Lot with AI](https://assetra.co/ai/price-a-graded-collection) ([`.md`](https://assetra.co/ai/price-a-graded-collection.md))
- [Pre-Bid Auction Audit Playbook: Comps, Buyer's Premium, Cert Photos & Flags](https://assetra.co/ai/pre-bid-auction-audit) ([`.md`](https://assetra.co/ai/pre-bid-auction-audit.md))
- [PSA 9 vs PSA 10 & Crossover ROI Playbook with AI](https://assetra.co/ai/psa-9-vs-psa-10-crossover-roi) ([`.md`](https://assetra.co/ai/psa-9-vs-psa-10-crossover-roi.md))
- [Automated Portfolio & Auction Digests with AI (`get_updates` & `follow_auction`)](https://assetra.co/ai/automated-portfolio-and-auction-digests) ([`.md`](https://assetra.co/ai/automated-portfolio-and-auction-digests.md))
- [PSA, BGS & CGC Cert Lookup + Sale History with Claude, ChatGPT or HTTPS](https://assetra.co/ai/cert-lookup-and-sale-history-with-ai) ([`.md`](https://assetra.co/ai/cert-lookup-and-sale-history-with-ai.md))

Full interactive setup hub: [`https://assetra.co/ai`](https://assetra.co/ai)

## Without MCP

Everything public is also plain HTTPS GET, Markdown by default or JSON with `output=json` (or `Accept: application/json`):

- `https://assetra.co/.well-known/search?type=cards&q=moonbreon` (card name to ids), `type=sets`, `type=comps`, `type=live`
- `https://assetra.co/.well-known/cert-lookup?cert=63571961&grader=PSA` (grader record, slab photo, prior cert sales & matched card)
- [`https://assetra.co/openapi.json`](https://assetra.co/openapi.json) (read-only OpenAPI 3.1 spec for ChatGPT Custom GPT Actions & REST clients)

Start at [`https://assetra.co/llms.txt`](https://assetra.co/llms.txt) or [`https://assetra.co/search.md`](https://assetra.co/search.md). Skill discovery index: [`https://assetra.co/.well-known/agent-skills/index.json`](https://assetra.co/.well-known/agent-skills/index.json).

## Notes

- All prices are USD. Live auction prices change by the minute.
- Grades are separate price tiers: a PSA 9 sale is never a PSA 10 price, and BGS 10 Black Label and CGC 10 Pristine sit above a plain 10.
- Please cite the card's assetra.co URL and the date read.
- Fair use: tool calls are rate limited per client address (signed-in `/mcp/account` raises cert lookups to 30/min for slab stacks).

The skills' source of truth is assetra.co. `scripts/sync.sh` copies every published skill here and checks each against its published digest.

Skills licensed [MIT](LICENSE). Market data © Assetra.
