---
description: Ingest this week's top GitHub trending repos into the wiki (tiered)
---

You are running the trending-ingest stage. Normally invoked as Phase 0 of a weekly headless run, but can be run manually too.

## Input

A separate script (`scripts/fetch-trending.ps1`) has already scraped `github.com/trending?since=weekly` and written the top 10 repos to `.tmp_trending-<TODAY>.json` in the wiki root (where `<TODAY>` is `Today's date is …` from your system context). Each entry has: `rank`, `repo` (owner/name), `url`, `language`, `stars_this`, `stars_total`, `description`.

If the file is **missing or empty (`[]`)**, log a single line `<TODAY> TRENDING github → skipped (scraper produced no data)` to `log.md` and stop. Do not fail.

## Procedure

### Step 1 — Raw source file

Write **`sources/articles/github-trending-<TODAY>.md`** (this is the immutable source — never edit later, only re-ingest):

```markdown
---
title: GitHub Trending (weekly) — <TODAY>
type: article
created: <TODAY>
updated: <TODAY>
source_url: https://github.com/trending?since=weekly
fetched: <TODAY>
tags: [trending, github, weekly-snapshot]
---

# GitHub Trending — Weekly Top 10 (<TODAY>)

Snapshot of `github.com/trending?since=weekly` as of <TODAY>.

| # | Repo | Lang | +Stars (week) | Total | Description |
|---|------|------|---------------|-------|-------------|
| 1 | [owner/repo](url) | Lang | +N | N | desc |
| ... |

Source: <https://github.com/trending?since=weekly>
```

### Step 2 — Tiered summary page

Write **`pages/summaries/github-trending-<TODAY>.md`**. Two tiers:

**Top 1–3 (full structured summary)** — for each:

1. Pull more context with `WebFetch` on the repo URL — extract README highlights. If WebFetch fails (private repo, redirect), record `(README fetch failed)` and proceed from the description alone.
2. Write a section per repo:

```markdown
## #N — owner/repo  (+N stars · Lang · total N)

**URL**: <https://github.com/owner/repo>

**What problem does it solve?**
2–3 sentences. Concrete user pain it addresses.

**What's novel about the approach?**
2–4 sentences. The non-obvious bit — algorithm, architectural choice, business model, scope decision.

**Tech stack & dependencies**
Languages, frameworks, key deps. 1–2 sentences max.

**Audience & adoption signal**
Who would use this? Why did it spike this week (HN post? blog? viral tweet? launch?).

**Comparison / context**
Known alternatives and how this differs.
```

**Top 4–10 (one line each)**:

```markdown
## #4–10 (one-line scan)

- **#4 [[owner/repo|owner/repo]]** · Lang · +N — one sentence on what it does + likely reason for the spike
- ...
```

Frontmatter:

```yaml
---
title: GitHub Trending Summary — <TODAY>
type: summary
created: <TODAY>
updated: <TODAY>
source: "sources/articles/github-trending-<TODAY>.md"
source_url: https://github.com/trending?since=weekly
source_date: <TODAY>
tags: [trending, github, weekly-snapshot]
---
```

### Step 3 — Entity stubs for top 3

For each of the top 3, check if `pages/entities/github-com-<owner-repo-slug>.md` exists.
- Slug rule: `owner/repo` → `github-com-<owner>-<repo>`, lowercase, hyphens, ASCII only.
- If missing, create a minimal stub with `entity_kind: repository`, `repo:`, `language:`, `stars: <total>` (snapshot), `released:` if knowable, and a 1–2 sentence Summary.
- If present, only bump `updated:` and append a line to a `## Trending appearances` section: `- <TODAY>: rank N, +N stars/week ([[github-trending-<TODAY>|source]])`.

Do NOT create entity stubs for ranks 4–10 in this run.

### Step 4 — Index update

If `index.md`'s **Sources** section is present, prepend (newest first):
```
- <TODAY> · [[github-trending-<TODAY>]] — `sources/articles/github-trending-<TODAY>.md` (fetch-summary)
```

### Step 5 — log.md append

```
<TODAY> TRENDING github (top 10, weekly) → +N pages (1 source, 1 summary, K entity stubs), index updated
```

### Step 6 — Cleanup

Delete the input `.tmp_trending-<TODAY>.json`.

## Hard rules

- **Never edit** `sources/` files except the new one you write in Step 1.
- **Never touch** `pages/operating-rules/`, `sources/sessions/`, or any CLAUDE.md.
- **Never hallucinate stars or release dates** — only use what's in the JSON or what WebFetch returns. Missing data → write "n/a".
- **Token budget**: top 3 deep dives should be ~150–250 words each total, not 500. Be tight.
