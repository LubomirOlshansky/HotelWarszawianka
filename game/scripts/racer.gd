extends RefCounted
## One car in the race.
## A file of its own, not a class inside race_session.gd: script memory, tools/check_load_memory.gd.

const Pace := preload("res://scripts/race_pace.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceSignals := preload("res://scripts/race_signals.gd")

## Its traffic Driver.
var d
## Its name, for the log and its shortcut dice (hash(name), as RaceCuts.links wants it).
var name := ""
## The racer stats it was added with (ladder.gd's keys), before easing; and the profile its
## shortcuts come from (rivals.gd's rung's own, also on Janusz's gentle day; the bench's the
## rival's rung's, also in the final).
var profile := {}
var cuts_of := {}
## The stats as armed (`profile` eased by `ease`): what its plans and its lights read.
var stats := {}
var ease := 0.0
## [speed_factor, accel_factor] (Ladder.pace), the car's top speed (m/s) and its dice's seed.
var pace := Vector2.ONE
var top := 30.0
var dice := 0
## Whether it knows shortcuts at all (opts "cuts") and drives by a plan (opts "plan").
var knows_cuts := true
var planned := true
## The street it will set off from (opts "from"; -1: its Driver's): its plan is searched
## towards that one before the start, also while it has no Driver yet (step 6b part 1b: Darek
## and Lena get theirs at the road, and their whole search fell on the start's frame).
var from_e := -1
## Its shortcuts (RaceCuts.links: [table, links into nodes]).
var table := {}
var cut_in := {}
## Cut directions refused on any leg of this race.
var no_cut: Dictionary[Vector2i, bool] = {}
var cut_key: Array = []
var safe_dists: Array[PackedFloat32Array] = []
var refresh_leg := -1
var refresh_tables := false
var refresh_key: Variant
## Per leg: the distances to the leg's junction (PackedFloat32Array) and the plan
## (RacePlanner.Plan), each made on demand and kept (null: not yet); and the metres of course
## left after each leg (`prepare`).
var dists: Array = []
var plans: Array = []
## This racer's observations outlive any single plan or leg.
var road_memory: RacePlanner.RoadMemory
var distance_search: Variant
var cut_distance_search: RacePlanner.MovementDistances
var private_legs: Dictionary[int, bool] = {}
var after := PackedFloat32Array()
## The leg it drives now, its effort and its lights.
var leg := 0
## The next leg `_plan_ahead` has searched as far as its start.
var ahead := -1
var effort := Pace.new()
var sig := RaceSignals.State.new()
## Metres of course left (5 Hz, `rank`), started, and once home: when and its place.
var left := INF
var started := false
var home := false
var home_t := 0.0
var place := 0
