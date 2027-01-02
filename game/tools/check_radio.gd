extends SceneTree
## The radio's data and playlists (loop radio-playlists; it replaced check_radio_loops.gd, which
## checked the old WAV loops):
##   1. data/radio.json parses; every station has an id, name, frequency and colour; every track
##      has its fields, its file exists, is Ogg Vorbis (the "OggS" header, imported as
##      AudioStreamOggVorbis) and is as long as `seconds` says;
##   2. the radio itself (scripts/radio.gd): tunes through every station and Off, each playlist is
##      a permutation of its tracks and the same on a second radio, a skip walks the playlist in
##      its order and wraps, a station with one track loops and one with several does not, the
##      caption reads "freq NAME · title (artist)";
##   3. a single-track station's loop has no jump or gap across its loop point (decoded);
##      after skips it holds one stream per station and the next one, read ahead on the loader
##      thread (housekeeping, 2026-11-19);
##   4. a track whose licence is "unknown" is a WARN line (check them before a release, README
##      "Adding music"), not a failure. The total radio size is printed;
##   5. loop MW-5, PÓŁNOC FM (_check_polnoc): its 7 tracks (titles as vision.md 4.6, 90-120 s,
##      no jump or gap across each one's loop point), the hours rule on synthetic times (and the
##      looks' clock), reruns at 70 % and the host silent by day, the host every 60-120 s at
##      night (the ident first), the radio following the clock until the player picks, the
##      unlock order (chapters in order, an egg's track skipped, nothing past track 7) and its
##      save, locked tracks never chosen, the unlock toast ≤ 70 characters.
##   6. driving captions in pacing.json, including the station head, filled placeholders,
##      PL and EN word counts and two-line fit on a 667 pt phone.
## The last line is "radio: OK (counts and size)" or "radio: PROBLEM"; a WARN line comes before it
## (tools/verify.sh turns a "radio: WARN" line into a WARN row).
##   godot --headless --path game --script res://tools/check_radio.gd

const GreetingClips := preload("res://scripts/greeting_clips.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Radio := preload("res://scripts/radio.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Fakes := preload("res://tools/fakes.gd")
const Wallet := preload("res://scripts/wallet.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
## Loop MW-5: PÓŁNOC FM's tracks, exactly as vision.md 4.6's briefs.
const POLNOC_TITLES := ["Sód", "Wiadukt", "Nocna przesiadka", "Szkło na Woli", "Bulwar, 23:40",
		"Mgła nad Pałacem", "Świt na Smolnej"]
const SCRATCH_SAVE := "user://check_radio_save.cfg"
const FIELDS := ["file", "title", "artist", "seconds", "gain_db", "licence", "source"]


func _initialize() -> void:
	var problems: Array[String] = []
	var unknown: Array[String] = []
	var total_bytes := 0
	var tracks := 0
	var jingles := 0
	var data: Variant = null
	if FileAccess.file_exists(Radio.PATH):
		data = JSON.parse_string(FileAccess.get_file_as_string(Radio.PATH))
	if not (data is Dictionary) or not (data.get("stations") is Array) or (data["stations"] as Array).is_empty():
		print("radio: PROBLEM")
		print("    %s is missing, unreadable or has no stations" % Radio.PATH)
		quit(1)
		return
	var ids := {}
	for s: Dictionary in data["stations"]:
		var id := String(s.get("id", ""))
		if id == "" or ids.has(id):
			problems.append("station '%s': missing or repeated id" % s.get("name", "?"))
		ids[id] = true
		for key: String in ["name", "freq", "colour"]:
			if String(s.get(key, "")) == "":
				problems.append("station %s: no %s" % [id, key])
		if not Color.html_is_valid(String(s.get("colour", ""))):
			problems.append("station %s: colour '%s' is not a colour" % [id, s.get("colour", "")])
		if not (s.get("tracks") is Array):
			problems.append("station %s: no tracks list" % id)
			continue
		# Station jingles (2026-11-05): each file exists, is under the station's folder and imports.
		for j: Variant in s.get("jingles", []):
			var jf := String(j)
			if not jf.begins_with("res://audio/radio/%s/jingles/" % id) or not jf.ends_with(".ogg"):
				problems.append("station %s: jingle %s is not res://audio/radio/%s/jingles/*.ogg" % [id, jf, id])
			elif not (load(jf) is AudioStreamOggVorbis):
				problems.append("station %s: jingle %s is missing or did not import" % [id, jf])
			else:
				jingles += 1
		for t: Dictionary in s["tracks"]:
			tracks += 1
			var name := "%s / %s" % [id, t.get("title", "?")]
			for f: String in FIELDS:
				if not t.has(f):
					problems.append("%s: no '%s'" % [name, f])
			if String(t.get("title", "")) == "":
				problems.append("%s: empty title" % name)
			var file := String(t.get("file", ""))
			if not file.begins_with("res://audio/radio/%s/" % id) or not file.ends_with(".ogg"):
				problems.append("%s: file %s is not res://audio/radio/%s/*.ogg" % [name, file, id])
			if not FileAccess.file_exists(file):
				problems.append("%s: file %s does not exist" % [name, file])
				continue
			var f := FileAccess.open(file, FileAccess.READ)
			var head := f.get_buffer(4).get_string_from_ascii()
			total_bytes += f.get_length()
			f.close()
			if head != "OggS":
				problems.append("%s: %s is not an Ogg file (starts '%s')" % [name, file, head])
				continue
			var stream: Variant = load(file)
			if not (stream is AudioStreamOggVorbis):
				problems.append("%s: %s did not import as AudioStreamOggVorbis" % [name, file])
				continue
			var length: float = (stream as AudioStreamOggVorbis).get_length()
			if absf(length - float(t.get("seconds", -1.0))) > 0.15:
				problems.append("%s: seconds says %.2f, the file is %.2f s" % [name, float(t.get("seconds", -1.0)), length])
			if String(t.get("licence", "unknown")).strip_edges().to_lower() == "unknown":
				unknown.append("%s (%s)" % [t.get("title", "?"), id])

	await _check_radio(problems)
	await _check_polnoc(problems)
	await _check_greeting(problems)
	await _check_mlask(problems)
	_check_lengths(data.stations, problems)
	var summary := "%d stations, %d tracks, %d jingles, %.2f MB of Ogg in game/audio/radio" % [
			(data["stations"] as Array).size(), tracks, jingles, total_bytes / 1048576.0]
	print("radio: ", summary)
	if not unknown.is_empty():
		print("radio: WARN licence unknown on %d track(s), check before a release: %s" % [unknown.size(), ", ".join(unknown)])
	for p in problems:
		print("    PROBLEM: ", p)
	print("radio: ", ("OK (%s)" % summary) if problems.is_empty() else "PROBLEM")
	quit(0 if problems.is_empty() else 1)


## The Radio node on its own: playlists, skipping, looping, the caption, the loop seam.
func _check_radio(problems: Array[String]) -> void:
	var radio := Radio.new()
	root.add_child(radio)
	# The root is not ready inside _initialize: one frame, then the radio has run _ready.
	await process_frame
	var changed: Array = []
	radio.track_changed.connect(func(_i: Dictionary, track: Dictionary, natural: bool) -> void: changed.append([track["title"], natural]))
	if radio.stations.is_empty():
		problems.append("radio.gd read no stations from radio.json")
	# A fixture station with three tracks (the first real track under three titles, one with an
	# artist), so the playlist rules run even while every real station holds a single track.
	for st: Dictionary in radio.stations.duplicate():
		if not st["tracks"].is_empty():
			var tracks: Array = []
			for title: String in ["Fixture A", "Fixture B", "Fixture C"]:
				var t: Dictionary = (st["tracks"][0] as Dictionary).duplicate()
				t["title"] = title
				t["artist"] = "Artist" if title == "Fixture B" else ""
				tracks.append(t)
			radio.stations.append({"id": "fixture", "name": "FIXTURE FM", "freq": "99,9", "colour": Color.WHITE, "tracks": tracks})
			radio._orders.append(radio._shuffled(3, radio.stations.size() - 1))
			radio._pos.append(0)
			break
	# Beta radio (2026-11-02): the lineup from radio.json is what R and RADIO cycle (KEBAB FM,
	# MORDOR FM, Off), a station tuned by a flag goes to its first, and DALEJ shows only with more
	# than one song. Then every station is put in the lineup for the rules below.
	var ids: Array = []
	for i: int in radio.lineup:
		ids.append(radio.stations[i]["id"])
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string(Radio.PATH))
	var want_ids: Array = json.get("lineup", []) if json is Dictionary else []
	if not want_ids.is_empty() and ids != want_ids:
		problems.append("lineup %s (radio.json says %s)" % [ids, want_ids])
	if not radio.lineup.is_empty():
		radio.tune(-1, true)
		var seen: Array = []
		for k in radio.lineup.size() + 1:
			radio.next()
			seen.append(radio.station)
		var want: Array = radio.lineup.duplicate()
		want.append(-1)
		if seen != want:
			problems.append("lineup: next() went %s (want %s)" % [seen, want])
		var outside := -1
		for i in radio.stations.size():
			if not radio.lineup.has(i):
				outside = i
				break
		if outside >= 0:
			radio.tune(outside, true)
			radio.next()
			if radio.station != radio.lineup[0]:
				problems.append("lineup: next() from %s went to %d (want the lineup's first)" % [radio.stations[outside]["id"], radio.station])
		radio.tune(-1, true)
		if radio.can_skip():
			problems.append("lineup: can_skip() with the radio off")
	radio.lineup.assign(range(radio.stations.size()))
	# Tune through every station and Off, the way the RADIO button does.
	radio.tune(-1, true)
	for i in radio.stations.size():
		radio.next()
		if radio.station != i:
			problems.append("next() from station %d went to %d" % [i - 1, radio.station])
			break
		var info: Dictionary = radio.stations[i]
		# Loop MW-5: a station with locked tracks plays only its unlocked ones (here, with no
		# save, PÓŁNOC FM's two free tracks).
		var n: int = radio.unlocked_count(i)
		var label := String(info["name"])
		if radio.label() != label:
			problems.append("%s: label() says '%s'" % [label, radio.label()])
		var order := radio.playlist()
		print("    %s: %d track(s) playing of %d, today's order %s" % [label, n, info["tracks"].size(), order])
		var sorted := order.duplicate()
		sorted.sort()
		var want: Array[int] = []
		for k in info["tracks"].size():
			if radio.is_unlocked(i, k):
				want.append(k)
		if sorted != want:
			problems.append("%s: the playlist %s is not a permutation of its %d unlocked tracks" % [label, order, n])
		var again: Array[int] = []
		for k: int in radio._shuffled(info["tracks"].size(), i):
			if radio.is_unlocked(i, k):
				again.append(k)
		if again != order:
			problems.append("%s: the same day shuffled twice gave two orders (%s, %s)" % [label, order, again])
		if n == 0:
			if not radio.current_track().is_empty():
				problems.append("%s: no tracks but a current track" % label)
			continue
		# The caption: station, title, the artist when given.
		var first: Dictionary = radio.current_track()
		var cap := radio.caption()
		var expect := "%s %s  ·  %s" % [info["freq"], info["name"], first["title"]]
		if String(first["artist"]) != "":
			expect += " (%s)" % first["artist"]
		if cap != expect:
			problems.append("%s: caption '%s' (expected '%s')" % [label, cap, expect])
		# Looping: one track loops, a playlist does not.
		await _wait_for_streams(radio)
		var stream := radio._player.stream as AudioStreamOggVorbis
		if stream == null or stream.resource_path != first["file"]:
			problems.append("%s: the tuned track never reached the player" % label)
		elif stream.loop != (n == 1):
			problems.append("%s: loop is %s with %d track(s)" % [label, (stream as AudioStreamOggVorbis).loop, n])
		# A skip walks the playlist in its order, and wraps after n.
		changed.clear()
		var seen: Array = []
		for k in n + 1:
			radio.next_track()
			seen.append(radio.current_track()["title"])
		var titles: Array = []
		for k in n:
			titles.append(info["tracks"][order[(k + 1) % n]]["title"])
		titles.append(info["tracks"][order[(n + 1) % n]]["title"])
		if seen != titles:
			problems.append("%s: skipping gave %s, the playlist says %s" % [label, seen, titles])
		if changed.size() != n + 1:
			problems.append("%s: %d skips made %d track_changed signals" % [label, n + 1, changed.size()])
		await _wait_for_streams(radio)
		# Housekeeping (2026-11-19): after n + 1 skips the radio holds one stream per station and
		# the next one, never every song played; the next is asked of the loader thread ahead.
		var held := radio.held_streams()
		if held.size() > radio.stations.size() + 1:
			problems.append("%s: %d streams held after %d skips (at most one a station and the next)" % [label, held.size(), n + 1])
		if not held.has(radio.current_track()["file"]):
			problems.append("%s: the track on air is not held" % label)
		var ahead := radio.next_file()
		if n > 1 and ahead == "":
			problems.append("%s: no next file with %d tracks" % [label, n])
		if n > 1 and ahead != "" and radio._ahead != ahead and not held.has(ahead):
			problems.append("%s: the next track %s is not read ahead" % [label, ahead])
		if info["id"] == Radio.DAY_DEFAULT and n > 1:
			radio.tune(-1, true)
			for frame in 120:
				if radio._ahead == "":
					break
				await process_frame
			if radio._ahead != "":
				problems.append("%s: read-ahead remained after tuning Off" % label)
			radio.tune(i, true)
		if n == 1:
			_check_seam(radio.current_track(), label, problems)
	radio.next()
	if radio.station != -1 or radio.label() != "OFF" or radio.caption() != "":
		problems.append("after the last station next() did not turn the radio off")
	radio.queue_free()


## Keep skips back to back, then give the reader frames to catch up before checking its cache.
func _wait_for_streams(radio: Node) -> void:
	var file: String = radio.current_track()["file"]
	var next: String = radio.next_file()
	for frame in 120:
		var held: Array = radio.held_streams()
		if held.has(file) and (next == "" or held.has(next) or radio._ahead == next):
			return
		await process_frame


## Decodes a second either side of a single track's loop point: no step bigger than the
## music's own, no run of silence (the old WAV loops' check, on the Ogg).
func _check_seam(track: Dictionary, label: String, problems: Array[String]) -> void:
	var s: AudioStreamOggVorbis = load(track["file"])
	s.loop = true
	var pb: AudioStreamPlayback = s.instantiate_playback()
	if not pb.has_method("mix_audio"):
		print("    %s: (no mix_audio in this build; loop seam skipped)" % label)
		return
	var rate := 44100.0
	pb.start(maxf(s.get_length() - 1.0, 0.0))
	var buf: PackedVector2Array = pb.call("mix_audio", 1.0, int(rate * 2.0))
	var steps := PackedFloat32Array()
	for i in range(1, buf.size()):
		steps.append((buf[i] - buf[i - 1]).length())
	var sorted := steps.duplicate()
	sorted.sort()
	var p99: float = sorted[int(sorted.size() * 0.999)]
	var near := 0.0
	for i in range(int(rate) - 64, int(rate) + 64):
		if i > 0 and i < buf.size():
			near = maxf(near, (buf[i] - buf[i - 1]).length())
	var silent := 0
	var run := 0
	for v in buf:
		run = run + 1 if v.length() < 0.0005 else 0
		silent = maxi(silent, run)
	print("    %s loop seam: max step %.4f at the seam, 99.9th pct %.4f elsewhere, longest near-silent run %d samples, loops %d" % [
			label, near, p99, silent, pb.get_loop_count()])
	if near > p99 * 1.5 + 0.01 or silent > 64:
		problems.append("%s: the loop point jumps or has a gap" % label)


# --- loop MW-5: PÓŁNOC FM ---------------------------------------------------------------------

func _check_polnoc(problems: Array[String]) -> void:
	var radio := Radio.new()
	root.add_child(radio)
	await process_frame
	radio.lineup.assign(range(radio.stations.size()))  # beta radio: every station, PÓŁNOC FM too
	var si := radio.polnoc_index()
	if si < 0:
		problems.append("PÓŁNOC FM: no station '%s' in radio.json" % Radio.POLNOC)
		radio.queue_free()
		return
	var st: Dictionary = radio.stations[si]
	# 1. the data: the station, its 7 tracks as the briefs, their lengths and loop seams
	if st["name"] != "PÓŁNOC FM" or st["freq"] != "86,0" or int(st["free"]) != 2:
		problems.append("PÓŁNOC FM: name '%s', freq '%s', free %d (expected PÓŁNOC FM, 86,0, 2)" % [st["name"], st["freq"], st["free"]])
	var titles: Array = []
	for t: Dictionary in st["tracks"]:
		titles.append(t["title"])
	if titles != POLNOC_TITLES:
		problems.append("PÓŁNOC FM: tracks %s, the briefs say %s" % [titles, POLNOC_TITLES])
	for t: Dictionary in st["tracks"]:
		var length: float = (load(t["file"]) as AudioStream).get_length()
		if length < 90.0 or length > 120.5:
			problems.append("PÓŁNOC FM: %s is %.1f s (the briefs: 90-120 s loops)" % [t["title"], length])
		_check_seam(t, "PÓŁNOC FM / %s" % t["title"], problems)
	# 2. the hours rule on synthetic times, and the fixed looks' clock (time_of_day.gd)
	var cases := [["Day", 14.0, false], ["Dusk", 19.5, false], ["Night", 1.5, true], ["Night", 14.0, true],
			["Dawn", 5.75, true], ["Live", 21.99, false], ["Live", 22.0, true], ["Live", 0.0, true],
			["Live", 3.5, true], ["Live", 5.99, true], ["Live", 6.0, false], ["Live", 12.0, false]]
	for c: Array in cases:
		if Radio.on_air_at(c[0], c[1]) != c[2]:
			problems.append("PÓŁNOC FM: on air at %s %.2f should be %s" % [c[0], c[1], c[2]])
	var clocks := [["Day", 0.0, 14.0, 5], ["Dusk", 0.0, 19.5, 5], ["Night", 0.0, 1.5, 6], ["Dusk", 5.0, 0.5, 6],
			["Night", 1.0, 2.5, 6], ["Day", 10.5, 0.5, 6]]
	for c: Array in clocks:
		var lc := TimeOfDay.look_clock(c[0], c[1])
		if absf(float(lc["hour"]) - float(c[2])) > 0.001 or int(lc["weekday"]) != int(c[3]):
			problems.append("look_clock(%s, +%.1f h) = %s (expected %.2f, weekday %d)" % [c[0], c[1], lc, c[2], c[3]])
	# 3. reruns by day at 70 %, the host silent; on air at night, the host's group (the clock
	# lambda holds this array, so the cases change its contents)
	var look := ["Day", 14.0]
	radio.clock = func() -> Array: return look
	radio.picked = true
	radio.tune(si, true)
	radio.check_air(true)
	if not radio.is_rerun() or absf(radio.level_db() - (Radio.VOLUME_DB + Radio.RERUN_DB)) > 0.01 or radio.host_group() != "":
		problems.append("PÓŁNOC FM by day: rerun %s, level %.1f dB (want %.1f), host '%s' (want silent)" % [
				radio.is_rerun(), radio.level_db(), Radio.VOLUME_DB + Radio.RERUN_DB, radio.host_group()])
	if not radio.caption().contains("powtórka") or radio.caption_sub() != "":
		problems.append("PÓŁNOC FM by day: the caption '%s' / '%s' doesn't say rerun" % [radio.caption(), radio.caption_sub()])
	look.assign(["Night", 1.5])
	radio.check_air()
	if radio.is_rerun() or absf(radio.level_db() - Radio.VOLUME_DB) > 0.01 or radio.host_group() != "radio_polnoc":
		problems.append("PÓŁNOC FM at night: rerun %s, level %.1f dB, host '%s' (want radio_polnoc)" % [
				radio.is_rerun(), radio.level_db(), radio.host_group()])
	radio.tune(radio.station_index(Radio.DAY_DEFAULT), true)
	if radio.host_group() != "radio_host":
		problems.append("KEBAB FM's host group is '%s' (want radio_host)" % radio.host_group())
	# 4. following the clock until the player picks a station
	radio.picked = false
	radio.check_air(true)
	var night_station := radio.station
	look.assign(["Live", 14.0])
	radio.check_air()
	var day_station := radio.station
	radio.next()
	var after_pick := radio.station
	look.assign(["Live", 23.0])
	radio.check_air()
	if night_station != si or day_station != radio.station_index(Radio.DAY_DEFAULT) or radio.station != after_pick or not radio.picked:
		problems.append("following the clock: night %d (want %d), day %d (want %d), after a pick %d stayed %d" % [
				night_station, si, day_station, radio.station_index(Radio.DAY_DEFAULT), after_pick, radio.station])
	# 5. the host through dialogue.gd: at night every 60-120 s (the ident first), by day never
	var heard := _host_run(radio, si, ["Night", 1.5], 900.0, problems)
	var gaps: Array = []
	for k in range(1, heard.size()):
		gaps.append(snappedf(float(heard[k][0]) - float(heard[k - 1][0]), 0.1))
	print("    PÓŁNOC FM host at night: %d lines in 900 s, gaps %s s" % [heard.size(), gaps])
	if heard.size() < 7 or not String(heard[0][1]).contains("86,0"):
		problems.append("PÓŁNOC FM at night: %d host lines in 900 s (want ≥ 7, the ident first: '%s')" % [heard.size(), heard[0][1] if not heard.is_empty() else ""])
	for g: float in gaps:
		if g < 59.9 or g > 120.6:
			problems.append("PÓŁNOC FM at night: a host gap of %.1f s (want 60-120)" % g)
	var by_day := _host_run(radio, si, ["Day", 14.0], 600.0, problems)
	print("    PÓŁNOC FM host by day: %d lines in 600 s" % by_day.size())
	if not by_day.is_empty():
		problems.append("PÓŁNOC FM by day: the host spoke %d times (want silent)" % by_day.size())
	# 6. the unlocks: chapters in order, saved; an egg's track is skipped by the chapters
	var opened: Array = []
	radio.track_unlocked.connect(func(n: int, _t: Dictionary, _why: String) -> void: opened.append(n))
	var w := _wallet()
	w.path = SCRATCH_SAVE
	w.persistent = true
	radio.wallet = w
	var steps: Array = []
	w.chapters_done["noc"] = 1
	steps.append(radio.sync_chapters())
	for id: String in ["bary", "schodki", "trendy", "metro"]:
		w.chapters_done[id] = 1
	steps.append(radio.sync_chapters())
	for id: String in ["jedzenie", "codziennie", "retro", "kiedys"]:
		w.chapters_done[id] = 1
	steps.append(radio.sync_chapters())
	steps.append(radio.sync_chapters())
	if str(steps) != str([[3], [4, 5, 6, 7], [], []]) or w.track_chapters != 9 or str(opened) != str([3, 4, 5, 6, 7]):
		problems.append("unlocks by chapter: %s (want [[3], [4, 5, 6, 7], [], []]), %d chapters counted, signals %s" % [steps, w.track_chapters, opened])
	var back := _wallet()
	back.path = SCRATCH_SAVE
	back.persistent = true
	back.load_save()
	var keys: Array = back.tracks.keys()
	keys.sort()
	if str(keys) != str([3, 4, 5, 6, 7]) or back.track_chapters != 9:
		problems.append("the unlocks' save read back as %s, %d chapters (want [3..7], 9)" % [keys, back.track_chapters])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_SAVE))
	var egg := _wallet()
	radio.wallet = egg
	var e1 := radio.unlock_track(5, "egg")
	var e2 := radio.unlock_track(5, "egg")
	var e3 := radio.unlock_track(1, "egg")
	for id: String in ["noc", "bary", "schodki", "trendy", "metro"]:
		egg.chapters_done[id] = 1
	var after_egg := radio.sync_chapters()
	if not e1 or e2 or e3 or str(after_egg) != str([3, 4, 6, 7]):
		problems.append("an egg's track: first %s, again %s, a free one %s, then 5 chapters opened %s (want [3, 4, 6, 7])" % [e1, e2, e3, after_egg])
	# 7. locked tracks never play
	var fresh := _wallet()
	radio.wallet = fresh
	radio.picked = true
	radio.tune(si, true)
	var played := {}
	for k in 40:
		played[radio.track_number()] = true
		if radio.current_track().is_empty():
			problems.append("PÓŁNOC FM with 2 open tracks: no current track after %d skips" % k)
			break
		radio.next_track()
	var nums: Array = played.keys()
	nums.sort()
	if str(nums) != str([1, 2]) or radio.playlist().size() != 2:
		problems.append("PÓŁNOC FM with only the free tracks played %s, playlist %s (want [1, 2])" % [nums, radio.playlist()])
	radio.unlock_track(3, "check")
	played.clear()
	for k in 6:
		radio.next_track()
		played[radio.track_number()] = true
	if not played.has(3):
		problems.append("PÓŁNOC FM: track 3 opened but never played in 6 skips (%s)" % [played.keys()])
	radio.unlock_all = true
	if radio.playlist().size() != 7:
		problems.append("--unlock=all: the playlist has %d tracks" % radio.playlist().size())
	radio.unlock_all = false
	# 8. the toast
	for t: String in POLNOC_TITLES:
		for l: String in Radio.unlock_toast(t):
			if l.length() > 70:
				problems.append("the unlock toast is %d characters: '%s'" % [l.length(), l])
	print("    PÓŁNOC FM: %d tracks, free %d, unlocks by chapter %s, after an egg's 5: %s" % [titles.size(), st["free"], steps, after_egg])
	for n in [w, back, egg, fresh]:
		n.queue_free()
	radio.queue_free()


## A wallet that never reads or writes the player's save.
## The city reacts (story PR 6): KEBAB FM's `mlask` lines (the driver who drove Kebabulo) come
## only once story chapter 1 is done (`story_heard`), now and then, never in place of every line.
func _check_mlask(problems: Array[String]) -> void:
	var d := Dialogue.new()
	root.add_child(d)
	await process_frame
	d._rng.seed = 2
	var t := Fakes.Radio.new()
	d.radio = t
	var mlask := {}
	for l: Array in d.lines.get("radio_host", []):
		if d.notes(l).get("only", "") == "mlask":
			mlask[str(l[0])] = true
	if mlask.size() < 2:
		problems.append("radio_host has %d mlask lines (want 2)" % mlask.size())
	var heard := [false]
	d.story_heard = func() -> bool: return heard[0]
	for k in 60:
		d._speak("radio_host")
	var before := t.said.filter(func(x: String) -> bool: return mlask.has(x)).size()
	if before > 0:
		problems.append("an mlask line before chapter 1 is done (%d of 60)" % before)
	t.said.clear()
	heard[0] = true
	for k in 60:
		d._speak("radio_host")
	var after := t.said.filter(func(x: String) -> bool: return mlask.has(x)).size()
	if after < 5 or after > 30:
		problems.append("after chapter 1, %d of 60 host lines are mlask ones (want about a quarter)" % after)
	# One offer slot PR 6: Mirek's ad (`garage` lines) only while garage_ad says an upgrade is affordable.
	d.story_heard = Callable()
	var ads := {}
	for l: Array in d.lines.get("radio_host", []):
		if d.notes(l).get("only", "") == "garage":
			ads[str(l[0])] = true
	if ads.size() < 2:
		problems.append("radio_host has %d garage ad lines (want 2+)" % ads.size())
	var can_buy := [false]
	d.garage_ad = func() -> bool: return can_buy[0]
	t.stations = {"nocna_fm": 0, "mordor_fm": 3}
	t.station = 3
	can_buy[0] = true
	t.said.clear()
	for k in 60:
		d._speak("radio_host")
	if t.said.any(func(x: String) -> bool: return ads.has(x)):
		problems.append("Mirek's ad on air on another station than KEBAB FM")
	t.station = 0
	can_buy[0] = false
	t.said.clear()
	for k in 60:
		d._speak("radio_host")
	if t.said.any(func(x: String) -> bool: return ads.has(x)):
		problems.append("Mirek's ad on air with nothing affordable at the garage")
	t.said.clear()
	can_buy[0] = true
	for k in 60:
		d._speak("radio_host")
	var ad_n := t.said.filter(func(x: String) -> bool: return ads.has(x)).size()
	if ad_n < 4 or ad_n > 25:
		problems.append("with an upgrade affordable, %d of 60 host lines are Mirek's ad (want about a fifth)" % ad_n)
	d.free()
	t.free()


func _wallet() -> Node:
	var w := Wallet.new()
	w.persistent = false
	root.add_child(w)
	return w


## dialogue.gd's host on `radio` tuned to station `si` at `look` for `seconds` of play (2 Hz
## steps, a fixed seed): [[time, Polish line]] of what he said.
func _host_run(radio: Node, si: int, look: Array, seconds: float, problems: Array[String]) -> Array:
	radio.clock = func() -> Array: return look
	radio.picked = true
	radio.tune(si, true)
	radio.check_air(true)
	var d := Dialogue.new()
	root.add_child(d)
	d._rng.seed = 5
	d._host_next = d._rng.randf_range(Dialogue.HOST_GAP.x, Dialogue.HOST_GAP.y)
	d.radio = radio
	var heard: Array = []
	var now := [0.0]
	var take := func(text: String, _c: Color, _priority: int, _shown: Callable, host: bool, _en: String, _short: Array) -> void:
		if not host:
			problems.append("the scheduled host bypassed host admission")
		heard.append([now[0], text.get_slice(":  ", 1)])
	radio.announcement.connect(take)
	d.on_station_changed(si, radio.stations[si])
	var t := 0.0
	while t < seconds:
		t += 0.5
		now[0] = t
		d._frame(0.5)
	radio.announcement.disconnect(take)
	d.free()
	return heard


## Beta radio (2026-11-02): the host's greeting at the start: a hello for each part of the day,
## the weather with the temperature in good Polish ("1 stopień", "22 stopnie", "20 stopni"), a
## sign-off, nothing left as {t}; the Polish fits the ticker (at most 160 characters).
func _check_greeting(problems: Array[String]) -> void:
	# Headless skips playback, so exercise the tuning connection with the duck already held.
	var radio := Radio.new()
	root.add_child(radio)
	for index: int in [-1, 1]:
		radio.tune(0, true)
		var greeting := GreetingClips.new()
		root.add_child(greeting)
		greeting._follow(radio)
		Sfx.duck("greeting")
		radio.tune(index, true)
		if not greeting.is_queued_for_deletion() or Sfx.ducked("greeting"):
			problems.append("retuning to %d left the greeting or its radio duck active" % index)
		greeting.queue_free()
		Sfx.release("greeting")
	radio.queue_free()
	# The spoken greeting (greeting_clips.gd): every part of the day and every sky has its clip.
	for part: String in ["morning", "day", "evening", "night"]:
		for name: String in ["hello_" + part, "bye_" + part]:
			if not (load("res://audio/voice/radio/%s.ogg" % name) is AudioStreamOggVorbis):
				problems.append("greeting clip %s.ogg is missing or did not import" % name)
	for sky: String in ["warm", "mild", "cold", "rain"]:
		if not (load("res://audio/voice/radio/weather_%s.ogg" % sky) is AudioStreamOggVorbis):
			problems.append("greeting clip weather_%s.ogg is missing or did not import" % sky)
	for pair: Array in [[1, "1 stopień"], [2, "2 stopnie"], [5, "5 stopni"], [12, "12 stopni"], [22, "22 stopnie"], [25, "25 stopni"], [-3, "minus 3 stopnie"]]:
		if Dialogue.stopnie(pair[0]) != pair[1]:
			problems.append("stopnie(%d) = '%s' (want '%s')" % [pair[0], Dialogue.stopnie(pair[0]), pair[1]])
	var d := Dialogue.new()
	root.add_child(d)
	await process_frame
	var cases := [[8.0, false, 7, "Dzień dobry"], [14.0, true, 11, "Dzień dobry"], [20.0, false, 5, "Dobry wieczór"], [2.0, false, 1, ""]]
	for c: Array in cases:
		for day in [1, 2, 3, 4, 5]:
			var l: Array = d.greeting(c[0], c[1], c[2], day)
			var pl := String(l[0])
			var en := String(l[1])
			if pl == "" or en == "" or pl.contains("{") or en.contains("{") or not pl.contains("stop") or not en.contains("degree"):
				problems.append("greeting at %s h: '%s' / '%s'" % [c[0], pl, en])
				break
			if String(c[3]) != "" and not pl.contains(String(c[3])):
				problems.append("greeting at %s h doesn't say '%s': '%s'" % [c[0], c[3], pl])
				break
			if pl.length() > 160:
				problems.append("greeting too long for the ticker (%d): '%s'" % [pl.length(), pl])
			if c[1] and not (pl.contains("pada") or pl.contains("deszcz")):
				problems.append("greeting in the rain says no rain: '%s'" % pl)
	print("radio: greeting e.g. '%s'" % d.greeting(9.0, false, 6, 2)[0])
	d.queue_free()


# --- Driving captions ---------------------------------------------------------------

const Pacer := preload("res://scripts/pacer.gd")
const Messages := preload("res://scripts/messages.gd")
const Hud := preload("res://scripts/hud.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Rave := preload("res://scripts/rave.gd")
const Police := preload("res://scripts/police.gd")
const Packs := preload("res://scripts/packs.gd")
var _placeholder := RegEx.create_from_string("\\{[^{}]+\\}")


## Compare each language separately ({pl} and {en} are different tokens).
func _tokens(line: String) -> PackedStringArray:
	var found := PackedStringArray()
	for m: RegExMatch in _placeholder.search_all(line):
		found.append(m.get_string())
	found.sort()
	return found


func _check_short(line: Array, short: Variant, key: String, problems: Array[String]) -> void:
	if not short is Array or short.size() != 2:
		problems.append(key + " needs a short PL/EN pair")
		return
	for k in 2:
		if not short[k] is String or short[k].strip_edges().is_empty() or _tokens(line[k]) != _tokens(short[k]):
			problems.append("%s invalid short or changed placeholders in %s: %s" % [key, ["PL", "EN"][k], str(short[k])])



## Use the same order and conjunction as the actual daily report. The longest
## in characters need not be the widest or have the most words.
func _reports(traps: Array, start: int, chosen: PackedStringArray, k: int, out: Array) -> void:
	if chosen.size() == Police.TRAPS_A_DAY:
		out.append(Police._list(chosen, " i " if k == 0 else " and "))
		return
	for i in range(start, traps.size()):
		_reports(traps, i + 1, chosen + PackedStringArray([traps[i].radio[k]]), k, out)


func _values(lines: Dictionary) -> Dictionary:
	var roads := {}
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	for road: Dictionary in city.roads:
		if road.get("name", "") != "":
			roads[road.name] = true
	var streets := roads.keys()
	var clubs := []
	for club: Dictionary in Packs.RUN_CLUBS.values():
		clubs.append(club.name)
	var cafes := [[], []]
	for place: Array in lines.get("radio_city_where", []):
		var name := Dialogue.caption(place, true)
		for k in 2:
			cafes[k].append(name[k])
	var traps: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Police.TRAPS_PATH))
	var reports := [[], []]
	for k in 2:
		_reports(traps.traps, 0, PackedStringArray(), k, reports[k])
	print("radio: %d roads, %d cafés, %d clubs, %d passwords, %d reports" % [
			streets.size(), cafes[0].size(), clubs.size(), Rave.PASSWORDS.size(), reports[0].size()])
	return {"{street}": [streets + ["Ulica bez nazwy"], streets + ["A street with no name"]],
			"{pw}": [Rave.PASSWORDS, Rave.PASSWORDS], "{pl}": reports, "{en}": reports,
			"coffee_rave": cafes, "run_club": [clubs, clubs]}


## A rumour is heard only off MORDOR. LEKTI airs only there, Kuba only on PÓŁNOC.
func _heads(group: String, tag: String, stations: Array) -> Array:
	if not group.begins_with("radio_") and group not in ["rave_lekti", "rave_rumour"]:
		return [""]
	var heads := []
	for station: Dictionary in stations:
		if group == "radio_host" and tag == "garage" and station.id != Radio.DAY_DEFAULT:
			continue
		if group == "radio_polnoc" and station.id != Radio.POLNOC:
			continue
		if (group == "rave_lekti" and station.id != "mordor_fm") or (group == "rave_rumour" and station.id == "mordor_fm"):
			continue
		heads.append(Radio.moving_head(station))
	return heads


func _expand(text: String, tag: String, k: int, values: Dictionary, key: String) -> Array:
	var variants := [text]
	var seen := {}
	for token: String in _tokens(text):
		if seen.has(token):
			continue
		seen[token] = true
		var choices: Array = values.get(tag if token == "{what}" else token, [[], []])[k]
		if choices.is_empty():
			print("radio: skipping %s %s, unresolved %s" % [key, ["PL", "EN"][k], token])
			return []
		var filled := []
		for template: String in variants:
			for value: String in choices:
				filled.append(template.replace(token, value))
		variants = filled
	return variants


## The words of the one message line (hud.gd LINE_W). Shape with its font and
## word wrapping, including a mandatory break or a very wide unbroken word.
func _measure(variants: Array, heads: Array) -> Dictionary:
	var worst := [0, 0, 0]
	var longest := ""
	var paragraph := TextParagraph.new()
	paragraph.width = Hud.LINE_W - Hud.LINE_LEFT - Hud.LINE_RIGHT
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	for head: String in heads:
		for body: String in variants:
			var text := head + body
			if text.length() > worst[0]:
				longest = text
				worst[0] = text.length()
			worst[1] = maxi(worst[1], Messages.word_count(text))
			paragraph.clear()
			paragraph.add_string(text, ThemeDB.fallback_font, int(Hud.LINE_TEXT))
			worst[2] = maxi(worst[2], paragraph.get_line_count())
	return {"peak": worst, "example": longest}


func _over(actual: Array, cap: Array) -> bool:
	return actual[0] > cap[0] or actual[1] > cap[1] or actual[2] > cap[2]


## One overage per catalogue entry. A recorded exception covers only the
## affected language and its current excess, never the rest of the group.
func _check_lengths(stations: Array, problems: Array[String]) -> void:
	var config: Dictionary = Pacer.data().lengths
	var budget: Dictionary = config.caption
	var cap := [budget.chars, budget.words, budget.lines]
	var d := Dialogue.new()
	root.add_child(d)
	# Check the format before expanding a nested line such as radio_city_where.
	for group: String in d.lines:
		var rows: Array = d.lines[group]
		for i in rows.size():
			var meta := d.notes(rows[i])
			if meta.has("short"):
				_check_short(rows[i], meta.short, "%s:%d" % [group, i + 1], problems)
	var values := _values(d.lines)
	var count := 0
	var shorts := 0
	var over := 0
	var known: Dictionary = config.known_over
	var used := {}
	for group: String in config.driving_groups:
		var rows: Array = d.lines.get(group, [])
		var enforce: bool = group in config.enforced_groups
		if rows.is_empty():
			print("radio: no lines for " + group)
			if enforce:
				problems.append("missing lines for " + group)
		for i in rows.size():
			count += 1
			var key := "%s:%d" % [group, i + 1]
			var line: Array = rows[i]
			var meta := d.notes(line)
			if meta.has("short"):
				shorts += 1
			var tag := str(meta.get("only", ""))
			var heads := _heads(group, tag, stations)
			if heads.is_empty() and enforce:
				problems.append("missing station for " + key)
			var pair := Dialogue.caption(line, true)
			var excess := {}
			var examples := PackedStringArray()
			var previous: Dictionary = known.get(key, {})
			var reason := String(previous.get("reason", "")).strip_edges()
			for k in 2:
				var variants := _expand(pair[k], tag, k, values, key)
				if variants.is_empty():
					used[key] = true  # unresolved, so a recorded exception cannot be judged stale
					continue
				var measurement := _measure(variants, heads)
				var actual: Array = measurement.peak
				if not _over(actual, cap):
					continue
				var lang: String = ["pl", "en"][k]
				excess[lang] = actual
				examples.append("%s %s" % [lang, measurement.example])
				var allowed: Array = previous.get(lang, cap)
				if enforce and (reason.is_empty() or _over(actual, allowed)):
					problems.append("%s %s exceeds caption budget: %s" % [key, lang, actual])
			if not excess.is_empty():
				over += 1
				used[key] = true
				print("radio: over %s %s %s | %s" % [key, JSON.stringify(excess), reason, " | ".join(examples)])
	for key: String in known:
		if not used.has(key) and key.get_slice(":", 0) in config.enforced_groups:
			problems.append("remove stale lengths.known_over entry " + key)
	print("radio: %d driving lines, %d with short, %d over budget" % [count, shorts, over])
	d.free()
