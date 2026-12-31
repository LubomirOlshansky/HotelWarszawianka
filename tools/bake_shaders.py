#!/usr/bin/env python3
"""Translates the launch's shaders for the phones before the export.

A phone draws nothing before a shader is translated twice: from our text to the common format (SPIR-V, the
same for every Vulkan phone) and from that to its own chip's code. Godot does both on the phone at the first
start. This does the first half here, with Godot's own shader baker, and leaves the files in
build/shader_set/PLATFORM; addons/nw_android_export puts them into the app, where the engine looks before it
translates anything itself. A shader that is missing or has changed since is translated on the phone as before.

    python3 -I tools/bake_shaders.py [--platform=Android|Linux] [--godot=PATH]

Why not simply the "shader baker" switch of the export: it doesn't run in a --headless export, opens every
scene of the city to look for materials (over ten minutes), finds few, since ours are made in code, and takes
the desktop's drawing settings for the hash of each shader, so a phone would find none. So: the game is
started once without a picture and writes a small material for each shader it has (game/tools/shader_set.gd),
and a project of our shaders and those materials alone, with the phone's settings, goes through the baker.
The editor that bakes must draw with Vulkan, as the phone does: the baker translates for the graphics system it
runs on itself, and with a Mac's own (Metal) it wrote a newer SPIR-V (1.6 for 1.4) under the same file names,
which the Nothing Phone took and then drew neither ground nor houses with (31 Dec 2026).
It opens a window for a moment (under Linux without a screen it takes xvfb-run).
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAME = ROOT / "game"
OUT = ROOT / "build" / "shader_set"
sys.path.insert(0, str(ROOT / "tools"))
from safe_rm import safe_rmtree  # noqa: E402

# Godot's own values for a phone (its settings' ".mobile" twins) that are part of a shader's hash. The editor
# bakes with the desktop's. In project.godot's spelling.
PHONE = {
    "reflections/sky_reflections/texture_array_reflections": "false",
    "reflections/sky_reflections/ggx_samples": "16",
    "shading/overrides/force_lambert_over_burley": "true",
}
# The settings a shader's text or hash is made from, the only ones the small project takes along.
SECTIONS = ("rendering", "shader_globals", "xr")
PRESET = """[preset.0]

name="shaders"
platform="Linux"
runnable=false
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path=""
script_export_mode=2

[preset.0.options]

shader_baker/enabled=true
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
binary_format/architecture="x86_64"
"""
SCENE = "[gd_scene format=3]\n\n[node name=\"Shaders\" type=\"Node\"]\n"
# The city's own shaders for one kind of phone are about this many; far fewer means that a step failed quietly.
LEAST = 30


def project_text(source: str, phone: bool) -> str:
    """The small project's settings, from the game's own."""
    parts = re.split(r"(?m)^(?=\[)", source)
    kept = [p for p in parts[1:] if p[1:p.index("]")] in SECTIONS]
    if not any(p.startswith("[rendering]") for p in kept):
        raise SystemExit("bake_shaders: project.godot has no [rendering] section")
    if phone:
        for i, part in enumerate(kept):
            if part.startswith("[rendering]"):
                for key, value in PHONE.items():
                    own = re.search(rf"(?m)^{re.escape(key)}\.mobile=(.*)$", part)
                    part = re.sub(rf"(?m)^{re.escape(key)}=.*\n", "", part)
                    part = part.rstrip("\n") + f"\n{key}={own.group(1) if own else value}\n\n"
                kept[i] = part
    head = "config_version=5\n\n[application]\n\nconfig/name=\"shaders\"\nrun/main_scene=\"res://shaders.tscn\"\n\n"
    return head + "".join(kept)


def run(cmd: list[str], log: Path, limit: int) -> str:
    env = dict(os.environ)
    with log.open("w") as out:
        try:
            code = subprocess.run(cmd, stdout=out, stderr=subprocess.STDOUT, timeout=limit, env=env).returncode
        except subprocess.TimeoutExpired:
            code = f"stopped after {limit} s"
    text = log.read_text(errors="replace")
    if code != 0:
        print(text[-2000:])
        raise SystemExit(f"bake_shaders: {' '.join(cmd[:4])} ... failed ({code}), log {log}")
    return text


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--platform", choices=("Android", "Linux"), default="Android")
    ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    args = ap.parse_args()
    window = []
    if sys.platform.startswith("linux") and not os.environ.get("DISPLAY"):
        window = ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24"]
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / args.platform
    if out.exists():
        safe_rmtree(out, OUT)
    with tempfile.TemporaryDirectory(prefix="aw-shaders.") as tmp:
        work = Path(tmp)
        shutil.copytree(GAME / "shaders", work / "shaders")
        said = run([args.godot, "--headless", "--path", str(GAME), "--audio-driver", "Dummy", "--script", "res://tools/shader_set.gd",
                    "--", "--nosave", "--title", "--prebuilt", f"--set-out={work / 'materials'}"], OUT / "materials.log", 600)
        materials = len(list((work / "materials").glob("*.tres")))
        if not re.search(r"^shader_set: \d+ materials$", said, re.M) or materials < LEAST:
            raise SystemExit(f"bake_shaders: only {materials} materials, log {OUT / 'materials.log'}")
        (work / "project.godot").write_text(project_text((GAME / "project.godot").read_text(), args.platform == "Android"))
        (work / "export_presets.cfg").write_text(PRESET)
        (work / "shaders.tscn").write_text(SCENE)
        run([args.godot, "--headless", "--path", tmp, "--import"], OUT / "import.log", 300)
        said = run([*window, args.godot, "--rendering-driver", "vulkan", "--rendering-method", "mobile", "--audio-driver", "Dummy", "--path", tmp,
                    "--export-pack", "shaders", str(work / "shaders.pck")], OUT / "bake.log", 900)
        if not re.search(r"^Vulkan .* - Forward Mobile", said, re.M):  # Godot takes another driver without a word when this one fails
            raise SystemExit(f"bake_shaders: the baker didn't run on Vulkan as a phone does, so none could use its shaders, log {OUT / 'bake.log'}")
        # The baker leaves each file it packs beside the pack too: .godot/exported/N/shader_baker/OS/vulkan.
        made = [d for d in (work / ".godot" / "exported").glob("*/shader_baker/*/vulkan") if d.is_dir()]
        if len(made) != 1:
            raise SystemExit(f"bake_shaders: the baker made no files, log {OUT / 'bake.log'}")
        part = OUT / f"{args.platform}.part"
        if part.exists():
            safe_rmtree(part, OUT)
        shutil.copytree(made[0], part, ignore=shutil.ignore_patterns("file_cache"))
        part.rename(out)
    files = list(out.rglob("*.vulkan.cache"))
    city = len([f for f in files if f.parent.parent.name == "SceneForwardMobileShaderRD"])
    if city < 2 * LEAST:  # each for the phones that calculate with half numbers and for those that don't
        raise SystemExit(f"bake_shaders: only {city} city shaders in {out}, log {OUT / 'bake.log'}")
    size = sum(f.stat().st_size for f in files) / 1048576
    print(f"bake_shaders: {len(files)} shaders for {args.platform}, {city} of them the city's, {size:.1f} MB: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
