# History: the trial in polymorph

The log was built and tried inside [polymorph](https://github.com/NireBryce/polymorph), whose
plan (`docs/plan-next-phases.md`) tracked it as tasks T4 to T10 and T16 to T17. This page
keeps the part of that plan that is about the log itself; polymorph's plan keeps what is
about polymorph (where the log lives, how polymorph vendors it, that polymorph has it
switched off) and links here.

## Decisions

| Date | Decision | By |
|---|---|---|
| 2026-11-10 | The archive keeps `decision`, `gotcha`, `abandon`, and `sops` entries and drops `done` (`git log` has it). | user |
| 2026-11-10 | Agents run on more than one machine, so cross-machine sharing (stage 2) stays on the plan. | user |
| 2026-11-10 | Stage 2 comes before polymorph's transliteration refactor: the single-clone log helps agents on one machine, but on separate machines work is seen only through archives in merged PRs, so a conflict shows up at PR time. Stage 2 is the coordination feature; the refactor had no deadline. | agent proposed, user agreed |
| 2026-11-10 | Forks are out of scope: in polymorph, agents push `feat/...` branches to `origin`, and a PR whose head is in another repository is refused. Pushing refs to the upstream repository fits that flow; fork contributors cannot push upstream refs. | read from polymorph's skills and scripts |
| 2026-11-10 | "Say what happened, not what to do" in entries is a convention, not a rule the script enforces. | recorded in the [style guide](style-guide.md) |
| 2026-12-08 | The log becomes a composable tool in its own repository, this one (polymorph #111), so no push code sits in polymorph's trust model. Stage 2 is built here. | user |
| 2026-12-08 | Trial exit: keep, deactivated in polymorph. Sessions there stop reading, claiming, writing, and archiving it; the tool, polymorph's vendored copy, its skill, and its archive check stay. Reasons: the day-to-day cost was small (about 2,000 to 3,500 tokens per PR), but the trial never tested the main purpose, claims between concurrent agents, and its two open claim bugs cost cleanups. | user |
| 2026-12-08 | Stage 2 is tracked as issues #1 to #3 here. Building it does not depend on polymorph turning the log back on: polymorph takes a new version only when it refreshes its vendored copy. | user |
| 2026-12-10 | The floor is Python 3.12, not 3.11: on 3.11, argparse leaves entry text after an option unparsed, so `add claim --paths P "text"` fails with "unrecognized arguments". `main()` refuses an older Python by name, and CI tests 3.12 and the newest release. | agent proposed, user agreed |
| 2026-12-12 | Three rules stop matching ordinary text: `auth` in a key name or an environment variable name no longer matches `author` (so `author:` and `GIT_AUTHOR_*` pass, `authorization` still counts), and `/root/` counts as a home directory only where an absolute path starts or as `/var/root/`, so a repo path like `web/root/x` passes. | agent proposed, user agreed |

## The trial

The log was the standard way of working for five pull requests on one machine. One row per
PR; a rejected entry counts only if the rule fired on an ordinary sentence.

| PR (polymorph) | Machine | Entries written | Rejections | Of those, false positives | Surprises (as gotcha entries) |
|---|---|---|---|---|---|
| #115 | machine A | 3 (claim, decision, done) | 0 | 0 | none |
| #116 | machine A | 8 (claim, 2 release, 3 gotcha, decision, done) | 0 by a rule; 1 entry broke the `just` recipe's shell quoting | 0 | a claim stayed open after the worktree was removed; a release naming another worktree's claim closed nothing; an apostrophe broke the recipe |
| #117 | machine A | 4 (claim, decision, done, release) | 0 | 0 | none new; the bug fixed there was a #116 gotcha |
| #118 | machine A | 4 (claim, decision, done, release) | 0 | 0 | none |
| #119 | machine A | 5 (claim, decision, gotcha, done, release) | 1 (the strict-grammar rule, on an ordinary sentence with a sensitive word and a digit) | 1 | none |

The estimate before the trial was 3,500 to 5,500 tokens per session, mostly input (reads at
session start and before editing a shared path, 6 to 10 writes). polymorph's
`wiki/agent-log/` holds the archive the trial wrote.

## What the trial could break

A rule with a false positive blocks a ship until the entry is rewritten. The rules are
heuristics, so a leak is still possible, and the README says so. The exit choices were
keep, trim, or remove; a removal was a normal outcome. What stage 2 could break is in
[stage-2.md](stage-2.md#failure-modes-that-could-make-this-not-worth-building).
