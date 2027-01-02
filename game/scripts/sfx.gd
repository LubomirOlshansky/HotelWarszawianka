extends Node3D
## The game's sound (v0.9), all from tools/make_sfx.py (original synthesis, no samples):
## the car's engine (three loops at 850, 2400 and 4500 rpm, crossfaded and pitched by a
## five-speed gearbox, with a short dip at every upshift), the tyres (rolling on dry
## asphalt, hissing on a wet road, squealing in a slide or under hard braking), the
## helicopter's rotor, collisions (thumps, a crash, a guard rail's clang), the słoiki
## run's jars, the city's day and night beds, rain, and positional one-shots: trams'
## bells, the AI cars' horns, the pigeons. Birds now and then by day; a far siren or a
## dog, rarely, at night.
##
## Buses (setup_buses, before the radio is made): Master (with a limiter), Music (the radio),
## SFX, Ambience and Voice (the announcer's and LEKTI's spoken clips). Who turns whom down is
## one table, DUCKS (the mixer, TD-5): a script asks by name, `Sfx.duck("police_talk")`, and
## gives it back with `Sfx.release("police_talk")`; nobody writes a level directly.
## One-shots have one door: `play(name)` (no place), `play_at(name, at)` (in the world) and
## `Sfx.ui(name)` (the interface), with a priority, a voice limit, takes and a pitch spread per
## sound (SHOT_RULES); a name that isn't in the tables is an error.
## Positional sounds go through a pool of AudioStreamPlayer3D (a hard cap on voices)
## heard by a listener that follows the camera's focus a few metres up, with a short
## reach so the map isn't a wall of noise. Per frame this only sets a few volumes and
## pitches. Headless runs (tests) have no audio device and play nothing.

const DIR := "res://audio/sfx/"
## Build 19's gate: every sound is stopped and let go at the quit, so none leaks at exit.
const QuietQuit := preload("res://scripts/quiet_quit.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Access := preload("res://scripts/access.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
enum HornReason { PLAYER_BLOCK, NPC_STALL, BUMP, GREEN_WAIT, WEDDING, EMERGENCY, CRAZY, SCRIPTED, BOAR_CROSSING }
const HORN_GAP := 2.5
const NPC_HORN_RANGE := 38.0
const NPC_HORN_GAP := 4.0
const NPC_HORN_WINDOW := 20.0
## The rpm each engine loop was recorded at (tools/make_sfx.py prints them).
const ENGINE_RPM := [850.0, 2397.0, 4500.0]
## Gearbox: the speed (m/s) where each gear tops out; first gear starts at rest.
const GEAR_TOP := [0.0, 6.5, 12.5, 19.0, 25.5, 40.0]
const RPM_IDLE := 850.0
const RPM_SHIFTED := 1900.0
const RPM_TOP := 4600.0
## Build 20 (F 2026-12-08, B20-16: "the engine at max rpm on long straights is grating, it never lets
## up"; the plan's reviewers: the stock car's 30 m/s top sat in GEAR_TOP's 40 m/s fifth at ~2,700
## rpm, the middle loop alone at full load for as long as the gas was held):
## - the box fits the car (`gear_tops`): fifth tops out at GEAR_FIT × the car's own top speed, so
##   every car cruises flat out at the stock car's ~2,740 rpm (its box is unchanged: 30 m/s × 4/3 is
##   the old 40) and a faster car, a stage-3 engine or the nitro doesn't run up into the high loop;
## - a steady cruise eases off (`cruise_share`): after CRUISE_AFTER s at a steady speed (the
##   smoothed acceleration under STEADY m/s² and over CRUISE_FROM m/s) the held throttle's load eases
##   to CRUISE_LOAD over CRUISE_EASE s, the engine ~3.5 dB quieter, as a real engine is at a light
##   throttle; any push back (speeding up, a shift, a lift and re-press) brings it straight back.
const GEAR_FIT := 4.0 / 3.0
const CRUISE_AFTER := 1.5
const CRUISE_EASE := 2.0
const CRUISE_LOAD := 0.3
const CRUISE_FROM := 8.0
const STEADY := 0.6
## The tyres' road roar (B20-15, F: "a hiss while driving, unpleasant"): full at TYRE_FULL m/s and
## at most TYRE_CAP of the loop's level (it went to 1.0 at 28 m/s, over the engine at a cruise) and
## TYRE_PITCH_TOP its pitch (1.25 made it a hiss); the wet roll at most TYRE_WET_CAP.
const TYRE_FULL := 28.0
const TYRE_CAP := 0.45
const TYRE_WET_CAP := 0.7
const TYRE_PITCH_TOP := 1.0
## Glass takes the edge off the outside mix. Behind brings up just the spray.
const CABIN_FADE := 0.5
const CABIN_OUTSIDE_DB := -3.5
const CABIN_CUTOFF := 4200.0
const CABIN_TYRE_PITCH := 0.88
const BEHIND_WET_DB := 1.0
const WIPER_RUB := "wiper_rub"
const WIPER_KNOCK := "wiper_knock"
## Snow (car.gd `snow`; the winter plan v2, part B, Astra 6.3): no new loop, the wet one played lower
## (SNOW_PITCH) is the tyres on snow. A soft texture whenever the car rolls (SNOW_ROLL, full by
## SNOW_ROLL_V m/s; the plan's 0.06 was under 0.2 dB of the whole mix, not heard) takes the place of the
## asphalt's roar, which loses SNOW_MUFFLE of its level, so snow is a different sound and not a louder one;
## a scrub comes as the tail steps out (SNOW_SCRUB, between SNOW_SLIP.x and .y m/s of sideways slide); both
## stay under TYRE_WET_CAP with the rain's. The slide's squeal loses SNOW_HUSH of its level (rubber doesn't
## sing on snow; the hard brake's floor stays), and wheels spinning at a launch (car.gd `spin`) rev the
## engine by up to SNOW_REV.
const SNOW_PITCH := 0.75
const SNOW_ROLL := 0.2
const SNOW_ROLL_V := 14.0
const SNOW_MUFFLE := 0.5
const SNOW_SCRUB := 0.2
const SNOW_SLIP := Vector2(1.8, 4.2)
const SNOW_HUSH := 0.35
const SNOW_REV := 0.08
## Bus levels (dB). The radio player sits at -9 dB on Music (radio.gd).
## Voice sits where the spoken clips sat when they were on SFX, so they sound as before.
## Scene (fix 4, 2026-12-10) carries a scene's own sounds while the world is held (`scene_hold`: the
## padel court's hits and crowd); it follows the effects slider and is never held or ducked.
const BUSES := {"Music": 0.0, "SFX": -3.0, "Ambience": -9.0, "Voice": -3.0, "Scene": -3.0}
## The Master bus's limiter: the loudest the sum may get (dBFS), so the engine, a crash and the
## radio together never clip. It does nothing below that.
const LIMIT_DB := -0.5
## The mixer (TD-5): every duck in the game, name -> [what it turns down, dB, seconds to fade
## down, seconds to come back] (0 s: at once). What it turns down is "radio" (the station's
## player and jingle, radio.gd) or a bus name. Ducks stack: while several hold the same target
## the deepest one counts, and releasing one never undoes another. A new duck is a new row here.
const DUCKS := {
	# The city's beds dip while a station plays, so the radio keeps priority.
	"radio_on": ["Ambience", -4.0, 0.67, 0.67],
	# The pull-over and the guard's talk (police.gd).
	"police_talk": ["radio", -6.0, 0.0, 0.0],
	# Smolna's own loops (club.gd) and the padel court's music (padel_match.gd): the radio is off.
	"club": ["radio", -60.0, 0.0, 0.0],
	"padel": ["radio", -60.0, 0.0, 0.0],
	# Mati's loudspeakers under the helicopter (speaker_lift.gd): his track instead of the radio.
	"speakers": ["radio", -60.0, 0.15, 1.5],
	# Park Fontann's evening show (park_fontann.gd): its own track plays from the screen, the radio off.
	"fountain_show": ["radio", -60.0, 0.5, 1.5],
	# The toilets' big rig (toilet_run.gd): its diesel and the people inside before the station, and the end at the concert.
	"toilets": ["radio", -7.0, 0.3, 1.0],
	"toilets_live": ["radio", -40.0, 0.8, 2.0],
	# The night tour's five seconds of silence (tour.gd "hush"): no music and hardly an engine, so the rain is heard.
	"hush": ["radio", -60.0, 0.8, 2.0],
	"hush_sfx": ["SFX", -30.0, 0.8, 1.5],
	# The host's greeting on a launch (greeting_clips.gd) and the opening line over the flyover
	# (opening_audio.gd): the radio is a quiet bed under the voice, then swells back.
	"greeting": ["radio", -16.0, 0.5, 2.5],
	"opening": ["radio", -20.0, 0.6, 3.0],
	# The 02:00 beat's host (radio.gd host_moment) and LEKTI's break-in (rave.gd).
	"host_moment": ["radio", -10.0, 0.0, 0.0],
	"rave_voice": ["radio", -10.0, 0.0, 0.0],
	# THE TAPCZAN's room (tapczan.gd): the station a quiet bed under the pub's talk, as if from its speakers.
	"pub": ["radio", -18.0, 0.6, 1.5],
	# Floor 45's office-chair race (chair_match.gd, chair-race.md 13.2 F): the pub's values, the station a
	# bed under the kicks, the crowd and the lift's ding.
	"chairs": ["radio", -18.0, 0.6, 1.5],
	# Circle Back's floor 38 (chair3d/floor.gd): its own music plays, the radio is off.
	"chairs3d": ["radio", -60.0, 0.3, 1.5],
	# Fix 4 (2026-12-10, F: the city, the engine and the radio played under Kemal's tasting): a scene
	# holds the world (`scene_hold`: a kebab stand's counter, the Palm tasting, Kemal's window, the
	# padel court) and these four fade it out together: the radio, then the engine, tyres, rotor,
	# horns and one-shots (SFX), the beds and the traffic (Ambience) and the spoken clips (Voice).
	# The scene's own sounds are on Master (Sfx.ui) or the Scene bus and keep playing.
	"scene": ["radio", -60.0, 0.6, 1.5],
	"scene_sfx": ["SFX", -60.0, 0.6, 1.5],
	"scene_amb": ["Ambience", -60.0, 0.6, 1.5],
	"scene_voice": ["Voice", -60.0, 0.6, 1.5],
}
## The DUCKS rows a scene hold takes (fix 4).
const SCENE_DUCKS := ["scene", "scene_sfx", "scene_amb", "scene_voice"]
## Loops: name, bus, level (dB) at full.
const LOOPS := {
	"engine_idle": ["SFX", -10.0], "engine_mid": ["SFX", -10.0], "engine_high": ["SFX", -10.0],
	"tyre_roll": ["SFX", -14.0], "tyre_wet": ["SFX", -11.5],
	# A recorded squeal (ElevenLabs, 2026-11-19): 4 of the 6.7 dB its peak limit cost taken back
	# (a real squeal has spikes the old steady synth tone did not).
	"tyre_squeal": ["SFX", -11.0],
	"rotor": ["SFX", -3.0],
	# The coffee run's bike (PT 2026-11-08: the car's engine kept on after the swap): the ride's
	# tyres and chain, and the hub's ratchet while coasting (tools/make_sfx.py).
	"bike_roll": ["SFX", -16.0], "bike_freewheel": ["SFX", -11.0],
	# Recorded beds (ElevenLabs, tools/add_sfx.py, audio/sfx/sources.json): 24 to 29 s loops at the
	# loudness of the synth beds they replaced; the night and the river peak early, so they sit higher here;
	# the rain file is 5.3 dB under the synth one, so -3.7 here is 2 dB lower than it was (F, 2026-11-12: a
	# little lighter than the take).
	"city_day": ["Ambience", -7.0], "city_night": ["Ambience", -12.4], "rain": ["Ambience", -3.7],
	"cabin_rain": ["SFX", -19.0],
	# v1.0 juice: one bed per kind of district (DISTRICT_BEDS), set ~13 dB under the city bed by the
	# files' RMS so they colour it and never cover it.
	"amb_river": ["Ambience", -9.6], "amb_park": ["Ambience", -14.0], "amb_square": ["Ambience", -10.0],
	"amb_yard": ["Ambience", -16.0],
	# Senatorek's lift ride (lounge.gd, tools/make_sfx.py): a hum felt more than heard.
	"lift_hum": ["SFX", -24.0],
	# THE TAPCZAN's room (tapczan.gd `pub_bed`, tools/make_sfx.py): the pub's talk and glasses, at the
	# street crowds' level by the file's RMS; the city's beds fall to PUB_OUTSIDE under it.
	"pub_room": ["Ambience", -4.0],
	# The arcade pass (boat_race.gd, tools/make_sfx.py, 2026-11-26): the Szprotka's nitro roar under
	# its motor while it burns (`boat_nitro`).
	"boat_nitro_loop": ["SFX", -12.0],
	# The portable toilets' big rig (toilet_run.gd, tools/add_sfx.py from ElevenLabs takes, 2026-12-27): its diesel in place
	# of the car's engine (DIESELS), the cabins that knock together, the feet of those that run after it.
	"truck_idle": ["SFX", -3.0], "truck_pull": ["SFX", -5.0], "toilet_rattle": ["SFX", -7.0], "toilet_feet": ["SFX", 0.0],
}
## What is driven with the lorry's diesel: car.gd's models. Its loop was recorded at DIESEL_RPM of the box's rpm, and it is
## pitched less than a car's.
const DIESELS := ["toilet_truck"]
const DIESEL_RPM := 2700.0
const DIESEL_PITCH := Vector2(0.72, 1.5)
## Inside the pub the city's beds (day, night, rain, the district's) keep this share: through the windows.
const PUB_OUTSIDE := 0.2
## v1.0 juice: the district's own bed (districts.json ids): the river at Powiśle, trees in the
## park, a square's talk in the Old Town and on the Royal Route, courtyards and trams in Praga
## and Muranów. The centre, Wola and the south keep the city bed alone.
const DISTRICT_BEDS := {
	"powisle": "amb_river", "lazienki": "amb_park", "stare_miasto": "amb_square", "trakt": "amb_square",
	"praga": "amb_yard", "muranow": "amb_yard",
}
## First scene item 7 (docs/design/first-scene.md, 2026-11-02): the start's box (main.gd FIRST_SCENE,
## Plac Defilad and Marszałkowska by the museum) has the square's talk under the city bed while the
## view is on it, though Śródmieście has no district bed of its own (a district's bed wins).
var square_box := Rect2()
const SQUARE_BED := "amb_square"
## How fast a district bed fades in and out (per second; ~3 s to settle).
const BED_RATE := 0.8
## One-shots: level (dB).
const SHOTS := {
	WIPER_RUB: -21.0, WIPER_KNOCK: -26.0,
	"daring_note": -13.0, "daring_pass": -12.0, "daring_bank": -12.0, "daring_lost": -13.0,  # the streak (daring.gd)
	"roof_piano": -9.0,  # the concert on a car's roof (roof_cargo.gd)
	"rail_knock": -13.0,  # a tyre over a tram rail (rail_feel.gd)
	"thump_soft": -8.0, "thump_hard": -6.0, "crash": -4.0, "clang": -9.0, "jar_clink": -12.0, "jar_break": -6.0,
	"tram_bell": -8.0, "horn": -16.0, "horn_double": -16.0, "pigeons": -6.0,
	"traffic_brake_short": -20.0,
	"birds_a": -13.0, "birds_b": -15.0, "siren_far": -20.0, "dog_far": -10.0,
	# The opening's morning (opening_audio.gd CUES, 2026-11-16): one church bell at first light, under
	# the host's voice (the street's bells are city_sounds.gd's, positional).
	"church_bell": -16.0,
	# Loop 3g-2 (police.md 10, tools/make_sfx.py): the police's and the guards' own sounds, each
	# set to land where its 3g-1 placeholder sat (by the files' RMS).
	"police_whoop": -26.0, "megaphone": -14.0, "whistle": -18.0, "scribble": -14.0, "stamp": -17.0, "clank": -9.0,
	# Road works (works_kit.gd, tools/make_sfx.py): one burst of the jackhammer.
	"jackhammer": -13.0,
	# Loop MW-4 (city_life.gd, tools/make_sfx.py): the barks in three sizes, the bike bell, the
	# running watch, the phone's shutter and the café's door bell.
	"bark_small": -12.0, "bark_mid": -11.0, "bark_big": -10.0,
	# The wild boars (dziki.gd, tools/make_sfx.py, 2026-12-20): the sow's grunt, a piglet's squeal.
	"boar_grunt": -9.0, "boar_squeal": -13.0, "bike_bell": -13.0, "watch_beep": -20.0,
	"phone_shutter": -17.0, "cafe_bell": -15.0,
	# Loop MW-2 (storefronts.gd): the Frogs door's croak chime, a Leżak knocked over.
	"frog_chime": -15.0, "scooter_clatter": -12.0,
	# The night-buses loop (buses.gd, tools/make_sfx.py): the player's own horn.
	"horn_player": -12.0,
	# The zoo's horn (boar_rush.gd, tools/make_sfx.py): its two-tone horn.
	"truck_horn": -9.0,
	# The portable toilets' big rig (toilet_run.gd, tools/add_sfx.py from ElevenLabs takes): its air brakes and air horn, the
	# people inside when all the cabins fly up, a cabin that lands on the boards.
	"truck_air": -7.0, "rig_horn": -9.0, "toilet_yell": -2.0, "toilet_land": -2.0,
	# v1.0 juice: the ting of a payment (money_pop.gd).
	"coin": -11.0,
	# Senatorek's arrival (lounge.gd): the revolving door and the lift's ding.
	"door_swish": -7.0, "lift_ding": -13.0,
	# G13b: the nitro lighting (car.gd nitro_started).
	"nitro_whoosh": -8.0,
	# The vintage-tram loop (old_tram.gd, tools/make_sfx.py): the old set's creak (under the bell)
	# and its own bell (set to land where tram_bell does, by the files' RMS).
	"tram_creak": -8.0, "old_tram_bell": -9.5,
	# City-life satire #1 (loud_cars.gd, tools/make_sfx.py): a loud car's rev and crackle as it
	# passes (loud on purpose: a little over the horns by the files' RMS).
	"loud_rev": -11.0,
	# The railway audit (trains.gd, tools/make_sfx.py, 2026-11-07): a train's wheels going by (on
	# a bridge, with the girders' drone), its horn out of a tunnel mouth, the platform gong.
	"train_rumble": -5.0, "train_bridge": -4.0, "train_horn": -13.0, "station_gong": -12.0,
	# The city objects plan, step 7 (soft_things.gd, main.gd _on_soft_broke, tools/make_sfx.py): the car
	# through a steel fence, a wooden one, a hedge (set near scooter_clatter by the files' RMS).
	"smash_fence_metal": -12.0, "smash_fence_wood": -11.0, "smash_hedge": -12.0,
	"smash_stone": -12.0,
	# Step 8a (soft_things.gd, main.gd _on_car_pushed, tools/make_sfx.py): a parked car shoved, the hard
	# knock pitched down (3 dB under thump_hard: a push, not a crash).
	"smash_car": -9.0,
	# THE TAPCZAN (tapczan_room.gd, pong_match.gd, tools/make_sfx.py): the tap's pour and the clink on
	# WYPIJ PIWKO, the ball's tock on the table, into a cup, round a rim (the win and the loss are the
	# feedback set's, hud.gd `cue`).
	"beer_pour": -9.0, "glass_clink": -13.0, "pong_bounce": -14.0, "pong_cup": -10.0, "pong_rim": -14.0,
	# Smoła's crowd cheering and its short "eee" (tools/add_sfx.py from ElevenLabs takes, 2026-11-26): the
	# drops of Do świtu, the night meet, the wedding, the stadium.
	"crowd_cheer": -8.0, "crowd_eee": -9.0,
	# Do świtu (dawn_match.gd, tools/make_sfx.py): the blade through a vampire, through nothing and off a
	# big one, a bite, a turn of the sun's crank and the light coming in, all over the track.
	"blade_slash": -7.0, "blade_whiff": -13.0, "blade_clang": -10.0, "vamp_bite": -6.0, "sun_crank": -10.0, "sun_blast": -4.0,
	# The arcade pass (boat_race.gd, tools/make_sfx.py): a slap of spray off the hull, a duck's quack.
	"boat_spray": -10.0, "quack": -12.0,
	# The wedding quest (wedding.gd, tools/add_sfx.py from ElevenLabs takes, 2026-12-24): the guests' "Gorzko!", their
	# cheer at a kiss and laugh at an outtake, the neighbours' accordion at the brama and at the album; a skater who
	# can't stop on the Rynek, the gust that takes Aunt Bożenka's hat.
	"wedding_gorzko": -9.0, "wedding_cheer": -9.0, "wedding_laugh": -11.0, "wedding_accordion": -11.0, "ice_skid": -7.0, "wind_gust": -7.0,
	# The people behind the fences of the rally stage when a car goes by sideways (rally.gd; from the Karowa reel).
	"rally_cheer": -7.0,
	"boat_gate_tick": -13.0, "boat_charge_ready": -11.0, "boat_pass_whoosh": -10.0,
}
## Loop 3g-2: the siren loop (one positional voice) and its level there.
const SIREN := "police_siren"
const SIREN_DB := -13.0
## A crash scene's ambulance: the same wail, quieter (it stands still, nobody is chasing).
const SCENE_SIREN_DB := -20.0
## Road life (road_life.gd): the ambulance on a call, its own yelp (tools/make_sfx.py), one
## positional voice of its own, and its level.
const AMB_SIREN := "ambulance_siren"
const AMB_SIREN_DB := -12.0
## Road life stage 3: the fire engine's slow wail (tools/make_sfx.py fire_siren), on the same voice.
const FIRE_SIREN := "fire_siren"
const VOICES_3D := 6
const VOICES_2D := 6
## The one door for one-shots (sound engine step 2): `play(name)` for a sound with no place,
## `play_at(name, at)` for one in the world, `Sfx.ui(name)` for the interface. Each sound's rule:
## name -> [priority, the most voices of it at once, pitch spread]. With every voice busy a new
## sound takes the least important one, and only if it matters at least as much, so a coin never
## cuts a crash. The spread is a random pitch of that share either way, so a sound heard often is
## not the same every time. A sound without a row gets RULE_DEFAULT.
const LOW := 0
const NORMAL := 1
const HIGH := 2
const RULE_DEFAULT := [NORMAL, 2, 0.0]
const SHOT_RULES := {
	WIPER_RUB: [LOW, 1, 0.0], WIPER_KNOCK: [LOW, 1, 0.06],
	"rail_knock": [LOW, 2, 0.05], "roof_piano": [NORMAL, 1, 0.0],
	"daring_note": [NORMAL, 2, 0.0], "daring_pass": [NORMAL, 1, 0.06], "daring_bank": [NORMAL, 1, 0.0], "daring_lost": [NORMAL, 1, 0.0],
	"crash": [HIGH, 1, 0.05], "thump_hard": [HIGH, 2, 0.06], "thump_soft": [NORMAL, 2, 0.08], "clang": [HIGH, 1, 0.05],
	"jar_break": [HIGH, 1, 0.05], "jar_clink": [LOW, 1, 0.08], "scooter_clatter": [NORMAL, 1, 0.06],
	"police_whoop": [HIGH, 1, 0.0], "megaphone": [HIGH, 1, 0.0], "whistle": [NORMAL, 1, 0.03], "stamp": [NORMAL, 1, 0.0],
	"scribble": [LOW, 1, 0.0], "clank": [NORMAL, 1, 0.04], "jackhammer": [LOW, 1, 0.05],
	"coin": [NORMAL, 2, 0.0], "horn_player": [NORMAL, 1, 0.0], "truck_horn": [NORMAL, 1, 0.0], "rig_horn": [NORMAL, 1, 0.0], "truck_air": [NORMAL, 1, 0.05], "toilet_yell": [NORMAL, 1, 0.06], "toilet_land": [NORMAL, 3, 0.12], "nitro_whoosh": [NORMAL, 1, 0.04],
	"door_swish": [NORMAL, 1, 0.0], "lift_ding": [NORMAL, 1, 0.0],
	"birds_a": [LOW, 1, 0.06], "birds_b": [LOW, 1, 0.06], "siren_far": [LOW, 1, 0.0], "dog_far": [LOW, 1, 0.08],
	"horn": [NORMAL, 2, 0.05], "horn_double": [NORMAL, 2, 0.05], "pigeons": [NORMAL, 1, 0.06],
	"traffic_brake_short": [LOW, 1, 0.04],
	"bark_small": [LOW, 1, 0.1], "bark_mid": [LOW, 1, 0.1], "bark_big": [LOW, 1, 0.1], "bike_bell": [LOW, 1, 0.03],
	"boar_grunt": [LOW, 1, 0.06], "boar_squeal": [LOW, 1, 0.08],
	"cafe_bell": [LOW, 1, 0.03], "frog_chime": [LOW, 1, 0.0], "phone_shutter": [LOW, 1, 0.0], "watch_beep": [LOW, 1, 0.0],
	"loud_rev": [NORMAL, 1, 0.06], "tram_bell": [NORMAL, 2, 0.0], "old_tram_bell": [NORMAL, 1, 0.0], "tram_creak": [LOW, 1, 0.05],
	"train_rumble": [NORMAL, 1, 0.04], "train_bridge": [NORMAL, 1, 0.04], "train_horn": [NORMAL, 1, 0.0], "station_gong": [NORMAL, 1, 0.0],
	"smash_fence_metal": [NORMAL, 2, 0.08], "smash_fence_wood": [NORMAL, 2, 0.08], "smash_hedge": [NORMAL, 2, 0.08],
	"smash_stone": [NORMAL, 2, 0.08],
	"smash_car": [NORMAL, 2, 0.06],
	"beer_pour": [NORMAL, 1, 0.03], "glass_clink": [NORMAL, 1, 0.05], "pong_bounce": [NORMAL, 2, 0.08],
	"pong_cup": [HIGH, 1, 0.05], "pong_rim": [NORMAL, 1, 0.04],
	"crowd_cheer": [NORMAL, 1, 0.04], "crowd_eee": [NORMAL, 1, 0.05],
	"blade_slash": [HIGH, 2, 0.08], "blade_whiff": [NORMAL, 1, 0.1], "blade_clang": [HIGH, 1, 0.06], "vamp_bite": [HIGH, 1, 0.04],
	"sun_crank": [NORMAL, 2, 0.06], "sun_blast": [HIGH, 1, 0.0],
	"boat_spray": [LOW, 1, 0.08], "quack": [NORMAL, 1, 0.06],
	"wedding_gorzko": [NORMAL, 1, 0.03], "wedding_cheer": [NORMAL, 1, 0.05], "wedding_laugh": [NORMAL, 1, 0.05],
	"wedding_accordion": [NORMAL, 1, 0.0], "ice_skid": [NORMAL, 1, 0.05], "wind_gust": [NORMAL, 1, 0.05], "rally_cheer": [NORMAL, 1, 0.05],
	"boat_gate_tick": [NORMAL, 1, 0.04], "boat_charge_ready": [NORMAL, 1, 0.12], "boat_pass_whoosh": [NORMAL, 1, 0.12],
}
## A sound may have more than one take: `name.wav`, then `name_2.wav` up to `name_4.wav` beside
## it. A take is picked at random, never the same one twice running.
const MAX_TAKES := 4
## The hits heard many times in a row (F, 2026-12-24, the "machine gun effect"): each has MAX_TAKES
## takes (tools/make_sfx.py TAKES) and plays this many dB louder or quieter each time.
const LEVEL_SPREAD := {"smash_fence_metal": 1.5, "smash_fence_wood": 1.5, "smash_hedge": 1.5,
	"smash_stone": 1.5, "crash": 1.5}
## The interface's sounds (Sfx.ui): name -> [file, dB on the SFX bus]. They play under the pause
## and before the city is built (the title), so they have their own players, one per sound.
const UI := {
	"blip": ["res://audio/ui/blip.wav", -11.0],
	# Every kit button's press (`tap`): a dry tick well under the blip.
	"tap": ["res://audio/ui/tap.wav", -5.0],
	"ring": ["res://audio/ui/ring.wav", -9.0],
	# The title's tap. It sat on Master at -8 dB; on SFX (-3 dB) this keeps its level.
	"start": ["res://audio/ui/start.wav", -5.0],
	# The gameplay feedback set (sound engine plan step 1, tools/make_ui_sounds.py, 2026-11-19): what
	# the game tells you, in the blip's voice, through hud.gd `cue`. Levels by each file's loudest
	# 100 ms: START!, the win and the loss land ~3 dB over the blip, the rest at it, the clock's tick
	# under it (it comes ten times running).
	"count": ["res://audio/ui/count.wav", -13.0],
	"go": ["res://audio/ui/go.wav", -6.0],
	"checkpoint": ["res://audio/ui/checkpoint.wav", -12.0],
	"win": ["res://audio/ui/win.wav", -5.5],
	"fail": ["res://audio/ui/fail.wav", -10.5],
	"tick": ["res://audio/ui/tick.wav", -9.0],
	# The rave's police scene (rave_scene.gd, 2026-12-26) plays while the city's own sounds stand still.
	"police_lamp": ["res://audio/rave/police_lamp.wav", -5.0],
	"scene_cheer": ["res://audio/sfx/rally_cheer_2.wav", -6.0],
	"step": ["res://audio/ui/step.wav", -10.5],
	"offer": ["res://audio/ui/offer.wav", -11.5],
	"ping": ["res://audio/ui/ping.wav", -12.0],
	# The Tajny klient set (tools/make_ui_sounds.py): the MLASK sting, Zbyszek's drumroll with its
	# crash, the mission's start sting, and each character's line blip (under the blip: they come
	# with every line).
	"mlask": ["res://audio/ui/mlask.wav", -5.0],
	"drumroll": ["res://audio/ui/drumroll.wav", -9.0],
	"sting": ["res://audio/ui/sting.wav", -5.5],
	"voice_kebabulo": ["res://audio/ui/voice_kebabulo.wav", -15.0],
	"voice_kemal": ["res://audio/ui/voice_kemal.wav", -15.0],
	"voice_zbyszek": ["res://audio/ui/voice_zbyszek.wav", -15.0],
	"voice_fan": ["res://audio/ui/voice_fan.wav", -16.0],
	# Mirek's shutter and his ratchet (garage_roof.gd).
	"ratchet": ["res://audio/ui/ratchet.wav", -10.0],
	# Kemal's shop (kemal_scene.gd), where the city's own sounds stand still too: his knife, a boar.
	"carve": ["res://audio/sfx/blade_whiff.wav", -17.0],
	"boar": ["res://audio/sfx/boar_grunt.wav", -7.0],
}
## Positional sounds: full level within UNIT metres of the listener, gone past REACH.
const UNIT := 14.0
const REACH := 85.0
const LISTENER_UP := 12.0

var car: CharacterBody3D
var heli: Node3D
var tod: Node
var weather: Node
var radio: Node
var flying := false
## The camera's focus and yaw (degrees), set by the game each frame.
var focus := Vector3.ZERO
var yaw := 45.0
## How long the last update took, for --bench.
var last_usec := 0

var _silent := DisplayServer.get_name() == "headless"
var _streams := {}
var _loops := {}
var _level := {}
var _quiet := {}
var _pool2: Array[AudioStreamPlayer] = []
## What each 2D voice is playing ("" when free) and when it started (s of play).
var _voice2: Array[String] = []
var _started2: Array[float] = []
## Per sound: its takes (streams) and the take played last.
var _takes := {}
var _last_take := {}
var _pool3: Array[AudioStreamPlayer3D] = []
var _listener: AudioListener3D
var _gear := 1
var _gear_top := -1.0
var _gears: Array[float] = []
var _rpm := RPM_IDLE
var _dip := 0.0
var _last_v := 0.0
var _load := 0.0
## The engine's pitch for the wheels spinning on snow now (eased towards `snow_rev`).
var _rev := 1.0
## The smoothed acceleration (m/s²) and how long the speed has been steady (s): the cruise's ease-off.
var _acc := 0.0
var _steady := 0.0
var _rotor := 0.0
var _lift_on := false
var _pub_on := false
var _view_now: Callable
var _wipers_moving := false
var _behind_mix := 0.0
var _horn_ready_at := 0.0
var _last_npc_horn := -INF
var _previous_npc_horn := -INF
const TRAFFIC_BRAKE_GAP := 3.0
var _traffic_brake_ready := 0.0
## Optional debug observer of each request and its admission/playback results.
var _impact_voice := -1
var census_horn: Callable
## Seconds until a tram bell may ring again anywhere (trams.gd already spaces each tram by 8 s).
var _tram_bell_wait := 0.0
var _jar_wait := 0.0
var _event_wait := 12.0
## The district bed now (a LOOPS name, "" for none): set_district.
var _bed := ""
var _t := 0.0
var _rng := RandomNumberGenerator.new()
## Loop 10a: the splash's wash of water (the rain bed's noise, faded out over WASH s).
const WASH := 0.9
var _wash: AudioStreamPlayer
var _wash_t := 0.0
## Guard rails on a 4 m grid (data["guards"]): a hit there clangs.
var _rails := {}
## What the player is in now (main.gd `_sound_mode`): "car", "bike" (the coffee run's ROWERILO),
## "boat" (a petrol boat: the engine stays as its motor, no tyres), "electric" (Srebrna Strzała:
## silent) or "foot" (the club's, the lounge's room or the padel court: the parked car is quiet).
## The helicopter is `flying`.
var mode := "car"
## The boat race's nitro (boat_race.gd `_nitro_set`): its roar plays while true, and the boat's
## motor (the engine loops in mode "boat") runs at `motor_pitch` of its pitch.
var boat_nitro := false
var motor_pitch := 1.0
## The load of the portable toilets' rig (toilet_run.gd): how loud the cabins knock and the runners' feet slap (0..1).
var rattle := 0.0
var feet := 0.0
## A race exit cuts the race-only loop immediately. The shared motor returns to normal pitch.
func stop_boat_nitro() -> void:
	boat_nitro = false
	motor_pitch = 1.0
	var loop: AudioStreamPlayer = _loops.get("boat_nitro_loop")
	if loop != null:
		loop.stop()
		_level["boat_nitro_loop"] = 0.0
		_quiet["boat_nitro_loop"] = 0.0


## Loop MW-5: seconds left of the softer engine (the 02:00 beat on Plac Trzech Krzyży).
var _soft_t := 0.0
## Loop MW-5: the engine's level while softened (×0.45, about -7 dB).
const ENGINE_SOFT := 0.45


## Loop 2a: the player's volumes (Settings → Sound) as dB on top of the bus levels.
## The world's sounds are held (the title is up, F 2026-11-16: the traffic and the beds played
## before the tap): the SFX, Ambience and Voice buses are muted, the radio (Music) is not.
## `world_hold` is the one place that sets it; set_levels keeps it.
static var world_held := false
static var user_db := {"Master": 0.0, "Music": 0.0, "SFX": 0.0, "Ambience": 0.0, "Voice": 0.0, "Scene": 0.0}
## Fix 4: why the world is held for a scene now (reason -> true; `scene_hold`). A set, not a count:
## holding a reason twice or letting it go twice changes nothing, so an owner that lets go twice,
## or two scenes that overlap, can never leave the world quiet after the last one ends.
static var _scenes := {}
## The mixer's state: the ducks held now (name -> seconds left, INF: until released), each
## target's level now (dB, eased) and how fast it is moving (dB per second).
static var _held := {}
static var _mix := {}
static var _fade := {}
static var _mix_frame := -1
static var _cabin_mix := 0.0
static var _cabin_filter: AudioEffectLowPassFilter
static var _cabin_filter_slot := -1


## Turns down what `name` (a DUCKS row) says, until release(name) or for `seconds`. Asking again
## while it is held only makes a timed one last longer. An unknown name is an error, not silence.
static func duck(name: String, seconds := INF) -> void:
	if not DUCKS.has(name):
		push_error("sfx: no duck named \"%s\" (add a row to Sfx.DUCKS)" % name)
		return
	if _held.has(name):
		_held[name] = maxf(float(_held[name]), seconds)
		return
	var row: Array = DUCKS[name]
	var target: String = row[0]
	var was := mix_target(target)
	_held[name] = seconds
	if mix_target(target) < was:
		_fade_to(target, absf(float(row[1])), float(row[2]))


## Gives back what duck(name) took. Whatever else still holds the target keeps it down.
static func release(name: String) -> void:
	if not _held.has(name):
		return
	var row: Array = DUCKS[name]
	var target: String = row[0]
	var was := mix_target(target)
	_held.erase(name)
	if mix_target(target) > was:
		_fade_to(target, absf(float(row[1])), float(row[3]))


static func _fade_to(target: String, span_db: float, seconds: float) -> void:
	if seconds <= 0.0:
		_fade[target] = INF
		_mix[target] = mix_target(target)
	else:
		_fade[target] = span_db / seconds


## Fix 4: the world held for a scene (`reason`: who holds it, e.g. "stand", "padel") or let go.
## The first reason fades the world out (SCENE_DUCKS), the last one to go brings it back; the title's
## `world_hold` is its own switch (it mutes the buses), so either may end first.
static func scene_hold(reason: String, on: bool) -> void:
	var was := not _scenes.is_empty()
	if on:
		_scenes[reason] = true
	else:
		_scenes.erase(reason)
	var now := not _scenes.is_empty()
	if now == was:
		return
	for d: String in SCENE_DUCKS:
		if now:
			duck(d)
		else:
			release(d)


## Is the world held for a scene now (any reason)?
static func scene_held() -> bool:
	return not _scenes.is_empty()


## Is duck `name` held now?
static func ducked(name: String) -> bool:
	return _held.has(name)


## Where `target` ("radio" or a bus) is heading: the deepest duck held on it, 0 dB with none.
static func mix_target(target: String) -> float:
	var db := 0.0
	for name: String in _held:
		if DUCKS[name][0] == target:
			db = minf(db, float(DUCKS[name][1]))
	return db


## `target`'s level now (dB under its normal level), eased by mix_step.
static func mix_db(target: String) -> float:
	return float(_mix.get(target, 0.0))


## Moves every target towards its duck and ends the timed ducks; `dt` seconds have passed.
static func mix_step(dt: float) -> void:
	for name: String in _held.keys():
		if float(_held[name]) != INF:
			_held[name] = float(_held[name]) - dt
			if float(_held[name]) <= 0.0:
				release(name)
	for target: String in _fade:
		var want := mix_target(target)
		var rate: float = _fade[target]
		_mix[target] = want if rate == INF else move_toward(mix_db(target), want, rate * dt)


## mix_step once per frame, whoever asks first (the radio, which also runs under the pause and
## the title, and this node): two callers never move the levels twice as fast.
static func mix_frame(dt: float) -> void:
	var f := Engine.get_process_frames()
	if f == _mix_frame:
		return
	_mix_frame = f
	mix_step(dt)
	apply_buses()


## The buses' levels: each one's own, less what the mixer holds on it, plus the player's volume
## (fix 4: every bus, not only Ambience, so a scene hold fades SFX and Voice too). Set only on a
## change. Called by mix_frame; the checks call it after mix_step.
static func apply_buses() -> void:
	for bus: String in BUSES:
		var i := AudioServer.get_bus_index(bus)
		if i < 0:
			continue
		var db := _bus_db(bus)
		if not is_equal_approx(AudioServer.get_bus_volume_db(i), db):
			AudioServer.set_bus_volume_db(i, db)


## The cabin's glass acts on top of the radio and scene ducks.
static func _bus_db(bus: String) -> float:
	return float(BUSES.get(bus, 0.0)) + mix_db(bus) + float(user_db[bus]) + (
			_cabin_mix * CABIN_OUTSIDE_DB if bus == "Ambience" else 0.0)


static func _set_cabin_mix(value: float) -> void:
	if value == _cabin_mix:
		return
	var bypass := value == 0.0
	if _cabin_filter != null:
		if bypass != (_cabin_mix == 0.0):
			AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Ambience"), _cabin_filter_slot, not bypass)
		_cabin_filter.cutoff_hz = exp(lerpf(log(20000.0), log(CABIN_CUTOFF), value))
	_cabin_mix = value


## Forgets every duck (a new game reloads the scene; the checks start clean).
static func mix_reset() -> void:
	_set_cabin_mix(0.0)
	_held.clear()
	_scenes.clear()
	_mix.clear()
	_fade.clear()
	_mix_frame = -1


## The interface's players, under the tree's root (they outlive a scene reload): name -> player.
static var _ui_root: Node
static var _ui_players := {}
static var _ui_extra := {}
## The frame an interface sound or a 2D one-shot was last asked for, and the ticks given (the checks read it).
static var _spoke := -1
static var taps := 0


## An interface sound (UI, or one added with ui_add): the menu blip, the ringtone, the title's tap.
## Plays under the pause; asking again starts it over. An unknown name is an error.
static func ui(n: String, gain_db := 0.0) -> void:
	_spoke = Engine.get_process_frames()
	var row: Array = UI.get(n, _ui_extra.get(n, []))
	if row.is_empty():
		push_error("sfx: no interface sound named \"%s\" (add it to Sfx.UI)" % n)
		return
	if DisplayServer.get_name() == "headless":
		return
	if ui_effects_muted():
		return
	var p := _ui_player(n, row)
	if p != null and p.stream != null and p.is_inside_tree():
		p.volume_db = float(row[1]) + gain_db + user_db["SFX"]
		p.play()


## A kit button was pressed (ui_kit.gd `clicks`): the quiet tick, unless the press itself sounded (the
## map's blip, a coin, the radio), which its handler does in the same frame. So it asks at the frame's end.
static func tap() -> void:
	_tap_if_silent.call_deferred(Engine.get_process_frames())


static func _tap_if_silent(pressed_at: int) -> void:
	if _spoke != pressed_at:
		ui("tap")
		taps += 1


## Stops interface sound `n` if it is sounding (the ringtone when the call is answered).
static func ui_stop(n: String) -> void:
	var p: AudioStreamPlayer = _ui_players.get(n)
	if p != null and is_instance_valid(p) and p.playing:
		p.stop()


## A sound made in code joins the interface's sounds (the tape's rewind): its stream and dB.
static func ui_add(n: String, stream: AudioStream, db: float) -> void:
	_ui_extra[n] = [stream, db]


## Makes the interface's players ahead of the first sound (setup_buses): a player can only
## sound once it is in the tree, and the root takes a new child at the frame's end.
## D04: the Effects slider at zero silences the ringtone and the menu blips too.
static func ui_effects_muted() -> bool:
	return user_db["SFX"] <= linear_to_db(0.001) + 0.01


static func _ui_warm() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for n: String in UI:
		_ui_player(n, UI[n])


static func _ui_player(n: String, row: Array) -> AudioStreamPlayer:
	var have: AudioStreamPlayer = _ui_players.get(n)
	if have != null and is_instance_valid(have):
		return have
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	if _ui_root == null or not is_instance_valid(_ui_root):
		_ui_root = Node.new()
		_ui_root.name = "SfxUi"
		_ui_root.process_mode = Node.PROCESS_MODE_ALWAYS
		tree.root.add_child.call_deferred(_ui_root)
	var p := AudioStreamPlayer.new()
	p.name = n
	# Astra bug hunt 2026-12-07 D04 (coordinator's call for F): interface sounds stay on Master, so
	# the loading hold (world_hold mutes SFX) never silences a tap, and `ui` scales them by the
	# Effects slider instead. They were on Master or SFX depending on when they were first made.
	p.bus = &"Master"
	if row[0] is AudioStream:
		p.stream = row[0]
	elif ResourceLoader.exists(String(row[0])):
		p.stream = load(String(row[0]))
	_ui_root.add_child(p)
	_ui_players[n] = p
	return p


## Master (its limiter), Music, SFX, Ambience and Voice, and a clean mixer. Call it once, before
## the radio is made (main.gd); calling it again is safe but drops the ducks held.
static func setup_buses() -> void:
	mix_reset()
	_ui_warm()
	UiKit.press_sound = tap
	if AudioServer.get_bus_effect_count(0) == 0:
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = LIMIT_DB
		AudioServer.add_bus_effect(0, limiter)
	for bus in BUSES:
		var i := AudioServer.get_bus_index(bus)
		if i < 0:
			AudioServer.add_bus()
			i = AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, &"Master")
		AudioServer.set_bus_volume_db(i, BUSES[bus] + user_db[bus])
	## The existing Ambience bus already carries the street beds and rolling traffic.
	if _cabin_filter == null:
		var amb := AudioServer.get_bus_index("Ambience")
		_cabin_filter = AudioEffectLowPassFilter.new()
		_cabin_filter.cutoff_hz = 20000.0
		_cabin_filter.resonance = 0.5
		_cabin_filter_slot = AudioServer.get_bus_effect_count(amb)
		AudioServer.add_bus_effect(amb, _cabin_filter)
		AudioServer.set_bus_effect_enabled(amb, _cabin_filter_slot, false)


## Loop 2a: the player's volumes, 0..1 each: everything, the radio, the effects (engine,
## tyres, knocks, the city's beds, the spoken clips). Zero mutes the bus.
static func world_hold(on: bool) -> void:
	world_held = on
	for bus in [&"SFX", &"Ambience", &"Voice"]:
		var i := AudioServer.get_bus_index(bus)
		if i >= 0:
			AudioServer.set_bus_mute(i, on or user_db[str(bus)] <= linear_to_db(0.001) + 0.01)


## A bus of a scene's own (the 3D padel court's: one a side of the court, the hall's echo), sending
## to `to` with `effects` on it; `drop_scene_bus` takes it away again when the scene ends.
static func add_scene_bus(called: StringName, to: StringName, effects: Array[AudioEffect] = []) -> void:
	drop_scene_bus(called)
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, called)
	AudioServer.set_bus_send(i, to)
	for e in effects:
		AudioServer.add_bus_effect(i, e)


static func drop_scene_bus(called: StringName) -> void:
	var i := AudioServer.get_bus_index(called)
	if i > 0 and not BUSES.has(String(called)):
		AudioServer.remove_bus(i)


static func set_levels(master: float, music: float, effects: float) -> void:
	var levels := {"Master": master, "Music": music, "SFX": effects, "Ambience": effects, "Voice": effects, "Scene": effects}
	for bus in levels:
		var v: float = levels[bus]
		user_db[bus] = linear_to_db(maxf(v, 0.001))
		var i := AudioServer.get_bus_index(bus)
		if i < 0:
			continue
		AudioServer.set_bus_mute(i, v <= 0.001 or (world_held and bus in ["SFX", "Ambience", "Voice"]))
		AudioServer.set_bus_volume_db(i, _bus_db(bus))


## G13b: the nitro lights with a whoosh and a short strong buzz.
func _nitro_lit() -> void:
	play_at("nitro_whoosh", car.global_position)
	Access.buzz(90, 0.8)


func setup(data: Dictionary, view_now := Callable(), wiper_motion := Signal()) -> void:
	_view_now = view_now
	if not wiper_motion.is_null():
		wiper_motion.connect(_wiper_motion)
	if car != null and car.has_signal(&"nitro_started"):
		car.connect(&"nitro_started", _nitro_lit)
	_rng.seed = 909
	for g in data.get("guards", []):
		var p: Array = g["p"]
		for k in range(0, p.size() - 3, 2):
			var a := Vector2(p[k], p[k + 1])
			var b := Vector2(p[k + 2], p[k + 3])
			var steps := maxi(1, ceili(a.distance_to(b) / 2.0))
			for s in steps + 1:
				var q := a.lerp(b, float(s) / steps)
				_rails[Vector2i(floori(q.x / 4.0), floori(q.y / 4.0))] = true
	# By name, not by listing the folder: an exported game holds only the imports.
	for n in LOOPS.keys() + SHOTS.keys() + [SIREN, AMB_SIREN, FIRE_SIREN]:
		_streams[n] = load(DIR + n + ".wav")
	for n in LOOPS:
		var p := AudioStreamPlayer.new()
		p.stream = _streams.get(n)
		p.bus = LOOPS[n][0]
		p.volume_db = -80.0
		add_child(p)
		_loops[n] = p
		_level[n] = 0.0
		_quiet[n] = 0.0
	for n: String in SHOTS:
		var takes: Array = [_streams[n]]
		for k in range(2, MAX_TAKES + 1):
			var f := "%s%s_%d.wav" % [DIR, n, k]
			if not ResourceLoader.exists(f):
				break
			takes.append(load(f))
		_takes[n] = takes
	for k in VOICES_2D:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_pool2.append(p)
		_voice2.append("")
		_started2.append(0.0)
	for k in VOICES_3D:
		_pool3.append(_positional_voice())
	_listener = AudioListener3D.new()
	add_child(_listener)
	_listener.make_current()
	_wash = AudioStreamPlayer.new()
	_wash.stream = _streams.get("rain")
	_wash.bus = &"SFX"
	add_child(_wash)
	# Whatever ends the run (the engine's --quit-after, a quit by the game), the sounds stop and
	# are let go before the engine's exit, so none leaks.
	QuietQuit.install(get_tree())


## Shared listener and attenuation setup for positional effects.
func _positional_voice() -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.bus = &"SFX"
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.unit_size = UNIT
	p.max_distance = REACH
	p.panning_strength = 0.7
	p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	add_child(p)
	return p


func _exit_tree() -> void:
	if not _view_now.is_null():
		_set_cabin_mix(0.0)
		apply_buses()
	for p in _loops.values():
		p.stop()
	for p in _pool2:
		p.stop()
	for p in _pool3:
		p.stop()
	if _meet_warning_voice != null:
		_meet_warning_voice.stop()


func _process(dt: float) -> void:
	if dt <= 0.0 or car == null:
		return
	var t0 := Time.get_ticks_usec()
	_t += dt
	_tram_bell_wait -= dt
	_jar_wait -= dt
	_soft_t = maxf(0.0, _soft_t - dt)
	_listener.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), focus + Vector3.UP * LISTENER_UP)
	var wet: float = weather.wet if weather != null else 0.0
	var raining: float = weather.amount if weather != null else 0.0
	var rain: float = weather.rain_amount() if weather != null else 0.0
	if _view_now.is_valid():
		_cabin_weather(dt, rain, int(_view_now.call()))
	_engine(dt, wet)
	# The rotor winds up with the blades and down again after landing.
	var spin: float = heli.rotor_speed() if flying else 0.0
	_rotor = move_toward(_rotor, spin, dt / (1.0 if flying else 2.5))
	var climb := clampf(float(heli.vy) / 8.0, -1.0, 1.0) if flying else 0.0
	var fast := clampf(heli.speed() / float(heli.MAX_SPEED), 0.0, 1.0) if flying else 0.0
	_drive("rotor", _rotor, 0.55 + 0.45 * _rotor + 0.05 * fast + 0.04 * climb, dt, 4.0)
	# Ambience: day and night beds by the light, rain on top; dips under the radio.
	var daylight: float = tod.daylight if tod != null else 1.0
	var outside := PUB_OUTSIDE if _pub_on else 1.0
	_drive("city_day", daylight * (1.0 - 0.5 * raining) * outside, 1.0, dt, 1.5)
	_drive("city_night", (1.0 - daylight) * (1.0 - 0.4 * raining) * outside, 1.0, dt, 1.5)
	_drive("rain", rain * outside, 1.0, dt, 1.5)
	_drive("lift_hum", 1.0 if _lift_on else 0.0, 1.0, dt, 3.0)
	_drive("pub_room", 1.0 if _pub_on else 0.0, 1.0, dt, 2.0)
	_drive("boat_nitro_loop", 1.0 if boat_nitro and mode == "boat" and not flying else 0.0, 1.0, dt, 8.0)
	# The district's bed: fades under rain, at night and in the helicopter (the ground is far).
	var bed_level := (1.0 - 0.6 * raining) * (0.5 + 0.5 * daylight) * (0.4 if flying else 1.0) * outside
	var bed := bed_now()
	for b in DISTRICT_BEDS.values():
		_drive(b, bed_level if b == bed else 0.0, 1.0, dt, BED_RATE)
	if radio != null and radio.station >= 0:
		duck("radio_on")
	else:
		release("radio_on")
	mix_frame(dt)
	_events(dt, daylight, raining)
	if _wash_t > 0.0:
		_wash_t -= dt
		_wash.volume_db = -4.0 + linear_to_db(maxf(_wash_t / WASH, 0.001))
		if _wash_t <= 0.0:
			_wash.stop()
	last_usec = Time.get_ticks_usec() - t0


## Fade the close rain and the glass together after the last wipe or view exit.
func _cabin_weather(dt: float, rain: float, view: int) -> void:
	var inside := view == FollowCamera.VIEW_CABIN and mode == "car" and not flying
	var step := dt / CABIN_FADE
	if not inside:
		_wipers_moving = false
	var sheltered := inside and (rain > 0.0 or _wipers_moving)
	_set_cabin_mix(move_toward(_cabin_mix, float(sheltered), step))
	_behind_mix = move_toward(_behind_mix, float(view == FollowCamera.VIEW_HIGH), step)
	var gain_db := _cabin_gain()
	_drive("cabin_rain", pow(rain, 0.8) if _cabin_mix > 0.0 else 0.0, 1.0, dt, 8.0, gain_db)
	for i in _pool2.size():
		var n := _voice2[i]
		if (n == WIPER_RUB or n == WIPER_KNOCK) and _pool2[i].playing:
			_pool2[i].volume_db = float(SHOTS[n]) + gain_db


func _cabin_gain() -> float:
	return linear_to_db(maxf(_cabin_mix, 0.0001))


## Read the visual half's duration and age from its event. Pitch fits the rub
## to the blade's travel, and starting partway through keeps hitches in time.
func _wiper_motion(duration: float, elapsed: float, knock: bool) -> void:
	_wipers_moving = duration > 0.0
	if _silent or mode != "car" or flying or world_held or scene_held():
		return
	if knock and elapsed < (_streams[WIPER_KNOCK] as AudioStream).get_length():
		play(WIPER_KNOCK, _cabin_gain(), 1.0, &"SFX", elapsed)
	if _wipers_moving:
		var pitch := (_streams[WIPER_RUB] as AudioStream).get_length() / duration
		play(WIPER_RUB, _cabin_gain(), pitch, &"SFX", elapsed * pitch)


## Engine and tyres. The rpm comes from the speed through a five-speed box (a launch
## slips the clutch up to ~2400 rpm); load from the throttle or, for the autopilot,
## how hard the car is speeding up.
func _engine(dt: float, wet: float) -> void:
	# What the player is in decides which loops speak: the car's engine and tyres only in the car,
	# the engine alone (an outboard stand-in) in a petrol boat, the bike's own loops on the bike,
	# nothing of the car's in the electric boat, on foot (a room, the court) or in the helicopter.
	var say := speaks(mode, flying)
	var on: bool = say[1]
	var motor: bool = say[0]
	var diesel: bool = on and car.get(&"model") in DIESELS
	var v := absf(car.forward_speed)
	var accel := (v - _last_v) / dt
	_last_v = v
	_acc = lerpf(_acc, accel, 1.0 - exp(-4.0 * dt))
	_steady = _steady + dt if absf(_acc) < STEADY and v > CRUISE_FROM and _dip <= 0.0 else 0.0
	_load = lerpf(_load, clampf(maxf(car.throttle * cruise_share(_steady), accel / 3.0), 0.0, 1.0), 1.0 - exp(-6.0 * dt))
	# Tune and nitro change the cap too. Refit the gearbox only when that cap changes.
	var top: float = car.top_speed()
	if top != _gear_top:
		_gear_top = top
		_gears = gear_tops(top)
	if _gear < 5 and v > _gears[_gear] + 0.3:
		_gear += 1
		_dip = 0.22
		_steady = 0.0
		if motor and diesel:
			play("truck_air", -12.0)
	elif _gear > 1 and v < _gears[_gear - 1] - 1.5:
		_gear -= 1
	var lo: float = _gears[_gear - 1]
	var hi: float = _gears[_gear]
	var target := lerpf(RPM_IDLE if _gear == 1 else RPM_SHIFTED, RPM_TOP, clampf((v - lo) / (hi - lo), 0.0, 1.0))
	if _gear == 1 and v < 4.0:
		target = maxf(target, RPM_IDLE + 1550.0 * _load)
	if v < 0.6 and _load < 0.05:
		target = RPM_IDLE + 35.0 * sin(_t * 4.3) + 20.0 * sin(_t * 1.7)  # a tired idle hunts a little
	_dip -= dt
	_rpm = lerpf(_rpm, target, 1.0 - exp(-(16.0 if _dip > 0.0 else 7.0) * dt))
	var w_idle := clampf((1500.0 - _rpm) / 650.0, 0.0, 1.0)
	var w_high := clampf((_rpm - 3100.0) / 1100.0, 0.0, 1.0)
	var w_mid := clampf(1.0 - w_idle - w_high, 0.0, 1.0)
	var level := (0.5 + 0.5 * _load) * (0.45 if _dip > 0.0 else 1.0) * float(motor) * (ENGINE_SOFT if _soft_t > 0.0 else 1.0)
	var names := ["engine_idle", "engine_mid", "engine_high"]
	var weights := [w_idle, w_mid, w_high]
	# C1a: each shop car's own engine note (car.gd `engine_note`: a diesel lower, a Szupra higher).
	var note_v: Variant = car.get(&"engine_note")
	var note: float = float(note_v) if note_v != null else 1.0
	var lift := motor_pitch if mode == "boat" else 1.0
	# The road's snow and the wheels' spin, in the car alone (a stand-in car may have neither).
	var snow := 0.0
	var spin := 0.0
	if on:
		var snow_v: Variant = car.get(&"snow")
		snow = float(snow_v) if snow_v != null else 0.0
		var spin_v: Variant = car.get(&"spin")
		spin = float(spin_v) if spin_v != null else 0.0
	_rev = lerpf(_rev, snow_rev(spin), 1.0 - exp(-10.0 * dt))
	for k in 3:
		_drive(names[k], level * sqrt(weights[k]) * float(not diesel), clampf(_rpm / ENGINE_RPM[k] * note * _rev, 0.5, 2.2) * lift, dt, 14.0)
	var slow_turn := clampf((1900.0 - _rpm) / 800.0, 0.0, 1.0)
	var lorry := level * float(diesel)
	_drive("truck_idle", lorry * sqrt(slow_turn), clampf(_rpm / RPM_IDLE, 0.9, 1.5), dt, 14.0)
	_drive("truck_pull", lorry * sqrt(1.0 - slow_turn), clampf(_rpm / DIESEL_RPM, DIESEL_PITCH.x, DIESEL_PITCH.y), dt, 14.0)
	_drive("toilet_rattle", rattle * float(on), 0.9 + 0.25 * rattle, dt, 12.0)
	_drive("toilet_feet", feet * float(on), 1.25, dt, 10.0)
	var fast := clampf(v / TYRE_FULL, 0.0, 1.0)
	var roll := tyre_levels(v, wet)
	var tyre_tone := lerpf(1.0, CABIN_TYRE_PITCH, _cabin_mix)
	var tyre_trim := _cabin_mix * CABIN_OUTSIDE_DB
	_drive("tyre_roll", roll.x * (1.0 - SNOW_MUFFLE * snow) * float(on), lerpf(0.75, TYRE_PITCH_TOP, fast) * tyre_tone, dt, 6.0, tyre_trim)
	var wet_pitch := lerpf(0.85, TYRE_PITCH_TOP, fast)
	var crunch := snow_level(v, snow, car.slip)
	if crunch > 0.0:
		wet_pitch = lerpf(wet_pitch, SNOW_PITCH, crunch / (crunch + roll.y))
	_drive("tyre_wet", minf(roll.y + crunch, TYRE_WET_CAP) * float(on), wet_pitch * tyre_tone, dt, 6.0,
			tyre_trim + BEHIND_WET_DB * _behind_mix * wet)
	var slide := clampf((car.slip - 2.5) / 5.0, 0.0, 1.0) * (1.0 - SNOW_HUSH * snow)
	if car.brakes_on and car.forward_speed > 9.0:
		slide = maxf(slide, 0.55 * clampf((v - 9.0) / 10.0, 0.0, 1.0))
	slide *= (1.0 - 0.6 * wet) * float(on)
	_drive("tyre_squeal", slide, (0.92 + 0.15 * slide + 0.05 * fast) * tyre_tone, dt, 12.0, tyre_trim)
	# The bike: tyres and chain by speed (full at its top, car.gd BIKE_TOP); the hub ticks off
	# the pedals while it still rolls.
	var bike: bool = say[2]
	var ride := clampf(v / maxf(top, 1.0), 0.0, 1.0) if bike else 0.0
	_drive("bike_roll", pow(ride, 0.7) * (1.0 - 0.4 * wet) * float(bike), 0.6 + 0.6 * ride, dt, 6.0)
	var coast := float(bike and car.throttle < 0.05 and v > 1.0)
	_drive("bike_freewheel", coast * (0.4 + 0.6 * ride), 0.55 + 0.75 * ride, dt, 10.0)


## The gearbox for a car whose top speed is `top` m/s: GEAR_TOP scaled so fifth tops out at GEAR_FIT
## × `top` (B20-16). Static so check_sfx.gd can hold every car to it.
static func gear_tops(top: float) -> Array[float]:
	var k := maxf(top, 5.0) * GEAR_FIT / float(GEAR_TOP[-1])
	var out: Array[float] = []
	for g: float in GEAR_TOP:
		out.append(g * k)
	return out


## The held throttle's share of the load after `steady` s at a steady speed (B20-16): 1, then down to
## CRUISE_LOAD over CRUISE_EASE s once CRUISE_AFTER s have passed.
static func cruise_share(steady: float) -> float:
	return lerpf(1.0, CRUISE_LOAD, smoothstep(CRUISE_AFTER, CRUISE_AFTER + CRUISE_EASE, steady))


## The dry and wet tyre roll's levels (x, y; 0..1) at `v` m/s on a road `wet` (0..1) (B20-15).
static func tyre_levels(v: float, wet: float) -> Vector2:
	var fast := clampf(v / TYRE_FULL, 0.0, 1.0)
	return Vector2(pow(fast, 0.8) * (1.0 - 0.6 * wet) * TYRE_CAP, pow(fast, 0.9) * wet * TYRE_WET_CAP)


## The tyres' level on snow (0..1, for the wet loop) at `v` m/s with `slip` m/s of sideways slide: the
## rolling texture and the slide's scrub (see SNOW_PITCH); 0 on a road without snow or standing still.
static func snow_level(v: float, snow: float, slip: float) -> float:
	if snow <= 0.0:
		return 0.0
	return snow * (SNOW_ROLL * smoothstep(0.5, SNOW_ROLL_V, v) + SNOW_SCRUB * smoothstep(SNOW_SLIP.x, SNOW_SLIP.y, slip) * smoothstep(2.0, 5.0, v))


## The engine's pitch for `spin` (car.gd, 0..1): 1, up to 1 + SNOW_REV at Realnie's full launch loss.
static func snow_rev(spin: float) -> float:
	return 1.0 + SNOW_REV * clampf(spin, 0.0, 1.0)


## The rpm a car whose top is `top` m/s turns at a steady `v` m/s in its gear (no launch, no dip).
static func cruise_rpm(v: float, top: float) -> float:
	var gears := gear_tops(top)
	var g := 1
	while g < 5 and v > gears[g]:
		g += 1
	return lerpf(RPM_IDLE if g == 1 else RPM_SHIFTED, RPM_TOP, clampf((v - gears[g - 1]) / (gears[g] - gears[g - 1]), 0.0, 1.0))


## Which of the player's own loops speak for `mode` (see `mode`): [the engine, the car's tyres,
## the bike's ride]. Static so check_sfx.gd can hold every vehicle swap to it.
static func speaks(what: String, in_heli: bool) -> Array[bool]:
	if in_heli:
		return [false, false, false]
	return [what == "car" or what == "boat", what == "car", what == "bike"]


## Eases a loop towards `level` (0..1, `rate` per second) and pitch; starts it when it
## is needed and stops it after half a second of silence.
func _drive(n: String, level: float, pitch: float, dt: float, rate: float, trim_db := 0.0) -> void:
	var cur: float = _level[n]
	cur = lerpf(cur, level, 1.0 - exp(-rate * dt))
	_level[n] = cur
	var p: AudioStreamPlayer = _loops[n]
	if _silent or p.stream == null:
		return
	if cur > 0.003:
		p.volume_db = LOOPS[n][1] + linear_to_db(cur) + trim_db
		p.pitch_scale = pitch
		_quiet[n] = 0.0
		if not p.playing:
			p.play(_rng.randf() * p.stream.get_length() * 0.9)
	elif p.playing:
		p.volume_db = -80.0
		_quiet[n] += dt
		if _quiet[n] > 0.5:
			p.stop()


## The district bed the ear is under now (a LOOPS name, "" for none): the district's, else the
## start box's square (first scene item 7).
func bed_now() -> String:
	if _bed == "" and square_box.has_point(Vector2(focus.x, focus.z)):
		return SQUARE_BED
	return _bed


## v1.0 juice: the vehicle is in district `id` ("" outside them all): its bed fades in, the
## last one fades out (districts.gd `current`).
func set_district(id: String) -> void:
	_bed = str(DISTRICT_BEDS.get(id, ""))


## v1.0 juice: the ting of a payment, once per call (money_pop.gd).
func coin() -> void:
	play("coin", 0.0)


## Senatorek (lounge.gd): one of its arrival one-shots ("door_swish", "lift_ding"), not positional.
func lounge_shot(n: String) -> void:
	play(n, 0.0)


## Senatorek's lift ride: the cabin's hum fades in while `on` and out after.
func lift_hum(on: bool) -> void:
	_lift_on = on


## THE TAPCZAN (tapczan.gd): the pub's room is heard while `on` (its talk fades in over ~2 s, the
## city's beds drop to PUB_OUTSIDE and the radio ducks under it), and fades out after.
func pub_bed(on: bool) -> void:
	if on == _pub_on:
		return
	_pub_on = on
	if on:
		duck("pub")
	else:
		release("pub")


## Birds now and then by day (not in the rain); at night, rarely, a far siren or a dog.
func _events(dt: float, daylight: float, raining: float) -> void:
	_event_wait -= dt
	if _event_wait > 0.0:
		return
	if daylight > 0.55 and raining < 0.3:
		play("birds_a" if _rng.randf() < 0.6 else "birds_b", _rng.randf_range(-4.0, 0.0), 1.0, &"Ambience")
		_event_wait = _rng.randf_range(7.0, 16.0)
	elif daylight < 0.3:
		play("siren_far" if _rng.randf() < 0.45 else "dog_far", _rng.randf_range(-3.0, 0.0), 1.0, &"Ambience")
		_event_wait = _rng.randf_range(45.0, 110.0)
	else:
		_event_wait = 10.0


## Loop MW-5: the engine's sound softer for `seconds` (the 02:00 beat; city_sounds.gd).
func soften_engine(seconds: float) -> void:
	_soft_t = maxf(_soft_t, seconds)


func engine_softened() -> bool:
	return _soft_t > 0.0


## Play the tick's chosen impact in the shared pool: `row` is its tier's collide_rules.gd FEEDBACK row
## (passed by main.gd; title.gd loads this script before the first frame, so it must not reach
## collide_rules.gd: check_boot). A fresh episode replaces the previous impact tail.
func impact(row: Dictionary) -> void:
	if row.get("sound", "") == "":
		return
	if _impact_voice >= 0:
		_pool2[_impact_voice].stop()
	_impact_voice = play(row["sound"], row["db"], row["pitch"])


## Identify guard rails for collision bodies without surface metadata.
func near_rail(p: Vector3) -> bool:
	var c := Vector2i(floori(p.x / 4.0), floori(p.z / 4.0))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			if _rails.has(c + Vector2i(dx, dz)):
				return true
	return false


## Loop 10a: the car went into the water at `speed` m/s: a deep plunge (the hard knock pitched
## down) and a short wash of water (the rain bed's noise, fading out); no new sound file.
func splash(speed: float) -> void:
	if _silent:
		return
	var gain := linear_to_db(clampf(speed / 14.0, 0.4, 1.0))
	play("thump_hard", gain, 0.6)
	_wash.volume_db = -4.0 + gain
	_wash.play(_rng.randf() * 2.0)
	_wash_t = WASH


## The słoiki run: 0 = the jars clink (a bump, a warning), 1 = one broke.
func jars(kind: int) -> void:
	if _jar_wait > 0.0 and kind == 0:
		return
	_jar_wait = 0.45
	play("jar_break" if kind == 1 else "jar_clink", _rng.randf_range(-3.0, 0.0))


## A tram rings as it leaves a stop or at a car on its track. Two takes (the synth two-tone and
## the recorded "dzyń dzyń" tram_bell_2, 2026-11-21), and never two bells within 3 s of each other
## so a busy crossing does not clang.
func tram_bell(at: Vector3) -> void:
	if _tram_bell_wait > 0.0:
		return
	_tram_bell_wait = 3.0
	_play3("tram_bell", at, 0.0)


## The original roll and mix for player reactions and scripted horns.
func horn(at: Vector3, reason: int) -> void:
	if _t < _horn_ready_at or _rng.randf() > 0.7:
		return
	try_traffic_horn(at, _rng.randf() < 0.5, _rng.randf_range(-3.0, 0.0), reason)


## Road horns are decided on arrival, so a refused request leaves nothing to play later.
## Admission is counted even with a muted audio device or a busy positional voice pool.
func try_traffic_horn(at: Vector3, two_tone: bool, gain_db: float, reason: int) -> bool:
	var admitted := _admit_traffic_horn(at, reason)
	var played := admitted and _play3("horn_double" if two_tone else "horn", at, gain_db)
	if census_horn.is_valid():
		census_horn.call(at, reason, admitted, played)
	return played


func _admit_traffic_horn(at: Vector3, reason: int) -> bool:
	# These short scenes own the cadence of their horns.
	if reason in [HornReason.WEDDING, HornReason.CRAZY, HornReason.BOAR_CROSSING]:
		return true
	if _t < _horn_ready_at:
		return false
	if reason == HornReason.NPC_STALL:
		var level := car.global_position.y if car != null else focus.y
		if flying or absf(at.y - level) > LaneGraph.ROAD_LEVEL_GAP \
				or at.distance_squared_to(focus + Vector3.UP * LISTENER_UP) > NPC_HORN_RANGE * NPC_HORN_RANGE \
				or _t - _last_npc_horn < NPC_HORN_GAP or _t - _previous_npc_horn < NPC_HORN_WINDOW:
			return false
		_previous_npc_horn = _last_npc_horn
		_last_npc_horn = _t
	_horn_ready_at = _t + HORN_GAP
	return true


## Only spend the shared skid cooldown on a voice that starts. The cooldown is
## longer than the one-shot, so two civilian skids cannot play together.
func try_traffic_brake(at: Vector3) -> bool:
	var level := car.global_position.y if car != null else focus.y
	if flying or _t < _traffic_brake_ready or absf(at.y - level) > LaneGraph.ROAD_LEVEL_GAP:
		return false
	var stream: AudioStream = _streams.get("traffic_brake_short")
	for voice in _pool3:
		if voice.playing and voice.stream == stream:
			return false
	if not _play3("traffic_brake_short", at, 0.0):
		return false
	_traffic_brake_ready = _t + TRAFFIC_BRAKE_GAP
	return true


func pigeons(at: Vector3) -> void:
	_play3("pigeons", at, 0.0)


## Loop MW-4: one of the city's one-shots (SHOTS) at `at` (city_life.gd: barks, bells, beeps).
## The night-buses loop: the player's horn (not positional: it is the player's own car).
func horn_player() -> void:
	play("horn_player", 0.0)


func play_at(n: String, at: Vector3, gain_db := 0.0) -> void:
	_play3(n, at, gain_db)


## The rule of sound `n`: [priority, most voices at once, pitch spread].
static func rule_of(n: String) -> Array:
	return SHOT_RULES.get(n, RULE_DEFAULT)


## Which 2D voice sound `n` gets, -1 for none. `playing[i]` is what voice i plays ("" when free),
## `started[i]` when it began. A sound already on all the voices it may have starts its oldest one
## again; else a free voice; else the least important busy voice (the oldest of those), and only
## when `n` matters at least as much.
static func pick_voice(playing: Array[String], started: Array[float], n: String) -> int:
	var rule := rule_of(n)
	var free := -1
	var same := -1
	var same_n := 0
	var weak := -1
	for i in playing.size():
		if playing[i] == "":
			if free < 0:
				free = i
			continue
		if playing[i] == n:
			same_n += 1
			if same < 0 or started[i] < started[same]:
				same = i
		var pri: int = rule_of(playing[i])[0]
		if weak < 0 or pri < int(rule_of(playing[weak])[0]) or (pri == int(rule_of(playing[weak])[0]) and started[i] < started[weak]):
			weak = i
	if same_n >= int(rule[1]):
		return same
	if free >= 0:
		return free
	if weak >= 0 and int(rule_of(playing[weak])[0]) <= int(rule[0]):
		return weak
	return -1


## True for a sound in SHOTS; anything else is reported once (a typo used to play nothing, silently).
func _known(n: String) -> bool:
	if SHOTS.has(n):
		return true
	if not _unknown.has(n):
		_unknown[n] = true
		push_error("sfx: no one-shot named \"%s\" (add it to Sfx.SHOTS)" % n)
	return false


var _unknown := {}


## A take of `n` (not the one played last, when there are several) and the pitch for it.
func _take(n: String) -> AudioStream:
	var takes: Array = _takes.get(n, [])
	if takes.size() <= 1:
		return _streams.get(n)
	var k := _rng.randi() % takes.size()
	if k == int(_last_take.get(n, -1)):
		k = (k + 1) % takes.size()
	_last_take[n] = k
	return takes[k]


func _spread(n: String, pitch: float) -> float:
	var w: float = rule_of(n)[2]
	return pitch * (1.0 + _rng.randf_range(-w, w)) if w > 0.0 else pitch


## A little louder or quieter each time (LEVEL_SPREAD), in dB; 0 for every other sound.
func _loudness(n: String) -> float:
	var w: float = LEVEL_SPREAD.get(n, 0.0)
	return _rng.randf_range(-w, w) if w > 0.0 else 0.0


## A one-shot with no place (the player's own car, a cue): SHOTS name, dB on top of its level,
## pitch, bus. Returns the selected pool slot, or -1 when skipped.
func play(n: String, gain_db := 0.0, pitch := 1.0, bus := &"SFX", from := 0.0) -> int:
	_spoke = Engine.get_process_frames()
	if not _known(n) or _silent:
		return -1
	for i in _pool2.size():
		if not _pool2[i].playing:
			_voice2[i] = ""
	var i := pick_voice(_voice2, _started2, n)
	if i < 0:
		return -1
	if i == _impact_voice:
		_impact_voice = -1
	var p := _pool2[i]
	p.stream = _take(n)
	p.bus = bus
	p.volume_db = float(SHOTS[n]) + gain_db + _loudness(n)
	p.pitch_scale = _spread(n, pitch)
	p.play(from)
	_voice2[i] = n
	_started2[i] = _t
	return i


## A positional one-shot: skipped out of reach; a free voice, or the farthest busy
## one if the new sound is nearer (the cap on voices).
func _play3(n: String, at: Vector3, gain_db: float) -> bool:
	if not _known(n) or _silent:
		return false
	var ear := focus + Vector3.UP * LISTENER_UP
	var d := at.distance_to(ear)
	if d > REACH * 0.95:
		return false
	var pick: AudioStreamPlayer3D = null
	# Tiered stone cracks can overlap at the fence feedback cadence. Reuse a stone voice at its limit.
	if n == "smash_stone":
		var takes: Array = _takes.get(n, [])  # any take counts, or four takes would mean eight voices
		var limit: int = rule_of(n)[1]
		var playing := 0
		for p in _pool3:
			if p.playing and p.stream in takes:
				playing += 1
				if pick == null or p.get_playback_position() > pick.get_playback_position():
					pick = p  # the oldest one
		if playing < limit:
			pick = null
	var far := d
	if pick == null:
		for p in _pool3:
			if not p.playing:
				pick = p
				break
			var dp := p.global_position.distance_to(ear)
			if dp > far:
				far = dp
				pick = p
	if pick == null:
		return false
	var stream := _take(n)
	if stream == null:
		return false
	pick.stop()
	pick.stream = stream
	pick.global_position = at
	pick.volume_db = float(SHOTS[n]) + gain_db + _loudness(n)
	pick.pitch_scale = _spread(n, 1.0)
	pick.play()
	return true


## The loudest peak (dBFS) of each bus in the last mix, for the meters (--bench,
## --sound-check). Needs an audio device: headless runs read -200.
static func bus_peaks() -> Dictionary:
	var out := {}
	for bus in ["Master", "Music", "SFX", "Ambience", "Voice"]:
		var i := AudioServer.get_bus_index(bus)
		out[bus] = maxf(AudioServer.get_bus_peak_volume_left_db(i, 0), AudioServer.get_bus_peak_volume_right_db(i, 0))
	return out


## --sound-check: plays every one-shot in turn (the positional ones 15 m from the
## listener's spot, as a horn across the street) and prints the loudest peak per bus
## while it sounds, over whatever the beds and the radio are doing. Then quits.
func sound_check() -> void:
	var tree := get_tree()
	await tree.create_timer(2.0).timeout
	print("sound check: the beds alone, then each one-shot; peaks in dBFS (radio on Music, beds on Ambience)")
	await _meter("(beds and engine idling)", 2.0)
	for n in SHOTS:
		var at := focus + Vector3(15.0, 0.0, 0.0)
		if n in ["tram_bell", "horn", "horn_double", "traffic_brake_short", "pigeons", "tram_creak", "old_tram_bell", "loud_rev",
				"train_rumble", "train_bridge", "train_horn", "station_gong"]:
			_play3(n, at, 0.0)
		elif n in ["birds_a", "birds_b", "siren_far", "dog_far", "church_bell"]:
			play(n, 0.0, 1.0, &"Ambience")
		else:
			play(n, 0.0)
		await _meter(n, minf(_streams[n].get_length() + 0.2, 3.0))
	tree.quit()


func _meter(label: String, seconds: float) -> void:
	var top := {"Master": -200.0, "Music": -200.0, "SFX": -200.0, "Ambience": -200.0}
	var t := 0.0
	while t < seconds:
		await get_tree().process_frame
		t += get_process_delta_time()
		var p := bus_peaks()
		for bus in top:
			top[bus] = maxf(top[bus], p[bus])
	print("  %-26s Master %6.1f  Music %6.1f  SFX %6.1f  Ambience %6.1f" % [label, top["Master"], top["Music"], top["SFX"], top["Ambience"]])


# --- loop 3g-1: the police (loop 3g-2: their own sounds) -------------------------------------
# The two-tone siren, the whoop, the megaphone chirp, the whistle, the stamp, the scribble and
# the clamp's clank from tools/make_sfx.py (police.md section 10; 3g-1 borrowed the far siren,
# the tram bell and the soft knock). The escape's chord is still the tram bell, pitched.

var _siren_voice: AudioStreamPlayer3D
var _scene_voice: AudioStreamPlayer3D
var _meet_warning_voice: AudioStreamPlayer3D


## The meet's warning owns a short-lived loop beside the chase mix. Vector3.INF stops it.
func meet_warning_siren(at: Vector3) -> void:
	if at == Vector3.INF:
		if _meet_warning_voice != null:
			_meet_warning_voice.stop()
		return
	if _silent or not _streams.has(SIREN):
		return
	if _meet_warning_voice == null:
		_meet_warning_voice = _positional_voice()
		_meet_warning_voice.stream = _streams[SIREN]
		_meet_warning_voice.volume_db = SIREN_DB
	_meet_warning_voice.global_position = at
	if not _meet_warning_voice.playing:
		_meet_warning_voice.play()


## The siren on the nearest chaser: one positional voice of the six (taken like a one-shot's,
## the farthest busy one if none is free), following `at`; Vector3.INF stops it.
func police_siren(at: Vector3) -> void:
	if _silent or _pool3.is_empty():
		return
	if at == Vector3.INF:
		if _siren_voice != null and _siren_voice.stream == _streams.get(SIREN):
			_siren_voice.stop()
		_siren_voice = null
		return
	if _siren_voice == null or _siren_voice.stream != _streams.get(SIREN):
		var ear := focus + Vector3.UP * LISTENER_UP
		var far := -1.0
		for p in _pool3:
			if not p.playing:
				_siren_voice = p
				break
			var dp := p.global_position.distance_to(ear)
			if dp > far:
				far = dp
				_siren_voice = p
		_siren_voice.stop()
		_siren_voice.stream = _streams.get(SIREN)
		_siren_voice.volume_db = SIREN_DB
		_siren_voice.pitch_scale = 1.0
	_siren_voice.global_position = at
	if not _siren_voice.playing:
		_siren_voice.play()

## The crash scene's siren (crash_scenes.gd): a voice of its own at `at`, Vector3.INF stops it.
func scene_siren(at: Vector3) -> void:
	if _silent or _pool3.is_empty():
		return
	if at == Vector3.INF:
		if _scene_voice != null and _scene_voice.stream == _streams.get(SIREN):
			_scene_voice.stop()
		_scene_voice = null
		return
	if _scene_voice == null or _scene_voice.stream != _streams.get(SIREN):
		var ear := focus + Vector3.UP * LISTENER_UP
		var far := -1.0
		for p in _pool3:
			if p == _siren_voice:
				continue
			if not p.playing:
				_scene_voice = p
				break
			var dp := p.global_position.distance_to(ear)
			if dp > far:
				far = dp
				_scene_voice = p
		if _scene_voice == null:
			return
		_scene_voice.stop()
		_scene_voice.stream = _streams.get(SIREN)
		_scene_voice.volume_db = SCENE_SIREN_DB
		_scene_voice.pitch_scale = 1.0
	_scene_voice.global_position = at
	if not _scene_voice.playing:
		_scene_voice.play()


## Road life (road_life.gd): the ambulance's siren at `at` (`fire`: the fire engine's wail
## instead; `patrol`: the police's two tones, for a chase of someone else), a voice of its own (never
## the player's chase's or the crash scene's); Vector3.INF stops it.
var _amb_voice: AudioStreamPlayer3D


func ambulance_siren(at: Vector3, fire := false, patrol := false) -> void:
	if _silent or _pool3.is_empty():
		return
	# (Any one-shot may take a voice, and so may the other two police sirens with this same stream.)
	var held := _amb_voice != null and _amb_voice != _siren_voice and _amb_voice != _scene_voice \
			and _amb_voice.stream in [_streams.get(AMB_SIREN), _streams.get(FIRE_SIREN), _streams.get(SIREN)]
	if at == Vector3.INF:
		if held:
			_amb_voice.stop()
		_amb_voice = null
		return
	var want: AudioStream = _streams.get(SIREN if patrol else FIRE_SIREN if fire else AMB_SIREN)
	if not held or _amb_voice.stream != want:
		var ear := focus + Vector3.UP * LISTENER_UP
		var far := -1.0
		if held:
			_amb_voice.stop()
		_amb_voice = null
		for p in _pool3:
			if p == _siren_voice or p == _scene_voice:
				continue
			if not p.playing:
				_amb_voice = p
				break
			var dp := p.global_position.distance_to(ear)
			if dp > far:
				far = dp
				_amb_voice = p
		if _amb_voice == null:
			return
		_amb_voice.stop()
		_amb_voice.stream = want
		_amb_voice.volume_db = AMB_SIREN_DB
		_amb_voice.pitch_scale = 1.0
	_amb_voice.global_position = at
	if not _amb_voice.playing:
		_amb_voice.play()


## A police cue (2D): "whoop" (a unit warns or joins), "megaphone" (before its line), "whistle"
## (the lizak, a city guard), "stamp" (the end of a caution), "scribble" (the clamp's
## countdown), "clank" (the clamp on and off), "chord" (escaped).
func police_cue(kind: String) -> void:
	match kind:
		"whoop":
			play("police_whoop", 0.0, 1.0)
		"megaphone", "whistle", "stamp", "scribble", "clank":
			play(kind, 0.0, 1.0)
		"chord":
			play("tram_bell", -6.0, 1.5)


## Voices playing now (loops and one-shots), for the perf overlay.
func voices() -> int:
	var n := 0
	for p in _loops.values():
		n += int(p.playing)
	for p in _pool2:
		n += int(p.playing)
	for p in _pool3:
		n += int(p.playing)
	return n
