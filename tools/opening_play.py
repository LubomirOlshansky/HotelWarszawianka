#!/usr/bin/env python3
"""A new player's first minutes, played in the real game with touches only (verify step opening-play).

  python3 -I tools/opening_play.py --pick=story     Kebabulo's job is taken on the choice screen
  python3 -I tools/opening_play.py --pick=boars     the boars are taken, and every film is tapped away
  python3 -I tools/opening_play.py --selftest       the rules on made-up answers, no game

Why (2026-12-31): every other whole-game run starts with --nosave --notitle, which gives the Classic view,
the old collisions and hard fences; opening-drive moves the car by script with its physics off and closes the
choice itself. None of them could tell that a new player gets through. This one starts at the title with the
player's defaults (tools/playtest.py PLAYER_FLAGS), presses what is on the screen and drives with two thumbs.
On Linux it draws through xvfb: a headless game holds the street's events back (dev_flags.gd test_run).

What it asks, and nothing about the order, the words, the pay or the length of a scene, because those change:
  1. the title takes a tap, the pedals come, and the car moves under the thumbs; it turns under them too, in the
     first delivery or in the picked quest (the first road is straight since 2027-01-01);
  2. while driving, the car has its physics, medium collisions and breakable fences, and the view drawn is
     the player's own, from behind;
  3. the first delivery is paid, once;
  4. the choice of two quests comes with both buttons on the screen; one tap turns the picked one on, and the
     player can drive on in it;
  5. the player is never left with nothing to do for IDLE_S s, never stands still for STALL_S s of driving
     (a new goal or a tap does not reset that, only metres do), and the game prints no error.
With --pick=story the films play to their end; with --pick=boars they are tapped away, so both ways out of a
film are walked. Exit 0 with "opening-play: OK ...", else 1 with "opening-play: FAIL ...".
"""
import contextlib
import copy
import io
import json
import math
import pathlib
import sys
import tempfile
from unittest import mock

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import playtest  # noqa: E402

# Seconds of play from one stage to the next. Wide on purpose: they say "stuck", not "slow".
LIMITS = {"title": 90.0, "drive": 420.0, "paid": 60.0, "picked": 90.0, "quest": 180.0}
IDLE_S = 30.0
STALL_S = 45.0
STALL_M = 10.0
MOVES_MAX = 300
MOVED_M = 20.0
TURNED_DEG = 20.0
AFTER_M = 60.0  # how far the player drives in the picked quest
STRAIGHT_M = 1200.0  # and no farther than this without one bend
ANYWHERE = (633.0, 300.0)  # the middle of the screen: the title and a film take a tap there
HUD_ROW = 80.0
PAID = 1  # Wallet.FIRST_WIN_PAID
QUESTS = {"story": ("story_go", "tajny klient"), "boars": ("boars_go", "boar_rush")}


class Stop(Exception):
    """The run ends here: the player's trouble in words."""


def words(key: str) -> list[str]:
    """A button of the choice screen in both languages, from the game's own text."""
    rows = json.loads((ROOT / "game/data/dialogue.json").read_text(encoding="utf-8"))["delivery_choice"]
    return next(r[:2] for r in rows if r[2]["only"] == key)


def button(answer: dict, texts: list[str]) -> dict | None:
    """Find a unique, complete action label, excluding the reward beside it."""
    actions = {text.strip().casefold() for text in texts}
    matches = [item for item in answer["screen"] if item["button"] and not item["off"]
               and item["text"].partition("   ·   ")[0].strip().casefold() in actions]
    return matches[0] if len(matches) == 1 else None


def ways_on(answer: dict) -> list[dict]:
    """What a player would press to go on, the yes first (on the right, on top): buttons with words,
    not "[gear]" and not the HUD's own row along the top edge (the radio)."""
    named = [i for i in answer["screen"] if i["button"] and not i["off"] and not i["text"].startswith("[") and i["at"][1] > HUD_ROW]
    return sorted(named, key=lambda i: (-i["at"][0], i["at"][1]))


class Player:
    """What the new player has reached so far, and the next thing to press."""

    def __init__(self, pick: str) -> None:
        self.pick = pick
        self.stage = "title"
        self.since = 0.0
        self.last_t = 0.0
        self.idle = 0.0
        self.stall = 0.0
        self.drove = False  # the last move was a drive
        self.anchor: tuple[float, float] | None = None
        self.at: tuple[float, float] | None = None
        self.metres = 0.0
        self.behind = 0  # looks at the road from behind the car, the view in the player's own hands
        self.quest_from = 0.0
        self.headings: list[float] = []
        self.bend = 0.0  # the widest turn of the first delivery
        self.zl = 0
        self.kebabs_before = 0
        self.looked = False  # the choice has been on the screen for a while: a press in its first moment picks nothing
        self.marks: dict[str, float] = {}

    def reach(self, stage: str, t: float) -> None:
        self.stage, self.since, self.idle = stage, t, 0.0
        self.marks[stage] = t

    def follow_car(self, g: dict, passed: float) -> float:
        """Metres driven under the thumbs, and the time spent driving without getting anywhere."""
        now = (g["x"], g["z"])
        moved = 0.0
        if self.at is not None and self.drove:
            moved = math.dist(self.at, now)
            self.metres += moved
            self.headings.append(g["heading_deg"])
        self.at = now
        if self.anchor is None or math.dist(self.anchor, now) > STALL_M:
            self.anchor, self.stall = now, 0.0
        elif self.drove:
            self.stall += passed
        if self.stall > STALL_S:
            raise Stop(f"{self.stall:.0f} s of driving and still at --at={now[0]},{now[1]} {g.get('street', '')}")
        return moved

    def turned(self) -> float:
        first = self.headings[0] if self.headings else 0.0
        return max((abs((h - first + 180.0) % 360.0 - 180.0) for h in self.headings), default=0.0)

    def check_drive(self, g: dict) -> None:
        """The drive a player gets, not the one the other checks run."""
        if not g["physics"]:
            raise Stop("the pedals are up but the car has no physics")
        if g["collide"] in ("", "v1") or not g["soft"]:
            raise Stop(f"not the player's rules: collisions '{g['collide']}', breakable fences {g['soft']}")
        if g["camera_owner"] == "player" and (g["camera"] != "high" or g["camera_set"] != "high"):
            raise Stop(f"the view from behind is not on: drawn {g['camera']}, set {g['camera_set']}")

    def read(self, a: dict) -> dict | None:
        """Checks one answer and names the next move; None when the run is done."""
        g, t = a["game"], a["t"]
        passed, self.last_t = t - self.last_t, t
        if a["errors"]:
            raise Stop("the game printed an error: " + a["errors"][0])
        if t - self.since > LIMITS[self.stage]:
            raise Stop(f"{LIMITS[self.stage]:.0f} s after '{self.stage}' the next step had not come")
        moved = self.follow_car(g, passed)
        driving = g["pedals"] and not g["paused"] and not g["title"]
        if driving:
            self.check_drive(g)
            if g["camera_owner"] == "player" and moved > 0.0:
                self.behind += 1
            if self.stage == "title":
                self.zl = g["zl"]
                self.kebabs_before = g["kebabs_paid"]
                self.reach("drive", t)
        if self.stage == "drive" and g["first_win"]:
            if g["first_win"] != PAID or g["zl"] <= self.zl:
                raise Stop(f"the first delivery ended without its pay ({self.zl} zł before, {g['zl']} zł now)")
            self.check_settlement(g)
            if self.metres < MOVED_M:
                raise Stop(f"paid, but the player drove {self.metres:.0f} m")
            if self.behind < 3:
                raise Stop(f"paid, but the player had the view from behind in only {self.behind} moving drive replies")
            self.zl = g["zl"]
            self.reach("paid", t)
        move = self.choice(a, g, t)
        if move is None:
            move = self.quest(a, driving, t)
        if move is None:
            return None
        self.drove = move["do"] == "drive"
        return self.waited(move, passed)

    def choice(self, a: dict, g: dict, t: float) -> dict | None:
        """The screen with the two quests: both buttons there, one of them pressed."""
        if self.stage != "paid":
            return None
        go = {pick: button(a, words(key)) for pick, (key, _tag) in QUESTS.items()}
        if not any(go.values()):
            return None
        for pick, item in go.items():
            if item is None:
                raise Stop(f"the choice is up without its button for the {pick}")
        if go["story"]["at"] == go["boars"]["at"]:
            raise Stop("the two quests share one choice button")
        self.check_settlement(g)
        if g["zl"] != self.zl:
            raise Stop(f"the first delivery was paid twice ({self.zl} zł, then {g['zl']} zł)")
        if not self.looked:
            self.looked = True
            return {"do": "wait", "s": 1.5}
        self.reach("picked", t)
        return {"do": "tap", "x": go[self.pick]["at"][0], "y": go[self.pick]["at"][1]}

    def check_settlement(self, g: dict) -> None:
        paid = g["kebabs_paid"] - self.kebabs_before
        if paid > 1:
            raise Stop(f"the first delivery was paid twice or more ({paid} kebab payments)")
        if paid != 1:
            raise Stop("the first delivery ended without a kebab payment")

    def quest(self, a: dict, driving: bool, t: float) -> dict | None:
        """The next move outside the choice; None when the player drives on in the picked quest."""
        g = a["game"]
        mine = g["activity"] == QUESTS[self.pick][1]
        if self.stage == "picked" and g["activity"] and not mine:
            raise Stop(f"the {self.pick} was picked and '{g['activity']}' is on")
        if self.stage == "picked" and mine and driving:
            self.reach("quest", t)
            self.quest_from = self.metres
            self.bend = self.turned()
            self.headings.clear()  # a film may have set the car down another way round: that is no turn
        if self.stage == "quest":
            if not mine:
                raise Stop(f"the {self.pick} stopped by itself ('{g['activity']}' is on)")
            on = self.metres - self.quest_from
            if on > AFTER_M and max(self.bend, self.turned()) >= TURNED_DEG:
                return None
            if on > STRAIGHT_M:
                raise Stop(f"{self.metres:.0f} m driven and the car turned only {max(self.bend, self.turned()):.0f}°")
        if g["answers"]:
            return {"do": "tap", "what": g["answers"][0].split(" / ")[0]}
        if (g["card"] or not driving) and (on := ways_on(a)):
            return {"do": "tap", "x": on[0]["at"][0], "y": on[0]["at"][1]}
        if driving and g.get("goal_source"):
            return {"do": "drive", "s": 5.0}
        if g["title"] or (self.pick == "boars" and not driving):
            return {"do": "tap", "x": ANYWHERE[0], "y": ANYWHERE[1]}
        return {"do": "wait", "s": 1.0}

    def waited(self, move: dict, passed: float) -> dict:
        """Time with nothing to press and nowhere to drive. A film that plays is allowed until IDLE_S."""
        self.idle = self.idle + passed if move["do"] == "wait" or move.get("x") == ANYWHERE[0] else 0.0
        if self.idle > IDLE_S and self.stage != "title":
            raise Stop(f"nothing to press and nowhere to drive for {IDLE_S:.0f} s at '{self.stage}'")
        return move


def play(pick: str) -> int:
    run = playtest.RUNS / f"opening-{pick}"
    player = Player(pick)
    moves = 0
    quiet = io.StringIO()
    why = ""
    process = None
    try:
        with contextlib.redirect_stdout(quiet):
            process = playtest.start(run, {}, [])
            answer = json.loads((run / "moves.jsonl").read_text().splitlines()[-1])["answer"]
            while (move := player.read(answer)) is not None:
                moves += 1
                if moves > MOVES_MAX:
                    raise Stop(f"{MOVES_MAX} moves and still at '{player.stage}'")
                answer = playtest.move(run, move)
    except Stop as stop:
        why = str(stop)
        with contextlib.suppress(SystemExit), contextlib.redirect_stdout(quiet):
            playtest.move(run, {"do": "wait", "s": 0.1, "shot": True})
    except SystemExit as stop:
        lines = quiet.getvalue().strip().splitlines()
        why = lines[-1] if lines else f"playtest exited with status {stop.code}"
    finally:
        if process is not None:
            shutdown = io.StringIO()
            try:
                with contextlib.redirect_stdout(shutdown):
                    playtest.quit_run(run, process)
            except SystemExit:
                lines = shutdown.getvalue().strip().splitlines()
                why = why or ("shutdown: " + lines[-1] if lines else "shutdown: the game did not acknowledge quit")
    late = playtest.errors(run)
    if not why and late:
        why = "the game printed an error while closing: " + late[0]
    if why:
        print(f"opening-play: FAIL {pick}: {why}")
        with contextlib.suppress(SystemExit):
            playtest.report(run)
        return 1
    marks = ", ".join(f"{k} {v:.0f} s" for k, v in player.marks.items())
    print(f"opening-play: OK {pick} ({moves} moves, {player.metres:.0f} m; {marks})")
    return 0


# --- the rules on made-up answers ------------------------------------------------------------------

def _answer(t: float, screen: tuple = (), **game: object) -> dict:
    g = {"title": False, "paused": False, "pedals": True, "physics": True, "collide": "mid", "soft": True,
         "camera": "high", "camera_set": "high", "camera_owner": "player", "zl": 0, "first_win": 0, "activity": "",
         "kebabs_paid": int(game.get("first_win") == PAID),
         "answers": [], "card": "", "goal_source": "target", "x": 0.0, "z": 0.0, "heading_deg": 0.0}
    g.update(game)
    return {"t": t, "errors": [], "stuck": [], "game": g,
            "screen": [{"text": words(k)[1], "button": True, "off": False, "at": [100 + i * 100, 100]}
                       for i, k in enumerate(screen)]}


def _good(pick: str) -> list[dict]:
    """A run with nothing wrong: title, a drive with a bend, the pay, the choice, the quest."""
    both = ("story_go", "boars_go")
    tag = QUESTS[pick][1]
    return [_answer(0, title=True, pedals=False), _answer(5), _answer(15, x=60.0, heading_deg=0.0),
            _answer(25, x=80.0, z=60.0, heading_deg=90.0),
            _answer(35, x=80.0, z=120.0, heading_deg=90.0, zl=50, first_win=PAID),
            _answer(40, both, x=80.0, z=120.0, zl=50, first_win=PAID, pedals=False, paused=True),
            _answer(41, both, x=80.0, z=120.0, zl=50, first_win=PAID, pedals=False, paused=True),
            _answer(42, x=80.0, z=120.0, zl=50, first_win=PAID, activity=tag),
            _answer(52, x=80.0, z=200.0, zl=50, first_win=PAID, activity=tag)]


def _verdict(pick: str, answers: list[dict]) -> str:
    player = Player(pick)
    try:
        for a in answers:
            if player.read(copy.deepcopy(a)) is None:
                return "OK"
    except Stop as why:
        return str(why)
    return "not finished"


def selftest() -> int:
    bad = []
    for pick in QUESTS:
        if (got := _verdict(pick, _good(pick))) != "OK":
            bad.append(f"a good run ({pick}): {got}")
    # Each fault alone in a good run must be named: (what it is, answer, what changes, words of the verdict).
    faults = [("the Classic view", 2, {"camera": "classic", "camera_set": "classic"}, "view from behind"),
              ("no physics", 2, {"physics": False}, "no physics"),
              ("the old collisions", 2, {"collide": "v1"}, "player's rules"),
              ("hard fences", 2, {"soft": False}, "player's rules"),
              ("no pay", 4, {"zl": 0}, "without its pay"),
              ("a skipped delivery", 4, {"first_win": 2}, "without its pay"),
              ("paid twice", 5, {"zl": 100}, "paid twice"),
              ("another job takes the slot", 7, {"activity": "taxi"}, "is on"),
              ("the quest ends at once", 8, {"activity": ""}, "stopped by itself")]
    for name, i, change, say in faults:
        run = _good("story")
        run[i]["game"].update(change)
        if say not in (got := _verdict("story", run)):
            bad.append(f"{name}: {got}")
    run = _good("story")
    run[5]["screen"].pop()
    if "without its button" not in (got := _verdict("story", run)):
        bad.append(f"one button of two: {got}")
    # The boar label is a complete action, even though it is also the start of the story label.
    polish = _answer(40, ("story_go", "boars_go"), zl=50, first_win=PAID)
    for i, key in enumerate(("story_go", "boars_go")):
        polish["screen"][i].update(text=words(key)[0], at=[100 + i * 100, 100])
    polish["screen"][1]["text"] += "   ·   do 60 zł"
    polish_player = Player("boars")
    polish_player.stage, polish_player.looked, polish_player.zl = "paid", True, 50
    if polish_player.choice(polish, polish["game"], 40) != {"do": "tap", "x": 200, "y": 100}:
        bad.append("the Polish boar choice should tap the boar button")
    run = _good("story")
    for i, a in enumerate(run):
        a["game"]["kebabs_paid"] = 0 if i < 4 else 2
        if i >= 4:
            a["game"]["zl"] = 100
    if "paid twice" not in (got := _verdict("story", run)):
        bad.append(f"duplicate payment before the first paid reply: {got}")
    # The false pass of the first draft (Astra, 2026-12-31): the car never moves, the money goes up by itself.
    run = [dict(a, game=dict(a["game"], x=0.0, z=0.0, heading_deg=0.0)) for a in _good("story")]
    if "the player drove 0 m" not in (got := _verdict("story", run)):
        bad.append(f"a standing car: {got}")
    # A straight first road is fine when the quest bends, and a car that never turns is not, also after a film moved it.
    straight = [dict(a, game=dict(a["game"], x=0.0, z=i * 60.0, heading_deg=0.0 if i < 7 else 90.0))
                for i, a in enumerate(_good("story"))]
    bend = dict(straight[-1], t=60, game=dict(straight[-1]["game"], z=600.0, heading_deg=150.0))
    if (got := _verdict("story", straight + [bend])) != "OK":
        bad.append(f"a bend only in the quest: {got}")
    on = [dict(bend, t=55 + 5 * i, game=dict(bend["game"], z=500.0 + i * 80.0, heading_deg=90.0)) for i in range(20)]
    if "turned only 0°" not in (got := _verdict("story", straight + on)):
        bad.append(f"a car that never turns: {got}")
    run = [dict(a, game=dict(a["game"], camera="classic", camera_owner="mission")) for a in _good("story")]
    if "view from behind in only" not in (got := _verdict("story", run)):
        bad.append(f"a scene's camera all the way: {got}")
    run = _good("story")
    run[2:2] = [_answer(6, goal_source=""), _answer(7, goal_source=""), _answer(8)]
    for a in run[5:]:
        a["game"].update(camera="classic", camera_owner="mission")
    if "view from behind in only" not in (got := _verdict("story", run)):
        bad.append(f"Behind only while stationary: {got}")
    for status, reply, expected in ((0, {"ended": "bye"}, 0), (7, {"ended": "bye"}, 1),
                                    (0, {"ended": "looked"}, 1), (0, SystemExit(2), 1)):
        run_path = mock.MagicMock()
        (run_path / "opening-story" / "moves.jsonl").read_text.return_value = '{"answer": {}}'
        process = mock.Mock()
        process.wait.return_value = status
        process.poll.return_value = status
        with (mock.patch.object(playtest, "RUNS", run_path),
              mock.patch.object(playtest, "start", return_value=process),
              mock.patch.object(playtest, "running", return_value=0),
              mock.patch.object(playtest, "move", return_value=reply,
                                side_effect=reply if isinstance(reply, SystemExit) else None),
              mock.patch.object(playtest, "report"), mock.patch.object(playtest, "errors", return_value=[]),
              mock.patch.object(Player, "read", return_value=None),
              contextlib.redirect_stdout(io.StringIO())):
            result = play("story")
        if result != expected:
            bad.append(f"shutdown with {reply!r} and exit {status}: expected verdict {expected}, got {result}")
    motion = [{"frame": frame, "shot": f"frame-{frame}.png"} for frame in range(12, 16)]
    with (mock.patch.object(sys, "argv", ["playtest.py", "drive", "2", "--frames=4"]),
          mock.patch.object(playtest, "move", return_value={"ended": "time is up", "motion": motion}) as drive):
        if playtest.main() != 0 or drive.call_count != 1 or drive.call_args.args[1].get("frames") != 4:
            bad.append("camera capture must request all four frames in one uninterrupted drive")
        motion[-1]["frame"] += 1
        with contextlib.redirect_stdout(io.StringIO()):
            try:
                playtest.main()
            except SystemExit as stop:
                if stop.code != 1:
                    bad.append("a gap in the captured motion should fail the move")
            else:
                bad.append("a gap in the captured motion passed")
    scratch = ROOT / "build"
    scratch.mkdir(exist_ok=True)
    fixture = pathlib.Path(tempfile.mkdtemp(prefix="check-playtest-userdata-", dir=scratch))
    try:
        report = fixture / "bench_result.txt"
        report.write_text("normal benchmark\n")
        for platform, key in (("linux", "XDG_DATA_HOME"), ("darwin", "HOME")):
            run = fixture / platform

            def launch_benchmark(*args, env=None, **kwargs):
                data = pathlib.Path((env or playtest.os.environ)[key])
                assert data.is_relative_to(fixture), "fake benchmark must only write inside its fixture"
                (data / "bench_result.txt").write_text("playtest benchmark\n")
                return mock.Mock(pid=0)

            with (mock.patch.object(playtest, "RUNS", fixture),
                  mock.patch.object(sys, "platform", platform),
                  mock.patch.object(playtest.os, "environ", {key: str(fixture), "DISPLAY": ":test", "GODOT": "godot"}),
                  mock.patch.object(playtest.subprocess, "Popen", side_effect=launch_benchmark) as launch,
                  mock.patch.object(playtest, "wait_for"), mock.patch.object(playtest, "show")):
                playtest.start(run, {"--full-city": ""}, ["--bench-button"])
            data = pathlib.Path(launch.call_args.kwargs.get("env", {}).get(key, str(fixture)))
            if not data.is_relative_to(run) or report.read_text() != "normal benchmark\n":
                bad.append(f"{platform}: playtest can use the regular benchmark's data folder")
    finally:
        playtest.safe_rmtree(fixture, scratch)
    # Standing against a wall while the goal changes; nothing on the screen at all.
    run = [_answer(5.0 * i, goal_source="target" if i % 2 else "main_line", x=float(i % 3)) for i in range(20)]
    if "s of driving and still" not in (got := _verdict("story", run)):
        bad.append(f"a stall under new goals: {got}")
    run = [_answer(0)] + [_answer(2.0 * i, goal_source="", pedals=False) for i in range(1, 30)]
    if "nothing to press" not in (got := _verdict("story", run)):
        bad.append(f"an empty screen: {got}")
    print("opening-play selftest: " + ("OK" if not bad else "FAIL " + "; ".join(bad)))
    return 1 if bad else 0


def main() -> int:
    args = sys.argv[1:]
    if args == ["--selftest"]:
        return selftest()
    if len(args) == 1 and args[0] in ("--pick=story", "--pick=boars"):
        return play(args[0].split("=")[1])
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
