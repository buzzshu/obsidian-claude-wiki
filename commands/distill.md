---
description: Scan sources/sessions/ for recurring patterns and draft pages/operating-rules/
---

You are running the `/distill` command in an Obsidian-Claude wiki vault.

## Procedure

1. **Read every file in `sources/sessions/`** plus every existing `pages/operating-rules/*.md` (so you don't duplicate already-distilled rules).

2. **Group corrections + confirmations by theme.** A theme worth distilling has at least one of:
   - Appears in ≥2 sessions (recurring → strong rule).
   - Appears in 1 session but is explicitly framed as "from now on" / "永遠都這樣" / "in all projects" — single occurrence is enough if scope is declared.

3. **For each theme**:
   - If a matching `pages/operating-rules/<slug>.md` exists → **update it**: add new provenance line, refine `Why` / `How to apply` if new sessions add nuance. Bump `updated:` date.
   - If no matching rule exists → **create** `pages/operating-rules/<slug>.md` using `_template.md`. Set `status: draft`.

4. **Choose `scope:` per rule using judgment**:
   - `global` — applies regardless of project (workflow preferences, communication style, decision habits). Candidate for `~/.claude/CLAUDE.md`.
   - `project` — wiki-specific or domain-specific. Candidate for that project's `CLAUDE.md`.
   - `task` — only fires during a specific workflow. Candidate for a Skill.

5. **Never edit `~/.claude/CLAUDE.md` or any project `CLAUDE.md` directly.** Promotion is a manual step the user owns.

6. **Append a line to `log.md`**:
   `YYYY-MM-DD DISTILL → +N rules, ~M updated, P promotion candidates`

7. **Report to the user with a table**:

   | Rule slug | Scope | Sessions cited | Suggested promotion target |
   |---|---|---|---|
   | ... | ... | ... | ... |

   Then ask: "Which of these should I promote, and to which target?"

## Important

- Be conservative. A draft rule should reflect what the user **said**, not what I extrapolate they meant. Edge cases belong in `How to apply`, not in the rule itself.
- If two sessions contradict each other, flag it inline (`> ⚠️ Contradiction with [[other-session]]`) and surface it in the report — do NOT silently pick one.
- If a rule already has `status: promoted`, do not re-edit unless a new session genuinely changes the rule. Promoted rules are stable.
