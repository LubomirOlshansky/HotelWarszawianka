#!/usr/bin/env python3
"""The Mac's daily clean-up: clears what our own jobs left behind and can make again.

Why (2026-12-26): the Mac's disk filled up several times in one week (Metal traces, finished test
apps, old worktrees) and stopped films, builds and phone tests; F asked for a job that clears
unneeded files once a day. launchd starts it, so it needs no Claude session and no approval a day.

What may go, and only when nothing in it changed for the days given (RULES, worktrees()):
  trace      Metal trace leftovers in the user's temp folder (instruments*.ktrace, xrtmp*)   1 day
  shader     Metal's debug folders that Godot runs leave there (*.metallib.dSYM)             1 day
  gradle     logs of Gradle's daemons (~/.gradle/daemon/VERSION/daemon-*.out.log)            7 days
  app        test apps in /private/tmp/aw-and (.apk, .aab, .app and their .idsig)            7 days
  xcode      Xcode's build cache of our app (DerivedData/NocnaWarszawa-*, AroundWarsaw-*)    7 days
  worktree   a linked worktree under /private/tmp, ~/Developer or .claude/worktrees with     7 days
             nothing uncommitted or untracked, no file that git was told not to look at, no
             merge or rebase open, its commit on GitHub,
             and only derived files (DERIVED) among the ignored ones. `git worktree remove`
             without --force takes it. Its branch and every fetched commit stay in the main
             checkout, so no fetch is needed first. Only with --worktrees; else only listed.
Never: the main checkout, NEVER's names, anything a running program has open, a link, a path in the
keep file, and all of a folder that is reached through a link. Everything else is not looked at for deleting: saves, keys, film masters (build/handoff),
Documents, iCloud, store builds (aw-release), other sessions' scratch, a plain folder that was once
a worktree (--inventory shows it, a person decides), and Xcode's XcodeDistPipeline.* folders: on
2026-12-26 they held the only symbol files of the shipped iPhone builds, and other projects' too.

It does nothing while a build, a film, a bake or a phone run is going (BUSY). A run can take minutes,
so each item is judged again right before it goes (stays_because): the same file, still old, still
not open. Every delete goes
through tools/safe_rm.py's rules, and what they refuse is only listed for a person to decide (so are
all worktrees in ~/Developer, which safe_rm takes as no root).

Usage (macOS; python3 -I tools/mac_cleanup.py ...):
  (no flag)            list what would go and what stays with its reason; deletes nothing
  --inventory          the same, and every big thing (200 MB or more) in the places we fill
  --delete             delete what the list shows (worktrees only with --worktrees too)
  --from=YYYY-MM-DD    before that day, list only
  --wait               when busy, look again every 10 minutes for 3 hours, then give up for today
  --main=PATH          the main checkout (default: the one this script is in)
  --install [--delete] [--worktrees] [--from=...] [--at=HH:MM]
                       copy this script and safe_rm.py to ~/Library/Application Support/
                       AroundWarsaw/cleanup and have launchd run the copy daily (default 12:20;
                       a sleeping Mac runs it when it wakes). Without --delete the daily run only
                       lists. Install again after a change here: a checkout can't change the job.
  --uninstall          take the daily job away
  --selftest           the rules on a throwaway tree (verify step safedelete)
  --selftest=android-template  only the Android template backup rules, without Git fixtures

Keep file: ~/Library/Application Support/AroundWarsaw/cleanup-keep.txt, one absolute path a line;
that path and all below it stay. Log: ~/Library/Logs/AroundWarsaw/cleanup.log.
Exit 0 done or listed, 1 something could not be deleted, 2 usage, 4 busy (nothing done).
"""
from __future__ import annotations

import argparse
import fnmatch
import os
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from safe_rm import UnsafeDelete, refusal, safe_rmtree  # noqa: E402

LABEL = "app.aroundwarsaw.cleanup"
DAY = 86400.0
WORKTREE_DAYS = 7
BIG = 200 * 1000 * 1000
NEVER = ("nocnawarszawa", "nocnawarszawa-playtest", "night-main", "reel-final*", "aw-4p", "aw-release*")
CROWD = ("shader", "gradle")  # hundreds of small ones: one line for each kind in the list
SCRATCH = "claude-*"  # /private/tmp/claude-501: the sessions' own scratch
# Ignored files a worktree may hold and still go: the bakes, caches and exports make them again.
# Older exports put template backups directly under build/ instead of build/android/.
DERIVED = ("game/.godot/*", "game/map/*", "game/android/build/*", "game/android/.build_version",
           "build/ios/*", "build/android/*", "build/android-template.??????/build/*",
           "*/__pycache__/*", "__pycache__/*", "*.pyc", "*.log",
           ".DS_Store", "*/.DS_Store")
# ... but never these, wherever they lie.
PRECIOUS = ("*.xcarchive*", "*.dsym*", "*.keystore", "*.jks", "*.p8", "*.p12", "*.mobileprovision",
            "*.env", "*.mkv", "*.mp4", "*.mov", "*.wav")
BUSY = re.compile(
    r"(^|/)(godot|xcodebuild|codesign|ffmpeg|xctrace|gradlew|agy)\b|GradleWrapperMain|Godot\.app/"
    r"|\b(release|release_github|still_place|clip|setup_map|bake_all|export_ios|export_android|film)\.(sh|py)\b"
    r"|\bbake_\w+\.(py|gd)\b|\badb\b.*\b(shell|logcat|install|push|pull|exec-out)\b|\bdevicectl\b"
    r"|\bgit\b.*\b(clone|fetch|checkout|worktree)\b", re.IGNORECASE)


class Places:
    """Where things lie; the self-test swaps in a throwaway tree."""

    def __init__(self, home: Path, main: Path, tmp: Path, user_temp: Path) -> None:
        self.home, self.main, self.tmp, self.user_temp = (Path(os.path.realpath(p)) for p in
                                                          (home, main, tmp, user_temp))
        self.support = self.home / "Library/Application Support/AroundWarsaw"
        self.logs = self.home / "Library/Logs/AroundWarsaw"
        self.derived = self.home / "Library/Developer/Xcode/DerivedData"
        self.apps = self.tmp / "aw-and"

    def rules(self) -> list:
        """(kind, folder, name patterns, days): direct children of folder only."""
        gradle = self.home / ".gradle/daemon"
        logs = sorted(d for d in gradle.iterdir() if d.is_dir() and not d.is_symlink()) if gradle.is_dir() else []
        return [("trace", self.user_temp, ("instruments*.ktrace", "xrtmp*"), 1),
                ("shader", self.user_temp, ("*.metallib.dSYM",), 1),
                *(("gradle", d, ("daemon-*.out.log",), 7) for d in logs),
                ("app", self.apps, ("*.apk", "*.aab", "*.app", "*.idsig"), 7),
                ("xcode", self.derived, ("NocnaWarszawa-*", "AroundWarsaw-*"), 7)]

    def worktree_roots(self) -> list:
        return [self.tmp, self.home / "Developer", self.main / ".claude/worktrees"]


class Item:
    def __init__(self, kind: str, path: Path, root: Path, days: float) -> None:
        self.kind, self.path, self.root, self.days = kind, path, root, days
        self.ident = identity(path)
        self.size, self.age = measured(path)
        self.why_kept = ""


def run(cmd: list, cwd: Path | None = None) -> subprocess.CompletedProcess:
    """Without the caller's GIT_* variables: in a git hook GIT_DIR points at the caller's repository,
    and `git -C` doesn't override it."""
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    return subprocess.run(cmd, cwd=cwd, env=env, capture_output=True, text=True, errors="replace", check=False)


def git(tree: Path, *args: str) -> subprocess.CompletedProcess:
    """Git that never writes: a plain `git status` renews the index and with it the tree's age."""
    return run(["git", "--no-optional-locks", "-C", str(tree), *args])


def measure(path: Path) -> tuple:
    """(bytes on disk, newest change) of a file or a whole folder; links are not followed. A part
    that can't be read counts as changed just now, so the item stays."""
    size, newest = 0, 0.0
    stack = [str(path)]
    while stack:
        p = stack.pop()
        try:
            st = os.lstat(p)
            size += st.st_blocks * 512
            newest = max(newest, st.st_mtime)
            if os.path.isdir(p) and not os.path.islink(p):
                stack.extend(e.path for e in os.scandir(p))
        except FileNotFoundError:
            continue
        except OSError:
            newest = float("inf")
    return size, newest


def measured(path: Path) -> tuple:
    """(bytes on disk, days since the newest change)."""
    size, newest = measure(path)
    return size, (time.time() - newest) / DAY


def identity(path: Path) -> tuple:
    """Which file or folder lies there now; a rebuild at the same path is another one. () = none."""
    try:
        st = os.lstat(path)
        return st.st_dev, st.st_ino
    except OSError:
        return ()


def inside(path: str, folder: str) -> bool:
    return path == folder or path.startswith(folder.rstrip("/") + "/")


def open_paths() -> set | None:
    """Every path a running program has open or works in, and the folders above each; None when that
    can't be told."""
    try:
        out = run(["lsof", "-w", "-Fn"]).stdout
    except OSError:
        return None
    paths = [line[1:] for line in out.splitlines() if line.startswith("n/")]
    return with_parents(paths) if paths else None


def with_parents(paths: list) -> set:
    return {str(p) for o in set(paths) for p in (Path(o), *Path(o).parents)}


def busy() -> str:
    """The first running program that means a build, a film, a bake or a phone run, or ''."""
    out = run(["ps", "-axo", "pid=,command="])
    if out.returncode or not out.stdout.strip():
        return "the list of programs could not be read"
    for line in out.stdout.splitlines():
        pid, _, command = line.strip().partition(" ")
        if pid == str(os.getpid()) or "mac_cleanup.py" in command:
            continue
        if BUSY.search(command):
            return command.strip()[:120]
    return ""


def keep_list(places: Places) -> list:
    path = places.support / "cleanup-keep.txt"
    if not path.exists():
        return []
    lines = [s.strip() for s in path.read_text().splitlines()]
    return [os.path.realpath(os.path.expanduser(s)) for s in lines if s and not s.startswith("#")]


def ignored_problem(tree: Path, listed: list) -> str:
    """The first ignored file of a worktree that no bake or build makes again, or ''."""
    for rel in listed:
        top = tree / rel
        if top.is_symlink():
            continue  # a link to the raw data: only the link goes
        files = [top]
        if top.is_dir():
            files = [Path(d) / f for d, _, names in os.walk(top) for f in names]
        for f in files:
            name = f.relative_to(tree).as_posix()
            low = name.lower()
            if any(fnmatch.fnmatch(low, p) for p in PRECIOUS):
                return f"holds {name}"
            if not f.is_symlink() and not any(fnmatch.fnmatch(name, p) for p in DERIVED):
                return f"holds {name}"
    return ""


def worktree_problem(tree: Path) -> str:
    """Why a linked worktree has something to lose, or ''."""
    status = git(tree, "status", "--porcelain", "-z", "--ignored", "--untracked-files=all")
    if status.returncode:
        return "git can't read it"
    rows = [r for r in status.stdout.split("\0") if r]
    if any(not r.startswith("!! ") for r in rows):
        return "uncommitted or untracked files"
    index = git(tree, "ls-files", "-v", "-z")
    if index.returncode or any(r[0].islower() or r[0] == "S" for r in index.stdout.split("\0") if r):
        return "git was told not to look at some files (assume-unchanged, skip-worktree), so edits may hide"
    gitdir = Path(git(tree, "rev-parse", "--absolute-git-dir").stdout.strip())
    if any((gitdir / n).exists() for n in ("MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD",
                                           "rebase-merge", "rebase-apply", "BISECT_LOG")):
        return "a merge or rebase is open"
    on_remote = git(tree, "branch", "-r", "--contains", "HEAD")
    if on_remote.returncode or not on_remote.stdout.strip():
        return "commits that are not on GitHub"
    return ignored_problem(tree, [r[3:].rstrip("/") for r in rows])


def worktrees(places: Places) -> list:
    """Every linked worktree of the main checkout in our places, with why it stays."""
    out, locked, items = git(places.main, "worktree", "list", "--porcelain"), set(), []
    paths = []
    for line in out.stdout.splitlines():
        if line.startswith("worktree "):
            paths.append(line[9:])
        elif line.startswith("locked"):
            locked.add(paths[-1])
    for raw in paths[1:]:  # the first is the main checkout
        path = Path(os.path.realpath(raw))
        root = next((r for r in places.worktree_roots() if inside(str(path), str(r))), None)
        if root is None or not path.is_dir() or path == places.main:
            continue
        item = Item("worktree", path, root, WORKTREE_DAYS)
        first = path.relative_to(root).parts[0]
        if any(fnmatch.fnmatch(path.name.lower(), n) for n in NEVER) or fnmatch.fnmatch(first, SCRATCH):
            item.why_kept = "on the never list"
        elif raw in locked:
            item.why_kept = "locked"
        items.append(item)
    return items


def find(places: Places, opened: set | None) -> list:
    """All candidates; why_kept is empty for those that may go."""
    items = []
    for kind, folder, patterns, days in places.rules():
        if not folder.is_dir():
            continue
        for entry in sorted(folder.iterdir()):
            if not entry.is_symlink() and any(fnmatch.fnmatchcase(entry.name, p) for p in patterns):
                items.append(Item(kind, entry, folder, days))
    items += worktrees(places)
    keep = keep_list(places)
    for item in items:
        item.why_kept = item.why_kept or stays_because(places, item, keep, opened)
    return items


def stays_because(places: Places, item: Item, keep: list, opened: set | None) -> str:
    """Why an item must stay as things are now, or ''. For the list, and again before the delete."""
    real = str(item.path)
    if os.path.realpath(real) != real:
        return "reached through a link"  # its folder was moved elsewhere: not ours to follow
    if item.age < item.days:
        return f"changed in the last {item.days} day{'s' if item.days > 1 else ''}"
    if any(inside(real, k) or inside(k, real) for k in keep):
        return "in the keep file"
    if opened is None:
        return "can't tell whether a program uses it"
    if real in opened:
        return "a program has it open"
    if item.kind == "worktree":
        why = worktree_problem(item.path)
        if why:
            return why
    return guard(places, item)


def guard(places: Places, item: Item) -> str:
    """safe_rm's refusal is final: the item stays and is listed for a person, never tried another
    way or with another root. So worktrees in the Developer folder, which it takes as no root, stay."""
    why = refusal(str(item.path), str(item.root), home=str(places.home), repo=str(places.main))
    return f"the delete guard refuses it, a person decides: {why}" if why else ""


class OpenNow:
    """What is open right now. Asking takes a second or so, so the thousands of small ones (CROWD)
    share an answer that is at most 10 seconds old; everything else gets its own."""

    def __init__(self, ask=open_paths) -> None:
        self.ask, self.at, self.answer = ask, float("-inf"), None

    def __call__(self, kind: str) -> set | None:
        if kind not in CROWD or time.monotonic() - self.at > 10:
            self.answer, self.at = self.ask(), time.monotonic()
        return self.answer


def remove(places: Places, item: Item, open_now: OpenNow) -> tuple:
    """Delete one item: ("deleted", ""), ("stays", why) or ("FAILED", why)."""
    opened = open_now(item.kind)
    if identity(item.path) != item.ident:
        return "stays", "gone or replaced since it was listed"
    item.size, item.age = measured(item.path)
    why = stays_because(places, item, keep_list(places), opened)
    if why:
        return "stays", why
    try:
        if item.kind != "worktree":
            safe_rmtree(item.path, str(item.root), home=str(places.home), repo=str(places.main))
            return "deleted", ""
        done = run(["git", "-C", str(places.main), "worktree", "remove", str(item.path)])
        return ("deleted", "") if done.returncode == 0 else ("FAILED", done.stderr.strip()[:200])
    except (OSError, UnsafeDelete) as err:
        return "FAILED", str(err)[:200]


def gb(size: float) -> str:
    return f"{size / 1e9:.2f} GB"


def report(places: Places, items: list, delete: bool, with_worktrees: bool = False,
           open_now: OpenNow | None = None) -> int:
    free = shutil.disk_usage(places.home).free
    print(f"mac_cleanup {time.strftime('%Y-%m-%d %H:%M')} {'DELETE' if delete else 'LIST ONLY'}, "
          f"{gb(free)} free")
    open_now = open_now or OpenNow()
    going = [i for i in items if not i.why_kept]
    failed = gone = 0
    crowd: dict = {}
    for i in sorted(going, key=lambda i: -i.size):
        result = "would go"
        if delete and (with_worktrees or i.kind != "worktree"):
            result, why = remove(places, i, open_now)
            failed += result == "FAILED"
            gone += result == "deleted"
            if result == "stays":
                i.why_kept = why  # listed below with the others
                continue
            result += f": {why}" if why else ""
        if i.kind in CROWD and not result.startswith("FAILED"):
            crowd.setdefault((result, i.kind), []).append(i)
            continue
        print(f"  {result}: {gb(i.size)}  {i.kind}  {i.age:.1f} days  {i.path}", flush=True)
    for i in sorted((i for i in items if i.why_kept), key=lambda i: -i.size):
        if i.kind in CROWD:
            crowd.setdefault((f"stays ({i.why_kept})", i.kind), []).append(i)
        else:
            print(f"  stays: {gb(i.size)}  {i.kind}  {i.path}  ({i.why_kept})")
    for (result, kind), some in crowd.items():
        print(f"  {result}: {gb(sum(i.size for i in some))}  {kind}  {len(some)} in {some[0].root}")
    big = sorted((i for i in items if i.why_kept), key=lambda i: -i.size)[:3]
    if big:
        print("  biggest that stay: " + "; ".join(f"{i.path.name} {gb(i.size)} ({i.why_kept})" for i in big))
    total = sum(i.size for i in going)
    if delete:
        now = shutil.disk_usage(places.home).free
        print(f"mac_cleanup: {gone} deleted, {failed} failed, {gb(now)} free now")
    else:
        print(f"mac_cleanup: {len(going)} would go, {gb(total)}; nothing deleted")
    return 1 if failed else 0


def inventory(places: Places) -> None:
    """Every big thing in the places our jobs fill, for choosing the rules. Reads only."""
    for folder in (places.user_temp, places.tmp, places.apps, places.home / "Developer",
                   places.main, places.main / "build", places.main / "build/handoff",
                   places.derived, places.home / "Library/Developer/Xcode/Archives",
                   places.home / "Library/Developer/Xcode/iOS DeviceSupport",
                   places.home / "Library/Developer/CoreSimulator", places.home / ".gradle"):
        try:
            entries = list(folder.iterdir())
        except OSError:
            continue
        rows = [(measure(e), e) for e in entries if not e.is_symlink()]
        print(f"in {folder}: {gb(sum(m[0] for m, _ in rows))}")
        for (size, newest), e in sorted(rows, key=lambda r: -r[0][0]):
            if size >= BIG:
                print(f"  {gb(size)}  {(time.time() - newest) / DAY:.1f} days  {e.name}", flush=True)


def install(places: Places, flags: list, at: str) -> int:
    hour, minute = (int(x) for x in at.split(":"))
    target = places.support / "cleanup"
    for folder in (target, places.logs, places.home / "Library/LaunchAgents"):
        folder.mkdir(parents=True, exist_ok=True)
    for name in ("mac_cleanup.py", "safe_rm.py"):
        shutil.copy2(HERE / name, target / name)
    log = str(places.logs / "cleanup.log")
    args = ["/usr/bin/python3", "-I", str(target / "mac_cleanup.py"), "--wait", f"--main={places.main}"]
    plist = places.home / "Library/LaunchAgents" / f"{LABEL}.plist"
    plist.write_bytes(plistlib.dumps({
        "Label": LABEL, "ProgramArguments": args + flags,
        "StartCalendarInterval": {"Hour": hour, "Minute": minute},
        "StandardOutPath": log, "StandardErrorPath": log, "WorkingDirectory": str(target),
        "EnvironmentVariables": {"PATH": "/usr/bin:/bin:/usr/sbin:/sbin"},
        "ProcessType": "Background", "LowPriorityIO": True, "Nice": 10}))
    domain = f"gui/{os.getuid()}"
    run(["launchctl", "bootout", f"{domain}/{LABEL}"])
    done = run(["launchctl", "bootstrap", domain, str(plist)])
    if done.returncode:
        print(f"mac_cleanup: launchd refused: {done.stderr.strip()}", file=sys.stderr)
        return 1
    print(f"mac_cleanup: daily at {at}, {' '.join(flags) or 'lists only'}; log {log}")
    return 0


def uninstall(places: Places) -> int:
    run(["launchctl", "bootout", f"gui/{os.getuid()}/{LABEL}"])
    (places.home / "Library/LaunchAgents" / f"{LABEL}.plist").unlink(missing_ok=True)
    print("mac_cleanup: the daily job is gone (the keep file and the log stay)")
    return 0


def selftest_android_template() -> list[str]:
    """Android template backups are rebuildable, except for precious files."""
    tree = Path(tempfile.mkdtemp())
    backups = ("build/android/template.ABC123", "build/android-template.ABC123")
    bad = []
    try:
        for backup in backups:
            (tree / backup / "build").mkdir(parents=True)
            (tree / backup / "build/build.gradle").write_text("fixture")
            if ignored_problem(tree, [backup]):
                bad.append(f"Android template backup may go: {backup}")
            (tree / backup / "build/settings.env").write_text("fixture")
            if not ignored_problem(tree, [backup]).endswith("/settings.env"):
                bad.append(f"precious file in Android template backup stays: {backup}")
    finally:
        safe_rmtree(tree, tree.parent)
    return bad


def selftest(rules: str = "all") -> int:
    """The rules, run as from a git hook: GIT_DIR names a bystander repository that must not change."""
    bad = selftest_android_template()
    if rules == "all":
        bad.extend(selftest_git())
    for name in bad:
        print(f"mac_cleanup selftest: FAIL {name}")
    if not bad:
        print("mac_cleanup selftest: OK")
    return 1 if bad else 0


def selftest_git() -> list[str]:
    before = os.environ.get("GIT_DIR")
    with tempfile.TemporaryDirectory() as t:
        run(["git", "init", "-q", t])
        run(["git", "-C", t, "-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false",
             "commit", "-q", "--allow-empty", "-m", "bystander"])

        def state() -> tuple:
            return tuple(git(Path(t), *a).stdout for a in (
                ("rev-parse", "HEAD"), ("for-each-ref",), ("worktree", "list"), ("config", "--local", "--list")))

        was = state()
        os.environ["GIT_DIR"] = str(Path(t) / ".git")
        try:
            bad = selftest_rules()
        except RuntimeError as err:
            bad = [str(err)]
        finally:
            del os.environ["GIT_DIR"]
            if before is not None:
                os.environ["GIT_DIR"] = before
        if not was[0].strip() or state() != was:
            bad.append("the repository in GIT_DIR stays as it was")
    return bad


def selftest_rules() -> list:
    """What failed. Builds a small Mac in a temp folder and checks who goes, who stays, and that nothing else moved."""
    bad = []

    def expect(name: str, ok: bool) -> None:
        if not ok:
            bad.append(name)

    with tempfile.TemporaryDirectory() as t:
        base = Path(os.path.realpath(t))
        home, tmp, user_temp = base / "home", base / "tmp", base / "T"
        main = home / "Developer/NocnaWarszawa"
        for d in (home, tmp / "aw-and", user_temp, main):
            d.mkdir(parents=True)
        origin = base / "origin.git"

        def g(tree: Path, *args: str) -> None:
            done = run(["git", "-C", str(tree), "-c", "user.name=t", "-c", "user.email=t@t",
                        "-c", "commit.gpgsign=false", *args])
            if done.returncode:
                raise RuntimeError(f"git {args}: {done.stderr}")

        run(["git", "init", "-q", "--bare", str(origin)])
        g(main, "init", "-q", "-b", "main")
        (main / ".gitignore").write_text("build/\n.godot/\nrefs/\n*.log\n*.env\n")
        (main / "a.txt").write_text("a")
        g(main, "add", "-A")
        g(main, "commit", "-qm", "a")
        g(main, "remote", "add", "origin", str(origin))
        g(main, "push", "-q", "origin", "main")

        def tree(name: str, files: tuple = (), root: Path = tmp) -> Path:
            path = root / name
            g(main, "worktree", "add", "-q", "--detach", str(path), "main")
            for f in files:
                (path / f).parent.mkdir(parents=True, exist_ok=True)
                (path / f).write_text("x")
            return path

        clean = tree("aw-clean", ("game/.godot/x.bin", "build/ios/game.pck", "run.log"))
        stay = {
            "uncommitted": tree("aw-edit"), "untracked": tree("aw-new", ("note.txt",)),
            "unpushed": tree("aw-local"), "film": tree("aw-film", ("build/handoff/m.mkv",)),
            "key": tree("aw-key", ("build/ios/a.p8",)), "refs": tree("aw-refs", ("refs/p.jpg",)),
            "unknown build file": tree("aw-odd", ("build/odd/x.bin",)),
            "env file": tree("aw-env", ("local.env",)),
            "hidden edit": tree("aw-hidden"), "skipped edit": tree("aw-skipped"),
            "guard refuses": tree("aw-dev", root=home / "Developer"), "never list": tree("aw-4p"), "locked": tree("aw-lock"), "keep file": tree("aw-keep"),
            "release": tree("aw-release-trial"), "scratch": tree("wt", root=tmp / "claude-501/s"),
            "open": tree("aw-open"), "outside our places": tree("aw-doc", root=home),
        }
        (stay["uncommitted"] / "a.txt").write_text("changed")
        (stay["unpushed"] / "b.txt").write_text("b")
        g(stay["unpushed"], "add", "-A")
        g(stay["unpushed"], "commit", "-qm", "b")
        for name, flag in (("hidden edit", "--assume-unchanged"), ("skipped edit", "--skip-worktree")):
            g(stay[name], "update-index", flag, "a.txt")
            (stay[name] / "a.txt").write_text("changed")
        g(main, "worktree", "lock", str(stay["locked"]))
        apps = tmp / "aw-and"
        (home / ".gradle/daemon/8.11").mkdir(parents=True)
        for f in (apps / "old.apk", apps / "old.txt", user_temp / "instruments1.ktrace",
                  user_temp / "XcodeDistPipeline.~~~a", user_temp / "x.metallib.dSYM",
                  home / ".gradle/daemon/8.11/daemon-1.out.log", home / ".gradle/daemon/8.11/registry.bin",
                  user_temp / "other.bin", tmp / "stray.apk"):
            f.write_text("x")
        (apps / "old.app").mkdir()
        (apps / "old.app/bin").write_text("x")
        (apps / "link.apk").symlink_to(main / "a.txt")
        places = Places(home, main, tmp, user_temp)
        places.support.mkdir(parents=True)
        (places.support / "cleanup-keep.txt").write_text(f"# kept\n{stay['keep file']}\n")
        old = time.time() - 30 * DAY
        for d, dirs, files in os.walk(base):
            for n in dirs + files:
                os.utime(os.path.join(d, n), (old, old), follow_symlinks=False)
        fresh = tree("aw-fresh")
        (apps / "new.apk").write_text("x")
        (apps / "half.app").mkdir()
        (apps / "half.app/bin").write_text("x")  # an old folder with one new file inside
        os.utime(apps / "half.app", (old, old))
        opened = with_parents([str(stay["open"] / "a.txt")])
        open_now = OpenNow(lambda: opened)

        want = {clean, apps / "old.apk", apps / "old.app", user_temp / "instruments1.ktrace",
                user_temp / "x.metallib.dSYM",
                home / ".gradle/daemon/8.11/daemon-1.out.log"}
        items = find(places, opened)
        going = {i.path for i in items if not i.why_kept}
        expect(f"goes: {sorted(p.name for p in going ^ want)}", going == want)
        expect("listing deletes nothing", all(p.exists() for p in want))
        expect("no lsof = nothing goes", all(i.why_kept for i in find(places, None)))

        # The world moves on between the list and the delete.
        def later(path: Path) -> Item:
            path.write_text("x")
            os.utime(path, (old, old))
            item = Item("app", path, apps, 7)
            expect(f"may go at first: {path.name}", not stays_because(places, item, [], opened))
            return item

        used, rebuilt, swapped = (later(apps / f"{n}.apk") for n in ("used", "rebuilt", "swapped"))
        rebuilt.path.write_text("new")
        (apps / "other").write_text("x")
        os.utime(apps / "other", (old, old))
        os.replace(apps / "other", swapped.path)  # another file, and an old one
        for item, now in ((used, with_parents([str(used.path)])), (rebuilt, opened), (swapped, opened)):
            expect(f"stays, judged again: {item.path.name}",
                   remove(places, item, OpenNow(lambda now=now: now))[0] == "stays" and item.path.exists())
            item.path.unlink(missing_ok=True)

        # A clean-up folder that was moved to another disk and linked back.
        moved = base / "disk2"
        os.rename(apps, moved)
        apps.symlink_to(moved)
        expect("a linked folder is not followed",
               not [i for i in find(places, opened) if i.kind == "app" and not i.why_kept])
        apps.unlink()
        os.rename(moved, apps)
        report(places, items, True, open_now=open_now)
        expect("a worktree needs --worktrees", clean.exists() and not (apps / "old.apk").exists())
        for i in items:
            if not i.why_kept:
                expect(f"delete {i.path.name}: {remove(places, i, open_now)}", not i.path.exists())
        for name, path in stay.items():
            expect(f"stays: {name}", (path / "a.txt").exists())
        for path in (fresh, apps / "new.apk", apps / "half.app/bin", apps / "old.txt",
                     apps / "link.apk", user_temp / "XcodeDistPipeline.~~~a", user_temp / "other.bin", tmp / "stray.apk", main / "a.txt",
                     home / ".gradle/daemon/8.11/registry.bin"):
            expect(f"stays: {path.name}", path.exists())
        refused = Item("worktree", stay["guard refuses"], home / "Developer", WORKTREE_DAYS)
        expect("a refusal is final",
               "guard refuses" in remove(places, refused, open_now)[1] and refused.path.exists())
        late = Item("worktree", stay["untracked"], tmp, WORKTREE_DAYS)
        expect("asked again before the delete",
               remove(places, late, open_now)[0] == "stays" and late.path.exists())
        for command in ("/Applications/Godot.app/Contents/MacOS/Godot --path game", "zsh tools/release.sh --ios",
                        "/usr/bin/xcodebuild archive", "adb -s X logcat", "xcrun devicectl device install"):
            expect(f"busy: {command}", bool(BUSY.search(command)))
        for command in ("adb -L tcp:5037 fork-server server --reply-fd 4", "/bin/zsh -l", "node claude"):
            expect(f"not busy: {command}", not BUSY.search(command))
    return bad


def main(argv: list) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    for flag in ("--delete", "--wait", "--inventory", "--install", "--uninstall",
                 "--worktrees"):
        ap.add_argument(flag, action="store_true")
    ap.add_argument("--selftest", nargs="?", const="all", choices=("all", "android-template"))
    ap.add_argument("--main", default=str(HERE.parent))
    ap.add_argument("--at", default="12:20")
    ap.add_argument("--from", dest="start", default="")
    a = ap.parse_args(argv)
    if a.selftest:
        return selftest(a.selftest)
    if sys.platform != "darwin":
        print("mac_cleanup: runs on the Mac only (--selftest runs anywhere)", file=sys.stderr)
        return 2
    if not re.fullmatch(r"([01]\d|2[0-3]):[0-5]\d", a.at):
        print("mac_cleanup: --at=HH:MM", file=sys.stderr)
        return 2
    if a.start and not re.fullmatch(r"\d{4}-\d\d-\d\d", a.start):
        print("mac_cleanup: --from=YYYY-MM-DD", file=sys.stderr)
        return 2
    user_temp = run(["getconf", "DARWIN_USER_TEMP_DIR"]).stdout.strip()
    if not user_temp or not (Path(a.main) / ".git").is_dir():
        print("mac_cleanup: no temp folder, or --main is not the main checkout", file=sys.stderr)
        return 2
    places = Places(Path.home(), Path(a.main), Path("/private/tmp"), Path(user_temp))
    if a.uninstall:
        return uninstall(places)
    if a.install:
        flags = [f for f, on in (("--delete", a.delete), ("--worktrees", a.worktrees),
                                 (f"--from={a.start}", a.start)) if on]
        return install(places, flags, a.at)
    if a.start and time.strftime("%Y-%m-%d") < a.start:
        a.delete = False
    if a.delete or a.wait:
        why = busy()
        for _ in range(18 if a.wait else 0):
            if not why:
                break
            time.sleep(600)
            why = busy()
        if why:
            print(f"mac_cleanup {time.strftime('%Y-%m-%d %H:%M')}: busy, nothing done: {why}")
            return 4
    code = report(places, find(places, open_paths()), a.delete, a.worktrees)
    if a.inventory:
        inventory(places)
    return code


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
