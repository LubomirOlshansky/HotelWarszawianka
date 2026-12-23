#!/usr/bin/env python3
"""The CI evidence a release cut needs, for one exact commit (tools/release.sh's gate, docs/build-train.md).

Usage:
    python3 -I tools/release_evidence.py --sha=FULL_SHA [--branch=REF] [--repo=OWNER/NAME] [--known=FILE]
    python3 -I tools/release_evidence.py --selftest

Two checks, both on runs whose head_sha is exactly --sha (never an ancestor: a later merge or a
cherry-pick can break what an older commit passed):

1. verify: the newest COMPLETED run for the sha among main's push runs and workflow_dispatch runs
   (never a pull_request run: tier-limited, and it tests a merge with main). It must be a success.
   A newer red run beats an older green one. A cancelled run doesn't count either way.
2. nightly: the newest completed nightly run for the sha (scheduled or dispatched on the release
   branch). Map setup must succeed and every shard in the full nightly plan must run its expected
   steps and finish its RESULT table. Any WARN refuses. A red run passes only when every FAIL row
   is named in --known (tools/release_known_red.txt, F's yes per line).

When a run is missing, prints the gh api command that dispatches it on --branch and exits 1.
Exit 0: both proven; 1: refused or missing; 2: GitHub did not answer.

Why (week review, 20 Dec 2026): on 19 Dec the cut's push run was cancelled by the next merge
(concurrency group verify-main), so release.sh refused the build; and release.sh's fast gate
skipped the long local steps, so the calls soak, red since 11 Dec, was found on cut day.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ci_tier import nightly_plan  # noqa: E402
from nightly_summary import parse_table  # noqa: E402

REPO = "LubomirOlshansky/HotelWarszawianka"
NEUTRAL = {"cancelled", "skipped", "neutral", "stale", None, ""}
LOG_TIMESTAMP = re.compile(r"^\d{4}-\d{2}-\d{2}T\S+Z ", re.M)
LOG_COLOR = re.compile(r"\x1b\[[0-9;]*m")
SHARD_STEPS = re.compile(r"^[ \t]*STEPS: ([a-z0-9,-]+)[ \t]*$", re.M)


def gh(path: str):
    out = subprocess.run(["gh", "api", path], capture_output=True, text=True, timeout=120)
    if out.returncode:
        raise RuntimeError("gh api %s: %s" % (path, out.stderr.strip()[:200]))
    try:
        return json.loads(out.stdout)
    except json.JSONDecodeError:
        return out.stdout


## A job log from the REST API. Newer gh (2.9x on the Mac) refuses to print a body with terminal
## escape sequences unless told to, and CI logs carry colour codes; older gh has no such flag. So try
## with the flag, fall back without it, and strip the codes either way: the judge reads plain rows.
ANSI = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")


def gh_log(path: str) -> str:
    for extra in (["--allow-escape-sequences"], []):
        out = subprocess.run(["gh", "api", *extra, path], capture_output=True, text=True, timeout=120)
        if out.returncode == 0:
            return ANSI.sub("", out.stdout)
        if not extra or "allow-escape-sequences" not in out.stderr:
            break
    raise RuntimeError("gh api %s: %s" % (path, out.stderr.strip()[:200]))


def newest_decisive(runs: list[dict], events: set[str], branch_main_for_push: bool = True) -> dict | None:
    """The newest completed, not-cancelled run among `events` (a push counts only on main)."""
    ok = []
    for r in runs:
        if r.get("status") != "completed" or r.get("conclusion") in NEUTRAL or r.get("event") not in events:
            continue
        if r["event"] == "push" and branch_main_for_push and r.get("head_branch") != "main":
            continue
        ok.append(r)
    ok.sort(key=lambda r: r.get("created_at", ""), reverse=True)
    return ok[0] if ok else None


def known_rows(path: str) -> dict[str, str]:
    """release_known_red.txt: `name | reason` lines (a step name or a nightly row name)."""
    out = {}
    try:
        text = Path(path).read_text(encoding="utf-8")
    except OSError:
        return out
    for line in text.splitlines():
        if line.strip().startswith("#") or "|" not in line:
            continue
        name, why = line.split("|", 1)
        out[name.strip()] = why.strip()
    return out


def judge_nightly(run: dict | None, jobs: list[dict], logs: dict[int, str], known: dict[str, str]) -> tuple[bool, list[str]]:
    """(ok, lines) for the nightly evidence."""
    if run is None:
        return False, ["nightly: no completed run on this commit"]
    conclusion = run["conclusion"]
    lines = ["nightly: %s %s" % (conclusion, run.get("html_url", ""))]
    if conclusion not in ("success", "failure"):
        return False, lines + ["  nightly did not finish: refused"]
    by_name = {job["name"]: job for job in jobs}
    setup = by_name.get("map setup", {}).get("conclusion")
    if setup != "success":
        return False, lines + ["  map setup: %s: refused" % (setup or "missing")]

    ok, has_failures = True, False
    for shard in nightly_plan()["matrix"]["include"]:
        part = shard["part"]
        job = by_name.get(part, {})
        outcome = job.get("conclusion")
        if outcome not in ("success", "failure"):
            lines.append("  %s: %s: refused" % (part, outcome or "missing"))
            ok = False
            continue
        log = LOG_COLOR.sub("", LOG_TIMESTAMP.sub("", logs.get(job["id"], "")))
        # The runner logs the STEPS environment variable passed to verify.sh --only.
        steps = SHARD_STEPS.findall(log)
        expected = shard["steps"].split(",")
        if len(steps) != 1 or sorted(steps[0].split(",")) != sorted(expected):
            lines.append("  %s: expected steps %s; logged %s: refused"
                         % (part, shard["steps"], ", ".join(steps) or "none"))
            ok = False
            continue

        rows, result = parse_table(log)
        passes, warns, fails = (sum(row["res"] == status for row in rows) for status in ("PASS", "WARN", "FAIL"))
        # A step can print multiple rows (police-runs), so reconcile the counts with the footer.
        footer = ("RESULT: FAIL (%d failed, %d warned, %d passed of %d)" % (fails, warns, passes, len(rows))
                  if fails else "RESULT: PASS (%d passed, %d warned of %d)" % (passes, warns, len(rows)))
        if len(rows) < len(expected) or result != footer or outcome != ("failure" if fails else "success"):
            lines.append("  %s: no complete final RESULT table matching the job conclusion: refused" % part)
            ok = False
            continue

        has_failures |= fails > 0
        for row in rows:
            name, detail = row["name"], row["detail"][:160]
            if row["res"] == "WARN":
                lines.append("  WARN   %s: %s" % (name, detail))
                ok = False
            elif row["res"] == "FAIL":
                why = known.get(name) or known.get(name.removeprefix("run: "))
                if why:
                    lines.append("  known  %s: %s" % (name, why))
                else:
                    lines.append("  RED    %s: %s" % (name, detail))
                    ok = False
    if ok and has_failures != (conclusion == "failure"):
        lines.append("  nightly conclusion disagrees with the shard tables: refused")
        ok = False
    return ok, lines


def main(argv: list[str]) -> int:
    opts = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "") for a in argv if a.startswith("--"))
    if "selftest" in opts:
        return selftest()
    sha, repo = opts.get("sha", ""), opts.get("repo") or REPO
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        print("release_evidence: --sha must be a full 40-character commit")
        return 1
    branch = opts.get("branch") or "BRANCH"
    known = known_rows(opts.get("known") or str(Path(__file__).resolve().parent / "release_known_red.txt"))
    dispatch = "gh api -X POST repos/%s/actions/workflows/%%s/dispatches -f ref=%s" % (repo, branch)
    try:
        vruns = gh("repos/%s/actions/workflows/verify.yml/runs?head_sha=%s&per_page=50" % (repo, sha))["workflow_runs"]
        nruns = gh("repos/%s/actions/workflows/nightly.yml/runs?head_sha=%s&per_page=20" % (repo, sha))["workflow_runs"]
        v = newest_decisive(vruns, {"push", "workflow_dispatch"})
        n = newest_decisive(nruns, {"workflow_dispatch", "schedule"})
        jobs, logs = [], {}
        if n is not None and n["conclusion"] in ("success", "failure"):
            jobs = gh("repos/%s/actions/runs/%s/jobs?per_page=50" % (repo, n["id"]))["jobs"]
            for j in jobs:
                # Every finished shard's log is read: the judge checks its STEPS line and RESULT table.
                if j["name"].startswith("local ") and j.get("conclusion") in ("success", "failure"):
                    logs[j["id"]] = gh_log("repos/%s/actions/jobs/%s/logs" % (repo, j["id"]))
    except (RuntimeError, KeyError) as e:
        print("release_evidence: GitHub did not answer: %s" % e)
        return 2
    ok = True
    if v is None:
        print("verify: no completed push-on-main or workflow_dispatch run on %s: %s" % (sha[:12], dispatch % "verify.yml"))
        ok = False
    elif v["conclusion"] != "success":
        print("verify: newest run on %s is %s (%s): refused" % (sha[:12], v["conclusion"], v.get("html_url", "")))
        ok = False
    else:
        print("verify: green (%s %s)" % (v["event"], v.get("html_url", "")))
    nok, lines = judge_nightly(n, jobs, logs, known)
    print("\n".join(lines))
    if n is None:
        print("  dispatch it on the release branch (all local steps, ~1 h): " + dispatch % "nightly.yml")
    ok = ok and nok
    print("release_evidence: %s on %s" % ("OK" if ok else "REFUSED", sha[:12]))
    return 0 if ok else 1


def selftest() -> int:
    failed = 0
    r = lambda c, t, e="push", b="main", s="completed": {"conclusion": c, "created_at": t, "event": e,  # noqa: E731
                                                          "head_branch": b, "status": s}
    v = newest_decisive([r("success", "1"), r("cancelled", "3"), r("failure", "2", "workflow_dispatch", "rel"),
                         r("success", "4", "pull_request", "x")], {"push", "workflow_dispatch"})
    if not v or v["conclusion"] != "failure":
        print("release_evidence selftest: FAIL: a newer red dispatch must beat an older green push"); failed += 1
    v = newest_decisive([r("success", "5", "push", "claude/x")], {"push", "workflow_dispatch"})
    if v is not None:
        print("release_evidence selftest: FAIL: a push off main is not evidence"); failed += 1

    def fixture(matrix: list[dict], outcomes: dict[str, str]) -> tuple[list[dict], dict[int, str]]:
        jobs = [{"id": 100, "name": "map setup", "conclusion": "success"}]
        logs = {}
        for job_id, shard in enumerate(matrix, 1):
            steps = shard["steps"].split(",")
            statuses = [outcomes.get(step, "PASS") for step in steps]
            rows = ["run: %-18s %-5s 527s  fixture" % (step, status) for step, status in zip(steps, statuses)]
            if "police-runs" in steps:
                rows.append("run: police part two    PASS  527s  fixture")
                statuses.append("PASS")
            passes, warns, fails = (statuses.count(status) for status in ("PASS", "WARN", "FAIL"))
            result = ("RESULT: FAIL (%d failed, %d warned, %d passed of %d)" % (fails, warns, passes, len(rows))
                      if fails else "RESULT: PASS (%d passed, %d warned of %d)" % (passes, warns, len(rows)))
            lines = ["\x1b[36;1m  STEPS: " + shard["steps"] + "\x1b[0m", *rows,
                     "check   result   time  detail", *rows, result]
            logs[job_id] = "".join("2026-12-20T02:03:10.5Z " + line + "\n" for line in lines)
            jobs.append({"id": job_id, "name": shard["part"], "conclusion": "failure" if fails else "success"})
        return jobs, logs

    full = nightly_plan()["matrix"]["include"]
    red = r("failure", "1", "schedule")
    green = r("success", "2", "workflow_dispatch")
    jobs, logs = fixture(full, {"first10-run": "FAIL"})
    red_id = next(j["id"] for j in jobs if j["conclusion"] == "failure")
    known = {"first10-run": "F said yes"}
    selected = newest_decisive([red, green], {"schedule", "workflow_dispatch"})
    partial_jobs, partial_logs = fixture([{"part": "local 1", "steps": "coffee"}], {})
    warn_jobs, warn_logs = fixture(full, {"trzy-mosty": "WARN"})
    green_jobs, green_logs = fixture(full, {})
    failed_setup = {"id": 100, "name": "map setup", "conclusion": "failure"}
    checks = [
        ("partial green after full red", selected, partial_jobs, partial_logs, {}, False),
        ("failed map setup", red, [failed_setup], {}, known, False),
        ("interrupted shard", red, jobs, logs | {red_id: logs[red_id].split("RESULT:")[0]}, known, False),
        ("complete table with a WARN", green, warn_jobs, warn_logs, {"trzy-mosty": "F said yes"}, False),
        ("unknown red", red, jobs, logs, {}, False),
        ("known red by step name", red, jobs, logs, known, True),
        ("failed map setup with shard reports", red, [failed_setup, *jobs[1:]], logs, known, False),
        ("mismatched RESULT counts", red, jobs, logs | {red_id: logs[red_id].replace("1 failed", "2 failed")}, known, False),
        ("failed shard without logs", red, jobs, {}, known, False),
        ("missing nightly", None, [], {}, {}, False),
        ("full green nightly", green, green_jobs, green_logs, {}, True),
    ]
    for label, run, job_list, job_logs, allowed, want in checks:
        got, _ = judge_nightly(run, job_list, job_logs, allowed)
        if got != want:
            print("release_evidence selftest: FAIL: %s (expected %s)" % (label, "pass" if want else "refusal"))
            failed += 1
    print("release_evidence selftest: %s" % ("FAIL" if failed else "OK"))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
