#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
python3 - "$root/scripts/delivery-check" <<'PY'
import json
import subprocess
import sys

head, base, newer = "a"*40, "b"*40, "c"*40
snapshot = dict(repo="example/demo", pr=7, target="main", head=head, base=base)
ci = dict(**snapshot, status="success", run="run-1")
review = dict(**snapshot, status="completed", verdict="pass", independent=True,
              reviewer="reviewer-1", evidence="review-1")
opened = dict(**snapshot, state="open", ci=ci, review=review, mergeable=True, draft=False)
merged = dict(opened, state="merged", merge_sha=newer, root="behind-clean",
              owner="agent", worktree="clean-integrated-idle")
scope = ["--repo", snapshot["repo"], "--pr", "7", "--target", "main", "--head", head, "--base", base]

def check(data, expected, *args, rc=0):
    p = subprocess.run([sys.argv[1], *args], input=json.dumps(data), text=True, capture_output=True)
    if p.returncode != rc or json.loads(p.stdout) != expected:
        sys.exit(f"{args} expected {expected}/{rc}, got {p.returncode} {p.stdout} {p.stderr}")

check({}, ["stage"])
check(opened, ["stage"])
check(opened, ["await-merge-permission"], "draft", *scope)
check(opened, ["merge"], "merge", *scope)
check(dict(opened, draft=True), ["mark-ready"], "merge", *scope)
check(dict(opened, mergeable=False), ["check-mergeability"], "merge", *scope, rc=1)
for changes, expected in [
    ({"head":newer}, "snapshot-mismatch"), ({"repo":"other/repo"}, "snapshot-mismatch"),
    ({"target":"other"}, "snapshot-mismatch"),
    ({"ci":dict(ci, run="reviewer-disabled")}, "check-ci"),
    ({"ci":dict(ci, target="other")}, "check-ci"),
    ({"review":dict(review, target="other")}, "check-review"),
    ({"pr":3}, "snapshot-mismatch"), ({"base":newer}, "snapshot-mismatch"),
    ({"ci":None}, "check-ci"), ({"ci":dict(ci, status="failure")}, "check-ci"),
    ({"ci":dict(ci, status="pending")}, "check-ci"), ({"ci":dict(ci, head=newer)}, "check-ci"),
    ({"review":None}, "check-review"), ({"review":dict(review, base=newer)}, "check-review"),
    ({"review":dict(review, head=newer)}, "check-review"),
    ({"review":dict(review, reviewer="reviewer-disabled")}, "check-review"),
    ({"review":dict(review, independent="true")}, "check-review"),
    ({"review":dict(review, verdict="changes-requested")}, "check-review"),
    ({"review":dict(review, status="partial")}, "check-review"),
    ({"review":dict(review, evidence="  Reviewer-Disabled  ")}, "check-review"),
    ({"review":dict(review, evidence="reviewer-disabled")}, "check-review"),
    ({"review":dict(review, evidence="")}, "check-review"), ({"state":"closed"}, "check-pr")]:
    check(dict(opened, **changes), [expected], "merge", *scope, rc=1)

check(merged, ["keep-root", "keep-worktree"], "draft", *scope)
close = ["merge", *scope, "--sync", "--cleanup"]
check(merged, ["fast-forward", "remove-worktree"], *close)
check(dict(merged, merge_sha=None), ["check-pr"], *close, rc=1)
for unsafe in ("dirty", "diverged", "in-use", None):
    check(dict(merged, root=unsafe, worktree=unsafe), ["keep-root", "keep-worktree"], *close)
for owner in ("t3", None):
    check(dict(merged, owner=owner, root="current"), ["root-current", "keep-worktree"], *close)
for data in ('{"state":"open","state":"merged"}', '{'):
    p = subprocess.run([sys.argv[1], "merge", *scope], input=data, text=True, capture_output=True)
    if p.returncode != 2 or p.stdout:
        sys.exit("malformed evidence accepted")
check(dict(merged, merge_sha="0"*40), ["check-pr"], *close, rc=1)
check(dict(opened, scope="merge", sync=True), ["stage"])
check(dict(merged, root="diverged", owner="t3"), ["keep-root","keep-worktree"], *close)
print("ok - delivery authority, snapshot and closure")
PY
