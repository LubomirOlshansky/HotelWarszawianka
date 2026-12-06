extends SceneTree
## Verify step `quietquit` (build 19's Mac gate, 2026-12-06): a quit leaves no sound behind. The
## kebab and ride runs printed "4 / 10 ObjectDB instances were leaked at exit" and
## "res://audio/sfx/crowd_murmur.wav still in use" on the Mac: the audio server never frees a
## playback still on its list at the exit (quiet_quit.gd says how). Which runs leaked depended on
## timing, so the game runs alone could not hold the fix; this check makes the worst case.
##
## It plays PLAYERS looping sounds (plain, 2D and 3D players, on a game node that keeps starting
## them again, as the city's beds do) right up to the quit, with quiet_quit.gd installed the way
## sfx.gd installs it, and quits itself. Its OK line says the watch exits after every node with a sound player;
## after it the engine exits, and verify.sh's `check` fails the step on the leak WARNING and the
## "still in use" ERROR, which come after the OK line. With --no-watch (the old game) the same
## run leaks on most runs (7 of 8 in the cloud, 2026-12-06).
##
## Usage: godot --headless --path game --script res://tools/check_quiet_quit.gd [-- --no-watch]
##   prints `check_quiet_quit: OK (...)`, and no leak lines after it; exit 0/1.

const QuietQuit := preload("res://scripts/quiet_quit.gd")
const PLAYERS := 9
## Frames played before the quit.
const FRAMES := 30

var _game: Node
var _frames := 0
var _watched := true


## The game's stand-in: it keeps its sounds playing every frame (a bed that restarts).
class Game extends Node:
	var players: Array[Node] = []

	func _process(_dt: float) -> void:
		for p in players:
			if not p.get("playing"):
				p.call("play")


func _initialize() -> void:
	_watched = not "--no-watch" in OS.get_cmdline_user_args()
	_game = Game.new()
	_game.name = "Game"
	root.add_child(_game)
	var tone := _tone()
	for k in PLAYERS:
		var p: Node
		match k % 3:
			0:
				p = AudioStreamPlayer.new()
			1:
				p = AudioStreamPlayer2D.new()
			_:
				p = AudioStreamPlayer3D.new()
		p.set("stream", tone)
		_game.add_child(p)
		_game.players.append(p)  # (the game starts them on its first frame)
	if _watched:
		QuietQuit.install(self)
		QuietQuit.install(self)  # a second call adds nothing


func _process(_dt: float) -> bool:
	_frames += 1
	if _frames < FRAMES:
		return false
	var playing := 0
	for p in _game.players:
		if p.get("playing"):
			playing += 1
	if not _watched:
		print("check_quiet_quit: --no-watch, %d sounds playing at the quit (leak lines follow on most runs)" % playing)
		return true
	# The watch exits after every root child that holds a sound player (Godot exits them from the
	# last to the first), so its stop and its wait come after all of theirs.
	var watches := root.find_children("QuietQuit", "", false, false)
	var before := ""
	if watches.size() == 1:
		for k in watches[0].get_index():
			for kind: String in QuietQuit.PLAYERS:
				if not root.get_child(k).find_children("*", kind, true, false).is_empty():
					before = root.get_child(k).name
	if watches.size() != 1 or before != "" or playing != PLAYERS:
		print("check_quiet_quit: %d watches under the root, %s, %d of %d sounds playing" % [watches.size(),
				"'%s' with sound players exits after the watch" % before if before != "" else "nothing with sounds after it", playing, PLAYERS])
		quit(1)
		return false
	print("check_quiet_quit: OK (%d looping sounds playing at the quit, the watch exits after every sound's node, %d ms; no leak lines may follow)" % [
			PLAYERS, QuietQuit.QUIET_MS])
	return true


## One second of a quiet looping tone, made here (no file: nothing to import).
static func _tone() -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(22050 * 2)
	for i in 22050:
		data.encode_s16(i * 2, int(sin(i * 0.05) * 800.0))
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = 22050
	return w
