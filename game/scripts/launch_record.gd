extends RefCounted
## Shared by the game scenes of one process (New Game reloads main.gd). No scene references.
## A file of its own, not a class inside the script that uses it: script memory, tools/check_load_memory.gd.

var ordinal := 0
var run := 0
var stretch := 0
var stage := -1
var controlled := false
var input_pending := false
var foreground_ms := 0
var first_move_ms := -1
var moving_s := 0
