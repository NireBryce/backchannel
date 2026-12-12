---
paths:
  - ".agents/settings.json"
  - ".agents/hooks/**"
  - ".githooks/**"
  - "tests/test_hooks.py"
---

# Agent settings, permissions and hooks

Ported from NireBryce/nixos-configs `.agents/rules/agent-config.md`
(2026-12-09), cut to the hooks this repo took.

- `.agents/settings.json`'s `permissions.allow` pre-approves a short list of
  read-only checks for every clone and agent. **Only read-only commands with
  a closed argument surface go on it**: exact commands, no wildcard that
  lets an argument reach a shell or an interpreter.
- `attribution.commit` makes Claude Code write `Co-Authored-By: Claude`.
  `.githooks/commit-msg` is the backstop (it auto-corrects only the
  `Claude <model> <email>` shape) and `scripts/check_trailers.py` in CI is
  the check that does not depend on a clone's hooks.
- `skillOverrides` turns off Claude Code's built-in `ship-local`: it takes
  the name `ship`, which hid the repo's own `.agents/skills/ship` from the
  listing in nixos-configs. The key names the built-in only.
- Every hook script under `.agents/hooks/` is wired in `settings.json`, and
  every wired script exists and is executable: `tests/test_hooks.py`
  (`Wiring`) fails otherwise. A guard's patterns and its fixtures change
  together.
- A hook never fails open silently. Without `jq` it cannot check
  anything, so it exits 0 and says so to the human (`systemMessage`) and
  to the agent (`additionalContext`); a deny there would block every Bash
  call. No `|| true` or `2>/dev/null` in a hook command in settings.json.
  The `MissingJq` and `Wiring` fixtures pin both.
- A hook's `systemMessage` reaches only the human. Anything the agent must
  read, a warning or a decision's reason, also goes in
  `hookSpecificOutput.additionalContext`.
- git-guard returns `deny` where an `ask` would not pause anything: under
  ZCode, which resolves an unattended ask to allow. It detects ZCode from
  the hook payload (camelCase `hookEventName`/`transcriptPath`). This repo
  has no `.zcode/config.json`; generate one before relying on that.
- The guards match strings. They are a nudge for an agent that means well,
  not a boundary.
- `.claude/` is a real directory. Its `settings.json`, `skills` and `rules`
  are symlinks into `.agents/`. Don't replace `.claude` itself with a
  symlink: Claude Code then refuses to create subagent worktrees.
