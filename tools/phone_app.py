"""The Android test app GitHub builds for the phone measurements (.github/workflows/phone-app.yml).

Usage (from the repository root):
    python3 -I tools/phone_app.py start --commit=FULL_SHA --suffix=perfNAME [--workflow-ref=main]
        anywhere with GitHub access: starts a build of that commit, prints "run=ID"
    python3 -I tools/phone_app.py fetch --run=ID --commit=FULL_SHA --suffix=perfNAME --dir=DIR --keystore=JKS --alias=NAME
        on the Mac: waits for the run, downloads, opens and re-signs the app with the Mac's own test key
        (password in AW_TEST_KEYSTORE_PASSWORD), prints "apk=PATH" and "package=ID". It installs nothing.
    python3 -I tools/phone_app.py reachable --repo=GIT_DIR --commit=FULL_SHA
        in the workflow only, before any of the commit's code is there: refuses a commit on no branch of ours
    python3 -I tools/phone_app.py prepare --app=CHECKOUT --suffix=perfNAME
        in the workflow only: turns a checkout of any commit into the test app's source (package id, flags from a file)
    python3 -I tools/phone_app.py pack --public-key=PEM --out=DIR --commit=SHA FILE
        in the workflow only: FILE encrypted for the Mac
    python3 -I tools/phone_app.py --selftest

The app is the release template's, so its times are a player's. It differs from a store build in three
ways: its own package id (never the Play one, so the player's game on a phone is not touched), no
statistics key (it sends nothing), and its flags come from a text file, one app for every run:
    /sdcard/Android/data/PACKAGE/files/args.txt       game flags, split at white space, no "--" (chmod 666)
    /sdcard/Android/data/PACKAGE/files/result.json    the fixed bench's result
    /sdcard/Android/data/PACKAGE/files/frames.txt     with --frame-log: a line a frame
The run is public, so the app is kept only encrypted (tools/release_github.py), and is signed there with a
key made for the run; the Mac's test key never leaves the Mac.
Exit codes: 0 done, 1 refused or failed, 2 usage.
"""
import argparse
import glob
import json
import os
import re
import secrets
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import release_github as rg  # noqa: E402
from safe_rm import safe_rmtree  # noqa: E402

WORKFLOW = "phone-app.yml"
ARTIFACT = "phone-app"
PLAY_PACKAGE = "com.olshanskysoft.nocnawarszawa"
FILES = "/sdcard/Android/data/%s/files/"
# Three changes to the test app's own copy of the game. Injected here and not kept in the game, so that no
# player's build can ever read a file of flags, and a commit older than this tool can be measured too.
# 1. release.gd's one reader of the command line reads args.txt on the phone; --nosave is always on. The
#    build's own steps (the bake, the shaders) start the same code on GitHub and keep their flags.
READER = re.compile(r"^static func game_args\(\) -> PackedStringArray:\n(?:\t.*\n)+", re.M)
ARGS = '''static func game_args() -> PackedStringArray:
\tif OS.get_name() != "Android":
\t\treturn pick(OS.get_cmdline_user_args(), OS.get_cmdline_args(), OS.is_debug_build(),
\t\t\t\tOS.has_feature(SMOKE_FEATURE))
\tvar file := FileAccess.open("@FILES@args.txt", FileAccess.READ)
\tvar args := PackedStringArray(["--nosave"])
\tif file != null:
\t\tvar words := RegEx.create_from_string(r"\\S+")
\t\tfor word: RegExMatch in words.search_all(file.get_as_text()):
\t\t\targs.append(word.get_string())
\tvar tree := Engine.get_main_loop() as SceneTree
@BENCH_START@\tprint("test args ", args)
\tif "--frame-log" in args and tree != null and not Engine.has_meta("framelog"):
\t\tEngine.set_meta("framelog", true)
\t\ttree.root.add_child.call_deferred((load("res://scripts/zz_framelog.gd") as GDScript).new())
\treturn args
'''
# 2. The fixed bench writes its result to a file beside it, with the count of frames over 33.3 ms.
REPORT = re.compile(r'^\tprint\("view result ", JSON\.stringify\(report\)\)\n', re.M)
BENCH_START = '''\tif not Engine.has_meta("phone_bench_started"):
\t\tfor arg: String in args:
\t\t\tif not arg.begins_with("--view-bench="):
\t\t\t\tcontinue
\t\t\tvar path := ProjectSettings.globalize_path("@FILES@result.json")
\t\t\tif FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
\t\t\t\tpush_error("phone view bench: could not clear the previous result")
\t\t\t\tif tree != null:
\t\t\t\t\ttree.quit(1)
\t\t\t\treturn PackedStringArray(["--nosave"])
\t\t\tEngine.set_meta("phone_bench_started", true)
\t\t\tbreak
'''
RESULT = '''\tprint("view result ", JSON.stringify(report))
\tif report.get("completed", false):
\t\treport["over33"] = Array(m._stats.frames).filter(func(x: float) -> bool: return x > 33.3).size()
\t\tvar path := ProjectSettings.globalize_path("@FILES@result.json")
\t\tvar temp := path + ".tmp"
\t\tvar result_file := FileAccess.open(temp, FileAccess.WRITE)
\t\tvar error := FileAccess.get_open_error()
\t\tif result_file != null:
\t\t\tvar text := JSON.stringify(report)
\t\t\tvar wrote := result_file.store_string(text)
\t\t\tresult_file.close()
\t\t\tif wrote and FileAccess.get_file_as_string(temp) == text:
\t\t\t\terror = DirAccess.rename_absolute(temp, path)
\t\t\telse:
\t\t\t\terror = ERR_FILE_CANT_WRITE
\t\tif error != OK:
\t\t\tif FileAccess.file_exists(temp):
\t\t\t\tDirAccess.remove_absolute(temp)
\t\t\tpush_error("phone view bench: could not publish result.json (" + error_string(error) + ")")
\t\t\tm.get_tree().quit(1)
\t\t\treturn
'''
# 3. The frame log of a guided drive, a script of its own.
FRAME_LOG = Path(__file__).resolve().parent / "phone_frame_log.gd"


def package_of(suffix: str) -> str:
    if not re.fullmatch(r"perf[a-z0-9]{1,16}", suffix):
        raise rg.Refused("a suffix is perf and 1 to 16 of a-z and 0-9 after it: %r" % suffix)
    return PLAY_PACKAGE + "." + suffix


def full_sha(text: str) -> str:
    if not re.fullmatch(r"[0-9a-f]{40}", text):
        raise rg.Refused("give the commit's full 40-letter sha, not %r" % text)
    return text


def once(pattern, new: str, text: str, what: str) -> str:
    out, count = re.subn(pattern, lambda _m: new, text)
    if count != 1:
        raise rg.Refused("%s: found %d times, expected once" % (what, count))
    return out


def reader_source(files: str, fixed_bench: bool) -> str:
    return ARGS.replace("@BENCH_START@", BENCH_START if fixed_bench else "").replace("@FILES@", files)


def result_source(files: str) -> str:
    return RESULT.replace("@FILES@", files)


def prepare(app: str, suffix: str) -> None:
    package = package_of(suffix)
    files = FILES % package
    export = Path(app, "tools", "export_android.sh")
    script = export.read_text(encoding="utf-8")
    if "--release-apk)" not in script:
        raise rg.Refused("this commit's export_android.sh has no --release-apk (it came on 2026-12-27, PR #2251)")
    script = once(r"(?m)^DEV_PACKAGE=.*$", "DEV_PACKAGE=" + package, script, "the test package id")
    script = once(r'package/name="Around Warsaw DEV"', 'package/name="AW %s"' % suffix, script, "the test app's name")
    if Path(app, "game", "data", "stats_key.json").exists():
        raise rg.Refused("a statistics key is in the checkout: a test app must send nothing")
    scripts = Path(app, "game", "scripts")
    release = scripts / "release.gd"
    harness = scripts / "dev_harness.gd"
    harness_source = harness.read_text(encoding="utf-8")
    # Older release-APK targets predate the view bench. A target with the bench still needs
    # exactly one report anchor, so a changed or duplicated anchor stops the build.
    fixed_bench = bool(REPORT.search(harness_source) or "func _view_frame(" in harness_source)
    if fixed_bench:
        harness_source = once(REPORT, result_source(files), harness_source, harness.name)
    reader = once(READER, reader_source(files, fixed_bench), release.read_text(encoding="utf-8"), release.name)
    log = once("@FILES@", files, FRAME_LOG.read_text(encoding="utf-8").replace("fills in @FILES@", "fills in the folder"), "the frame log")
    export.write_text(script, encoding="utf-8")
    release.write_text(reader, encoding="utf-8")
    if fixed_bench:
        harness.write_text(harness_source, encoding="utf-8")
    (scripts / "zz_framelog.gd").write_text(log, encoding="utf-8")
    print("package: %s\nflags: %sargs.txt" % (package, files))


def reachable(repo: str, commit: str) -> None:
    """Refuses a commit that is on no branch of this repository. GitHub serves a fork's pull request commit
    under the same address, and the build runs the commit's code."""
    got = rg.run(["git", "-C", repo, "cat-file", "--batch-check"], input=full_sha(commit) + "\n",
                 env=dict(os.environ, GIT_NO_LAZY_FETCH="1"))
    if " commit " not in got:
        raise rg.Refused("%s is on no branch of this repository: push it to one" % commit)
    branches = rg.run(["git", "-C", repo, "for-each-ref", "--contains=" + commit, "--format=%(refname)", "refs/heads"]).split()
    if not branches:
        raise rg.Refused("%s is on no branch of this repository: push it to one" % commit)
    print("on %d branch(es), %s one of them" % (len(branches), branches[0]))


def start(commit: str, suffix: str, ref: str) -> int:
    package_of(suffix)
    tag = secrets.token_hex(4)
    began = time.strftime("%Y-%m-%dT%H:%M", time.gmtime(time.time() - 120))
    rg.run(["gh", "api", "-X", "POST", "repos/%s/actions/workflows/%s/dispatches" % (rg.REPO, WORKFLOW),
            "-f", "ref=" + ref, "-f", "inputs[commit]=" + full_sha(commit), "-f", "inputs[suffix]=" + suffix,
            "-f", "inputs[tag]=" + tag], timeout=120)
    for _ in range(30):
        time.sleep(5)
        for r in rg.gh_json("repos/%s/actions/workflows/%s/runs?event=workflow_dispatch&created=%%3E%s&per_page=50"
                            % (rg.REPO, WORKFLOW, began))["workflow_runs"]:
            if tag in r.get("display_title", ""):
                return r["id"]
    raise rg.Refused("GitHub shows no run after the start: look at the Actions tab")


def right_run(r: dict, commit: str, suffix: str, ref: str) -> None:
    """Refuses a run that is not this workflow, started by hand on `ref`, for this commit and suffix."""
    if (r["path"].split("@")[0] != ".github/workflows/" + WORKFLOW or r["event"] != "workflow_dispatch"
            or r["head_branch"] != ref or r["display_title"].split()[:4] != ["phone", "app", commit, suffix]):
        raise rg.Refused("run %d is not a build of %s %s started from %s: %s, %s, %s, %r" % (
            r["id"], commit[:9], suffix, ref, r["path"], r["event"], r["head_branch"], r["display_title"]))


def wait(run_id: int, commit: str, suffix: str, ref: str, minutes: int = 120) -> None:
    for i in range(minutes):
        r = rg.gh_json("repos/%s/actions/runs/%d" % (rg.REPO, run_id))
        right_run(r, commit, suffix, ref)
        if r["status"] == "completed":
            if r["conclusion"] != "success":
                raise rg.Refused("run %d ended %s: %s" % (run_id, r["conclusion"], r["html_url"]))
            return
        if i % 5 == 0:
            print("  waiting for %s (%d min)" % (r["html_url"], i), file=sys.stderr, flush=True)
        time.sleep(60)
    raise rg.Refused("run %d is not done after %d min" % (run_id, minutes))


def file_name(commit: str, suffix: str) -> str:
    return "aw-%s-%s.apk" % (commit[:9], suffix)


def unpack(private: str, src: str, out: str, commit: str, suffix: str) -> str:
    """The app in the bundle `src`; refuses a bundle with any other file or file name before opening it."""
    if sorted(os.listdir(src)) != ["key.enc", "manifest.json", "payload.enc"]:
        raise rg.Refused("unexpected files in the download: %s" % sorted(os.listdir(src)))
    name = json.loads(Path(src, "manifest.json").read_text(encoding="utf-8")).get("file")
    if name != file_name(commit, suffix):
        raise rg.Refused("the bundle holds %r, not %s" % (name, file_name(commit, suffix)))
    return rg.unpack(private, src, out, commit)["path"]


def build_tool(name: str) -> str:
    """The newest installed Android build tool of that name."""
    home = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT") or os.path.expanduser("~/Library/Android/sdk")
    found = [p for p in glob.glob(os.path.join(home, "build-tools", "*", name)) if "-" not in Path(p).parent.name]
    if not found:
        raise rg.Refused("no %s under %s/build-tools (set ANDROID_HOME)" % (name, home))
    return max(found, key=lambda p: [int(n) for n in re.findall(r"\d+", Path(p).parent.name)])


def resign(apk: str, keystore: str, alias: str) -> None:
    if not os.environ.get("AW_TEST_KEYSTORE_PASSWORD"):
        raise rg.Refused("set AW_TEST_KEYSTORE_PASSWORD")
    signer = build_tool("apksigner")
    rg.run([signer, "sign", "--ks", keystore, "--ks-key-alias", alias,
            "--ks-pass", "env:AW_TEST_KEYSTORE_PASSWORD", apk])
    rg.run([signer, "verify", apk])


def check_package(said: str, suffix: str) -> None:
    """Refuses an app whose own package id is not the asked test one, whatever the run said."""
    if said != package_of(suffix):
        raise rg.Refused("the app is %r, not %s: don't install it" % (said, package_of(suffix)))


def fetch(a) -> None:
    if not os.path.exists(rg.PRIVATE_KEY):
        raise rg.Refused("no %s: run `release_github.py setup` on this Mac first" % rg.PRIVATE_KEY)
    package = package_of(a.suffix)
    wait(a.run, full_sha(a.commit), a.suffix, a.workflow_ref)
    os.makedirs(a.dir, exist_ok=True)
    src = os.path.join(a.dir, "download-%d" % a.run)
    safe_rmtree(src, a.dir)  # an earlier try's download
    rg.run(["gh", "run", "download", str(a.run), "--repo", rg.REPO, "--name", ARTIFACT, "--dir", src], timeout=1800)
    apk = unpack(rg.PRIVATE_KEY, src, a.dir, a.commit, a.suffix)
    safe_rmtree(src, a.dir)
    check_package(rg.run([build_tool("aapt2"), "dump", "packagename", apk]).strip(), a.suffix)
    resign(apk, a.keystore, a.alias)
    print("apk=%s\npackage=%s\nflags=%sargs.txt" % (apk, package, FILES % package))


def selftest_prepare() -> None:
    def refused(fn) -> bool:
        try:
            fn()
        except rg.Refused:
            return True
        return False
    for bad in ("", "perf", "dev", "perfA", "perf.b", "perfx;rm", "perf" + "a" * 17, "perfa\n"):
        assert refused(lambda: package_of(bad)), bad
    assert refused(lambda: full_sha("abc")) and full_sha("a" * 40)
    root = Path(__file__).resolve().parent.parent
    scratch = root / "build"
    scratch.mkdir(exist_ok=True)
    tmp = Path(tempfile.mkdtemp(prefix="phone-app-prepare-", dir=scratch))
    paths = ("tools/export_android.sh", "game/scripts/release.gd", "game/scripts/dev_harness.gd")

    def checkout(changed="", anchor=""):
        for name in paths:
            (tmp / name).parent.mkdir(parents=True, exist_ok=True)
            text = (root / name).read_text(encoding="utf-8")
            (tmp / name).write_text(text.replace(anchor, "gone") if name == changed else text, encoding="utf-8")

    try:
        checkout()
        prepare(tmp, "perfa")
        assert "\nDEV_PACKAGE=%s.perfa\n" % PLAY_PACKAGE in Path(tmp, "tools/export_android.sh").read_text()
        got = Path(tmp, "game/scripts/release.gd").read_text()
        assert FILES % (PLAY_PACKAGE + ".perfa") + "args.txt" in got and 'OS.get_name() != "Android"' in got and "static func pick(" in got
        assert refused(lambda: prepare(tmp, "play.x"))
        # An anchor that is gone stops the build: an app that ignores its flags would measure something else.
        for name, anchor in (("tools/export_android.sh", "DEV_PACKAGE="), ("tools/export_android.sh", "Around Warsaw DEV"),
                             ("game/scripts/release.gd", "func game_args"), ("game/scripts/dev_harness.gd", '"view result "')):
            checkout(name, anchor)
            assert refused(lambda: prepare(tmp, "perfa")), anchor
        # The first checkout with --release-apk predates the entire view-bench function.
        checkout()
        old_harness = "extends RefCounted\n"
        (tmp / paths[2]).write_text(old_harness)
        prepare(tmp, "perflegacy")
        assert (tmp / paths[2]).read_text() == old_harness
        assert "args.txt" in (tmp / paths[1]).read_text()
        assert "--frame-log" in (tmp / paths[1]).read_text()
        assert (tmp / "game/scripts/zz_framelog.gd").is_file()
    finally:
        safe_rmtree(tmp, scratch)


def selftest() -> None:
    selftest_prepare()

    def refused(fn) -> bool:
        try:
            fn()
        except rg.Refused:
            return True
        return False

    root = Path(__file__).resolve().parent.parent
    # The Mac's side: another run, other files, another name, another package.
    sha = "a" * 40
    good = {"id": 1, "path": ".github/workflows/" + WORKFLOW, "event": "workflow_dispatch", "head_branch": "main",
            "display_title": "phone app %s perfa 12ab" % sha}
    right_run(good, sha, "perfa", "main")
    for change in ({"path": ".github/workflows/verify.yml"}, {"event": "push"}, {"head_branch": "other"},
                   {"display_title": "phone app %s perfa 12ab" % ("b" * 40)}, {"display_title": "phone app %s perfb" % sha}):
        assert refused(lambda: right_run({**good, **change}, sha, "perfa", "main")), change
    check_package(PLAY_PACKAGE + ".perfa", "perfa")
    for bad in (PLAY_PACKAGE, PLAY_PACKAGE + ".perfb", PLAY_PACKAGE + ".dev", ""):
        assert refused(lambda: check_package(bad, "perfa")), bad
    with tempfile.TemporaryDirectory() as tmp:
        p = lambda *n: os.path.join(tmp, *n)
        Path(p("pub.pem")).write_text(rg.make_keys(p("mac.pem")))
        for name, ok in ((file_name(sha, "perfa"), True), ("other.apk", False)):
            Path(p(name)).write_bytes(b"app")
            rg.pack(p("pub.pem"), p("bundle-" + name), sha, "", "", p(name))
            assert refused(lambda: unpack(p("mac.pem"), p("bundle-" + name), p("out"), sha, "perfa")) != ok, name
        Path(p("bundle-" + file_name(sha, "perfa"), "more")).write_text("x")
        assert refused(lambda: unpack(p("mac.pem"), p("bundle-" + file_name(sha, "perfa")), p("out"), sha, "perfa"))
        # A commit on no branch (a fork's pull request), present in the repository or not.
        git = lambda *n: rg.run(["git", "-C", tmp, "-c", "user.name=t", "-c", "user.email=t", *n]).strip()
        git("init", "-q")
        git("commit", "-q", "--allow-empty", "-m", "on a branch")
        ours = git("rev-parse", "HEAD")
        stray = git("commit-tree", "HEAD^{tree}", "-p", "HEAD", "-m", "on none")
        reachable(tmp, ours)
        assert refused(lambda: reachable(tmp, stray)) and refused(lambda: reachable(tmp, sha))
    # A player's build reads no file of flags: the change lives in the test app's copy alone.
    assert "args.txt" not in (root / "game/scripts/release.gd").read_text()
    print("phone_app: OK")


def main(argv: list) -> int:
    if argv == ["--selftest"]:
        selftest()
        return 0
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    s = sub.add_parser("start")
    s.add_argument("--workflow-ref", default="main")
    f = sub.add_parser("fetch")
    f.add_argument("--workflow-ref", default="main")
    f.add_argument("--run", type=int, required=True)
    for name in ("--dir", "--keystore", "--alias"):
        f.add_argument(name, required=True)
    p = sub.add_parser("prepare")
    p.add_argument("--app", required=True)
    c = sub.add_parser("reachable")
    c.add_argument("--repo", required=True)
    k = sub.add_parser("pack")
    k.add_argument("--public-key", required=True)
    k.add_argument("--out", required=True)
    k.add_argument("file")
    for x in (s, f, c, k):
        x.add_argument("--commit", required=True)
    for x in (s, f, p):
        x.add_argument("--suffix", required=True)
    a = ap.parse_args(argv)
    try:
        if a.command == "start":
            print("run=%d" % start(a.commit, a.suffix, a.workflow_ref))
        elif a.command == "fetch":
            fetch(a)
        elif a.command == "prepare":
            prepare(a.app, a.suffix)
        elif a.command == "reachable":
            reachable(a.repo, a.commit)
        else:
            rg.pack(a.public_key, a.out, full_sha(a.commit), "", "", a.file)
    except (rg.Refused, OSError, subprocess.TimeoutExpired) as why:
        print("phone_app: %s" % why, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
