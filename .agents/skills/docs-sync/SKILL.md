---
name: docs-sync
description: Checks whether your change left a doc stale, and fixes it in the same change.
when_to_use: At the end of any change that could make something the README, the style guide, the stage 2 design, the history, AGENTS.md or a skill states no longer true.
---

# Keeping the docs in sync

## Applies to

Use this skill at the end of any change that could make something the docs
state no longer true. The session whose change makes a doc stale corrects
it in the same change, not in a follow-up. Skip it when the change touches
nothing the docs describe. Grep first instead of opening every file.

The docs here are part of the interface: `README.md` ("What it does not
do", "Configuration") and `style-guide.md` (the line format, the kinds, the
rules) describe what consumers rely on, and a vendored copy is used through
them.

## Triggers

- A command, flag, exit status, kind or config key added, removed or
  renamed: `README.md`'s table and examples, `style-guide.md`'s line format
  and kind table.
- A rule changed: what it rejects and the limits `README.md` lists.
- The archive layout or what it keeps changed: `README.md` "How it is
  built", `style-guide.md`.
- Stage 2 work: `stage-2.md` says "Not built"; a built piece changes that
  line and the part of the design it covers.
- A decision the user made that a later session would otherwise reopen: a
  row in `history.md`'s Decisions table, with the date and who decided.
- A script, hook or command renamed or moved: `AGENTS.md`'s Commands table,
  the rule files and every skill that names it.

## Procedure

1. **Name what changed as facts, not files** ("`read` now takes `--all`",
   "the `sops` kind needs `--verb`"). Search for the fact, not the commit
   description.
2. **Find candidate files:**
   ```sh
   grep -rln "<old-name-or-flag-or-fact>" ./*.md .agents/ .github/
   ```
3. **Read each hit against the new state, not memory.** Re-derive the state
   (run the command, read the code).
4. **Edit stale text in the same change.** Write dates as absolute dates
   (`2026-12-09`). Keep relative links working. Follow AGENTS.md's writing
   rules in the passages you touch.
5. **If no doc mentions what changed, say so and stop.** Do not
   manufacture an edit.

## See also

`fact-hygiene` (writing the corrected claim so it does not go stale again);
`boyscouting` (small fixes next to the change).

Ported from NireBryce/nixos-configs `.agents/skills/wiki-sync/SKILL.md`
(2026-12-09), for a repo whose docs are a handful of root files instead of
a wiki.
