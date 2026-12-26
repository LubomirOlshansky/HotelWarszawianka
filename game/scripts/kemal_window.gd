extends RefCounted
## SZYBA, the Tajny klient's payoff at Kemal's window (Fable's critique 2026-11-26, section 3
## "Sticker and payoff", the default fix: a third 2D scene in the stand's grammar): the rules only,
## kemal_window_ui.gd draws them and tajny_klient.gd owns the mission (who won the race, Kebabulo's
## line, Kemal's line and the receipt's rows are handed in).
##
## The beats (one tap to play it, the rest by itself; about 9 s before the receipt, less with taps):
##   IN       the picture opens on Kemal behind the glass (IN_S);
##   READY    the round MLASK sticker in the winner's hand, his line (Kebabulo's race line); a tap
##            slaps it (the autopilot's after AUTO_S);
##   SLAP     the hand, the slap and PLASK! (SLAP_S, by itself);
##   FIVE     only when Kebabulo won: his hand slapped it, the player's hand gets the high five
##            (FIVE_S, by itself);
##   QUEUE    twenty minutes later: the queue down the avenue, a boar in it (QUEUE_S, or a tap);
##   CRY      one tear, his line (CRY_S by itself, a tap after CRY_TAP_S cuts it short);
##   SPIRE    the boar's turn: only the spire is left (SPIRE_S, or a tap after CRY_TAP_S);
##   PARAGON  the one end card, a receipt: the order, the grade, the pay and respect, the badges,
##            the leak line (held CARD_S, then a tap);
##   DONE     the owner takes it from here (CO DALEJ?).
## Holding × (SKIP_S) skips to the receipt; the sticker counts as slapped.
##
## Words: dialogue.json group "kemal_window" (one line per tag).

const WORDS_PATH := "res://data/dialogue.json"
const GROUP := "kemal_window"

enum Phase {IN, READY, SLAP, FIVE, QUEUE, CRY, SPIRE, PARAGON, DONE}

const IN_S := 0.45
const SLAP_S := 0.8
const FIVE_S := 0.75
const QUEUE_S := 2.4
const CRY_S := 2.8
const SPIRE_S := 3.0
## A tap in QUEUE, CRY and SPIRE before this does nothing (the line has to land first).
const CRY_TAP_S := 0.9
const CARD_S := 1.2
## A tap within this of a beat's start does nothing (a stray second tap must not eat a beat).
const TAP_S := 0.35
## The autopilot's (and the screenshot tool's) wait before its tap.
const AUTO_S := 1.4
const SKIP_S := 0.6

var phase := Phase.IN
## Time in the phase.
var t := 0.0
## Time since the scene opened.
var total := 0.0
var auto_play := false
var skipped := false
## How long × has been held (the view draws its bar).
var skip_t := 0.0

## Handed in by the owner: whether the player won the race (else Kebabulo's hand slaps it), the
## winner's line at READY ([pl, en]), Kemal's line at CRY, and the receipt.
var won := true
var line: Array = ["", ""]
var cry: Array = ["", ""]
## The receipt's rows: title, order ([pl, en] each), grade (the text, "9,4 / 10"), pay and respect
## (numbers), badges (an Array of [pl, en]), leak ([pl, en], or empty).
var title: Array = ["PARAGON", "THE RECEIPT"]
var order: Array = ["", ""]
var grade := ""
var pay := 0
var respect := 0
var badges: Array = []
var leak: Array = []

static var _words: Dictionary = {}


## `spec`: won, line, cry, title, order, grade, pay, respect, badges, leak.
func _init(spec: Dictionary = {}) -> void:
	won = bool(spec.get("won", won))
	line = spec.get("line", line)
	cry = spec.get("cry", cry)
	title = spec.get("title", title)
	order = spec.get("order", order)
	grade = str(spec.get("grade", grade))
	pay = int(spec.get("pay", pay))
	respect = int(spec.get("respect", respect))
	badges = spec.get("badges", [])
	leak = spec.get("leak", [])


# --- the words ------------------------------------------------------------------------------------

## The line of `tag` ([pl, en]); the tag itself when there is none.
static func say(tag: String) -> Array:
	if _words.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORDS_PATH))
		if d is Dictionary:
			for l: Variant in (d as Dictionary).get(GROUP, []):
				if l is Array and (l as Array).size() >= 3 and l[2] is Dictionary:
					_words[str((l[2] as Dictionary).get("only", ""))] = [str(l[0]), str(l[1])]
	return _words.get(tag, [tag, tag])


static func has_words(tag: String) -> bool:
	say(tag)
	return _words.has(tag)


# --- the beats ------------------------------------------------------------------------------------

func tick(dt: float, skip_held := false) -> void:
	if phase == Phase.DONE:
		return
	t += dt
	total += dt
	if skip_held and phase < Phase.PARAGON:
		skip_t += dt
		if skip_t >= SKIP_S:
			skip()
			return
	else:
		skip_t = 0.0
	match phase:
		Phase.IN:
			if t >= IN_S:
				_go(Phase.READY)
		Phase.SLAP:
			if t >= SLAP_S:
				_go(Phase.QUEUE if won else Phase.FIVE)
		Phase.FIVE:
			if t >= FIVE_S:
				_go(Phase.QUEUE)
		Phase.QUEUE:
			if t >= QUEUE_S:
				_go(Phase.CRY)
		Phase.CRY:
			if t >= CRY_S:
				_go(Phase.SPIRE)
		Phase.SPIRE:
			if t >= SPIRE_S:
				_go(Phase.PARAGON)
	if auto_play:
		if phase == Phase.READY and t >= AUTO_S:
			tap()
		elif phase == Phase.PARAGON and t >= CARD_S + 0.6:
			tap()


## A tap anywhere: the slap, on through the queue and Kemal's lines, the receipt's DALEJ. False when it did
## nothing.
func tap() -> bool:
	if t < TAP_S:
		return false
	match phase:
		Phase.READY:
			_go(Phase.SLAP)
		Phase.QUEUE, Phase.CRY, Phase.SPIRE:
			if t < CRY_TAP_S:
				return false
			_go(phase + 1 as Phase)
		Phase.PARAGON:
			if t < CARD_S:
				return false
			_go(Phase.DONE)
		_:
			return false
	return true


## Held ×: straight to the receipt.
func skip() -> void:
	if phase >= Phase.PARAGON:
		return
	skipped = true
	skip_t = 0.0
	_go(Phase.PARAGON)


func done() -> bool:
	return phase == Phase.DONE


## Whether the sticker is on the glass (from the slap on; a skip counts).
func stuck() -> bool:
	return phase >= Phase.SLAP


func result() -> Dictionary:
	return {"skipped": skipped, "t": snappedf(total, 0.1), "won": won, "stuck": stuck()}


func summary() -> String:
	return "%s %s%s" % [Phase.keys()[phase], "won" if won else "kebabulo", " skipped" if skipped else ""]


func _go(p: Phase) -> void:
	phase = p
	t = 0.0
