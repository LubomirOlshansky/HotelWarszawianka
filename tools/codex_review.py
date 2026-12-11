"""Batched Codex code review of merged work: one standard brief, one run per area, findings to files.

Usage:
  python3 -I tools/codex_review.py --since=24h            # main's merges in the last 24 hours
  python3 -I tools/codex_review.py --range=A..B           # the commits in a git range
  python3 -I tools/codex_review.py --pr=1509 [--pr=1508]  # named pull requests (merged or open)
  options: --dry-run (write the briefs, run nothing)  --out=DIR (default build/review/<stamp>)
           --effort=high  --model=NAME  --only=gameplay,render,map,tools

Why (F, 2026-12-11): one Codex pass over a day's merges, grouped by area, catches what per-PR
reviews miss (two PRs that each look right and break together) and costs a handful of runs a day
instead of one per PR. The brief lives in .claude/skills/codex-review/brief.md (the skill of the
same name says when and how to act on the findings).

How: lists the commits (or PR merge/head commits), sorts each into the areas whose paths it
touches (AREAS), writes one brief per area that has commits (the standard brief + the commit list
+ the area's questions), then runs `codex exec -s read-only` for every brief in parallel against
the repo and writes `out-<area>.md` beside the brief. Codex logs in from env CODEX_AUTH_JSON_B64
when ~/.codex/auth.json is missing (written there only, never in the repo). Codex reads the repo
and writes nothing; acting on findings is the thread's job.
"""
import base64
import json
import os
import pathlib
import subprocess
import sys
import time

MAX_PER_RUN = 15
ROOT = pathlib.Path(__file__).resolve().parent.parent
BRIEF = ROOT / ".claude/skills/codex-review/brief.md"

# area -> (path prefixes that put a commit in it, the questions added to its brief)
AREAS: dict[str, tuple[tuple[str, ...], str]] = {
    "gameplay": (
        ("game/scripts/", "game/data/"),
        "Interactions between activities, offers, calls, missions, story and the HUD; save data "
        "(old saves without a new key, versioning, write frequency, corrupted data); resume after "
        "restart; state that leaks across cancel, fail or app close; anything run every frame.",
    ),
    "render": (
        ("game/shaders/", "game/scripts/quality", "game/scripts/weather", "game/scripts/lights"),
        "Shader correctness on the Mobile renderer / Metal (precision, divide by zero, NaN, unset "
        "uniforms per quality tier), per-frame cost, tier caps actually applied, both city paths.",
    ),
    "map": (
        ("tools/bake", "tools/lim_", "game/scripts/map_builder", "game/scripts/landmarks",
         "game/scripts/sector", "game/map/"),
        "Bake determinism, runtime build vs prebuilt sectors giving the same city, collisions "
        "missing or left behind (car falls through or sticks), worker-thread safety.",
    ),
    "tools": (
        ("tools/", "game/tools/", ".github/"),
        "Checks that pass trivially or no longer guard what they claim, CI steps that skip silently.",
    ),
}


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def commits_since(spec: str) -> list[str]:
    unit = {"h": 3600, "d": 86400}[spec[-1]]
    since = time.time() - float(spec[:-1]) * unit
    out = git("log", "--first-parent", "--format=%H", f"--since=@{int(since)}", "origin/main")
    return out.split()


def commits_for_pr(n: int) -> list[str]:
    raw = subprocess.run(["gh", "api", f"repos/{{owner}}/{{repo}}/pulls/{n}"], cwd=ROOT, check=True,
        capture_output=True, text=True).stdout
    pr = json.loads(raw)
    sha = pr.get("merge_commit_sha") if pr.get("merged") else pr["head"]["sha"]
    subprocess.run(["git", "fetch", "-q", "origin", sha], cwd=ROOT, check=False)
    return [sha]


def areas_of(sha: str) -> list[str]:
    files = git("show", "--format=", "--name-only", sha).split()
    hit = [a for a, (prefixes, _) in AREAS.items() if a != "tools" and any(f.startswith(prefixes) for f in files)]
    # "tools" only for commits that touch nothing else: most PRs carry a check, and each area's
    # brief already asks whether its checks guard what they claim.
    if not hit and any(f.startswith(AREAS["tools"][0]) for f in files):
        hit = ["tools"]
    return hit


def ensure_login() -> None:
    auth = pathlib.Path.home() / ".codex/auth.json"
    if auth.exists():
        return
    blob = os.environ.get("CODEX_AUTH_JSON_B64", "")
    if not blob:
        sys.exit("codex_review: no ~/.codex/auth.json and no CODEX_AUTH_JSON_B64 (see the codex-review skill)")
    auth.parent.mkdir(parents=True, exist_ok=True)
    auth.write_bytes(base64.b64decode(blob))
    auth.chmod(0o600)


def main(argv: list[str]) -> int:
    opts: dict[str, list[str]] = {}
    for a in argv:
        key, _, val = a.lstrip("-").partition("=")
        opts.setdefault(key, []).append(val)
    subprocess.run(["git", "fetch", "-q", "origin", "main"], cwd=ROOT, check=False)
    if "since" in opts:
        shas = commits_since(opts["since"][0])
    elif "range" in opts:
        shas = git("log", "--first-parent", "--format=%H", opts["range"][0]).split()
    elif "pr" in opts:
        shas = [s for n in opts["pr"] for s in commits_for_pr(int(n))]
    else:
        print(__doc__)
        return 2
    if not shas:
        print("codex_review: no commits in that span")
        return 0
    only = set(",".join(opts.get("only", [""])).split(",")) - {""}
    stamp = time.strftime("%Y%m%d-%H%M%S")
    out = pathlib.Path(opts.get("out", [str(ROOT / "build/review" / stamp)])[0])
    out.mkdir(parents=True, exist_ok=True)
    by_area: dict[str, list[str]] = {}
    for sha in shas:
        for a in areas_of(sha):
            if not only or a in only:
                by_area.setdefault(a, []).append(sha)
    # A run with more than MAX_PER_RUN commits loses depth: split the area into parts.
    parts: dict[str, list[str]] = {}
    for area, list_ in by_area.items():
        chunks = [list_[i:i + MAX_PER_RUN] for i in range(0, len(list_), MAX_PER_RUN)]
        for i, chunk in enumerate(chunks):
            parts[area if len(chunks) == 1 else f"{area}{i + 1}"] = chunk
    brief = BRIEF.read_text(encoding="utf-8")
    briefs: dict[str, pathlib.Path] = {}
    for area, list_ in parts.items():
        lines = [git("log", "-1", "--format=%h %s", s).strip() for s in list_]
        text = (f"{brief}\n\n## Scope: {area}\nCommits on main (squash merges; `git show <sha>`):\n"
            + "\n".join(f"- {line}" for line in lines)
            + f"\n\nArea questions: {AREAS[area.rstrip('0123456789')][1]}\n"
            + "Other merges in the same span (for interactions, not to review alone):\n"
            + "\n".join(f"- {git('log', '-1', '--format=%h %s', s).strip()}" for s in shas if s not in list_) + "\n")
        path = out / f"brief-{area}.md"
        path.write_text(text, encoding="utf-8")
        briefs[area] = path
    print(f"codex_review: {len(shas)} commits -> areas {', '.join(f'{a} ({len(v)})' for a, v in parts.items())}; briefs in {out}")
    if "dry-run" in opts:
        return 0
    ensure_login()
    effort = opts.get("effort", ["high"])[0]
    procs = []
    for area, path in briefs.items():
        cmd = ["codex", "exec", "--skip-git-repo-check", "-s", "read-only", "-C", str(ROOT),
            "-c", f'model_reasoning_effort="{effort}"', "-o", str(out / f"out-{area}.md"), "-"]
        if "model" in opts:
            cmd[2:2] = ["-m", opts["model"][0]]
        log = open(out / f"log-{area}.txt", "w", encoding="utf-8")
        procs.append((area, subprocess.Popen(cmd, cwd=ROOT, stdin=open(path, encoding="utf-8"), stdout=log, stderr=subprocess.STDOUT)))
    bad = 0
    for area, p in procs:
        code = p.wait()
        size = (out / f"out-{area}.md").stat().st_size if (out / f"out-{area}.md").exists() else 0
        print(f"codex_review: {area} exit {code}, {size} bytes -> {out / f'out-{area}.md'}")
        bad += code != 0 or size == 0
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
