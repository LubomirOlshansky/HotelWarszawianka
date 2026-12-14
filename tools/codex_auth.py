"""One live Codex login shared by every cloud thread: newest copy wins, a refresh is written back.

Usage:
  python3 -I tools/codex_auth.py sync-in     # before a run: install the newest login as ~/.codex/auth.json
  python3 -I tools/codex_auth.py sync-out    # after (and during) a run: save a refreshed login for the others
  python3 -I tools/codex_auth.py status      # where each copy is from, its refresh date and expiry (no tokens)
  python3 -I tools/codex_auth.py relogin     # last resort: `codex login --device-auth`, then sync-out
  option: --shared=PATH (default $CODEX_AUTH_SHARED or /mnt/project-files/.codex-auth/auth.json)

Why (F, 2026-12-13, Codex/skills plan part A): the env var CODEX_AUTH_JSON_B64 is a copy of one
ChatGPT login. Its refresh token works once, so the first thread that refreshes (Codex does when
the access token is about to expire, roughly every 10 days) kills the stored copy for every other
thread, and a device code typed in one container fixed only that one. Now every Codex run starts
from the newest of three copies (the env var, the live copy on the project mount, the local file),
and a refreshed login is copied back to the mount within one poll, so the others pick it up. A
device code, when one is still needed, fixes every thread at once. The env var is only the seed.

Never prints a token. The live copy sits in a hidden folder of the project mount, mode 0600; it is
never attached, committed or copied anywhere else (CLAUDE.md "Repo": no keys in tracked files).
Do not seed the cloud from the Mac's own ~/.codex/auth.json again: two places refreshing one login
rotate each other out.
"""
import base64
import datetime
import json
import os
import pathlib
import subprocess
import sys

LOCAL = pathlib.Path.home() / ".codex/auth.json"
DEFAULT_SHARED = "/mnt/project-files/.codex-auth/auth.json"


def shared_path(opts: dict[str, str] | None = None) -> pathlib.Path | None:
    """The live copy on the project mount, or None when there is no mount (a Mac or CI run)."""
    raw = (opts or {}).get("shared") or os.environ.get("CODEX_AUTH_SHARED") or DEFAULT_SHARED
    path = pathlib.Path(raw)
    return path if path.parent.parent.is_dir() else None


def _parse(raw: bytes) -> dict | None:
    try:
        data = json.loads(raw)
    except (ValueError, UnicodeDecodeError):
        return None
    return data if isinstance(data, dict) and data.get("tokens") else None


def refreshed_at(data: dict) -> datetime.datetime:
    """`last_refresh` as an aware time; a copy without one counts as the oldest."""
    raw = str(data.get("last_refresh") or "")
    try:
        when = datetime.datetime.fromisoformat(raw.replace("Z", "+00:00"))
    except ValueError:
        return datetime.datetime.min.replace(tzinfo=datetime.timezone.utc)
    return when if when.tzinfo else when.replace(tzinfo=datetime.timezone.utc)


def expires_at(data: dict) -> str:
    """The access token's expiry from its JWT payload (read only the `exp` claim)."""
    token = str((data.get("tokens") or {}).get("access_token") or "")
    parts = token.split(".")
    if len(parts) < 2:
        return "unknown"
    try:
        pad = parts[1] + "=" * (-len(parts[1]) % 4)
        exp = json.loads(base64.urlsafe_b64decode(pad)).get("exp")
        return datetime.datetime.fromtimestamp(int(exp), datetime.timezone.utc).strftime("%Y-%m-%d %H:%MZ")
    except (ValueError, TypeError):
        return "unknown"


def copies(shared: pathlib.Path | None, local: pathlib.Path = LOCAL) -> list[tuple[str, bytes, dict]]:
    """Every readable copy as (source, bytes, parsed)."""
    found: list[tuple[str, bytes, dict]] = []
    blob = os.environ.get("CODEX_AUTH_JSON_B64", "").strip()
    if blob:
        try:
            raw = base64.b64decode(blob)
        except ValueError:
            raw = b""
        data = _parse(raw)
        if data:
            found.append(("env", raw, data))
    for name, path in (("shared", shared), ("local", local)):
        if path is not None and path.is_file():
            raw = path.read_bytes()
            data = _parse(raw)
            if data:
                found.append((name, raw, data))
    return found


def newest(found: list[tuple[str, bytes, dict]]) -> tuple[str, bytes, dict] | None:
    """The copy refreshed last; on a tie the earlier source in the list (env, shared, local)."""
    best = None
    for item in found:
        if best is None or refreshed_at(item[2]) > refreshed_at(best[2]):
            best = item
    return best


def _write_private(path: pathlib.Path, raw: bytes) -> None:
    """Write raw into path, created at mode 0600 (never readable by others, not even for a moment)."""
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    try:
        os.fchmod(fd, 0o600)  # an existing file keeps its old mode through O_CREAT
        os.write(fd, raw)
    finally:
        os.close(fd)


def _write(path: pathlib.Path, raw: bytes) -> None:
    """Write in one step where the file system allows it (a temp file, then rename), mode 0600 throughout."""
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".tmp")
    _write_private(tmp, raw)
    try:
        os.replace(tmp, path)
    except OSError:  # a network mount without rename: write in place, then drop the temp file
        _write_private(path, raw)
        tmp.unlink(missing_ok=True)


def sync_in(shared: pathlib.Path | None, local: pathlib.Path = LOCAL) -> str:
    """Install the newest copy as the local login; returns its source ('' when there is none)."""
    best = newest(copies(shared, local))
    if best is None:
        return ""
    if not local.is_file() or local.read_bytes() != best[1]:
        _write(local, best[1])
    return best[0]


def sync_out(shared: pathlib.Path | None, local: pathlib.Path = LOCAL) -> bool:
    """Save the local login to the mount when it is newer than the live copy there; True if written.
    An older copy never overwrites a newer one, so two threads cannot undo each other's refresh."""
    if shared is None or not local.is_file():
        return False
    mine = _parse(local.read_bytes())
    if mine is None:
        return False
    theirs = _parse(shared.read_bytes()) if shared.is_file() else None
    if theirs is not None and refreshed_at(theirs) >= refreshed_at(mine):
        return False
    _write(shared, local.read_bytes())
    back = _parse(shared.read_bytes())
    if back is None or refreshed_at(back) != refreshed_at(mine):
        sys.exit(f"codex_auth: the live copy at {shared} did not read back: run sync-out again")
    return True


AUTH_ERRORS = ("refresh token", "refresh_token", "401 Unauthorized", "Not logged in", "login again",
    "token_expired", "invalid_grant")


def is_auth_error(log_text: str) -> bool:
    """A Codex log that ended on a sign-in problem (worth a sync-in and one retry)."""
    low = log_text.lower()
    return any(k.lower() in low for k in AUTH_ERRORS)


def ensure(shared: pathlib.Path | None = None) -> None:
    """For the run scripts: a login must be in place before `codex exec`."""
    if not sync_in(shared if shared is not None else shared_path()):
        sys.exit("codex_auth: no Codex login (env CODEX_AUTH_JSON_B64, the live copy or ~/.codex/auth.json); "
            "run `python3 -I tools/codex_auth.py relogin` and post the code to F")


def main(argv: list[str]) -> int:
    opts = dict(a.lstrip("-").partition("=")[::2] for a in argv if a.startswith("--"))
    cmd = next((a for a in argv if not a.startswith("--")), "")
    shared = shared_path(opts)
    if cmd == "sync-in":
        src = sync_in(shared)
        print(f"codex_auth: login from {src}" if src else "codex_auth: no login found")
        return 0 if src else 1
    if cmd == "sync-out":
        print("codex_auth: live copy updated" if sync_out(shared) else "codex_auth: live copy already newest")
        return 0
    if cmd == "status":
        for src, _, data in copies(shared):
            print(f"codex_auth: {src}: refreshed {refreshed_at(data):%Y-%m-%d %H:%MZ}, access token "
                f"expires {expires_at(data)}")
        print(f"codex_auth: live copy {'at ' + str(shared) if shared else 'off (no project mount)'}")
        return 0
    if cmd == "relogin":
        # Prints the device URL and code; the thread posts them to F and waits (run it in the background).
        code = subprocess.run(["codex", "login", "--device-auth"], stdin=subprocess.DEVNULL).returncode
        if code == 0:
            sync_out(shared)
            print("codex_auth: signed in; the live copy now serves every thread")
        return code
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
