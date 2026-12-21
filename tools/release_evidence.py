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
2. nightly: the newest completed nightly run for the sha (a workflow_dispatch on the release
   branch, all local steps). Green passes. A red run passes only when every FAIL row it printed is
   named in --known (tools/release_known_red.txt, F's yes per line) and every local shard left a
   table. A shard that died with no FAIL row refuses.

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
from ci_health import failed_rows  # noqa: E402

REPO = "LubomirOlshansky/HotelWarszawianka"
NEUTRAL = {"cancelled", "skipped", "neutral", "stale", None, ""}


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
    url = run.get("html_url", "")
    if run["conclusion"] == "success":
        return True, ["nightly: green %s" % url]
    lines, ok = ["nightly: %s %s" % (run["conclusion"], url)], True
    for j in jobs:
        if not j["name"].startswith("local") or j.get("conclusion") == "success":
            continue
        rows = failed_rows(logs.get(j["id"], ""))
        if not rows:
            lines.append("  %s: %s with no FAIL row (died, timed out or cancelled): refused" % (j["name"], j.get("conclusion")))
            ok = False
        for name, detail in rows:
            step = re.sub(r"^run: ", "", name)
            why = known.get(name) or known.get(step)
            if why:
                lines.append("  known  %s: %s" % (name, why))
            else:
                lines.append("  RED    %s: %s" % (name, detail[:160]))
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
        if n is not None and n["conclusion"] != "success":
            jobs = gh("repos/%s/actions/runs/%s/jobs?per_page=50" % (repo, n["id"]))["jobs"]
            for j in jobs:
                if j["name"].startswith("local") and j.get("conclusion") != "success":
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
    jobs = [{"id": 1, "name": "local 1", "conclusion": "failure"}, {"id": 2, "name": "local 2", "conclusion": "success"},
            {"id": 3, "name": "summary", "conclusion": "failure"}]
    log = "2026-12-20T02:03:10.5Z run: first10-run         FAIL    527s  exit 1, ERROR: garage\n"
    run = {"conclusion": "failure", "html_url": "u"}
    if judge_nightly(run, jobs, {1: log}, {})[0]:
        print("release_evidence selftest: FAIL: an unknown red row must refuse"); failed += 1
    if not judge_nightly(run, jobs, {1: log}, {"first10-run": "F said yes"})[0]:
        print("release_evidence selftest: FAIL: a known red step (by step name) must pass"); failed += 1
    if judge_nightly(run, jobs, {1: ""}, {"first10-run": "x"})[0]:
        print("release_evidence selftest: FAIL: a shard with no FAIL row must refuse"); failed += 1
    if judge_nightly(None, [], {}, {})[0] or not judge_nightly({"conclusion": "success"}, [], {}, {})[0]:
        print("release_evidence selftest: FAIL: missing / green nightly"); failed += 1
    print("release_evidence selftest: %s" % ("FAIL" if failed else "OK"))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
