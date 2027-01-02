#!/usr/bin/env python3
"""A new player's first minutes, played in the real game with touches only (verify step opening-play).

  python3 -I tools/opening_play.py --pick=story     the clean drive, both finishes, a boar retry and free driving
  python3 -I tools/opening_play.py --pick=boars     the first boar result and its handoff to Kebabulo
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
  5. the clean-drive meter goes from underway to 300 m, Kebabulo's story pays, and the boars' result
     counts each round once. AGAIN starts a fresh clock, and OK returns the car to the player;
  6. the player is never left with nothing to do for IDLE_S s, never stands still for STALL_S s of driving
     (a new goal or a tap does not reset that, only metres do), and the game prints no error.
With --pick=story the films play to their end; with --pick=boars they are tapped away, so both ways out of a
film are walked. Exit 0 with "opening-play: OK ...". On failure, print "opening-play: FAIL ..." and exit
with the game's status (128 + signal for a crash) or 1. OPENING_GODOT_LOG retains the engine log on failure.
"""
import contextlib
import copy
import functools
import io
import json
import math
import os
import pathlib
import re
import shutil
import signal
import sys
import tempfile
import time
from unittest import mock

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import playtest  # noqa: E402

# Seconds of play from one stage to the next. Wide on purpose: they say "stuck", not "slow".
# The story has room for two lost turns: this driver runs into the queue at a light, is pushed out of its lane and goes
# round the block (about 110 s each on Rondo Czterdziestolatka). A car that stays put is STALL_S's to catch.
LIMITS = {"title": 90.0, "drive": 420.0, "paid": 60.0, "picked": 90.0, "story": 900.0,
          "to_boars": 40.0, "boars": 40.0, "retry": 15.0, "to_story": 150.0,
          "boar_round": 100.0, "retry_round": 100.0, "free_drive": 30.0}
IDLE_S = 30.0
STALL_S = 45.0
STALL_M = 10.0
MOVES_MAX = 400
MOVED_M = 20.0
TURNED_DEG = 20.0
DARE_M = 300
FREE_M = 20.0
AFTER_M = 60.0  # minimum driving after the opening choice
STRAIGHT_M = 1200.0  # and no farther than this without one bend
ANYWHERE = (633.0, 300.0)  # the middle of the screen: the title and a film take a tap there
HUD_ROW = 80.0
PAID = 1  # Wallet.FIRST_WIN_PAID
QUESTS = {"story": ("story_go", "tajny klient"), "boars": ("boars_go", "boar_rush")}
STORY, BOARS = QUESTS["story"][1], QUESTS["boars"][1]
BOAR_SECONDS = json.loads((ROOT / "game/data/boar_rush.json").read_text(encoding="utf-8"))["seconds"]


class Stop(Exception):
    """The run ends here: the player's trouble in words."""


@functools.cache
def dialogue() -> dict:
    return json.loads((ROOT / "game/data/dialogue.json").read_text(encoding="utf-8"))


def words(key: str, group: str = "delivery_choice") -> list[str]:
    """A visible line in both languages, from the game's own text."""
    rows = dialogue()[group]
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


def touch(at: tuple | list = ANYWHERE, seconds: float = 0.0) -> dict:
    if seconds:
        return {"do": "hold", "x": at[0], "y": at[1], "s": seconds}
    return {"do": "tap", "x": at[0], "y": at[1]}


def screen_number(answer: dict, texts: list[str], slot: str) -> int | None:
    patterns = [re.escape(text.casefold()).replace(re.escape(slot), r"(\d+)") for text in texts]
    for item in answer["screen"]:
        if item["off"] or item["button"]:
            continue
        for pattern in patterns:
            if match := re.fullmatch(pattern, item["text"].strip().casefold()):
                return int(match[1])
    return None


def screen_label(answer: dict, texts: list[str]) -> dict | None:
    said = {text.casefold() for text in texts}  # a card's head is drawn in capitals
    return next((item for item in answer["screen"] if not item["off"] and not item["button"]
                 and item["text"].split(" / ")[0].casefold() in said), None)


def panel_label(answer: dict, texts: list[str]) -> dict | None:
    """A painted panel's label. Its box can reach far below the screen while its words are on it (the
    counter's wrapped labels), so only the box's top has to be in sight."""
    return next((item for item in answer["screen"] if not item["button"] and item["text"].split(" / ")[0] in texts
                 and (not item["off"] or item.get("rect", (0, -1))[1] >= 0)), None)


def panel_at(item: dict) -> list:
    """The middle of the words' top lines: the box's centre can be off the screen."""
    if not item.get("rect"):
        return item["at"]
    x, y, w, h = item["rect"]
    return [x + w // 2, y + min(h, 60) // 2]


class Player:
    """What the new player has reached so far, and the next thing to press."""

    def __init__(self, pick: str) -> None:
        self.pick = pick
        self.stage = "title"
        self.since = 0.0
        self.last_t = 0.0
        self.idle = 0.0
        self.goal = False
        self.flying = False
        self.invite_seen = False
        self.stall = 0.0
        self.drove = False  # the last move was a drive
        self.anchor: tuple[float, float] | None = None
        self.at: tuple[float, float] | None = None
        self.metres = 0.0
        self.behind = 0  # looks at the road from behind the car, the view in the player's own hands
        self.dare_started = False
        self.dare_won = False
        self.round_ticked = False
        self.free_from: float | None = None
        self.headings: list[float] = []
        self.bend = 0.0  # the widest turn of the first delivery
        self.quest_from: float | None = None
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
        self.goal = bool(g.get("goal_source"))
        self.flying = bool(g.get("flying"))
        passed, self.last_t = t - self.last_t, t
        if a["errors"]:
            raise Stop("the game printed an error: " + a["errors"][0])
        if g.get("feedback_open"):
            raise Stop("the feedback form opened during the route")
        if t - self.since > LIMITS[self.stage]:
            raise Stop(f"{LIMITS[self.stage]:.0f} s after '{self.stage}' the next step had not come"
                       f" (at {g['x']:.0f}, {g['z']:.0f} after {self.metres:.0f} m, {g.get('left_m', 0.0):.0f} m to go)")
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
            self.bend = self.turned()
            self.zl = g["zl"]
            self.reach("paid", t)
        if self.quest_from is not None and self.metres - self.quest_from > STRAIGHT_M:
            self.require_turn()
        move = self.choice(a, g, t) or self.quest(a, driving, t, moved)
        if move is None:
            return None
        self.drove = move["do"] == "drive" or move.get("what") == ["gas"]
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
        return touch(go[self.pick]["at"])

    def check_settlement(self, g: dict) -> None:
        paid = g["kebabs_paid"] - self.kebabs_before
        if paid > 1:
            raise Stop(f"the first delivery was paid twice or more ({paid} kebab payments)")
        if paid != 1:
            raise Stop("the first delivery ended without a kebab payment")

    def require_turn(self) -> None:
        bend = max(self.bend, self.turned())
        if bend < TURNED_DEG:
            raise Stop(f"{self.metres:.0f} m driven and the car turned only {bend:.0f}°")

    def quest(self, a: dict, driving: bool, t: float, moved: float) -> dict | None:
        """Follow the chosen quest and its handoff through the real controls."""
        g = a["game"]
        if self.stage == "picked":
            expected = QUESTS[self.pick][1]
            if g["activity"] and g["activity"] != expected:
                raise Stop(f"the {self.pick} was picked and '{g['activity']}' is on")
            if g["activity"] == expected and driving:
                self.quest_from = self.metres
                self.headings.clear()  # a film can put the car down facing another way
                self.reach("story" if self.pick == "story" else "boars", t)
        if self.stage == "story":
            return self.story(a, driving, t)
        if self.stage == "to_boars":
            if g["activity"] != BOARS:
                return {"do": "wait", "s": 1.0}
            self.reach("boars", t)
        if self.stage in ("boars", "retry", "boar_round", "retry_round"):
            return self.boars(a, driving, t)
        if self.stage == "to_story":
            if driving and g["activity"] == STORY and g.get("goal_source") and not g["card"]:
                if self.free_from is None:
                    self.free_from = self.metres
                    self.bend = max(self.bend, self.turned())
                    self.headings.clear()
                free = self.metres - self.free_from >= FREE_M and moved > 0.0
                if free and self.metres - self.quest_from > AFTER_M and max(self.bend, self.turned()) >= TURNED_DEG:
                    self.marks["kebabulo_handoff"] = t
                    return None
                return self.go_on(a, driving)
            self.free_from = None
            invite = [head.split("\n")[0] for head in words("tajny_head", "invites")]
            if screen_label(a, invite) and (go := button(a, words("tajny_go", "invites"))):
                if not self.invite_seen:  # a new card takes no press in its first moment
                    self.invite_seen = True
                    return {"do": "wait", "s": 1.5}
                self.invite_seen = False
                return touch(go["at"])
            if "kebabulo" in g["card"].casefold() and (go := button(a, words("btn_answer", "tajny_klient"))):
                return touch(go["at"])
            if g["activity"] == STORY and (go := button(a, words("btn_in", "tajny_klient"))):
                return touch(go["at"])
            # Another friend's invitation (Mirek's garage after the boars) is put off, as a player would.
            if go := button(a, words("invite_later", "garage")):
                return touch(go["at"])
            return {"do": "wait", "s": 1.0}
        if self.stage == "free_drive":
            if driving and len(g["answers"]) > 1:  # the next friend may ring at once: not now, this player wants to drive
                return {"do": "tap", "what": g["answers"][-1].split(" / ")[0]}
            if driving and not g["activity"] and not g["card"] and not g.get("horn") and g["camera_owner"] == "player":
                if self.free_from is None:
                    self.free_from = self.metres
                if self.metres - self.free_from >= FREE_M:
                    self.marks["free"] = t
                    return None
                return {"do": "hold", "what": ["gas"], "s": 3.0}
            self.free_from = None
            return {"do": "wait", "s": 1.0}
        return self.go_on(a, driving)

    def story(self, a: dict, driving: bool, t: float) -> dict:
        g = a["game"]
        if g["activity"] != STORY:
            raise Stop(f"the story stopped before its result ('{g['activity']}' is on)")
        clean = screen_number(a, words("dare_count", "tajny_klient"), "{m}")
        if clean is not None and clean < DARE_M and not self.dare_started:
            self.dare_started = True
            self.marks["dare"] = t
        if clean == DARE_M and self.dare_started and not self.dare_won:
            self.dare_won = True
            self.marks["dare_won"] = t
        if g.get("scene") == "KebabStand":
            if not self.dare_won:
                raise Stop("reached Kemal without seeing the dare run up to 300 m")
            return self.counter(a)
        if g.get("scene") == "PalmTasting":
            item = screen_label(a, words("skip", "palm_tasting2"))
            return touch(item["at"], 0.8) if item else touch()
        if g.get("scene") == "KemalWindow":
            return touch()
        if go := button(a, words("boars_next")):
            if not self.dare_won or g.get("tajny_paid") != 1:
                raise Stop("the boar handoff came without the completed dare and one story payment")
            if self.metres - self.quest_from <= AFTER_M:
                raise Stop(f"the player drove no more than {AFTER_M:.0f} m before the boar handoff")
            self.require_turn()
            self.reach("to_boars", t)
            return touch(go["at"])
        if g.get("tajny_paid"):
            return {"do": "wait", "s": 1.0}  # let the handoff button appear and settle before pressing it
        if g.get("flying"):
            return {"do": "wait", "s": 4.0}  # Kebabulo's guided flight lands itself
        move = self.go_on(a, driving)
        if move["do"] == "drive" and not self.dare_won:
            move.update(kmh=28.0, s=4.0)  # easier to drive clean, and sample before the 300 m meter fades
        return move

    def counter(self, a: dict) -> dict:
        """The counter's gold actions are painted as panels with labels, touched at their centres."""
        for key in ("dish_0", "sauce_0", "who_0", "btn_pour", "btn_leave"):
            if item := panel_label(a, words(key, "kebab_stand")):
                return touch(panel_at(item), 1.4 if key == "btn_pour" else 0.0)
        return {"do": "wait", "s": 1.0}

    def boars(self, a: dict, driving: bool, t: float) -> dict:
        g = a["game"]
        retrying = self.stage in ("retry", "retry_round")
        if g["activity"] != BOARS:
            raise Stop(f"the boar round stopped before its result ('{g['activity']}' is on)")
        again = button(a, words("again", "boar_rush"))
        ok = button(a, ["OK"])
        clock = g.get("boar_clock")
        runs = g.get("boar_runs", 0)
        if self.stage in ("boars", "retry"):
            if driving and g.get("horn") and not g["card"]:
                if clock != BOAR_SECONDS or runs != int(retrying):
                    raise Stop("the boar round opened without a fresh clock and record")
                self.round_ticked = False
                self.reach("retry_round" if retrying else "boar_round", t)
                return {"do": "tap", "what": "nitro"}  # the horn uses the nitro disc
            return self.go_on(a, driving)
        if again and ok:
            count = screen_number(a, [word for key in ("count_one", "count_few", "count_more")
                                      for word in words(key, "boar_rush")], "%d")
            if not count or not self.round_ticked or runs != 1 + int(retrying):
                raise Stop("the boar result lacks the catch, countdown or one recorded round")
            self.marks["retry_result" if retrying else "boar_result"] = t
            if not retrying and self.pick == "story":
                self.reach("retry", t)
                return touch(again["at"])
            self.reach("free_drive" if self.pick == "story" else "to_story", t)
            return touch(ok["at"])
        if clock is not None and 0 < clock < BOAR_SECONDS:
            self.round_ticked = True
        elif not self.round_ticked and clock == BOAR_SECONDS and t - self.since > 4.0:
            raise Stop("the horn did not start the boar clock")
        # The nearby first boar hears the horn from the start. Let it jump in and play to the gong.
        # Staying by the trailer keeps this route short and below the optional zoo flight.
        return {"do": "wait", "s": 4.0 if not self.round_ticked else 12.0}

    def go_on(self, a: dict, driving: bool) -> dict:
        g = a["game"]
        if g["answers"]:
            return {"do": "tap", "what": g["answers"][0].split(" / ")[0]}
        if (g["card"] or not driving) and (on := ways_on(a)):
            return touch(on[0]["at"])
        if driving and g.get("goal_source"):
            return {"do": "drive", "s": 5.0}
        if g["title"] or not driving and (self.pick == "boars" or self.stage == "boars"):
            return touch()
        return {"do": "wait", "s": 1.0}

    def waited(self, move: dict, passed: float) -> dict:
        """Time with nothing to press and nowhere to drive. A film that plays is allowed until IDLE_S."""
        # Between the boars and Kebabulo the game holds his call back for a while; with an arrow up the
        # player is not idle, and 'to_story' has its own limit.
        waiting = move["do"] == "wait" or move.get("x") == ANYWHERE[0]
        # Nor is a player idle on Kebabulo's flight, which flies itself.
        busy = self.flying or self.stage == "to_story" and self.goal
        self.idle = self.idle + passed if waiting and not busy else 0.0
        if self.idle > IDLE_S and self.stage not in ("title", "boar_round", "retry_round"):
            raise Stop(f"nothing to press and nowhere to drive for {IDLE_S:.0f} s at '{self.stage}'")
        return move


def play(pick: str) -> int:
    started = time.monotonic()
    run = playtest.RUNS / f"opening-{pick}"
    player = Player(pick)
    moves = 0
    quiet = io.StringIO()
    why = ""
    process = None
    game_failure = None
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
        if isinstance(stop, playtest.GameFailure):
            game_failure = stop
        lines = quiet.getvalue().strip().splitlines()
        why = lines[-1] if lines else f"playtest exited with status {stop.code}"
    finally:
        if process is not None:
            shutdown = io.StringIO()
            try:
                with contextlib.redirect_stdout(shutdown):
                    playtest.quit_run(run, process)
            except SystemExit as stop:
                if isinstance(stop, playtest.GameFailure):
                    game_failure = stop
                lines = shutdown.getvalue().strip().splitlines()
                why = why or ("shutdown: " + lines[-1] if lines else "shutdown: the game did not acknowledge quit")
    late = playtest.errors(run)
    if not why and late:
        why = "the game printed an error while closing: " + late[0]
    if why:
        print(f"opening-play: FAIL {pick}: {why}")
        if (process is not None or game_failure is not None) and (target := os.getenv("OPENING_GODOT_LOG")):
            try:
                shutil.copyfile(run / "godot.log", target)
            except OSError as error:
                print(f"opening-play: could not retain engine log: {error}", file=sys.stderr)
        with contextlib.suppress(SystemExit):
            playtest.report(run)
        status = (game_failure.status if game_failure is not None else None) or 1
        return 128 - status if status < 0 else status
    marks = ", ".join(f"{k} {v:.0f} s" for k, v in player.marks.items())
    print(f"opening-play: OK {pick} ({time.monotonic() - started:.0f} s wall, {moves} moves, {player.metres:.0f} m; {marks})")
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
    """Replies at the route's decisions, without starting the city."""
    both = ("story_go", "boars_go")
    tag = QUESTS[pick][1]
    run = [_answer(0, title=True, pedals=False), _answer(5), _answer(15, x=60.0, heading_deg=0.0),
           _answer(25, x=80.0, z=60.0, heading_deg=90.0),
           _answer(35, x=80.0, z=120.0, heading_deg=90.0, zl=50, first_win=PAID),
           _answer(40, both, x=80.0, z=120.0, zl=50, first_win=PAID, pedals=False, paused=True),
           _answer(41, both, x=80.0, z=120.0, zl=50, first_win=PAID, pedals=False, paused=True),
           _answer(42, x=80.0, z=120.0, zl=50, first_win=PAID, activity=tag, pedals=pick == "story")]

    def shown(t: float, label: str, **game: object) -> dict:
        a = _answer(t, **game)
        a["screen"].append({"text": label, "at": [100, 100], "button": False, "off": False})
        return a

    t = 52.0
    if pick == "story":
        run += [shown(t, "clean 35 m", activity=STORY, x=80.0, z=200.0),
                shown(t + 30, "clean 300 m", activity=STORY, x=80.0, z=465.0),
                shown(t + 40, "THICK PITA / 24 zł", activity=STORY, scene="KebabStand", pedals=False),
                shown(t + 41, "GARLIC", activity=STORY, scene="KebabStand", pedals=False),
                shown(t + 42, "FOR ME", activity=STORY, scene="KebabStand", pedals=False),
                shown(t + 48, "HOLD", activity=STORY, scene="KebabStand", pedals=False),
                shown(t + 51, "LEAVE", activity=STORY, scene="KebabStand", pedals=False),
                _answer(t + 85, ("boars_next",), activity=STORY, tajny_paid=1, pedals=False, card="NEXT")]
        t += 86
    for previous in range(2 if pick == "story" else 1):
        run += [_answer(t, activity=BOARS, horn=True, boar_clock=BOAR_SECONDS, boar_runs=previous),
                _answer(t + 5, activity=BOARS, horn=True, boar_clock=BOAR_SECONDS - 4, boar_runs=previous),
                shown(t + BOAR_SECONDS + 2, "1 BOAR", activity=BOARS, card="BOARS TO THE ZOO",
                      pedals=False, boar_runs=previous + 1)]
        for text, x in ((words("again", "boar_rush")[1], 200), ("OK", 300)):
            run[-1]["screen"].append({"text": text, "at": [x, 100], "button": True, "off": False})
        t += BOAR_SECONDS + 3
    if pick == "story":
        run += [_answer(t, goal_source=""), _answer(t + 3, x=21.0, goal_source="")]
    else:
        invite = shown(t, "GO UNDERCOVER / FOR A KEBAB", card="invite", pedals=False)
        invite["screen"].append({"text": "I'M IN!", "at": [200, 100], "button": True, "off": False})
        run += [invite, _answer(t + 1, activity=STORY), _answer(t + 6, activity=STORY, z=40.0),
                _answer(t + 11, activity=STORY, x=40.0, z=40.0, heading_deg=90.0)]
    return run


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
        run = _good(pick)
        if (got := _verdict(pick, run)) != "OK":
            bad.append(f"a good run ({pick}): {got}")
    run = _good("story")
    player = Player("story")
    moves = [player.read(a) for a in run]
    results = [i for i, a in enumerate(run) if a["game"]["card"] == "BOARS TO THE ZOO"]
    if ([moves[i] for i in results] != [touch([200, 100]), touch([300, 100])]
            or moves[-2] != {"do": "hold", "what": ["gas"], "s": 3.0}):
        bad.append("the result must tap AGAIN, then OK on the next result and drive without an arrow")
    late_faults = [("no dare progress", 8, "screen", [], "without seeing the dare"),
                   ("no dare finish", 9, "screen", [], "without seeing the dare"),
                   ("no story payout", 15, "tajny_paid", 0, "one story payment"),
                   ("stale retry timer", results[0] + 1, "boar_clock", BOAR_SECONDS - 4, "fresh clock"),
                   ("retry counted twice", results[1], "boar_runs", 3, "one recorded round"),
                   ("feedback opens", 10, "feedback_open", True, "feedback form opened"),
                   ("free drive standing still", -1, "x", 0.0, "not finished")]
    for name, i, key, value, want in late_faults:
        run = _good("story")
        (run[i] if key == "screen" else run[i]["game"])[key] = value
        if want not in (got := _verdict("story", run)):
            bad.append(f"{name}: {got}")
    run = _good("story")
    for i, a in enumerate(run[8:11], 1):
        a["game"].update(x=80.0, z=120.0 + 15.0 * i)
    if "drove no more than 60 m" not in (got := _verdict("story", run)):
        bad.append(f"story without driving after the choice: {got}")
    run = _good("story")[:results[0] + 1]
    for item in run[-1]["screen"]:
        item["off"] = True
    if (got := _verdict("story", run)) != "not finished":
        bad.append(f"result offscreen: {got}")
    # Each fault alone in a good run must be named: (what it is, answer, what changes, words of the verdict).
    faults = [("the Classic view", 2, {"camera": "classic", "camera_set": "classic"}, "view from behind"),
              ("no physics", 2, {"physics": False}, "no physics"),
              ("the old collisions", 2, {"collide": "v1"}, "player's rules"),
              ("hard fences", 2, {"soft": False}, "player's rules"),
              ("no pay", 4, {"zl": 0}, "without its pay"),
              ("a skipped delivery", 4, {"first_win": 2}, "without its pay"),
              ("paid twice", 5, {"zl": 100}, "paid twice"),
              ("another job takes the slot", 7, {"activity": "taxi"}, "is on"),
              ("the quest ends at once", 8, {"activity": ""}, "stopped before its result")]
    for name, i, change, say in faults:
        run = _good("story")
        run[i]["game"].update(change)
        if say not in (got := _verdict("story", run)):
            bad.append(f"{name}: {got}")
    run = _good("story")
    run[5]["screen"].pop()
    if "without its button" not in (got := _verdict("story", run)):
        bad.append(f"one button of two: {got}")
    # The counter's wrapped labels: a box that runs off the screen is pressed at its top.
    tall = _answer(1)
    tall["screen"] = [{"text": words("dish_0", "kebab_stand")[1] + " / 24 zł", "at": [704, 746], "button": False,
                       "off": True, "rect": [636, 500, 135, 492]}]
    if (got := Player("story").counter(tall)) != touch([703, 530]):
        bad.append(f"a tall counter label: {got}")
    caller = Player("story")
    caller.stage = "free_drive"
    ring = _answer(1, activity="", card="Bartek", answers=["ANSWER", "NOT NOW"])
    if (got := caller.quest(ring, True, 1.0, 0.0)) != {"do": "tap", "what": "NOT NOW"}:
        bad.append(f"a call in the free drive: {got}")
    run = _good("boars")
    run[-1]["game"]["x"] = run[-2]["game"]["x"]
    if (got := _verdict("boars", run)) != "not finished":
        bad.append(f"boars standing still: {got}")
    run[-1]["game"]["x"] += FREE_M / 2.0
    if (got := _verdict("boars", run)) != "not finished":
        bad.append(f"boars driving less than {FREE_M:g} m after the goal: {got}")
    # Mirek's invitation between the boars and Kebabulo is put off.
    mirek = _answer(1, card="MIREK|")
    mirek["screen"] = [{"text": words("invite_later", "garage")[1], "at": [500, 400], "button": True, "off": False}]
    waiting = Player("boars")
    waiting.stage = "to_story"
    if (got := waiting.quest(mirek, True, 1.0, 0.0)) != touch([500, 400]):
        bad.append(f"another friend's card: {got}")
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
    # A film changes the heading by 90°, then only a turn while driving can satisfy the check.
    for pick in QUESTS:
        straight = _good(pick)
        for i, a in enumerate(straight):
            a["game"]["heading_deg"] = 0.0 if i < 7 else 90.0
        bend = copy.deepcopy(straight)
        bend[9 if pick == "story" else -1]["game"]["heading_deg"] = 150.0
        if (got := _verdict(pick, bend)) != "OK":
            bad.append(f"a bend only after the first delivery ({pick}): {got}")
        if pick == "boars":
            straight += [_answer(straight[-1]["t"] + 5 * (i + 1), activity=STORY, heading_deg=90.0,
                                 x=40.0 + 80.0 * (i + 1), z=40.0) for i in range(16)]
        if "turned only 0°" not in (got := _verdict(pick, straight)):
            bad.append(f"a car that never turns ({pick}): {got}")
    run = [dict(a, game=dict(a["game"], camera="classic", camera_owner="mission")) for a in _good("story")]
    if "view from behind in only" not in (got := _verdict("story", run)):
        bad.append(f"a scene's camera all the way: {got}")
    run = _good("story")
    run[2:2] = [_answer(6, goal_source=""), _answer(7, goal_source=""), _answer(8)]
    for a in run[5:]:
        a["game"].update(camera="classic", camera_owner="mission")
    if "view from behind in only" not in (got := _verdict("story", run)):
        bad.append(f"Behind only while stationary: {got}")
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
        crash = "Program crashed\nDumping the backtrace\nfixture frame\nEND OF GDSCRIPT\n"
        verification = fixture / "verification"
        verification.mkdir()
        for status, reply, expected in ((0, {"ended": "bye"}, 0), (7, {"ended": "bye"}, 7),
                                        (0, {"ended": "looked"}, 1), (0, SystemExit(2), 1),
                                        (None, SystemExit(2), 1),
                                        (-signal.SIGABRT, {"ended": "bye"}, 128 + signal.SIGABRT),
                                        (139, SystemExit(2), 139)):
            runs = fixture / f"exit-{status}-{type(reply).__name__}-{expected}"
            route = runs / "opening-story"
            route.mkdir(parents=True)
            (route / "moves.jsonl").write_text('{"answer": {}}')
            (route / "godot.log").write_text(crash)
            engine_log = verification / f"{runs.name}.log"
            process = mock.Mock()
            process.pid = 123
            process.wait.return_value = -signal.SIGTERM if status is None else status
            process.poll.return_value = status
            with (mock.patch.dict(os.environ, {"OPENING_GODOT_LOG": str(engine_log)}),
                  mock.patch.object(playtest.os, "killpg"),
                  mock.patch.object(playtest, "RUNS", runs),
                  mock.patch.object(playtest, "start", return_value=process),
                  mock.patch.object(playtest, "move", return_value=reply,
                                    side_effect=reply if isinstance(reply, SystemExit) else None),
                  mock.patch.object(playtest, "report"), mock.patch.object(Player, "read", return_value=None),
                  contextlib.redirect_stdout(io.StringIO())):
                result = play("story")
            if result != expected:
                bad.append(f"shutdown exit {status}: expected verdict {expected}, got {result}")
            if expected and (not engine_log.is_file() or engine_log.read_text() != crash):
                bad.append(f"shutdown exit {status}: engine log missing from verification logs")
            if not expected and engine_log.exists():
                bad.append("successful shutdown published an engine failure log")
        checkout = fixture / "startup"
        index = checkout / "game/map/index.res"
        index.parent.mkdir(parents=True)
        index.touch()
        engine_log = verification / "startup.log"

        def crash_at_launch(*args, stdout, **kwargs):
            stdout.write(crash)
            process = mock.Mock(pid=123)
            process.poll.return_value = -signal.SIGABRT
            return process

        with (mock.patch.dict(os.environ, {"GODOT": "godot", "DISPLAY": ":test", "OPENING_GODOT_LOG": str(engine_log)}),
              mock.patch.object(playtest, "ROOT", checkout), mock.patch.object(playtest, "RUNS", checkout / "runs"),
              mock.patch.object(playtest.subprocess, "Popen", side_effect=crash_at_launch),
              mock.patch.object(playtest, "wait_for", side_effect=SystemExit(2)),
              mock.patch.object(playtest, "report"), contextlib.redirect_stdout(io.StringIO())):
            result = play("boars")
        if result != 128 + signal.SIGABRT or not engine_log.is_file() or engine_log.read_text() != crash:
            bad.append("startup crash: engine status or verification log was lost")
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
