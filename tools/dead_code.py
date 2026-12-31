#!/usr/bin/env python3
"""List code and files nothing uses any more (docs/WORKFLOW.md "The weekly dead code hunt").

    python3 -I tools/dead_code.py                 # the whole list, by kind
    python3 -I tools/dead_code.py --kind=func     # one kind
    python3 -I tools/dead_code.py --json=out.json # the same list for a script
    python3 -I tools/dead_code.py --open=OWNER/REPO  # also mark names that an open pull request uses (gh api)
    python3 -I tools/dead_code.py --all           # with the rows kept on purpose (tools/dead_code_keep.txt)
    python3 -I tools/dead_code.py --selftest

It only reads; a person or an agent decides. Every line is a CANDIDATE: a name built at run time
("take_%d" % n) can still reach it, so check each one by hand before deleting. "could be reached by" marks
the ones where the tool saw such a place.

Kinds: func, var, const, signal, enum, class (inner), script (game/scripts), shader, asset
(game/art, audio, fonts, models), data (game/data), tool (tools/, game/tools), and test-only
(a function in game/scripts that only the checks call: not dead, but the game never runs it).

What counts as a use: the name as a whole word in code or in a string, in any script, scene, data
file, shader, Python or shell tool. Comments and docs/ do not count, except that a
tool named in a living doc is in use. A name used only inside other candidates is a candidate too
(repeated until nothing changes).
"""
import fnmatch
import json
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WORD = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
DECL = re.compile(
    r"^(?P<ind>\t*)(?:@[a-z_]+(?:\([^)]*\))?\s+)*(?:static\s+)?"
    r"(?P<kind>func|var|const|signal|enum|class)\s+(?P<name>[A-Za-z_][A-Za-z0-9_]*)")
# Godot calls these by name.
ENGINE = set("""_init _ready _process _physics_process _input _unhandled_input _unhandled_key_input
_shortcut_input _gui_input _draw _notification _enter_tree _exit_tree _get _set _get_property_list
_validate_property _property_can_revert _property_get_revert _to_string _static_init _initialize
_finalize _iteration _get_minimum_size _has_point _make_custom_tooltip _get_configuration_warnings
_integrate_forces _mix _mix_resampled _get_drag_data _can_drop_data _drop_data _run
_log_message _log_error _process_custom_fx""".split())
TEXT_EXT = {".gd", ".tscn", ".tres", ".json", ".cfg", ".godot", ".gdshader", ".gdshaderinc", ".py",
            ".sh", ".txt", ".tsv", ".yml", ".mjs", ".js", ".html", ".dialogue", ".java", ".kt"}
FRESH_DAYS = 14
ASSET_EXT = {".png", ".jpg", ".webp", ".wav", ".mp3", ".ogg", ".ttf", ".glb", ".res", ".dds"}


HASH = re.compile(r'"""[\s\S]*?"""|\'\'\'[\s\S]*?\'\'\'|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|(#[^\n]*)')
SHELL_HASH = re.compile(r"(?m)(?:^|(?<=\s))#.*$")


def strip_comments(text: str, ext: str) -> str:
    """Blank comments, keep strings and line numbers."""
    if ext in (".gd", ".py"):
        return HASH.sub(lambda m: "" if m[1] else m[0], text)
    if ext in (".sh", ".yml"):
        return SHELL_HASH.sub("", text)
    if ext in (".gdshader", ".gdshaderinc"):
        text = re.sub(r"/\*.*?\*/", lambda m: "\n" * m[0].count("\n"), text, flags=re.S)
        return re.sub(r"//[^\n]*", "", text)
    return text


def patterns_of(code: dict) -> list:
    """Names built at run time: every string literal with a %d or %s in it, as (regex, literal)."""
    seen = {}
    for p, t in code.items():
        if not p.endswith((".gd", ".py")):
            continue
        for m in re.finditer(r'"((?:\\.|[^"\\\n])*%[0-9]*[ds](?:\\.|[^"\\\n])*)"', t):
            lit = m[1].replace("res://", "game/")
            if " " in lit or lit in seen or re.search(r"%[^0-9ds]", lit) or not re.search(r"[A-Za-z]", re.sub(r"%[0-9]*[ds]|\.\w+$", "", lit)):
                continue
            body = "".join(r"\d+" if x[-1:] == "d" and x[0] == "%" else r"[\w.-]+" if x[0] == "%" else re.escape(x)
                           for x in re.split(r"(%[0-9]*[ds])", lit) if x)
            seen[lit] = (re.compile(body + r"\Z"), lit, p)
    return list(seen.values())


def decls_of(path: str, code: str) -> list:
    """Class-level declarations with the line range that belongs to each."""
    lines = code.split("\n")
    found, inner, in_str = [], [], False
    for no, line in enumerate(lines):
        if in_str:
            if line.count('"""') % 2:
                in_str = False
            continue
        if line.count('"""') % 2:
            in_str = True
        if not line.strip():
            continue
        depth = len(line) - len(line.lstrip("\t"))
        while inner and depth <= inner[-1]:
            inner.pop()
        m = DECL.match(line)
        if m and depth == (inner[-1] + 1 if inner else 0):
            found.append({"path": path, "kind": m["kind"], "name": m["name"], "line": no + 1, "depth": depth,
                          "col": m.start("name")})
            if m["kind"] == "class":
                inner.append(depth)
    for d in found:
        end = d["line"]
        level = 0
        for no in range(d["line"] - 1, len(lines)):
            line = lines[no]
            if no >= d["line"] and level <= 0 and line.strip():
                if len(line) - len(line.lstrip("\t")) <= d["depth"] and not line.lstrip("\t").startswith((")", "]", "}")):
                    break
            bare = re.sub(r'"(?:\\.|[^"\\])*"', "", line)
            level += sum(bare.count(c) for c in "([{") - sum(bare.count(c) for c in ")]}")
            if line.strip():
                end = no + 1
        d["end"] = end
    return found


def scan(files: dict) -> list:
    """files: {repo path: raw text}. Returns the candidates."""
    code = {p: strip_comments(t, Path(p).suffix) for p, t in files.items()}
    decls = [d for p, t in code.items() if p.startswith("game/") and p.endswith(".gd") for d in decls_of(p, t)]
    named = {d["name"] for d in decls}
    uses = defaultdict(list)  # word -> [(path, line, after a dot or in a string, column)]
    for p, t in code.items():
        for no, line in enumerate(t.split("\n"), 1):
            for m in WORD.finditer(line):
                if m[0] not in named:
                    continue
                before = line[:m.start()]
                far = before.endswith((".", '"', "'", "/", ":", "%")) or before.count('"') % 2 == 1
                uses[m[0]].append((p, no, far, m.start()))
    parents = {}
    for p in code:
        m = re.search(r'^extends\s+"res://([^"]+)"', code[p], re.M) if p.endswith(".gd") else None
        if m:
            parents[p] = "game/" + m[1]
    family = defaultdict(set)  # a script's bases and heirs, all the way up and down
    for child in parents:
        base = parents.get(child)
        while base and base not in family[child]:
            family[child].add(base)
            family[base].add(child)
            base = parents.get(base)

    decl_at = {(d["path"], d["line"], d["col"]) for d in decls}
    built = [r for r, lit, _p in patterns_of(code) if re.match(r"[a-z_]+\w*%", lit) and "/" not in lit and "." not in lit
             and ("%s" not in lit or len(re.sub(r"%[0-9]*[ds]|_", "", lit)) > 2)]
    # "_build_" + key: every function with that beginning may be the one.
    built += [re.compile(re.escape(b)) for b in {m[1] for p, t in code.items() if p.endswith(".gd")
                                                 for m in re.finditer(r'"(_\w+_|[A-Za-z]\w{2,}_)"\s*\+', t)}]
    many = defaultdict(int)
    for d in decls:
        many[d["name"]] += 1
    dead: set = set()
    spans = defaultdict(list)

    def live(d: dict, game_only: bool) -> bool:
        if d["depth"] and d["kind"] == "func" and many[d["name"]] > 1:
            return True  # an inner class (a check's fake) overrides its base's function
        if d["kind"] == "func" and any(r.match(d["name"]) for r in built):
            return True
        for p, no, far, col in uses.get(d["name"], ()):
            if (p, no, col) in decl_at:
                continue
            if game_only and not p.startswith("game/scripts/") and not p.endswith((".tscn", ".json", ".godot")):
                continue
            if p == d["path"] and d["line"] <= no <= d["end"]:
                continue
            if p != d["path"] and not far and p not in family[d["path"]]:
                continue  # a bare word in another script is that script's own name
            if any(a <= no <= b for a, b in spans[p]):
                continue
            return True
        return False

    while True:
        new = [i for i, d in enumerate(decls) if i not in dead and d["name"] not in ENGINE and not live(d, False)]
        if not new:
            break
        for i in new:
            dead.add(i)
            spans[decls[i]["path"]].append((decls[i]["line"], decls[i]["end"]))
    out = [dict(decls[i]) for i in sorted(dead)]
    # call("_" + name): the name is put together in this very file.
    computed = {p for p, t in code.items() if re.search(
        r"(?<![.\w])(?:call|callv|call_deferred|Callable\(self,|Callable\(this,)\(?\s*(?:&?\"\w*\"\s*[+%]|[a-z_][\w.]*\s*[,)+])", t)}
    for d in out:
        if d["kind"] == "func" and d["path"] in computed:
            d["reach"] = "a computed call in the same file"
    for i, d in enumerate(decls):
        if i not in dead and d["kind"] == "func" and d["path"].startswith("game/scripts/") \
                and d["name"] not in ENGINE and not live(d, True):
            out.append(dict(d, kind="test-only"))
    return out


def whole_files(files: dict, tracked: list) -> list:
    """Files whose name (or name without its ending) no other file mentions."""
    code = {p: strip_comments(t, Path(p).suffix) for p, t in files.items()}
    built = patterns_of(code)
    folders = {}  # a folder some script names on its own: DIR + key + ".png", or a listing of it
    for p, t in code.items():
        if p.startswith("game/scripts/"):
            for m in re.finditer(r'"res://((?:art|audio|data|models)/[\w/]+?)/?"', t):
                folders.setdefault("game/" + m[1], p)
    owners = defaultdict(set)
    for p, t in code.items():
        for w in set(re.findall(r"[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*", t)):
            owners[w].add(p)
            for end in range(len(w)):
                if w[end] == ".":
                    owners[w[:end]].add(p)
                    owners[w[end + 1:]].add(p)
    out = []
    for p in tracked:
        q = Path(p)
        if p.startswith("game/addons/") or q.suffix in (".uid", ".import", ".md"):
            continue
        if p.startswith("game/scripts/") and q.suffix == ".gd":
            kind = "script"
        elif q.suffix in (".gdshader", ".gdshaderinc"):
            kind = "shader"
        elif p.startswith("game/data/"):
            kind = "data"
        elif p.startswith("game/") and q.suffix in ASSET_EXT and not p.startswith("game/map/"):
            kind = "asset"
        elif p.startswith("game/tools/") or (p.startswith("tools/") and q.suffix in (".py", ".sh", ".mjs")):
            kind = "tool"
        else:
            continue
        others = {o for o in owners.get(q.stem, set()) | owners.get(q.name, set()) if o != p}
        if kind != "tool":
            others = {o for o in others if not o.endswith(".md")}
        if others:
            continue
        row = {"kind": kind, "name": q.name, "path": p, "line": 1, "end": 1, "bytes": (ROOT / p).stat().st_size}
        # A name put together at run time ("crash_%d"): say which line could reach it.
        reach = [lit for r, lit, _p in built if r.match(p) or r.match(q.name) or r.match(q.stem)]
        if any("/" not in lit and not lit.startswith("%") for lit in reach):
            continue
        if kind != "tool" and (reach or str(q.parent) in folders):
            row["reach"] = reach[0] if reach else folders[str(q.parent)]
        out.append(row)
    return out


def load() -> tuple:
    names = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, check=True).stdout.decode().split("\0")
    tracked = [n for n in names if n]
    files = {}
    for n in tracked:
        p = ROOT / n
        # The keep list names what it keeps: read as code, it would be its own rows' only user.
        if n == "tools/dead_code_keep.txt" or n.startswith("docs/") or n.startswith("game/map/") or p.is_symlink() or not p.is_file():
            continue
        if p.suffix in TEXT_EXT or p.suffix == ".md":
            files[n] = p.read_text(encoding="utf-8", errors="replace")
    return files, tracked


def report() -> list:
    files, tracked = load()
    for p in (ROOT / "docs").rglob("*.md"):
        q = p.relative_to(ROOT).as_posix()
        if not q.startswith(("docs/archive/", "docs/changes/")):
            files[q] = p.read_text(encoding="utf-8", errors="replace")
    scripts = {p: t for p, t in files.items() if not p.endswith(".md")}
    found = [d for d in scan(scripts) if not d["path"].startswith("game/addons/")]
    return found + whole_files(files, tracked)


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True).stdout.decode("utf-8", "replace")


def mark_new(found: list) -> None:
    """`new` on each row written in the last FRESH_DAYS days: its use may still be coming."""
    import time
    for path in {d["path"] for d in found if "bytes" not in d}:
        dates, sha, line = {}, "", 0
        for row in git("blame", "--line-porcelain", "HEAD", "--", path).split("\n"):
            if re.match(r"[0-9a-f]{40} \d+ \d+", row):
                sha, line = row[:40], int(row.split()[2])
            elif row.startswith("committer-time "):
                dates[line] = int(row.split()[1])
            elif row == "boundary":
                dates[line] = 0  # the shallow clone's first commit: older than the clone can say
        for d in found:
            if d["path"] == path and time.time() - dates.get(d["line"], 0) < FRESH_DAYS * 86400:
                d["new"] = time.strftime("%Y-%m-%d", time.gmtime(dates[d["line"]]))


def mark_open(found: list, repo: str) -> list:
    """`open` on each row whose name an open pull request adds a use of. Returns the files GitHub sent no text for."""
    from concurrent.futures import ThreadPoolExecutor

    def api(path: str) -> list:
        rows = []
        for page in range(1, 31):
            out = subprocess.run(["gh", "api", f"repos/{repo}/{path}{'&' if '?' in path else '?'}per_page=100&page={page}"],
                                 capture_output=True, check=True).stdout
            rows += json.loads(out)
            if len(json.loads(out)) < 100:
                break
        return rows

    def words(pr: dict) -> tuple:
        added, unread = [], []
        for f in api(f"pulls/{pr['number']}/files"):
            if not f["filename"].startswith(("game/", "tools/")) or Path(f["filename"]).suffix not in TEXT_EXT \
                    or f["filename"].startswith("game/map/"):
                continue
            if "patch" not in f and f["additions"]:
                unread.append(f"#{pr['number']} {f['filename']}")
            added += [l[1:] for l in f.get("patch", "").split("\n") if l.startswith("+")]
        return pr["number"], set(WORD.findall(strip_comments("\n".join(added), ".gd"))), unread

    missing = []
    with ThreadPoolExecutor(8) as pool:
        for number, seen, unread in pool.map(words, api("pulls?state=open")):
            missing += unread
            for d in found:
                if (Path(d["name"]).stem if "bytes" in d else d["name"]) in seen:
                    d.setdefault("open", []).append("#%d" % number)
    return missing


def selftest() -> int:
    files = {
        "game/scripts/a.gd": (
            "extends Node\nconst USED := 1\nconst GONE := 2 # GONE\nvar table := {\n\t\"k\": 1,\n}\n"
            "func _ready() -> void:\n\tprint(USED, table)\n\tcall(\"by_name\")\n"
            "func by_name() -> void:\n\tcall(\"_make_\" + str(1))\nfunc _make_1() -> void:\n\tpass\nfunc chain_a() -> void:\n\tchain_b()\n"
            "func chain_b() -> void:\n\tchain_a()\nfunc chain_c() -> void:\n\tpass\n"
            "func dead_top() -> void:\n\tdead_leaf()\nfunc dead_leaf() -> void:\n\tpass\n"
            "func checked() -> void:\n\tpass\nfunc _twin() -> void:\n\tpass\n"),
        "game/scripts/b.gd": "extends Node\nfunc _ready() -> void:\n\t_twin()\nfunc _twin() -> void:\n\tpass\n",
        "game/scripts/base.gd": "extends Node\nconst TONE := 1\nconst SAME := 2\n",
        "game/scripts/c.gd": "extends Node\nconst SAME := Base.SAME\nfunc _ready() -> void:\n\tprint(SAME)\n",
        "game/scripts/mid.gd": "extends \"res://scripts/base.gd\"\n",
        "game/scripts/heir.gd": "extends \"res://scripts/mid.gd\"\nfunc _ready() -> void:\n\tprint(TONE)\n",
        "game/tools/check_a.gd": "extends SceneTree\nfunc _initialize() -> void:\n\ta.checked()\n",
    }
    got = {(d["path"][-4:], d["name"], d["kind"]) for d in scan(files)}
    want = {("a.gd", "GONE", "const"), ("a.gd", "chain_c", "func"), ("a.gd", "dead_top", "func"),
            ("a.gd", "dead_leaf", "func"), ("a.gd", "checked", "test-only"), ("a.gd", "_twin", "func")}
    if got != want:
        print("dead_code selftest: FAIL\n  missing", want - got, "\n  extra", got - want)
        return 1
    print("dead_code selftest: OK")
    return 0


def keep_rules(found: list) -> tuple:
    """tools/dead_code_keep.txt: `path name  # why`, with * as a wildcard in both. (ids of the kept rows, rules that match nothing)."""
    kept, stale = set(), []
    for raw in (ROOT / "tools/dead_code_keep.txt").read_text(encoding="utf-8").split("\n"):
        rule = raw.split("#")[0].split()
        if len(rule) != 2:
            continue
        hits = [d for d in found if fnmatch.fnmatchcase(d["path"], rule[0]) and fnmatch.fnmatchcase(d["name"], rule[1])]
        kept |= {id(d) for d in hits}
        if not hits:
            stale.append(" ".join(rule))
    return kept, stale


def main() -> int:
    if "--selftest" in sys.argv:
        return selftest()
    opts = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    found = report()
    kept, stale = keep_rules(found)
    if "--all" not in sys.argv:
        found = [d for d in found if id(d) not in kept]
    if "kind" in opts:
        found = [d for d in found if d["kind"] == opts["kind"]]
    mark_new(found)
    unread = mark_open(found, opts["open"]) if "open" in opts else []
    if "json" in opts:
        Path(opts["json"]).write_text(json.dumps(found, indent=1))
    by_kind = defaultdict(list)
    for d in found:
        by_kind[d["kind"]].append(d)
    for kind, rows in sorted(by_kind.items()):
        print(f"\n{kind}: {len(rows)}")
        for d in sorted(rows, key=lambda r: (r["path"], r["line"])):
            size = f"{d['bytes'] // 1024} KB" if "bytes" in d else f"{d['name']}  ({d['end'] - d['line'] + 1} lines)"
            notes = [f"could be reached by {d['reach']}"] if "reach" in d else []
            notes += [f"new, {d['new']}"] if "new" in d else []
            notes += ["used in open pull request " + ", ".join(d["open"])] if "open" in d else []
            print(f"  {d['path']}:{d['line']}  {size}" + (f"  [{'; '.join(notes)}]" if notes else ""))
    for name in unread:
        print("  not read, look by hand:", name)
    for rule in stale:
        print("  keep rule matches nothing now, delete it:", rule)
    print(f"\nkept on purpose: {len(kept)}")
    print("\n" + ", ".join(f"{k} {len(v)}" for k, v in sorted(by_kind.items())) or "nothing")
    return 0


if __name__ == "__main__":
    sys.exit(main())
