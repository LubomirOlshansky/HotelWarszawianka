#!/usr/bin/env python3
"""Verify step `safedelete`: no folder in tools/ is cleared but through tools/safe_rm.py.

Why (2026-12-04): a scratch script's unchecked shutil.rmtree got `../` from a worktree and deleted
the Mac's whole Developer folder. This check keeps the guard in place:

  1. tools/ has no bare rmtree (Python), no `rm -r`/`-rf` (shell), no recursive fs.rm (Node), and
     no `set -- $var` in a zsh script (zsh does not split it); comments are skipped. The tools
     that implement the guard are left out.
  2. .claude/settings.json runs tools/hooks/guard_delete.py on every Bash call.
  3. safe_rmtree's refusals, on a throwaway tree (a fake $HOME holding Developer/repo with a
     worktree): `../`, `..` paths, $HOME, the repo's parent, the repo root, the allowed root
     itself, `/`, an empty path, a path outside the root, a bad root; another project of the
     Developer folder as the root, or paths that together empty a project; a link is unlinked, never
     followed; a folder inside the root does go. Each refusal leaves the tree whole. The real
     $HOME is only asked about (refusal()), never handed to a delete.
  4. The hook's verdicts on the same tree (block, allow, warn), and the CLI's exit code.

Usage: python3 -I tools/check_safe_delete.py   (prints `check_safe_delete: OK`, exit 0/1)
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parent.parent
TOOLS = ROOT / "tools"
sys.path.insert(0, str(TOOLS))
sys.path.insert(0, str(TOOLS / "hooks"))
from safe_rm import UnsafeDelete, refusal, safe_rmtree  # noqa: E402

GUARD_FILES = {"safe_rm.py", "check_safe_delete.py", "guard_delete.py"}
SKIP_DIRS = {"node_modules", "__pycache__", ".venv", "venv"}
PY_RMTREE = re.compile(r"(?<![\w.])(?:shutil\.)?(?<!safe_)rmtree\s*\(|shutil\.rmtree\b")
SH_RM = re.compile(r"(^|[\s;&|(`])rm\s+(?:-\w*\s+)*(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)\b")
JS_RM = re.compile(r"\b(rmSync|rm|rmdirSync|rmdir)\s*\([^)]*recursive\s*:\s*true")
ZSH_SET = re.compile(r"\bset\s+--\s+\$(\{\w+\}|\w+)(?=\s|;|$|\))")


def code_lines(text: str, comment: str):
    for n, line in enumerate(text.splitlines(), 1):
        stripped = line.strip()
        if not stripped or stripped.startswith(comment):
            continue
        yield n, line.split(" " + comment, 1)[0] if comment == "#" else line


def scan() -> list[str]:
    bad: list[str] = []
    for path in sorted(TOOLS.rglob("*")):
        if not path.is_file() or path.name in GUARD_FILES or SKIP_DIRS & set(path.parts):
            continue
        rel = path.relative_to(ROOT)
        suffix = path.suffix
        try:
            head = path.open("rb").read(64)
        except OSError:
            continue
        shebang = head.split(b"\n", 1)[0].decode("utf-8", "replace") if head.startswith(b"#!") else ""
        is_sh = suffix in (".sh", ".zsh", ".bash") or (not suffix and re.search(r"\b(zsh|bash|sh)\b", shebang))
        is_zsh = suffix == ".zsh" or "zsh" in shebang
        if suffix not in (".py", ".mjs", ".js", ".cjs") and not is_sh:
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        if suffix == ".py":
            for n, line in code_lines(text, "#"):
                if PY_RMTREE.search(line):
                    bad.append(f"{rel}:{n}: bare rmtree: use safe_rm.safe_rmtree(path, allowed_root)")
        elif suffix in (".mjs", ".js", ".cjs"):
            for n, line in code_lines(text, "//"):
                if JS_RM.search(line):
                    bad.append(f"{rel}:{n}: recursive fs.rm: call tools/safe_rm.py --root DIR PATH")
        else:
            for n, line in code_lines(text, "#"):
                if SH_RM.search(line):
                    bad.append(f"{rel}:{n}: `rm -r`: use python3 -I $ROOT/tools/safe_rm.py --root DIR PATH")
                if is_zsh and ZSH_SET.search(line):
                    bad.append(f"{rel}:{n}: `set -- $var` does not split in zsh: use ${{=var}} or an array")
    return bad


def hook_wired() -> list[str]:
    try:
        cfg = json.loads((ROOT / ".claude" / "settings.json").read_text(encoding="utf-8"))
        cmds = [h.get("command", "") for e in cfg["hooks"]["PreToolUse"] if e.get("matcher") == "Bash"
                for h in e.get("hooks", [])]
    except (OSError, KeyError, ValueError, TypeError):
        return [".claude/settings.json: can't read hooks.PreToolUse"]
    if not any("tools/hooks/guard_delete.py" in c for c in cmds):
        return [".claude/settings.json: guard_delete.py is not a PreToolUse Bash hook"]
    return []


def selftest() -> list[str]:
    fails: list[str] = []

    def expect(name: str, ok: bool) -> None:
        if not ok:
            fails.append(f"selftest: {name}")

    base = Path(tempfile.mkdtemp(prefix="check_safe_delete_")).resolve()
    home = base / "home"
    dev = home / "Developer"
    repo = dev / "repo"
    wt = repo / ".claude" / "worktrees" / "necorner"
    build = repo / "build"
    for d in (wt, build / "clips" / "a.frames", dev / "other-project", home / "Documents"):
        d.mkdir(parents=True)
    (dev / "other-project" / "keep.txt").write_text("keep")
    (home / "Documents" / "keep.txt").write_text("keep")
    kw = dict(home=str(home), repo=str(repo), cwd=str(wt))

    def whole() -> bool:
        return all(p.exists() for p in (wt, dev / "other-project" / "keep.txt", home / "Documents" / "keep.txt", build))

    refused_cases = [
        ("`../` (the accident)", "../", build),
        ("`..` inside an absolute path's end", f"{wt}/..", repo),
        ("`../..` from the worktree", f"{wt}/../..", base),
        ("$HOME", str(home), base),
        ("the repo's parent (Developer)", str(dev), base),
        ("the repo root", str(repo), dev / "x"),
        ("the allowed root itself", str(build), build),
        ("/", "/", build),
        ("an empty path", "", build),
        ("a path outside the root", str(dev / "other-project"), build),
        ("a folder holding the working folder", str(repo / ".claude"), repo),
    ]
    for name, path, root in refused_cases:
        try:
            safe_rmtree(path, str(root), **kw)
            expect(f"{name} refused", False)
        except UnsafeDelete:
            pass
        expect(f"{name}: tree whole after the refusal", whole())
    # The audit's explicit list (2026-12-04): `..`, `../`, $HOME, ~/Developer, the repo's parent,
    # the repo, a case-blind DEVELOPER; and build/*, build/ios, a mkdtemp folder accepted.
    upper = home / "Other" / "DEVELOPER"
    upper.mkdir(parents=True)
    for name, path, root in [("`..`", "..", build), ("`../`", "../", build), ("$HOME", str(home), base),
                             ("~/Developer", str(dev), home), ("the repo's parent", str(repo.parent), base),
                             ("the repo itself", str(repo), dev / "nothing"), ("DEVELOPER in capitals", str(upper), home / "Other")]:
        expect(f"audit: {name} refused", bool(refusal(path, str(root), **kw)))
    expect("audit: tree whole", whole() and upper.exists())
    (build / "ios" / "x").mkdir(parents=True)
    (build / "a.txt").write_text("x")
    expect("audit: build/ios accepted", safe_rmtree(build / "ios", str(build), **kw) and not (build / "ios").exists())
    expect("audit: build/* accepted", all(safe_rmtree(p, str(build), **kw) for p in list(build.iterdir()))
           and not any(build.iterdir()) and build.exists())
    made = tempfile.mkdtemp(prefix="check_safe_delete_made_")
    expect("audit: a mkdtemp folder accepted", safe_rmtree(made, tempfile.gettempdir()) and not os.path.exists(made))
    (build / "clips" / "a.frames").mkdir(parents=True)
    for name, root in [("a root of $HOME", home), ("a root of /", "/"), ("a root above the repo", dev),
                       ("an empty root", "")]:
        expect(f"{name} refused", bool(refusal(build / "clips", str(root), **kw)))
    # The real machine is only asked, never handed to a delete.
    real_home = os.path.realpath(os.path.expanduser("~"))
    expect("the real $HOME is refused", bool(refusal(real_home, os.path.dirname(real_home))))
    expect("the real repo is refused", bool(refusal(str(ROOT), str(ROOT.parent))))
    expect("the real repo's parent is refused", bool(refusal(str(ROOT.parent), str(ROOT.parent.parent))))
    # A link inside the root to something outside: the link goes, its target stays.
    link = build / "to_docs"
    os.symlink(home / "Documents", link)
    expect("a link is unlinked", safe_rmtree(link, str(build), **kw) and not link.exists())
    expect("the link's target stays", (home / "Documents" / "keep.txt").exists())
    # A folder inside the root goes; a missing one is fine.
    expect("a folder inside the root goes", safe_rmtree(build / "clips" / "a.frames", str(build), **kw)
           and not (build / "clips" / "a.frames").exists())
    expect("a missing path is fine", safe_rmtree(build / "nothing", str(build), **kw) is False)
    expect("tree whole after the good deletes", whole())
    # The CLI: a refusal is exit 3 and deletes nothing.
    cli = subprocess.run([sys.executable, "-I", str(TOOLS / "safe_rm.py"), "--root", str(build), "../"],
                         cwd=wt, capture_output=True, text=True)
    expect("CLI refuses ../ with exit 3", cli.returncode == 3 and whole())
    (build / "x").mkdir()
    cli = subprocess.run([sys.executable, "-I", str(TOOLS / "safe_rm.py"), "--root", str(build), "--mkdir",
                          str(build / "x")], capture_output=True, text=True)
    expect("CLI --mkdir clears and makes the folder", cli.returncode == 0 and (build / "x").is_dir())

    # 2026-12-26: an old copy in Developer was named as its own root and emptied child by child.
    old = dev / "old-copy"
    for d in (old / "game" / "map", old / "docs", old / "build" / "clips", old / ".git", repo / "tools", repo / "game"):
        d.mkdir(parents=True)
    (old / "a.txt").write_text("keep")
    (repo / "tools" / "safe_rm.py").write_text((TOOLS / "safe_rm.py").read_text(encoding="utf-8"), encoding="utf-8")

    def tool(root: Path, *paths: Path, flags: tuple = ()) -> subprocess.CompletedProcess:
        """The copy of safe_rm.py in the fake checkout, as a Mac session runs it."""
        return subprocess.run([sys.executable, "-I", str(repo / "tools" / "safe_rm.py"), "--root", str(root), *flags,
                               *map(str, paths)], cwd=repo, capture_output=True, text=True, env={**os.environ, "HOME": str(home)})

    def tree() -> list[str]:
        return sorted(str(p) for p in dev.rglob("*"))

    before = tree()
    for name, root, paths in [
        ("another project as the root, its children one by one", old, [old / "game"]),
        ("another project as the root, all its children", old, sorted(old.iterdir())),
        ("a folder of another project as the root", old / "game", [old / "game" / "map"]),
        ("another project through `..`", repo / ".." / "old-copy", [old / "docs"]),
        ("all of this checkout", repo, sorted(repo.iterdir())),
        ("all but the hidden part of this checkout (`*`)", repo, sorted(p for p in repo.iterdir() if p.name[0] != ".")),
        ("a good path before a bad one", build, [build / "x", repo / "game"]),
    ]:
        done = tool(root, *paths)
        expect(f"{name}: refused with exit 3, nothing deleted ({done.stdout}{done.stderr})",
               done.returncode == 3 and tree() == before)
    said = tool(repo, *sorted(repo.iterdir()), flags=("--why",))
    expect("--why tells of the emptied project", "would empty the project" in said.stdout and tree() == before)
    lone = dev / "lone"
    (lone / "only").mkdir(parents=True)
    expect("a project's last folder is refused", bool(refusal(lone / "only", str(lone), home=str(home), repo=str(lone))))
    # What the tools do every day still goes: an --out in another checkout, a worktree's and the main
    # checkout's build from each other, Xcode's cache (Library/Developer is no project folder).
    xcode = home / "Library" / "Developer" / "Xcode" / "DerivedData"
    (xcode / "App-1").mkdir(parents=True)
    expect("another checkout's build/ is cleared", tool(old / "build", old / "build" / "clips").returncode == 0
           and not (old / "build" / "clips").exists() and (old / "a.txt").exists())
    expect("the main checkout's build from its worktree", not refusal(build / "x", str(build), home=str(home), repo=str(wt), cwd=str(wt)))
    expect("a worktree from the main checkout", not refusal(wt, str(wt.parent), home=str(home), repo=str(repo), cwd=str(repo)))
    expect("Xcode's cache is cleared", tool(xcode, xcode / "App-1").returncode == 0 and not any(xcode.iterdir()))
    expect("a folder of this checkout is cleared", tool(repo, repo / "game").returncode == 0 and not (repo / "game").exists())

    # The hook, on the same tree.
    import guard_delete
    env = {"HOME": str(home), "TMP": str(base)}
    scratch = base / "scratch"
    scratch.mkdir()
    (scratch / "copy.py").write_text("import shutil, sys\nshutil.rmtree(sys.argv[1])\n")
    (scratch / "copy.sh").write_text("for pair in $pairs; do set -- $pair; rm -rf $2; done\n")
    (scratch / "good.py").write_text("from safe_rm import safe_rmtree\nsafe_rmtree(d, root)\n")
    cases = [
        ("rm -rf ../", "block"), ("rm -rf ..", "block"), ("rm -rf ~", "block"), ("rm -rf $HOME", "block"),
        (f"rm -rf {dev}", "block"), (f"rm -rf {repo}", "block"), ("cd build && rm -rf ../..", "block"),
        (f"d={dev}; rm -rf $d", "block"), ("rm -rf ../*", "block"), ("find .. -delete", "block"),
        ("rm -r -f -- /", "block"), ("python3 -c 'import shutil; shutil.rmtree(\"..\")'", "block"),
        ("python3 -c 'import shutil,sys; shutil.rmtree(sys.argv[1])' x", "block"),
        (f"python3 {scratch}/copy.py ../", "block"), (f"zsh {scratch}/copy.sh", "block"),
        (f"rm -rf {build}/clips", "allow"), (f"rm -rf {wt}/tmp_out", "allow"), ("rm -f ../notes.txt", "allow"),
        (f"python3 {scratch}/good.py", "allow"), ('grep -n "rmtree(" tools/', "allow"),
        ('git commit -m "rm -rf .. is now refused"', "allow"),
        ("rm -rf $unknown", "block"), ('rm -rf "$d/x"', "block"), ("rm -rf $(mktemp -d)", "block"),
        (f"rm -rf {home}/Developer", "block"), (f"rm -rf {repo}/..", "block"),
        (f"cd {repo} && rm -rf build/*", "allow"), (f"cd {repo} && rm -rf build/ios", "allow"),
        (f"d={build}/ios; rm -rf $d", "allow"),
        ("for p in a b; do set -- $p; done", "warn"),
    ]
    for command, want in cases:
        blocks, warns = guard_delete.check(command, str(wt), str(repo), env)
        got = "block" if blocks else "warn" if warns else "allow"
        expect(f"hook {want}s `{command}` (got {got}: {blocks or warns})", got == want)
    expect("tree whole after the hook cases", whole())
    hook = subprocess.run([sys.executable, "-I", str(TOOLS / "hooks" / "guard_delete.py")],
                          input=json.dumps({"tool_input": {"command": "rm -rf ../"}, "cwd": str(wt)}),
                          capture_output=True, text=True, env={**os.environ, "CLAUDE_PROJECT_DIR": str(repo)})
    expect("the hook exits 2 on `rm -rf ../`", hook.returncode == 2 and "blocked" in hook.stderr)
    # Clean up through the guard itself (the temp dir is the allowed root).
    safe_rmtree(base, tempfile.gettempdir())
    expect("the throwaway tree is gone", not base.exists())
    return fails


def sector_cleanup() -> list[str]:
    """5. bake_sectors.clear_old_sectors: only `<i>_<j>.json` of its own folder goes; a linked folder is refused."""
    import bake_sectors  # noqa: E402

    bad: list[str] = []
    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp)
        other = base / "other"
        other.mkdir()
        (other / "keep.json").write_text("{}")
        (other / "3_4.json").write_text("{}")
        real = base / "sectors"
        real.mkdir()
        for n in ("0_0.json", "-1_2.json", "index.json", "split.stamp"):
            (real / n).write_text("{}")
        bake_sectors.clear_old_sectors(str(real))
        left = sorted(p.name for p in real.iterdir())
        if left != ["index.json", "split.stamp"]:
            bad.append(f"bake_sectors cleanup left {left}, wanted only the non-sector files")
        link = base / "linked"
        link.symlink_to(other, target_is_directory=True)
        try:
            bake_sectors.clear_old_sectors(str(link))
            bad.append("bake_sectors cleanup followed a linked sectors folder")
        except SystemExit:
            pass
        if sorted(p.name for p in other.iterdir()) != ["3_4.json", "keep.json"]:
            bad.append("bake_sectors cleanup deleted files outside its folder through a link")
    return bad


def front_strips_checks() -> list[str]:
    """The photo command publishes only its own current survey under refs/fronts."""
    import front_strips as strips

    bad = []
    scratch = ROOT / "build"
    scratch.mkdir(exist_ok=True)
    fixture = Path(tempfile.mkdtemp(prefix="check-front-strips-", dir=scratch))
    try:
        fronts = fixture / "refs" / "fronts"
        fronts.mkdir(parents=True)
        outsider = fixture / "keep"
        outsider.mkdir()
        (outsider / "walls.txt").write_text("keep\n")
        (fronts / "link").symlink_to(outsider, target_is_directory=True)
        (fronts / "linked-walls").mkdir()
        (fronts / "linked-walls" / "walls.txt").symlink_to(outsider / "walls.txt")
        map_dir = fixture / "game" / "map"
        map_dir.mkdir(parents=True)
        (map_dir / "centrum.json").write_text('{"buildings": []}')
        line = [(0, 0), (12.5, 0), (12.5, 12)]
        hits = [(s, x, z, u, (u[1], -u[0]), (8, 0)) for s, x, z, u in strips.samples(line, 2)]
        pieces = list(strips.pieces(hits, line))
        if not (any(p["s"] == 0 and p["end"] == 12.5 and abs(p["left"][1] - p["right"][1]) < 1e-6 for p in pieces)
                and any(p["s"] == 12.5 and p["end"] == 24.5 and p["left_m"] == 12.5
                        and abs(p["left"][0] - p["right"][0]) < 1e-6 for p in pieces)):
            bad.append("front strips must follow both walls at a right-angle turn")

        def run(name: str, dates: str = "2021-06-01") -> int:
            cmd = ["front_strips.py", name, "0,0", "48,0", "--side=L", f"--since={dates}"]

            def draw(piece, picked, folder, label, cache):
                if dates == "2026-02-01":
                    raise OSError("simulated image write failure")
                (Path(folder) / label[-1] / f"m{piece['s']:03.0f}.jpg").write_text(dates)

            def fetch(photo, cache):
                path = cache / (photo["id"] + ".jpg")
                if not path.exists():
                    path.write_text("source photo")

            with (mock.patch.object(strips, "ROOT", str(fixture)), mock.patch.object(sys, "argv", cmd),
                  mock.patch.object(strips, "photos_near", return_value=[]),
                  mock.patch.object(strips, "walls", side_effect=lambda line, *_: [
                      (s, x, z, u, (u[1], -u[0]), (8, 0)) for s, x, z, u in strips.samples(line, 2)]),
                  mock.patch.object(strips, "wall_list", return_value=[dates]),
                  mock.patch.object(strips, "choose", side_effect=lambda p, _: [
                      {"id": "1"}] if p["s"] == 0 or dates == "2021-06-01" else []),
                  mock.patch.object(strips, "fetch", side_effect=fetch),
                  mock.patch.object(strips, "draw", side_effect=draw),
                  mock.patch("sys.stdout"), mock.patch("sys.stderr")):
                try:
                    strips.main()
                except SystemExit as exc:
                    return exc.code
                except OSError:
                    return 1
                return 0

        for name in (str(outsider), "link", "linked-walls"):
            if run(name) == 0 or (outsider / "walls.txt").read_text() != "keep\n":
                bad.append(f"front strips must refuse {Path(name).name} and preserve the protected file")
                (outsider / "walls.txt").write_text("keep\n")
        survey = fronts / "survey"
        if run("survey") != 0 or not (survey / "L" / "m024.jpg").exists():
            bad.append("front strips fixture must publish its initial photos")
        elif (run("survey", "2026-02-01") == 0 or (survey / "L" / "m024.jpg").read_text() != "2021-06-01"
              or "2021-06-01" not in (survey / "walls.txt").read_text()):
            bad.append("a failed front strip draw must preserve the previous survey")
        elif (run("survey", "2026-01-01") != 0 or (survey / "L" / "m024.jpg").exists()
              or (survey / "L" / "m000.jpg").read_text() != "2026-01-01"
              or "2026-01-01" not in (survey / "walls.txt").read_text()
              or (fronts / ".images" / "1.jpg").read_text() != "source photo"):
            bad.append("front strips refresh must pair the new wall list with only current photos")
    finally:
        safe_rmtree(fixture, scratch)
    return bad


def main() -> int:
    problems = scan() + hook_wired() + selftest() + sector_cleanup() + front_strips_checks()
    for p in problems:
        print(f"check_safe_delete: {p}")
    if problems:
        print(f"check_safe_delete: FAIL ({len(problems)})")
        return 1
    print("check_safe_delete: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
