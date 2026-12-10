# backchannel

> **Experimental and unvetted.** Nothing here promises compatibility. Its rules
> are heuristics that lower the chance of a secret reaching a committed file;
> they do not prove there is none. Review the diff.

A shared, one-line-per-event log for coding agents working in separate
worktrees of one clone: claims, finished work, decisions, surprises, dropped
work, and sops changes. Agents read it to see what the others claimed, finished,
decided and dropped; the entries worth keeping are archived into the pull
request when a branch ships.

Python 3.12 or later, standard library only, one file.

| File | What it is |
|---|---|
| `agent_log.py` | the tool: `add`, `read`, `archive`, `prune`, `check`, `flag`, `resolve` |
| `style-guide.md` | the line format, what to write, the guards, what to do when something got through, and how to undo all of it |
| `stage-2.md` | the design for sharing the log across machines and clones (not built) |
| `tests/test_agent_log.py` | the unit tests: `python3 -m unittest tests.test_agent_log` |
| `AGENTS.md`, `.agents/` | instructions, skills, rules and hooks for the coding agents that work on this repo (`CLAUDE.md` and `.claude/` link to them) |
| `CONTRIBUTING.md` | how to contribute, and the risk and impact scale PRs use |
| `flake.nix` | dev shells (`nix develop` for the oldest supported Python, `nix develop .#latest` for the newest) and `nix flake check`, which runs `scripts/preflight.sh` on both |
| `scripts/` | repo tooling: `preflight.sh` (what CI runs, besides `nix flake check`), the lints, the ship and issue helpers |

## Using it in a repository

Copy `agent_log.py` into the repository (or pin this repository and copy it
from the pin; [polymorph](https://github.com/NireBryce/polymorph) does that with
a nix flake input and a check that the copy matches the lock), and run it with
`python3`:

```sh
python3 PATH/agent_log.py add claim --paths src/app/links.py "splitting link tables out of equip"
python3 PATH/agent_log.py read
python3 PATH/agent_log.py archive    # before the commit that ships the branch
python3 PATH/agent_log.py check      # in CI: the rules over everything committed
```

Behind a task runner, pass arguments with `"$@"`; a recipe that pastes them
into the command text lets the shell read an entry's quotes and `$(` before
the rules see them. The repository's agents also need a written procedure:
when to read, claim, record, release, abandon and archive. The
[style guide](style-guide.md) is the reference for it.

### Configuration

A repository's own conventions go in `.agent-log.toml` at its root (or a file
given with `--config`). Every key is optional; unknown keys are errors, and a
bad file stops every command with exit 2 before anything is written.

```toml
archive_dir = "docs/agent-log"          # where archive writes and check reads (default "agent-log")
sensitive_words = ["sops", "secret"]    # replaces the default list of words that force the strict grammar
identity_hint = "say 'the user'"        # added to the message when a line names the git user
```

The file is data: words are matched literally, never run.

## How it is built

- Entries carry an id (a hash of the line), and everything refers to entries by
  id: claims, flags, redaction, `read`. Nothing points at a line number.
- The live log (in the git common dir) and the archive are only appended to,
  with one write per call. `archive` copies and never rewrites a live file;
  `read` hides archived ids; `prune` deletes a whole live log once its
  archivable entries are archived.
- A flag or a resolution is one file per entry in `ARCHIVE_DIR/flags/`, so
  there is no shared file to update.
- Every command checks everything before it writes anything.
- A change to a sops file is a `sops` entry: a verb and a path, no text.
- The archive keeps `decision`, `gotcha`, `abandon` and `sops` entries. `done`
  stays in the live log; `git log` has it.

## What it does not do

- **Heuristic guards.** A short password written as a plain word passes, a
  short value next to a word left out of `sensitive_words` passes, and so does
  a value in a path that exists. A line that mentions a sensitive word is held
  to letters only, which blocks values but also blocks normal sentences with
  digits or slashes; rewrite them.
- **`prune` and `wt=`.** Pruning a live log while its worktree appends to it can
  lose the append, and it drops the unarchived `claim`, `release` and `done`
  lines with it; prune only a worktree that is gone, after its PR merged. The
  `wt=` field is free text within its character set.
- **Instruction wording is a convention.** The rules reject backticks, `$(`,
  `${` and a few phrases; a line that reads as a command still passes.
- **No locks.** Claims are advisory.
- **One clone.** Nothing moves a log between clones or machines (see
  [stage-2.md](stage-2.md)).
- **`--redact` is cosmetic.** The old text stays in git history; rotation is
  the remedy.
- **A claim outlives its worktree.** Removing a worktree writes no `release`,
  so its claim stays open until someone releases it with `--wt NAME --ref ID`.
  A `release --ref` written from another worktree is accepted and closes
  nothing: claims close only within their own `wt=`.

## History

Built as a prototype inside [polymorph](https://github.com/NireBryce/polymorph)
(its `prototypes/agent-log/`) and moved here once it was used for five pull
requests and its repository-specific conventions were moved into
`.agent-log.toml`. polymorph's `wiki/agent-log/` holds the archive of that use.
[history.md](history.md) records the trial there and the decisions made along the way.

## License

Apache License 2.0; see `LICENSE`.
