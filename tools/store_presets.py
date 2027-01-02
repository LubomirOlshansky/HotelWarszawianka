"""Write a store build's numbers and icons into game/export_presets.cfg of a build folder.

Usage: python3 -I tools/store_presets.py FILE [--ios-build=N] [--android-code=N] [--selftest]

The numbers and icon lines live only in a build's own copy of the file (main's never carries them):
tools/release.sh writes them on the Mac, the `release` workflow on GitHub.
Exit codes: 0 done, 1 a preset is missing, 2 usage.
"""
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ICONS = {
    "iOS": {"icons/icon_1024x1024": "app_icon_1024.png"},
    "Android": {
        "launcher_icons/main_192x192": "android_main_192.png",
        "launcher_icons/adaptive_foreground_432x432": "android_adaptive_foreground_432.png",
        "launcher_icons/adaptive_background_432x432": "android_adaptive_background_432.png",
    },
}


def set_options(text: str, preset: str, options: dict) -> str:
    """text with each key of `options` replaced (or added) in the options of preset `preset`."""
    pattern = re.compile(
        r'(name="%s"\n.*?\n\[preset\.\d+\.options\]\n)(.*?)(?=\n\[preset|\Z)' % re.escape(preset), re.S)
    found = pattern.search(text)
    if not found:
        raise KeyError(preset)
    body = found.group(2)
    for key, value in options.items():
        body = re.sub(r"^%s=.*\n?" % re.escape(key), "", body, flags=re.M)
        body = "%s=%s\n%s" % (key, value, body)
    return text[:found.start(2)] + body + text[found.end(2):]


def stamp(text: str, ios_build: str, android_code: str) -> str:
    for preset, number_key, number in (("iOS", "application/version", '"%s"' % ios_build),
                                       ("Android", "version/code", android_code)):
        if not number.strip('"'):
            continue
        options = {number_key: number}
        options.update({key: '"res://icons/%s"' % name for key, name in ICONS[preset].items()})
        text = set_options(text, preset, options)
    return text


def selftest() -> None:
    sample = ('[preset.0]\nname="iOS"\n\n[preset.0.options]\n\napplication/version="1"\nother=2\n\n'
              '[preset.1]\nname="Android"\n\n[preset.1.options]\n\nversion/code=1\n')
    out = stamp(sample, "24", "31")
    assert 'application/version="24"' in out and 'application/version="1"' not in out
    assert "version/code=31" in out and "version/code=1\n" not in out
    assert out.count("icons/icon_1024x1024") == 1 and "other=2" in out and '[preset.1]\nname="Android"' in out
    assert stamp(sample, "", "31").split("[preset.1]")[0] == sample.split("[preset.1]")[0]
    check_android_template()
    print("store_presets: OK")


def check_android_template() -> None:
    """Run the exporter's template selection with a fake engine and a partial extraction."""
    tool_dir = Path(__file__).resolve().parent
    sys.path.insert(0, str(tool_dir))
    from safe_rm import safe_rmtree

    export = (tool_dir / "export_android.sh").read_text()
    selector = export[export.index("template=(--install-android-build-template)"):
                      export.index("if (( ! apk || release_apk )); then")]
    scratch = tool_dir.parent / "build"
    scratch.mkdir(exist_ok=True)
    run = Path(tempfile.mkdtemp(prefix="check-android-template-", dir=scratch))
    try:
        game = run / "game"
        android = game / "android"
        gradle = android / "build"
        wrapper = gradle / "gradle/wrapper"
        wrapper.mkdir(parents=True)
        (run / "build/android").mkdir(parents=True)
        (android / ".build_version").write_text("4.7.2.stable\n")
        for path in ("build.gradle", "settings.gradle", "config.gradle", "gradlew",
                     "gradle/wrapper/gradle-wrapper.properties"):
            (gradle / path).write_text("fixture\n")
        (gradle / "gradlew").chmod(0o755)
        with zipfile.ZipFile(wrapper / "gradle-wrapper.jar", "w") as jar:
            jar.writestr("fixture", "wrapper")
        asset_pack = gradle / "assetPackInstallTime"
        asset_pack.mkdir()
        (asset_pack / "build.gradle").write_text("fixture\n")
        shell = "godot() { echo 4.7.2.stable.official.fixture; }\n" + selector + '\nprintf "%s" "${template[*]}"'
        result = subprocess.check_output(["bash", "-ec", shell], cwd=game, text=True)
        assert not result and gradle.is_dir(), "the complete template should be reused"
        (asset_pack / "build.gradle").unlink()
        result = subprocess.check_output(["bash", "-ec", shell], cwd=game, text=True)
        assert result.endswith("--install-android-build-template") and not gradle.exists(), (
            "a template without the AAB asset-pack build script should be moved aside and reinstalled")
    finally:
        safe_rmtree(run, scratch)


def main(argv: list) -> int:
    if argv == ["--selftest"]:
        selftest()
        return 0
    numbers = {"--ios-build": "", "--android-code": ""}
    files = []
    for arg in argv:
        key, eq, value = arg.partition("=")
        if eq and key in numbers and (value == "" or value.isdigit()):
            numbers[key] = value
        elif not arg.startswith("-"):
            files.append(arg)
        else:
            print(__doc__, file=sys.stderr)
            return 2
    if len(files) != 1:
        print(__doc__, file=sys.stderr)
        return 2
    with open(files[0], encoding="utf-8") as f:
        text = f.read()
    try:
        text = stamp(text, numbers["--ios-build"], numbers["--android-code"])
    except KeyError as missing:
        print("store_presets: no preset %s in %s" % (missing, files[0]), file=sys.stderr)
        return 1
    with open(files[0], "w", encoding="utf-8") as f:
        f.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
