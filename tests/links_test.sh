#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
. "$root/tests/git-env.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/links.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
export GIT_CEILING_DIRECTORIES="$(cd "$tmp" && pwd -P)"
mkdir "$tmp/docs"
check() { python3 "$root/tests/check_links.py" "$tmp/docs"; }
if check 2>/dev/null; then echo 'non-Git checkout passed' >&2; exit 1; fi
git -C "$tmp/docs" init -q
touch "$tmp/docs/with space.md"
printf '%s\n' '[missing](bad.md) [good](<with space.md>)' > "$tmp/docs/read me.md"
if check 2>"$tmp/error"; then echo 'broken link passed' >&2; exit 1; fi
grep -Fq 'read me.md: bad.md' "$tmp/error"
touch "$tmp/docs/bad.md"
check
echo 'ok - link discovery'
