---
name: git-archaeology
description: Finds the commit that added, changed or removed something when the file has since been renamed or moved.
when_to_use: Asked when something was removed, git log on a file's current path comes back empty, or about to conclude no commit ever touched it.
---

# Finding a change in git history despite renames

## Applies to

Use this skill when you need the commit behind a date or claim, and `git
log` scoped to the file's current path returns nothing. Also use it before
concluding "no commit ever touched this": an empty result usually means the
pathspec is wrong, not that the history is empty.

The agent log was built in polymorph's `prototypes/agent-log/` and moved
here (`d692517`), so its early history is in polymorph under other paths,
not in this repo at all. A question about why a rule exists may need
`git -C <polymorph checkout> log` as well.

## The issue

`git log -- <path>` (and pickaxe `-S`/`-G` given a pathspec) matches only
commits where that exact path changed; `old/dir/file.py` does not match
`file.py`. An empty result means "nothing changed this path under this
name", which is easy to misread as "never happened".

## Steps

1. **Pick a needle that existed verbatim where you expect the change**: a
   removed line's own words, as distinctive as you can make it.
2. **Search across renames, not paths:**
   ```sh
   git log --all --format='%h %cs %s' -S '<needle>' -- '*agent_log.py'
   ```
   In a bare wildcard pathspec, `*` crosses directory separators, so
   `'*agent_log.py'` matches every path the file has lived at. A
   distinctive needle can drop the pathspec entirely.
3. **Read `%cs`; do not pre-scope with `--since`/`--until`.** Cite the
   committer date: a rebase merge keeps the author date of when the change
   was written, and the committer date is when it landed.
4. **Verify the hit.** A pickaxe hit means the needle's count changed in
   that commit (a moved line counts), not that it is the commit you want.
   Run `git show <hash> -- '*<name>'` and read the removed lines.
5. **Record hash and date together.** The hash keeps the claim checkable
   after the next rename.

## See also

`fact-hygiene`: where these hashes get recorded.

Ported from NireBryce/nixos-configs `.agents/skills/git-archaeology/SKILL.md`
(2026-12-09).
