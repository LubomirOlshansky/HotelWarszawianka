extends SceneTree
## Checks the sound effects from tools/make_sfx.py as imported: the loops are seamless
## Forward loops (begin 0, end = the full length) with no jump in the decoded audio
## across the loop point (the step at the seam against the typical step elsewhere,
## like check_radio.gd), and the one-shots don't loop; each vehicle mode (sfx.gd `speaks`) plays
## only its own loops (no car engine on the bike, in a room or the helicopter). Also prints each file's
## import format and length. The one-shot door (sound engine step 2): every SHOTS and UI file
## exists, every rule names a SHOTS sound, a voice is picked by the rules (a low sound never cuts
## a more important one, a sound keeps to its voice limit), and no script but sfx.gd makes its own
## player for a file under res://audio/ui or res://audio/sfx. Fix 4 (2026-12-10): a scene's hold
## (kebab_stand_ui.gd `hold_world`, the padel court) fades the world's buses and the radio out and
## brings them back, overlapping holds (two counters, the title's, a double let-go) end loud, and
## the scene's own sounds sit on buses the hold leaves alone. Fence v2 (PR #1801): smash_stone stays a
## small mono one-shot (under STONE_BYTES), and at its two-voice limit a stone crack restarts a stone voice, never an AI horn's, and
## never touches the 2D voices (the nitro, the player's horn).
## The hits heard in a row (2026-12-24): four different takes each, made again byte for byte by
## tools/make_sfx.py, never the same one twice in a row.
## A kit button ticks once a press, not when the press sounded by itself, never in Promo Mode.
##   godot --headless --path game --script res://tools/check_sfx.gd

## Loop MW-5: club_leak and busker are the city sounds' loops (city_sounds.gd); loop MW-3: crowd_murmur and
## steps_guitar the crowds' (crowds.gd); traffic_car, traffic_bus and traffic_tram the traffic's
## (traffic_sounds.gd).
const Sfx := preload("res://scripts/sfx.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const StreetMeet := preload("res://scripts/street_meet.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const Feedback := CollideRules.Feedback
const KebabStandUi := preload("res://scripts/kebab_stand_ui.gd")
const PadelMatch := preload("res://scripts/padel_match.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Weather := preload("res://scripts/weather.gd")

signal wiper_motion(duration: float, elapsed: float, knock: bool)
## The padel court of `_scene_hold`, freed at the very end.
var _court: Node
## `_stone`'s live sfx, its voices stopped, freed at the very end (the audio server lets go of their
## playbacks on a later frame, quiet_quit.gd).
var _stone_sfx: Node
## The buses a scene hold turns down (the world's): engine, tyres, rotor and horns; beds and traffic; clips.
const WORLD_BUSES := ["SFX", "Ambience", "Voice"]
## smash_stone.wav's ceiling: 0.34 s of 16-bit 22.05 kHz mono is 15 KB; a stereo or longer file is over.
const STONE_BYTES := 40000
const LOOPS := ["engine_idle", "engine_mid", "engine_high", "tyre_roll", "tyre_wet", "tyre_squeal", "rotor",
		"city_day", "city_night", "rain", "police_siren", "ambulance_siren", "fire_siren", "club_leak", "busker", "crowd_murmur", "fountain_water", "steps_guitar",
		"queue_chatter", "amb_river", "amb_park", "amb_square", "amb_yard", "fan_chant", "gong_bowls", "techno_thump",
		"jazz_trio", "bike_roll", "bike_freewheel", "lift_hum", "pub_room", "traffic_car", "traffic_bus", "traffic_tram",
		"boat_nitro_loop", "truck_idle", "truck_pull", "toilet_rattle", "toilet_feet", "cabin_rain"]


func _initialize() -> void:
	await process_frame  # the padel court (fix 4) needs the root's viewport in the tree
	var ok := true
	var dir := DirAccess.open("res://audio/sfx")
	var names: Array[String] = []
	for f in dir.get_files():
		if f.ends_with(".wav"):
			names.append(f.get_basename())
	names.sort()
	# Night meet A4: every moment the race plays is a file with a level and a rule (audit, 21 Dec).
	for n: String in StreetMeet.MOMENT_SFX.values():
		if not n in names or not Sfx.SHOTS.has(n) or not Sfx.SHOT_RULES.has(n):
			ok = false
			print("FAIL: night meet moment %s needs res://audio/sfx/%s.wav, a SHOTS level and a SHOT_RULES row" % [n, n])
	for n in names:
		var s: AudioStreamWAV = load("res://audio/sfx/%s.wav" % n)
		var frames := int(round(s.get_length() * s.mix_rate))
		var line := "%s: format %d, %d Hz, %s, loop mode %d, begin %d, end %d (%d frames, %.2f s)" % [
				n, s.format, s.mix_rate, "stereo" if s.stereo else "mono", s.loop_mode, s.loop_begin, s.loop_end, frames, s.get_length()]
		if n in LOOPS:
			if s.loop_mode != AudioStreamWAV.LOOP_FORWARD or s.loop_begin != 0 or s.loop_end != frames:
				ok = false
				line += "  <-- NOT a full forward loop"
			elif s.format != AudioStreamWAV.FORMAT_QOA:
				ok = false
				line += "  <-- not QOA"
			else:
				var r := _seam(s)
				line += "\n    " + r[1]
				ok = ok and r[0]
		elif s.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			ok = false
			line += "  <-- a one-shot that loops"
		print(line)
	# Every vehicle swap silences what does not belong (PT 2026-11-08: on the coffee run's bike the
	# car's engine kept on): [engine, car tyres, bike] per sfx.gd mode, and nothing in the helicopter.
	var want := {"car": [true, true, false], "bike": [false, false, true], "boat": [true, false, false],
			"electric": [false, false, false], "foot": [false, false, false]}
	for m in want:
		for heli in [false, true]:
			var got: Array[bool] = Sfx.speaks(m, heli)
			var exp: Array = [false, false, false] if heli else want[m]
			if got != exp:
				ok = false
				print("mode %s%s: speaks %s, want %s  <-- wrong loops" % [m, " (heli)" if heli else "", got, exp])
	for line in await _ticks():
		ok = false
		print("  PROBLEM: " + line)
	var problems := _door() + _scene_hold() + _drive_feel() + _cabin_weather() + _varied() + _stone() + _traffic_brake()
	await process_frame  # QuietQuit is installed deferred by Sfx.setup().
	for line in problems + _impact_voice():
		ok = false
		print("  PROBLEM: " + line)
	if _court != null:
		_court.free()
	if _stone_sfx != null:
		_stone_sfx.free()
	for _i in 5:
		await process_frame
	print("sfx: %d files, %s" % [names.size(), "OK" if ok else "PROBLEM"])
	quit(0 if ok else 1)


func _traffic_brake() -> Array[String]:
	var out: Array[String] = []
	var sfx := Sfx.new()
	root.add_child(sfx)
	sfx.setup({})
	var name := "traffic_brake_short"
	var stream: AudioStreamWAV = sfx._streams[name]
	if stream == null or stream.get_length() < 0.18 or stream.get_length() > 0.30 \
			or stream.loop_mode != AudioStreamWAV.LOOP_DISABLED or Sfx.SHOTS[name] != -20.0 \
			or Sfx.rule_of(name)[1] != 1:
		out.append("traffic skid: expected one 0.18–0.30 s one-shot at -20 dB")
	sfx._silent = false  # Exercise the shared positional voices with the dummy driver.
	if sfx.try_traffic_brake(Vector3(0.0, 6.0, 0.0)) or not sfx.try_traffic_brake(Vector3.ZERO):
		out.append("traffic skid: a different deck played or spent the shared cooldown")
	sfx._t += 2.99
	if sfx.try_traffic_brake(Vector3(3.0, 0.0, 0.0)):
		out.append("traffic skid: another driver bypassed the shared cooldown")
	sfx._t += 0.02
	if sfx.try_traffic_brake(Vector3(3.0, 0.0, 0.0)):
		out.append("traffic skid: overlapping positional voices bypassed the one-voice cap")
	for voice in sfx._pool3:
		voice.stop()
	if not sfx.try_traffic_brake(Vector3(3.0, 0.0, 0.0)):
		out.append("traffic skid: the shared cooldown lasted more than three seconds")
	sfx.free()
	return out


## The real pooled player must replace its preceding impact even when the sample changes.
func _impact_voice() -> Array[String]:
	var out: Array[String] = []
	var sfx := Sfx.new()
	root.add_child(sfx)
	var car := preload("res://scripts/car.gd").new()
	sfx.car = car
	sfx.setup({})
	sfx._silent = false
	var sounds: Array[String] = ["thump_soft", "thump_hard", "crash", "crash"]
	var last_db := -INF
	for tier: Feedback in [Feedback.TAP, Feedback.KNOCK, Feedback.CRASH, Feedback.BIG]:
		sfx.impact(CollideRules.FEEDBACK[tier])
		var voice := sfx._impact_voice
		if voice < 0:
			out.append("impact tier %d took no voice" % tier)
			continue
		var player := sfx._pool2[voice]
		var row: Dictionary = CollideRules.FEEDBACK[tier]
		var sound := sounds[tier - 1]
		var spread: float = Sfx.rule_of(sound)[2]
		# The tier's own level, give or take the sound's LEVEL_SPREAD (repeated hits vary, #2021);
		# the tiers rise by their set level, not by this play's random share.
		var want_db := float(Sfx.SHOTS[sound]) + float(row["db"])
		if sfx._voice2[voice] != sound or absf(player.volume_db - want_db) > float(Sfx.LEVEL_SPREAD.get(sound, 0.0)) + 0.001 \
				or absf(player.pitch_scale / float(row["pitch"]) - 1.0) > spread + 0.001 or want_db <= last_db:
			out.append("impact tier %d used unexpected sample, gain or pitch" % tier)
		last_db = want_db
		if sfx.voices() != 1:
			out.append("impact tier %d left %d voices playing" % [tier, sfx.voices()])
	# The nitro's whoosh is wired by setup() itself, off the car's own signal (not by main.gd).
	sfx.focus = Vector3.ZERO
	root.add_child(car)
	car.nitro_started.emit()
	if not sfx._pool3.any(func(p: AudioStreamPlayer3D) -> bool: return p.playing and p.stream in sfx._takes["nitro_whoosh"]):
		out.append("the car's nitro lit and no whoosh was played (Sfx.setup wires it)")
	root.remove_child(car)
	car.free()
	# QuietQuit drains the dummy audio mixer at tree exit.
	return out


## Fix 4: each world bus's level (dB) as the mixer sets it, less its own and the player's.
func _held_db(bus: String) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)) - float(Sfx.BUSES[bus]) - float(Sfx.user_db[bus])


## Fix 4: is the world quiet (`quiet`) or as it was: the world buses and the radio at -60 or 0 dB.
func _world(quiet: bool, what: String, out: Array[String]) -> void:
	var want := -60.0 if quiet else 0.0
	for bus: String in WORLD_BUSES:
		if absf(_held_db(bus) - want) > 0.05:
			out.append("%s: %s bus at %+.1f dB (want %+.1f)" % [what, bus, _held_db(bus), want])
	if absf(Sfx.mix_db("radio") - want) > 0.05:
		out.append("%s: the radio at %+.1f dB (want %+.1f)" % [what, Sfx.mix_db("radio"), want])
	if Sfx.scene_held() != quiet:
		out.append("%s: scene_held %s (want %s)" % [what, Sfx.scene_held(), quiet])


## Fix 4 (F: at Kemal's tasting the city, the engine and the radio played on): the stand's hold, the
## padel court's, overlapping and doubled let-gos, and the title's hold beside a scene's.
func _scene_hold() -> Array[String]:
	var out: Array[String] = []
	Sfx.setup_buses()
	Sfx.set_levels(1.0, 1.0, 1.0)
	# The engine, tyres and rotor, the beds and the traffic ride the buses the hold turns down.
	for n in ["engine_idle", "engine_mid", "engine_high", "tyre_roll", "rotor", "city_day", "city_night", "rain"]:
		if not str(Sfx.LOOPS[n][0]) in WORLD_BUSES:
			out.append("loop %s is on %s, which a scene hold leaves loud" % [n, Sfx.LOOPS[n][0]])
	# A stand's hold: a fade (half way after half its time), then quiet; the let-go brings all back.
	var down := float(Sfx.DUCKS["scene_sfx"][2])
	var up := float(Sfx.DUCKS["scene_sfx"][3])
	KebabStandUi.hold_world(true, null, null, Callable())
	Sfx.mix_step(down * 0.5)
	Sfx.apply_buses()
	if absf(_held_db("SFX") + 30.0) > 0.5:
		out.append("stand hold: SFX at %+.1f dB half way into the fade (want -30: a fade, not a cut)" % _held_db("SFX"))
	Sfx.mix_step(down)
	Sfx.apply_buses()
	_world(true, "stand hold", out)
	KebabStandUi.hold_world(false, null, null, Callable())
	Sfx.mix_step(up)
	Sfx.apply_buses()
	_world(false, "stand let go", out)
	# Two counters at once: the first to go leaves the world quiet, the second brings it back; a
	# second let-go of the same one (tajny_klient.gd lets go twice on a drop) changes nothing.
	var a := KebabStandUi.new()
	var b := KebabStandUi.new()
	a.hold(null, null, Callable())
	b.hold(null, null, Callable())
	a.release()
	a.release()
	Sfx.mix_step(up)
	Sfx.apply_buses()
	_world(true, "two counters, one let go", out)
	b.release()
	Sfx.mix_step(up)
	Sfx.apply_buses()
	_world(false, "two counters, both let go", out)
	a.free()
	b.free()
	# The static hold doubled and let go twice, then held under the title's hold, which ends first.
	KebabStandUi.hold_world(true, null, null, Callable())
	KebabStandUi.hold_world(true, null, null, Callable())
	KebabStandUi.hold_world(false, null, null, Callable())
	KebabStandUi.hold_world(false, null, null, Callable())
	Sfx.mix_step(up)
	Sfx.apply_buses()
	_world(false, "a doubled hold let go twice", out)
	Sfx.world_hold(true)
	KebabStandUi.hold_world(true, null, null, Callable())
	Sfx.world_hold(false)
	Sfx.mix_step(down)
	Sfx.apply_buses()
	_world(true, "the title let go under a stand", out)
	KebabStandUi.hold_world(false, null, null, Callable())
	Sfx.mix_step(up)
	Sfx.apply_buses()
	_world(false, "the stand let go after the title", out)
	for bus: String in WORLD_BUSES:
		if AudioServer.is_bus_mute(AudioServer.get_bus_index(bus)):
			out.append("title then stand: %s still muted" % bus)
	# The padel court (main.gd _enter_padel): the engine, the rotor (its heli is stopped mid-spin),
	# the beds and the horns fade out, the court's own hits and crowd (the Scene bus) and its music
	# (Music, not the radio) stay; leaving brings the world back.
	var court := PadelMatch.new()
	root.add_child(court)
	# The court's music and crowd don't start in the check (enter plays them only with `_music`): a
	# playback stopped just before the quit can outlive the audio server ("leaked at exit", see
	# quiet_quit.gd). Their buses are still read below.
	court.call("_build")
	court.set("_music", null)
	court.enter({"howto": true})
	Sfx.mix_step(down)
	Sfx.apply_buses()
	_world(true, "padel inside", out)
	for p in court.find_children("", "AudioStreamPlayer", false, false):
		var bus := str((p as AudioStreamPlayer).bus)
		if bus in WORLD_BUSES:
			out.append("padel: a player of the court's on %s, which the hold turns down" % bus)
	if absf(_held_db("Scene")) > 0.05 or absf(Sfx.mix_db("Music")) > 0.05:
		out.append("padel: the court's own buses turned down (Scene %+.1f, Music %+.1f)" % [_held_db("Scene"), Sfx.mix_db("Music")])
	# Mid-match the first ✕ only warns (PR #1457, build 20 T2); the second one leaves the court.
	court.leave()
	court.leave()
	Sfx.mix_step(up)
	Sfx.apply_buses()
	_world(false, "padel left", out)
	_court = court  # freed at the end, after the audio thread let go of its playbacks
	Sfx.mix_reset()
	Sfx.apply_buses()
	return out


## Decodes the last second, the seam and the first second after it.
func _seam(s: AudioStreamWAV) -> Array:
	var pb: AudioStreamPlayback = s.instantiate_playback()
	if not pb.has_method("mix_audio"):
		return [true, "(no mix_audio in this build; decode check skipped)"]
	var span := minf(1.0, s.get_length() * 0.45)
	pb.start(s.get_length() - span)
	var buf: PackedVector2Array = pb.call("mix_audio", 1.0, int(s.mix_rate * span * 2.0))
	var steps := PackedFloat32Array()
	for i in range(1, buf.size()):
		steps.append((buf[i] - buf[i - 1]).length())
	var sorted := steps.duplicate()
	sorted.sort()
	var p99 := sorted[int(sorted.size() * 0.999)]
	var seam_at := int(s.mix_rate * span)
	var near := 0.0
	for i in range(seam_at - 64, seam_at + 64):
		if i > 0 and i < buf.size():
			near = maxf(near, (buf[i] - buf[i - 1]).length())
	var silent := 0
	var run := 0
	for v in buf:
		run = run + 1 if v.length() < 0.0005 else 0
		silent = maxi(silent, run)
	var good := near <= p99 * 1.5 + 0.01 and silent <= 64
	return [good, "seam window max step %.4f, 99.9th pct step %.4f, longest near-silent run %d samples, loops %d%s" % [
			near, p99, silent, pb.get_loop_count(), "" if good else "  <-- seam jump or gap"]]


func _ticks() -> Array[String]:
	var out: Array[String] = []
	UiKit.press_sound = Sfx.tap
	for row: Array in [["a plain kit button", false, false, 1], ["a button with its own sound", true, false, 0],
			["a silent button", false, true, 0]]:
		var b := Button.new()
		root.add_child(b)
		for _twice in 2:  # a button is dressed again when its state changes
			UiKit.style_button(b, UiKit.Kind.PRIMARY, 1.0)
		if row[1]:
			b.pressed.connect(func() -> void: Sfx.ui("blip"))
		if row[2]:
			b.set_meta("silent", true)
		var before := Sfx.taps
		b.pressed.emit()
		await process_frame
		if Sfx.taps - before != int(row[3]):
			out.append("%s ticked %d times, not %d" % [row[0], Sfx.taps - before, row[3]])
		b.free()
	return out


## The one-shot door's tables and rules; the problems found.
func _door() -> Array[String]:
	var out: Array[String] = []
	for n: String in Sfx.SHOTS:
		if not ResourceLoader.exists(Sfx.DIR + n + ".wav"):
			out.append("SHOTS names %s but %s%s.wav is missing" % [n, Sfx.DIR, n])
	for n: String in Sfx.UI:
		if not ResourceLoader.exists(String(Sfx.UI[n][0])):
			out.append("UI names %s but %s is missing" % [n, Sfx.UI[n][0]])
	for n: String in Sfx.SHOT_RULES:
		var r: Array = Sfx.SHOT_RULES[n]
		if not Sfx.SHOTS.has(n):
			out.append("SHOT_RULES has %s, which is not in SHOTS" % n)
		if r.size() != 3 or int(r[0]) < Sfx.LOW or int(r[0]) > Sfx.HIGH or int(r[1]) < 1 or float(r[2]) < 0.0 or float(r[2]) > 0.2:
			out.append("SHOT_RULES %s is %s (want [priority, voices >= 1, spread 0..0.2])" % [n, r])
	if Sfx.SHOTS.get("smash_stone") != -12.0 or Sfx.SHOT_RULES.get("smash_stone") != [Sfx.NORMAL, 2, 0.08]:
		out.append("smash_stone needs -12 dB, NORMAL priority, two voices and 0.08 pitch spread")
	elif ResourceLoader.exists(Sfx.DIR + "smash_stone.wav"):
		var stone: AudioStreamWAV = load(Sfx.DIR + "smash_stone.wav")
		if stone.stereo or stone.get_length() <= 0.0 or stone.get_length() > 0.4:
			out.append("smash_stone needs a short mono crack and grit tail")
		var bytes := FileAccess.get_file_as_bytes(Sfx.DIR + "smash_stone.wav").size()
		if bytes <= 0 or bytes > STONE_BYTES:
			out.append("smash_stone.wav is %d bytes (want under %d)" % [bytes, STONE_BYTES])
	# Six voices: a free one first; full of scribbles a crash takes the oldest; full of crashes and
	# knocks a scribble gets none; a second crash starts the first again (its limit is one voice).
	var free: Array[String] = ["coin", "", "", "", "", ""]
	var t: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	if Sfx.pick_voice(free, t, "crash") != 1:
		out.append("pick_voice: a free voice was not taken first")
	var low: Array[String] = ["scribble", "jar_clink", "birds_a", "dog_far", "coin", "thump_hard"]
	var t2: Array[float] = [5.0, 2.0, 3.0, 4.0, 1.0, 0.5]
	if Sfx.pick_voice(low, t2, "crash") != 1:
		out.append("pick_voice: a crash over a full pool took voice %d (want 1, the oldest low sound)" % Sfx.pick_voice(low, t2, "crash"))
	var high: Array[String] = ["crash", "thump_hard", "clang", "megaphone", "police_whoop", "jar_break"]
	if Sfx.pick_voice(high, t2, "scribble") != -1 or Sfx.pick_voice(high, t2, "coin") != -1:
		out.append("pick_voice: a low sound cut an important one")
	if Sfx.pick_voice(high, t2, "crash") != 0:
		out.append("pick_voice: a second crash did not restart the first")
	var coins: Array[String] = ["coin", "coin", "", "", "", ""]
	var t3: Array[float] = [2.0, 1.0, 0.0, 0.0, 0.0, 0.0]
	if Sfx.pick_voice(coins, t3, "coin") != 1:
		out.append("pick_voice: a third coin did not restart the oldest of its two voices")
	_private_players("res://scripts", out)
	return out


## The repeated hits (sfx.gd LEVEL_SPREAD): each has MAX_TAKES different takes, tools/make_sfx.py makes
## every one of them again byte for byte, and the same take never plays twice in a row.
func _varied() -> Array[String]:
	var out: Array[String] = []
	var varied: Array = Sfx.LEVEL_SPREAD.keys() + [Sfx.WIPER_RUB]
	var tool_py := ProjectSettings.globalize_path("res://").path_join("../tools/make_sfx.py").simplify_path()
	var tmp := OS.get_temp_dir().path_join("check_sfx_takes_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(tmp)
	var log: Array = []
	var code := OS.execute("python3", ["-I", tool_py, tmp, "--only=" + ",".join(varied)], log, true)
	if code != 0:
		out.append("python3 -I tools/make_sfx.py DIR --only=... failed (%d): %s" % [code, log])
	var sfx := Sfx.new()
	root.add_child(sfx)
	sfx.setup({})
	for n: String in varied:
		var seen := {}
		for k in range(1, Sfx.MAX_TAKES + 1):
			var f := n + (".wav" if k == 1 else "_%d.wav" % k)
			var shipped := FileAccess.get_file_as_bytes(Sfx.DIR + f)
			var made := tmp.path_join(f)
			if shipped.is_empty() or FileAccess.get_file_as_bytes(made) != shipped:
				out.append("%s is not what tools/make_sfx.py makes: run it again" % f)
			seen[shipped] = true
			DirAccess.remove_absolute(made)  # only this check's own temp folder
		if seen.size() != Sfx.MAX_TAKES or sfx._takes[n].size() != Sfx.MAX_TAKES:
			out.append("%s has %d different files and %d takes loaded (want %d)" % [n, seen.size(), sfx._takes[n].size(), Sfx.MAX_TAKES])
		var last: AudioStream = null
		for i in 60:
			var take := sfx._take(n)
			if take == last:
				out.append("%s played the same take twice in a row" % n)
				break
			last = take
	DirAccess.remove_absolute(tmp)
	sfx.free()
	return out


## Fence v2: smash_stone's voice limit only ever takes back its own voices, whichever take they play.
func _stone() -> Array[String]:
	var out: Array[String] = []
	# The voices, live: the pools play headless once the sfx is not silent.
	var sfx := Sfx.new()
	root.add_child(sfx)
	sfx.setup({})
	sfx._silent = false
	sfx.focus = Vector3.ZERO
	sfx.play("nitro_whoosh")
	sfx.play("horn_player")
	sfx.play_at("horn", Vector3(10, 0, 0))
	sfx.play_at("horn_double", Vector3(12, 0, 0))
	for i in 6:
		sfx.play_at("smash_stone", Vector3(3 + i, 0, 0))
	var stones := 0
	var horns := 0
	for p in sfx._pool3:
		if p.playing and p.stream in sfx._takes["smash_stone"]:
			stones += 1
		elif p.playing and (p.stream in sfx._takes["horn"] or p.stream in sfx._takes["horn_double"]):
			horns += 1
	var twod: Array[String] = []
	for i in sfx._pool2.size():
		if sfx._pool2[i].playing:
			twod.append(sfx._voice2[i])
	twod.sort()
	if stones != int(Sfx.rule_of("smash_stone")[1]) or horns != 2:
		out.append("six stone cracks left %d stone voices and %d of 2 AI horns playing" % [stones, horns])
	if twod != ["horn_player", "nitro_whoosh"]:
		out.append("stone cracks touched the 2D voices: %s (want the horn and the nitro)" % [twod])
	for p in sfx._pool2:
		p.stop()
	for p in sfx._pool3:
		p.stop()
	OS.delay_msec(250)  # the mix thread takes them off its list (quiet_quit.gd QUIET_MS); a later frame frees them
	_stone_sfx = sfx
	return out


func _private_players(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for d in dir.get_directories():
		_private_players(dir_path + "/" + d, out)
	for f in dir.get_files():
		# The radio owns its tuning static and the two padel courts their own bed (venues keep their sound).
		if not f.ends_with(".gd") or f in ["sfx.gd", "city_sounds.gd", "traffic_sounds.gd", "radio.gd", "padel_match.gd", "sound3d.gd"]:
			continue
		var n := 0
		for line in FileAccess.get_file_as_string(dir_path + "/" + f).split("\n"):
			n += 1
			if line.strip_edges().begins_with("#"):
				continue
			if line.contains("res://audio/ui/") or line.contains("res://audio/sfx/"):
				out.append("%s/%s:%d loads a sound file itself: use Sfx.ui(name), sfx.play(name) or sfx.play_at(name, at)" % [dir_path, f, n])
			# The feedback set (hud.gd `cue`): every name asked for is an interface sound.
			var at := line.find(".cue(\"")
			if at >= 0:
				var name := line.substr(at + 6).get_slice("\"", 0)
				if not Sfx.UI.has(name):
					out.append("%s/%s:%d cues \"%s\", which is not in Sfx.UI" % [dir_path, f, n, name])


## Build 20 (F 2026-12-08): B20-16 "the engine at max rpm on long straights is grating, never lets
## up" and B20-15 "a hiss while driving". Every car cruises flat out under the high loop (the box
## fits its top speed, the nitro's too), a steady cruise eases the held throttle's load off and a
## push brings it back, and the tyres' roll stays under its cap at any speed.
func _drive_feel() -> Array[String]:
	var out: Array[String] = []
	# Run the live gearbox through a boost and back. At steady speed it reuses the same thresholds.
	var car := preload("res://scripts/car.gd").new()
	var sfx := Sfx.new()
	root.add_child(sfx)
	sfx.car = car
	sfx.setup({})
	for boost: bool in [false, true, false]:
		car.nitro_on = boost
		car.forward_speed = car.top_speed()
		sfx._engine(0.1, 0.0)
		var gears := sfx._gears
		for i in 30:
			sfx._engine(0.1, 0.0)
		if not is_same(gears, sfx._gears) or gears != Sfx.gear_tops(car.top_speed()):
			out.append("the gearbox did not keep the thresholds for %.1f m/s" % car.top_speed())
		if absf(sfx._rpm - Sfx.cruise_rpm(car.top_speed(), car.top_speed())) > 1.0:
			out.append("live cruise at %.1f m/s with nitro %s reached %.0f rpm" % [car.top_speed(), boost, sfx._rpm])
	out.append_array(_snow_feel(sfx, car))
	sfx.free()
	car.free()
	for top: float in [24.0, 30.0, 30.0 * 1.15, 36.0, 42.0]:
		var rpm := Sfx.cruise_rpm(top, top)
		if rpm < 2400.0 or rpm > 3000.0:
			out.append("a car with a %.1f m/s top cruises flat out at %.0f rpm (want 2400-3000, under the high loop)" % [top, rpm])
	if absf(Sfx.cruise_rpm(30.0, 30.0) - 2738.0) > 20.0:
		out.append("the stock car's cruise moved to %.0f rpm (was 2738)" % Sfx.cruise_rpm(30.0, 30.0))
	if Sfx.cruise_share(0.0) < 0.999 or Sfx.cruise_share(Sfx.CRUISE_AFTER) < 0.999:
		out.append("the engine eases off before CRUISE_AFTER s of steady speed")
	if Sfx.cruise_share(Sfx.CRUISE_AFTER + Sfx.CRUISE_EASE + 0.1) > Sfx.CRUISE_LOAD + 0.001:
		out.append("a long steady cruise keeps the engine at %.2f load" % Sfx.cruise_share(10.0))
	var engine := FileAccess.get_file_as_string("res://scripts/sfx.gd")
	for wire in ["car.throttle * cruise_share(_steady)", "var roll := tyre_levels(v, wet)"]:
		if not engine.contains(wire):
			out.append("sfx.gd _engine lost its wiring: " + wire)
	for v: float in [5.0, 15.0, 28.0, 40.0, 60.0]:
		for wet: float in [0.0, 1.0]:
			var r := Sfx.tyre_levels(v, wet)
			if r.x > Sfx.TYRE_CAP + 1e-4 or r.y > Sfx.TYRE_WET_CAP + 1e-4:
				out.append("tyres at %.0f m/s wet %.0f: %.2f / %.2f over the cap" % [v, wet, r.x, r.y])
	if Sfx.TYRE_PITCH_TOP > 1.0:
		out.append("the tyres' roll pitches up to %.2f (a hiss)" % Sfx.TYRE_PITCH_TOP)
	return out


## Install the same view callback and wiper signal as the game. The dummy
## driver lets us inspect the shared voices, envelopes and view transitions.
func _cabin_weather() -> Array[String]:
	var out: Array[String] = []
	var sfx := Sfx.new()
	var car := preload("res://scripts/car.gd").new()
	var weather := Weather.new()
	var view: Array[int] = [FollowCamera.VIEW_HIGH]
	Sfx.setup_buses()
	root.add_child(sfx)
	sfx.weather = weather
	sfx.car = car
	sfx.setup({}, func() -> int: return view[0], wiper_motion)
	sfx._silent = false
	car.forward_speed = Sfx.TYRE_FULL
	weather.amount = 0.3
	weather.wet = 1.0
	sfx._process(2.0)
	var tyre: AudioStreamPlayer = sfx._loops["tyre_wet"]
	var behind_db := tyre.volume_db
	var behind_pitch := tyre.pitch_scale
	if sfx._level["cabin_rain"] != 0.0 or behind_db <= float(Sfx.LOOPS["tyre_wet"][1]) + linear_to_db(Sfx.TYRE_WET_CAP):
		out.append("Behind must boost wet tyre hiss a little and leave the close rain off")
	view[0] = FollowCamera.VIEW_CABIN
	sfx._process(Sfx.CABIN_FADE * 0.5)
	if Sfx._cabin_mix <= 0.0 or Sfx._cabin_mix >= 1.0:
		out.append("the cabin mix must fade in")
	sfx._process(1.0)
	var drizzle := float(sfx._level["cabin_rain"])
	weather.amount = 1.0
	sfx._process(1.0)
	if drizzle <= 0.0 or float(sfx._level["cabin_rain"]) <= drizzle or tyre.volume_db >= behind_db or tyre.pitch_scale >= behind_pitch:
		out.append("Inside must hear rain by strength and soften wet tyres")
	var duration := 0.37
	wiper_motion.emit(duration, 0.01, true)
	var rub := sfx._voice2.find(Sfx.WIPER_RUB)
	var knock := sfx._voice2.find(Sfx.WIPER_KNOCK)
	if rub < 0 or knock < 0 or not is_equal_approx(sfx._pool2[rub].stream.get_length() / sfx._pool2[rub].pitch_scale, duration):
		out.append("a turn must play both shared voices and fit the rub to its half-stroke")
	weather.amount = 0.0
	sfx._process(Sfx.CABIN_FADE)
	if Sfx._cabin_mix != 1.0:
		out.append("a final wipe must keep its cabin mix")
	wiper_motion.emit(0.0, 0.0, true)
	sfx._process(Sfx.CABIN_FADE * 0.5)
	if Sfx._cabin_mix <= 0.0 or Sfx._cabin_mix >= 1.0:
		out.append("parking dry must fade the cabin mix out")
	view[0] = FollowCamera.VIEW_HIGH
	weather.amount = 1.0
	sfx._process(1.0)
	if Sfx._cabin_mix != 0.0 or not is_equal_approx(tyre.volume_db, behind_db) or sfx._level["cabin_rain"] >= 0.003:
		out.append("Behind must return to its wet tyre mix and silence cabin drops")
	view[0] = FollowCamera.VIEW_CABIN
	weather.season = Weather.SEASON_WINTER
	sfx._process(1.0)
	if Sfx._cabin_mix != 0.0 or sfx._level["cabin_rain"] >= 0.003:
		out.append("winter showers must not start the cabin rain mix")
	sfx.free()
	car.free()
	weather.free()
	return out


## Snow under the tyres (the winter plan v2, part B): the live mix of `_engine` settled at a speed. A
## snowy straight has a soft texture on the wet loop in place of half the asphalt's roar, a slide scrubs over it, the slide
## squeals less than on dry, a hard stop's squeal keeps its floor, a snowy launch revs the engine; none of
## it on a dry road, in another vehicle, or over the wet loop's cap with rain on top.
func _snow_feel(sfx: Sfx, car: Object) -> Array[String]:
	var out: Array[String] = []
	car.nitro_on = false
	var hear := func(v: float, snow: float, slip: float, wet := 0.0, brakes := false, spin := 0.0, what := "car") -> Dictionary:
		car.forward_speed = v
		car.snow = snow
		car.slip = slip
		car.brakes_on = brakes
		car.spin = spin
		sfx.mode = what
		for i in 60:
			sfx._engine(0.1, wet)
		return {"roar": sfx._level["tyre_roll"], "wet": sfx._level["tyre_wet"], "squeal": sfx._level["tyre_squeal"], "rev": sfx._rev}
	var dry: Dictionary = hear.call(14.0, 0.0, 4.2)
	var roll: Dictionary = hear.call(14.0, 1.0, 0.0)
	var slide: Dictionary = hear.call(14.0, 1.0, 4.2)
	if dry.wet > 0.001 or not is_equal_approx(dry.rev, 1.0):
		out.append("a dry road sounds of snow (%.3f, engine x%.3f)" % [dry.wet, dry.rev])
	if roll.wet < 0.1 or roll.wet > Sfx.SNOW_ROLL + 1e-4:
		out.append("a snowy straight's texture is %.3f (0.1-%.2f)" % [roll.wet, Sfx.SNOW_ROLL])
	if roll.roar >= 0.75 * dry.roar or roll.roar <= 0.0:
		out.append("the asphalt's roar is %.3f on snow against %.3f dry" % [roll.roar, dry.roar])
	if slide.wet < roll.wet + 0.15:
		out.append("a slide on snow scrubs %.3f over a straight's %.3f (want 0.15 more)" % [slide.wet, roll.wet])
	if slide.squeal >= 0.75 * dry.squeal or slide.squeal <= 0.0:
		out.append("a slide on snow squeals %.2f against dry's %.2f" % [slide.squeal, dry.squeal])
	if absf(hear.call(20.0, 1.0, 0.0, 0.0, true).squeal - hear.call(20.0, 0.0, 0.0, 0.0, true).squeal) > 0.001:
		out.append("the hard brake's squeal lost its floor on snow")
	if hear.call(30.0, 1.0, 9.0, 1.0).wet > Sfx.TYRE_WET_CAP + 1e-4:
		out.append("snow and rain push the wet loop over its cap")
	if absf(hear.call(2.0, 1.0, 0.0, 0.0, false, 1.0).rev - 1.0 - Sfx.SNOW_REV) > 0.001:
		out.append("wheels spinning on snow rev the engine x%.3f" % sfx._rev)
	if hear.call(0.0, 1.0, 0.0).wet > 0.001 or not is_equal_approx(sfx._rev, 1.0):
		out.append("a car standing on snow still sounds of it")
	for what: String in ["boat", "bike", "foot"]:
		var other: Dictionary = hear.call(8.0, 1.0, 5.0, 0.0, false, 1.0, what)
		if other.wet > 0.001 or not is_equal_approx(other.rev, 1.0):
			out.append("snow sounds in the %s mode (%.3f, engine x%.3f)" % [what, other.wet, other.rev])
	return out
