#!/usr/bin/env python3
"""Delete a folder only when it is plainly the folder meant: the one way tools clear a folder.

Why (2026-12-04): a scratch script ran shutil.rmtree(dst) on a computed path; in a zsh loop
`set -- $pair` did not split the words, dst came out as `../` from a worktree, and the whole
Developer folder on the Mac was gone (every checkout, worktree and the raw map data). Every folder
clear in tools/ now goes through safe_rmtree, and tools/check_safe_delete.py fails on a bare one.

safe_rmtree(path, allowed_root) refuses, before touching anything, a path that:
  - is empty, or whose last part is `..` or `.`;
  - after realpath is not strictly inside allowed_root (one of them, when a list is given);
  - is $HOME or holds it, a home folder (/Users/x, /home/x, /root), `/` or a top-level folder,
    a temp root (/tmp, /private/tmp, the temp dir itself);
  - is any folder named Developer, or holds one;
  - is the repository (or the Claude project folder) or a folder above it, or holds the current
    working directory.
An allowed_root that is `/`, $HOME or above it, a Developer folder or a folder above the
repository is refused too, so a root can't quietly widen what may go.
A symlink is unlinked, never followed. A path that does not exist is fine (nothing to do).

Usage:
  python3 -I tools/safe_rm.py --root DIR [--root DIR2 ...] [--mkdir] PATH [PATH ...]
      deletes each PATH (folder or file) if it is inside one of the roots; --mkdir makes it
      again, empty (the old `rm -rf $d; mkdir -p $d`). Exit 0 done, 3 refused (nothing deleted
      for that path or any later one), 2 usage.
  python3 -I tools/safe_rm.py --why --root DIR PATH
      prints why PATH would be refused, or `ok`; deletes nothing.

From Python (tools/ is on sys.path for scripts run from tools/):
  from safe_rm import safe_rmtree, UnsafeDelete
  safe_rmtree(tmp, tempfile.gettempdir(), ignore_errors=True)
"""
from __future__ import annotations

import argparse
import os
import shutil
import stat
import sys
import tempfile
from pathlib import Path

REPO = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), os.pardir))
HOME_PARENTS = ("/Users", "/home", "/private/var/home")
CASE_BLIND = sys.platform == "darwin"  # APFS is case-insensitive by default


class UnsafeDelete(RuntimeError):
    """Raised instead of deleting: the message says which rule refused the path."""


def _key(p: str) -> str:
    return p.casefold() if CASE_BLIND else p


def _within(child: str, parent: str) -> bool:
    """child is parent or below it (both real, absolute)."""
    c, p = _key(child), _key(parent)
    return c == p or c.startswith(p.rstrip("/") + "/")


def _location(path: str) -> str:
    """The real place of path itself: its parent resolved, the last part kept (a link stays a link)."""
    path = os.path.abspath(os.path.expanduser(path))
    head, name = os.path.split(path.rstrip("/") or "/")
    return os.path.join(os.path.realpath(head), name) if name else "/"


def _temp_roots() -> set[str]:
    roots = {"/tmp", "/private/tmp", "/var/tmp", "/private/var/tmp", tempfile.gettempdir()}
    for var in ("TMPDIR", "RUNNER_TEMP"):
        if os.environ.get(var):
            roots.add(os.environ[var])
    return {_key(os.path.realpath(r)) for r in roots}


def _anchors(repo: str | None, cwd: str | None) -> list[str]:
    """The folders that must never be deleted or held by a deleted folder."""
    out = [os.path.realpath(repo or REPO), os.path.realpath(cwd or os.getcwd())]
    project = os.environ.get("CLAUDE_PROJECT_DIR")
    if project:
        out.append(os.path.realpath(project))
    return out


def protected(real: str, *, home: str | None = None, repo: str | None = None, cwd: str | None = None) -> str:
    """Why the real path `real` may never be deleted, or '' when nothing protects it."""
    home = os.path.realpath(home or os.path.expanduser("~"))
    parts = [p for p in real.split("/") if p]
    if len(parts) <= 1:
        return f"{real} is / or a top-level folder"
    if _within(home, real):
        return f"{real} is $HOME or holds it"
    if any(_key("/" + "/".join(parts[:-1])) == _key(h) for h in HOME_PARENTS) or _key(real) == "/root":
        return f"{real} is a home folder"
    if _key(real) in _temp_roots():
        return f"{real} is a temp root"
    if parts[-1].casefold() == "developer":
        return f"{real} is a Developer folder"
    for anchor in _anchors(repo, cwd):
        if _within(anchor, real):
            return f"{real} is or holds {anchor} (the repository, the project or the working folder)"
    # A folder that holds a Developer folder (e.g. a custom HOME above it).
    try:
        if any(e.name.casefold() == "developer" and e.is_dir(follow_symlinks=False) for e in os.scandir(real)):
            return f"{real} holds a Developer folder"
    except OSError:
        pass
    return ""


def root_problem(root: str, *, home: str | None = None, repo: str | None = None) -> str:
    """Why `root` can't be an allowed root, or ''."""
    if not str(root).strip():
        return "the allowed root is empty"
    real = os.path.realpath(os.path.expanduser(str(root)))
    home = os.path.realpath(home or os.path.expanduser("~"))
    if real == "/":
        return "the allowed root is /"
    if _within(home, real):
        return f"the allowed root {real} is $HOME or holds it"
    if os.path.basename(real).casefold() == "developer":
        return f"the allowed root {real} is a Developer folder"
    rep = os.path.realpath(repo or REPO)
    if _within(rep, real) and _key(rep) != _key(real):
        return f"the allowed root {real} holds the repository"
    return ""


def refusal(path, allowed_root, *, home: str | None = None, repo: str | None = None,
            cwd: str | None = None) -> str:
    """Why deleting `path` is refused, or '' when it is safe. Never touches the disk but to read."""
    raw = os.fspath(path) if path is not None else ""
    if not raw.strip():
        return "the path is empty"
    last = raw.rstrip("/").split("/")[-1] if raw.rstrip("/") else "/"
    if last in ("..", ".", "~"):
        return f"the path {raw!r} ends in {last!r}"
    roots = allowed_root if isinstance(allowed_root, (list, tuple)) else [allowed_root]
    if not roots:
        return "no allowed root"
    for r in roots:
        why = root_problem(os.fspath(r) if r is not None else "", home=home, repo=repo)
        if why:
            return why
    real = _location(raw)
    why = protected(real, home=home, repo=repo, cwd=cwd)
    if why:
        return why
    real_roots = [os.path.realpath(os.path.expanduser(os.fspath(r))) for r in roots]
    if not any(_within(real, r) and _key(real) != _key(r) for r in real_roots):
        return f"{real} is not inside {' or '.join(real_roots)}"
    return ""


def safe_rmtree(path, allowed_root, *, ignore_errors: bool = False, home: str | None = None,
                repo: str | None = None, cwd: str | None = None) -> bool:
    """Delete path (a folder, file or link) if refusal() allows it; True when something went.

    A refusal always raises UnsafeDelete, even with ignore_errors (that only covers errors while
    deleting, as in shutil.rmtree)."""
    why = refusal(path, allowed_root, home=home, repo=repo, cwd=cwd)
    if why:
        raise UnsafeDelete(f"safe_rm: refused: {why}")
    real = _location(os.fspath(path))
    try:
        st = os.lstat(real)
    except FileNotFoundError:
        return False
    try:
        if stat.S_ISDIR(st.st_mode):
            shutil.rmtree(real, ignore_errors=ignore_errors)
        else:
            os.unlink(real)  # a file, or a link (never followed)
    except OSError:
        if not ignore_errors:
            raise
    return True


def safe_clear(path, allowed_root, **kw) -> Path:
    """safe_rmtree, then make the folder again, empty."""
    safe_rmtree(path, allowed_root, **kw)
    out = Path(_location(os.fspath(path)))
    out.mkdir(parents=True, exist_ok=True)
    return out


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", action="append", default=[], help="a folder the paths must be inside")
    ap.add_argument("--mkdir", action="store_true", help="make each path again, empty")
    ap.add_argument("--why", action="store_true", help="only say whether each path would be refused")
    ap.add_argument("paths", nargs="*")
    a = ap.parse_args(argv)
    if not a.root or not a.paths:
        print("usage: tools/safe_rm.py --root DIR [--mkdir] PATH...", file=sys.stderr)
        return 2
    for p in a.paths:
        why = refusal(p, a.root)
        if a.why:
            print(f"{p}: {why or 'ok'}")
            continue
        if why:
            print(f"safe_rm: refused {p!r}: {why} (nothing deleted)", file=sys.stderr)
            return 3
        safe_rmtree(p, a.root)
        if a.mkdir:
            Path(_location(p)).mkdir(parents=True, exist_ok=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
