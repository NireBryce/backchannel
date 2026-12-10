---
name: ship
description: Lands work on main through a branch, a PR, a confirmed merge and delete, the merge, and deleting the branch.
when_to_use: A bare push, ship it, land this or merge this, or any ask to get changes onto main. Never push directly to main.
---

# Landing work on main

**Needs:** bash-guards

## Applies to

Use this skill only when the ask is to get changes onto `main`: a bare
"push", "ship it", "land this", "merge this". In nixos-configs, where this
skill comes from, a session once read a bare "push" as license for a direct
push to the protected branch.

It does not apply to other git work:

| ask | what to do |
|---|---|
| "push this branch" | `git push` it. No PR, no gates. |
| "open a PR" (no merge ask) | Open it and stop. Steps 2-3 are not yours to run. |
| "commit this" | Commit. Pushing was not asked for. |
| any other branch named outright | Push directly there. |
| fork, non-`origin` remote | Ordinary push. |

If you are unsure whether an ask means `main`, ask. Assuming it does not is
the mistake this skill exists to prevent.

`main` has no branch protection or ruleset on GitHub (checked 2026-12-09),
so nothing but this flow keeps work off it: never push to it directly.

Ask one confirmation up front that covers both actions: "merge, and delete
the branch afterward?" On yes, do both in the same turn. Do not use
`--delete-branch`: it removes only the remote branch, and the flow also
needs the local branch gone and `main` checked out and pulled.

## 0. Fetch, then is it green?

Run `git fetch origin` first. Other sessions land PRs concurrently, and a
branch cut from a stale `main` makes step-2 comparisons meaningless.

Before opening a PR, run the preflight. CI (`.github/workflows/test.yml`)
runs the same script minutes later and is only a backstop. Its `nix` job
also runs `nix flake check`; run that too when the diff touches
`flake.nix` or `flake.lock`:

```sh
scripts/preflight.sh
```

**Docs-only diff.** If every changed path is a `.md` file, run
`python3 scripts/no_faces.py check` instead and report the rung as "faces
check passes". Run the full preflight for any `.py`, `.sh`, hook, settings
or workflow change, even a comment-only one.

**Multi-commit change.** Check that each commit is green on its own, in a
throwaway detached worktree:

```sh
git worktree add -q --detach <scratchpad>/wt-check <sha>
<scratchpad>/wt-check/scripts/preflight.sh
git worktree remove --force <scratchpad>/wt-check
```

## 1. Branch, push, open the PR

Never commit onto `main`. Run `git status -sb` first:

- **Dirty tree on `main`**: run `git checkout -b <branch>` and commit there.
- **Unpushed commits on local `main`** (`[ahead N]`):
  ```sh
  git branch <branch>              # keep the commits
  git status --short               # anything NOT part of those commits?
  git reset --hard origin/main
  git checkout <branch>
  ```
  Read that `git status --short` before the reset. `git branch` preserves
  only the commit; `reset --hard` destroys any other dirty state (someone
  else's uncommitted edit) with no recovery. If anything exists beyond your
  commits, stop and ask. The git-guard hook denies `reset --hard` on a dirty
  tree, and falls back to `ask` (a no-op under auto permission mode) when it
  cannot tell which repo the reset acts on, so the `git status --short` read
  stays your job. To discard edits of your own that are already in the
  branch after the user has approved, use `git stash push` then `git stash
  drop`; the guard denies `checkout --` and `restore`.

Commit with `scripts/ship.py commit`:

```sh
python3 scripts/ship.py commit [--agent <you>] -- <paths...> <<'EOF'
feat: ...
EOF
```

It requires a pathspec (a bare commit or `--amend` takes whatever is staged
now). It reads the message on stdin (a quoted heredoc, so backticks and
`$(...)` are not executed), refuses `main` and `master`, and appends
`Co-Authored-By: <agent>` (default `Claude`; name only, no model, no email)
unless the message already has one. If you committed the wrong paths, run
`git reset --soft HEAD~1`, check `git status --short`, and recommit.
`--amend` is not wrapped: use `git commit --amend -F - -- <paths...>
<<'EOF'`.

- Give the branch name and the first commit line a `feat/`, `fix/` or
  `docs/` prefix, and the first commit line `feat:`, `fix:` or `docs:` (the body
  stays what/why/verified).
- Keep each commit green. One coherent commit beats two artificial ones.
- Describe only what the commit contains, never a note or fix still to come.

Write the PR body to a file, then run:

```sh
python3 scripts/ship.py pr <body-file> [--title T]   # --edit <n> replaces an open PR's body
```

The script pushes with `-u` when the branch has no `origin/<branch>`
upstream (a branch cut from `origin/main` tracks the trunk, so a bare push
fails), then runs `gh pr create --base main --body-file`. The title
defaults to the only commit's subject; several commits need `--title`. It
refuses on `main`, and refuses a body missing the disclosure line at the top
or containing a kaomoji or text face. The body goes in a file because
backticks in an inline `--body` are executed.

The body follows `.github/PULL_REQUEST_TEMPLATE.md`'s headings: what
changed, why, what was verified, what was left alone. Below those, the
"Choices I made that the user didn't ask for" list if there is one, then a
"Related documents, concepts and research" section for anything relevant
you already ran into (AGENTS.md, "Before calling it done"). For a
security-relevant change, the body and commit messages state what is now
enforced, never what got past the old version (AGENTS.md, "Working in this
repo"). Say in the body when the change alters the line format, a command's
output or what a rule accepts: vendored copies do not follow on their own.

End the body with `## Risk and impact`, on the scale in `CONTRIBUTING.md`.

Put `🤖 Co-written by an LLM agent` at the top (before "What changed"). An
agent cannot verify its model or harness, so the line names neither. A
harness footer at the bottom is fine, but an agent's email address stays
out of the body.

## 2. Preview, then ask

Read back what landed instead of recalling it. The gate is `ready`:

```sh
python3 scripts/ship.py ready <n>
```

It waits for CI (`gh pr checks --watch`; minutes, and required), then
checks that:

- the PR is open and not a draft
- `mergeStateStatus` is `CLEAN` (`mergeable` only means no conflicts)
- the base is `main`
- the head is in this repo and is neither a protected branch nor the base
  (`land` deletes the head by name)
- there is a head commit (`headRefOid`) to pin the merge to

It prints the title, URL, stats, the commit list, the merge method (one
commit uses `--rebase`, more use `--merge`: their messages carry real
reasoning, and squashing flattens it), the head commit, and the exact
`land` command to run with that head.

**NOT READY** means do not ask; fix what it names. For a red check, run
`gh run view <run> --log-failed`, fix, push, and re-run. If
`scripts/preflight.sh` passed locally, the step it missed belongs in
preflight too.

**READY**: show that summary, head commit included, and ask the one
combined question.

**No**: leave the PR open, say so, and stop. Do not merge, close, delete, or
clean up.

## 3. Merge, then delete — on yes only

```sh
python3 scripts/ship.py land <n> --head <oid>   # the command ready printed
```

`--head` is required. It is the head commit the user saw, so a push between
the ask and the land is never merged unseen: `land` refuses, and you gate
and ask again. The script:

1. re-runs the gate, and refuses if it fails or if the PR head is no longer
   `<oid>`
2. merges with the computed method (never `--delete-branch`, pinned with
   `--match-head-commit <oid>`) and confirms `MERGED`
3. pulls `main` where this checkout has it, or checks it out first when no
   checkout has it and this one is on the PR branch. A checkout on any other
   branch is not switched; the script prints how to update `main` instead.
   From a linked worktree whose shared checkout holds `main`, it leaves that
   checkout alone and detaches this worktree.
4. deletes the local branch, and `refs/heads/<branch>` on origin if still
   there (by full ref name, so a tag of the same name is never the target)
5. runs `scripts/close-fixed.sh <n>`: a closing keyword in a PR body does
   not always close the issue, so it re-checks each one and closes the ones
   still open, with a comment saying it was a hand close

Any failure stops it and prints what is left; a failed merge deletes
nothing. Raise the failure instead of retrying silently.

**Entered the worktree with `EnterWorktree`** (skill `use-a-worktree`)?
After `land` the session is still in the detached worktree. Run
`ExitWorktree` with `action: "keep"`, then `git -C <shared checkout>
worktree remove <path>`.

**Merged outside this flow** (web UI, another session): the branch stays.
`git branch --merged` misses a rebase-merged branch, because rebasing gives
the landed commits new SHAs; compare with `git cherry origin/main <branch>`
(every line `-` means it landed) before deleting with `-D`.

Report the merge commit and the branch's fate, including anything `land`
left for you. Never report a commit range as if pushed to `main`.

## When one working tree becomes two PRs

A stacked PR is retargeted only when its base branch is deleted, not when
the base merges. Retarget before merging the base: `gh pr edit <child>
--base main`. Each PR still gets its own merge-and-delete confirmation.
Name which PR is stacked on which.

Ported from NireBryce/nixos-configs `.agents/skills/ship/` (2026-12-09), with
the trunk set to `main` and no promotion branch.
