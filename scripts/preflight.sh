#!/usr/bin/env bash
# Everything CI checks, in one command, cheapest first. CI runs this script
# itself, so a green local run is what CI will see. The trailer check is
# the one exception: it needs the PR's commit range, so CI runs it as its
# own step (.github/workflows/test.yml).
#
#   scripts/preflight.sh
#
# Runs every step and reports each one; exits non-zero if any failed.
set -uo pipefail
repo_root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"

failed=()
step() {
    local name=$1
    shift
    echo "=== $name"
    if ! "$@"; then
        failed+=("$name")
    fi
}

# One file per `bash -n`: given several, it checks the first and reads the
# rest as that script's arguments.
bash_syntax() {
    local file status=0
    for file in .githooks/commit-msg .githooks/pre-commit .agents/hooks/*.sh scripts/*.sh; do
        bash -n "$file" || status=1
    done
    return "$status"
}

step "bash syntax" bash_syntax
step "no faces" python3 scripts/no_faces.py check
step "short names" python3 scripts/short_names.py check
step "unit tests" python3 -m unittest discover -s tests

echo
if [ "${#failed[@]}" -gt 0 ]; then
    echo "preflight FAILED: ${failed[*]}"
    exit 1
fi
echo "preflight ok"
