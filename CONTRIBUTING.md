# Contributing

backchannel is experimental, and most of its prose is written by coding
agents with human review. Contributions are welcome from people and agents
alike; the same rules apply to both. Agents also read
[`AGENTS.md`](AGENTS.md), which is the longer version of this page.

## Before you start

- Run `git config core.hooksPath .githooks` once per clone. The hooks fix
  the commit trailer and refuse kaomoji in commit messages, and run the fast
  lints before each commit.
- Work in your own `git worktree`, not a shared checkout.
- With nix, `nix develop` gives the oldest supported Python and the tools
  `scripts/preflight.sh` needs; without it, any Python in the supported range works.
- `agent_log.py` stays standard library only (Python 3.12 or later):
  consumers copy the one file.

## Making the change

- Name the branch and start the commit's first line with a type prefix:
  `feat/`, `fix/` or `docs/`, and `docs: fix the command`. The body says what
  changed, why, and what was verified.
- Agent-authored commits end with a `Co-Authored-By: <agent>` trailer that
  names the agent only, no model and no email. Claude's is
  `Co-Authored-By: Claude`. CI checks the trailers on a PR's commits.
- A change that makes `README.md` or `style-guide.md` false fixes them in
  the same change. They describe the behaviour consumers rely on.
- A new or changed rule in `agent_log.py` comes with a test that it rejects
  what it is for and a test that it accepts the nearest ordinary sentence.
- Run `scripts/preflight.sh`. CI runs that script itself, so a green local
  run is what CI will see. CI also runs `nix flake check`; run it locally
  when you change `flake.nix` or `flake.lock`.
- Say how far you verified: *unit tests pass*, *ran the CLI*, or *used from a
  consumer*, and nothing beyond what you reached.

## Opening the PR

- Issues and PRs go in `NireBryce/backchannel` only. Filing on another
  project needs the repo owner to ask for that filing.
- Follow [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md):
  what changed, why, what was verified, what was left alone, and the risk
  and impact ratings below. An agent-written PR carries
  `🤖 Co-written by an LLM agent` at the top. No agent email address appears
  in the body.
- For a guard or rule, say what it now enforces and how you verified it.
  Which inputs got past an earlier version does not belong in public text.

## Risk and impact

Every PR body, and every issue that proposes a change, ends with two ratings
out of 10 and a one-line reason for each, so a reader can triage without
reading the diff:

```
## Risk and impact

- **Risk: N/10** -- what could break, and how a break would show.
- **Impact: N/10** -- who gains what, and how much.
```

Skip it where nothing changes: a bug report or a question.

**Risk**: what could go wrong if this change is wrong. Rate the change as
written, with its tests.

| Score | Means | Examples here |
|---|---|---|
| 1-2 | Text only; a mistake misleads a reader | the docs, skills, `AGENTS.md`, comments |
| 3-4 | Tooling or checks change; `agent_log.py` does not | `scripts/`, `.agents/`, git hooks, CI |
| 5-6 | `agent_log.py` changes, and its tests cover the change | a new flag, a clearer error, a refactor |
| 7-8 | Consumers could break: the line format, the archive layout, or what `check` accepts | a new field, a renamed kind, a changed exit status |
| 9-10 | A rule could let a secret into a log, or a command could lose entries | the guards, `prune`, `--redact`, the append path |

Raise one step when only the unit tests ran and the change touches what a
consumer runs; lower one step when it was used from a consumer.

**Impact**: what this change is worth if it is right.

| Score | Means | Examples here |
|---|---|---|
| 1-2 | Cosmetic; nobody would notice its absence | wording, a rename inside one function |
| 3-4 | Less friction for people or agents working here | a stale doc fixed, a clearer skill, a script |
| 5-6 | Fixes a real bug or unblocks a workflow someone hit | a false positive in a rule, a claim that would not release |
| 7-8 | A new capability consumers use | stage 2's sharing across clones |
| 9-10 | Closes an exposure | a guard that now stops a value it let through |

One line each, plain prose. Risk names the failure, not the feeling ("a
wrong id prefix would make `read` hide unarchived entries"), not "low
risk". Impact names who gains. A reviewer may disagree with a rating in the
PR; change the number then, not the scale.

Ported from NireBryce/nixos-configs `CONTRIBUTING.md` and
`wiki/llm-aided-dev/risk-and-impact.md` (2026-12-09).
