extends Node
## One finger, one press (Godot 4.8). A finger held still for half a second sends a second press of the same
## finger from 4.8 on, with `long_press` set and no release between, on Android and iOS alike; 4.7 sent it only
## with a project setting we never had on. Every pedal, stick, tap and pinch in the game takes a press for a new
## finger: the steering thumb would join a pinch as well and the view would zoom or turn under it. Nothing here
## uses `long_press` (the holds on the map and the radio time themselves), so the second press stops here.
## hud.gd puts one under the root (`install`); it keeps itself the root's last child, because the engine hands
## input to the last node first.

const NAME := "TouchGate"


## Puts the gate under the root, once for the whole session (a new game reloads the scene, not the root).
static func install(tree: SceneTree) -> void:
	if tree.root.has_node(NAME) or tree.root.has_meta(NAME):
		return
	tree.root.set_meta(NAME, true)  # the node joins at the frame's end: a second HUD must not add another
	var gate: Node = load("res://scripts/touch_gate.gd").new()
	gate.name = NAME
	tree.root.add_child.call_deferred(gate)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # also under the pause: the menus take fingers then
	get_parent().child_order_changed.connect(_stay_last)
	_stay_last.call_deferred()


func _stay_last() -> void:
	if is_inside_tree() and get_index() != get_parent().get_child_count() - 1:
		_move.call_deferred()


func _move() -> void:
	if is_inside_tree():
		get_parent().move_child(self, -1)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.long_press:
		get_viewport().set_input_as_handled()
