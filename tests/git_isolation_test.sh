#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)

# Build the decoy independently of the environment cleanup under test.
python3 - "$root" <<'PY'
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

root = Path(sys.argv[1])
with tempfile.TemporaryDirectory(prefix="git isolation ") as directory:
    tmp = Path(directory).resolve()
    env = dict(PATH=os.environ["PATH"], HOME=str(tmp), TMPDIR=str(tmp),
               GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull)
    repo = tmp / "caller"
    repo.mkdir()

    def git(*args):
        return subprocess.check_output(["git", *args], cwd=repo, env=env)

    git("init", "-q", "-b", "main")
    git("config", "user.name", "Caller")
    git("config", "user.email", "caller@example.invalid")
    git("commit", "-qm", "original", "--allow-empty")
    (repo / "pending").write_text("staged work")
    git("add", "pending")
    meta = repo / ".git"

    def snapshot():
        return (git("rev-parse", "HEAD"), git("show-ref", "--head"),
                (meta / "config").read_bytes(), (meta / "index").read_bytes())

    before = snapshot()

    def run(script, **extra):
        inherited = dict(env, GIT_DIR=str(meta), **extra)
        result = subprocess.run(["sh", script], cwd=tmp, env=inherited)
        if snapshot() != before:
            sys.exit(f"{script.name} changed the calling repository")
        result.check_returncode()

    run(root / "tests/git_context_test.sh")
    overrides = dict(GIT_WORK_TREE=str(repo), GIT_INDEX_FILE=str(meta / "index"),
                     GIT_COMMON_DIR=str(meta), GIT_CONFIG_COUNT="1",
                     GIT_CONFIG_KEY_0="user.name", GIT_CONFIG_VALUE_0="Injected")
    run(root / "tests/links_test.sh", **overrides)

    # Exercise the actual launcher without recursively running the entire suite.
    (tmp / "scripts").mkdir()
    (tmp / "tests").mkdir()
    launcher = tmp / "scripts/test"
    shutil.copyfile(root / "scripts/test", launcher)
    shutil.copyfile(root / "tests/git-env.sh", tmp / "tests/git-env.sh")
    (tmp / "tests/probe_test.sh").write_text(
        'set -eu\nfor key in $(git rev-parse --local-env-vars); do\n'
        '  if printenv "$key" >/dev/null; then echo "leaked $key" >&2; exit 1; fi\ndone\n'
        'git init -q isolated\ngit -C isolated config user.name Fixture\n'
    )
    run(launcher, **overrides)
print("ok - inherited Git environment leaves caller untouched")
PY
