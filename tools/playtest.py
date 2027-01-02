#!/usr/bin/env python3
"""Play the real game one move at a time (skill play-test): the testing agent's hands and eyes.

  python3 -I tools/playtest.py start [--run=NAME] [--full-city] [-- GAME FLAGS]
  python3 -I tools/playtest.py look
  python3 -I tools/playtest.py wait 10 [--until="TEXT"]
  python3 -I tools/playtest.py tap "GO"              a button or words on the screen, a control (gas,
  python3 -I tools/playtest.py tap 640 300            brake, climb ...), or a point
  python3 -I tools/playtest.py hold gas left 1.5     thumbs held on controls for 1.5 s
  python3 -I tools/playtest.py hold gas hand 0.4     (hand: the handbrake in the drift stadium)
  python3 -I tools/playtest.py hold 640 300 1.2      one finger held on a point
  python3 -I tools/playtest.py drive 30 [--to=X,Z] [--kmh=36]   by road to the arrow (or X,Z)
  python3 -I tools/playtest.py fly 30 [--to=X,Z]     the helicopter to the arrow (or X,Z)
  python3 -I tools/playtest.py report                every move, stop and engine error of the run
  python3 -I tools/playtest.py quit

Every move takes --shot (a screenshot after it; its path is printed) and --run=NAME (default "run";
runs with different names play side by side). The game stands still between moves.
Drive and hold take --frames=N (2 to 12 consecutive screenshots at the end of one move).

A run starts as a new player: no save is read or written (--nosave), and the settings that --nosave
would hold back at the checks' baselines are put to the player's defaults (PLAYER_FLAGS). Game flags
after `--` start it somewhere else (--ride=2, --race=3, --at=X,Z ...): name them in the report, a
flag start skips what comes before it.

The run lives in build/playtest/NAME/: godot.log, moves.jsonl (each move and its answer), shots.
Works with no display through xvfb-run (Linux). The prebuilt city must be there (tools/setup_map.sh);
--full-city builds it at the start instead (minutes). Exit 0 when the move was played, 1 when it
could not be, 2 when the game is not running.
"""
import contextlib
import json
import os
import pathlib
import re
import shutil
import signal
import subprocess
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from safe_rm import safe_rmtree  # noqa: E402  every folder clear goes through it (CLAUDE.md)

RUNS = ROOT / "build" / "playtest"
SIZE = "1266x585"  # an iPhone's shape in points x 1.5, the size the HUD checks use
# What a player has by default and --nosave alone does not: settings.gd DEFAULT_COLLIDE and
# DEFAULT_SOFT. Low quality and no governor only change how fast a frame is drawn here.
PLAYER_FLAGS = ["--collide=mid2", "--soft", "--quality=low", "--governor=off"]
START_LIMIT = 900
MOVE_LIMIT = 900
QUIT_LIMIT = 20
MAX_MOTION_FRAMES = 12
ERROR = re.compile(r"^(SCRIPT ERROR|ERROR|USER ERROR|USER SCRIPT ERROR|Parse Error)")
# The engine's own lines in a container with no sound card or GPU: not the game's.
NOISE = re.compile(r"alsa|PulseAudio|audio driver|V-Sync|vkCreate|Vulkan|libdecor|udev", re.I)


def fail(text: str, code: int = 1) -> None:
    print("playtest: " + text)
    sys.exit(code)


class GameFailure(SystemExit):
    """A playtest error with a game process status observed before cleanup."""

    def __init__(self, stop: SystemExit, status: int | None) -> None:
        super().__init__(stop.code)
        self.status = status


def running(run: pathlib.Path) -> int:
    """The run's process id while it is alive, else 0."""
    try:
        pid = int((run / "pid").read_text())
        stat = pathlib.Path(f"/proc/{pid}/stat")
        if stat.exists() and stat.read_text().rsplit(")", 1)[1].split()[0] == "Z":
            return 0
        os.kill(pid, 0)
        return pid
    except (OSError, ValueError):
        return 0


def errors(run: pathlib.Path) -> list[str]:
    """The engine errors in the log, each with the line that says where."""
    out = []
    lines = (run / "godot.log").read_text(errors="replace").splitlines() if (run / "godot.log").exists() else []
    for i, line in enumerate(lines):
        if ERROR.match(line):
            at = lines[i + 1].strip() if i + 1 < len(lines) and lines[i + 1].strip().startswith("at:") else ""
            if not NOISE.search(line + at):
                out.append(f"{line} {at}".strip())
    return out


def start(run: pathlib.Path, options: dict, game_flags: list[str]) -> subprocess.Popen:
    if run.is_symlink() or run.parent.resolve() != RUNS.resolve() or not RUNS.resolve().is_relative_to(ROOT):
        fail("the playtest run folder must be inside this checkout")
    if running(run):
        fail(f"'{run.name}' is already running (quit it, or give --run=NAME)")
    if "--reset-save" in game_flags:
        fail("--reset-save wipes a real save: a run is a new player already")
    prebuilt = "--full-city" not in options
    if prebuilt and not (ROOT / "game/map/index.res").exists():
        fail("no prebuilt city: run tools/setup_map.sh once (or --full-city)")
    godot = os.environ.get("GODOT") or shutil.which("godot")
    if not godot:
        fail("godot is not on the PATH (or set GODOT)")
    if run.exists():
        safe_rmtree(run, RUNS)
    run.mkdir(parents=True)
    run = run.resolve()
    # Godot treats a folder with this file as not part of a project.
    (RUNS / ".gdignore").touch()
    command = [godot, "--path", str(ROOT / "game"), "--resolution", SIZE, "--fixed-fps", "60", "--quit-after", "216000",
               "--script", "res://tools/play_as_player.gd", "--", "--nosave", *PLAYER_FLAGS,
               *(["--prebuilt"] if prebuilt else []), *game_flags, f"--play-dir={run}"]
    if sys.platform.startswith("linux") and not os.environ.get("DISPLAY"):
        if not shutil.which("xvfb-run"):
            fail("no display and no xvfb-run (apt-get install xvfb mesa-vulkan-drivers)")
        command = ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24", *command]
    # Godot takes its data root from XDG on Linux and Library/Application Support on macOS.
    child_env = os.environ.copy()
    data_dir = run / "userdata"
    data_dir.mkdir()
    child_env["HOME" if sys.platform == "darwin" else "XDG_DATA_HOME"] = str(data_dir)
    with open(run / "godot.log", "w") as log:
        process = subprocess.Popen(command, stdout=log, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
                                   start_new_session=True, env=child_env)
    try:
        (run / "pid").write_text(str(process.pid))
        (run / "flags").write_text(" ".join(game_flags))
        (run / "next").write_text("1")
        show(run, {"do": "start"}, wait_for(run, 0, START_LIMIT))
    except BaseException as stop:
        status = process.poll()
        stop_process(process)
        if isinstance(stop, SystemExit):
            raise GameFailure(stop, status) from stop
        raise
    return process


def wait_for(run: pathlib.Path, n: int, limit: float) -> dict:
    path = run / f"reply-{n}.json"
    end = time.monotonic() + limit
    while not path.exists():
        if not running(run):
            for line in errors(run)[-5:]:
                print("  " + line)
            fail(f"the game ended by itself; see {run / 'godot.log'}", 2)
        if time.monotonic() > end:
            fail(f"no answer in {int(limit)} s (still running; see {run / 'godot.log'})", 2)
        time.sleep(0.05)
    return json.loads(path.read_text())


def move(run: pathlib.Path, command: dict, *, limit: float = MOVE_LIMIT) -> dict:
    if not running(run):
        fail(f"'{run.name}' is not running: start it first", 2)
    n = int((run / "next").read_text())
    part = run / f"cmd-{n}.part"
    part.write_text(json.dumps(command))
    part.rename(run / f"cmd-{n}.json")
    (run / "next").write_text(str(n + 1))
    answer = wait_for(run, n, limit)
    show(run, command, answer)
    return answer


def stop_process(process: subprocess.Popen) -> None:
    """Clean up an owned process group after a failed start or quit."""
    if process.poll() is not None:
        return
    with contextlib.suppress(ProcessLookupError):
        os.killpg(process.pid, signal.SIGTERM)
    try:
        process.wait(timeout=5)
    except subprocess.TimeoutExpired:
        with contextlib.suppress(ProcessLookupError):
            os.killpg(process.pid, signal.SIGKILL)
        process.wait()


def quit_run(run: pathlib.Path, process: subprocess.Popen | None = None) -> None:
    """Require the quit reply and verify the exit status when this caller started the game."""
    try:
        if move(run, {"do": "quit"}, limit=QUIT_LIMIT)["ended"] != "bye":
            fail("the game did not acknowledge quit", 2)
        if process is not None:
            try:
                status = process.wait(timeout=QUIT_LIMIT)
            except subprocess.TimeoutExpired:
                fail("the game did not exit after acknowledging quit", 2)
            if status != 0:
                fail(f"the game exited with status {status} after acknowledging quit", 2)
            return
    except SystemExit as stop:
        if process is not None:
            raise GameFailure(stop, process.poll()) from stop
        raise
    finally:
        if process is not None:
            stop_process(process)
    end = time.monotonic() + QUIT_LIMIT
    while running(run) and time.monotonic() < end:
        time.sleep(0.2)
    if pid := running(run):
        with contextlib.suppress(ProcessLookupError):
            os.killpg(pid, signal.SIGTERM)
        fail("the game did not exit after acknowledging quit", 2)


def show(run: pathlib.Path, command: dict, answer: dict) -> None:
    """Print the answer short, keep it whole in moves.jsonl."""
    known = len(json.loads((run / "errors").read_text())) if (run / "errors").exists() else 0
    found = errors(run)
    (run / "errors").write_text(json.dumps(found))
    answer["errors"] = found[known:]
    with open(run / "moves.jsonl", "a") as f:
        f.write(json.dumps({"move": command, "answer": answer}, ensure_ascii=False) + "\n")
    print(f"[{answer['t']:.1f} s] {answer['ended']}")
    for item in answer["news"]:
        for kind, mark in (("came", "+"), ("went", "-"), ("said", "\"")):
            if kind in item:
                extra = f"  ({item['channel']} -> {item['points_at']})" if kind == "said" else ""
                print(f"  {item['t']:7.1f} {mark} {item[kind]}{extra}")
    print("screen:")
    for item in answer["screen"]:
        print("  %s %s  @%d,%d%s" % ("[button]" if item["button"] else "        ", item["text"], *item["at"],
                                     "  OFF THE SCREEN" if item["off"] else ""))
    for stop in answer["stuck"]:
        print(f"STUCK at {stop['t']} s: --at={stop['x']},{stop['z']} --heading={-stop['heading'] % 360:.0f}"
              f" {stop['street']} ({stop['place']}, {stop['side_m']} m off the middle)")
    for line in answer["errors"][:10]:
        print("ENGINE " + line)
    if answer["game"]:
        print("game: " + json.dumps(answer["game"], ensure_ascii=False))
    if answer.get("shot"):
        print("shot: " + answer["shot"])
    for frame in answer.get("motion", []):
        if frame["shot"]:
            print(f"frame {frame['frame']}: {run / frame['shot']}")


def report(run: pathlib.Path) -> None:
    if not (run / "moves.jsonl").exists():
        fail(f"no run '{run.name}'")
    rows = [json.loads(line) for line in (run / "moves.jsonl").read_text().splitlines()]
    print(f"run {run.name}: {len(rows)} moves, {rows[-1]['answer']['t']:.0f} s of play, start flags: "
          f"{(run / 'flags').read_text() or 'none (a new player)'}")
    for row in rows:
        what = {k: v for k, v in row["move"].items() if k not in ("do", "shot")}
        answer = row["answer"]
        print(f"  {answer['t']:7.1f} s  {row['move']['do']} {json.dumps(what, ensure_ascii=False) if what else ''}"
              f" -> {answer['ended']}" + (f"  [{pathlib.Path(answer['shot']).name}]" if answer.get("shot") else ""))
        for stop in answer["stuck"]:
            print(f"             STUCK --at={stop['x']},{stop['z']} {stop['street']} ({stop['place']})")
    kinds: dict[str, int] = {}
    for line in errors(run):
        kinds[line] = kinds.get(line, 0) + 1
    print(f"engine errors: {sum(kinds.values())}")
    for line, count in sorted(kinds.items(), key=lambda kv: -kv[1])[:20]:
        print(f"  {count} x {line}")


def parse(args: list[str]) -> tuple[dict, list[str]]:
    options, words = {}, []
    for a in args:
        if a.startswith("--"):
            key, _, value = a.partition("=")
            options[key] = value
        else:
            words.append(a)
    return options, words


def number(text: str) -> float:
    try:
        return float(text)
    except ValueError:
        fail(f"'{text}' is not a number")
        raise


def main() -> int:
    args = sys.argv[1:]
    game_flags: list[str] = []
    if "--" in args:
        game_flags = args[args.index("--") + 1:]
        args = args[:args.index("--")]
    if not args or args[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    do, (options, words) = args[0], parse(args[1:])
    name = options.pop("--run", "run")
    if not re.fullmatch(r"[A-Za-z0-9_-]+", name):
        fail("--run takes letters, digits, - and _")
    run = RUNS / name
    if do == "start":
        start(run, options, game_flags)
        return 0
    if do == "report":
        report(run)
        return 0
    command: dict = {"do": do, "shot": "--shot" in options}
    if "--to" in options:
        x, _, z = options["--to"].partition(",")
        command["x"], command["z"] = number(x), number(z)
    if do in ("wait", "drive", "fly"):
        command["s"] = number(words[0]) if words else 10.0
        if "--until" in options:
            command["until"] = options["--until"]
        if "--kmh" in options:
            command["kmh"] = number(options["--kmh"])
    elif do == "tap":
        if len(words) == 2 and all(re.fullmatch(r"[0-9.]+", w) for w in words):
            command["x"], command["y"] = number(words[0]), number(words[1])
        elif words:
            command["what"] = " ".join(words)
        else:
            fail("tap what?")
    elif do == "hold":
        if len(words) < 2:
            fail("hold gas|brake|hand|left|right|climb|sink ... SECONDS, or hold X Y SECONDS")
        command["s"] = number(words[-1])
        if len(words) == 3 and all(re.fullmatch(r"[0-9.]+", w) for w in words[:2]):
            command["x"], command["y"] = number(words[0]), number(words[1])
        else:
            command["what"] = words[:-1]
    elif do not in ("look", "quit"):
        fail(f"no move '{do}' (--help)")
    if "--frames" in options:
        count = options["--frames"]
        if do not in ("drive", "hold") or not re.fullmatch(r"[0-9]{1,2}", count) or not 2 <= int(count) <= MAX_MOTION_FRAMES:
            fail(f"--frames takes 2 to {MAX_MOTION_FRAMES} with drive or hold", 2)
        command["frames"] = int(count)
        if command["s"] < command["frames"] / 60:
            fail("the move is too short for the requested frames at 60 FPS", 2)
    if do == "quit":
        quit_run(run)
        return 0
    answer = move(run, command)
    if "frames" in command:
        motion = answer.get("motion", [])
        if (len(motion) != command["frames"] or any(not frame.get("shot") for frame in motion)
                or any(b["frame"] != a["frame"] + 1 for a, b in zip(motion, motion[1:]))):
            fail(f"the move did not capture {command['frames']} consecutive frames ({answer['ended']})")
    return 1 if re.match(r"nothing on|no control|unknown move|no arrow|not in the|in the heli", answer["ended"]) else 0


if __name__ == "__main__":
    sys.exit(main())
