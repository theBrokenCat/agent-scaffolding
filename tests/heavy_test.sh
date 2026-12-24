#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
python3 - "$root/scripts/heavy" <<'PY'
import atexit
import os
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path

heavy = sys.argv[1]
tmp = Path(tempfile.mkdtemp())
atexit.register(shutil.rmtree, tmp, ignore_errors=True)
clean = {k: v for k, v in os.environ.items()
         if k not in ("HEAVY_SLOTS", "HEAVY_SLOT_HELD", "PYTEST_XDIST_AUTO_NUM_WORKERS", "CARGO_BUILD_JOBS")}
clean["XDG_STATE_HOME"] = str(tmp / "state")


def start(*args, **env):
    return subprocess.Popen([sys.executable, heavy, *args], env=dict(clean, **env), text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE)


def run(*args, **env):
    process = start(*args, **env)
    out, err = process.communicate(timeout=30)
    return process.returncode, out, err


def expect(condition, label, detail=""):
    if not condition:
        sys.exit(f"FAIL {label} {detail}")


def wait_until(ready, label):
    deadline = time.monotonic() + 20
    while not ready():
        expect(time.monotonic() < deadline, label, "timed out")
        time.sleep(0.02)


def holder(name, *args):
    """A command that holds its slot until the file `name`.go appears."""
    script = f'touch "{tmp}/{name}.up"; while [ ! -e "{tmp}/{name}.go" ]; do sleep 0.05; done'
    process = start(*args, "--", "sh", "-c", script)
    wait_until((tmp / f"{name}.up").exists, name)
    return process


def release(name, process):
    (tmp / f"{name}.go").touch()
    process.communicate(timeout=30)


# The command keeps its output, arguments and exit code.
expect(run("--", "sh", "-c", 'echo "$1"; exit 7', "sh", "a b") == (7, "a b\n", ""), "exit code and output")
expect(run("--", "sh", "-c", "kill -TERM $$")[0] == 143, "killed command")
expect(run("--", str(tmp / "missing"))[0] == 127, "missing command")
expect(run()[0] == 2 and run("--slots", "0", "--", "true")[0] == 2, "usage")

# Two slots run together; the third waits, says who holds them, and enters when one ends.
one, two = holder("one"), holder("two")
code, out, err = run("--wait-max", "0", "--", "echo", "ran")
expect((code, out) == (75, ""), "third waits", (code, out, err))
expect(f"pid {one.pid}" in err and f"pid {two.pid}" in err, "names the holders", err)
third = start("--", "echo", "ran")
expect("waiting" in third.stderr.readline(), "announces the wait")
release("one", one)
expect(third.communicate(timeout=30)[0] == "ran\n" and third.returncode == 0, "third enters")
release("two", two)

# A dead holder frees its slot, and so does one whose command left a process behind.
killed = holder("killed", "--slots", "1")
killed.kill()
killed.wait()
(tmp / "killed.go").touch()
expect(run("--slots", "1", "--wait-max", "5", "--", "true")[0] == 0, "slot of a killed holder")
start("--slots", "1", "--", "sh", "-c", "sleep 20 >/dev/null 2>&1 &").wait(timeout=10)
expect(run("--slots", "1", "--wait-max", "0", "--", "true")[0] == 0, "slot after a leftover process")

# A stop request reaches the command, which can still clean up.
script = f'trap "touch {tmp}/cleaned; exit 9" TERM; touch {tmp}/trap.up; while :; do sleep 0.05; done'
stopped = start("--", "sh", "-c", script)
wait_until((tmp / "trap.up").exists, "trap")
stopped.send_signal(signal.SIGTERM)
expect(stopped.wait(timeout=30) == 9 and (tmp / "cleaned").exists(), "forwards SIGTERM")

# Nested use does not wait for itself, and workers fit in one slot unless the caller chose.
expect(run("--slots", "1", "--", heavy, "--slots", "1", "--wait-max", "0", "--", "echo", "in")[:2] == (0, "in\n"), "nested")
show = ("--slots", "2", "--", "sh", "-c", 'echo "$PYTEST_XDIST_AUTO_NUM_WORKERS $CARGO_BUILD_JOBS"')
share = max(1, (os.cpu_count() or 1) // 2)
expect(run(*show)[1] == f"{share} {share}\n", "share of cores")
expect(run(*show, PYTEST_XDIST_AUTO_NUM_WORKERS="3")[1] == f"3 {share}\n", "caller's own value")
print("heavy: ok")
PY
