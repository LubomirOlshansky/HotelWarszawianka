extends Node
## The landing's sound (F 2026-12-26): the news' last line plays once over the first launch's move down to the car, with the
## radio turned right down under it; when the move is over and the line has finished, the radio swells to its normal level.
## The line answers the news over the loading (morning_news.gd): "that small red car?" for whoever heard the item it speaks
## of, a plain good morning for whoever skipped it, and for a new game, which has no news. A tap that skips the move does not
## cut the line: it is two seconds long and the player drives while it ends. Without the file nothing plays and the radio is
## left alone.
##
## Levels: the line at LINE_DB on the Voice bus; the radio 20 dB under its normal level (about a tenth of the loudness: heard,
## not listened to) and back over 3 s: the mixer's "opening" row (sfx.gd DUCKS).

const Sfx := preload("res://scripts/sfx.gd")
const Lang := preload("res://scripts/lang.gd")
const FILE := "res://data/morning_news.json"
const VOICE := "res://audio/news/%s_%s.ogg"
const LINE_DB := 0.0
## An item tapped away after this long (ms) still counts as heard: its first sentence was out.
const HEARD_MS := 2600

var _voice: AudioStreamPlayer
var _landed := false
var _line_over := true


## The recording for a player who `knows` the item it answers, in the language `code`.
static func line_file(knows: bool, code: String) -> String:
	var row := landing()
	return VOICE % [str(row.get("id" if knows else "alone", "")), code]


## The data file's `landing`: {after: the item it answers, id, alone, words, words_alone}.
static func landing() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return (d as Dictionary).get("landing", {}) if d is Dictionary else {}


## Whether the news' `report` (morning_news.gd) says that the item the line answers was heard.
static func heard(report: Array) -> bool:
	var id := str(landing().get("after", ""))
	return report.any(func(r: Dictionary) -> bool: return r["id"] == id and (r["how"] == "watched" or int(r["ms"]) >= HEARD_MS))


## Starts the line and the dip; `report` is what the player did with the news, empty without one.
func start(report: Array) -> void:
	_landed = false
	_line_over = true
	Sfx.duck("opening")
	var path := line_file(heard(report), Lang.code)
	if DisplayServer.get_name() == "headless" or not ResourceLoader.exists(path):
		return
	_voice = AudioStreamPlayer.new()
	_voice.stream = load(path)
	_voice.volume_db = LINE_DB
	_voice.bus = &"Voice"
	add_child(_voice)
	_voice.finished.connect(_on_line_finished, CONNECT_ONE_SHOT)
	_line_over = false
	_voice.play()


## The camera is at the car (it landed, or a tap skipped the way).
func landed() -> void:
	_landed = true
	_maybe_swell()


func _on_line_finished() -> void:
	_line_over = true
	_maybe_swell()


func _maybe_swell() -> void:
	if _landed and _line_over:
		Sfx.release("opening")


## Freed mid-line (a new game, the quit): the radio is not left turned down.
func _exit_tree() -> void:
	Sfx.release("opening")
