---
name: new-skill
description: Writes a new SKILL.md, or fixes the frontmatter of an existing skill.
when_to_use: Creating a SKILL.md, or editing any skill's description or when_to_use.
---

# Writing a new skill

## Applies to

Use this skill when creating a new `.agents/skills/<name>/SKILL.md`, or
when editing an existing skill's frontmatter `description` or
`when_to_use`. Do not use it for body-only edits.

## The rule

Each of three places has one job:

| Where | Holds | Who sees it |
|---|---|---|
| `description` | **One sentence: what the skill does or is for.** No file paths, no parenthetical scope lists, no trigger conditions. | Every harness's skill listing |
| `when_to_use` (optional) | Short trigger phrases a user or task would say, on one line. | Claude Code only: appended to `description` in its listing |
| `## Applies to` (right after the H1) | The full trigger detail: triggers, non-triggers, exceptions, examples. | Anyone who loaded the skill |

A session deciding whether to load a skill sees only the frontmatter. A
description full of scope caveats is hard to scan there, so the trigger
phrases go in `when_to_use` and the description stays a statement of
purpose. Other harnesses ignore `when_to_use`, so nothing may live only
there; `## Applies to` is the complete trigger list. Claude Code truncates
description plus `when_to_use` at 1,536 characters combined.

Write the description as a plain statement of what the skill does, starting
with a verb ("Adds...", "Checks whether..."). Do not open with "How to..."
(filler) or "Known traps in..." (reads as scope, not purpose).

Both values must be plain YAML scalars. Never open with a quote:
`"push", "ship it"` parses as a quoted string plus junk, so lead with a
word, for example `A bare "push", ...`. Do not use `: ` or ` #` inside.

No check enforces these rules here yet; nixos-configs runs one
(`factcheck`'s skill-files check). Re-read the frontmatter after writing it.

## The `**Needs:**` tag

A skill whose commands are covered by guard hooks says so with one line
between the H1 and `## Applies to`:

```md
# Landing work on main

**Needs:** bash-guards
```

`bash-guards` means the skill's git commands are checked by a hook that
matches only the harness's `Bash` tool in Claude Code and ZCode. Another
harness, shell or tool runs them unchecked; an agent in that position warns
the user before starting.

## Frontmatter this repo doesn't use

Only `name`, `description` and `when_to_use`. Do not use `allowed-tools` or
dynamic context injection (an exclamation mark followed by a backticked
command, or a fence opened with three backticks and an exclamation mark).
Both let a skill run commands without a prompt, and the hooks cannot see an
injected command. In prose, never put an exclamation mark directly before a
backtick.

## Steps

1. **Pick a name**: kebab-case, matching the directory exactly. Use one
   `SKILL.md` per directory. Discovery is automatic.
2. **Draft the description first, alone.** Write one sentence. Cover the
   body and ask whether a session deciding to load this skill would
   understand what it is for. A second clause belongs in `## Applies to`.
3. **Write `## Applies to` right after the title** (and the `**Needs:**`
   line above it, when needed): triggers, explicit non-triggers (`ship`'s
   table is the pattern), exceptions. Then decide on `when_to_use`.
4. **Write the rest of the body** in whatever shape the task needs: `Why`
   (dated, where there is one), `Steps`, task-specific traps, `See also`.
   Cite real files and commands.
5. **Re-read the description against the finished body**, and correct it so
   it neither undersells nor overclaims.
6. **Compare it with sibling skills.** If it is noticeably longer or more
   parenthetical than its neighbors, trim it.

Ported from NireBryce/nixos-configs `.agents/skills/new-skill/SKILL.md`
(2026-12-09).
