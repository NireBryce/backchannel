---
name: fact-hygiene
description: Keeps facts, dated snapshots, cross-references and copied values from going stale when you write them.
when_to_use: Writing a claim about live state or an external system, a status as of a date, a comment asserting something about other code, or a count or version copied from another file.
---

# Writing facts without them going stale

## Applies to

1. **A specific, checkable fact about an external system** (GitHub settings,
   a consumer repo, a harness's behaviour): a setting, a version, or
   "confirmed working", stated with more confidence than you observed this
   session.
2. **A "status as of `<date>`" snapshot** asserting current mutable state
   (is `main` protected? does polymorph vendor the latest copy?). The date
   reads as freshly checked, and nothing re-verifies it.
3. **A cross-reference stated as a current fact** in a comment or doc ("X
   and Y both do Z"). A later rename or removal cannot know the comment
   exists.
4. **A derived fact that a command or the cited file already answers**: a
   count of tests, files, rules or skills; a line count; a copied config
   value. Nothing re-derives it when the source changes.

**Not this skill; write freely:**

- Design rationale (why, trade-offs, rejected alternatives).
- **Event dates** ("on `<date>` X happened/was decided"). A past event
  cannot go stale. Test: does the sentence describe something that
  happened, or assert something currently true?
- Plans, hypotheses and open questions, labeled as such.
- Plain comments describing what the code in front of you does.

## Why

Once a claim is phrased as settled, it stops looking checkable and gets
copied. In nixos-configs (2026-09-03) three docs said two secrets had no
value days after both were set, and a share was described as "dedicated"
from an old comment about a different mount; each spread to other pages
before anything contradicted it.

## The rule

- **Cat 1:** state only what you observed this session by a named method
  (command output, file read). Give everything else a qualifier
  (`UNVERIFIED`, `not confirmed live`, `assumed from ...`) in the same
  sentence, not in a separate caveat that a trim can drop.
- **Cat 2:** a date records when someone last checked; it does not
  guarantee freshness. Re-derive anything checkable now. If you cannot,
  write "last checked `<date>`, unconfirmed since".
- **Cat 3:** a name in a comment is a live pointer that can dangle. When
  removing or renaming a name, grep for it across the whole repo.
- **Cat 4:** do not record it. Replace it with a pointer (the file, the
  command that prints it), or name the items and drop the number. Keep a
  number only when it is the rule itself ("1-200 characters"), part of a
  dated incident or trial record (`history.md`'s table), a PR, issue or
  commit reference, or an interface a user types.

## Preventing it

1. For each specific noun in a claim, name the command or artifact from
   this session that showed it. Otherwise mark it inferred, or omit it.
2. Do not fuse two separately true facts into one unobserved claim.
3. Before copying forward a "status as of" line, check whether the fact
   could have changed, and check it if you can.
4. If you cannot check (no access), do not guess and do not stamp today's
   date. Write the open question down, or ask.
5. Precision or a date beyond what you checked is a liability: the vaguer
   true statement outlives the sharper false one.

## When a claim turns out wrong

1. `grep -rn "<old claim>" .` — dated-sounding claims get copied more than
   obviously uncertain ones.
2. Fix every copy in the same change (`docs-sync`), and correct the
   confidence as well as the content.
3. If a comment recorded why the wrong claim was believed, keep it.

## See also

`docs-sync`; `git-archaeology` (finding the commit behind a date).

Ported from NireBryce/nixos-configs `.agents/skills/fact-hygiene/SKILL.md`
(2026-12-09).
