extends RefCounted
## Independent compatibility revisions, streams and course features shared with the Cup controllers.

const REFERENCE := "reference"
const V2 := "v2"
const FIELD_REVISIONS := {REFERENCE: 1, V2: 2}
const LEVELS := ["intern", "specialist", "director"]
const DEFAULT_LEVEL := "specialist"
const DIFFICULTY := {
	"intern": {
		"delay": [.44, .59], "free": 16.5, "variation": .20,
		"bend": 14.05, "drift_bend": 15.45, "boost": 21.4, "boost_bend": 18.4,
		"preview": .32, "lateral_error": .45, "plan_hold": .65,
		"kick": .45, "drift": .55, "release_charge": .43,
		"mistake": .17, "mistake_duration": .55, "brake_error": 3.2,
		"defence": 0.0, "reaction": .85, "nitro": 2, "double": false,
	},
	"specialist": {
		"delay": [.22, .36], "free": 17.7, "variation": .17,
		"bend": 15.0, "drift_bend": 17.25, "boost": 27.1, "boost_bend": 24.1,
		"preview": .40, "lateral_error": .24, "plan_hold": .50,
		"kick": .95, "drift": 1.10, "release_charge": .69,
		"mistake": .07, "mistake_duration": .38, "brake_error": 1.8,
		"defence": .30, "reaction": .55, "nitro": 3, "double": false,
	},
	"director": {
		"delay": [.13, .20], "free": 18.0, "variation": .12,
		"bend": 16.95, "drift_bend": 19.45, "boost": 30.25, "boost_bend": 27.9,
		"preview": .48, "lateral_error": .10, "plan_hold": .35,
		"kick": 1.25, "drift": 1.55, "release_charge": .82,
		"mistake": .025, "mistake_duration": .22, "brake_error": .8,
		"defence": .55, "reaction": .35, "nitro": 5, "double": true,
	},
}
const REVISIONS := {
	"physics_course": 1,
	"solo_rules": 1,
	"ghost_codec": 1,
	"appeal_protocol": "CB1",
	"incident_snapshot": 2,
}

const UINT32_MASK := 0xffffffff
const UINT32_SIZE := 4294967296.0
const FIRST_TRAY_STREAM := 8
const FIRST_PICKUP_WAIT_STREAM := 38
const LAST_STREAM := 45


const TRAY_S := [24, 62, 81, 108, 129, 179, 213, 265, 312, 341]
const PANEL_LEN := 2.77
const PANEL_W := 1.98
const PANEL_PAIR_W := 2.10
## AB panels: s, lane (spec §5.7). The first two are the start pair.
const PANELS := [[12.0, -1.05], [12.0, 1.05], [73.0, 1.55], [115.0, 1.05], [157.0, 3.54], [207.0, -2.36], [253.0, .18],
	[320.0, -.5], [367.0, 1.62]]
const OPENING_END := 5.0
const OPENING_PANEL := 12.0
const WOOD_START := 69.0
const WOOD_END := 122.0
const WOOD_EDGE := -2.7
const COPIER_FIRST := 145.0
const COPIER_SECOND := 151.0
const COPIER_FIRST_X := -.6
const COPIER_SECOND_X := -2.5
const RAMP_START := 154.0
const RAMP_PANEL := 157.0
const RAMP_END := 159.0
const PANTRY_S := 199.0
const PANTRY_X := .6
const BOARD_CHOICE := 210.0
const BOARD_DOOR := 226.0
const BOARD_END := 247.0
const BOARD_PERIOD := 8.0
const BOARD_PHASE := 2.0
const INSPECTION_CHOICE := 292.0
const INSPECTION_COAST := 301.0
const INSPECTION_END := 313.6


## The boardroom door opens five seconds in every eight.
static func door_open(t: float, margin := 0.0) -> bool:
	var phase := fmod(t + BOARD_PHASE, BOARD_PERIOD)
	return phase < 5.0 and phase + margin <= 5.0


static func rules_name(value: String) -> String:
	return REFERENCE if value == "standard" else value


static func capture(opts: Dictionary) -> Dictionary:
	var rules := rules_name(str(opts.get("rules", REFERENCE)))
	var revisions := REVISIONS.duplicate()
	revisions["cup_field"] = FIELD_REVISIONS[rules]
	revisions.make_read_only()
	var config := {
		"seed": int(opts.get("seed", 2008)) & UINT32_MASK,
		"id": int(opts.get("id", 0)),
		"chair": int(opts.get("chair", 0)),
		"kit": int(opts.get("kit", 0)),
		"level": str(opts.get("level", DEFAULT_LEVEL)),
		"duel": bool(opts.get("duel", false)),
		"rules": rules,
		"revisions": revisions,
	}
	config.make_read_only()
	return config


static func advance(state: int) -> int:
	return (state * 1664525 + 1013904223) & UINT32_MASK


static func stream_state(seed: int, index: int) -> int:
	var state := (seed + 2654435761 * index) & UINT32_MASK
	for i in 4:
		state = advance(state)
	return state


static func rematch_seed(seed: int) -> int:
	return 1 + posmod(seed - 1 + 104729, 1000000)
