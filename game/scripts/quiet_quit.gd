extends Node
## A quit that leaves no sound behind (build 19's Mac gate, 2026-12-06).
##
## Godot's audio server lets go of a stopped sound in two steps: its mix thread takes the
## playback off its list, and the list frees it on the main loop's next update, or when the
## server itself goes at the very end. A playback still on the list then is never freed:
## `AudioServer::finish()` frees none (servers/audio/audio_server.cpp, 4.7.2). So whatever is
## playing at the quit, or was stopped too late for the mix thread to see it, stays alive past the
## end, and Godot prints "N ObjectDB instances were leaked at exit" and "1 resources still in use
## at exit" (each playback holds its stream, such as res://audio/sfx/crowd_murmur.wav). How many
## depends on what is sounding then and on the mix thread's timing: the gate's kebab run left 4
## or 6, its ride run 10 or 0, the cloud nightly none; a quit by the game (a shots run, sweep 2)
## had the same problem.
##
## This node sits first under the tree's root, so at the quit its `_exit_tree` runs after every
## other node's (Godot exits the children from the last to the first). Then it stops every
## AudioStreamPlayer, 2D and 3D still in the tree (the game's own `_exit_tree`s stopped theirs
## already) and waits QUIET_MS of real time, so the mix thread takes them all off its list before
## the server goes. sfx.gd installs it (the sound's owner); check_quiet_quit.gd keeps it working.

## Real milliseconds the mix thread gets at the exit (6 looping sounds in the cloud: no wait
## leaked 7 runs of 8, 30 ms 2 of 8, 100 ms none of 8; 250 ms leaves room for a slower device).
const QUIET_MS := 250
const PLAYERS := ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]

## Players found at the exit, and how many were playing (-1: not run yet), for the log.
var found := -1
var playing := 0


## Puts the one watch first under the tree's root (once per tree; deferred when the root is busy
## adding children, as it is while the game's scene is built).
static func install(tree: SceneTree) -> void:
	if tree == null or tree.root.has_node(^"QuietQuit"):
		return
	var w: Node = (load("res://scripts/quiet_quit.gd") as GDScript).new()
	w.name = "QuietQuit"
	# Still runs (its exit) whatever is paused or disabled.
	w.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(w)
	tree.root.move_child.call_deferred(w, 0)


func _exit_tree() -> void:
	var root := get_parent()
	if root == null:
		return
	var players: Array[Node] = []
	for kind: String in PLAYERS:
		players.append_array(root.find_children("*", kind, true, false))
	found = players.size()
	if found == 0:
		return
	for p in players:
		if p.get("playing"):
			playing += 1
		p.call("stop")
	OS.delay_msec(QUIET_MS)
