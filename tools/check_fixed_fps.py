#!/usr/bin/env python3
"""Hold every check that verify.sh runs with --fixed-fps 60 to the shared fail-fast guard.

    python3 -I tools/check_fixed_fps.py [--selftest]

`--fixed-fps 60` is an engine flag a script cannot read (OS.get_cmdline_args() leaves it out).
Run without it, a check that counts on frames of 1/60 s failed on lines that read as a game bug
(check_street_meet's "the banner goes" / "the tree goes", 2026-12-06, reported as main being red).
game/tools/fakes.gd's require_fixed_fps(tree, name) stops such a run and names the flag.

Rules (verify step `fixedfps`):
  F1  every check verify.sh runs with `--fixed-fps 60` calls
      `<Fakes>.require_fixed_fps(self, "<its own name>")` in `_initialize` (first, or first in the
      branch of the mode that runs frames: check_pause's --garage; its static `pause` step has no flag);
  F2  no other check calls it (it would fail a run that is right without the flag);
  F3  the name it passes is the file's own name (the FAIL line names the right check).
--selftest breaks each rule once on copies held in memory and expects each to be caught.
Prints "check_fixed_fps: OK (N checks)" or the problems (exit 1).
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
RUN_RE = re.compile(r"--fixed-fps 60\b[^;\n]*?--script res://tools/(check_\w+)\.gd")
CALL_RE = re.compile(r'require_fixed_fps\(self, "(\w+)"\)')
INIT_RE = re.compile(r"^func _initialize\(\) -> void:\n((?:\t.*\n|\n)*?)(?=^\S)", re.M)


def problems(verify_src: str, scripts: dict[str, str]) -> list[str]:
    """The rules' problems for verify.sh's text and {check name: its script's text}."""
    out: list[str] = []
    flagged = set(RUN_RE.findall(verify_src))
    for name in sorted(flagged):
        src = scripts.get(name)
        if src is None:
            out.append(f"F1 {name}: verify.sh runs it with --fixed-fps 60 but game/tools/{name}.gd is missing")
            continue
        first = INIT_RE.search(src)
        if first is None or "require_fixed_fps(" not in first.group(1):
            out.append(f"F1 {name}: run with --fixed-fps 60, but _initialize does not call require_fixed_fps(self, \"{name}\")")
    for name, src in sorted(scripts.items()):
        for called in CALL_RE.findall(src):
            if name not in flagged:
                out.append(f"F2 {name}: calls require_fixed_fps but verify.sh does not run it with --fixed-fps 60")
            if called != name:
                out.append(f"F3 {name}: passes \"{called}\" to require_fixed_fps (want \"{name}\")")
    return out


def load() -> tuple[str, dict[str, str]]:
    verify_src = (ROOT / "tools" / "verify.sh").read_text(encoding="utf-8")
    scripts = {p.stem: p.read_text(encoding="utf-8") for p in (ROOT / "game" / "tools").glob("check_*.gd")}
    return verify_src, scripts


def selftest(verify_src: str, scripts: dict[str, str]) -> list[str]:
    flagged = sorted(set(RUN_RE.findall(verify_src)))
    if not flagged:
        return ["selftest: verify.sh runs no check with --fixed-fps 60 (pattern lost?)"]
    name = flagged[0]
    other = next(n for n in sorted(scripts) if n not in flagged)
    cases = {
        "F1": {**scripts, name: CALL_RE.sub("pass", scripts[name])},
        "F2": {**scripts, other: scripts[other].replace("func _initialize() -> void:\n",
                "func _initialize() -> void:\n\tFakes.require_fixed_fps(self, \"%s\")\n" % other, 1)},
        "F3": {**scripts, name: scripts[name].replace('require_fixed_fps(self, "%s")' % name,
                'require_fixed_fps(self, "check_other")', 1)},
    }
    out: list[str] = []
    for rule, copy in cases.items():
        if not any(p.startswith(rule + " ") for p in problems(verify_src, copy)):
            out.append(f"selftest: {rule} broken on purpose and not caught")
    return out


def main() -> int:
    verify_src, scripts = load()
    found = problems(verify_src, scripts)
    if "--selftest" in sys.argv[1:]:
        found += selftest(verify_src, scripts)
    if found:
        for p in found:
            print("  " + p)
        print("check_fixed_fps: %d problems" % len(found))
        return 1
    n = len(set(RUN_RE.findall(verify_src)))
    print("check_fixed_fps: OK (%d checks run with --fixed-fps 60 call require_fixed_fps%s)"
          % (n, "; selftest F1-F3 caught" if "--selftest" in sys.argv[1:] else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
