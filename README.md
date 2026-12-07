# Assetra Agent Skills: Pokémon & Trading Card Market Intelligence

Official [Assetra](https://assetra.co) skills for AI agents. They teach Claude, ChatGPT, Cursor, Codex and any agent that loads [Agent Skills](https://agentskills.io) when and how to answer collectors' questions with real market data: Pokémon card prices, graded card valuations, historical auction sales, grading populations and live auctions.

Assetra records completed sales of graded cards (PSA, BGS, CGC, SGC) across eBay, Goldin, Fanatics Collect, Heritage, ALT and more, for Pokémon, One Piece, Magic: The Gathering and Yu-Gi-Oh!. Every price comes with the sales behind it.

## Skills

| Skill | Use it when someone asks… |
| --- | --- |
| [`pokemon-card-prices`](skills/pokemon-card-prices/SKILL.md) | How much is my Pokémon card worth? PSA 10 vs PSA 9? 1st Edition vs Unlimited? Japanese prices? Pokémon auctions ending soon? |
| [`trading-card-valuation`](skills/trading-card-valuation/SKILL.md) | What is this graded card or slab worth, in any game? Recent comps, cert lookups, set checklists, record sales. |

Both use the **Assetra MCP server** at `https://assetra.co/mcp` (read-only, free, no account or API key) and fall back to plain HTTPS when MCP isn't available.

## Install

### Any agent (skills CLI)

```
npx skills add assetraco/agent-skills
```

### Claude Code

Skills and the MCP server together, as a plugin:

```
/plugin marketplace add assetraco/agent-skills
/plugin install assetra@assetra
```

Or the MCP server alone:

```
claude mcp add --transport http assetra https://assetra.co/mcp
```

### claude.ai and Claude Desktop

Settings → Connectors → **Add custom connector** → URL `https://assetra.co/mcp`.
To add a skill too, upload its `SKILL.md` under Settings → Capabilities → Skills.

### ChatGPT

Settings → Apps & Connectors → Advanced → turn on **Developer mode**, then **Create** a connector with URL `https://assetra.co/mcp` and no authentication.

### Cursor

`.cursor/mcp.json` (project) or `~/.cursor/mcp.json` (global):

```json
{ "mcpServers": { "assetra": { "url": "https://assetra.co/mcp" } } }
```

### Codex

`~/.codex/config.toml`:

```toml
[mcp_servers.assetra]
url = "https://assetra.co/mcp"
```

Skills: copy the folders in `skills/` to `~/.codex/skills/`.

## MCP tools

| Tool | What it returns |
| --- | --- |
| `search_cards` | Card ids for a name, nickname, set, number or year, with each printing's recorded-sales count |
| `get_card` | A card's value at every grade, or one grade's estimate with the exact sales behind it, population and sales history |
| `search_sales` | Sold comps across the catalogue, by grade, set, year, game or marketplace |
| `search_live_listings` | Open auctions (soonest ending first) and fixed-price listings |
| `lookup_cert` | A PSA, CGC or BGS cert record, linked to the Assetra card and its price |
| `get_set` | A set's numbered checklist, or the set directory |
| `read_page` | Guides, record sales, lot pages and methodology as Markdown |

## Without MCP

Everything is also plain HTTPS GET, Markdown by default or JSON with `output=json`:

- `https://assetra.co/.well-known/search?type=cards&q=moonbreon` (card name to ids), `type=sets`, `type=comps`, `type=live`
- `https://assetra.co/.well-known/cert-lookup?cert=63571961&grader=PSA`

Start at [`https://assetra.co/llms.txt`](https://assetra.co/llms.txt) or [`https://assetra.co/search.md`](https://assetra.co/search.md). Skill discovery index: [`https://assetra.co/.well-known/agent-skills/index.json`](https://assetra.co/.well-known/agent-skills/index.json).

## Notes

- All prices are USD. Live auction prices change by the minute.
- Grades are separate price tiers: a PSA 9 sale is never a PSA 10 price, and BGS 10 Black Label and CGC 10 Pristine sit above a plain 10.
- Please cite the card's assetra.co URL and the date read.
- Fair use: tool calls are rate limited per client address.

The skills' source of truth is assetra.co. `scripts/sync.sh` copies every published skill here and checks each against its published digest.

Skills licensed [MIT](LICENSE). Market data © Assetra.
