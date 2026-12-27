"""The Mac's side of a store build that GitHub made: ask for it, fetch it, open it, sign the Android app.

Usage (from the repository root):
    python3 -I tools/release_github.py setup --stats-key=game/data/stats_key.json
        once, on the Mac: makes the key pair in ~/.config/aroundwarsaw, gives GitHub the public half
        (repository variable RELEASE_PUBLIC_KEY) and the play statistics' token (secret STATS_KEY_JSON)
    python3 -I tools/release_github.py pack --public-key=PEM --out=DIR --sha=SHA [--ios-build=N] [--android-code=N] FILE
        in the `release` workflow: FILE encrypted for the Mac, with its SHA-256 and the numbers
    python3 -I tools/release_github.py fetch --sha=FULL --branch=BRANCH --dir=DIR [--ios-build=N] [--android-code=N]
    python3 -I tools/release_github.py fetch --sha=FULL --branch=BRANCH --dir=DIR --run=ID [--platforms=ios,android]
        starts the `release` workflow on BRANCH (or takes the finished run ID), waits, downloads and
        opens what it built into DIR; prints "key=value" lines for tools/release.sh
    python3 -I tools/release_github.py sign-aab AAB --keystore=JKS [--alias=upload]
        swaps the workflow's throwaway signature for the upload key's; the keystore's password comes
        from the variable AW_KEYSTORE_PASSWORD
    python3 -I tools/release_github.py --selftest

Why encrypted: the repository is public, so anyone can download a run's artifacts. Only the Mac's
private key opens them. No store key ever goes to GitHub (F, 2026-12-25).
Exit codes: 0 done, 1 refused or failed, 2 usage.
"""
import argparse
import hashlib
import json
import os
import secrets
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from safe_rm import safe_rmtree  # noqa: E402

REPO = "LubomirOlshansky/HotelWarszawianka"
WORKFLOW = "release.yml"
PRIVATE_KEY = os.path.expanduser("~/.config/aroundwarsaw/github-builds.pem")
NAMES = {"ios": "store-ios", "android": "store-android"}
# No -pbkdf2: macOS's own openssl (LibreSSL) may lack it, and the pass is 256 random bits.
ENC = ["openssl", "enc", "-aes-256-cbc", "-md", "sha256"]
OAEP = ["-pkeyopt", "rsa_padding_mode:oaep"]


class Refused(Exception):
    pass


def run(args: list, **kw) -> str:
    out = subprocess.run(args, capture_output=True, text=True, **kw)
    if out.returncode:
        raise Refused("%s: %s" % (" ".join(args[:3]), out.stderr.strip()[-600:]))
    return out.stdout


def digest(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def make_keys(private: str) -> str:
    """The private key at `private` (made when missing, readable by its owner alone); returns the public PEM."""
    if not os.path.exists(private):
        os.makedirs(os.path.dirname(private), exist_ok=True)
        old = os.umask(0o077)
        try:
            run(["openssl", "genpkey", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:3072", "-out", private])
        finally:
            os.umask(old)
    return run(["openssl", "pkey", "-in", private, "-pubout"])


def pack(public_key: str, out: str, sha: str, ios_build: str, android_code: str, path: str) -> None:
    os.makedirs(out, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        key = os.path.join(tmp, "key")
        with open(key, "w", encoding="ascii") as f:
            f.write(secrets.token_hex(32))
        run(["openssl", "pkeyutl", "-encrypt", "-pubin", "-inkey", public_key, *OAEP,
             "-in", key, "-out", os.path.join(out, "key.enc")])
        run([*ENC, "-pass", "file:" + key, "-in", path, "-out", os.path.join(out, "payload.enc")])
    manifest = {"sha": sha, "ios_build": ios_build, "android_code": android_code,
                "file": os.path.basename(path), "sha256": digest(path)}
    with open(os.path.join(out, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f)


def unpack(private: str, src: str, out: str, sha: str) -> dict:
    """Decrypts the bundle in `src` into `out`; refuses another commit's or a changed file."""
    with open(os.path.join(src, "manifest.json"), encoding="utf-8") as f:
        manifest = json.load(f)
    if manifest["sha"] != sha:
        raise Refused("the bundle is of %s, not %s" % (manifest["sha"], sha))
    name = os.path.basename(manifest["file"])
    for number in (manifest["ios_build"], manifest["android_code"]):
        if number and not number.isdigit():
            raise Refused("a build number that is no number in the manifest")
    os.makedirs(out, exist_ok=True)
    target = os.path.join(out, name)
    with tempfile.TemporaryDirectory() as tmp:
        key = os.path.join(tmp, "key")
        run(["openssl", "pkeyutl", "-decrypt", "-inkey", private, *OAEP,
             "-in", os.path.join(src, "key.enc"), "-out", key])
        run([*ENC, "-d", "-pass", "file:" + key, "-in", os.path.join(src, "payload.enc"), "-out", target])
    if digest(target) != manifest["sha256"]:
        raise Refused("%s is not the file the workflow packed" % name)
    manifest["path"] = target
    return manifest


def gh_json(path: str):
    return json.loads(run(["gh", "api", path], timeout=120))


def dispatch(sha: str, branch: str, ios_build: str, android_code: str) -> int:
    """Starts the workflow on `branch`, whose head must be `sha`, and returns the run's id."""
    head = gh_json("repos/%s/git/ref/heads/%s" % (REPO, branch))["object"]["sha"]
    if head != sha:
        raise Refused("%s is at %s now, not %s: cut a release branch (skill `release`)" % (branch, head[:9], sha[:9]))
    tag = secrets.token_hex(4)
    run(["gh", "api", "-X", "POST", "repos/%s/actions/workflows/%s/dispatches" % (REPO, WORKFLOW),
         "-f", "ref=" + branch, "-f", "inputs[ios_build]=" + ios_build,
         "-f", "inputs[android_code]=" + android_code, "-f", "inputs[tag]=" + tag], timeout=120)
    for _ in range(30):
        time.sleep(10)
        runs = gh_json("repos/%s/actions/workflows/%s/runs?event=workflow_dispatch&head_sha=%s&per_page=20"
                       % (REPO, WORKFLOW, sha))["workflow_runs"]
        for r in runs:
            if tag in r.get("display_title", ""):
                return r["id"]
    raise Refused("GitHub shows no run 5 minutes after the start: look at the Actions tab")


def wait(run_id: int, sha: str, minutes: int = 150) -> None:
    for i in range(minutes):
        r = gh_json("repos/%s/actions/runs/%d" % (REPO, run_id))
        if r["head_sha"] != sha:
            raise Refused("run %d built %s, not %s" % (run_id, r["head_sha"][:9], sha[:9]))
        if r["event"] != "workflow_dispatch" or r["path"].split("@")[0] != ".github/workflows/" + WORKFLOW:
            raise Refused("run %d is not a run of %s started by hand" % (run_id, WORKFLOW))
        if r["status"] == "completed":
            if r["conclusion"] != "success":
                raise Refused("run %d ended %s: %s" % (run_id, r["conclusion"], r["html_url"]))
            return
        if i % 5 == 0:
            print("  waiting for %s (%d min)" % (r["html_url"], i), file=sys.stderr, flush=True)
        time.sleep(60)
    raise Refused("run %d is not done after %d min" % (run_id, minutes))


def fetch(a) -> None:
    if not os.path.exists(PRIVATE_KEY):
        raise Refused("no %s: run `release_github.py setup` on this Mac first" % PRIVATE_KEY)
    numbers = {"ios": a.ios_build, "android": a.android_code}
    if a.run:
        run_id, platforms = a.run, [p for p in a.platforms.split(",") if p]
    else:
        platforms = [p for p, n in numbers.items() if n]
        if not platforms:
            raise Refused("nothing to build: no build number given")
        run_id = dispatch(a.sha, a.branch, a.ios_build, a.android_code)
    print("run=%d" % run_id, flush=True)
    wait(run_id, a.sha)
    for platform in platforms:
        src = os.path.join(a.dir, "download", platform)
        safe_rmtree(src, a.dir)  # an earlier try's download
        run(["gh", "run", "download", str(run_id), "--repo", REPO, "--name", NAMES[platform], "--dir", src],
            timeout=1800)
        m = unpack(PRIVATE_KEY, src, os.path.join(a.dir, "github", platform), a.sha)
        number = m["ios_build" if platform == "ios" else "android_code"]
        if not number:
            raise Refused("run %d was a trial without a %s number" % (run_id, platform))
        if not a.run and number != numbers[platform]:
            raise Refused("run %d built number %s, not %s" % (run_id, number, numbers[platform]))
        print("%s=%s" % ("ios_build" if platform == "ios" else "android_code", number))
        print("%s_file=%s" % (platform, m["path"]), flush=True)


def signature_names(aab: str) -> list:
    with zipfile.ZipFile(aab) as z:
        return [n for n in z.namelist()
                if n.startswith("META-INF/") and n.count("/") == 1
                and (n == "META-INF/MANIFEST.MF" or n.upper().endswith((".SF", ".RSA", ".EC", ".DSA")))]


def fingerprint(args: list) -> str:
    """The first certificate's SHA-256 in keytool's output."""
    out = run(args, env=dict(os.environ, LC_ALL="C"))
    for line in out.splitlines():
        if line.strip().startswith("SHA256:"):
            return line.split("SHA256:", 1)[1].strip()
    raise Refused("keytool shows no certificate")


def tool(name: str) -> str:
    home = os.environ.get("JAVA_HOME")
    return os.path.join(home, "bin", name) if home else name


def sign_aab(aab: str, keystore: str, alias: str) -> None:
    old = signature_names(aab)
    if old:  # zip -d copies the other entries as they are, without packing them again
        run(["zip", "-q", "-d", aab, *old])
    run([tool("jarsigner"), "-keystore", keystore, "-storepass:env", "AW_KEYSTORE_PASSWORD",
         "-sigalg", "SHA256withRSA", "-digestalg", "SHA-256", aab, alias])
    run([tool("jarsigner"), "-verify", aab])
    ours = fingerprint([tool("keytool"), "-J-Duser.language=en", "-list", "-v", "-keystore", keystore,
                        "-storepass:env", "AW_KEYSTORE_PASSWORD", "-alias", alias])
    got = fingerprint([tool("keytool"), "-J-Duser.language=en", "-printcert", "-jarfile", aab])
    if ours != got or len(signature_names(aab)) != 3:
        raise Refused("%s is not signed by the key alone" % aab)


def setup(stats_key: str) -> None:
    with open(stats_key, encoding="utf-8") as f:
        token = f.read()
    json.loads(token)
    public = make_keys(PRIVATE_KEY)
    # Through stdin, never an argument: a process list shows arguments.
    run(["gh", "secret", "set", "STATS_KEY_JSON", "--repo", REPO], input=token, timeout=120)
    run(["gh", "variable", "set", "RELEASE_PUBLIC_KEY", "--repo", REPO], input=public, timeout=120)
    print("set up: private key %s; GitHub has the public key and the statistics token" % PRIVATE_KEY)


def selftest() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        p = lambda *n: os.path.join(tmp, *n)
        public = make_keys(p("mac.pem"))
        assert os.stat(p("mac.pem")).st_mode & 0o077 == 0
        with open(p("pub.pem"), "w") as f:
            f.write(public)
        with open(p("app.bin"), "wb") as f:
            f.write(os.urandom(300000))
        pack(p("pub.pem"), p("bundle"), "abc", "24", "", p("app.bin"))
        m = unpack(p("mac.pem"), p("bundle"), p("out"), "abc")
        assert digest(m["path"]) == digest(p("app.bin")) and m["ios_build"] == "24"

        def refused(fn) -> bool:
            try:
                fn()
            except Refused:
                return True
            return False
        assert refused(lambda: unpack(p("mac.pem"), p("bundle"), p("out2"), "def")), "another commit"
        make_keys(p("other.pem"))
        assert refused(lambda: unpack(p("other.pem"), p("bundle"), p("out3"), "abc")), "another key"
        with open(p("bundle", "payload.enc"), "r+b") as f:
            f.seek(100)
            byte = f.read(1)
            f.seek(100)
            f.write(bytes([byte[0] ^ 1]))
        assert refused(lambda: unpack(p("mac.pem"), p("bundle"), p("out4"), "abc")), "a changed payload"

        if shutil.which(tool("jarsigner")) and shutil.which("zip"):
            os.environ["AW_KEYSTORE_PASSWORD"] = "selftest-only"
            for ks in ("test.jks", "upload.jks"):
                run([tool("keytool"), "-genkeypair", "-keystore", p(ks), "-alias", "upload",
                     "-storepass:env", "AW_KEYSTORE_PASSWORD", "-keyalg", "RSA", "-keysize", "2048",
                     "-validity", "2", "-dname", "CN=" + ks])
            with zipfile.ZipFile(p("app.aab"), "w") as z:
                z.writestr("base/manifest/AndroidManifest.xml", "x" * 1000)
                z.writestr("base/root/META-INF/services/keep", "kept")
            sign_aab(p("app.aab"), p("test.jks"), "upload")
            sign_aab(p("app.aab"), p("upload.jks"), "upload")
            with zipfile.ZipFile(p("app.aab")) as z:
                assert z.read("base/root/META-INF/services/keep") == b"kept"
        else:
            print("release_github: no jarsigner here, the signing was not tried")
    print("release_github: OK")


def main(argv: list) -> int:
    if argv == ["--selftest"]:
        selftest()
        return 0
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    s = sub.add_parser("setup")
    s.add_argument("--stats-key", required=True)
    k = sub.add_parser("pack")
    for name in ("--public-key", "--out", "--sha"):
        k.add_argument(name, required=True)
    f = sub.add_parser("fetch")
    for name in ("--sha", "--branch", "--dir"):
        f.add_argument(name, required=True)
    f.add_argument("--run", type=int)
    f.add_argument("--platforms", default="ios,android")
    for p in (k, f):
        p.add_argument("--ios-build", default="")
        p.add_argument("--android-code", default="")
    k.add_argument("file")
    j = sub.add_parser("sign-aab")
    j.add_argument("aab")
    j.add_argument("--keystore", required=True)
    j.add_argument("--alias", default="upload")
    a = ap.parse_args(argv)
    try:
        if a.command == "setup":
            setup(a.stats_key)
        elif a.command == "pack":
            pack(a.public_key, a.out, a.sha, a.ios_build, a.android_code, a.file)
        elif a.command == "fetch":
            fetch(a)
        else:
            sign_aab(a.aab, a.keystore, a.alias)
    except (Refused, OSError, subprocess.TimeoutExpired) as why:
        print("release_github: %s" % why, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
