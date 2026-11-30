#!/usr/bin/env python3
"""Merges the nightly run's tools/verify.sh tables into one summary (.github/workflows/nightly.yml).

Usage:
    python3 -I tools/nightly_summary.py --tables=DIR --expect=PART,PART... [--out=FILE] [--run-url=URL]
    python3 -I tools/nightly_summary.py --selftest

Each nightly shard saves its verify.sh output as DIR/<artifact>/table.txt with its part's name in
DIR/<artifact>/part.txt. This reads every table, keeps the rows of the final table (the lines
between verify.sh's header "check  result  time  detail" and its "RESULT:" line), and writes one
Markdown page: the verdict, the failed and warned steps first, every row with its shard, the parts
that left no table (a job that died or timed out counts as a FAIL), and the Mac-only list
(tools/ci_tier.py MAC_ONLY) so a green nightly is not read as the build gate. Prints the page, writes
it to --out, exits 1 when anything failed or a part is missing.

Why: the 24 `local` steps (the autopilot runs, the soaks, the streaming walk) ran only at the Mac's
build gate, so a break showed up days later (audit PR-G, 2026-11-30).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ci_tier import MAC_ONLY, NIGHTLY_KNOWN_RED  # noqa: E402

HEADER = re.compile(r"^check\s+result\s+time\s+detail\s*$")
ROW = re.compile(r"^(?P<name>.*?)\s+(?P<res>PASS|WARN|FAIL)\s+(?P<secs>-?\d+)s  (?P<detail>.*)$")


def parse_table(text: str) -> tuple[list[dict], str]:
    """The rows of verify.sh's final table and its RESULT line ("" when the run never got there)."""
    rows: list[dict] = []
    inside = False
    result = ""
    for line in text.splitlines():
        if HEADER.match(line):
            inside, rows = True, []
            continue
        if not inside:
            continue
        if line.startswith("RESULT:"):
            result = line.strip()
            break
        m = ROW.match(line)
        if m:
            rows.append({"name": m["name"].strip(), "res": m["res"], "secs": int(m["secs"]), "detail": m["detail"].strip()})
    return rows, result


def cell(s: str) -> str:
    return s.replace("|", "\\|").replace("\n", " ")


def summarise(parts: dict[str, str | None], expect: list[str], run_url: str = "",
              known: dict[str, str] | None = None) -> tuple[str, bool]:
    """parts: part name -> its table.txt text (None: no table). The page and whether it is green."""
    known = NIGHTLY_KNOWN_RED if known is None else known
    all_rows: list[dict] = []
    missing: list[str] = []
    unfinished: list[str] = []
    for part in expect + sorted(p for p in parts if p not in expect):
        text = parts.get(part)
        if text is None:
            missing.append(part)
            continue
        rows, result = parse_table(text)
        if not result:
            unfinished.append(part)
        for r in rows:
            all_rows.append(dict(r, part=part))
    fails = [r for r in all_rows if r["res"] == "FAIL"]
    known_fails = [r for r in fails if r["name"] in known]
    # A known red row that passed: its fix landed. It counts as a pass (the night stays green), and
    # the page says to remove its line, after this green run (docs/architecture/pipelines.md).
    now_passing = [r for r in all_rows if r["res"] == "PASS" and r["name"] in known]
    warns = [r for r in all_rows if r["res"] == "WARN"]
    passes = [r for r in all_rows if r["res"] == "PASS"]
    green = not fails and not missing and not unfinished
    minutes = sum(r["secs"] for r in all_rows) / 60
    out = ["# Nightly: the local steps", ""]
    verdict = "PASS" if green else "FAIL"
    out.append("**%s**: %d passed, %d warned, %d failed (%d of them known red) of %d rows in %d parts; %.0f min of steps."
               % (verdict, len(passes), len(warns), len(fails), len(known_fails), len(all_rows), len(expect), minutes))
    if run_url:
        out.append("")
        out.append("Run and step logs: " + run_url)
    for title, names in (("Parts with no table (the job died, was cancelled or timed out)", missing),
                         ("Parts whose table never reached its RESULT line", unfinished)):
        if names:
            out += ["", "## " + title, ""] + ["- " + n for n in names]
    if now_passing:
        out += ["", "## Known red, now passing: remove the line", "",
                "These rows are in tools/ci_tier.py NIGHTLY_KNOWN_RED and passed tonight: remove each line "
                "(this run is the green run that allows it).", ""]
        out += ["- %s (%s): %s" % (r["name"], r["part"], known[r["name"]]) for r in now_passing]
    if fails or warns:
        out += ["", "## Failed and warned", "", "| step | result | time | part | detail |", "| --- | --- | --- | --- | --- |"]
        for r in fails + warns:
            res = "FAIL, known red" if r["res"] == "FAIL" and r["name"] in known else r["res"]
            detail = r["detail"][:220] + (" · known red: " + known[r["name"]] if res != r["res"] else "")
            out.append("| %s | %s | %d s | %s | %s |" % (cell(r["name"]), res, r["secs"], r["part"], cell(detail)))
    out += ["", "## Every row", "", "| step | result | time | part |", "| --- | --- | --- | --- |"]
    for r in all_rows:
        res = r["res"]
        if r["name"] in known:
            res += ", known red" if res == "FAIL" else ", known red, now passing: remove the line" if res == "PASS" else ""
        out.append("| %s | %s | %d s | %s |" % (cell(r["name"]), res, r["secs"], r["part"]))
    out += ["", "## Not covered here (the Mac and the phones)", ""] + ["- " + m for m in MAC_ONLY]
    return "\n".join(out) + "\n", green


def read_parts(tables: Path) -> dict[str, str | None]:
    parts: dict[str, str | None] = {}
    for d in sorted(p for p in tables.iterdir() if p.is_dir()) if tables.is_dir() else []:
        part_file, table = d / "part.txt", d / "table.txt"
        if not part_file.exists():
            continue
        name = part_file.read_text(encoding="utf-8").strip()
        parts[name] = table.read_text(encoding="utf-8", errors="replace") if table.exists() else None
    return parts


SAMPLE = """note: something before the table
heli                     PASS    300s  live row printed while running

check                    result   time  detail
run: heli                PASS    412s  0 errors · rescue done in 88 s
run: police P1-P7        FAIL    530s  P2: pull-over at frame -1, caution at -1 (x.log) (+0 more)
lanedrive-grounded       WARN     90s  lanedrive-grounded: WARN slow lap
RESULT: FAIL (1 failed, 1 warned, 1 passed of 3)
Not covered: screenshots
"""


def selftest() -> int:
    failed = 0
    rows, result = parse_table(SAMPLE)
    want = [("run: heli", "PASS", 412), ("run: police P1-P7", "FAIL", 530), ("lanedrive-grounded", "WARN", 90)]
    if [(r["name"], r["res"], r["secs"]) for r in rows] != want or not result.startswith("RESULT: FAIL"):
        print("nightly_summary selftest: FAIL: parse_table read %s, %r" % (rows, result))
        failed += 1
    green_table = SAMPLE.replace("FAIL    530s", "PASS    530s")
    page, green = summarise({"local 1": green_table.replace("RESULT: FAIL", "RESULT: PASS")}, ["local 1"])
    if not green or "**PASS**" not in page or MAC_ONLY[0] not in page:
        print("nightly_summary selftest: FAIL: a green table did not give a green page")
        failed += 1
    page, green = summarise({"local 1": SAMPLE}, ["local 1"])
    if green or "| run: police P1-P7 | FAIL |" not in page:
        print("nightly_summary selftest: FAIL: a failed row did not fail the page")
        failed += 1
    page, green = summarise({"local 1": green_table.replace("RESULT: FAIL", "RESULT: PASS"), "local 2": None}, ["local 1", "local 2", "local 3"])
    if green or "- local 2" not in page or "- local 3" not in page:
        print("nightly_summary selftest: FAIL: a missing part did not fail the page")
        failed += 1
    page, green = summarise({"local 1": SAMPLE}, ["local 1"], known={"run: police P1-P7": "thread X"})
    if green or "| run: police P1-P7 | FAIL, known red |" not in page or "thread X" not in page:
        print("nightly_summary selftest: FAIL: a known red row was not marked, or it did not fail the page")
        failed += 1
    page, green = summarise({"local 1": green_table.replace("RESULT: FAIL", "RESULT: PASS")}, ["local 1"],
                            known={"run: police P1-P7": "thread X"})
    if not green or "known red, now passing: remove the line" not in page or "- run: police P1-P7 (local 1): thread X" not in page:
        print("nightly_summary selftest: FAIL: a known red row that passed was not a pass with its 'remove the line'")
        failed += 1
    cut = SAMPLE.split("RESULT:")[0]
    page, green = summarise({"local 1": cut}, ["local 1"])
    if green or "never reached its RESULT" not in page:
        print("nightly_summary selftest: FAIL: a table cut before RESULT did not fail the page")
        failed += 1
    print("nightly_summary selftest: %s" % ("FAIL" if failed else "OK"))
    return 1 if failed else 0


def main() -> int:
    args = sys.argv[1:]
    if "--selftest" in args:
        return selftest()
    opts = dict(a[2:].split("=", 1) for a in args if a.startswith("--") and "=" in a)
    if "tables" not in opts:
        print(__doc__)
        return 2
    expect = [p for p in opts.get("expect", "").split(",") if p]
    page, green = summarise(read_parts(Path(opts["tables"])), expect, opts.get("run-url", ""))
    print(page)
    if "out" in opts:
        Path(opts["out"]).write_text(page, encoding="utf-8")
    return 0 if green else 1


if __name__ == "__main__":
    sys.exit(main())
