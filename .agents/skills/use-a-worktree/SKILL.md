---
name: use-a-worktree
description: Sets up an isolated git worktree so work doesn't happen in the shared checkout.
when_to_use: Before any task that will branch, commit, merge or check out, at the first git command that moves a branch or changes what's checked out.
---

# Working in your own worktree

**Needs:** bash-guards

## Applies to

Use a worktree the first time in a session you are about to run a git
command that changes what is checked out or what a branch points at (`git
checkout -b`, `commit`, `merge`, `branch -f`/`-d`, `git worktree`) in this
repo. Read-only work (reading files, running the tests on whatever is
checked out, grepping) does not need one.

Stay on the shared checkout when:

- The user names it or says to work there.
- The task is about its own state ("what's checked out", "clean up stray
  worktrees", continuing a branch already checked out there earlier in this
  conversation).
- You already made a worktree this conversation for the branch you are
  continuing (one per logical task or branch, not per tool call).

## Why

Two sessions that share one checkout see each other's `checkout`, commit and
`branch -d` mid-task: files revert, branches swap out, and `git branch -f`
fails because the branch is checked out in the other session's directory
(nixos-configs, 2026-08-30). A worktree has its own directory and `HEAD` and
shares the same `.git`: branches, objects, `git worktree list`, and the agent
log under the common git dir.

## How

**Subagents (Claude Code)**: pass `isolation: "worktree"` to the Agent tool.
Claude Code creates the worktree under `.claude/worktrees/` (gitignored) on
its own `worktree-agent-*` branch and removes it again if the agent changed
nothing. If the agent will ship, branch from the right base inside the agent.
This needs `.claude/` to be a real directory, not a symlink.

**Create**, based on `main`:

```sh
git -C <repo> fetch origin
git -C <repo> worktree add <scratchpad>/wt-<name> -b <branch> origin/main
```

`<scratchpad>` is the directory named in your system prompt (if none,
`/tmp`). `<branch>` is the real shipping branch (`feat/...`), not a
throwaway label; `<name>` is the branch without its prefix. Verify you are
in the worktree (`git -C <path> status -sb`) before anything state-changing.

**Claude Code: enter the worktree instead of typing its path on every
call.** The Bash tool keeps a `cd` between calls only inside the session's
working directories, and the scratchpad is outside them, so a scratchpad
worktree forces `git -C <path>` or an absolute path on each command. Create
the worktree under `.claude/worktrees/` (gitignored) instead, then switch
the session into it with the `EnterWorktree` tool (deferred: load it with
`ToolSearch` `select:EnterWorktree,ExitWorktree`), passing `path`. Do not
use `EnterWorktree name=...` for shipping work: it creates a
`worktree-<name>` branch, not the real branch off `origin/main`. A worktree
entered with `path` is not removed by `ExitWorktree`: call it with `action:
"keep"`, then remove the worktree as under Clean up. Other harnesses: use
`git -C <path>` and absolute paths.

**Already edited in the shared checkout?** Move the edits instead of
committing there. Do this only when every dirty path is yours: run `git
status --short` first, and if anything else is dirty, stop and ask.

```sh
git diff > <scratchpad>/move.patch      # tracked edits; `git add -N` a new file first
git -C <repo> worktree add <scratchpad>/wt-<name> -b <branch> origin/main
git -C <scratchpad>/wt-<name> apply <scratchpad>/move.patch
```

Then clear the shared copies. The git guard denies `git checkout --
<paths>` and `git restore` on a dirty tree, even after the user has approved
the discard, because it cannot see that approval. The route it allows is
stashing: `git stash push -m "<what>"`, then `git stash drop` (the drop is
permanent; the patch file and the worktree still hold the edits).

**Check a commit without touching a branch pointer** (ship step 0, each
commit of a multi-commit PR): use `--detach` instead of `-b`.

**Hooks caveat**: a git hook that runs `git` from a cwd other than the
worktree top must use `git -C "$repo_root" ...` with a repo-root-relative
path. In a linked worktree git exports `GIT_DIR` alone into the hook's
environment, so `cd` plus an absolute path is resolved against the wrong
root (nixos-configs, 2026-09-02).

**Clean up** when shipped or abandoned:

```sh
git worktree remove --force <path>
```

`git branch -d` fails ("used by worktree at ...") until the worktree is
removed, so remove the worktree first, then the branch. `scripts/ship.py
land` does this from inside the worktree: it detaches the worktree at
`origin/main` and deletes the branch; you then remove the detached
worktree.

`git worktree list` shows what is outstanding (the SessionStart hook prints
it). Check it at session start for orphans, and do not remove an
unrecognized one without checking (`git -C <path> status`, its mtime): it
may belong to a live session.

## See also

`AGENTS.md` "Working in this repo"; skill `ship` step 0.

Ported from NireBryce/nixos-configs `.agents/skills/use-a-worktree/SKILL.md`
(2026-12-09), without its `worktree.py` helper.
