#!/usr/bin/env python3
"""Offline fixtures for scripts/close-fixed.sh against a fake `gh` on PATH.
The fake answers each `--json` field from environment variables, reports
every issue OPEN, and logs the issues it is asked to close. Nothing here
talks to GitHub. Stdlib only.
"""
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

CLOSE_FIXED = Path(__file__).resolve().parent.parent / "scripts" / "close-fixed.sh"

# The interpreter running the tests, not /usr/bin/env: the nix build sandbox has no /usr/bin/env.
FAKE_GH = f"#!{sys.executable}\n" + r'''import os, sys
args = sys.argv[1:]
if args[:2] == ["issue", "close"]:
    with open(os.environ["FAKE_LOG"], "a") as log:
        log.write(args[2] + "\n")
    sys.exit(0)
if args[:2] == ["issue", "view"]:
    print("OPEN")
    sys.exit(0)
field = args[args.index("--json") + 1]
answers = {"state": os.environ.get("FAKE_PR_STATE", "MERGED"), "mergeCommit": "abc123",
           "closingIssuesReferences": "", "body": os.environ["FAKE_BODY"]}
print(answers[field])
'''


class CloseFixed(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        bin_dir = Path(self.tmp.name) / "bin"
        bin_dir.mkdir()
        fake_gh = bin_dir / "gh"
        fake_gh.write_text(FAKE_GH)
        fake_gh.chmod(0o755)
        self.log = Path(self.tmp.name) / "closed"
        self.log.write_text("")
        self.env = dict(os.environ, PATH=f"{bin_dir}:{os.environ['PATH']}", FAKE_LOG=str(self.log))

    def closed_for(self, body, state="MERGED"):
        result = subprocess.run(["bash", str(CLOSE_FIXED), "9"], capture_output=True, text=True,
                                env=dict(self.env, FAKE_BODY=body, FAKE_PR_STATE=state))
        return result, self.log.read_text().split()

    def test_every_github_closing_keyword_is_read(self):
        for keyword in ("close", "closes", "closed", "fix", "fixes", "fixed",
                        "resolve", "resolves", "resolved", "Fixed", "CLOSED"):
            self.log.write_text("")
            result, closed = self.closed_for(f"{keyword} #4")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(closed, ["4"], f"{keyword!r} not read as a closing keyword")

    def test_a_mention_without_a_keyword_closes_nothing(self):
        for body in ("see #4", "refix #4", "prefixed #4", "fixing #4"):
            self.log.write_text("")
            result, closed = self.closed_for(body)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(closed, [], f"{body!r} closed an issue")

    def test_an_unmerged_pr_closes_nothing(self):
        result, closed = self.closed_for("fixes #4", state="OPEN")
        self.assertEqual(result.returncode, 1)
        self.assertEqual(closed, [])


if __name__ == "__main__":
    unittest.main()
