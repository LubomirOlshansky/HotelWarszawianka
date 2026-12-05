"""Per-PR rows for docs/PHONE-CHECK.md and docs/QUESTIONS.md, and their fold (2026-12-03).

Usage:
    python3 -I tools/pr_lists.py            same as --check
    python3 -I tools/pr_lists.py --check    every file in docs/phone-check/ and docs/questions/ is well formed and
                                            every phone-check id is unique, also against docs/PHONE-CHECK.md
    python3 -I tools/pr_lists.py --fold     moves the files' rows into the two big files, deletes the files
    python3 -I tools/pr_lists.py --selftest checks the checker and the fold on a throw-away copy

Why: every PR appended a row to the same two files, so every PR conflicted as soon as main moved,
and each conflict meant a merge of main and a fresh CI run. A PR now adds ONE FILE of its own and
never touches the big files (the same idea as docs/changes/, folded by the same weekly pull request:
tools/changelog.py --fold calls this fold).

A phone check, docs/phone-check/<id>.md (the file name is the row's id, unique, lower case, with a letter):

    part: 1
    | <id> | Do | Look for | From |

`part` is the section of PHONE-CHECK.md (1 to 5) the row joins; the row goes to the end of that table.

A question or a lane, docs/questions/YYYY-MM-DD-short-name.md:

    section: Waiting
    - **2026-12-03 · gameplay · Title (default built)** — the text, as long as it needs.

or `section: In progress` and one table row `| lane | item | session | since |`. A Waiting entry joins the top
of the list (newest first); an In progress row joins the end of its table. Answering a question or
freeing a lane still edits QUESTIONS.md by hand (rare; the line only moves or goes).
"""

from __future__ import annotations

import re
import shutil
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from safe_rm import safe_rmtree  # noqa: E402  every folder clear goes through it (CLAUDE.md)
PHONE_DIR = "docs/phone-check"
QUEST_DIR = "docs/questions"
PHONE_FILE = "docs/PHONE-CHECK.md"
QUEST_FILE = "docs/QUESTIONS.md"
ID_RE = re.compile(r"(?=[0-9a-z]*[a-z])[0-9a-z]{2,40}$")
QUEST_NAME = re.compile(r"(20\d\d-\d\d-\d\d)-[a-z0-9][a-z0-9-]*\.md$")
PARTS = ("1", "2", "3", "4", "5")
SECTIONS = ("Waiting", "In progress")


def files(root: Path, folder: str) -> list[Path]:
    d = root / folder
    if not d.is_dir():
        return []
    return sorted(p for p in d.glob("*.md") if p.name != "README.md")


def cells(row: str) -> list[str]:
    return [c.strip() for c in row.strip().strip("|").split("|")]


def split_head(path: Path, key: str) -> tuple[str, list[str]]:
    """(the value of the first line's `key: value`, the other lines without trailing blanks)."""
    lines = path.read_text(encoding="utf-8").splitlines()
    m = re.match(r"%s:\s*(.+?)\s*$" % key, lines[0]) if lines else None
    body = lines[1:] if m else lines
    while body and not body[-1].strip():
        body.pop()
    while body and not body[0].strip():
        body.pop(0)
    return (m.group(1) if m else ""), body


def table_ids(text: str) -> list[str]:
    """The first cell of every table row of PHONE-CHECK.md's numbered sections (the ids)."""
    ids: list[str] = []
    in_part = False
    for ln in text.splitlines():
        if ln.startswith("## "):
            in_part = bool(re.match(r"## [1-9]\.", ln))
        elif in_part and ln.startswith("|"):
            first = cells(ln)[0]
            if first and first != "#" and not set(first) <= set("-: "):
                ids.append(first)
    return ids


def phone_problems(root: Path) -> list[str]:
    bad: list[str] = []
    existing = set(table_ids((root / PHONE_FILE).read_text(encoding="utf-8")))
    seen: dict[str, str] = {}
    for p in files(root, PHONE_DIR):
        where = "%s/%s" % (PHONE_DIR, p.name)
        part, body = split_head(p, "part")
        if part not in PARTS:
            bad.append("%s: the first line must be `part: N` with N from 1 to 5" % where)
        rows = [ln for ln in body if ln.strip()]
        if len(rows) != 1 or not rows[0].startswith("|"):
            bad.append("%s: after `part:` write exactly one table row `| id | Do | Look for | From |`" % where)
            continue
        c = cells(rows[0])
        if len(c) != 4 or not all(c):
            bad.append("%s: the row needs four filled cells (id, Do, Look for, From)" % where)
            continue
        rid = c[0]
        if p.stem != rid:
            bad.append("%s: the file name must be the row's id (%s.md)" % (where, rid))
        if not ID_RE.match(rid):
            bad.append("%s: the id %r must be lower case letters and digits with at least one letter" % (where, rid))
        if rid in existing:
            bad.append("%s: the id %r is already a row of %s" % (where, rid, PHONE_FILE))
        if rid in seen:
            bad.append("%s: the id %r is also in %s" % (where, rid, seen[rid]))
        seen[rid] = where
    return bad


def quest_problems(root: Path) -> list[str]:
    bad: list[str] = []
    for p in files(root, QUEST_DIR):
        where = "%s/%s" % (QUEST_DIR, p.name)
        if not QUEST_NAME.match(p.name):
            bad.append("%s: name it YYYY-MM-DD-short-name.md" % where)
        section, body = split_head(p, "section")
        if section not in SECTIONS:
            bad.append("%s: the first line must be `section: Waiting` or `section: In progress`" % where)
            continue
        if not body:
            bad.append("%s: empty" % where)
        elif section == "Waiting" and not body[0].startswith("- **"):
            bad.append("%s: a Waiting entry starts with \"- **date · lane · title** — \"" % where)
        elif section == "In progress" and (not all(ln.startswith("|") for ln in body)):
            bad.append("%s: an In progress entry is table rows `| lane | item | session | since |`" % where)
    return bad


def check(root: Path = ROOT) -> int:
    bad = phone_problems(root) + quest_problems(root)
    for b in bad:
        print("pr_lists: FAIL: " + b)
    if bad:
        return 1
    print("pr_lists: OK (%d phone-check and %d question file%s waiting to be folded)" % (
        len(files(root, PHONE_DIR)), len(files(root, QUEST_DIR)), "" if len(files(root, QUEST_DIR)) == 1 else "s"))
    return 0


def section_span(lines: list[str], head: re.Pattern) -> tuple[int, int]:
    """(index of the heading, index of the next `## ` heading or the end)."""
    start = next((i for i, ln in enumerate(lines) if head.match(ln)), -1)
    if start < 0:
        raise SystemExit("pr_lists: FAIL: a heading is missing in the big file: %s" % head.pattern)
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    return start, end


def table_end(lines: list[str], start: int, end: int) -> int:
    """The index just after the last row of the first table between start and end."""
    first = next((i for i in range(start, end) if lines[i].startswith("|")), -1)
    if first < 0:
        raise SystemExit("pr_lists: FAIL: no table under %r" % lines[start])
    i = first
    while i < end and lines[i].startswith("|"):
        i += 1
    return i


def fold(root: Path = ROOT) -> int:
    if check(root):
        return 1
    phone = files(root, PHONE_DIR)
    quest = files(root, QUEST_DIR)
    if phone:
        path = root / PHONE_FILE
        lines = path.read_text(encoding="utf-8").splitlines()
        for p in phone:
            part, body = split_head(p, "part")
            start, end = section_span(lines, re.compile(r"## %s\." % part))
            at = table_end(lines, start, end)
            lines.insert(at, [ln for ln in body if ln.strip()][0])
        path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    if quest:
        path = root / QUEST_FILE
        lines = path.read_text(encoding="utf-8").splitlines()
        waiting: list[str] = []  # newest first: the file names sort by date
        for p in sorted(quest, reverse=True):
            section, body = split_head(p, "section")
            if section == "Waiting":
                waiting.extend(body)
            else:
                start, end = section_span(lines, re.compile(r"## In progress"))
                lines[table_end(lines, start, end):table_end(lines, start, end)] = body
        if waiting:
            start, _ = section_span(lines, re.compile(r"## Waiting"))
            lines[start + 1:start + 1] = waiting
        path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    for p in phone + quest:
        p.unlink()
    print("pr_lists: folded %d phone-check row%s into %s and %d question file%s into %s" % (
        len(phone), "" if len(phone) == 1 else "s", PHONE_FILE, len(quest), "" if len(quest) == 1 else "s", QUEST_FILE))
    return 0


def selftest() -> int:
    """The checker rejects what it must and the fold puts rows where they belong, on a throw-away tree."""
    ok = True

    def expect(label: str, cond: bool) -> None:
        nonlocal ok
        if not cond:
            ok = False
            print("pr_lists selftest: FAIL: " + label)

    tmp = Path(tempfile.mkdtemp(prefix="pr_lists_"))
    try:
        (tmp / "docs").mkdir()
        (tmp / PHONE_FILE).write_text(
            "# P\n\n## Proposal\n\n| Rank | Row |\n| --- | --- |\n| 1 | 3e |\n\n"
            "## 1. One\n\n| # | Do | Look for | From |\n| --- | --- | --- | --- |\n| 1 | a | b | c |\n| 3e | a | b | c |\n\n"
            "## 2. Two\n\n| # | Do | Look for | From |\n| --- | --- | --- | --- |\n| 2a | a | b | c |\n\n"
            "## Answers\n\ntext\n", encoding="utf-8")
        (tmp / QUEST_FILE).write_text(
            "# Q\n\n## In progress\n\n| Lane | Item | Session | Since |\n| --- | --- | --- | --- |\n| x | y | z | 1 |\n\n"
            "## Waiting\n- **2026-12-01 · a · Old** — text\n- **2026-11-30 · a · Older** — text\n\n## Answered\n",
            encoding="utf-8")
        expect("clean tree passes", check(tmp) == 0)
        for d in (PHONE_DIR, QUEST_DIR):
            (tmp / d).mkdir()
        (tmp / PHONE_DIR / "newone.md").write_text("part: 2\n| newone | do | look | from |\n", encoding="utf-8")
        (tmp / PHONE_DIR / "zz9a.md").write_text("part: 1\n| zz9a | do | look | from |\n", encoding="utf-8")
        (tmp / QUEST_DIR / "2026-12-03-first.md").write_text("section: Waiting\n- **2026-12-03 · a · New** — t\n  more\n", encoding="utf-8")
        (tmp / QUEST_DIR / "2026-12-04-lane.md").write_text("section: In progress\n| l | i | s | 2026-12-04 |\n", encoding="utf-8")
        expect("good files pass", check(tmp) == 0)
        # failures
        (tmp / PHONE_DIR / "3e.md").write_text("part: 1\n| 3e | do | look | from |\n", encoding="utf-8")
        expect("an id of PHONE-CHECK.md is refused", bool(phone_problems(tmp)))
        (tmp / PHONE_DIR / "3e.md").unlink()
        (tmp / PHONE_DIR / "other.md").write_text("part: 1\n| zz9a | do | look | from |\n", encoding="utf-8")
        expect("a name that is not the id is refused", bool(phone_problems(tmp)))
        (tmp / PHONE_DIR / "other.md").write_text("part: 9\n| other | do | look | from |\n", encoding="utf-8")
        expect("a part out of range is refused", bool(phone_problems(tmp)))
        (tmp / PHONE_DIR / "other.md").unlink()
        (tmp / QUEST_DIR / "bad.md").write_text("section: Waiting\ntext\n", encoding="utf-8")
        expect("a bad question file is refused", bool(quest_problems(tmp)))
        (tmp / QUEST_DIR / "bad.md").unlink()
        expect("fold runs", fold(tmp) == 0)
        phone = (tmp / PHONE_FILE).read_text(encoding="utf-8").splitlines()
        expect("row at the end of part 1's table", phone[phone.index("| 3e | a | b | c |") + 1] == "| zz9a | do | look | from |")
        expect("row at the end of part 2's table", "| newone | do | look | from |" in phone
               and phone.index("| newone | do | look | from |") == phone.index("| 2a | a | b | c |") + 1)
        quest = (tmp / QUEST_FILE).read_text(encoding="utf-8").splitlines()
        w = quest.index("## Waiting")
        expect("a Waiting entry joins the top", quest[w + 1].startswith("- **2026-12-03") and quest[w + 2] == "  more"
               and quest[w + 3].startswith("- **2026-12-01"))
        expect("an In progress row joins its table", quest[quest.index("| x | y | z | 1 |") + 1].startswith("| l | i | s"))
        expect("the files are gone", not files(tmp, PHONE_DIR) and not files(tmp, QUEST_DIR))
        expect("the folded tree passes", check(tmp) == 0)
    finally:
        safe_rmtree(tmp, tempfile.gettempdir(), ignore_errors=True)
    if ok:
        print("pr_lists selftest: OK")
        return 0
    return 1


def main() -> int:
    args = sys.argv[1:]
    if "--selftest" in args:
        return selftest()
    if "--fold" in args:
        return fold()
    return check()


if __name__ == "__main__":
    sys.exit(main())
