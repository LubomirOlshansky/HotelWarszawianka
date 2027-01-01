#!/usr/bin/env python3
"""The one-minute check before a push: the text rules of CI's `tier` job, and that the scripts compile.

Usage:
    python3 -I tools/prepush.py [--base=REF]   check this working copy (base: origin/main)
    python3 -I tools/prepush.py --hook         as a Claude Code PreToolUse hook (.claude/settings.json):
                                               reads the call on stdin, checks only before a `git push`,
                                               exits 2 with the reasons to stop it
    python3 -I tools/prepush.py --selftest     what counts as a push, and that CI's list is all here

Why: in the week to 2026-12-21, 73 of 179 failed pull request runs broke only a text rule (the
architecture map, a change note, a landmark spec) or had a script that did not parse. Each one cost
a full round of CI, and all of them show here in seconds. It is not the verification set:
tools/verify.sh still runs the steps a change touches.

- Text rules: the same commands as verify.yml's `tier` job (the selftest compares the two lists).
- Scripts: every changed .gd file under game/, and up to MAX_USERS scripts that name it, are loaded by
  Godot (game/tools/parse_scripts.gd). Godot comes from $GODOT, the PATH or ~/godot; a Linux
  machine without one downloads the version CI uses, checked by its SHA-256. The first run in a
  fresh clone also imports the project (~20 s). With no Godot at all the scripts are skipped, and it says so.

A push that must go out anyway (a red branch someone else will pick up): put NW_PREPUSH=off before
`git push`. A fault in this script itself never stops a push.
"""
from __future__ import annotations

import hashlib
import json
import os
import platform
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_VERSION = "4.7.2"
GODOT_SHA256 = "8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e"
GODOT_URL = ("https://github.com/godotengine/godot/releases/download/%s-stable/"
             "Godot_v%s-stable_linux.x86_64" % (GODOT_VERSION, GODOT_VERSION))
MAX_USERS = 40
# verify.yml's `tier` job; BASE is where the branch left main.
TEXT_CHECKS = [
    ["ci_tier.py", "--check"],
    ["ci_tier.py", "--selftest"],
    ["ci_lanes.py", "--selftest"],
    ["ci_health.py", "--selftest"],
    ["release_evidence.py", "--selftest"],
    ["release_github.py", "--selftest"],
    ["phone_app.py", "--selftest"],
    ["store_presets.py", "--selftest"],
    ["opening_play.py", "--selftest"],
    ["check_architecture.py"],
    ["check_architecture.py", "--selftest"],
    ["check_spec.py", "--selftest"],
    ["check_spec.py", "--changed=BASE"],
    ["check_decisions.py", "--selftest"],
    ["check_decisions.py", "--changed=BASE"],
    ["changelog.py", "--check"],
    ["site_build.py", "--check"],
    ["pr_lists.py", "--check"],
    ["pr_lists.py", "--selftest"],
]


def git(*args: str) -> str:
    r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else ""


def changed_files(base: str) -> list[str]:
    """What differs from `base`, committed or not (a hook sees `commit && push` before the commit)."""
    out = git("diff", "--name-only", "--diff-filter=d", base).splitlines()
    return sorted(set(out + git("ls-files", "--others", "--exclude-standard").splitlines()))


def text_checks(changed: list[str]) -> list[list[str]]:
    """The checks for this change: a tool's own --selftest (up to 30 s) only when that tool changed.
    ci_tier.py's always: it also says when a changed check script needs another tier (0.5 s)."""
    return [c for c in TEXT_CHECKS
            if "--selftest" not in c or c[0] == "ci_tier.py" or "tools/" + c[0] in changed]


def text_problems(checks: list[list[str]], base: str) -> list[str]:
    """The failing text checks, each with its last lines."""
    runs = []
    for cmd in checks:
        args = [a.replace("BASE", base) for a in cmd]
        runs.append((args, subprocess.Popen([sys.executable, "-I", str(ROOT / "tools" / args[0]), *args[1:]],
                                           cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)))
    bad = []
    for args, proc in runs:
        out, _ = proc.communicate()
        if proc.returncode != 0:
            bad.append("python3 -I tools/%s failed:\n%s" % (" ".join(args), "\n".join(out.strip().splitlines()[-12:])))
    return bad


def find_godot() -> str:
    """Godot's path; downloaded on Linux when there is none; "" when it can't be had."""
    home = Path.home() / "godot" / "godot"
    for cand in (os.environ.get("GODOT", ""), "godot", str(home)):
        found = shutil.which(cand) if cand else None
        if found:
            return found
    if platform.system() != "Linux" or platform.machine() != "x86_64":
        return ""
    try:
        with tempfile.TemporaryDirectory() as tmp:
            pack = Path(tmp) / "godot.zip"
            with urllib.request.urlopen(GODOT_URL + ".zip", timeout=60) as r, open(pack, "wb") as f:
                shutil.copyfileobj(r, f)
            data = zipfile.ZipFile(pack).read(GODOT_URL.rsplit("/", 1)[1])
        if hashlib.sha256(data).hexdigest() != GODOT_SHA256:
            print("prepush: the downloaded Godot is not the expected file, scripts not checked")
            return ""
        home.parent.mkdir(exist_ok=True)
        part = home.with_name("godot.%d" % os.getpid())
        part.write_bytes(data)
        part.chmod(0o755)
        part.replace(home)
        return str(home)
    except (OSError, KeyError, zipfile.BadZipFile):
        return ""


def script_list(changed: list[str]) -> list[str]:
    """The changed game scripts, then those that name one of them (a changed signature breaks these)."""
    own = [p for p in changed if p.startswith(("game/scripts/", "game/tools/")) and p.endswith(".gd")]
    names = {"res://" + p[len("game/"):] for p in own}
    users = []
    for folder in ("scripts", "tools"):
        for path in sorted((ROOT / "game" / folder).rglob("*.gd")):
            rel = path.relative_to(ROOT).as_posix()
            if rel not in own and names & set(re.findall(r'"(res://[\w/]+\.gd)"', path.read_text(encoding="utf-8"))):
                users.append(rel)
    return own + users[:MAX_USERS] if own else []


def script_problems(scripts: list[str]) -> list[str]:
    godot = find_godot()
    if not godot:
        print("prepush: no Godot here, %d scripts not checked" % len(scripts))
        return []
    base = [godot, "--headless", "--path", str(ROOT / "game")]
    if not (ROOT / "game" / ".godot" / "imported").is_dir():
        subprocess.run(base + ["--import"], capture_output=True, timeout=240)
    r = subprocess.run(base + ["--script", "res://tools/parse_scripts.gd", "--"]
                       + ["res://" + s[len("game/"):] for s in scripts],
                       capture_output=True, text=True, timeout=240)
    if r.returncode == 0:
        return []
    lines = [l.strip() for l in (r.stdout + r.stderr).splitlines()
             if re.search(r"Parse Error|Compile Error|parse_scripts:|GDScript::reload", l)]
    return ["a script does not compile:\n" + "\n".join(lines[:20])] if lines else []


def run(base_ref: str) -> int:
    base = git("merge-base", "HEAD", base_ref) or git("rev-parse", "--verify", base_ref)
    if not base:
        print("prepush: no %s here, checked against HEAD only" % base_ref)
        base = "HEAD"
    changed = changed_files(base)
    scripts, checks = script_list(changed), text_checks(changed)
    bad = text_problems(checks, base) + (script_problems(scripts) if scripts else [])
    for b in bad:
        print("prepush: FAIL: " + b)
    if not bad:
        print("prepush: OK (%d text checks, %d scripts)" % (len(checks), len(scripts)))
    return 1 if bad else 0


def pushes(command: str, cwd: str) -> list[str]:
    """The folders a shell command runs `git push` in (NW_PREPUSH=off, --delete and --dry-run ones left out)."""
    lexer = shlex.shlex(command.replace("\n", " ; "), posix=True, punctuation_chars=";&|()")
    lexer.whitespace_split = True
    out, here, seg = [], cwd, []
    for token in list(lexer) + [";"]:
        if not set(token) <= set(";&|()"):
            seg.append(token)
            continue
        env = [w for w in seg if re.match(r"^\w+=", w)]
        words = seg[next((i for i, w in enumerate(seg) if not re.match(r"^\w+=", w)), len(seg)):]
        seg = []
        if words[:1] == ["cd"] and len(words) > 1:
            here = os.path.join(here, os.path.expanduser(words[1]))
        elif words[:1] == ["git"]:
            where, i = here, 1
            while i < len(words) and words[i].startswith("-"):
                if words[i] == "-C" and i + 1 < len(words):
                    where = os.path.join(where, os.path.expanduser(words[i + 1]))
                i += 2 if words[i] in ("-C", "-c") else 1
            if words[i:i + 1] == ["push"] and "NW_PREPUSH=off" not in env \
                    and not {"--delete", "-d", "--dry-run", "-n"} & set(words[i:]):
                out.append(where)
    return out


def hook() -> int:
    try:
        data = json.load(sys.stdin)
        command = data.get("tool_input", {}).get("command", "")
        if "push" not in command:
            return 0
        where = pushes(command, data.get("cwd") or os.getcwd())
    except Exception:  # what this can't read it doesn't judge
        return 0
    for folder in dict.fromkeys(where):
        try:
            top = subprocess.run(["git", "rev-parse", "--show-toplevel"], cwd=folder, capture_output=True, text=True)
            script = Path(top.stdout.strip()) / "tools" / "prepush.py"
            if top.returncode != 0 or not script.is_file():
                continue  # another repository, or a branch from before this check
            r = subprocess.run([sys.executable, "-I", str(script)], capture_output=True, text=True, timeout=280)
        except (OSError, subprocess.SubprocessError):
            continue
        if r.returncode == 1 and "prepush: FAIL" in r.stdout:
            print(r.stdout + "Fix it before the push: CI would fail on the same thing (tools/prepush.py).", file=sys.stderr)
            return 2
    return 0


def selftest() -> int:
    bad = []
    cases = [
        ("git push -u origin x", ["/r"]), ("git add -A && git commit -m 'a; git push' && git push", ["/r"]),
        ("cd /w && git push", ["/w"]), ("git -C /w push origin x", ["/w"]), ("git -c a.b=c push", ["/r"]),
        ("NW_PREPUSH=off git push", []), ("git push origin --delete x", []), ("git push --dry-run", []),
        ("echo git push", []), ("git stash push", []), ("git commit -m push\ngit push", ["/r"]),
    ]
    for command, want in cases:
        if pushes(command, "/r") != want:
            bad.append("%r pushes in %s, expected %s" % (command, pushes(command, "/r"), want))
    # CI's own list: a check the tier job runs must be here too.
    text = (ROOT / ".github" / "workflows" / "verify.yml").read_text(encoding="utf-8")
    job = text[text.index("\n  tier:\n"):text.index("\n  quick:\n")]
    ci = {(m[0], m[1].split("=")[0]) for m in re.findall(r"python3 -I tools/(\w+\.py)((?: --(?:check|selftest|changed=))?)", job)}
    ours = {(c[0], " " + c[1].split("=")[0] if len(c) > 1 else "") for c in TEXT_CHECKS}
    ci -= {("ci_tier.py", ""), ("check_spec.py", ""), ("check_decisions.py", "")}  # picking the tier; main's own runs
    for name, flag in sorted(ci - ours):
        bad.append("CI's tier job runs tools/%s%s and TEXT_CHECKS does not" % (name, flag))
    settings = json.loads((ROOT / ".claude" / "settings.json").read_text(encoding="utf-8"))
    commands = [h["command"] for m in settings["hooks"]["PreToolUse"] for h in m["hooks"]]
    if not any("tools/prepush.py --hook" in c for c in commands):
        bad.append(".claude/settings.json does not run tools/prepush.py --hook")
    for b in bad:
        print("prepush selftest: FAIL: " + b)
    print("prepush selftest: %s (%d cases)" % ("FAIL" if bad else "OK", len(cases)))
    return 1 if bad else 0


def main() -> int:
    if "--selftest" in sys.argv:
        return selftest()
    if "--hook" in sys.argv:
        return hook()
    return run(next((a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--base=")), "origin/main"))


if __name__ == "__main__":
    sys.exit(main())
