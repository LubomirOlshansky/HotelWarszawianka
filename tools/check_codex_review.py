#!/usr/bin/env python3
"""Verify step `codexreview`: the Codex tools cannot lose a login, a checkpoint or a brief.

Usage: python3 -I tools/check_codex_review.py
codex_review.py: report_done (the marker must be the report's last line, not quoted prose),
read_checkpoint (blank or unknown sha refused), write_checkpoint (replaced in one step), --accept
(the collected sha copied to the -accepted file only on request), and that a checkpoint run refuses
--only (a part left out would be skipped for good) and several --pr options.
codex_auth.py (2026-12-13): the newest login wins, an older copy never overwrites a newer live copy
(two threads cannot undo each other's refresh), status never prints a token, sign-in errors are
recognised. codex_run.py: the brief goes on stdin (never argv, which died with "File name too long"),
every prompt starts with the hard rules, and a build refuses to run in this checkout.
"""
import base64
import contextlib
import importlib.util
import io
import json
import os
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("codex_review", ROOT / "tools/codex_review.py")
cr = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cr)

sys.path.insert(0, str(ROOT / "tools"))
import codex_auth as ca  # noqa: E402
import codex_run as run  # noqa: E402

fails: list[str] = []


def expect(name: str, cond: bool) -> None:
    if not cond:
        fails.append(name)


expect("complete", cr.report_done("1. S2 thing\n\nREVIEW-DONE: 3 findings\n"))
expect("one finding", cr.report_done("x\nREVIEW-DONE: 1 finding"))
expect("partial", not cr.report_done("Stopped before finishing. The result has no REVIEW-DONE: line."))
expect("quoted", not cr.report_done("REVIEW-DONE: 2 findings\nthen more text"))
expect("empty", not cr.report_done(""))


def exits(fn) -> bool:
    try:
        fn()
    except SystemExit:
        return True
    return False


head = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "cp.txt"
    f.write_text("\n")
    expect("blank refused", exits(lambda: cr.read_checkpoint(f, head)))
    f.write_text("49f5b3f5\n")
    expect("short sha refused", exits(lambda: cr.read_checkpoint(f, head)))
    f.write_text("0" * 40 + "\n")
    expect("unknown sha refused", exits(lambda: cr.read_checkpoint(f, head)))
    cr.write_checkpoint(f, head)
    expect("write then read", f.read_text().strip() == head and cr.read_checkpoint(f, head) == head)
    expect("no temp left", not (pathlib.Path(d) / "cp.txt.tmp").exists())
    f.write_text(head + "\n")
    expect("--only refused", exits(lambda: cr.main([f"--checkpoint={f}", "--only=tools"])))
    cr.write_checkpoint(f, head)
    expect("not accepted before --accept", not cr.accepted_path(f).exists())
    cr.main(["--accept", f"--checkpoint={f}"])
    expect("--accept copies the sha", cr.accepted_path(f).read_text().strip() == head)
    expect("accepted name", cr.accepted_path(f).name == "cp-accepted.txt")


def login(when: str, secret: str) -> bytes:
    payload = base64.urlsafe_b64encode(json.dumps({"exp": 1900000000}).encode()).decode().rstrip("=")
    return json.dumps({"auth_mode": "chatgpt", "last_refresh": when,
        "tokens": {"access_token": f"h.{payload}.{secret}", "refresh_token": secret}}).encode()


old_env = os.environ.pop("CODEX_AUTH_JSON_B64", None)
with tempfile.TemporaryDirectory() as d:
    d = pathlib.Path(d)
    shared, local = d / "mnt/.codex-auth/auth.json", d / "home/auth.json"
    os.environ["CODEX_AUTH_JSON_B64"] = base64.b64encode(login("2026-12-01T10:00:00Z", "SEEDSECRET")).decode()
    expect("seed from env", ca.sync_in(shared, local) == "env" and b"SEEDSECRET" in local.read_bytes())
    expect("seed written out", ca.sync_out(shared, local) and b"SEEDSECRET" in shared.read_bytes())
    shared.write_bytes(login("2026-12-09T10:00:00Z", "NEWERSECRET"))  # another thread refreshed
    expect("newest wins", ca.sync_in(shared, local) == "shared" and b"NEWERSECRET" in local.read_bytes())
    local.write_bytes(login("2026-12-05T10:00:00Z", "STALESECRET"))
    expect("older never overwrites", not ca.sync_out(shared, local) and b"NEWERSECRET" in shared.read_bytes())
    local.write_bytes(login("2026-12-12T10:00:00Z", "MINESECRET"))
    expect("refresh written back", ca.sync_out(shared, local) and b"MINESECRET" in shared.read_bytes())
    expect("mode 0600", (local.stat().st_mode & 0o777) == 0o600 and (shared.stat().st_mode & 0o777) == 0o600)
    shared.chmod(0o644)  # a copy left readable by an older writer is tightened on the next write
    local.write_bytes(login("2026-12-13T10:00:00Z", "LATERSECRET"))
    expect("rewrite tightens mode", ca.sync_out(shared, local) and (shared.stat().st_mode & 0o777) == 0o600)
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        ca.main(["status", f"--shared={shared}"])
    expect("status hides tokens", "SECRET" not in buf.getvalue() and "2030-03-17" in buf.getvalue())
    expect("no login -> empty", ca.sync_in(None, d / "none/auth.json") == "env")
    os.environ.pop("CODEX_AUTH_JSON_B64")
    expect("nothing at all", ca.sync_in(None, d / "none2/auth.json") == "")
if old_env is not None:
    os.environ["CODEX_AUTH_JSON_B64"] = old_env
expect("auth error seen", ca.is_auth_error("Error: refresh token was already used"))
expect("plain error not auth", not ca.is_auth_error("error: File name too long"))

job = {"mode": "read", "model": "m", "cwd": str(ROOT)}
cmd = run.command({"name": "a"}, job, pathlib.Path("/tmp/x"))
expect("brief on stdin", cmd[-1] == "-" and "-s" in cmd and cmd[cmd.index("-s") + 1] == "read-only")
expect("effort pinned", f'model_reasoning_effort="{run.EFFORT}"' in cmd)
expect("hard rules", "--nosave" in run.HARD_RULES and "git" in run.HARD_RULES)
expect("build not in this checkout", not run.is_worktree_elsewhere(ROOT))
expect("two --pr refused", exits(lambda: cr.main(["--pr=1", "--pr=2", "--dry-run"])))
# The refusals come from the option check itself, not from a fetch that happened to fail first.
expect("option check: --only with --checkpoint", exits(lambda: cr.check_opts({"checkpoint": ["x"], "only": ["tools"]})))
expect("option check: two --pr", exits(lambda: cr.check_opts({"pr": ["1", "2"]})))
expect("option check: one --pr passes", not exits(lambda: cr.check_opts({"pr": ["1"]})))
# The Android export plugin is a platform path (it sets Play's Vulkan requirements).
expect("export plugin is reviewed", cr.areas_of(["game/addons/nw_android_export/plugin.gd"]) == ["platform"])
expect("runtime add-on is reviewed", cr.areas_of(["game/addons/phantom_camera/scripts/managers/phantom_camera_manager.gd"]) == ["platform"])
for path in ("AGENTS.md", "game/addons/phantom_camera/LICENSE", "game/addons/debug_draw/README.md",
             "game/addons/autopilot/fonts/OFL-IBMPlexSans.txt"):
    expect(f"{path} stays quiet", cr.is_quiet(path) and not cr.areas_of([path]))
if fails:
    print("check_codex_review: FAIL: " + ", ".join(fails))
    sys.exit(1)
print("check_codex_review: OK")
