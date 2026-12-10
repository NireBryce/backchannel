---
paths:
  - "**/*.py"
  - "**/*.sh"
  - ".githooks/**"
---

# Python and shell

Ported from NireBryce/nixos-configs `.agents/rules/scripts.md` (2026-12-09).

- **`agent_log.py` imports only the standard library**, and runs on Python
  3.12 or later. Consumers copy the file alone. The scripts under `scripts/` are repo
  tooling and may use `git`, `gh` and `jq`, never a pip package.
- **Don't bury Python inside a bash script.** `python3 -c '...'` and
  heredocs get no highlighting or linting, exactly where quoting bugs stop
  being visible. A little Python goes in a real `.py` under `scripts/`;
  mostly Python means the whole thing in Python.
- **A new check is tested against a case it should catch**, in the same
  commit, and against the ordinary input nearest to it.
- **A test that commits in a temp repo ignores the user's git config**:
  point `GIT_CONFIG_GLOBAL` at `os.devnull` with `GIT_CONFIG_NOSYSTEM=1` in
  the env its git calls get, or set `commit.gpgsign false` in the temp repo.
  The user's global config signs commits through an SSH agent, so a fixture
  commit would wait on an approval prompt.
- **Name variables for what they hold, never one character.** `result`,
  `repo`, `match`, `path`, `line`; `_` for an ignored value is the only
  exception. This covers loop and comprehension variables, lambda
  parameters, `except ... as` names and import aliases.
  `scripts/short_names.py check` (in preflight) fails a Python file that
  gains one; `scripts/short_names.py list <file>` shows where. Files not yet
  cleaned are in `scripts/short-names-baseline.json`, whose counts may only
  fall: after cleaning one, run `scripts/short_names.py update` and commit
  the smaller file. A site that needs a one-letter name takes a trailing
  `# short-name: ok` with the reason.
- **Python style** (not linted here yet, so check by hand):
  - one statement per line: no `a; b`, no `if x: return` on one line;
  - `def` for a named function, never `name = lambda ...`; an inline
    `key=lambda item: ...` is fine;
  - no unused imports, unused locals or unused loop variables (name it `_`);
  - an f-string has a placeholder, otherwise it is a plain string.
- **A new check goes in `scripts/preflight.sh`**, which CI runs as is.
  Don't add a step to `.github/workflows/test.yml` that a local run would
  not repeat. Its `nix` job runs `nix flake check`, which runs preflight
  in the nix sandbox.
