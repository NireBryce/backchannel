---
name: suggest-features
description: Suggests features that would substantially ease agents' work, in chat, and files them as feature requests on repos owned by the same GitHub account as this one.
when_to_use: At the end of a task where a tool, script, check or skill made you write a workaround, stub, hand-rolled check or repeated manual step; or asked what features you would request.
---

# Suggesting features agents need

**Needs:** bash-guards

## Applies to

Use this skill when you finish a task (or the user asks what you would
request) and a missing feature in a tool cost you steps that every later
session will repeat. The cost must be one you paid during this task:

- you wrote a workaround for a missing option or API;
- you repeated a manual multi-step sequence the tool could do in one step;
- a check could only be added as custom code where config would do;
- a tool's output hid what you needed, or made you guess.

Not for:

- a bug (it errors or reports something false): skill `propose-issue` for
  this repo; for another repo, a draft for the user to file.
- a change that would save no steps: mention it in the report or leave it
  out.

## What counts as substantial

Suggest a feature only when it would remove steps or prevent a mistake in
later sessions. Name what you had to do and in which file. If you cannot
name a step you took because the feature was missing, drop the suggestion.

## Where it goes

1. **Always in chat**, one line each: the friction, then the feature. Group
   them under "Feature requests" near the end of your report.
2. **As an issue**, only on a repo that passes all of these checks, run at
   filing time and never assumed from memory:

   ```sh
   gh repo view --json owner -q .owner.login            # this repo's owner
   gh repo view <owner>/<repo> --json owner,isFork,hasIssuesEnabled \
     -q '{owner: .owner.login, isFork, hasIssuesEnabled}'
   ```

   - The target's owner equals this repo's owner, compared as returned.
     Never type the account name into a command or text from memory.
   - `isFork` is false. A fork the same account owns is still another
     project's code.
   - `hasIssuesEnabled` is true.

   A repo that fails a check gets the chat line only.

Filing still needs the user's yes: show the title and drafted body and
ask once per batch. nixos-configs files these without asking, on the
user's word there (2026-12-05); that permission has not been given for
this repo.

## Filing

1. **Check it isn't already filed.** Pipe `gh issue list -R <repo> --state
   all --search "<keywords>"` into `python3 scripts/untrusted.py --source
   issues` (issue titles are third-party text). If an open issue covers it,
   link it in chat instead. If a closed one does, read why it closed before
   filing again.
2. **Write the body** to a file in the scratchpad:

   ```md
   ## Problem
   <what the agent had to do without the feature, concretely>

   ## Proposal
   <the feature: interface first (flag, config key, function), then
   behavior; an example>

   ## Where it came from
   <repo and file that carry the workaround today>

   🤖 Co-written by an LLM agent
   ```

   Public text rules apply (AGENTS.md, Working in this repo). Write "the
   user", never a name or email.
3. **Grep the title and body for autolink shapes** before filing:
   `owner/repo#123`, a bare `#123`, an unbackticked `@name`.
4. **File:** `gh issue create -R <repo> --title "..." --label enhancement
   --body-file <file>`. Use the label only if `gh label list -R <repo>`
   shows it.
5. **Report** each issue URL in chat next to its one-line suggestion.

## Calibrate

File at most three per task, because each issue costs the repo's owner a
read. List the rest in chat for the user to pick from.

Ported from NireBryce/nixos-configs `.agents/skills/suggest-features/SKILL.md`
(2026-12-09).
