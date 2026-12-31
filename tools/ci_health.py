#!/usr/bin/env python3
"""Main's health on one page: every workflow and nightly step that is red on main, since when, and who owns it.

Usage:
    python3 -I tools/ci_health.py [--repo=OWNER/NAME] [--out=FILE] [--now=YYYY-MM-DDTHH:MM:SSZ]
    python3 -I tools/ci_health.py --selftest

Reads GitHub Actions through `gh api` (REST): the newest completed runs on main of verify, city,
nightly, release smoke, models, site and wiki, and, for a red nightly, the FAIL rows in its local
jobs' logs. For each red thing it finds the streak (the first red run since the last green one) and
its owner: a nightly row named in tools/ci_tier.py NIGHTLY_KNOWN_RED, until the date in
KNOWN_RED_UNTIL. Prints a Markdown page (and writes it to --out).

Exit 0 when everything is green or owned; 1 when something has been red for over 24 h with no
owner, an owner's date has passed, or a workflow has not completed a run for over 48 h (a dead
schedule is red too). Cancelled and skipped runs neither break nor end a streak.

Why (week review, 20 Dec 2026): the nightly was red every night from 5 Dec, the models deploy from
16 Dec, and the nightly's calls soak printed "0 friends' calls" on 18 and 19 Dec, the same bug F
found by hand on the phone; nobody read them. The daily red check (docs/build-train.md) runs this
every morning and opens a fix thread for each unowned red.
"""
from __future__ import annotations

import datetime as dt
import json
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ci_tier import KNOWN_RED_UNTIL, NIGHTLY_KNOWN_RED  # noqa: E402

REPO = "LubomirOlshansky/HotelWarszawianka"
# workflow file -> the runs that speak for main (event filter; "" = any event on main).
WORKFLOWS: dict[str, str] = {
    "verify.yml": "push",
    "city.yml": "push",
    "nightly.yml": "",
    "release-smoke.yml": "",
    "models.yml": "",
    "site.yml": "push",
    "wiki.yml": "push",
}
RED = {"failure", "timed_out", "startup_failure", "action_required"}
NEUTRAL = {"cancelled", "skipped", "neutral", "stale", None, ""}
UNOWNED_HOURS = 24
STALE_HOURS = 48
# One verify.sh table row: "<name>   FAIL   527s  detail" (nightly_summary.py ROW, after a log timestamp).
FAIL_ROW = re.compile(r"^\S+Z (?P<name>(?:run: )?[a-z0-9][a-z0-9 :+./-]*?)\s+FAIL\s+-?\d+s  (?P<detail>.*)$")


def ts(s: str) -> dt.datetime:
    return dt.datetime.fromisoformat(s.replace("Z", "+00:00"))


def gh(path: str) -> dict | str:
    out = subprocess.run(["gh", "api", path], capture_output=True, text=True, timeout=120)
    if out.returncode:
        raise RuntimeError("gh api %s: %s" % (path, out.stderr.strip()[:200]))
    try:
        return json.loads(out.stdout)
    except json.JSONDecodeError:
        return out.stdout


def streak(runs: list[dict]) -> dict:
    """runs newest first (completed ones). {'state': green|red|none, 'since': first red run's time,
    'last': newest decisive run, 'count': red runs in the streak}."""
    decisive = [r for r in runs if r.get("conclusion") not in NEUTRAL]
    if not decisive:
        return {"state": "none", "since": None, "last": runs[0] if runs else None, "count": 0}
    if decisive[0]["conclusion"] not in RED:
        return {"state": "green", "since": None, "last": decisive[0], "count": 0}
    red = []
    for r in decisive:
        if r["conclusion"] not in RED:
            break
        red.append(r)
    return {"state": "red", "since": red[-1]["created_at"], "last": decisive[0], "count": len(red)}


def failed_rows(log_text: str) -> list[tuple[str, str]]:
    """(step name, detail) of every FAIL row in a nightly job log, once each."""
    seen: dict[str, str] = {}
    for line in log_text.splitlines():
        m = FAIL_ROW.match(line)
        if m and m.group("name").strip() not in seen:
            seen[m.group("name").strip()] = m.group("detail").strip()
    return list(seen.items())


def owner(step: str, today: dt.date) -> tuple[str, bool]:
    """(owner text, still valid) for a nightly step name; ("", False) when nobody owns it."""
    text = NIGHTLY_KNOWN_RED.get(step, "")
    if not text:
        return "", False
    until = KNOWN_RED_UNTIL.get(step, "")
    try:
        valid = dt.date.fromisoformat(until) >= today
    except ValueError:
        valid = False
    return "%s (until %s)" % (text, until or "no date"), valid


def judge(items: list[dict], now: dt.datetime) -> tuple[list[str], list[dict]]:
    """items: {'what', 'state', 'since', 'owner', 'owned', 'last_at', 'detail'}. (page lines, problems)."""
    problems = []
    for it in items:
        age = (now - ts(it["since"])).total_seconds() / 3600 if it.get("since") else 0
        it["hours"] = age
        stale = it.get("last_at") and (now - ts(it["last_at"])).total_seconds() / 3600 > STALE_HOURS
        if it["state"] == "red" and not it["owned"] and (age > UNOWNED_HOURS or it.get("owner")):
            it["why"] = "owner's date passed" if it.get("owner") else "red %.0f h, no owner" % age
            problems.append(it)
        elif stale or it["state"] == "none":
            it["why"] = "no completed run for over %d h" % STALE_HOURS if stale else "no completed run"
            problems.append(it)
    lines = ["# Main's health, %s UTC" % now.strftime("%Y-%m-%d %H:%M"), ""]
    lines.append("**%s**: %d red (%d need an owner), %d green." % (
        "NEEDS AN OWNER" if problems else "OK", sum(1 for i in items if i["state"] == "red"), len(problems),
        sum(1 for i in items if i["state"] == "green")))
    lines += ["", "| what | state | red since | owner | detail |", "| --- | --- | --- | --- | --- |"]
    for it in sorted(items, key=lambda i: (i["state"] != "red", i["what"])):
        since = "%s (%.0f h)" % (it["since"][:16].replace("T", " "), it["hours"]) if it.get("since") else ""
        own = it.get("owner") or ("**none**" if it["state"] == "red" else "")
        if it in problems:
            own += " · **%s**" % it["why"]
        lines.append("| %s | %s | %s | %s | %s |" % (it["what"], it["state"], since, own.replace("|", "/"),
                                                   it.get("detail", "")[:160].replace("|", "/")))
    return lines, problems


def collect(repo: str, now: dt.datetime) -> list[dict]:
    items = []
    for wf, event in WORKFLOWS.items():
        q = "repos/%s/actions/workflows/%s/runs?branch=main&status=completed&per_page=40" % (repo, wf)
        if event:
            q += "&event=" + event
        runs = gh(q).get("workflow_runs", [])
        s = streak(runs)
        last = s["last"]
        it = {"what": "workflow " + wf, "state": s["state"], "since": s["since"], "owner": "", "owned": False,
              "last_at": last["created_at"] if last else None,
              "detail": (last or {}).get("html_url", "")}
        if wf == "nightly.yml" and s["state"] == "red":
            # The nightly's red is its steps' red: one row per failed step, each with its own owner.
            jobs = gh("repos/%s/actions/runs/%s/jobs?per_page=50" % (repo, last["id"])).get("jobs", [])
            steps: list[tuple[str, str]] = []
            for j in jobs:
                if j.get("conclusion") == "failure" and j["name"].startswith("local"):
                    log = gh("repos/%s/actions/jobs/%s/logs" % (repo, j["id"]))
                    steps += failed_rows(log if isinstance(log, str) else "")
            for name, detail in steps:
                text, valid = owner(name, now.date())
                items.append({"what": "nightly step " + name, "state": "red", "since": s["since"],
                              "owner": text, "owned": valid, "last_at": it["last_at"], "detail": detail})
            if steps:
                continue
            it["detail"] = "red, no FAIL row found in the local jobs (a shard died?): " + it["detail"]
        items.append(it)
    return items


def selftest() -> int:
    failed = 0
    now = ts("2026-12-20T09:00:00Z")
    run = lambda c, t: {"conclusion": c, "created_at": t, "id": 1}  # noqa: E731
    s = streak([run("cancelled", "2026-12-20T01:00:00Z"), run("failure", "2026-12-19T01:00:00Z"),
                run("failure", "2026-12-18T01:00:00Z"), run("success", "2026-12-17T01:00:00Z")])
    if (s["state"], s["since"], s["count"]) != ("red", "2026-12-18T01:00:00Z", 2):
        print("ci_health selftest: FAIL: streak %s" % s); failed += 1
    if streak([run("success", "x"), run("failure", "y")])["state"] != "green":
        print("ci_health selftest: FAIL: a green newest run is green"); failed += 1
    log = ("2026-12-20T02:03:10.5Z run: first10-run         FAIL    527s  exit 1, 1 error/warning lines: ERROR\n"
           "2026-12-20T02:03:11.5Z arrowdrive               PASS     46s  check_arrow_drive: OK\n"
           "2026-12-20T02:31:12.2Z run: first10-run         FAIL    527s  exit 1, 1 error/warning lines: ERROR\n"
           "2026-12-20T02:31:12.3Z RESULT: FAIL (1 failed, 0 warned, 6 passed of 7)\n"
           "2026-12-19T03:02:28.5Z calls soak 15 min   FAIL    564s  0 friends' calls, 2 rescue calls\n")
    rows = failed_rows(log)
    if [r[0] for r in rows] != ["run: first10-run", "calls soak 15 min"]:
        print("ci_health selftest: FAIL: rows %s" % rows); failed += 1
    items = [
        {"what": "a", "state": "red", "since": "2026-12-18T00:00:00Z", "owner": "", "owned": False,
         "last_at": "2026-12-20T01:00:00Z"},                                  # unowned, 57 h: problem
        {"what": "b", "state": "red", "since": "2026-12-20T02:00:00Z", "owner": "", "owned": False,
         "last_at": "2026-12-20T02:00:00Z"},                                  # unowned, 7 h: not yet
        {"what": "c", "state": "red", "since": "2026-12-10T00:00:00Z", "owner": "x (until 2026-12-30)",
         "owned": True, "last_at": "2026-12-20T01:00:00Z"},                   # owned: fine
        {"what": "d", "state": "red", "since": "2026-12-10T00:00:00Z", "owner": "x (until 2026-12-15)",
         "owned": False, "last_at": "2026-12-20T01:00:00Z"},                  # date passed: problem
        {"what": "e", "state": "green", "since": None, "owner": "", "owned": False,
         "last_at": "2026-12-15T01:00:00Z"},                                  # dead schedule: problem
    ]
    _lines, probs = judge(items, now)
    if sorted(p["what"] for p in probs) != ["a", "d", "e"]:
        print("ci_health selftest: FAIL: problems %s" % [p["what"] for p in probs]); failed += 1
    for k in NIGHTLY_KNOWN_RED:
        try:
            dt.date.fromisoformat(KNOWN_RED_UNTIL.get(k, ""))
        except ValueError:
            print("ci_health selftest: FAIL: NIGHTLY_KNOWN_RED %r has no KNOWN_RED_UNTIL date" % k); failed += 1
    print("ci_health selftest: %s" % ("FAIL" if failed else "OK"))
    return 1 if failed else 0


def main(argv: list[str]) -> int:
    opts = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "") for a in argv if a.startswith("--"))
    if "selftest" in opts:
        return selftest()
    now = ts(opts["now"]) if opts.get("now") else dt.datetime.now(dt.timezone.utc)
    try:
        items = collect(opts.get("repo") or REPO, now)
    except RuntimeError as e:
        print("ci_health: %s" % e)
        return 2
    lines, problems = judge(items, now)
    page = "\n".join(lines) + "\n"
    print(page)
    if opts.get("out"):
        Path(opts["out"]).write_text(page, encoding="utf-8")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
