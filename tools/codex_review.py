"""Batched Codex code review of merged work: one standard brief, one run per area, findings to files.

Usage:
  python3 -I tools/codex_review.py --checkpoint=FILE        # main since the sha in FILE (the daily run)
  python3 -I tools/codex_review.py --range=A..B             # the first-parent commits in a git range
  python3 -I tools/codex_review.py --since=24h              # main's commits of the last 24 hours (ad hoc)
  python3 -I tools/codex_review.py --pr=1509                # one pull request (merged or open)
  python3 -I tools/codex_review.py --accept --checkpoint=FILE   # after verifying and logging: mark it accepted
  options: --dry-run (write the briefs, run nothing)  --out=DIR (default build/review/<stamp>)
           --effort=high  --model=NAME (default MODEL)  --only=gameplay,render,map,platform,tools
           --jobs=N (parallel runs, default 4)  --timeout=MIN (per run, default 45)

Why (F, 2026-12-11, CLAUDE.md "Code review"): one Codex pass over a day's merges, grouped by
area, catches what per-PR reviews miss (two PRs that each look right and break together); the
11 Dec batch found ~12 such bugs in PRs that had each passed a per-PR review.

How: lists the commits, sorts each into the areas whose paths it touches (AREAS; a path no area
names is reported), writes one brief per area with commits (the standard brief, the reviewed sha,
the commit list, every changed path of the whole span, the area's questions), splits an area
over MAX_PER_RUN commits into parts, and runs `codex exec -s read-only` on a detached worktree at
the reviewed sha (build/review/<stamp>/tree), at most --jobs at once. A part passes only when its
`out-<part>.md` holds the `REVIEW-DONE:` line the brief asks for. `manifest.json` records each
part's status; with --checkpoint the file is moved to the reviewed sha only when every part
passed, so a missed or failed day is caught up by the next run. That sha is only *collected*:
after the thread has verified and logged the findings it runs `--accept`, which copies it to the
`-accepted` file beside the checkpoint (checkpoint.txt -> checkpoint-accepted.txt). A store build
waits until the accepted sha covers it (Astra, 2026-12-13: the checkpoint used to move before Claude
had verified anything). The login comes from tools/codex_auth.py (newest of the env var, the live
copy on the project mount and ~/.codex/auth.json; a refresh is written back). Codex reads and
writes nothing in the repo; acting on findings is the thread's job (the skill `codex`).
"""
import json
import os
import pathlib
import re
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import codex_auth  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
BRIEF = ROOT / ".claude/skills/codex/review-brief.md"
MODEL = "gpt-6.2-sol"
MAX_PER_RUN = 15
DONE = "REVIEW-DONE:"
DONE_LINE = re.compile(r"REVIEW-DONE: \d+ findings?")  # the whole last line of a finished report

# area -> (path prefixes that put a commit in it, the questions added to its brief). A commit can
# land in several areas; "tools" takes only commits no other area took (most PRs carry a check,
# and every brief asks whether its checks guard what they claim).
AREAS: dict[str, tuple[tuple[str, ...], str]] = {
    "gameplay": (
        ("game/scripts/", "game/data/", "game/dialogue/", "game/main.tscn", "game/boot.tscn"),
        "Interactions between activities, offers, calls, missions, story and the HUD; save data "
        "(old saves without a new key, versioning, write frequency, corrupted data); resume after "
        "restart; state that leaks across cancel, fail or app close; anything run every frame.",
    ),
    "render": (
        ("game/shaders/", "game/scripts/quality", "game/scripts/weather", "game/scripts/lights",
         "game/scripts/wet_", "game/scripts/post"),
        "Shader correctness on the Mobile renderer / Metal (precision, divide by zero, NaN, unset "
        "uniforms per quality tier), per-frame cost, tier caps actually applied, both city paths.",
    ),
    "map": (
        ("tools/bake", "tools/lim_", "tools/lane_", "tools/road_", "tools/area_", "tools/osm_",
         "game/scripts/map_builder", "game/scripts/landmarks", "game/scripts/sector",
         "game/scripts/rail", "game/map/", "game/models/"),
        "Bake determinism, runtime build vs prebuilt sectors giving the same city, collisions "
        "missing or left behind (car falls through or sticks), worker-thread safety.",
    ),
    "platform": (
        ("game/project.godot", "game/export_presets.cfg", "game/addons/", "game/icons/", "tools/export_", ".github/",
         "tools/ci_", "tools/verify.sh"),
        "Export and platform settings (iOS/Android), project settings that change every device, "
        "CI and gate rules that could skip a check or pass on failure.",
    ),
    "tools": (
        ("tools/", "game/tools/"),
        "Checks that pass trivially or no longer guard what they claim, tools that write or "
        "delete outside their folder.",
    ),
}
# Paths no review needs (docs, art, sound); anything else unmatched is reported.
QUIET = ("docs/", ".gitignore", "AGENTS.md", "CLAUDE.md", "CREDITS.md", "game/fonts/", "site/",
         "game/art/", "game/audio/", ".claude/", "README", "CONTRIBUTING", "LICENSE", "scratch/")
ADDON_DOCS = {"LICENSE", "README.md", "OFL-IBMPlexSans.txt", "OFL-IBMPlexMono.txt", "OFL-JetBrainsMono.txt"}


def is_quiet(path: str) -> bool:
    return path.startswith(QUIET) or (
        path.startswith("game/addons/") and pathlib.PurePosixPath(path).name in ADDON_DOCS)


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def report_done(text: str) -> bool:
    """A finished report ends on its own `REVIEW-DONE: <n> findings` line; the marker quoted in prose
    ("the result has no REVIEW-DONE: line") does not count."""
    lines = [l.strip() for l in text.strip().splitlines() if l.strip()]
    return bool(lines) and DONE_LINE.fullmatch(lines[-1]) is not None


def read_checkpoint(path: pathlib.Path, target: str) -> str:
    """The stored sha, which must be a full commit id on target's history (a blank or half-written
    file would otherwise make `..target` mean HEAD..target and review nothing)."""
    start = path.read_text(encoding="utf-8").strip()
    if not re.fullmatch(r"[0-9a-f]{40}", start):
        sys.exit(f"codex_review: checkpoint {path} does not hold a full commit sha: {start!r}")
    if subprocess.run(["git", "merge-base", "--is-ancestor", start, target], cwd=ROOT).returncode != 0:
        sys.exit(f"codex_review: checkpoint {start[:12]} is not an ancestor of main {target[:12]}")
    return start


def write_checkpoint(path: pathlib.Path, sha: str) -> None:
    """Replace the file in one step, so an interrupted write cannot leave it blank."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(sha + "\n", encoding="utf-8")
    os.replace(tmp, path)


def first_parent(spec: str) -> list[str]:
    return git("log", "--first-parent", "--format=%H", spec).split()


def commits_for_pr(n: int) -> tuple[list[str], str]:
    """The PR's own commits (merged: its squash commit; open: base..head) and the sha to read."""
    raw = subprocess.run(["gh", "api", f"repos/{{owner}}/{{repo}}/pulls/{n}"], cwd=ROOT, check=True,
        capture_output=True, text=True).stdout
    pr = json.loads(raw)
    if pr.get("merged"):
        sha = pr["merge_commit_sha"]
        git("fetch", "-q", "origin", sha)
        return [sha], sha
    head = pr["head"]["sha"]
    git("fetch", "-q", "origin", f"pull/{n}/head")
    base = git("merge-base", "origin/main", head).strip()
    return git("log", "--format=%H", f"{base}..{head}").split(), head


def changed(sha: str) -> list[str]:
    # The first-parent diff (a real merge commit counts as all it brought in), NUL-delimited.
    out = git("diff", "-z", "--name-only", f"{sha}^1", sha)
    return [p for p in out.split("\0") if p]


def areas_of(files: list[str]) -> list[str]:
    files = [f for f in files if not is_quiet(f)]
    hit = [a for a, (pre, _) in AREAS.items() if a != "tools" and any(f.startswith(pre) for f in files)]
    if not hit and any(f.startswith(AREAS["tools"][0]) for f in files):
        hit = ["tools"]
    return hit


def accepted_path(checkpoint: pathlib.Path) -> pathlib.Path:
    """checkpoint.txt -> checkpoint-accepted.txt: the sha whose findings were verified and logged."""
    return checkpoint.with_name(f"{checkpoint.stem}-accepted{checkpoint.suffix}")


def accept(checkpoint: pathlib.Path) -> int:
    """Mark the collected sha accepted (run after the findings are verified, logged and S1 handled)."""
    if not checkpoint.exists():
        sys.exit(f"codex_review: no checkpoint {checkpoint}")
    sha = checkpoint.read_text(encoding="utf-8").strip()
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        sys.exit(f"codex_review: checkpoint {checkpoint} does not hold a full commit sha: {sha!r}")
    write_checkpoint(accepted_path(checkpoint), sha)
    print(f"codex_review: accepted {sha[:12]} -> {accepted_path(checkpoint)}")
    return 0


def check_opts(opts: dict[str, list[str]]) -> None:
    """Refuse a bad option combination before anything else (code review 13 Dec: a failed fetch made
    the refusal tests pass for the wrong reason)."""
    if "checkpoint" in opts and "only" in opts:
        sys.exit("codex_review: --only cannot be used with --checkpoint (a part left out would be skipped for good)")
    if "pr" in opts and len(opts["pr"]) != 1:
        sys.exit("codex_review: one --pr per run (each PR is read in its own tree)")


def main(argv: list[str]) -> int:
    opts: dict[str, list[str]] = {}
    for a in argv:
        key, _, val = a.lstrip("-").partition("=")
        opts.setdefault(key, []).append(val)
    check_opts(opts)
    if "accept" in opts:
        if "checkpoint" not in opts:
            sys.exit("codex_review: --accept needs --checkpoint=FILE")
        return accept(pathlib.Path(opts["checkpoint"][0]))
    if subprocess.run(["git", "fetch", "-q", "origin", "main"], cwd=ROOT).returncode != 0:
        sys.exit("codex_review: git fetch origin main failed: not reviewing a stale main")
    if git("rev-parse", "--is-shallow-repository").strip() == "true":
        git("fetch", "-q", "--deepen=300", "origin", "main")  # each commit's parent for its diff
    target = git("rev-parse", "origin/main").strip()
    checkpoint = pathlib.Path(opts["checkpoint"][0]) if "checkpoint" in opts else None
    if checkpoint is not None:
        if not checkpoint.exists():
            sys.exit(f"codex_review: no checkpoint {checkpoint}: write the last reviewed main sha in it")
        if "only" in opts:
            sys.exit("codex_review: --only cannot be used with --checkpoint (a part left out would be skipped for good)")
        start = read_checkpoint(checkpoint, target)
        shas = first_parent(f"{start}..{target}")
    elif "since" in opts:
        spec = opts["since"][0]
        since = time.time() - float(spec[:-1]) * {"h": 3600, "d": 86400}[spec[-1]]
        shas = git("log", "--first-parent", "--format=%H", f"--since=@{int(since)}", target).split()
    elif "range" in opts:
        shas = first_parent(opts["range"][0])
        target = git("rev-parse", opts["range"][0].split("..")[-1] or "HEAD").strip()
    elif "pr" in opts:
        if len(opts["pr"]) != 1:
            sys.exit("codex_review: one --pr per run (each PR is read in its own tree)")
        shas, target = commits_for_pr(int(opts["pr"][0]))
    else:
        print(__doc__)
        return 2
    if not shas:
        print("codex_review: no commits in that span")
        return 0
    shas.reverse()  # oldest first: a part reads like the day happened
    only = set(",".join(opts.get("only", [""])).split(",")) - {""}
    out = pathlib.Path(opts.get("out", [str(ROOT / "build/review" / time.strftime("%Y%m%d-%H%M%S"))])[0])
    out.mkdir(parents=True, exist_ok=True)
    by_area: dict[str, list[str]] = {}
    all_paths: set[str] = set()
    unmatched: set[str] = set()
    for sha in shas:
        files = changed(sha)
        all_paths.update(files)
        unmatched.update(f for f in files if not is_quiet(f)
            and not any(f.startswith(pre) for pre, _ in AREAS.values()))
        for a in areas_of(files):
            if not only or a in only:
                by_area.setdefault(a, []).append(sha)
    parts: dict[str, list[str]] = {}
    for area, list_ in by_area.items():
        n = -(-len(list_) // MAX_PER_RUN)  # parts of even size, none over MAX_PER_RUN
        chunks = [list_[i * len(list_) // n:(i + 1) * len(list_) // n] for i in range(n)]
        for i, chunk in enumerate(chunks):
            parts[area if len(chunks) == 1 else f"{area}{i + 1}"] = chunk
    line = {s: git("log", "-1", "--format=%h %s", s).strip() for s in shas}
    brief = BRIEF.read_text(encoding="utf-8")
    briefs: dict[str, pathlib.Path] = {}
    for part, list_ in parts.items():
        area = part.rstrip("0123456789")
        text = (f"{brief}\n\n## Scope: {part}\nReview the tree at {target[:12]} (your working copy is "
            f"checked out there).\nCommits (oldest first; `git show <sha>`):\n"
            + "\n".join(f"- {line[s]}" for s in list_)
            + f"\n\nArea questions: {AREAS[area][1]}\n"
            + "Other commits in the same span (other parts review them; trace shared state into them):\n"
            + "\n".join(f"- {line[s]}" for s in shas if s not in list_)
            + "\n\nEvery path changed in the span:\n" + "\n".join(sorted(all_paths)) + "\n")
        path = out / f"brief-{part}.md"
        path.write_text(text, encoding="utf-8")
        briefs[part] = path
    print(f"codex_review: {len(shas)} commits up to {target[:12]} -> "
        + ", ".join(f"{a} ({len(v)})" for a, v in parts.items()) + f"; briefs in {out}")
    if unmatched:
        print("codex_review: paths no area covers (add them to AREAS or QUIET): " + ", ".join(sorted(unmatched)))
    manifest = {"target": target, "commits": len(shas), "parts": {p: "pending" for p in parts}}
    if "dry-run" in opts:
        return 0
    codex_auth.ensure()
    tree = out / "tree"
    if tree.exists():
        if git("-C", str(tree), "rev-parse", "HEAD").strip() != target:
            sys.exit(f"codex_review: {tree} is checked out at another sha than {target[:12]}: use a fresh --out")
        made_tree = False  # not ours: leave it in place
    else:
        git("worktree", "add", "-q", "--detach", str(tree), target)
        made_tree = True
    effort = opts.get("effort", ["high"])[0]
    model = opts.get("model", [MODEL])[0]
    jobs = int(opts.get("jobs", ["4"])[0])
    limit = float(opts.get("timeout", ["45"])[0]) * 60.0
    queue = list(briefs.items())
    running: list[tuple[str, subprocess.Popen, float]] = []
    while queue or running:
        while queue and len(running) < jobs:
            part, path = queue.pop(0)
            cmd = ["codex", "exec", "--skip-git-repo-check", "-s", "read-only", "-m", model, "-C", str(tree),
                "-c", f'model_reasoning_effort="{effort}"', "-o", str(out / f"out-{part}.md"), "-"]
            log = open(out / f"log-{part}.txt", "w", encoding="utf-8")
            running.append((part, subprocess.Popen(cmd, stdin=open(path, encoding="utf-8"), stdout=log,
                stderr=subprocess.STDOUT), time.time()))
        time.sleep(5)
        codex_auth.sync_out(codex_auth.shared_path())  # a refresh here reaches the other threads at once
        for item in list(running):
            part, p, t0 = item
            if p.poll() is None and time.time() - t0 < limit:
                continue
            if p.poll() is None:
                p.kill()
                p.wait()
            running.remove(item)
            res = out / f"out-{part}.md"
            text = res.read_text(encoding="utf-8") if res.exists() else ""
            ok = p.returncode == 0 and report_done(text)
            manifest["parts"][part] = "done" if ok else f"failed (exit {p.returncode})"
            print(f"codex_review: {part} {manifest['parts'][part]} -> {res}")
            (out / "manifest.json").write_text(json.dumps(manifest, indent=1), encoding="utf-8")
    if made_tree:
        git("worktree", "remove", "--force", str(tree))
    failed = [p for p, s in manifest["parts"].items() if s != "done"]
    if unmatched and checkpoint is not None:
        # A path no area reviewed must not slip past the checkpoint (code review 13 Dec: the Android export plugin).
        failed.append("unmatched paths (add them to AREAS or QUIET)")
    if checkpoint is not None and not failed:
        write_checkpoint(checkpoint, target)
        print(f"codex_review: checkpoint {checkpoint} -> {target[:12]} (collected; verify and log the "
            "findings, then run --accept)")
    elif failed:
        print(f"codex_review: FAILED parts {', '.join(failed)}: re-run; the checkpoint stays")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
