#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
python3 - "$root/scripts/heavy" <<'PY'
import atexit
import os
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path

heavy = sys.argv[1]
tmp = Path(tempfile.mkdtemp(prefix="heavy test."))
WORKERS = ("PYTEST_XDIST_AUTO_NUM_WORKERS", "CARGO_BUILD_JOBS", "RUST_TEST_THREADS", "NEXTEST_TEST_THREADS")
clean = {k: v for k, v in os.environ.items() if k not in (*WORKERS, "HEAVY_SLOTS", "HEAVY_SLOT_PID")}
clean["XDG_STATE_HOME"] = str(tmp / "state")
started = []


@atexit.register
def finish():
    """Also after a failure: no command of this test outlives it."""
    for process in started:
        if process.poll() is None:
            process.terminate()
        try:
            process.wait(timeout=10)
        except subprocess.TimeoutExpired:
            process.kill()
    shutil.rmtree(tmp, ignore_errors=True)


def start(*args, **env):
    process = subprocess.Popen([sys.executable, heavy, *args], env=dict(clean, **env), text=True,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    started.append(process)
    return process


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


def path(name):
    return shlex.quote(str(tmp / name))


# Bounded: what a failed test leaves behind must end by itself.
LOOP = "n=0; while [ $n -lt 600 ] && [ ! -e {go} ]; do sleep 0.05; n=$((n + 1)); done"


def holder(name, *args):
    """A command that holds its slot until the file `name`.go appears."""
    # Scripts reuse low descriptors; that must not free the slot.
    close = "exec " + " ".join(f"{number}>&-" for number in range(3, 10))
    script = f"{close}; touch {path(name + '.up')}; {LOOP.format(go=path(name + '.go'))}"
    process = start(*args, "--", "sh", "-c", script)
    wait_until((tmp / f"{name}.up").exists, name)
    return process


def release(name, process):
    (tmp / f"{name}.go").touch()
    process.communicate(timeout=30)


# The command keeps its output, arguments and exit code.
expect(run("--", "sh", "-c", 'echo "$1"; exit 7', "sh", "a b") == (7, "a b\n", ""), "exit code and output")
expect(run("--", "sh", "-c", "kill -TERM $$")[0] == -signal.SIGTERM, "killed command")
expect(run("--", "sh", "-c", "kill -PIPE $$; echo ignored")[:2] == (-signal.SIGPIPE, ""), "SIGPIPE as without heavy")
expect(run("--", str(tmp / "missing"))[0] == 127 and run("--", str(tmp))[0] == 126, "command that cannot run")
for wrong in ((), ("--slots", "0", "--", "true"), ("--wait-max", "nan", "--", "true")):
    expect(run(*wrong)[0] == 2, "usage", wrong)

# Two slots by default; the third waits, says who holds them, and enters when one ends.
one, two = holder("one"), holder("two")
code, out, err = run("--wait-max", "0", "--", "echo", "ran")
expect((code, out) == (75, ""), "third waits", (code, out, err))
expect(f"pid {one.pid}," in err and f"pid {two.pid}," in err, "names the holders", err)
with open(tmp / "third.err", "w") as third_err:
    third = subprocess.Popen([sys.executable, heavy, "--", "echo", "ran"], env=clean, text=True,
                             stdout=subprocess.PIPE, stderr=third_err)
started.append(third)
wait_until(lambda: "waiting" in (tmp / "third.err").read_text(), "announces the wait")
release("one", one)
expect(third.communicate(timeout=30)[0] == "ran\n" and third.returncode == 0, "third enters")
release("two", two)

# A slot that frees up after the deadline is too late.
late = holder("late", "--slots", "1")
with open(tmp / "deadline.err", "w") as deadline_err:
    waiter = subprocess.Popen([sys.executable, heavy, "--slots", "1", "--wait-max", "0.1", "--", "echo", "ran"],
                              env=clean, text=True, stdout=subprocess.PIPE, stderr=deadline_err)
started.append(waiter)
wait_until(lambda: (tmp / "deadline.err").read_text(), "waits until the deadline")
time.sleep(0.2)
release("late", late)
expect((waiter.communicate(timeout=30)[0], waiter.returncode) == ("", 75), "does not start after the deadline")

# A dead holder frees its slot, and so does one whose command left a process behind.
killed = holder("killed", "--slots", "1")
killed.kill()
killed.wait()
expect(run("--slots", "1", "--wait-max", "5", "--", "true")[0] == 0, "slot of a killed holder")
start("--slots", "1", "--", "sh", "-c", f"({LOOP.format(go=path('left.go'))}; touch {path('left.end')}) >/dev/null 2>&1 &").wait(timeout=10)
expect(run("--slots", "1", "--wait-max", "0", "--", "true")[0] == 0, "slot after a leftover process")
expect(not (tmp / "left.end").exists(), "the leftover process was still running")
(tmp / "left.go").touch()

# Stopping works as without heavy: one signal, once. A second one would interrupt
# the cleanup, whether it goes to the process or, like `timeout`, to its group.
stopping = []
for number in (signal.SIGTERM, signal.SIGHUP):
    for wrapper in ((), (heavy, "--")):
        for stop in (os.kill, os.killpg):
            label = f"{number.name}-{len(wrapper)}-{stop.__name__}"
            script = f"trap 'sleep 0.3 && touch \"$1\"; exit 9' TERM HUP; touch {path(label + '.up')}; {LOOP.format(go=path('never'))}"
            process = subprocess.Popen([sys.executable, heavy, "--slots", "8", "--", *wrapper, "sh", "-c", script, "sh",
                                        str(tmp / f"{label}.clean")], env=clean, start_new_session=True, stderr=subprocess.DEVNULL)
            started.append(process)
            stopping.append((label, process, stop, number))
for label, process, stop, number in stopping:
    wait_until((tmp / f"{label}.up").exists, label)
    stop(process.pid, number)
for label, process, *_ in stopping:
    expect(process.wait(timeout=30) == 9 and (tmp / f"{label}.clean").exists(), "the command cleans up", label)

# What the caller ignores, as `nohup` does, stays ignored in the command.
ignoring = subprocess.run(["sh", "-c", 'trap "" HUP; exec "$@"', "sh", sys.executable, heavy, "--",
                           "sh", "-c", "kill -HUP $$; echo survived"], env=clean, text=True, capture_output=True, timeout=30)
expect(ignoring.stdout == "survived\n", "keeps ignored signals ignored", ignoring)

# Nested use does not wait for itself. What outlives its holder takes turns again.
nested = ("--slots", "1", "--wait-max", "0", "--")
expect(run("--slots", "1", "--", heavy, *nested, "echo", "in")[:2] == (0, "in\n"), "nested")
busy = holder("busy", "--slots", "1")
expect(run(*nested, "true", HEAVY_SLOT_PID=str(killed.pid))[0] == 75, "slot of a holder that already ended")
release("busy", busy)

# Workers fit in one slot unless the caller chose.
show = ("--slots", "2", "--", "sh", "-c", "echo " + " ".join(f"${name}" for name in WORKERS))
cores = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else os.cpu_count()
share = str(max(1, cores // 2))
expect(run(*show)[1].split() == [share] * 4, "share of cores")
expect(run(*show, CARGO_BUILD_JOBS="3")[1].split() == [share, "3", share, share], "caller's own value")

# Without a usable folder the command does not start, and says why.
(tmp / "file").touch()
code, out, err = run("--", "echo", "ran", XDG_STATE_HOME=str(tmp / "file"))
expect((code, out) == (75, "") and "not started" in err, "unusable folder", (code, out, err))
gone = subprocess.run(["sh", "-c", 'mkdir "$1" && cd "$1" && rmdir "$1" && shift && exec "$@"', "sh", str(tmp / "gone"),
                       sys.executable, heavy, "--", "echo", "ran"], env=clean, text=True, capture_output=True, timeout=30)
expect(gone.stdout == "ran\n", "from a deleted folder", gone)
print("heavy: ok")
PY
