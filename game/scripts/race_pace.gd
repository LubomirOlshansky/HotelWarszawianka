extends RefCounted
## One race's pace memory: the route's length at the start, the rival's effort now (`effort_of`,
## settled at EFFORT_RATE), and its range for the race log.
## A file of its own, not a class inside race_session.gd: script memory, tools/check_load_memory.gd.

var route_total := 0.0
var effort := 1.0
var lo := 1.0
var hi := 1.0
## The catch-up boost now (CATCH_* above) and the most it reached this race.
var boost := 1.0
var boost_hi := 1.0
