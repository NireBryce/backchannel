#! /usr/bin/env bash
# Has this already been seen? One command instead of a grep and a `gh`
# call someone has to remember to run.
#
#   scripts/threads.sh <term> [<term> ...]
#
# Several terms are joined with spaces and searched as one phrase; run it
# once per term to search for each separately.
#
# Checks, in order: this repo's GitHub issues, open and closed, then the
# markdown files at the repo root and under .agents/ (README, the style
# guide, stage-2.md, history.md, AGENTS.md, skills, rules). Run it before
# reproducing or diagnosing a reported symptom, and before filing anything
# new (skills investigate-bug and propose-issue).
#
# Ported from NireBryce/nixos-configs `flake/scripts/threads.sh`
# (2026-12-09, at fce92a56), where a bug already written up was diagnosed
# again from scratch two days later because nobody searched first.
set -euo pipefail

if (($# == 0)); then
    echo "usage: threads.sh <term> [<term> ...]" >&2
    exit 2
fi

repo_root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"

term=$*

echo "=== GitHub issues (NireBryce/backchannel) ==="
if command -v gh > /dev/null; then
    # Issue titles are written by whoever can file or comment, so they go
    # through the sanitise-and-fence filter. Titles only: `gh issue list`
    # prints no bodies, and none are added here.
    gh issue list --repo NireBryce/backchannel --search "$term" --state all 2>&1 \
        | python3 "$repo_root/scripts/untrusted.py" --source github-issues \
        || echo "(gh issue list failed -- not authenticated? check by hand)"
else
    echo "(gh not installed -- skipping)"
fi

echo
echo "=== *.md at the root and under .agents/ ==="
# Built from paths that exist: grep exits non-zero on a missing path even
# when another path matched, and under `set -e` that hides real hits.
search_paths=()
for path in ./*.md .agents; do
    [[ -e "$path" ]] && search_paths+=("$path")
done
if ! grep -rlin --include='*.md' -e "$term" "${search_paths[@]}" 2> /dev/null; then
    echo "(no matches)"
fi
