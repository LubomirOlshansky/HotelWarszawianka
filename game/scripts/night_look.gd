class_name NightLook
extends RefCounted
## The night's numbers in one table (night system audit 2026-11-30, PR 2; docs/architecture/night.md).
## Constants and static helpers only, no node: the night clock's phases (time_of_day.gd reads them
## as NIGHT_PHASES and writes the shader globals from them), the street lamps' colours (map_builder.gd's
## head and halo glows alias them; night.gdshaderinc writes the pools' as shader text, which
## check_night_sync.gd holds equal to this table). A number the night needs in more than one place
## is written here once; a shader that needs it reads a global, never a copy.

## Indices into PHASES.
const DUSK := 0
const EVENING := 1
const LATE := 2
const DEAD := 3
const DAWN := 4
## The phases' names, in PHASES order: what `--night-phase=NAME` (dev_flags.gd) and the sheet tools
## (tools/closeups.sh's rows) pass, so a script names a phase and never copies its numbers (night
## audit PR 4).
const NAMES := ["dusk", "evening", "late", "dead", "dawn"]

## The night clock's phases (plan section 1): homes, work on a weekday, shops, work at the weekend.
## Dusk (sunset to +40 min, homes still rising), Evening (to 22:00), Late (to 01:00), Dead of
## night (to 05:00), Dawn (to sunrise; held until noon, when the lights are off anyway).
## The night balance (F, 2026-11-30, Fable plan and critique in the project's night-research/balance):
## Late and Dead hold a floor of about a fifth of the Evening, not a tenth, so the dead of night
## (8 real minutes at 30x) still reads as a sleeping city, not an unlit model: about four times
## real Warsaw at 03:00, on purpose. Values sit midway between the panes' rank steps (1/32,
## facade_kit.gd pack_pane), so lights_on a hair under 1 never drops a whole rank; 0.0625 lights
## the offices' cleaners' floor (rank 0.047) and about one floor in thirty on the tower skins.
## The Evening row is also the base of `hours` (the shader global `night_hours`) and the
## project.godot default of `night_share`.
const PHASES := [
	Vector4(0.35, 0.60, 0.9, 0.10),
	Vector4(0.55, 0.30, 0.8, 0.08),
	Vector4(0.28, 0.125, 0.5, 0.0625),
	Vector4(0.125, 0.0625, 0.3, 0.0625),
	Vector4(0.20, 0.09, 0.35, 0.0625),
]

## "Is it night", the two thresholds time_of_day.gd's predicates use (night audit PR 3; scripts ask
## `tod.lit()` and `tod.is_night()`, never `lights_on` against a number). LIT: the city's lights are
## on at all (lights_on above it: night-only nodes, signs, light bars; the `lights_switched` signal).
const LIT := 0.001
## NIGHT: on the Live and game clock, night for the game's rules (night races, the rides' night pay,
## the ladder's final) once lights_on is above it; the fixed Night look is night whatever its value.
const NIGHT := 0.5

## Street lamps, linear colours. The streets' warm-white LED (about 3000 K as it reads at night;
## night plan C2, 2026-11-29: Warsaw replaced its sodium lamps): night.gdshaderinc STREET_WARM, the
## light the lamps throw on walls, trees and people (lamp_light).
const STREET_WARM := Vector3(1.0, 0.52, 0.16)
## A street pool's colour on the ground, a little warmer than the lamp's own (night.gdshaderinc
## STREET_WARM_POOL: dimmed under the cap, a pale colour washes out on pale paving).
const STREET_WARM_POOL := Vector3(1.0, 0.55, 0.18)
## The neutral white LED of the parks, footpaths and Krakowskie Przedmieście (night.gdshaderinc LED).
const LED := Vector3(0.62, 0.74, 1.0)
## The lamp heads' glow and halo (map_builder.gd WARM_GLOW, LED_GLOW; linear, alpha = halo
## brightness), baked per instance into the prebuilt city: a change rebuilds the prebuilt sectors.
const WARM_GLOW := Color(1.0, 0.76, 0.5, 0.6)
const LED_GLOW := Color(0.72, 0.82, 1.0, 0.5)


## The PHASES index of the phase called `name` (NAMES, any case), -1 for no such phase.
static func phase_index(name: String) -> int:
	return NAMES.find(name.strip_edges().to_lower())


## `share` (a night_share: homes, work, shops, spare) over the Evening per class, spare 0: 1 in the
## Evening, so a window rule `rank < k * hours.? * lights_on` written for the always-Evening city
## keeps its look at 19:00-22:00 and empties by the hour. The `night_hours` global (building.gdshader
## HOUR_SHARE); the work column divides the weekend's value by the weekday Evening, as before.
static func hours(share: Vector4) -> Vector4:
	var ev: Vector4 = PHASES[EVENING]
	return Vector4(share.x / ev.x, share.y / ev.y, share.z / ev.z, 0.0)
