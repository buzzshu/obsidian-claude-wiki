---
description: Pull existing per-project Claude Code auto-memory into pages/operating-rules/ as drafts
---

You are running the `/harvest` command in an Obsidian-Claude wiki vault.

## Procedure

1. **Walk the per-project memory dirs**. Claude Code stores per-project auto-memory at:
   - Windows: `$env:USERPROFILE\.claude\projects\*\memory\*.md`
   - macOS / Linux: `$HOME/.claude/projects/*/memory/*.md`

   The vault's `CLAUDE.md` may pin a specific path or list of projects to scan. Honor that override; otherwise default to "all projects".

2. **For each memory file** (skip `MEMORY.md` indexes):
   - Read frontmatter: `name`, `description`, `metadata.type` (or top-level `type` in older files).
   - **Skip** if type is `user` (not a behavior rule) or `reference` (it's a pointer, not a rule).
   - **Process** if type is `feedback` or `project`.

3. **For each processed memory**, create or update `pages/operating-rules/<slug>.md`:
   - Slug = the memory's `name:` field, normalized to lowercase-hyphenated. If empty or unparseable, derive from filename.
   - **If file already exists**: append a new provenance line, bump `updated:`. Do not overwrite the body — instead, if the harvested content differs, add a note: `> Variant from <project>: <one-line diff>` so divergence is visible.
   - **If new**: copy the memory body verbatim under the rule body (it's already in Rule / Why / How-to-apply shape). Set:
     - `scope: global` if this same rule's `name:` appears in ≥2 project memory dirs (the rule clearly transcends a single project).
     - `scope: project` otherwise.
     - `status: draft`
     - `sources:` → leave as an empty array `[]`. The provenance lives in the `## Provenance` body block (fenced path note to the original memory file). The "every page has a source" convention is satisfied by Provenance.

4. **Append a line to `log.md`**:
   `YYYY-MM-DD HARVEST → +N rules from M project memory dirs (skipped X user/reference)`

5. **Report a table per project** showing what was pulled in:

   | Project | Memory file | Rule created/updated | Scope | High-confidence promotion? |
   |---|---|---|---|---|
   | ... | ... | ... | ... | ... |

   Then ask: "Want me to draft a promotion patch for `~/.claude/CLAUDE.md` covering the high-confidence rules?"

## Important

- Do **not** delete or modify the original memory files. They remain canonical for the per-project auto-memory system.
- This command is **idempotent**: running it twice should not produce duplicate provenance lines for the same memory file. Check before appending.
- Cross-project conflicts (same rule, different bodies) are surfaced via the `> Variant` note — do NOT silently merge.
- **Promotion to any CLAUDE.md is OFF-LIMITS for this command.** Drafts live in `pages/operating-rules/`; promotion is a manual user step.
