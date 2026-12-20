#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
. "$root/tests/git-env.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/git-context.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export GIT_CEILING_DIRECTORIES="$(pwd -P)"
mkdir project
cd project
check() {
  expected=$1
  shift
  rc=0
  "$root/scripts/git-context" "$@" > "$tmp/result" || rc=$?
  python3 - "$tmp/result" "$expected" "$rc" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
assert data["action"] == sys.argv[2], data
assert int(sys.argv[3]) == int(sys.argv[2] == "review"), data
PY
}
check local
git init -q -b master
check local
git config user.name Fixture
git config user.email test@example.invalid
git commit -qm base --allow-empty
git remote add team "$tmp/unused"
git update-ref refs/remotes/team/main HEAD
git update-ref refs/remotes/team/t3/old HEAD
git branch main
base=refs/remotes/team/main
check inspect
check review --task t3/old --base "$base"
check review --task master --base "$base"
git branch t3/existing
check review --task t3/existing --base "$base"
check review --task main --base "$base"
check review --task t3/two --base refs/remotes/origin/main
check isolate --task t3/one --base "$base"
git worktree add -q -b t3/one "$tmp/first task" "$base"
git worktree list --porcelain > "$tmp/list"
check inspect-existing --task t3/one --base "$base"
cd "$tmp/first task"
check reuse --task t3/one --base "$base"
check reuse --task t3/one --base refs/heads/master
git worktree lock "$tmp/first task"
check review --task t3/one --base "$base"
git worktree unlock "$tmp/first task"
git worktree list --porcelain | cmp - "$tmp/list"
echo pending > pending
check review --task t3/one --base "$base"
git config status.showUntrackedFiles no
check review --task t3/one --base "$base"
check isolate --task t3/two --base refs/heads/main
git worktree add -q -b t3/two "$tmp/second" main
cd "$tmp/second"
check reuse --task t3/two --base refs/heads/main
echo separate > pending
test "$(cat "$tmp/first task/pending")" = pending
git add pending
git commit -qm second
git update-ref "$base" HEAD
cd "$tmp/first task"
check review --task t3/one --base "$base"
grep -q 'base ahead' "$tmp/result"
test "$(git branch --show-current)" = t3/one
echo 'ok - isolated tasks, reuse and base checks'
