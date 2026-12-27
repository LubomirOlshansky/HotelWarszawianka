extends Node
## One finger, one press (Godot 4.8). A finger held still for half a second sends a second press of the same
## finger from 4.8 on, with `long_press` set and no release between, on Android and iOS alike; 4.7 sent it only
## with a project setting we never had on. Every pedal, stick, tap and pinch in the game takes a press for a new
## finger: the steering thumb would join a pinch as well and the view would zoom or turn under it. Nothing here
## uses `long_press` (the holds on the map and the radio time themselves), so the second press stops here.
## hud.gd puts one under the root (`install`); it keeps itself the root's last child, because the engine hands
## input to the last node first.

const NAME := "TouchGate"


## Puts the gate under the root at the next frame's start, once for the whole session (a new game reloads the
## scene, not the root). Not with a deferred call: those also run inside a threaded load's wait, where the root
## may be busy freeing a child and refuses the gate.
static func install(tree: SceneTree) -> void:
	var join := _join.bind(tree)
	if not tree.process_frame.is_connected(join):
		tree.process_frame.connect(join, CONNECT_ONE_SHOT)


static func _join(tree: SceneTree) -> void:
	if tree.root.has_node(NAME):
		return
	var gate: Node = load("res://scripts/touch_gate.gd").new()
	gate.name = NAME
	tree.root.add_child(gate)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # also under the pause: the menus take fingers then
	get_parent().child_order_changed.connect(set_process.bind(true))


## Runs only in the frame after the root's children changed: back to the last place.
func _process(_dt: float) -> void:
	set_process(false)
	if get_index() != get_parent().get_child_count() - 1:
		get_parent().move_child(self, -1)
		set_process(false)  # its own move is a change too


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.long_press:
		get_viewport().set_input_as_handled()
