---
name: review
description: Reviews a change using this repo's own checks and known traps.
when_to_use: Reviewing a PR, branch or commit, or before saying your own change is done.
---

# Reviewing a change in backchannel

**Needs:** bash-guards

## Applies to

Use this skill when asked to review a PR, branch, or commit (yours or
another's), or when you are about to say "done" on your own change and want
the reviewer's gate. It supplements a generic code-review pass with the
failure modes this tool's design and its trial already named
(`history.md`, `README.md` "What it does not do").

## Run first — the mechanical checks

Reading the diff is not enough. Run these in order:

1. `git status --short`: an untracked new file is not in the diff a reviewer
   reads, and `scripts/short_names.py` and `scripts/no_faces.py` read only
   tracked files.
2. `scripts/preflight.sh`: bash syntax, faces, short names and every unit
   test, the steps CI runs.
3. For a change to `agent_log.py`'s behaviour, run the changed command by
   hand in a throwaway git repo and read the output. A unit test asserts what
   its author expected; the CLI run shows what a consumer gets.

## Read for — traps a diff can't show

- **A rule changed?** Each rule needs a test that it rejects the shape it is
  for and one that it accepts the nearest ordinary sentence. The trial's one
  false positive was an ordinary sentence with a sensitive word and a digit
  (`history.md`).
- **Something written before everything is checked?** Every command checks
  everything before it writes anything (`README.md`, "How it is built"). A
  write moved above a check breaks that.
- **A live file rewritten?** The live log and the archive are only appended
  to, one write per call; `archive` copies and never rewrites a live file.
- **An entry referred to by line number?** Everything refers to entries by
  id.
- **The line format, an exit status or the archive layout changed?** Vendored
  copies (polymorph's) do not follow until refreshed. The PR body must say
  so, and `style-guide.md` must match.
- **A new import?** `agent_log.py` is standard library only, Python 3.12 or later.
- **`.agent-log.toml` handling?** The file is data: words are matched
  literally, never run, and an unknown key is an error that stops every
  command with exit 2 before anything is written.
- **Text that reads as an instruction?** Entries describe what happened,
  never what to do (`style-guide.md`). The rules catch only a few shapes;
  that part is a convention, so read for it.
- **Hooks or settings touched?** `.agents/rules/agent-config.md`: fixtures
  change with patterns, nothing fails open silently, nothing new on the allow list
  that takes open arguments.

## Conventions worth flagging

- **Trailer** on agent commits: `Co-Authored-By: <agent>`, name only, no
  model or email. The type prefix goes on the first line only.
- **One-character names**: `scripts/short_names.py` catches Python; read
  shell by eye.
- **Public text about a security change** (commit message, PR body, code
  comment, test name or comment, docs): flag any line saying which inputs
  got past the old version or what they could reach (AGENTS.md, Working in
  this repo). Test inputs themselves are fine.
- **Dated "as of" claims**: a date records when someone last checked, not
  proof (`fact-hygiene`). Present-tense claims about other files are live
  pointers; check whether they survive this change.
- **Docs touched, or should have been?** `docs-sync` belongs in the same
  change.
- **Filings elsewhere**: never without the user saying so. Even filings here
  can ping another repo through `owner/repo#123` autolinking, so grep the
  draft.

## Saying the outcome

An undated "verified" means *unit tests pass*. State which rung you reached
(AGENTS.md, "Before calling it done"). Reporting "it works" from unit tests
alone overclaims for a change a consumer runs.

## See also

`ship`, the pre-PR gate (its step 0 is "Run first" from the author's side);
`docs-sync`; `fact-hygiene`.

Ported from NireBryce/nixos-configs `.agents/skills/review/SKILL.md`
(2026-12-09); the traps are this repo's own.
