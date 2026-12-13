"""Run Codex (Sol or Astra) the same way in every thread: briefs on stdin, logs out of sight, resumable.

Usage:
  python3 -I tools/codex_run.py start --out=DIR --brief=FILE [--scope=FILE ...] [--profile=sol|astra]
      [--mode=read|build] [--cwd=DIR] [--timeout=MIN]
  python3 -I tools/codex_run.py wait --out=DIR [--max=570]    # foreground wait, under 10 min a call
  python3 -I tools/codex_run.py status --out=DIR              # each part: running / done / failed, session id
  python3 -I tools/codex_run.py resume --out=DIR --part=NAME [--note=TEXT]   # continue a cut run
  python3 -I tools/codex_run.py usage                         # this week's Codex use, from the last session

  --profile  sol (default, gpt-6.2-sol) or astra (gpt-6.3-astra, only on F's word or for a whole-game
             hunt / cross-system plan, CLAUDE.md "Model routing"); both at high effort.
  --mode     read (default: sandbox read-only, for hunts, reviews, critiques, plans) or build
             (workspace-write, only in its own worktree: --cwd must be a git worktree that is not
             this checkout).
  --scope    one part per scope file (brief + scope); no scope = one part named "main".
  --cwd      the tree Codex works in (default: this checkout, read mode only).

Why (F, 2026-12-13, Codex/skills plan part B): every thread wrote its own Codex setup and flags,
and runs hung on stdin, died with "File name too long" (a brief passed in argv), died when the
Claude turn ended, ran at the model's low default effort, or flooded the thread with proxy noise.
This keeps one way: the login from tools/codex_auth.py (sync-in before, sync-out while waiting),
the HARD_RULES header in front of every brief (our Claude hooks do not guard Codex), the brief on
stdin, events to events-<part>.jsonl and stderr to log-<part>.txt (read only out-<part>.md), the
session id saved in run.json for `resume`, and `wait` that returns before 10 minutes so the thread
keeps its turn alive with one quiet call. A part that ends on a sign-in error is re-synced and
restarted once. Output stays local (build/ is gitignored); copy the out files to
/mnt/project-files/codex/<date>-<slug>/ when they are worth keeping (`-o` cannot write to the mount).
"""
import json
import os
import pathlib
import re
import signal
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import codex_auth  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
PROFILES = {"sol": "gpt-6.2-sol", "astra": "gpt-6.3-astra"}
EFFORT = "high"

HARD_RULES = """# Hard rules for this run (Around Warsaw, set by tools/codex_run.py)
- Never run git commands that write (commit, push, checkout, reset, stash, branch, rebase, merge).
- Never delete anything outside your working tree; never touch a parent folder of it.
- Every Godot game run passes --nosave and quits (--quit-after N or --shots=); engine flags
  before `--`, game flags after. Renderer steps (bake_city, shots, turntables, closeups) cannot run
  in your sandbox: list them under "Left for Claude" instead of retrying.
- No secrets, keys, device identifiers, emails or absolute home paths in any file you write.
- Report findings as a table first: id, severity S1-S4, file:line, trigger, fix. An S1 needs a
  repro. Report only what you can support; zero findings is a fine answer. No padding.
- Keep your final message under about 25 KB: decisions and the table first, detail after.
"""


def opts_of(argv: list[str]) -> tuple[str, dict[str, list[str]]]:
    cmd = next((a for a in argv if not a.startswith("--")), "")
    opts: dict[str, list[str]] = {}
    for a in argv:
        if a.startswith("--"):
            key, _, val = a[2:].partition("=")
            opts.setdefault(key, []).append(val)
    return cmd, opts


def one(opts: dict[str, list[str]], key: str, default: str = "") -> str:
    return opts.get(key, [default])[-1]


def load(out: pathlib.Path) -> dict:
    path = out / "run.json"
    if not path.is_file():
        sys.exit(f"codex_run: no run.json in {out}: start a run first")
    return json.loads(path.read_text(encoding="utf-8"))


def save(out: pathlib.Path, run: dict) -> None:
    tmp = out / "run.json.tmp"
    tmp.write_text(json.dumps(run, indent=1), encoding="utf-8")
    os.replace(tmp, out / "run.json")


def is_worktree_elsewhere(cwd: pathlib.Path) -> bool:
    """A build runs only in a git worktree that is not this checkout (so it never edits the thread's tree)."""
    if cwd.resolve() == ROOT.resolve():
        return False
    res = subprocess.run(["git", "-C", str(cwd), "rev-parse", "--show-toplevel"], capture_output=True, text=True)
    return res.returncode == 0 and pathlib.Path(res.stdout.strip()).resolve() == cwd.resolve()


def command(part: dict, run: dict, out: pathlib.Path) -> list[str]:
    sandbox = "read-only" if run["mode"] == "read" else "workspace-write"
    return ["codex", "exec", "--skip-git-repo-check", "--json", "-s", sandbox, "-m", run["model"],
        "-c", f'model_reasoning_effort="{EFFORT}"', "-C", run["cwd"], "-o", str(out / f"out-{part['name']}.md"), "-"]


def launch(part: dict, run: dict, out: pathlib.Path) -> None:
    """Start one part detached from this process; its brief goes on stdin (never argv)."""
    name = part["name"]
    with open(out / f"prompt-{name}.md", encoding="utf-8") as stdin, \
            open(out / f"events-{name}.jsonl", "w", encoding="utf-8") as events, \
            open(out / f"log-{name}.txt", "w", encoding="utf-8") as log:
        p = subprocess.Popen(command(part, run, out), stdin=stdin, stdout=events, stderr=log,
            start_new_session=True)
    part.update(pid=p.pid, started=time.time(), state="running")


def alive(pid: int) -> bool:
    """The part's process still runs (start detaches it, so wait reads /proc, not waitpid)."""
    try:
        os.kill(pid, 0)
    except OSError:
        return False
    try:
        state = pathlib.Path(f"/proc/{pid}/status").read_text().split("State:")[1].split("\n")[0]
    except (OSError, IndexError):
        return True  # no /proc (a Mac): the kill test is all there is
    return "zombie" not in state.lower()


def session_id(out: pathlib.Path, name: str) -> str:
    """The Codex session (thread) id from the first events that carry one."""
    path = out / f"events-{name}.jsonl"
    if not path.is_file():
        return ""
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines()[:50]:
        m = re.search(r'"(?:thread_id|session_id)"\s*:\s*"([0-9a-f-]{20,})"', line)
        if m:
            return m.group(1)
    return ""


def refresh(run: dict, out: pathlib.Path) -> None:
    """Update each running part: done, failed, timed out, or restarted once after a sign-in error."""
    shared = codex_auth.shared_path()
    codex_auth.sync_out(shared)  # a refresh in this container reaches the other threads within one poll
    for part in run["parts"]:
        name = part["name"]
        part["session"] = part.get("session") or session_id(out, name)
        if part["state"] != "running":
            continue
        if alive(part["pid"]):
            if time.time() - part["started"] > run["timeout_min"] * 60:
                os.killpg(part["pid"], signal.SIGTERM)
                part["state"] = "failed (timeout)"
            continue
        res = out / f"out-{name}.md"
        log = (out / f"log-{name}.txt").read_text(encoding="utf-8", errors="replace")
        if res.is_file() and res.stat().st_size > 0:
            part["state"] = "done"
        elif codex_auth.is_auth_error(log) and not part.get("auth_retry"):
            part["auth_retry"] = True
            codex_auth.ensure(shared)
            launch(part, run, out)
        else:
            tail = [l for l in log.splitlines() if l.strip() and "agent-proxy" not in l][-1:]
            part["state"] = "failed" + (f": {tail[0][:160]}" if tail else "")
    save(out, run)


def report(run: dict, out: pathlib.Path) -> None:
    for part in run["parts"]:
        mins = (time.time() - part["started"]) / 60 if part.get("started") else 0
        print(f"codex_run: {part['name']} {part['state']} ({mins:.0f} min, session {part.get('session') or '?'})"
            + (f" -> {out / ('out-' + part['name'] + '.md')}" if part["state"] == "done" else ""))


def start(opts: dict[str, list[str]]) -> int:
    out = pathlib.Path(one(opts, "out") or sys.exit("codex_run: --out=DIR is required"))
    brief = pathlib.Path(one(opts, "brief") or sys.exit("codex_run: --brief=FILE is required"))
    profile = one(opts, "profile", "sol")
    mode = one(opts, "mode", "read")
    if profile not in PROFILES or mode not in ("read", "build"):
        sys.exit("codex_run: --profile is sol or astra, --mode is read or build")
    cwd = pathlib.Path(one(opts, "cwd") or str(ROOT))
    if mode == "build" and not is_worktree_elsewhere(cwd):
        sys.exit("codex_run: a build runs only in its own worktree (git worktree add ...; --cwd=THAT)")
    if (out / "run.json").exists():
        sys.exit(f"codex_run: {out} already holds a run: use status/wait/resume, or a new --out")
    out.mkdir(parents=True, exist_ok=True)
    codex_auth.ensure()
    head = subprocess.run(["git", "-C", str(cwd), "rev-parse", "--short=12", "HEAD"], capture_output=True,
        text=True).stdout.strip()
    text = brief.read_text(encoding="utf-8")
    scopes = [pathlib.Path(s) for s in opts.get("scope", [])]
    run = {"profile": profile, "model": PROFILES[profile], "mode": mode, "cwd": str(cwd.resolve()), "head": head,
        "timeout_min": float(one(opts, "timeout", "60")), "parts": []}
    for scope in scopes or [None]:
        name = scope.stem.removeprefix("scope-") if scope else "main"
        body = f"{HARD_RULES}\nYour tree is at commit {head}.\n\n{text}"
        if scope:
            body += "\n\n" + scope.read_text(encoding="utf-8")
        (out / f"prompt-{name}.md").write_text(body, encoding="utf-8")
        run["parts"].append({"name": name})
    for part in run["parts"]:
        launch(part, run, out)
    save(out, run)
    print(f"codex_run: {len(run['parts'])} part(s) on {run['model']} ({mode}) at {head}; "
        f"now `python3 -I tools/codex_run.py wait --out={out}`")
    return 0


def wait(opts: dict[str, list[str]]) -> int:
    """Poll until every part ended or --max seconds passed (default 570: under a 10-minute tool call)."""
    out = pathlib.Path(one(opts, "out"))
    limit = time.time() + float(one(opts, "max", "570"))
    while True:
        run = load(out)
        refresh(run, out)
        if all(p["state"] != "running" for p in run["parts"]) or time.time() > limit:
            break
        time.sleep(15)
    report(run, out)
    running = [p for p in run["parts"] if p["state"] == "running"]
    if running:
        print("codex_run: still running: call wait again")
        return 3
    return 1 if any(p["state"] != "done" for p in run["parts"]) else 0


def resume(opts: dict[str, list[str]]) -> int:
    out = pathlib.Path(one(opts, "out"))
    run = load(out)
    part = next((p for p in run["parts"] if p["name"] == one(opts, "part")), None)
    if part is None:
        sys.exit("codex_run: --part must name one of " + ", ".join(p["name"] for p in run["parts"]))
    sid = part.get("session") or session_id(out, part["name"])
    if not sid:
        sys.exit("codex_run: no session id for that part: start it again instead")
    if part["state"] == "running" and alive(part["pid"]):
        sys.exit("codex_run: that part is still running")
    codex_auth.ensure()
    note = one(opts, "note", "Continue where you stopped and finish the task; end with your full final report.")
    sandbox = "read-only" if run["mode"] == "read" else "workspace-write"
    # `exec resume` takes no -s/--add-dir: the sandbox goes in as config keys.
    cmd = ["codex", "exec", "resume", sid, "--skip-git-repo-check", "--json", "-c", f'sandbox_mode="{sandbox}"', "-m", run["model"],
        "-c", f'model_reasoning_effort="{EFFORT}"', "-o", str(out / f"out-{part['name']}.md"), "-"]
    name = part["name"]
    (out / f"prompt-{name}-resume.md").write_text(note, encoding="utf-8")
    with open(out / f"prompt-{name}-resume.md", encoding="utf-8") as stdin, \
            open(out / f"events-{name}.jsonl", "a", encoding="utf-8") as events, \
            open(out / f"log-{name}.txt", "a", encoding="utf-8") as log:
        p = subprocess.Popen(cmd, stdin=stdin, stdout=events, stderr=log, cwd=run["cwd"], start_new_session=True)
    part.update(pid=p.pid, started=time.time(), state="running", session=sid)
    save(out, run)
    print(f"codex_run: resumed {name} (session {sid}); now wait")
    return 0


def usage() -> int:
    """Weekly use from the newest local session file (rate_limits.primary.used_percent)."""
    files = sorted((pathlib.Path.home() / ".codex/sessions").rglob("*.jsonl"), key=lambda p: p.stat().st_mtime)
    for path in reversed(files[-20:]):
        for line in reversed(path.read_text(encoding="utf-8", errors="replace").splitlines()):
            m = re.search(r'"primary"\s*:\s*\{[^}]*"used_percent"\s*:\s*([0-9.]+)', line)
            if m:
                print(f"codex_run: weekly Codex use {float(m.group(1)):.0f} % (from {path.name})")
                return 0
    print("codex_run: no usage figure in the local sessions yet")
    return 0


def main(argv: list[str]) -> int:
    cmd, opts = opts_of(argv)
    if cmd == "start":
        return start(opts)
    if cmd == "wait":
        return wait(opts)
    if cmd == "status":
        out = pathlib.Path(one(opts, "out"))
        run = load(out)
        refresh(run, out)
        report(run, out)
        return 0
    if cmd == "resume":
        return resume(opts)
    if cmd == "usage":
        return usage()
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
