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
  1. the title takes a tap, the pedals come, and the car moves and turns under the thumbs;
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
    """The button on the screen whose words hold one of `texts`."""
    for item in answer["screen"]:
        if item["button"] and not item["off"] and any(t.lower() in item["text"].lower() for t in texts):
            return item
    return None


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
        self.zl = 0
        self.looked = False  # the choice has been on the screen for a while: a press in its first moment picks nothing
        self.marks: dict[str, float] = {}

    def reach(self, stage: str, t: float) -> None:
        self.stage, self.since, self.idle = stage, t, 0.0
        self.marks[stage] = t

    def follow_car(self, g: dict, passed: float) -> None:
        """Metres driven under the thumbs, and the time spent driving without getting anywhere."""
        now = (g["x"], g["z"])
        if self.at is not None and self.drove:
            self.metres += math.dist(self.at, now)
            self.headings.append(g["heading_deg"])
        self.at = now
        if self.anchor is None or math.dist(self.anchor, now) > STALL_M:
            self.anchor, self.stall = now, 0.0
        elif self.drove:
            self.stall += passed
        if self.stall > STALL_S:
            raise Stop(f"{self.stall:.0f} s of driving and still at --at={now[0]},{now[1]} {g.get('street', '')}")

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
        self.behind += g["camera_owner"] == "player"

    def read(self, a: dict) -> dict | None:
        """Checks one answer and names the next move; None when the run is done."""
        g, t = a["game"], a["t"]
        passed, self.last_t = t - self.last_t, t
        if a["errors"]:
            raise Stop("the game printed an error: " + a["errors"][0])
        if t - self.since > LIMITS[self.stage]:
            raise Stop(f"{LIMITS[self.stage]:.0f} s after '{self.stage}' the next step had not come")
        self.follow_car(g, passed)
        driving = g["pedals"] and not g["paused"] and not g["title"]
        if driving:
            self.check_drive(g)
            if self.stage == "title":
                self.zl = g["zl"]
                self.reach("drive", t)
        if self.stage == "drive" and g["first_win"]:
            if g["first_win"] != PAID or g["zl"] <= self.zl:
                raise Stop(f"the first delivery ended without its pay ({self.zl} zł before, {g['zl']} zł now)")
            if self.metres < MOVED_M or self.turned() < TURNED_DEG:
                raise Stop(f"paid, but the player drove {self.metres:.0f} m and turned {self.turned():.0f}°")
            if self.behind < 3:
                raise Stop(f"paid, but the player had the view from behind in only {self.behind} looks")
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
        go = {pick: button(a, words(key)) for pick, (key, _tag) in QUESTS.items()}
        if self.stage != "paid" or not any(go.values()):
            return None
        for pick, item in go.items():
            if item is None:
                raise Stop(f"the choice is up without its button for the {pick}")
        if g["zl"] != self.zl:
            raise Stop(f"the first delivery was paid twice ({self.zl} zł, then {g['zl']} zł)")
        if not self.looked:
            self.looked = True
            return {"do": "wait", "s": 1.5}
        self.reach("picked", t)
        return {"do": "tap", "x": go[self.pick]["at"][0], "y": go[self.pick]["at"][1]}

    def quest(self, a: dict, driving: bool, t: float) -> dict | None:
        """The next move outside the choice; None when the player drives on in the picked quest."""
        g = a["game"]
        mine = g["activity"] == QUESTS[self.pick][1]
        if self.stage == "picked" and g["activity"] and not mine:
            raise Stop(f"the {self.pick} was picked and '{g['activity']}' is on")
        if self.stage == "picked" and mine and driving:
            self.reach("quest", t)
            self.quest_from = self.metres
        if self.stage == "quest":
            if not mine:
                raise Stop(f"the {self.pick} stopped by itself ('{g['activity']}' is on)")
            if self.metres - self.quest_from > AFTER_M:
                return None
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
    try:
        with contextlib.redirect_stdout(quiet):
            playtest.start(run, {}, [])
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
    except SystemExit:
        why = quiet.getvalue().strip().splitlines()[-1]
    with contextlib.suppress(SystemExit), contextlib.redirect_stdout(quiet):
        playtest.quit_run(run)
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
         "answers": [], "card": "", "goal_source": "target", "x": 0.0, "z": 0.0, "heading_deg": 0.0}
    g.update(game)
    return {"t": t, "errors": [], "stuck": [], "game": g,
            "screen": [{"text": words(k)[1], "button": True, "off": False, "at": [100, 100]} for k in screen]}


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
    # The false pass of the first draft (Astra, 2026-12-31): the car never moves, the money goes up by itself.
    run = [dict(a, game=dict(a["game"], x=0.0, z=0.0, heading_deg=0.0)) for a in _good("story")]
    if "the player drove 0 m" not in (got := _verdict("story", run)):
        bad.append(f"a standing car: {got}")
    run = [dict(a, game=dict(a["game"], camera="classic", camera_owner="mission")) for a in _good("story")]
    if "view from behind in only" not in (got := _verdict("story", run)):
        bad.append(f"a scene's camera all the way: {got}")
    # Standing against a wall while the goal changes; nothing on the screen at all.
    run = [_answer(5.0 * i, goal_source="target" if i % 2 else "main_line", x=float(i % 3)) for i in range(20)]
    if "s of driving and still" not in (got := _verdict("story", run)):
        bad.append(f"a stall under new goals: {got}")
    run = [_answer(0)] + [_answer(2.0 * i, goal_source="", pedals=False) for i in range(1, 30)]
    if "nothing to press" not in (got := _verdict("story", run)):
        bad.append(f"an empty screen: {got}")
    print("opening-play selftest: " + ("OK (2 good runs, 14 faults named)" if not bad else "FAIL " + "; ".join(bad)))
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
