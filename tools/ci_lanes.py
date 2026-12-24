#!/usr/bin/env python3
"""Runs tools/verify.sh steps side by side on one CI machine and prints one table.

Usage:
    python3 -I tools/ci_lanes.py --steps=a,b,c [--lanes=3] [--logs=DIR]
    python3 -I tools/ci_lanes.py --selftest

Why: verify.sh runs its steps one after another and most of them use one core, while GitHub's machines
have four. So a pull request took 20 machines for work that fits on far fewer, and the queue of the
account (shared with Korpo Kart) had 100 to 190 jobs in it on 2026-12-22.

Each step is its own `verify.sh --only=STEP` with its own user folder (XDG_DATA_HOME), so two of them
never write one file. It bakes nothing: the map job restores the city before, and the quick steps need none.
The longest start first (ci_tier.py STEP_SECONDS), each lane takes the next one
when it is free. ALONE lists the steps that judge real time: they run at the end, with nothing beside
them. Exit 0 when every step passed, 1 when one failed, 2 on wrong use.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import ci_tier  # noqa: E402

# Steps that fail when another one takes the processor from them.
# chair3dclock (2026-12-23): run 51350663591 measured 1.677 ms against its 1.5 ms beside two others on a slow machine.
# delivery: a scored pick must take under 25 ms, and needs about 20 on a free core. It failed in run 51375681617.
# The other quick steps that judge real time have at least three times their measured value.
ALONE: list[str] = ["chair3dclock", "delivery"]


def order(names: list[str]) -> tuple[list[str], list[str]]:
    """The steps for the lanes, longest first, and the ones that run alone after them."""
    def cost(name: str) -> tuple[int, str]:
        return (-ci_tier.STEP_SECONDS.get(name, ci_tier.DEFAULT_STEP_SECONDS), name)
    return (sorted((n for n in names if n not in ALONE), key=cost),
            sorted((n for n in names if n in ALONE), key=cost))


def run(name: str, logs: Path) -> tuple[bool, float, str]:
    """Whether one step passed, its seconds and what verify.sh printed."""
    with tempfile.TemporaryDirectory(prefix="nw-%s-" % name) as home:
        env = {**os.environ, "XDG_DATA_HOME": home, "NW_NO_SETUP": "1"}
        start = time.monotonic()
        done = subprocess.run(["zsh", str(ROOT / "tools" / "verify.sh"), "--only=" + name, "--logs=%s" % logs],
                              cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
        return passed(done.returncode, done.stdout), time.monotonic() - start, done.stdout


def passed(code: int, output: str) -> bool:
    """A step passes when verify.sh says so and at least one row stands behind it."""
    return code == 0 and "\nRESULT: PASS" in output and " of 0)" not in output


def rows(output: str) -> str:
    """verify.sh's output without its heading and its closing table, which repeats the rows."""
    body = output.split("\ncheck                    result", 1)[0]
    return "\n".join(l for l in body.splitlines()[1:] if l.strip() and not l.startswith("note: ")).strip()


def main(argv: list[str]) -> int:
    options = dict(a.lstrip("-").partition("=")[::2] for a in argv)
    if "selftest" in options:
        return selftest()
    names = [n for n in options.get("steps", "").split(",") if n]
    lanes = options.get("lanes", "3")
    if set(options) - {"steps", "lanes", "logs"} or not names or not lanes.isdigit() or int(lanes) < 1:
        print(__doc__)
        return 2
    logs = Path(options.get("logs") or ROOT / "build" / "verify" / "lanes").resolve()
    logs.mkdir(parents=True, exist_ok=True)
    start = time.monotonic()
    failed: list[str] = []
    warned: list[str] = []
    work = 0.0
    together, alone = order(names)
    for group, width in ((together, int(lanes)), (alone, 1)):
        with ThreadPoolExecutor(width) as pool:
            running = {pool.submit(run, name, logs): name for name in group}
            for done in as_completed(running):
                good, took, output = done.result()
                work += took
                text = rows(output)
                print(text or output.strip(), flush=True)
                if re.search(r"^\S.* WARN  *\d", text, re.M):
                    warned.append(running[done])
                if not good:
                    failed.append(running[done])
    print("\n%d steps, %.0f min of checks in %.0f min" % (len(names), work / 60, (time.monotonic() - start) / 60))
    if warned:
        print("WARN: %s" % ", ".join(sorted(warned)))
    print("RESULT: FAIL (%s)" % ", ".join(sorted(failed)) if failed else "RESULT: PASS")
    return 1 if failed else 0


def selftest() -> int:
    known = {n for group in ci_tier.steps().values() for n in group}
    stale = [n for n in ALONE if n not in known]
    together, alone = order(["boot", "meshq2", "meshq1"] + ALONE)
    ok = not stale and together == ["meshq2", "meshq1", "boot"] and sorted(alone) == sorted(ALONE)
    ok = ok and passed(0, "x\nRESULT: PASS (1 passed, 0 warned of 1)") and not passed(1, "x\nRESULT: PASS (1 passed, 0 warned of 1)")
    ok = ok and not passed(0, "x\nRESULT: PASS (0 passed, 0 warned of 0)") and not passed(0, "x")
    print("ci_lanes: selftest OK" if ok else "ci_lanes: FAIL: ALONE names steps CI does not run: %s; order %s" % (stale, together))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
