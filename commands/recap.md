---
description: Capture this session's corrections and confirmations as sources/sessions/<date>-<slug>.md
argument-hint: [optional-topic-slug]
---

You are running the `/recap` command in an Obsidian-Claude wiki vault.

## Procedure

1. **Scan this conversation.** Identify:
   - **Corrections** — places the user pushed back on your approach ("不要這樣", "stop X", "改成 Y"), explicitly or via redirection.
   - **Confirmations** — non-obvious approaches the user explicitly endorsed ("對", "完美", "就照這個", "you nailed it"). Don't record routine "thanks" — only validated **judgment calls**.
   - **Open questions** — threads the user left dangling that should be revisited.

2. **If all three lists are empty, abort.** Tell the user "this session has nothing to recap" — do NOT write an empty file.

3. **Otherwise**, write `sources/sessions/YYYY-MM-DD-<slug>.md`:
   - Date is today's date (from the session's currentDate context).
   - Slug = `$ARGUMENTS` if provided, otherwise generate a 2–4-word kebab-case slug describing the session topic.
   - Use `sources/sessions/_template.md` as the structural reference.
   - Set `session_cwd:` to the current working directory.

4. **Append a line to `log.md`**:
   `YYYY-MM-DD RECAP sources/sessions/<file> → N corrections, M confirmations, K open`

5. **Report to the user**: file path, counts, and a one-line preview of each item captured.

## Important

- Quote the user's exact words when memorable — provenance matters more than smoothness.
- Do NOT extrapolate. If they said "對 b" you record "preferred option (b)" — not "prefers harvest-style memory over hooks in all future situations." Extrapolation happens at `/distill`, not here.
- Do NOT yet write to `pages/operating-rules/`. This command is recap only.
