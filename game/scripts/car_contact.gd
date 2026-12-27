extends RefCounted
## Best measured point on one collider in the current physics step.
## A file of its own, not a class inside the script that uses it: script memory, tools/check_load_memory.gd.

var id := 0
var collider: Object
var velocity := Vector3.ZERO
var closing := 0.0
var own := 0.0
var normal := Vector3.ZERO
var position := Vector3.ZERO
