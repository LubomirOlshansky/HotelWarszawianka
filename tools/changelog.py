"""The day-by-day changelog: docs/changes/ notes and docs/CHANGELOG.md's short lines, plus ROADMAP's progress log.

Usage:
    python3 -I tools/changelog.py           prints the days it finds (site_build.py and wiki_build.py import it)
    python3 -I tools/changelog.py --check   every note in docs/changes/ is well formed (CI's tier job)
    python3 -I tools/changelog.py --fold    the bookkeeping PR: moves the notes' lines into docs/CHANGELOG.md,
                                            files their Backlog and Roadmap lines (docs/inbox/, docs/ROADMAP.md,
                                            docs/archive/fold-DATE.md), deletes the notes; also folds
                                            docs/phone-check/ and docs/questions/ (tools/pr_lists.py)

Change notes (2026-11-12): a pull request no longer edits docs/CHANGELOG.md, BACKLOG.md or ROADMAP.md
(the three most edited files in the repo, so nearly every pull request conflicted on them). It adds
one file of its own, docs/changes/YYYY-MM-DD-short-name.md (docs/changes/README.md has the format):
"- " lines a player would understand, then optional "## Backlog", "## Roadmap" and "## Decisions"
(ADR-0001: the decision record the change wrote, or why none) sections. Two
pull requests never touch the same file. The pages read the notes straight away; one bookkeeping
pull request after each store build folds them into the three big files with --fold.

Every day in ROADMAP.md's "Progress log" table becomes one entry, newest first. The entry shows the
short lines written for that day in docs/changes/ and docs/CHANGELOG.md (a "## YYYY-MM-DD" section
with "- " lines). A day in the log that neither covers yet gets lines made from the log's own labels,
so a new day shows up before anyone writes it up. Each entry also counts the log's updates that day.
"""

from __future__ import annotations

import datetime
import html
import importlib.util
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CHANGES = ROOT / "docs" / "changes"
NOTE_NAME = re.compile(r"(20\d\d-\d\d-\d\d)-[a-z0-9][a-z0-9-]*\.md$")
NOTE_SECTIONS = ("Backlog", "Roadmap", "Decisions")
# The inbox a found line goes to (docs/inbox/README.md): the lane with the most of its words in the
# line, the first one on a tie, `content` when none has any.
LANES = {
    "store": r"testflight|app store|google play|\bplay\b.{0,12}(?:track|upload|update)|\baab\b|\bapk\b|release\.sh|export_(?:ios|android)|store build",
    "landing": r"aroundwarsaw\.app|\bsite/|the site\b|\bwiki\b|\breels?\b|instagram|tiktok|promo|landing page",
    "performance": r"draw calls?|\bfps\b|\bms\b|frame time|\bbench|memory|\bvram|\bheat\b|pipelines?|hitch|\bmali\b|low tier",
    "tools": r"\bci\b|verify\.sh|verify step|\bcheck_\w+|tools/\w+|autopilot|workflow|nightly|codex|\bshots?\.sh",
    "map": r"\broads?\b|\blanes?\b|\bkerbs?|\bbridges?\b|\btrees?\b|\bwater\b|sectors?|\bbakes?d?\b|\bosm\b|junction|ramp|viaduct|tunnel|terrain|centrum\.json|heights?",
    "visuals": r"facades?|roofs?|landmarks?|\bsite `|windows?|night look|\bneon|\bwalls?\b|tenement|\bhouses?\b|tower|church|turntable|3d tiles|shader|\bmodels?\b",
    "driving": r"steer|\bdrift|\btraffic\b|police|\brac(?:e|es|er|ers|ing)\b|rivals?|helicopter|\bheli\b|\bboats?\b|collision|\bcrash|brak(?:e|ing)|chase",
    "content": r"quest|story|dialogue|\bcalls?\b|\bcards?\b|\bhud\b|sound|radio|music|mission|\bjobs?\b|settings|\btext\b|padel|chair",
}
FOUND = re.compile(r"^(?:found|open|note|added)\s*:\s*", re.I)


def log_rows() -> list[tuple[str, str]]:
    """(date, label) for each row of ROADMAP.md's progress log."""
    text = (ROOT / "docs" / "ROADMAP.md").read_text(encoding="utf-8")
    start = text.find("## Progress log")
    rows = []
    for ln in text[start:].splitlines():
        m = re.match(r"\|\s*(20\d\d-\d\d-\d\d)\s*\|\s*([^|]+?)\s*\|", ln)
        if m:
            rows.append((m.group(1), m.group(2)))
    return rows


def written() -> dict[str, list[str]]:
    """The short lines of docs/CHANGELOG.md by day."""
    days: dict[str, list[str]] = {}
    cur = None
    for ln in (ROOT / "docs" / "CHANGELOG.md").read_text(encoding="utf-8").splitlines():
        m = re.match(r"## (20\d\d-\d\d-\d\d)\s*$", ln)
        if m:
            cur = m.group(1)
            days[cur] = []
        elif cur and ln.startswith("- "):
            days[cur].append(ln[2:].strip())
        elif cur and ln.startswith("  ") and days[cur]:
            days[cur][-1] += " " + ln.strip()
    return days


def note_files() -> list[Path]:
    """docs/changes/*.md without the README, newest name first."""
    if not CHANGES.is_dir():
        return []
    return sorted((p for p in CHANGES.glob("*.md") if p.name != "README.md"), reverse=True)


def read_note(path: Path) -> dict:
    """One change note: {date, lines (the player's lines), sections {name: [lines]}, problems}."""
    note: dict = {"date": None, "lines": [], "sections": {}, "problems": []}
    m = NOTE_NAME.match(path.name)
    if not m:
        note["problems"].append("the name is not YYYY-MM-DD-short-name.md (lower case, digits, hyphens)")
    else:
        try:
            datetime.date.fromisoformat(m.group(1))
            note["date"] = m.group(1)
        except ValueError:
            note["problems"].append("%s is not a date" % m.group(1))
    section = None
    for n, ln in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if ln == "## Evidence":
            break  # The final section is Markdown for the PR, outside the weekly fold.
        if not ln.strip():
            continue
        if ln.startswith("## "):
            section = ln[3:].strip()
            if section not in NOTE_SECTIONS:
                note["problems"].append("line %d: unknown section %r (use %s)" % (n, section, " or ".join(NOTE_SECTIONS)))
            note["sections"].setdefault(section, [])
            continue
        target = note["lines"] if section is None else note["sections"][section]
        if ln.startswith("- "):
            target.append(ln[2:].strip())
        elif ln.startswith("  ") and target:
            target[-1] += " " + ln.strip()
        else:
            note["problems"].append("line %d: expected a \"- \" line or a \"## \" section" % n)
    if not note["lines"] and not any(note["sections"].values()):
        note["problems"].append("empty: write a \"- \" line or a section")
    return note


def noted() -> dict[str, list[str]]:
    """The player's lines of docs/changes/ by day."""
    out: dict[str, list[str]] = {}
    for path in note_files():
        note = read_note(path)
        if note["date"]:
            out.setdefault(note["date"], []).extend(note["lines"])
    return out


def check() -> int:
    """--check: every note is well formed."""
    bad = 0
    files = note_files()
    for path in files:
        for problem in read_note(path)["problems"]:
            print("changelog: FAIL: docs/changes/%s: %s" % (path.name, problem))
            bad += 1
    if bad:
        return 1
    print("changelog: OK (%d change note%s waiting to be folded)" % (len(files), "" if len(files) == 1 else "s"))
    return 0


def fold() -> int:
    """--fold: the notes' lines go under their day in docs/CHANGELOG.md, their Backlog and Roadmap
    lines are filed (file_notes), and the notes are deleted."""
    if check():
        return 1
    files = note_files()
    # The same weekly pull request folds the per-PR phone-check and question files (tools/pr_lists.py).
    spec = importlib.util.spec_from_file_location("pr_lists", ROOT / "tools" / "pr_lists.py")
    lists = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(lists)
    if lists.fold():
        return 1
    if not files:
        return 0
    path = ROOT / "docs" / "CHANGELOG.md"
    text = path.read_text(encoding="utf-8").splitlines()
    for date, lines in sorted(noted().items()):
        new = ["- " + x for x in lines]
        if not new:
            continue
        heading = "## " + date
        if heading in text:
            at = text.index(heading) + 1
            text[at:at] = new
        else:
            # Before the first older day (the file is newest first), else at the end.
            older = [i for i, ln in enumerate(text) if re.match(r"## 20\d\d-\d\d-\d\d\s*$", ln) and ln[3:13] < date]
            at = older[0] if older else len(text)
            text[at:at] = [heading] + new + [""]
    path.write_text("\n".join(text) + "\n", encoding="utf-8")
    counts = file_notes([(f, read_note(f)) for f in sorted(files)], datetime.date.today().isoformat())
    for f in files:
        f.unlink()
    print("changelog: folded %d note%s: %s" % (len(files), "" if len(files) == 1 else "s", counts))
    return 0


def lane_of(line: str) -> str:
    """The inbox a found line belongs to (LANES)."""
    hits = {lane: len(re.findall(words, line, re.I)) for lane, words in LANES.items()}
    best = max(hits, key=lambda k: hits[k])
    return best if hits[best] else "content"


def note_prs() -> dict[str, str]:
    """Note file name -> " (#PR)" of the commit that added it; "" in a clone too shallow to know."""
    log = subprocess.run(["git", "log", "--diff-filter=A", "--name-only", "--format=@%s", "--", "docs/changes"],
                         cwd=ROOT, capture_output=True, text=True).stdout
    out, pr = {}, ""
    for ln in log.splitlines():
        if ln.startswith("@"):
            m = re.search(r"\(#(\d+)\)\s*$", ln)
            pr = " (#%s)" % m.group(1) if m else ""
        elif ln.strip():
            out[Path(ln.strip()).name] = pr
    return out


def file_notes(notes: list[tuple[Path, dict]], today: str) -> str:
    """Files the notes' Backlog and Roadmap lines where docs/inbox/README.md says; returns the counts.

    `found:` lines join docs/inbox/<lane>.md; `ticked:` lines tick the open ROADMAP line with the same
    quoted title; `added:` lines (and ticks with no such line) get a section of their own at the top of
    ROADMAP's v1.0 checklist; every line, `fixed:` included, is kept in docs/archive/fold-DATE.md."""
    prs = note_prs()
    found: dict[str, list[str]] = {}
    added, ticked, loose, record = [], 0, [], []
    road = ROOT / "docs" / "ROADMAP.md"
    lines = road.read_text(encoding="utf-8").splitlines()
    for path, note in notes:
        tag = note["date"] + prs.get(path.name, "")
        rows = [(name, ln) for name in NOTE_SECTIONS for ln in note["sections"].get(name, [])]
        if rows:
            record += ["### %s %s" % (tag, path.stem[11:])] + ["- %s: %s" % r for r in rows] + [""]
        for name, ln in rows:
            if name == "Backlog" and FOUND.match(ln):
                text = FOUND.sub("", ln)
                if not re.match(r"(?:none|nothing)\b", text, re.I):
                    found.setdefault(lane_of(text), []).append("- %s: %s" % (tag, text))
            elif name == "Roadmap":
                m = re.match(r"(added|adds|ticked|ticks)\s*:?\s*(.*)", ln, re.I)
                if not m or re.match(r"\(?(?:none|nothing|no)\b", m.group(2), re.I):
                    continue
                if m.group(1).lower().startswith("add"):
                    # Some notes write their own box ("[x] Bookkeeping fold"): it sets the state.
                    line, boxed = re.subn(r'^("?)\[(?:x| )\] ', r"\1", m.group(2))
                    done = boxed and re.match(r'"?\[x\]', m.group(2))
                    added.append("- [%s] %s: %s" % ("x" if done else " ", tag, line))
                    continue
                title = re.search(r'"([^"]{8,})"', m.group(2))
                # "row 68 of <title>" did one row of a longer job: the job's own line stays open.
                if title and re.search(r"\b(?:rows?|part of)\b", m.group(2).replace(title.group(0), ""), re.I):
                    title = None
                at = [i for i, x in enumerate(lines) if x.startswith("- [ ]") and title and title.group(1) in x]
                if len(at) == 1:
                    lines[at[0]] = "- [x]" + lines[at[0]][5:]
                    ticked += 1
                else:
                    # A line this same fold adds is ticked there.
                    own = [i for i, x in enumerate(added) if title and title.group(1) in x]
                    if own:
                        added[own[-1]] = "- [x]" + added[own[-1]][5:]
                        ticked += 1
                    else:
                        loose.append("- [x] %s: %s" % (tag, m.group(2)))
    for lane, new in found.items():
        box = ROOT / "docs" / "inbox" / (lane + ".md")
        text = [x for x in box.read_text(encoding="utf-8").splitlines() if not x.startswith("- ~~")]
        while text and not text[-1].strip():
            text.pop()
        text += new
        total = sum(1 for x in text if x.startswith("- "))
        text = [re.sub(r"^## Open \(\d+\)", "## Open (%d)" % total, x) for x in text]
        box.write_text("\n".join(text) + "\n", encoding="utf-8")
    if added or loose:
        at = next(i for i, x in enumerate(lines) if x.startswith("### "))
        lines[at:at] = ["### Added by change notes, folded %s" % today, "",
                        "Each line keeps its note's date and pull request; a lane moves an open line to its \"Left\" block when it",
                        "next touches it. The full record is `docs/archive/fold-%s.md`." % today, ""] + added + loose + [""]
    road.write_text("\n".join(lines) + "\n", encoding="utf-8")
    archive = ROOT / "docs" / "archive" / ("fold-%s.md" % today)
    head = ["# Fold of %s: every change note's Backlog and Roadmap lines" % today, "",
            "%d notes folded by `tools/changelog.py --fold`. Grep it; do not read it whole." % len(notes), ""]
    old = archive.read_text(encoding="utf-8").splitlines() + [""] if archive.is_file() else head
    archive.write_text("\n".join(old + record).rstrip() + "\n", encoding="utf-8")
    return "%d found lines in docs/inbox/, %d ROADMAP lines ticked, %d added, %d ticks with no open line" % (
        sum(map(len, found.values())), ticked, len(added), len(loose))


def days() -> list[dict]:
    """Newest first: {date, label (e.g. "31 October 2026"), lines, written, updates}."""
    counts: dict[str, list[str]] = {}
    for d, label in log_rows():
        counts.setdefault(d, []).append(label)
    lines = written()
    # A day's notes come first: they are newer than what is already folded into CHANGELOG.md.
    for d, new in noted().items():
        if new:
            lines[d] = new + lines.get(d, [])
    out = []
    for d in sorted(set(counts) | set(lines), reverse=True):
        auto = [re.sub(r"^loop ", "", lab) for lab in counts.get(d, [])]
        out.append({
            "date": d,
            "label": datetime.date.fromisoformat(d).strftime("%-d %B %Y"),
            "lines": lines.get(d) or ["Updates: " + ", ".join(auto) + "."],
            "written": d in lines,
            "updates": len(counts.get(d, [])),
        })
    return out


def inline(text: str) -> str:
    t = html.escape(text)
    t = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", t)
    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", r'<a href="\2">\1</a>', t)


# Lines that talk about how the game is built or run, not about what a player sees (2026-11-22, F:
# the site's changelog is short and for players, no technical backlog).
TECHNICAL = re.compile(
    r"\b(bench\w*|fps|msaa|draw calls?|CI|checks?|scripts?|bakes?|re-?bak\w*|refactor\w*|wiring|TD-\d+|PRs?|"
    r"pull requests?|workers?|cloudflare|formspree|database|endpoints?|flags?|debug\w*|dev|prebuilt|sectors?|"
    r"shaders?|LoD\d?|memory|crash data|analytics|posthog|telemetry|statistics|privacy|signup|"
    r"websites?|sites?|typed look|typed|GUGiK|OSM|godot|autopilot|playtests?|CPU|GPU|pipeline|"
    r"nothing a player|build|code|tests?|logs?|metrics?|dashboard|backlog|roadmap|workflow|deploy\w*)\b|--\w|#\d{2,}", re.I)


def short_line(text: str, limit: int = 150) -> str | None:
    """One changelog line cut to whole sentences within the limit, or to a clean clause; None if it cannot."""
    text = re.sub(r"\*\*|`", "", text)
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = text.split(" / ")[0]  # bilingual lines: the first language only
    parts = re.split(r"(?<=[.!?])(?<!\bal\.)(?<!\bul\.)(?<!\bpl\.)\s+", text)
    sent = ""
    for part in parts:
        if len(sent) + len(part) + 1 > limit and sent:
            break
        sent = (sent + " " + part).strip()
    sent = sent.rstrip(".!? ,;:")
    if len(sent) > limit:
        head = sent[:limit]
        cut = max(head.rfind(", "), head.rfind(" and "), head.rfind("; "), head.rfind(": "))
        if cut < 50:
            return None
        sent = head[:cut].rstrip(" ,;:")
    if sent.count("(") != sent.count(")") or sent.count('"') % 2:
        return None
    return sent + "."


def highlights(per_day: int = 3, max_days: int = 12) -> list[dict]:
    """Newest first: {date, label, lines} with only short, player-facing lines; days with none are left out."""
    out = []
    for day in days():
        if not day["written"]:
            continue
        keep: list[str] = []
        for ln in day["lines"]:
            if TECHNICAL.search(ln):
                continue
            s = short_line(ln)
            if s and s not in keep:
                keep.append(s)
        keep = keep[:per_day]
        if keep:
            out.append({"date": day["date"], "label": day["label"], "lines": keep})
        if len(out) == max_days:
            break
    return out


def html_days(heading: str = "h2") -> str:
    """The days as HTML: a heading and a few short lines."""
    out = []
    for day in highlights():
        items = "".join(f"<li>{inline(x)}</li>" for x in day["lines"])
        out.append(f'<{heading} id="d{day["date"]}">{day["label"]}</{heading}>\n<ul class="day">{items}</ul>')
    return "\n".join(out)


def main() -> int:
    if "--check" in sys.argv[1:]:
        return check()
    if "--fold" in sys.argv[1:]:
        return fold()
    for day in days():
        print(day["date"], day["updates"], "written" if day["written"] else "from the log", len(day["lines"]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
