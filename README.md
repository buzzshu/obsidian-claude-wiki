# obsidian-claude-wiki

A personal LLM-maintained wiki, scaffolded into your project in 5 seconds.
Built on Andrej Karpathy's [llm-wiki gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f) pattern, extended with a **self-improving operating-rules pipeline** that turns your Claude Code sessions into durable, inspectable rules.

You drop sources in. Claude maintains entity pages, summaries, contradictions, and a session-recap → rule-distillation flow that feeds back into your `CLAUDE.md`. You browse in Obsidian.

---

## What you get

After running `install.ps1`:

```
your-wiki/
├── CLAUDE.md                # tells Claude how to maintain the wiki
├── index.md                 # hand-curated catalog
├── log.md                   # append-only operation log
├── sources/                 # raw immutable inputs (you add)
│   ├── articles/  papers/  notes/  sessions/
├── pages/                   # Claude-generated wiki pages
│   ├── entities/  topics/  summaries/  operating-rules/
├── attachments/
└── .claude/commands/        # slash commands
    ├── recap.md             # capture this session's corrections + confirmations
    ├── harvest.md           # pull per-project auto-memory into rule drafts
    ├── distill.md           # find recurring themes across recaps → rule drafts
    └── trending-ingest.md   # weekly GitHub-trending snapshot (optional)
```

Three slash commands run the **operating-rules pipeline** — the self-improvement loop most LLM-wiki setups skip:

```
LIVE SESSION  → /recap      → sources/sessions/YYYY-MM-DD-<slug>.md
                                       ↓
                            /distill (manual)
                                       ↓
AUTO-MEMORY   → /harvest    → pages/operating-rules/<rule>.md  (draft)
                                       ↓
                          USER PROMOTES (manual)
                                       ↓
                ~/.claude/CLAUDE.md  ·  project/CLAUDE.md  ·  Skills
```

---

## Install

Requires PowerShell (Windows / pwsh). The slash commands themselves are plain markdown — they work on any OS once placed under `.claude/commands/`. The install script is PowerShell only for now.

```powershell
# Clone the repo
git clone https://github.com/buzzshu/obsidian-claude-wiki.git
cd obsidian-claude-wiki

# Install into a new vault dir (or current dir if you omit -Target)
.\install.ps1 -Target D:\path\to\my-wiki

# Or include the trending-ingest script too
.\install.ps1 -Target D:\path\to\my-wiki -WithTrending
```

The install is **idempotent**:
- Slash commands are always refreshed from the repo (you get the latest version).
- `CLAUDE.md`, `index.md`, `log.md`, and existing `sources/` / `pages/` are **never overwritten** unless you pass `-Force`.

---

## Slash commands

After install, in any Claude Code session opened in your wiki dir:

| Command | What it does |
|---|---|
| `/recap [slug]` | Scan the current conversation. Write `sources/sessions/YYYY-MM-DD-<slug>.md` with corrections, confirmations, and open threads. Skips if there's nothing of substance. |
| `/harvest` | Walk `~/.claude/projects/*/memory/*.md` (Claude Code per-project auto-memory). Pull feedback / project memories into `pages/operating-rules/<slug>.md` as drafts. Idempotent. Never touches CLAUDE.md. |
| `/distill` | Read all `sources/sessions/*.md` files. Find themes appearing ≥2 times. Draft new rules or refine existing ones in `pages/operating-rules/`. Never touches CLAUDE.md. |
| `/trending-ingest` | (Optional, requires `fetch-trending.ps1`). Read `.tmp_trending-<TODAY>.json` produced by the scraper, write a tiered weekly GitHub-trending snapshot — top 3 deep dive + 4-10 one-line scan. |

**Nothing ever auto-promotes to `~/.claude/CLAUDE.md`.** That's a manual step you do after reading the drafts.

---

## Why this exists

Two real frustrations Karpathy's gist surfaced but didn't fully solve:

1. **The bookkeeping kills you.** Every new source touches 5-15 wiki pages. Doing it by hand is tedious; doing it by LLM without conventions is chaos. The Claude-side conventions (page format, slug rules, contradiction flagging) live in `CLAUDE.md` and stay consistent across sessions.

2. **You learn how to work with Claude, but you forget what you learned.** Corrections you give in one session get lost by the next. The operating-rules pipeline captures them as session recaps, distills them into rules, lets you promote the load-bearing ones into your `CLAUDE.md` — and keeps drafts visible in Obsidian's graph view so you can see your own working style emerge.

---

## Optional: weekly automation

The repo includes `scripts/fetch-trending.ps1` which scrapes the top 10 GitHub trending repos and emits JSON for `/trending-ingest` to consume.

To run a full weekly headless cycle (trending + harvest + distill + Discord post), copy `examples/automation/weekly-harvest.ps1.example` into your wiki's `.scripts/`, set up a `.env` with `DISCORD_WEBHOOK_URL=...`, and register a scheduled task with `examples/automation/register-task.ps1.example`. The examples are a starting point — edit freely.

---

## Attribution & inspiration

- Pattern: **[Andrej Karpathy — LLM Wiki gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)** (the three-layer `sources → pages → index` architecture). The operating-rules pipeline is a separate addition not in the original gist.
- Wiki UI: **[Obsidian](https://obsidian.md)** — vault root = wiki root.
- Underlying agent: **[Claude Code](https://claude.com/claude-code)**.

---

## License

MIT — see `LICENSE`.
