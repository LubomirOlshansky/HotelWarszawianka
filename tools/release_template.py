"""Fetch one Godot export template (the Linux release engine) without the whole 1.3 GB archive.

Usage (from the repository root):
    python3 -I tools/release_template.py [--version 4.7.2] [--member linux_release.x86_64]
                                         [--dest DIR]

Godot publishes every platform's templates as one zip (`Godot_v<V>-stable_export_templates.tpz`,
1.28 GB for 4.7.2). The release smoke (tools/release_smoke.sh, tech-debt TD-40) needs one file of
it, the Linux release engine (about 70 MB). GitHub serves the asset with byte ranges, so this reads
the zip's end record and central directory with two small range requests, then the one member's
bytes, and inflates it here. The download goes through curl, so the shell's proxy and CA settings
apply.

The file lands where the editor looks for export templates,
`$XDG_DATA_HOME/godot/export_templates/<V>.stable/` (default `~/.local/share/...`), or in --dest,
and is made executable. A second run with the file present and the right size and CRC does nothing.
It also writes `version.txt` there, as the editor's own template install does.

Exit codes: 0 done (or already there), 1 a download or archive error, 2 usage.
"""
import argparse
import os
import struct
import subprocess
import sys
import zlib

URL = "https://github.com/godotengine/godot/releases/download/{v}-stable/Godot_v{v}-stable_export_templates.tpz"


def fetch(url: str, start: int, end: int) -> bytes:
    """Bytes start..end (inclusive) of url, through curl."""
    out = subprocess.run(["curl", "-sSfL", "--retry", "4", "-r", f"{start}-{end}", url],
                         capture_output=True, check=False)
    if out.returncode != 0:
        raise RuntimeError(f"curl {start}-{end}: {out.stderr.decode(errors='replace').strip()}")
    want = end - start + 1
    if len(out.stdout) != want:
        raise RuntimeError(f"range {start}-{end}: got {len(out.stdout)} bytes, wanted {want} "
                           "(the server ignored the range?)")
    return out.stdout


def size_of(url: str) -> int:
    out = subprocess.run(["curl", "-sSfLI", "--retry", "4", url], capture_output=True, check=False)
    if out.returncode != 0:
        raise RuntimeError(f"curl HEAD: {out.stderr.decode(errors='replace').strip()}")
    size = -1
    for line in out.stdout.decode(errors="replace").splitlines():
        if line.lower().startswith("content-length:"):
            size = int(line.split(":", 1)[1])  # the last one is the final answer's
    if size <= 0:
        raise RuntimeError("no Content-Length")
    return size


def central_directory(url: str, total: int) -> tuple[int, int]:
    """(offset, size) of the zip's central directory, Zip64 or not."""
    tail_len = min(total, 65536 + 22)
    tail = fetch(url, total - tail_len, total - 1)
    at = tail.rfind(b"PK\x05\x06")
    if at < 0:
        raise RuntimeError("no end-of-central-directory record")
    cd_size, cd_off = struct.unpack("<II", tail[at + 12:at + 20])
    if cd_off == 0xFFFFFFFF or cd_size == 0xFFFFFFFF:
        loc = tail.rfind(b"PK\x06\x07", 0, at)
        if loc < 0:
            raise RuntimeError("Zip64 locator missing")
        (eocd64,) = struct.unpack("<Q", tail[loc + 8:loc + 16])
        rec = fetch(url, eocd64, eocd64 + 55)
        if rec[:4] != b"PK\x06\x06":
            raise RuntimeError("bad Zip64 end record")
        cd_size, cd_off = struct.unpack("<QQ", rec[40:56])
    return cd_off, cd_size


def find_member(cd: bytes, member: str) -> dict:
    i = 0
    while i + 46 <= len(cd) and cd[i:i + 4] == b"PK\x01\x02":
        (method, _t, _d, crc, csize, usize, nlen, xlen, clen) = struct.unpack(
            "<HHHIIIHHH", cd[i + 10:i + 34])
        (local_off,) = struct.unpack("<I", cd[i + 42:i + 46])
        name = cd[i + 46:i + 46 + nlen].decode("utf-8", errors="replace")
        extra = cd[i + 46 + nlen:i + 46 + nlen + xlen]
        if 0xFFFFFFFF in (csize, usize, local_off):
            j = 0
            while j + 4 <= len(extra):
                tag, ln = struct.unpack("<HH", extra[j:j + 4])
                if tag == 1:
                    vals = list(struct.unpack(f"<{ln // 8}Q", extra[j + 4:j + 4 + ln - ln % 8]))
                    if usize == 0xFFFFFFFF:
                        usize = vals.pop(0)
                    if csize == 0xFFFFFFFF:
                        csize = vals.pop(0)
                    if local_off == 0xFFFFFFFF:
                        local_off = vals.pop(0)
                j += 4 + ln
        if name == member or name.endswith("/" + member):
            return {"name": name, "method": method, "crc": crc, "csize": csize,
                    "usize": usize, "local": local_off}
        i += 46 + nlen + xlen + clen
    raise RuntimeError(f"{member}: not in the archive")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--version", default="4.7.2")
    ap.add_argument("--member", default="linux_release.x86_64")
    ap.add_argument("--dest", default="")
    a = ap.parse_args()
    data_home = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")
    dest = a.dest or os.path.join(data_home, "godot", "export_templates", f"{a.version}.stable")
    path = os.path.join(dest, a.member)
    url = URL.format(v=a.version)
    try:
        total = size_of(url)
        cd_off, cd_size = central_directory(url, total)
        info = find_member(fetch(url, cd_off, cd_off + cd_size - 1), a.member)
        if os.path.isfile(path) and os.path.getsize(path) == info["usize"]:
            with open(path, "rb") as f:
                if zlib.crc32(f.read()) == info["crc"]:
                    print(f"release_template: {path} already there ({info['usize']} bytes)")
                    return 0
        head = fetch(url, info["local"], info["local"] + 29)
        if head[:4] != b"PK\x03\x04":
            raise RuntimeError("bad local header")
        nlen, xlen = struct.unpack("<HH", head[26:30])
        start = info["local"] + 30 + nlen + xlen
        raw = fetch(url, start, start + info["csize"] - 1)
        if info["method"] == 8:
            body = zlib.decompress(raw, -15)
        elif info["method"] == 0:
            body = raw
        else:
            raise RuntimeError(f"compression method {info['method']} not supported")
        if len(body) != info["usize"] or zlib.crc32(body) != info["crc"]:
            raise RuntimeError("size or CRC mismatch after inflating")
    except RuntimeError as e:
        print(f"release_template: {e}", file=sys.stderr)
        return 1
    os.makedirs(dest, exist_ok=True)
    tmp = path + ".part"
    with open(tmp, "wb") as f:
        f.write(body)
    os.chmod(tmp, 0o755)
    os.replace(tmp, path)
    with open(os.path.join(dest, "version.txt"), "w") as f:
        f.write(f"{a.version}.stable\n")
    print(f"release_template: {info['name']} -> {path} ({len(body)} bytes, "
          f"{info['csize']} downloaded of {total})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
