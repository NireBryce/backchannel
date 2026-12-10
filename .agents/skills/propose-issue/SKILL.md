---
name: propose-issue
description: Proposes a GitHub issue for a bug in this repo's code, tooling or docs that you found while doing other work.
when_to_use: Noticing a defect unrelated to the current task, such as a doc command that fails, a rule that rejects an ordinary sentence, or a claim the code contradicts.
---

# Proposing repo bugs for the issue tracker

## Applies to

Use this skill when you are doing something else and notice a defect: a
command in a doc that does not work, a claim in `README.md` or
`style-guide.md` the code now contradicts, a false positive in a rule, or
dead code. Do not use it for something you were asked to investigate (fix
that directly and say so), or for a style opinion (no failure scenario, no
issue).

## State the cause only if you read it

A cause that came from a report, a subagent or memory is a hypothesis until
you have read the code or run the reproduction that shows it. Quote what you
read; otherwise write "likely" and say what would confirm it.

## Never a third-party repo

Every `gh issue create` here uses `--repo NireBryce/backchannel`. Filing
elsewhere, including on a consumer such as polymorph, is a separate action
under its own AGENTS.md rule: do it only when the user asks for that
specific filing in their own message. Step 3's confirmation does not count.
Feature requests (not bugs) on repos with this repo's owner have their own
standing rule: skill `suggest-features`.

## Why propose instead of just filing

Once `gh issue create` returns, the filing is public. One confirmation is
enough because closing a wrongly filed issue costs nothing.

## Steps

1. **Verify, don't recall.** Re-open the file or re-run the command.
2. **Check that it is not already tracked.** `scripts/threads.sh
   "<keywords>"`. Stop if the bug is already covered.
3. **Ask with real content**: a title, a short drafted body, and a label
   (`bug`, `documentation`, `enhancement`). Do not ask "should I file
   something?".
4. **On yes:** write the body to a file, then:

   ```sh
   gh issue create --repo NireBryce/backchannel \
     --title "..." --label bug --body-file <file>
   ```

   The body gives what is wrong, where (`file:line`), how you noticed, and a
   fix sketch if one is obvious. A rule that let a value through is
   described by what it should enforce, never by the value or the input
   shape that got past it (AGENTS.md, Working in this repo). Then a `## Risk
   and impact` section for the fix the issue asks for, on the scale in
   `CONTRIBUTING.md`. End the body with `🤖 Co-written by an LLM agent`
   (an agent cannot verify its model; the same reason as the name-only
   commit trailer). Grep the body for `owner/repo#123` before filing.
   Report the issue URL.
5. **On no:** do not file, say so.

## Calibrate

This is a small experimental tool. Propose what would mislead a consumer or
break the next session; mention minor warts in your reply.

Ported from NireBryce/nixos-configs `.agents/skills/propose-issue/SKILL.md`
(2026-12-09).
