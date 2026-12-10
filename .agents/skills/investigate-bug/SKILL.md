---
name: investigate-bug
description: Checks whether a reported bug or symptom is already a tracked thread before you investigate it.
when_to_use: Someone reports an error, crash, false positive or odd behavior in the agent log or its tooling, before reproducing or diagnosing it.
---

# Checking before investigating

## Applies to

Use when someone reports an error, crash, a rule rejecting an ordinary
sentence, or other odd behavior, and you are about to reproduce or diagnose
it. Run this first. It does not cover:

- deciding whether to write up something you already found (`propose-issue`,
  the filing side);
- a report where the user already points at the specific cause or file.

## Why

In nixos-configs (2026-08-24) a bug already diagnosed and written up two days
earlier was diagnosed again from scratch, at a cost of hours, because nobody
searched first. A prose instruction to check first did not make the check
happen, so it is a triggered skill.

## Steps

1. **Search before reproducing.** Run `scripts/threads.sh "<keywords>"` with
   a few guesses from the report's wording (symptom, error text, command).
   It searches this repo's GitHub issues and the markdown at the root and
   under `.agents/`. The known limits are listed in `README.md`'s "What it
   does not do": a report that matches one is the documented behaviour, not
   a new bug.
2. **On a hit, read it fully** and resume where it left off (untested fix,
   open question). If it is stale or wrong, fix that record instead of
   starting a parallel investigation.
3. **With no hit, reproduce for real** in a throwaway git repo with the
   exact command, not from reading the source. A vendored copy may be older
   than this repo: compare it with `agent_log.py` here before blaming the
   current code. After diagnosing, record it: file or track it with
   `propose-issue`, and fix any doc that stated the wrong behaviour with
   `docs-sync`.
4. **State "fixed" and "verified" precisely** (AGENTS.md, "Before calling it
   done"). A fix with passing unit tests is *in the tree*; it is fixed for a
   consumer only once it was run from one. Say which in the issue.

See also: `propose-issue`, `docs-sync`, `scripts/threads.sh`.

Ported from NireBryce/nixos-configs `.agents/skills/investigate-bug/SKILL.md`
(2026-12-09).
