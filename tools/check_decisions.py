"""Decision records (docs/architecture/decisions/) are well formed, indexed, and written when due.

Usage:
    python3 -I tools/check_decisions.py                  every record and the index in decisions.md
    python3 -I tools/check_decisions.py --changed=BASE   the same, plus: a change since BASE that
                                                         touches DECISION_PATHS adds or changes a
                                                         record, or its change note has a
                                                         "## Decisions" section (CI, every PR)
    python3 -I tools/check_decisions.py --next           prints the next free record number
    python3 -I tools/check_decisions.py --selftest       checks the checker on a throw-away tree

Why (F, 2026-12-06, ADR-0001): the why of the code was spread over PR bodies, change notes the
weekly fold deletes, and project memory, so an optimisation or a regression fix could not see why
a system was built the way it is. TD-10's ladder of `extends` had no record of its load cost and
crashed every Android phone three weeks later (ADR-0002). A record is one Markdown file; this
check keeps the files readable by agents and the index in step, and asks a PR that touches the
paths where decisions are made to say which record it wrote, or why none.

Prints "check_decisions: OK" and exits 0, or one line per problem and exits 1.
"""

from __future__ import annotations

import importlib.util
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REC_DIR = "docs/architecture/decisions"
REMIND = "REMINDER: "
INDEX = "docs/architecture/decisions.md"
CHANGES = "docs/changes"

FIELDS = ("Status", "Date", "PRs", "Area", "Owner", "Guards")
SECTIONS = ("Context", "Decision", "Consequences", "Revisit when", "History")
AREAS = {"map", "city", "graphics", "performance", "gameplay", "audio", "tools", "pipeline",
         "process", "platform"}
STATUS = re.compile(r"^(accepted|retired|proposed \(lands with #\d+\)|replaced by ADR-(\d{4}))$")
NAME = re.compile(r"^(\d{4})-[a-z0-9]+(?:-[a-z0-9]+)*\.md$")

# Where technical decisions are made: a change to one of these paths must add or change a record,
# or say "## Decisions / - none: why" in its change note. Prefixes end in "/". Kept narrow on
# purpose: the inventory pages (systems.md, city-ai.md), the verify step list and re-recorded
# numbers change in most PRs without a decision. Tune it when it misses or nags (ADR-0001).
# 2026-12-10 (F: "ADR only for the global architecture, not every change"): the paths are the
# global ones only (platform and export, budgets and tiers, CI, the architecture pages), and a
# change there with no record is a REMINDER in the run's summary, not a failure. A malformed record,
# index or "## Decisions" line still fails.
DECISION_PATHS = (
    "game/project.godot",
    "game/export_presets.cfg",
    "game/scripts/tiers.gd",
    "game/scripts/gpu_quirks.gd",
    ".github/workflows/",
    "tools/ci_tier.py",
    "tools/export_ios.sh",
    "tools/export_android.sh",
    "tools/release.sh",
    "docs/TECHNICAL_DESIGN.md",
    "docs/architecture/",
)
NOT_DECISION_PATHS = (
    "docs/architecture/systems.md",
    "docs/architecture/city-ai.md",
    "docs/architecture/decisions.md",
    "docs/architecture/tech-debt.md",
    REC_DIR + "/",
)


def _changelog():
    """tools/changelog.py as a module, for its change-note parser (one reading of a note for both checks)."""
    spec = importlib.util.spec_from_file_location("_changelog_for_decisions", ROOT / "tools" / "changelog.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def _field(text: str, name: str) -> str | None:
    m = re.search(r"^- %s: (.+)$" % re.escape(name), text, re.M)
    return m.group(1).strip() if m else None


def read_records(root: Path) -> tuple[dict[str, dict], list[str]]:
    """{number: {file, title, status, area, date}} and the problems found in the files."""
    recs: dict[str, dict] = {}
    problems: list[str] = []
    rec_dir = root / REC_DIR
    if not rec_dir.is_dir():
        return recs, ["%s: missing" % REC_DIR]
    for f in sorted(rec_dir.iterdir()):
        if f.name == "README.md" or f.is_dir():
            continue
        where = "%s/%s" % (REC_DIR, f.name)
        m = NAME.match(f.name)
        if not m:
            problems.append("%s: name it NNNN-short-name.md (lower case, hyphens)" % where)
            continue
        num = m.group(1)
        text = f.read_text(encoding="utf-8")
        first = text.splitlines()[0] if text else ""
        t = re.match(r"^# ADR-(\d{4}): (\S.*)$", first)
        if not t:
            problems.append("%s: first line must be '# ADR-%s: the decision in one line'" % (where, num))
            continue
        if t.group(1) != num:
            problems.append("%s: title says ADR-%s, file name says %s" % (where, t.group(1), num))
        if num in recs:
            problems.append("%s: number %s also used by %s" % (where, num, recs[num]["file"]))
        rec = {"file": f.name, "title": t.group(2).strip()}
        for name in FIELDS:
            value = _field(text, name)
            if not value:
                problems.append("%s: missing the '- %s: ' line" % (where, name))
            rec[name.lower()] = value or ""
        if rec["status"] and not STATUS.match(rec["status"]):
            problems.append("%s: Status %r is not accepted, retired, 'proposed (lands with #N)' or "
                            "'replaced by ADR-NNNN'" % (where, rec["status"]))
        if rec["date"] and not re.match(r"^20\d\d-\d\d-\d\d$", rec["date"]):
            problems.append("%s: Date must be YYYY-MM-DD" % where)
        if rec["area"] and rec["area"] not in AREAS:
            problems.append("%s: Area %r is not one of %s" % (where, rec["area"], ", ".join(sorted(AREAS))))
        heads = re.findall(r"^## (.+?)\s*$", text, re.M)
        for s in SECTIONS:
            if s not in heads:
                problems.append("%s: missing the '## %s' section" % (where, s))
            else:
                body = text.split("## " + s, 1)[1].split("\n## ", 1)[0]
                if not body.strip():
                    problems.append("%s: section '%s' is empty" % (where, s))
        recs[num] = rec
    for num, rec in recs.items():
        m = STATUS.match(rec["status"] or "")
        if m and m.group(2):
            if m.group(2) not in recs:
                problems.append("%s/%s: replaced by ADR-%s, which does not exist" % (REC_DIR, rec["file"], m.group(2)))
            elif m.group(2) == num:
                problems.append("%s/%s: replaced by itself" % (REC_DIR, rec["file"]))
    return recs, problems


def check_index(root: Path, recs: dict[str, dict]) -> list[str]:
    """The index table in decisions.md has one row per record, in order, with its title and status."""
    problems: list[str] = []
    p = root / INDEX
    if not p.exists():
        return ["%s: missing" % INDEX]
    text = p.read_text(encoding="utf-8")
    if "## Decision records" not in text:
        return ["%s: missing the '## Decision records' table" % INDEX]
    block = text.split("## Decision records", 1)[1].split("\n## ", 1)[0]
    table = [ln.strip() for ln in block.splitlines() if ln.strip().startswith("|")]
    if len(table) < 2 or not re.match(r"^\|\s*Record\s*\|\s*Decision\s*\|\s*Area\s*\|\s*Date\s*\|\s*Status\s*\|$", table[0]) \
            or not re.match(r"^\|(\s*-{3,}\s*\|){5}$", table[1]):
        problems.append("%s: the index table must start with '| Record | Decision | Area | Date | Status |' and its '| --- |' line" % INDEX)
        table = [ln for ln in table if "ADR-" in ln]
    else:
        table = table[2:]
    seen: list[str] = []
    row_re = re.compile(r"^\| \[ADR-(\d{4})\]\(decisions/([^)]+)\) \| (.+?) \| (\S+) \| (\S+) \| (.+?) \|$")
    for ln in table:
        m = row_re.match(ln)
        if not m:
            problems.append("%s: index row not '| [ADR-NNNN](decisions/FILE) | title | area | date | status |': %s" % (INDEX, ln[:80]))
            continue
        num, fname, title, area, date, status = m.groups()
        seen.append(num)
        rec = recs.get(num)
        if not rec:
            problems.append("%s: index row ADR-%s has no record file" % (INDEX, num))
            continue
        if fname != rec["file"]:
            problems.append("%s: ADR-%s links %s, the file is %s" % (INDEX, num, fname, rec["file"]))
        for what, have, want in (("title", title, rec["title"]), ("area", area, rec["area"]),
                                 ("date", date, rec["date"]), ("status", status, rec["status"])):
            if have != want:
                problems.append("%s: ADR-%s %s in the index %r, in the record %r" % (INDEX, num, what, have, want))
    for num in recs:
        if num not in seen:
            problems.append("%s: ADR-%s (%s) has no index row" % (INDEX, num, recs[num]["file"]))
    if seen != sorted(seen):
        problems.append("%s: index rows are not in number order" % INDEX)
    if len(seen) != len(set(seen)):
        problems.append("%s: an ADR has two index rows" % INDEX)
    return problems


def _is_decision_path(path: str) -> bool:
    if any(path == p or (p.endswith("/") and path.startswith(p)) for p in NOT_DECISION_PATHS):
        return False
    return any(path == p or (p.endswith("/") and path.startswith(p)) for p in DECISION_PATHS)


def check_changed(root: Path, changed: list[tuple[str, str]], recs: dict[str, dict]) -> list[str]:
    """`changed` is [(git status letter, path)]. A record is never deleted. A change touching
    DECISION_PATHS adds or changes a record (a file NNNN-name.md directly in the folder), or its
    change note has a "## Decisions" section naming a record or saying "none: why"."""
    problems: list[str] = []
    rec_files: list[str] = []
    for status, path in changed:
        if not path.startswith(REC_DIR + "/"):
            continue
        rest = path[len(REC_DIR) + 1:]
        if "/" in rest or not NAME.match(rest):
            continue
        if status.startswith("D"):
            problems.append("%s: a record is never deleted; set its Status to 'replaced by ADR-NNNN' or 'retired'" % path)
        else:
            rec_files.append(path)
    paths = [p for _, p in changed]
    hits = [p for p in paths if _is_decision_path(p)]
    if not hits or rec_files:
        return problems
    notes = [p for st, p in changed if not st.startswith("D") and p.startswith(CHANGES + "/")
             and p.endswith(".md") and not p.endswith("README.md")]
    cl = _changelog() if notes else None
    said = False
    for n in notes:
        f = root / n
        if not f.exists():
            continue
        lines = cl.read_note(f)["sections"].get("Decisions", [])
        for ln in lines:
            m = re.match(r"^ADR-(\d{4})\b", ln)
            if m:
                if m.group(1) in recs:
                    said = True
                else:
                    problems.append("%s: ## Decisions names ADR-%s, which does not exist" % (n, m.group(1)))
            elif re.match(r"^none: \S.{7,}", ln):
                said = True
            else:
                problems.append("%s: ## Decisions lines are '- ADR-NNNN' or '- none: why (8+ characters)': %s" % (n, ln[:60]))
    if not said:
        problems.append(
            REMIND + "this change touches %s, where technical decisions are made. Do one of: (a) a new decision: add "
            "%s/%s-short-name.md (format in its README.md) and its row in %s; (b) add to the change note "
            "(docs/changes/YYYY-MM-DD-name.md) the two lines '## Decisions' and '- ADR-NNNN' naming the record it "
            "applies, or '## Decisions' and '- none: <why, 8+ characters>' when it decides nothing"
            % (", ".join(hits[:4]) + (" and %d more" % (len(hits) - 4) if len(hits) > 4 else ""), REC_DIR,
               next_number(root), INDEX))
    return problems


def run(root: Path, changed: list[tuple[str, str]] | None) -> list[str]:
    recs, problems = read_records(root)
    problems += check_index(root, recs)
    if changed is not None:
        problems += check_changed(root, changed, recs)
    return problems


def next_number(root: Path) -> str:
    recs, _ = read_records(root)
    return "%04d" % (max([int(n) for n in recs] or [0]) + 1)


def selftest() -> list[str]:
    fails: list[str] = []
    rec = ("# ADR-0001: Things are done one way\n\n- Status: accepted\n- Date: 2026-12-06\n- PRs: #1\n"
           "- Area: process\n- Owner: x.gd\n- Guards: none (a test)\n\n## Context\nc\n\n## Decision\nd\n\n"
           "## Consequences\nc\n\n## Revisit when\nr\n\n## History\n- 2026-12-06: written.\n")
    row = "| [ADR-0001](decisions/0001-one-way.md) | Things are done one way | process | 2026-12-06 | accepted |\n"
    index = "# Decisions\n\n## Decision records\n\n| Record | Decision | Area | Date | Status |\n| --- | --- | --- | --- | --- |\n%s\n## In force\n"

    top = tempfile.TemporaryDirectory(prefix="check_decisions_")
    count = [0]

    def tree(files: dict[str, str]) -> Path:
        count[0] += 1
        d = Path(top.name) / str(count[0])
        for name, text in files.items():
            p = d / name
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text, encoding="utf-8")
        return d

    base = {REC_DIR + "/0001-one-way.md": rec, REC_DIR + "/README.md": "x", INDEX: index % row}

    def expect(name: str, files: dict[str, str], changed: list[str] | None, ok: bool, needle: str = "") -> None:
        got = run(tree(files), None if changed is None else
                  [(c[0], c[1]) if isinstance(c, tuple) else ("M", c) for c in changed])
        if ok and got:
            fails.append("%s: expected OK, got %s" % (name, got[0]))
        if not ok and not got:
            fails.append("%s: expected a problem, got OK" % name)
        if not ok and got and needle and not any(needle in g for g in got):
            fails.append("%s: expected %r in %s" % (name, needle, got[0]))

    expect("good tree", base, None, True)
    expect("no index row", {**base, INDEX: index % ""}, None, False, "no index row")
    expect("index title drift", {**base, INDEX: index % row.replace("one way", "two ways")}, None, False, "title")
    expect("missing section", {**base, REC_DIR + "/0001-one-way.md": rec.replace("## Revisit when\nr\n\n", "")}, None, False, "Revisit when")
    expect("bad status", {**base, REC_DIR + "/0001-one-way.md": rec.replace("accepted", "maybe"),
                          INDEX: index % row.replace("accepted", "maybe")}, None, False, "Status")
    expect("replaced by missing", {**base, REC_DIR + "/0001-one-way.md": rec.replace("accepted", "replaced by ADR-0009"),
                                   INDEX: index % row.replace("accepted", "replaced by ADR-0009")}, None, False, "does not exist")
    expect("bad name", {**base, REC_DIR + "/1-One.md": rec}, None, False, "name it")
    expect("number mismatch", {**base, REC_DIR + "/0002-other.md": rec}, None, False, "file name says")
    expect("bad area", {**base, REC_DIR + "/0001-one-way.md": rec.replace("Area: process", "Area: misc"),
                        INDEX: index % row.replace("| process |", "| misc |")}, None, False, "Area")
    expect("decision path, nothing said", base, ["game/scripts/tiers.gd"], False, "where technical decisions")
    expect("decision path, record changed", base, ["game/scripts/tiers.gd", REC_DIR + "/0001-one-way.md"], True)
    expect("decision path, README only", base, ["game/scripts/tiers.gd", REC_DIR + "/README.md"], False, "where technical decisions")
    note_adr = "- x\n\n## Decisions\n- ADR-0001\n"
    note_none = "## Decisions\n- none: a new check for an existing rule\n"
    note_short = "## Decisions\n- none: n/a\n"
    note_bad = "## Decisions\n- ADR-0042\n"
    expect("note names a record", {**base, CHANGES + "/2026-12-06-a.md": note_adr}, [".github/workflows/verify.yml", CHANGES + "/2026-12-06-a.md"], True)
    expect("note says none", {**base, CHANGES + "/2026-12-06-a.md": note_none}, [".github/workflows/verify.yml", CHANGES + "/2026-12-06-a.md"], True)
    expect("note none too short", {**base, CHANGES + "/2026-12-06-a.md": note_short}, [".github/workflows/verify.yml", CHANGES + "/2026-12-06-a.md"], False, "none: why")
    expect("note names missing record", {**base, CHANGES + "/2026-12-06-a.md": note_bad}, [".github/workflows/verify.yml", CHANGES + "/2026-12-06-a.md"], False, "does not exist")
    expect("inventory page is not a decision path", base, ["docs/architecture/systems.md"], True)
    expect("other architecture page is", base, ["docs/architecture/extending.md"], False, "where technical decisions")
    expect("plain code is not", base, ["game/scripts/car.gd"], True)
    expect("CLAUDE.md is not (2026-12-10)", base, ["CLAUDE.md"], True)
    expect("tech-debt rows are not", base, ["docs/architecture/tech-debt.md"], True)
    got = run(tree(base), [("M", "game/scripts/tiers.gd")])
    if not got or not all(g.startswith(REMIND) for g in got):
        fails.append("a decision path with nothing said is a reminder, not a failure: %s" % got)
    expect("deleted record", base, [("D", REC_DIR + "/0002-gone.md")], False, "never deleted")
    expect("deleted record does not satisfy", base, [".github/workflows/verify.yml", ("D", REC_DIR + "/0002-gone.md")], False, "never deleted")
    expect("nested file is not a record", base, [".github/workflows/verify.yml", REC_DIR + "/fixtures/0001-x.md"], False, "where technical decisions")
    expect("Decisions text in the player's line", {**base, CHANGES + "/2026-12-06-a.md": "- see ## Decisions ADR-0001\n"},
           [".github/workflows/verify.yml", CHANGES + "/2026-12-06-a.md"], False, "where technical decisions")
    expect("wrapped none line", {**base, CHANGES + "/2026-12-06-a.md": "## Decisions\n- none: a new check\n  for an existing rule\n"},
           [".github/workflows/verify.yml", CHANGES + "/2026-12-06-a.md"], True)
    expect("index without header", {**base, INDEX: (index % row).replace("| Record | Decision | Area | Date | Status |\n| --- | --- | --- | --- | --- |\n", "")},
           None, False, "index table must start")
    expect("indented extra row", {**base, INDEX: index % (row + "  | [ADR-0009](decisions/0009-x.md) | X | process | 2026-12-06 | accepted |\n")},
           None, False, "no record file")
    top.cleanup()
    return fails


def main(argv: list[str]) -> int:
    if "--selftest" in argv:
        fails = selftest()
        for f in fails:
            print("check_decisions: selftest FAIL %s" % f)
        if fails:
            return 1
        print("check_decisions: selftest OK")
        return 0
    if "--next" in argv:
        print(next_number(ROOT))
        return 0
    changed = None
    for a in argv:
        if a.startswith("--changed="):
            base = a.split("=", 1)[1]
            out = subprocess.run(["git", "-C", str(ROOT), "diff", "--name-status", "--no-renames", base, "HEAD"],
                                 capture_output=True, text=True)
            if out.returncode != 0:
                print("check_decisions: git diff %s failed: %s" % (base, out.stderr.strip()))
                return 1
            changed = []
            for ln in out.stdout.splitlines():
                parts = ln.split("\t")
                if len(parts) >= 2:
                    changed.append((parts[0], parts[-1]))
    found = run(ROOT, changed)
    problems = [p for p in found if not p.startswith(REMIND)]
    for r in (p for p in found if p.startswith(REMIND)):
        # Not a failure (2026-12-10): a global-architecture path changed without a record.
        print("::notice title=Decision record?::%s" % r[len(REMIND):])
        summary = os.environ.get("GITHUB_STEP_SUMMARY")
        if summary:
            with open(summary, "a", encoding="utf-8") as f:
                f.write("**Decision record?** %s\n" % r[len(REMIND):])
    for p in problems:
        print("check_decisions: %s" % p)
    if problems:
        return 1
    recs, _ = read_records(ROOT)
    print("check_decisions: OK (%d records%s)" % (len(recs), "" if changed is None else ", %d changed files" % len(changed)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
