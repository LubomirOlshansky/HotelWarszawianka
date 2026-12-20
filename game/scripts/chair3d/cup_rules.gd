extends RefCounted
## Independent compatibility revisions. Cup field 2 uses the reference controller until B4/B5.

const REFERENCE := "reference"
const V2 := "v2"
const FIELD_REVISIONS := {REFERENCE: 1, V2: 2}
const LEVELS := ["intern", "specialist", "director"]
const DEFAULT_LEVEL := "specialist"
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
