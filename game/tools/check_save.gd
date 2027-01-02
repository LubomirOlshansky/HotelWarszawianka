extends SceneTree
## Loop 3h slice 1: save v2 (wallet.gd, settings.gd). Builds an old-format (version 1, no
## `[save]` section) save.cfg in a scratch file with every section the game wrote before loop 3h
## (wallet, jobs, best, eggs, one saved as `true` as v0.65 did, police, keep with an array,
## notes, chapters, PÓŁNOC FM, tapes, Kadr and its photos, the garage) plus a section from "a
## newer build", and checks that:
## - loading it keeps every value, reports version 1 migrated to 2, and copies the old file beside
##   it unchanged (save.v1.cfg);
## - the next save writes version 2, keeps the unknown section, and a fresh load of it gives the
##   same record (and the v2 additions: districts, their jobs, the Syrenki round-trip; loop 3h
##   slice 4: the [intro] section too; discover jobs PR 3: the visited map's [seen] bits);
## - a job paid in a district counts there; reset() clears the v2 sections too;
## - the chair race (PR 3a, chair-race.md 13.9): its pay kind "chair_gp" counts neither as a job done
##   (`NOT_JOBS`) nor in the district (`NOT_DISTRICT`); `record` with a step of 0.01 snaps first, then
##   compares; its kept values ([keep] chair_*) and records ([best] chair_gp_*_r<rev>) round-trip;
## - a file of a newer version is read but never overwritten;
## - with persistent = false (--nosave) nothing is read or written (no file appears);
## - a missing file gives the defaults and version 0;
## - settings.cfg: a file without `[meta]` loads as version 1 and the next save writes 2; a newer
##   one is never overwritten; --nosave writes nothing.
## - save and resume (2026-10-31): the [session] spot's round trip, remember_spot's 5 m rule,
##   has_progress, start_over (a copy of the old file as save.prev.cfg, then wiped; never for a
##   newer file; nothing written under --nosave), and the title's choice: KONTYNUUJ, NOWA GRA's
##   question, NIE back, TAK emitting new_game, and the keys.
## - safer saves (tech-debt TD-8, 2026-11-12): a file this build writes is sealed (`[save]
##   sealed=true` first, `[end] ok=true` last) and no temp file is left; a file that loaded whole
##   becomes the next launch's copy (save.bak.cfg); a damaged file (empty, cut short at a line or
##   inside the first section, plain text, bytes that are not text) is moved aside byte for byte as
##   save.bad-<time>.cfg, never written over, and the copy is loaded and written back; with no
##   copy, or a damaged one, the game starts fresh and the next write makes a whole file; a write
##   that fails leaves the old file as it was; a missing file is a fresh start even with a copy;
##   an unsealed file (every save before TD-8) loads and the next write seals it; only the last
##   BAD_KEPT damaged files are kept; settings.cfg is written the same way.
## - saves when the app leaves (2026-11-15): `flush` writes what waited for the next save (a
##   smashed fence, a value another script set), skips a second write in the frame of a save that
##   worked, and writes nothing under --nosave; `save_failed` is sent once a session, on the first
##   failed write, with its error; NOWA GRA wipes nothing when its copy cannot be made; a v1 file
##   whose copy cannot be made still loads whole; main.gd flushes on pause, focus out and close
##   (not in the phone's bench) and hears `save_failed` before the wallet's first write.
## Never touches the real user://save.cfg or settings.cfg; deletes its scratch files.
##   godot --headless --path game --script res://tools/check_save.gd

const DriftStars := preload("res://scripts/drift_stars.gd")
const Floor := preload("res://scripts/chair3d/floor.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const ErrorTrap := preload("res://scripts/error_trap.gd")
const Ghost := preload("res://scripts/chair_ghost.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Jobs := preload("res://scripts/jobs.gd")
const JobPlaces := preload("res://scripts/job_places.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Settings := preload("res://scripts/settings.gd")
const First10 := preload("res://scripts/first10.gd")
const LessonSteps := preload("res://scripts/lesson_steps.gd")
const Activities := preload("res://scripts/activities.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const Rally := preload("res://scripts/rally.gd")
const Title := preload("res://scripts/title.gd")
const Fakes := preload("res://tools/fakes.gd")
var _scratch_dir := "res://.godot/check-save-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
var _scratch := _scratch_dir.path_join("check_save.cfg")
var _scratch_new := _scratch_dir.path_join("check_save_newer.cfg")
var _scratch_off := _scratch_dir.path_join("check_save_nosave.cfg")
var _scratch_set := _scratch_dir.path_join("check_save_settings.cfg")
var _scratch_bad := _scratch_dir.path_join("check_save_bad.cfg")
var _scratch_flush := _scratch_dir.path_join("check_save_flush.cfg")

var _problems := 0


func _initialize() -> void:
	var made := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_scratch_dir.get_base_dir()))
	if made == OK:
		made = DirAccess.make_dir_absolute(ProjectSettings.globalize_path(_scratch_dir))
	if made != OK:
		_expect(false, "could not create the save check's scratch directory")
		quit(1)
		return
	_old_save()
	_opening_migration()
	_paid_opening_without_result()
	_malformed_foreground()
	_malformed_intro_value()
	_malformed_every_section()
	_round_trip()
	_upgrade_profile()
	_malformed_rally_record()
	_seen_after_downgrade()
	_chairs()
	_cup_saves()
	_old_story()
	_old_story_handoff()
	_story_sms_migration()
	_newer()
	_nosave()
	_missing()
	_damaged()
	_mended()
	_previous_game()
	_museum_kebab()
	_interrupted_new_game()
	_android_backup()
	_settlement()
	_skip_round_trip()
	_settings()
	_resume()
	_new_game_flush()
	await process_frame  # the title's _ready runs inside the tree's first frame
	_title()
	await _flush()
	_clean_preserving_sibling()
	if _problems == 0:
		print("check_save: OK")
		quit(0)
	else:
		print("check_save: %d problem(s)" % _problems)
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("FAIL: " + what)


## The version-1 fixture: what wallet.gd wrote before loop 3h, section by section.
func _v1_fixture() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.set_value("wallet", "zl", 1240)
	cfg.set_value("wallet", "respect", 87)
	cfg.set_value("jobs", "kebab", 4)
	cfg.set_value("jobs", "race", 2)
	cfg.set_value("best", "race_0", 61.4)
	cfg.set_value("eggs", "palma", true)
	cfg.set_value("eggs", "e03", 20261030)
	cfg.set_value("police", "cautions_today", 2)
	cfg.set_value("police", "cautions_day", 20261031)
	cfg.set_value("police", "escapes_total", 3)
	cfg.set_value("keep", "podwozka_ratings", [5, 4, 5])
	cfg.set_value("keep", "podwozka_streak", 2)
	cfg.set_value("keep", "bokiem_run_wisla", 4210)
	cfg.set_value("keep", "bokiem_stars_wisla", 5)
	cfg.set_value("notes", "patelnia", 20261029)
	cfg.set_value("notes", "bulwary", 20261030)
	cfg.set_value("notes_chapters", "schodki", 20261030)
	cfg.set_value("polnoc", "track_3", 20261030)
	cfg.set_value("polnoc", "chapters", 1)
	cfg.set_value("tapes", "t01", 20261030)
	cfg.set_value("kadr", "k02", 20261030)
	cfg.set_value("kadr_photos", "k02", "user://photos/k02.png")
	cfg.set_value("garage", "paint", "teal")
	cfg.set_value("garage", "own_teal", 20261031)
	cfg.set_value("from_the_future", "thing", 42)
	return cfg


func _check_v1_values(w: Node, label: String) -> void:
	_expect(w.zl == 1240 and w.respect == 87, "%s: wallet %d zł, respect %d" % [label, w.zl, w.respect])
	_expect(w.jobs == {"kebab": 4, "race": 2}, "%s: jobs %s" % [label, w.jobs])
	_expect(is_equal_approx(float(w.best.get("race_0", 0.0)), 61.4), "%s: best %s" % [label, w.best])
	_expect(w.eggs == {"palma": 1, "e03": 20261030}, "%s: eggs %s" % [label, w.eggs])
	_expect(w.cautions_today == 2 and w.cautions_day == 20261031 and w.escapes_total == 3, "%s: police %d %d %d" % [label,
			w.cautions_today, w.cautions_day, w.escapes_total])
	_expect(w.keep.get("podwozka_ratings") == [5, 4, 5] and int(w.keep.get("podwozka_streak", 0)) == 2, "%s: keep %s" % [label, w.keep])
	_expect(DriftStars.kept(w.keep, "wisla") == 5 and int(w.keep.get(DriftStars.run_key("wisla"), 0)) == 4210, "%s: the drift stars %s" % [label, w.keep])
	_expect(w.notes == {"patelnia": 20261029, "bulwary": 20261030}, "%s: notes %s" % [label, w.notes])
	_expect(w.chapters_done == {"schodki": 20261030}, "%s: chapters %s" % [label, w.chapters_done])
	_expect(w.tracks == {3: 20261030} and w.track_chapters == 1, "%s: polnoc %s %d" % [label, w.tracks, w.track_chapters])
	_expect(w.tapes == {"t01": 20261030} and w.kadr == {"k02": 20261030}, "%s: tapes %s kadr %s" % [label, w.tapes, w.kadr])
	_expect(w.kadr_photos == {"k02": "user://photos/k02.png"}, "%s: kadr photos %s" % [label, w.kadr_photos])
	_expect(w.paint == "teal" and w.paints == {"teal": 20261031}, "%s: garage %s %s" % [label, w.paint, w.paints])


func _no_choices(w: Wallet, label: String) -> void:
	_expect(w.run_origin("padel").is_empty() and not w.keep.has("run_origin"), label + ": no attempt origin")
	_expect(w.intro.get("tajny_no", 0) == 0 and w.intro.get("janusz_retry", 0) == 0 and not w.intro.has("choice_pick"),
			label + ": no refusals, retry or committed choice")


func _old_save() -> void:
	_v1_fixture().save(_scratch)
	var before := FileAccess.get_file_as_string(_scratch)
	var w := Wallet.new()
	_no_choices(w, "defaults")
	w.path = _scratch
	w.load_save()
	_no_choices(w, "older save")
	_check_v1_values(w, "v1 loaded")
	_expect(w.loaded_version == 1 and w.migrated_from == 1 and not w.newer, "v1: version %d, migrated from %d" % [
			w.loaded_version, w.migrated_from])
	_expect(w.districts.is_empty() and w.district_jobs.is_empty() and w.syrenki.is_empty(), "v1: v2 sections not empty")
	var backup := w.backup_path(1)
	_expect(FileAccess.file_exists(backup) and FileAccess.get_file_as_string(backup) == before, "v1: the old file kept as %s" % backup)
	# The next save writes the current version and keeps the section this build does not know.
	w.save()
	var cfg := ConfigFile.new()
	_expect(cfg.load(_scratch) == OK, "v1 -> v2: the file reads")
	_expect(int(cfg.get_value("save", "version", 0)) == Wallet.VERSION, "v1 -> v2: version %s" % cfg.get_value("save", "version", "-"))
	_expect(int(cfg.get_value("from_the_future", "thing", 0)) == 42, "v1 -> v2: the unknown section dropped")
	_expect(cfg.get_value("eggs", "palma") is int, "v1 -> v2: the egg saved as true is still a bool")
	var again := Wallet.new()
	again.path = _scratch
	again.load_save()
	_check_v1_values(again, "current save reloaded")
	_expect(again.loaded_version == Wallet.VERSION and again.migrated_from == 0, "current save reloaded: version %d, migrated from %d" % [
			again.loaded_version, again.migrated_from])
	w.free()
	again.free()
	# migrate() on its own: a false egg is dropped, true becomes 1, the version is set.
	var m := ConfigFile.new()
	m.set_value("eggs", "a", true)
	m.set_value("eggs", "b", false)
	_expect(Wallet.migrate(m, 1) == Wallet.VERSION and m.get_value("eggs", "a") == 1 and not m.has_section_key("eggs", "b")
			and int(m.get_value("save", "version", 0)) == Wallet.VERSION, "migrate(1): %s" % m.encode_to_text())


## Old careers keep their chapter credit and earned flight. The next load needs no heuristics.
func _opening_migration() -> void:
	var path := _scratch_dir.path_join("opening-migration.cfg")
	var round_trip_input := _bytes(_scratch)
	for row: Array in [
		["historical", {}, {"kebab": 1}, "tesla", true, true, 0],
		["earned flight", {"tajny_owed": 1, "first_win": 0}, {"kebab": 1}, "tajny", true, true, Wallet.FIRST_WIN_PAID],
		["opening result without owed mark", {"first_win": 0}, {"kebab": 1}, "tajny", true, true, Wallet.FIRST_WIN_PAID],
		["skipped", {"tajny_owed": 1, "first_win": 0}, {}, "tajny", true, false, Wallet.FIRST_WIN_SKIPPED],
		["one refusal before a first job", {"tajny_no": 1}, {}, "tajny", true, false, Wallet.FIRST_WIN_SKIPPED],
		["two refusals before a first job", {"tajny_no": 2}, {}, "tajny", true, false, Wallet.FIRST_WIN_SKIPPED],
		["explicit legacy skip then payment", {"first_win": "skipped"}, {"kebab": 1}, "tajny", true, true, Wallet.FIRST_WIN_SKIPPED],
		["explicit legacy paid result", {"first_win": "paid"}, {}, "tajny", true, false, Wallet.FIRST_WIN_PAID],
		["unpaid", {"tajny_owed": 1}, {}, "tajny", false, false, 0],
	]:
		var cfg := ConfigFile.new()
		cfg.set_value("save", "version", 2)
		cfg.set_value("wallet", "zl", 20 if not row[2].is_empty() else 0)
		for key: String in row[1]:
			cfg.set_value("intro", key, row[1][key])
		for key: String in row[2]:
			cfg.set_value("jobs", key, row[2][key])
		_expect(cfg.save(path) == OK, "opening v2 fixture writes")
		for expected_version: int in [2, Wallet.VERSION]:
			var w := Wallet.new()
			w.path = path
			w.load_save()
			_expect(w.loaded_version == expected_version and First10.StoryArc.next_id(w.intro, w.jobs) == row[3]
					and First10.phone_available(w) == row[4] and First10.heli_available(w) == row[5]
					and w.jobs == row[2], "opening migration %s, load version %d" % [row[0], expected_version])
			var outcome: int = row[6]
			var migrated_outcome: Variant = w.intro.get(Wallet.FIRST_WIN_KEY)
			var matches := (migrated_outcome is int and int(migrated_outcome) == outcome) if outcome != 0 else not w.intro.has(Wallet.FIRST_WIN_KEY)
			_expect(matches, "%s stores the expected first-win outcome after loading v%d" % [row[0], expected_version])
			if row[1].has(First10.StoryArc.TAJNY_NO):
				_expect(w.intro.get(Wallet.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and not First10.first_win_due(w),
						"%s migrates to skip with manual phone access" % row[0])
			w.save()
			w.free()
	_expect(not round_trip_input.is_empty() and _bytes(_scratch) == round_trip_input,
			"opening migration preserves the legacy fixture for the round trip")


## Diagnostic for the reported paid opening with its result and pending call missing.
func _paid_opening_without_result() -> void:
	var path := _scratch_dir.path_join("opening-without-result.cfg")
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 82)
	cfg.set_value("jobs", "kebab", 1)
	cfg.set_value("intro", StoryArc.OPENING_RULES, 1)
	cfg.set_value("intro", StoryArc.TAJNY_OWED, 1)
	cfg.set_value("intro", First10.LESSON_KEY, 1)
	_expect(cfg.save(path) == OK, "the paid opening diagnostic fixture writes")
	var w := Wallet.new()
	w.path = path
	w.load_save()
	_expect(w.zl == 82 and w.jobs.get("kebab") == 1 and First10.governed(w)
			and w.intro.get(StoryArc.TAJNY_OWED) == 1 and w.intro.get(First10.LESSON_KEY) == 1
			and not w.intro.has(Wallet.FIRST_WIN_KEY) and not w.intro.has("fs_kebab")
			and not w.keep.has(Tajny.WIN_CALL_KEY), "the diagnostic reproduces the reported save facts")
	_expect(not First10.phone_available(w), "a governed paid kebab save without first_win still has its phone locked")
	w.free()


## Invalid foreground time in a structurally valid record falls back to zero after loading.
func _malformed_foreground() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 0)
	cfg.set_value("intro", StoryArc.OPENING_RULES, 1)
	cfg.set_value("intro", StoryArc.TAJNY_KEY, StoryArc.TAJNY_DONE)
	cfg.set_value("keep", Activities.FOREGROUND_KEY, [])
	var w := Wallet.new()
	w.path = _scratch_dir.path_join("foreground.cfg")
	_expect(cfg.save(w.path) == OK, "malformed foreground fixture writes")
	w.load_save()
	var director := Activities.new()
	director.wallet = w
	var rescue := Activities.Activity.new()
	rescue.pill_call = true
	_expect(director.opening_settled() and not director.automatic_admitted(rescue) and w.keep.get(Activities.FOREGROUND_KEY) == 0,
			"malformed foreground time is reset once and grants no automatic Dispatch credit")
	director.foreground_tick(Activities.RESCUE_FOREGROUND - 1.0)
	_expect(w.keep.get(Activities.FOREGROUND_KEY) == int(Activities.RESCUE_FOREGROUND) - 1
			and not director.automatic_admitted(rescue), "foreground time advances from a zero fallback")
	director.foreground_tick(1.0)
	_expect(director.automatic_admitted(rescue), "Dispatch reaches admission normally after loading the malformed key")
	rescue.free()
	w.free()


## A non-numeric intro value (lesson_step=[]) is skipped; the sections after it still load.
func _malformed_intro_value() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 0)
	cfg.set_value("intro", "lesson_step", [])
	cfg.set_value("cassettes", "check_save_tape", 1)
	cfg.set_value("napkin", "check_save_note", 1)
	var w := Wallet.new()
	w.path = _scratch_dir.path_join("intro_value.cfg")
	_expect(cfg.save(w.path) == OK, "malformed intro fixture writes")
	w.load_save()
	_expect(not w.intro.has("lesson_step") and not w.intro.has(LessonSteps.STEP_KEY) and w.cassettes.has("check_save_tape") and w.napkin.has("check_save_note"),
			"a non-numeric intro value is skipped and later sections still load")
	w.free()
	_old_lesson_steps()


## The lesson's order changed on 2026-12-22 (GAS, STEER, BRAKE, REVERSE to GAS, BRAKE, STEER): an older
## save goes on without skipping a control it still owed, and the old key never counts as progress.
func _old_lesson_steps() -> void:
	for row: Array in [[0, LessonSteps.LessonStep.GAS], [1, LessonSteps.LessonStep.BRAKE], [2, LessonSteps.LessonStep.BRAKE], [3, -1]]:
		var cfg := ConfigFile.new()
		cfg.set_value("save", "version", Wallet.VERSION)
		cfg.set_value("wallet", "zl", 0)
		cfg.set_value("intro", "lesson_step", row[0])
		var w := Wallet.new()
		w.path = _scratch_dir.path_join("lesson_%d.cfg" % row[0])
		_expect(cfg.save(w.path) == OK, "old lesson fixture writes")
		w.load_save()
		_expect(w.intro.get(LessonSteps.STEP_KEY, -1) == row[1] and w.intro.has(LessonSteps.DONE_KEY) == (row[1] == -1)
				and not w.intro.has("lesson_step") and not w.has_progress(), "old lesson step %d goes on at %d: %s" % [row[0], row[1], w.intro])
		w.free()


## One damaged (array) value per numeric section: the load never aborts, the damaged key falls back to
## its default and the sections after it still load (the table lists every section load_save reads as numbers; jobs and district_jobs are rejected earlier by
## the file check, see the "invalid jobs" case).
func _malformed_every_section() -> void:
	var table := [["wallet", "zl"], ["wallet", "respect"], ["best", "race"], ["police", "cautions_today"],
		["police", "cautions_day"], ["police", "escapes_total"], ["notes", "n1"], ["notes_chapters", "c1"],
		["polnoc", "track_1"], ["polnoc", "chapters"], ["tapes", "t1"], ["kadr", "k1"], ["garage", "own_red"],
		["garage", "ownc_hatch"], ["garage", "tune_hatch"], ["districts", "d1"], ["syrenki", "s1"], ["ladder", "l1"], ["cassettes", "c1"], ["napkin", "n1"], ["save", "version"]]
	for row: Array in table:
		var cfg := ConfigFile.new()
		cfg.set_value("save", "version", Wallet.VERSION)
		cfg.set_value("wallet", "zl", 7)
		cfg.set_value(row[0], row[1], [])
		cfg.set_value("napkin", "check_save_last", 1)  # the last section read: proves the load went on
		var w := Wallet.new()
		w.path = _scratch_dir.path_join("section_%s_%s.cfg" % [row[0], row[1]])
		_expect(cfg.save(w.path) == OK, "damaged %s/%s fixture writes" % row)
		w.load_save()
		_expect(w.napkin.has("check_save_last"), "damaged %s/%s does not abort the load" % row)
		w.free()


func _round_trip() -> void:
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	w.set_run_origin("padel", 12, 7)
	w.set_run_origin("chairs", 10, 9)
	w.set_meet_rematch(50, true)
	_expect(not Upgrades.boar_worn(w.keep), "a missing dashboard choice is off")
	for bad: Variant in [1, "true", [], {}, null]:
		_expect(not Upgrades.boar_worn({Upgrades.BOAR: bad}), "invalid dashboard choice %s is off" % [bad])
	_expect(w.try_keep_toggle(Upgrades.BOAR, true), "dashboard equipment saves immediately")
	w.keep_set("view_button_drives_v1", 2)
	preload("res://scripts/hints.gd").new().acknowledge_view(w)
	w.keep_set("street_pb_v1", {"Tamka":{"ms":16230,"cm":16282}})
	w.keep_set("radar_pb_v1", {"tamka_e":48})
	w.keep_set(ClosedRace.KOSZYKI_DRIVEN, true)
	var rally := Rally.new()
	rally._course_id = "karowa"
	rally.wallet = w
	rally._keep_best(78.1)
	rally._from_above = true
	rally._keep_best(82.4)
	rally.free()
	w.set_meet_night(3, 2, 160)
	w.districts = {"powisle": 20261031, "srodmiescie": 20261030}
	w.syrenki = {"s01": 20261031}
	w.intro = {"finger": 20261031, "end_seen": 20261031, "tajny_no": 2, "janusz_retry": 1}  # loop 3h slice 4
	w.napkin = {"plan_c": 20261126, "karowa": 20261127}  # the napkin (story-structure, 2026-11-26)
	w.district = "powisle"
	# Discover jobs PR 3: the visited map's bits, saved with the next save.
	_expect(w.mark_seen(0) and w.mark_seen(130) and w.mark_seen(JobPlaces.SEEN_BITS - 1) and not w.mark_seen(130) and not w.mark_seen(-1) \
			and not w.mark_seen(JobPlaces.SEEN_BITS) and Wallet.SEEN_MAX == JobPlaces.SEEN_BITS,
			"mark_seen: true when new, false again and outside")
	# Step 7: the smash counters (soft_things.gd), in [keep], saved with the next save.
	w.count_smash("fence")
	w.count_smash("fence")
	w.count_smash("hedge")
	# Step 8a: the pushed parked cars' counter, in [keep] too.
	w.count_push()
	w.count_push()
	w.count_push()
	w.pay(25, 1, "kebab")
	w.pay(10, 0)  # no kind: not a job
	_expect(w.district_jobs == {"powisle": 1}, "a job paid in Powiśle: %s" % w.district_jobs)
	_expect(int(w.jobs.get("kebab", 0)) == 5, "the job counted by kind too: %s" % w.jobs)
	var b := Wallet.new()
	b.path = _scratch
	b.load_save()
	_expect(b.keep.get("view_button_v1", false) and b.keep.get("view_button_drives_v1") == 2, "the camera introduction and its drive count survive a reload")
	_expect(b.keep.get("street_pb_v1") == {"Tamka":{"ms":16230,"cm":16282}} and b.keep.get("radar_pb_v1") == {"tamka_e":48}, "road records round-trip")
	_expect(b.keep.get(ClosedRace.KOSZYKI_DRIVEN) == true, "Koszyki's first finish survives a restart")
	var reopened := Rally.new()
	reopened._course_id = "karowa"
	reopened.wallet = b
	_expect(is_equal_approx(reopened.best(false), 78.1) and is_equal_approx(reopened.best(true), 82.4)
			and reopened.idle(), "Karowa reopens with both records and no active run")
	reopened.free()
	_expect(Upgrades.boar_worn(b.keep), "dashboard boar survives a restart")
	_expect(b.meet_rematch() == {"stake": 50, "earned": true}, "a rematch stake survives a restart")
	_expect(b.meet_night() == {"tier": 3, "place": 2, "stake": 160}, "a paid race's tier, place and stake survive a restart")
	_expect(b.run_origin("padel") == {"origin_launch": 12, "origin_run": 7} and b.run_origin("tajny").is_empty(),
			"run origins survive a restart and are scoped to the checkpoint")
	_expect(b.districts == w.districts and b.district_jobs == w.district_jobs and b.syrenki == w.syrenki,
			"round trip of the v2 sections: %s %s %s" % [b.districts, b.district_jobs, b.syrenki])
	_expect(b.zl == 1275 and b.respect == 88 and b.notes == w.notes and b.eggs == w.eggs and b.paints == w.paints
			and b.keep == w.keep and b.tracks == w.tracks, "round trip of the v1 sections: %s" % b.summary())
	_expect(b.district == "", "the district now is not saved: %s" % b.district)
	var expected_intro := w.intro.merged({StoryArc.PRESENTED_KEY + StoryArc.TAJNY_KEY: 1})
	_expect(b.intro == expected_intro and not StoryArc.may_invite(b, StoryArc.TAJNY_KEY),
			"[intro] preserves its saved fields and migrates the old refusal to manual access: %s" % b.intro)
	_expect(b.napkin == w.napkin, "round trip of [napkin] (story-structure): %s" % b.napkin)
	_expect(b.seen_count() == 3 and b.seen(0) and b.seen(130) and b.seen(JobPlaces.SEEN_BITS - 1) and not b.seen(131),
			"round trip of [seen] (discover jobs PR 3): %d squares" % b.seen_count())
	# Audit #1502: [seen] is written before the seal's end, and a garbage value loads as an empty map.
	var sealed_text := FileAccess.get_file_as_string(_scratch)
	_expect(sealed_text.find("[seen]") >= 0 and sealed_text.find("[seen]") < sealed_text.find("[end]")
			and sealed_text.ends_with("[end]\n\nok=true\n"), "[seen] is not written before the sealed [end]")
	var bits_line := sealed_text.substr(sealed_text.find("bits="), sealed_text.find("\n", sealed_text.find("bits=")) - sealed_text.find("bits="))
	_expect(bits_line.begins_with("bits=\"") and bits_line.length() > 8, "the saved [seen] line: %s" % bits_line)
	var trap := ErrorTrap.new()
	OS.add_logger(trap)
	for junk: String in ["bits=\"!!not base64%%\"", "bits=\"abc\"", "bits=42", "bits=\"=AAA\"",
			"bits=\"A===\"", "bits=\"AA=A\"", "bits=\"%s\"" % "AAAA".repeat(Wallet.SEEN_MAX / 24 + 1)]:
		var f := FileAccess.open(_scratch, FileAccess.WRITE)
		f.store_string(sealed_text.replace(bits_line, junk))
		f.close()
		var g := Wallet.new()
		g.path = _scratch
		var errors := trap.total
		g.load_save()
		_expect(trap.total == errors, "a garbage [seen] value emitted an engine error: %s" % junk.left(32))
		_expect(g.seen_count() == 0 and g.zl == b.zl and g.intro == b.intro and g.keep == b.keep,
				"a garbage [seen] value (%s) should clear only the visited map" % junk.left(32))
		g.free()
	OS.remove_logger(trap)
	var f2 := FileAccess.open(_scratch, FileAccess.WRITE)
	f2.store_string(sealed_text)
	f2.close()
	_expect(b.smashed("fence") == 2 and b.smashed("hedge") == 1 and b.smashed("wall") == 0,
			"round trip of the smash counters (step 7): fence %d, hedge %d" % [b.smashed("fence"), b.smashed("hedge")])
	_expect(b.pushed_cars() == 3, "round trip of the pushed cars' counter (step 8a): %d" % b.pushed_cars())
	b.clear_run_origin("padel")
	_expect(b.run_origin("padel").is_empty() and b.run_origin("chairs").origin_run == 9, "only the settled origin goes")
	b.reset()
	_no_choices(b, "reset")
	_expect(b.districts.is_empty() and b.district_jobs.is_empty() and b.syrenki.is_empty() and b.intro.is_empty() and b.napkin.is_empty() and b.zl == 0, "reset() left %s" % b.summary())
	_expect(b.smashed("fence") == 0, "reset() left the smash counters: %d" % b.smashed("fence"))
	_expect(b.pushed_cars() == 0, "reset() left the pushed cars' counter: %d" % b.pushed_cars())
	_expect(b.seen_count() == 0, "reset() left the visited map: %d squares" % b.seen_count())
	_expect(b.meet_rematch().is_empty(), "reset() clears the rematch checkpoint")
	_expect(b.meet_night().is_empty(), "reset() clears the night meet checkpoint")
	w.free()
	b.free()


## Older builds knew [keep] and kept [seen] as an unknown section, even through New Game.
func _seen_after_downgrade() -> void:
	_drop(_scratch)
	var old := ConfigFile.new()
	old.set_value("save", "version", Wallet.VERSION)
	old.set_value("wallet", "zl", 40)
	old.set_value("seen", "bits", "AQ==")
	old.save(_scratch)
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	_expect(w.seen(0), "an unstamped visited map from the first [seen] build should still load")
	w.save()
	w.free()
	_expect(old.load(_scratch) == OK, "the upgraded save reads")
	# A normal downgrade save preserves [keep]. New Game wipes it but copies unknown [seen].
	old.set_value("wallet", "zl", 50)
	old.save(_scratch)
	var continued := Wallet.new()
	continued.path = _scratch
	continued.load_save()
	_expect(continued.seen(0) and continued.zl == 50, "continuing on the older build lost the visited map")
	continued.free()
	if old.has_section("keep"):
		old.erase_section("keep")
	old.set_value("wallet", "zl", 20)  # the player already earned money in the new career
	old.save(_scratch)
	var fresh := Wallet.new()
	fresh.path = _scratch
	fresh.load_save()
	_expect(fresh.seen_count() == 0 and fresh.zl == 20, "New Game on an older build inherited the last career's visited map")
	fresh.free()
	_drop(_scratch)


## A v3 save with historical jobs receives earned marks during migration to v4.
## The meet's middle race leaves that chapter open.
func _old_story() -> void:
	_drop(_scratch)
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", 3)
	cfg.set_value("wallet", "zl", 300)
	cfg.set_value("jobs", "meet_race", 2)
	cfg.set_value("jobs", "boat_race", 1)
	cfg.set_value("intro", "tajny", 3)
	cfg.set_value("intro", "tajny_won", 1)
	cfg.set_value("intro", Wallet.FIRST_WIN_KEY, Wallet.FIRST_WIN_SKIPPED)
	cfg.save(_scratch)
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	_expect(w.loaded_version == 3 and w.migrated_from == 3
			and w.intro.get(Wallet.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED,
			"v3 to v4 preserves the normalized opening result")
	_expect(StoryArc.is_gold("tajny", w.intro), "an old settled Tajny win loads as gold: %s" % w.intro)
	_expect(w.intro.has("qdone_boat"), "an old save's finished boat race is not done in the save: %s" % w.intro)
	_expect(not w.intro.has("qdone_meet"), "the night meet's middle race marked the meet done (Astra #9): %s" % w.intro)
	QuestBook.mark_result(w.intro, "meet", false)
	w.pay(0, 5, "meet_drag")  # the modern result writes its own earned mark
	w.free()
	var b := Wallet.new()
	b.path = _scratch
	b.load_save()
	_expect(b.loaded_version == Wallet.VERSION and b.migrated_from == 0
			and b.intro.has("qdone_meet") and b.intro.has("qdone_boat") and int(b.intro.get("tajny", 0)) == 3,
			"the settled marks did not survive a save and load: %s" % b.intro)
	b.save()
	b.free()
	# Once: the settled save, loaded again, gets nothing more written into it by the load.
	var file := ConfigFile.new()
	file.load(_scratch)
	_expect(file.has_section_key("intro", "qgold_tajny"), "the backfilled gold mark is written with the next save")
	var on_disk := {}
	for key in file.get_section_keys("intro"):
		on_disk[key] = int(file.get_value("intro", key))
	var c := Wallet.new()
	c.path = _scratch
	c.load_save()
	_expect(c.intro == on_disk and on_disk.has("qdone_meet"), "the second load settled again: %s, the file %s" % [c.intro, on_disk])
	_expect(not StoryArc.settle_old(c.intro, c.jobs), "a settled save still has something to settle: %s" % c.intro)
	# Astra #17: a replay's run mark keeps its value (quest_book.gd RUN_REPLAY) through a save and a load,
	# so a replay cut short by a closed app is still told from an old stray mark next launch.
	QuestBook.mark_run(c.intro, "boat", true)
	c.save()
	c.free()
	var e := Wallet.new()
	e.path = _scratch
	e.load_save()
	_expect(int(e.intro.get(QuestBook.RUN_KEY + "boat", 0)) == QuestBook.RUN_REPLAY and QuestBook.cut_short(e.intro, "boat"),
			"a replay's run mark did not survive a save and load as a replay: %s" % e.intro)
	e.free()
	_drop(_scratch)


## In the six-chapter story, finishing Smoła owed the call for chapter 5 (the meet).
func _old_story_handoff() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 300)
	for id: String in ["tajny", "tesla", "padel", "smola"]:
		cfg.set_value("intro", "qdone_" + id, 1)
	cfg.set_value("intro", Wallet.OWED_CHAPTER_KEY, 5)
	cfg.save(_scratch)
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	_expect(w.keep.get(Wallet.OWED_CHAPTER_ID_KEY) == "chairs" and not w.intro.has(Wallet.OWED_CHAPTER_KEY),
			"a six-chapter save did not migrate the owed call to the next unfinished chapter: %s" % w.intro)
	w.save()
	w.free()
	# The previous v2 build casts every intro value to int and passes keep through unchanged.
	cfg.clear()
	_expect(cfg.load(_scratch) == OK, "read the save on rollback")
	for key in cfg.get_section_keys("intro"):
		cfg.set_value("intro", key, int(cfg.get_value("intro", key)))
	cfg.save(_scratch)
	var again := Wallet.new()
	again.path = _scratch
	again.load_save()
	_expect(again.keep.get(Wallet.OWED_CHAPTER_ID_KEY) == "chairs", "the owed chapter ID did not survive a rollback save")
	# A save already written with the string in intro must upgrade too.
	cfg.set_value("intro", Wallet.OWED_CHAPTER_ID_KEY, "chairs")
	if cfg.has_section_key("keep", Wallet.OWED_CHAPTER_ID_KEY):
		cfg.erase_section_key("keep", Wallet.OWED_CHAPTER_ID_KEY)
	cfg.save(_scratch)
	again.free()
	again = Wallet.new()
	again.path = _scratch
	again.load_save()
	again.save()
	cfg.clear()
	_expect(cfg.load(_scratch) == OK and cfg.get_value("keep", Wallet.OWED_CHAPTER_ID_KEY, "") == "chairs"
			and not cfg.has_section_key("intro", Wallet.OWED_CHAPTER_ID_KEY), "the intro string was not migrated to keep")
	again.free()
	_drop(_scratch)


## Chair race PR 3a (chair-race.md 13.9, critique-2 items 17 and 18): no new section, no version bump.
func _chairs() -> void:
	_drop(_scratch)
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	w.district = "wola"
	var jobs0 := w.jobs_done()
	w.pay(60, 10, "chair_gp")
	w.pay(25, 1, "kebab")
	_expect(w.district_jobs == {"wola": 1}, "the chair race counted in the district: %s" % w.district_jobs)
	_expect(w.jobs_done() == jobs0 + 1 and int(w.jobs.get("chair_gp", 0)) == 1,
			"the chair race counted as a job done (%d, want %d) or not by kind: %s" % [w.jobs_done(), jobs0 + 1, w.jobs])
	_expect(w.record("chair_gp_lap_tour_r1", 17.84, 0.01), "the first chair lap is a record")
	_expect(not w.record("chair_gp_lap_tour_r1", 17.836, 0.01), "17.836 against 17.84 kept is a record (snap first, then compare)")
	_expect(w.record("chair_gp_lap_tour_r1", 17.72, 0.01) and is_equal_approx(w.best_time("chair_gp_lap_tour_r1"), 17.72),
			"17.72 did not replace 17.84: %s" % w.best_time("chair_gp_lap_tour_r1"))
	_expect(w.record("race_0", 61.44) and is_equal_approx(w.best_time("race_0"), 61.4), "the default step is no longer 0.1")
	w.record("chair_gp_tour_r1", 58.31, 0.01)
	w.keep["chair_league"] = "etat"
	w.keep["chair_wins"] = 2
	w.keep["chair_races"] = 7
	w.keep["chair_first_staz"] = 20261203
	w.keep["chair_day"] = 20261203
	w.keep["chair_paid"] = 3
	w.keep["chair_rev"] = 1
	w.save()
	var b := Wallet.new()
	b.path = _scratch
	b.load_save()
	for k in ["chair_league", "chair_wins", "chair_races", "chair_first_staz", "chair_day", "chair_paid", "chair_rev"]:
		_expect(b.keep.get(k) == w.keep.get(k), "[keep] %s round trip: %s, want %s" % [k, b.keep.get(k), w.keep.get(k)])
	_expect(is_equal_approx(b.best_time("chair_gp_lap_tour_r1"), 17.72) and is_equal_approx(b.best_time("chair_gp_tour_r1"), 58.31),
			"the chair records round trip: %s" % b.best)
	_expect(b.best_time("chair_gp_lap_tour_r2") < 0.0, "a record of another rev is read")
	w.free()
	b.free()
	_drop(_scratch)
	# An old save (the version-1 fixture: no [keep] chair_*, no rev, a record kept by the old record()):
	# it loads as before, the chair race starts from nothing, and the old record keeps its value.
	_v1_fixture().save(_scratch)
	var o := Wallet.new()
	o.path = _scratch
	o.load_save()
	_expect(not o.keep.has("chair_rev") and not o.keep.has("chair_league"), "an old save has chair values: %s" % o.keep)
	_expect(o.best_time("chair_gp_lap_tour_r1") < 0.0, "an old save has a chair record")
	_expect(is_equal_approx(o.best_time("race_0"), 61.4), "the old record race_0 loaded as %s, want 61.4" % o.best_time("race_0"))
	_expect(not o.record("race_0", 61.43) and is_equal_approx(o.best_time("race_0"), 61.4),
			"61.43 (61.4 snapped) beat the old 61.4: %s" % o.best_time("race_0"))
	_expect(o.record("race_0", 61.34) and is_equal_approx(o.best_time("race_0"), 61.3),
			"61.34 did not replace the old 61.4 as 61.3: %s" % o.best_time("race_0"))
	# PR 3b: an old save is not invited, has no ghost, medal or chair, and keeps unknown keys untouched.
	_expect(not ChairRace.invited(o) and ChairRace.ghost_of(o, "tour").is_empty() and ChairRace.skin_of(o) == "office"
			and ChairRace.medals_of(o) == {"staz": 0, "etat": 0, "zarzad": 0}, "an old save has after-hours values")
	o.free()
	_drop(_scratch)
	_chairs_3b()


## A broken Karowa record must let QUESTS open and be replaceable at the next finish.
func _malformed_rally_record() -> void:
	var stage: Dictionary = Rally.RallyStage.stage_table()[0]
	var id := str(stage["id"])
	var version := int(stage["version"])
	var trap := ErrorTrap.new()
	OS.add_logger(trap)
	for record: Dictionary in [{"v": version, "behind": [], "above": 82.4}, {"v": [], "behind": 78.1}]:
		var cfg := ConfigFile.new()
		cfg.set_value("wallet", "zl", 20)
		cfg.set_value("keep", Rally.KEEP, {id: record})
		_expect(cfg.save(_scratch_bad) == OK, "Karowa malformed record fixture saves")
		var w := Wallet.new()
		w.path = _scratch_bad
		w.load_save()
		var errors := trap.total
		var facts := QuestBook.rally_facts(w)
		var tabs := QuestBook.tabs({"rally": facts, "entries": [{"group": "rally", "pl": "Karowa", "en": "Karowa"}]})
		var rivals: Array[Dictionary] = tabs.filter(func(tab: Dictionary) -> bool: return tab["key"] == "rivals")
		_expect(trap.total == errors and not rivals.is_empty() and not rivals[0]["items"].is_empty()
				and facts["records"].size() == int(record.has("above")), "QUESTS omits the bad Karowa record without a conversion error")
		var rally := Rally.new()
		rally.wallet = w
		rally.hud = Fakes.Hud.new()
		rally._sign = Rally.RallySign.new()
		rally._scene = preload("res://scripts/rally_scene.gd").new()
		rally.word_group = "rally"
		rally._course_id = id
		rally.way = Rally.RallyStage.new()
		rally.way.medals = stage["medals"]
		rally.race_t = 80.0
		rally._over_line()
		var back := Wallet.new()
		back.path = _scratch_bad
		back.load_save()
		rally.wallet = back
		_expect(trap.total == errors and is_equal_approx(rally.best(false), 80.0)
				and (not record.has("above") or is_equal_approx(rally.best(true), 82.4)),
				"the next Karowa finish repairs the bad record and preserves the other valid view")
		rally._sign.free()
		rally._scene.free()
		rally.hud.free()
		rally.free()
		back.free()
		w.free()
	OS.remove_logger(trap)


## Both builds share the same wallet version. Opening the new UI leaves the archived data untouched.
func _cup_saves() -> void:
	_drop(_scratch)
	var archive := [{"name": "Colleague", "lap": 19123, "chair": 2}]
	var legacy_keys := Floor.cup_record_keys("previous")
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 0)
	cfg.set_value("wallet", "respect", 0)
	cfg.set_value("keep", "chair3d_laps", archive)
	cfg.set_value("keep", "chair3d_duel", true)
	cfg.set_value("best", legacy_keys[0], 19.12)
	cfg.set_value("best", legacy_keys[1], 60.05)
	cfg.set_value("best", "chair_ah_lap_floor38_r2", 56.123)
	cfg.set_value("keep", "chair_ghost_floor38_r2", "fixture")
	cfg.set_value("keep", "chair3d_appeal", {"ms": 21001})
	cfg.set_value("keep", "chair_medal_floor38", 2)
	_expect(cfg.save(_scratch) == OK, "write the pre-picker Floor 38 save")
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	var prefs := Floor.clean_prefs(w.keep)
	_expect(prefs.chair3d_level == "specialist" and prefs.chair3d_duel and prefs.chair3d_laps == archive
		and prefs.chair3d_wins_v2 == {"intern": 0, "specialist": 0, "director": 0},
		"old Floor 38 save defaults to Specialist and keeps its modifier and archive")
	var boards: Dictionary = prefs.chair3d_laps_v2
	_expect(boards.size() == 6 and boards.values().all(func(rows: Array) -> bool: return rows.is_empty()),
		"old Cup rows stay in Previous Cups")
	for i in boards.size():
		var id: String = boards.keys()[i]
		var row := {"name": "Colleague", "lap": 18001 + i, "chair": 2, "driver": i, "kit": 1}
		boards[id].append(row)
		for key: String in Floor.cup_record_keys(id):
			var t := float(row.lap) / 1000.0
			_expect(w.record(key, t, 0.001) and not w.record(key, t, 0.001)
				and w.record(key, t - 0.001, 0.001), "equal time and 1 ms improvement for " + key)
	w.keep_set("chair3d_laps_v2", boards)
	w.keep_set("chair3d_wins_v2", {"intern": 1, "specialist": 2, "director": 3})
	w.keep_set("chair3d_level", "director")
	var downgraded := Wallet.new()
	downgraded.path = _scratch
	downgraded.load_save()
	_expect(downgraded.loaded_version == Wallet.VERSION and downgraded.keep.chair3d_laps == archive
		and downgraded.best_time(legacy_keys[0]) == 19.12 and downgraded.best_time(legacy_keys[1]) == 60.05
		and downgraded.best_time(ChairRace.ah_key("floor38")) == 56.123
		and downgraded.keep[ChairRace.ghost_key("floor38")] == "fixture"
		and downgraded.keep.chair3d_appeal == {"ms": 21001} and downgraded.keep.chair_medal_floor38 == 2,
		"the prior build's record and solo keys still load from the new save")
	downgraded.keep_set("chair3d_duel", false)  # The prior build knows this key and round-trips the rest.
	w.free()
	w = Wallet.new()
	w.path = _scratch
	w.load_save()
	var reopened := Floor.clean_prefs(w.keep)
	_expect(reopened.chair3d_level == "director" and not reopened.chair3d_duel
		and reopened.chair3d_wins_v2 == {"intern": 1, "specialist": 2, "director": 3}
		and reopened.chair3d_laps_v2 == boards, "a save through the prior build preserves all six Cup boards")
	for id: String in boards:
		for key: String in Floor.cup_record_keys(id):
			var t := (int(boards[id][0].lap) - 1) / 1000.0
			_expect(roundi(w.best_time(key) * 1000.0) == roundi(t * 1000.0)
				and not w.record(key, t, 0.001), "milliseconds round-trip for " + key)
	var zoe := {"name": "Zoe", "lap": 20000.0, "chair": 2, "driver": 0, "kit": 1}
	var ada := {"name": "Ada", "lap": 20000, "chair": 0, "driver": 1, "kit": 2}
	w.keep_set("chair3d_laps_v2", {"specialist_0": [zoe, ada, zoe.merged({"chair": 5}, true),
		zoe.merged({"lap": INF}, true), zoe.merged({"driver": 10}, true),
		ada.merged({"lap": 1000.5}, true), ada.merged({"kit": -1}, true), "row", {}],
		"director_0": false, "other_1": [ada]})
	w.keep_set("chair3d_wins_v2", {"specialist": -1, "director": INF, "intern": 1.5, "other": 7})
	w.keep_set("chair3d_level", ["director"])
	var bad_key: String = Floor.cup_record_keys("director_1")[0]
	w.best[bad_key] = false
	w.save()
	downgraded.free()
	downgraded = Wallet.new()
	downgraded.path = _scratch
	downgraded.load_save()
	prefs = Floor.clean_prefs(downgraded.keep)
	_expect(prefs.chair3d_level == "specialist" and prefs.chair3d_wins_v2 == {"intern": 0, "specialist": 0, "director": 0}
		and prefs.chair3d_laps_v2.size() == 6 and prefs.chair3d_laps_v2.director_0.is_empty()
		and prefs.chair3d_laps_v2.specialist_0 == [ada, zoe.merged({"lap": 20000}, true)]
		and downgraded.best_time(bad_key) < 0.0 and downgraded.record(bad_key, 19.001, 0.001),
		"damaged boards and bests are repaired on read, keeping equal first achievements in name order")
	_expect(Floor.clean_prefs({"chair3d_laps_v2": [ada]}).chair3d_laps_v2.specialist_0.is_empty(),
		"a non-dictionary board index falls back to empty boards")
	w.free()
	downgraded.free()
	_drop(_scratch)


## PR 3b (chair-race.md 13.12): the invite, the after-hours ghost (base64 text in [keep] under the rev) and
## its best lap in [best], the medals, the picked chair: `keep_set` saves at once and every value round-trips;
## another rev's ghost stays in the file, unread.
func _chairs_3b() -> void:
	_drop(_scratch)
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	var poses := PackedVector3Array()
	for i in 210:
		poses.append(Vector3(10.0 + i * 0.2, 5.0 + sin(i * 0.1), i * 0.03))
	var g := Ghost.encode(poses)
	var text := Ghost.to_text(g)
	w.keep_set("tapczan_office_played", 1)
	w.keep_set("chair_invited", 1)
	w.keep_set(ChairRace.ghost_key("tour"), text)
	w.keep_set("chair_ghost_tour_r1", "AQAAAAAAAAAAAAAA")
	_expect(w.record(ChairRace.ah_key("tour"), 20.024, 0.01), "the first after-hours lap is a record")
	w.keep_set("chair_medal_staz", 3)
	w.keep_set("chair_medal_etat", 1)
	w.keep_set("chair_skin", "gaming")
	var on_disk := FileAccess.get_file_as_string(_scratch)
	_expect(on_disk.contains("chair_skin") and on_disk.contains(ChairRace.ghost_key("tour")), "keep_set did not save at once")
	w.keep_set("nothing", 1)
	w.keep_set("nothing", null)
	_expect(not w.keep.has("nothing"), "keep_set(null) did not erase the key")
	var b := Wallet.new()
	b.path = _scratch
	b.load_save()
	for k in ["tapczan_office_played", "chair_invited", "chair_medal_staz", "chair_medal_etat", "chair_skin", ChairRace.ghost_key("tour")]:
		_expect(b.keep.get(k) == w.keep.get(k), "[keep] %s round trip: %s" % [k, str(b.keep.get(k)).left(40)])
	_expect(ChairRace.ghost_of(b, "tour") == g and Ghost.samples(ChairRace.ghost_of(b, "tour")) == 210, "the ghost did not round-trip")
	_expect(is_equal_approx(b.best_time(ChairRace.ah_key("tour")), 20.02), "the after-hours lap %s" % b.best_time(ChairRace.ah_key("tour")))
	_expect(ChairRace.invited(b) and ChairRace.skin_of(b) == "gaming" and ChairRace.medals_of(b)["staz"] == 3, "the 3b values read back")
	_expect(b.keep.has("chair_ghost_tour_r1"), "another rev's ghost was dropped from the file (it stays, unread)")
	print("check_save: chair race 3b: a ghost of 210 samples is %d bytes, %d characters in the save" % [g.size(), text.length()])
	w.free()
	b.free()
	_drop(_scratch)


## A legacy refusal or PÓŹNIEJ becomes a permanent invitation, including on a second load.
func _story_sms_migration() -> void:
	var path := _scratch_dir.path_join("story-sms.cfg")
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 300)
	cfg.set_value("intro", "tajny", 3)
	cfg.set_value("intro", "tajny_no", 1)
	cfg.set_value("intro", "qskip_boat", 1)
	cfg.set_value("jobs", "boat_race", 1)
	cfg.set_value("keep", Wallet.OWED_CHAPTER_ID_KEY, "tesla")
	cfg.set_value("keep", Wallet.OWED_LATER_KEY, true)
	cfg.save(path)
	for pass_index in 2:
		var w := Wallet.new()
		w.path = path
		w.load_save()
		_expect(w.intro.has("qskip_boat") and not StoryArc.is_done("boat", w.intro, w.jobs),
				"a modern skip stays separate from a historical boat job")
		_expect(QuestBook.StoryArc.presented(w.intro, "tajny") and QuestBook.StoryArc.presented(w.intro, "tesla")
				and not w.keep.has(Wallet.OWED_CHAPTER_ID_KEY) and w.zl == 300,
				"legacy decline and PÓŹNIEJ survive load %d with manual access and the same reward" % pass_index)
		w.save()
		w.free()

	# A build that stored a numeric chapter ID cannot revive an invalid debt or cause mixed-type comparisons.
	cfg.set_value("keep", Wallet.OWED_CHAPTER_ID_KEY, 2)
	cfg.save(path)
	var invalid := Wallet.new()
	invalid.path = path
	invalid.load_save()
	_expect(not invalid.keep.has(Wallet.OWED_CHAPTER_ID_KEY) and not invalid.keep.has(Wallet.OWED_LATER_KEY),
			"an invalid numeric chapter debt is cleared during load")
	invalid.free()
	_drop(path)


func _newer() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION + 1)
	cfg.set_value("wallet", "zl", 500)
	cfg.set_value("next_thing", "x", 1)
	cfg.set_value("intro", "tajny_no", 1)
	cfg.set_value("intro", "janusz_retry", 1)
	cfg.set_value("keep", "run_origin", {"padel": {"launch": 4, "run": 3}})
	cfg.set_value("keep", "radar_pb_v1", {"tamka_e":48})
	cfg.save(_scratch_new)
	var before := FileAccess.get_file_as_string(_scratch_new)
	var w := Wallet.new()
	w.path = _scratch_new
	w.load_save()
	_expect(w.intro.get("tajny_no") == 1 and w.intro.get("janusz_retry") == 1, "newer save reads the pending choice")
	_expect(w.run_origin("padel") == {"origin_launch": 4, "origin_run": 3}, "read-only origin")
	_expect(w.newer and w.zl == 500, "a newer save: newer %s, %d zł" % [w.newer, w.zl])
	var main: GDScript = load("res://scripts/main.gd")
	var notes: Dictionary = main.get_script_constant_map().get("SAVE_NOTES", {})
	_expect(notes.has(w.load_note) and str(notes[w.load_note][3]).contains("will not be saved"),
			"a newer save supplies the player with a read-only session warning")
	_expect(w.keep.get("radar_pb_v1") == {"tamka_e":48}, "a road PB is readable in a newer save")
	w.keep_set("radar_pb_v1", {"tamka_e":56})
	w.pay(100, 1, "kebab")
	_expect(FileAccess.get_file_as_string(_scratch_new) == before, "a newer save was overwritten")
	_expect(not FileAccess.file_exists(w.backup_path(Wallet.VERSION + 1)), "a newer save got a backup")
	w.free()


func _nosave() -> void:
	var w := Wallet.new()
	w.persistent = false
	w.path = _scratch_off
	w.load_save()
	w.district = "praga"
	w.keep_set("radar_pb_v1", {"tamka_e":48})
	w.pay(50, 2, "race")
	w.find_egg("palma", 20261031)
	w.districts["praga"] = 20261031
	w.save()
	w.reset()
	_expect(not FileAccess.file_exists(_scratch_off), "--nosave wrote %s" % _scratch_off)
	# A v1 file under --nosave: not read, not migrated, no backup.
	_v1_fixture().save(_scratch_off)
	var off := Wallet.new()
	off.persistent = false
	off.path = _scratch_off
	off.load_save()
	_expect(off.zl == 0 and off.loaded_version == 0 and not FileAccess.file_exists(off.backup_path(1)), "--nosave read or backed up a v1 file")
	w.free()
	off.free()


func _missing() -> void:
	var w := Wallet.new()
	w.path = _scratch_dir.path_join("check_save_missing.cfg")
	w.load_save()
	_expect(w.zl == 0 and w.loaded_version == 0 and w.migrated_from == 0 and w.paint == "red" and w.districts.is_empty(),
			"a missing file: %s" % w.summary())
	w.free()


## Freeze the profile fields written by the build before the shop write fix.
func _upgrade_profile() -> void:
	var profile_path := _scratch_dir.path_join("upgrade-profile.cfg")
	var settings_path := _scratch_dir.path_join("upgrade-settings.cfg")
	var career := ConfigFile.new()
	var paints := {"green": 20261220, "black": 20261224}
	var cars := {"bolonez": 20261221, "mjata": 20261224}
	var tune := {"engine": 2, "tyres": 3, "roof_tree": 1}
	var jobs := {"kebab": 13, "podwozka": 7}
	var best := {"race_0": 61.4, "race_1": 54.7}
	var story := {"lesson_done": 1, "opening_rules": 1, "tajny": 3, "tajny_won": 1,
			"qinvite_tajny": 1, "qtried_tajny": 1, "qdone_tajny": 1, "qgold_tajny": 1}
	var kept := {"roof_on": "roof_tree", "saving_for": "wing"}
	career.set_value("save", "sealed", true)
	career.set_value("save", "version", 4)
	career.set_value("wallet", "zl", 1200)
	career.set_value("wallet", "respect", 86)
	for section: String in ["jobs", "best", "intro", "keep"]:
		var values: Dictionary = {"jobs": jobs, "best": best, "intro": story, "keep": kept}[section]
		for key: String in values:
			career.set_value(section, key, values[key])
	career.set_value("garage", "paint", "black")
	career.set_value("garage", "car", "mjata")
	career.set_value("garage", "nitro", true)
	for key: String in paints:
		career.set_value("garage", "own_" + key, paints[key])
	for key: String in cars:
		career.set_value("garage", "ownc_" + key, cars[key])
	for key: String in tune:
		career.set_value("garage", "tune_" + key, tune[key])
	career.set_value("end", "ok", true)
	var camera := ConfigFile.new()
	camera.set_value("meta", "version", 2)
	camera.set_value("display", "camera_view", 3)  # Rising
	_expect(career.save(profile_path) == OK and camera.save(settings_path) == OK, "upgrade fixtures written")
	for stage: String in ["load", "reload"]:
		var w := Wallet.new()
		w.path = profile_path
		w.load_save()
		var s := Settings.new()
		s.path = settings_path
		s.device = ""
		s.load_file()
		_expect(w.load_note == "" and w.loaded_version == 4 and w.zl == 1200 and w.respect == 86,
				"upgrade %s: the same career and wallet" % stage)
		_expect(w.jobs == jobs and w.jobs_done() == 20 and w.best == best and w.intro == story and w.keep == kept,
				"upgrade %s: jobs, records, story and kept progress" % stage)
		_expect(w.car == "mjata" and w.cars == cars and w.paint == "black" and w.paints == paints
				and w.tune == tune and w.nitro, "upgrade %s: cars, paints, tuning and nitro" % stage)
		_expect(s.loaded_version == 2 and s.camera_view == 3, "upgrade %s: Rising camera view" % stage)
		if stage == "load":
			w.save()
			s.save()
			_expect(w.save_error == OK and s.last_save_ok, "upgrade: career and settings were written")
		w.free()


func _settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "scheme", 1)
	cfg.set_value("world", "traffic", 3)
	cfg.set_value("world", "quality", 2)  # High before loop G1: Auto, once
	cfg.save(_scratch_set)
	var s := Settings.new()
	s.path = _scratch_set
	s.load_file()
	_expect(s.loaded_version == 1 and s.controls == 1 and s.traffic == 3 and s.quality == Settings.AUTO,
			"settings v1: version %d, %s" % [s.loaded_version, s.summary()])
	s.save()
	var out := ConfigFile.new()
	out.load(_scratch_set)
	_expect(int(out.get_value("meta", "version", 0)) == Settings.VERSION, "settings: the save wrote version %s" % out.get_value("meta", "version", "-"))
	var t := Settings.new()
	t.path = _scratch_set
	t.load_file()
	_expect(t.loaded_version == Settings.VERSION and t.controls == 1 and t.traffic == 3 and t.quality == Settings.AUTO,
			"settings v2 reloaded: version %d, %s" % [t.loaded_version, t.summary()])
	out.set_value("meta", "version", Settings.VERSION + 1)
	out.save(_scratch_set)
	var before := FileAccess.get_file_as_string(_scratch_set)
	var n := Settings.new()
	n.path = _scratch_set
	n.load_file()
	n.controls = 2
	n.save()
	_expect(n.newer and FileAccess.get_file_as_string(_scratch_set) == before, "settings: a newer file was overwritten")
	var off := Settings.new()
	off.persistent = false
	off.path = _scratch_dir.path_join("check_save_settings_off.cfg")
	off.save()
	_expect(not FileAccess.file_exists(off.path), "settings: --nosave wrote a file")


## Two drivable surfaces at the same x/z, so the resume height can be checked without a city.
class Flyover extends Fakes.FlatMap:
	func ground_height(_x: float, _z: float) -> float:
		return 37.2

	func drive_height(_x: float, _z: float, near_y: float) -> float:
		return 31.2 if near_y < 36.0 else 37.2


func _resume() -> void:
	var w := Wallet.new()
	w.path = _scratch
	w.load_save()
	w.reset()
	w.played()  # in play: saves stamp seen_at (first10.gd `begin`)
	_expect(not w.has_progress() and w.resume_spot().is_empty(), "a wiped save has progress: %s" % w.summary())
	w.intro[LessonSteps.DONE_KEY] = 1
	_expect(not w.has_progress(), "the control lesson alone counted as progress: %s" % w.summary())
	w.intro.erase(LessonSteps.DONE_KEY)
	w.intro[LessonSteps.STEP_KEY] = LessonSteps.LessonStep.STEER
	w.save()
	var lesson := Wallet.new()
	lesson.path = _scratch
	lesson.load_save()
	_expect(lesson.intro.get(LessonSteps.STEP_KEY) == LessonSteps.LessonStep.STEER and not lesson.has_progress(),
			"the next lesson step round-trips without counting as career progress")
	lesson.free()
	_expect(w.remember_spot(Vector3(-696.0, 31.2, -1279.0), 1.25, false, 1793000000), "the first spot not written")
	_expect(not w.remember_spot(Vector3(-693.0, 31.2, -1279.0), 0.5, false, 1793000005), "a spot 3 m away was written")
	_expect(w.remember_spot(Vector3(-693.0, 31.2, -1279.0), 0.5, true, 1793000006), "into a tunnel (same place) not written")
	_expect(w.remember_spot(Vector3(-680.0, 31.2, -1279.0), 0.5, true, 1793000010), "a spot 13 m away not written")
	_expect(w.has_progress(), "a kept spot is not progress")
	var b := Wallet.new()
	b.path = _scratch
	b.load_save()
	# Onboarding phase 2 (13 Dec, P4): the save carries when it was last in play; read at load.
	_expect(b.away_seconds() >= 0 and b.away_seconds() < 60, "a save written just now loads as just played (%d s away)" % b.away_seconds())
	_expect(Wallet.away_from(1000, 1000 + 72 * 3600) == 72 * 3600 and Wallet.away_from(-1, 5) == -1 and Wallet.away_from(2000, 1000) == -1,
			"away_from: the gap, unknown without a stamp, unknown for a clock that went back")
	# Codex review 13 Dec #9: a launch that never began play (title only) saves without moving the stamp.
	var old_stamp := int(b.session.get(Wallet.SEEN_AT, 0)) - 80 * 3600
	b.session[Wallet.SEEN_AT] = old_stamp
	b.save()
	var later := Wallet.new()
	later.path = _scratch
	later.load_save()
	_expect(later.away_seconds() >= 80 * 3600, "a save before play began moved seen_at (%d s away)" % later.away_seconds())
	later.free()
	var spot := b.resume_spot()
	_expect(is_equal_approx((spot[0] as Vector3).y, 31.2), "Continue remembers the parked car's height below a flyover")
	_expect(spot.size() == 3 and (spot[0] as Vector3).is_equal_approx(Vector3(-680.0, 31.2, -1279.0)) and is_equal_approx(float(spot[1]), 0.5)
			and spot[2] == true and int(b.session.get("at", 0)) == 1793000010, "the spot's round trip: %s" % [spot])
	_expect(b.remember_spot(Vector3(-680.0, 37.2, -1279.0), 0.5, true, 1793000011),
			"going up a level at the same x/z updates the kept height")
	# An unsealed legacy file can end partway through the session section.
	var partial := ConfigFile.new()
	partial.set_value("save", "version", Wallet.VERSION)
	partial.set_value("wallet", "zl", 0)
	partial.set_value("session", "x", -680.0)
	partial.set_value("session", "y", 31.2)
	partial.save(_scratch)
	var repaired := Wallet.new()
	repaired.path = _scratch
	repaired.load_save()
	var next := Vector3(-680.0, 31.2, -1279.0)
	_expect(repaired.resume_spot().is_empty() and repaired.remember_spot(next, 0.5, false, 1793000012)
			and repaired.resume_spot()[0] == next, "A23 a legacy session with x but no z cannot be repaired")
	repaired.free()
	b.pay(40, 2, "kebab")
	b.intro[LessonSteps.STEP_KEY] = LessonSteps.LessonStep.STEER
	b.save()
	# Exercise the spawn-height choice before it is handed to the lane snap.
	var main: Node = load("res://scripts/main.gd").new()
	var flyover := Flyover.new()
	main.wallet = b
	main.map = flyover
	b.session["y"] = 31.2
	b.session["tunnel"] = 0
	main._resume_start()
	_expect(is_equal_approx(main._start_height(), 31.2), "the resume spawns on the surface below the flyover")
	b.session.erase("y")
	_expect(is_equal_approx(main._start_height(), 37.2), "a legacy spot keeps the top-surface fallback")
	main.free()
	flyover.free()
	b.free()
	w.free()
	# NOWA GRA: the old file copied to save.prev.cfg, then everything wiped and written.
	var before := FileAccess.get_file_as_string(_scratch)
	var c := Wallet.new()
	c.path = _scratch
	c.load_save()
	_expect(c.zl == 40 and c.has_progress() and c.intro.has(LessonSteps.STEP_KEY), "before the new game: %s" % c.summary())
	c.keep_set("street_pb_v1", {"Tamka":{"ms":15000,"cm":15000}})
	c.keep_set("radar_pb_v1", {"tamka_e":42})
	before = FileAccess.get_file_as_string(_scratch)
	_expect(c.start_over(), "start_over refused")
	_expect(FileAccess.get_file_as_string(c.previous_path()) == before, "the old save not kept as %s" % c.previous_path())
	_expect(c.zl == 0 and not c.has_progress(), "start_over left %s" % c.summary())
	var d := Wallet.new()
	d.path = _scratch
	d.load_save()
	_expect(not d.keep.has("street_pb_v1") and not d.keep.has("radar_pb_v1"), "New Game clears old road records")
	_expect(d.zl == 0 and d.resume_spot().is_empty() and d.jobs.is_empty() and not d.has_progress()
			and d.intro.get(Wallet.DELIVERY_CHOICE_KEY) == First10.DeliveryPick.WAITING,
			"a new game arms the first-delivery choice and keeps no old progress: %s" % d.summary())
	c.free()
	d.free()
	# A newer build's file: never wiped.
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION + 1)
	cfg.set_value("wallet", "zl", 500)
	cfg.save(_scratch_new)
	var n := Wallet.new()
	n.path = _scratch_new
	n.load_save()
	_expect(not n.start_over() and n.zl == 500 and not FileAccess.file_exists(n.previous_path()), "a newer save was wiped")
	n.free()
	# --nosave: start_over writes nothing, remember_spot neither.
	var off := Wallet.new()
	off.persistent = false
	off.path = _scratch_off
	if FileAccess.file_exists(_scratch_off):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_scratch_off))
	off.remember_spot(Vector3(1.0, 0.0, 2.0), 0.0, false, 1)
	off.start_over()
	_expect(not FileAccess.file_exists(_scratch_off) and not FileAccess.file_exists(off.previous_path()), "--nosave wrote on a new game")
	off.free()


## NEW GAME must keep live progress, and a failed flush must preserve both careers.
func _new_game_flush() -> void:
	var w := Wallet.new()
	w.path = _scratch_dir.path_join("check_save_new_game.cfg")
	var old := Wallet.new()
	old.path = w.previous_path()
	old.pay(20)
	old.free()
	w.pay(100)
	var prior := _bytes(w.previous_path())
	var primary := _bytes(w.path)
	w.zl += 50
	var temp := ProjectSettings.globalize_path(w.path + ".tmp")
	DirAccess.make_dir_absolute(temp)
	_expect(not w.start_over() and w.zl == 150 and _bytes(w.path) == primary and _bytes(w.previous_path()) == prior,
			"SV11: a failed New Game flush must keep the live balance and both save files")
	DirAccess.remove_absolute(temp)
	w.flush()
	# The active wallet is already flushed. Fail preparation of the fresh save.
	var prepare := ProjectSettings.globalize_path(w._new_path() + ".tmp")
	DirAccess.make_dir_absolute(prepare)
	var still_active := ConfigFile.new()
	var still_previous := ConfigFile.new()
	_expect(not w.start_over() and Wallet.read_whole(w.path, still_active) == ""
			and still_active.get_value("wallet", "zl", 0) == 150
			and Wallet.read_whole(w.previous_path(), still_previous) == ""
			and still_previous.get_value("wallet", "zl", 0) == 20,
			"New Game: failure writing the fresh career must preserve both saved balances")
	DirAccess.remove_absolute(prepare)
	_expect(w.start_over() and w.zl == 0, "SV11: New Game works once the save can be written")
	var kept := ConfigFile.new()
	_expect(Wallet.read_whole(w.previous_path(), kept) == "" and kept.get_value("wallet", "zl", 0) == 150,
			"SV11: New Game keeps the live 150 zł rather than the last written 100 zł")
	w.free()


func _title() -> void:
	var t := Title.new()
	root.add_child(t)
	var asked := [0]
	t.new_game.connect(func() -> void: asked[0] += 1)
	t.can_resume = true
	t.resume_line = "1 240 zł · respekt 87"
	t.set_ready()
	_expect(t._prompt.text == "KONTYNUUJ" and t._new_btn.visible and t._line.visible and not t._yes_btn.visible,
			"the choice: '%s', NOWA GRA %s" % [t._prompt.text, t._new_btn.visible])
	_expect(t._pick(KEY_ENTER, Vector2.INF) == "continue" and t._pick(KEY_N, Vector2.INF) == "new", "the choice's keys")
	_expect(t._pick(KEY_NONE, t._new_btn.get_global_rect().get_center()) == "new", "a tap on NOWA GRA")
	_expect(t._pick(KEY_NONE, Vector2(5.0, 5.0)) == "continue", "a tap elsewhere is not continue")
	t.choose("new")
	_expect(t.screen == Title.CONFIRM and t._prompt.text.begins_with("ZACZĄĆ OD NOWA?") and t._yes_btn.visible and t._no_btn.visible
			and not t._new_btn.visible, "the question: '%s'" % t._prompt.text)
	_expect(t._pick(KEY_ENTER, Vector2.INF) == "" and t._pick(KEY_ESCAPE, Vector2.INF) == "no" and t._pick(KEY_Y, Vector2.INF) == "yes",
			"the question's keys")
	_expect(t._pick(KEY_NONE, t._yes_btn.get_global_rect().get_center()) == "yes"
			and t._pick(KEY_NONE, t._no_btn.get_global_rect().get_center()) == "no", "taps on TAK / NIE")
	_expect(t._yes_btn.get_global_rect().intersection(t._no_btn.get_global_rect()).get_area() <= 0.0, "TAK and NIE overlap")
	t.choose("no")
	_expect(t.screen == Title.CHOICE and t._new_btn.visible and asked[0] == 0, "NIE: not back to the choice")
	t.choose("new")
	t.choose("yes")
	_expect(asked[0] == 1, "TAK: new_game emitted %d times" % asked[0])
	t.free()
	# No save to resume: the old "tap to drive", no buttons.
	var f := Title.new()
	root.add_child(f)
	f.set_ready()
	_expect(f._prompt.text == "DOTKNIJ, BY JECHAĆ" and not f._new_btn.visible and not f._line.visible, "a fresh save's title: '%s'" % f._prompt.text)
	f.free()


## Saves when the app leaves: flush, the failed-save signal, the checked copies, main.gd's wiring.
func _flush() -> void:
	_clean_flush()
	var w := Wallet.new()
	w.path = _scratch_flush
	w.load_save()
	w.save()
	var saved := _bytes(_scratch_flush)
	var temp := ProjectSettings.globalize_path(_scratch_flush + ".tmp")
	DirAccess.make_dir_absolute(temp)
	w.flush()
	_expect(w.save_failures == 0 and _bytes(_scratch_flush) == saved, "an unchanged same-frame flush attempted another write")
	DirAccess.remove_absolute(temp)
	# What waits for the next save: the wallet's own counter and another script's direct write.
	w.count_smash("fence")
	w.keep["podwozka_stories"] = ["check_save"]
	var game: Node = load("res://scripts/main.gd").new()
	game.wallet = w
	game.notification(NOTIFICATION_APPLICATION_PAUSED)
	game.free()
	var cfg := ConfigFile.new()
	_expect(Wallet.read_whole(_scratch_flush, cfg) == "" and int(cfg.get_value("keep", "smash_fence", 0)) == 1
			and cfg.get_value("keep", "podwozka_stories", []) == ["check_save"],
			"A22 a same-frame pause loses unsaved changes made after the last save")
	# The first failed write sends save_failed once, with its error; the later ones do not.
	var heard := []
	w.save_failed.connect(func(error: int) -> void: heard.append(error))
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(_scratch_flush + ".tmp"))
	w.pay(1, 0)
	w.pay(1, 0)
	_expect(w.save_failures == 2 and heard.size() == 1 and int(heard[0]) != OK, "save_failed: failures %d, sent %s" % [w.save_failures, heard])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_scratch_flush + ".tmp"))
	await process_frame
	w.flush()
	cfg = ConfigFile.new()
	_expect(w.save_error == OK and heard.size() == 1 and Wallet.read_whole(_scratch_flush, cfg) == "" and int(cfg.get_value("wallet", "zl", 0)) == 2,
			"the flush after failed writes: error %d, sent %s, %s zł" % [w.save_error, heard, cfg.get_value("wallet", "zl", "-")])
	# NOWA GRA when the copy cannot be made (a folder in the copy's place: the last rename fails,
	# quietly, as a full or locked disk would): false, nothing wiped, the file as it was.
	var before := _bytes(_scratch_flush)
	var prev_dir := ProjectSettings.globalize_path(w.previous_path())
	DirAccess.make_dir_absolute(prev_dir)
	_expect(not w.start_over() and w.zl == 2 and _bytes(_scratch_flush) == before and not FileAccess.file_exists(w.previous_path() + ".tmp"),
			"NOWA GRA with a failed copy: %s, file changed %s" % [w.summary(), _bytes(_scratch_flush) != before])
	DirAccess.remove_absolute(prev_dir)
	var primary_tmp := ProjectSettings.globalize_path(w._new_path() + ".tmp")
	DirAccess.make_dir_absolute(primary_tmp)
	_expect(not w.start_over() and w.zl == 2 and _bytes(_scratch_flush) == before and not w.previous_ready(),
			"A21 New Game reports success or clears progress after the replacement write fails")
	var title := Title.new()
	root.add_child(title)
	title.can_resume = true
	title.set_ready()
	var title_game: Node = load("res://scripts/main.gd").new()
	title_game.wallet = w
	title_game.title = title
	title.new_game.connect(title_game._on_new_game)
	title.choose("new")
	title.choose("yes")
	_expect(not title_game._new_game_pending and not title._gone and title._line.visible and title._line.text != "",
			"A21 the title gets stuck or reloads after failed New Game")
	title.free()
	title_game.free()
	DirAccess.remove_absolute(primary_tmp)
	_expect(w.start_over() and w.zl == 0 and _bytes(w.previous_path()) == before, "NOWA GRA after the copy works again: %s" % w.summary())
	var prev := w.previous_path()
	w.free()
	# --nosave: flush writes nothing.
	var off := Wallet.new()
	off.path = _scratch_off
	off.persistent = false
	_drop(_scratch_off)
	off.keep["x"] = 1
	off.flush()
	_expect(not FileAccess.file_exists(_scratch_off), "--nosave: flush wrote %s" % _scratch_off)
	off.free()
	# A v1 file whose copy cannot be made still loads whole and migrates.
	_v1_fixture().save(_scratch_flush)
	var v1 := Wallet.new()
	v1.path = _scratch_flush
	var backup_dir := ProjectSettings.globalize_path(v1.backup_path(1))
	DirAccess.make_dir_absolute(backup_dir)
	v1.load_save()
	_check_v1_values(v1, "v1 with a failed copy")
	_expect(v1.migrated_from == 1 and not FileAccess.file_exists(v1.backup_path(1) + ".tmp"), "v1 with a failed copy: migrated from %d, temp left %s" % [
			v1.migrated_from, FileAccess.file_exists(v1.backup_path(1) + ".tmp")])
	DirAccess.remove_absolute(backup_dir)
	_drop(v1.backup_path(1))
	v1.free()
	# main.gd: the flush on leaving, not in the phone's bench; the signal heard before the first write.
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	var note := main.substr(main.find("func _notification("))
	note = note.substr(0, note.find("\nfunc ", 1))
	_expect(note.contains("NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST")
			and note.contains("if wallet != null and not _phone_bench:\n\t\t\twallet.flush()"), "main.gd's _notification does not flush the wallet on leaving")
	var heard_at := main.find("wallet.save_failed.connect(_save_failed_note)")
	_expect(heard_at > 0 and heard_at < main.find("add_child(wallet)"), "main.gd hears save_failed after the wallet's _ready")
	_clean_flush()
	_expect(not FileAccess.file_exists(prev), "the scratch copy %s left behind" % prev)


## The flush case's scratch file, its copies and any temp folder a case left (a run cut short too).
func _clean_flush() -> void:
	var base := _scratch_flush.get_basename()
	for p in [_scratch_flush, base + ".prev.cfg", base + ".v1.cfg"]:
		for q in [p, p + ".tmp"]:
			if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(q)):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(q))
			else:
				_drop(q)


## TD-8: a wallet on the scratch file, loaded as a launch does (the copy kept too).
func _launch() -> Node:
	var w := Wallet.new()
	w.path = _scratch_bad
	w._finish_restore()
	w.load_save()
	w.keep_copy()
	return w


func _put(path: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


func _bytes(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()


func _drop(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## Removes the scratch save, its copy, its temp files and every damaged file kept beside it.
func _clean_bad() -> void:
	for f in DirAccess.get_files_at(_scratch_dir):
		if f.begins_with("check_save_bad."):
			_drop(_scratch_dir.path_join(f))
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(_scratch_bad + ".tmp")):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_scratch_bad + ".tmp"))


## TD-8 (safer saves): the file's seal, the launch copy, every kind of damage, a failed write.
func _damaged() -> void:
	_clean_bad()
	var copy := _scratch_bad.get_basename() + ".bak.cfg"
	# A record worth losing, written by this build.
	var w := Wallet.new()
	w.path = _scratch_bad
	w.notes = {"patelnia": 20261101, "bulwary": 20261102}
	w.keep = {"podwozka_ratings": [5, 4, 5]}
	w.ladder = {"halina": 20261103}
	w.district = "wola"
	QuestBook.mark_done(w.intro, "meet")
	QuestBook.mark_run(w.intro, "meet", true)
	w.set_meet_rematch(50, true)
	w.pay(900, 30, "kebab")
	w.free()
	var good := _bytes(_scratch_bad)
	var text := good.get_string_from_utf8()
	_expect(text.begins_with("[save]\n\nsealed=true\n") and text.ends_with("[end]\n\nok=true\n"),
			"a written file is not sealed first and ended last: %s ... %s" % [text.left(24).c_escape(), text.right(18).c_escape()])
	_expect(not FileAccess.file_exists(_scratch_bad + ".tmp"), "a write left its temp file")
	var whole := ConfigFile.new()
	_expect(Wallet.read_whole(_scratch_bad, whole) == "" and Wallet.damage(whole) == "", "a written file reads as damaged: %s" % Wallet.read_whole(_scratch_bad, whole))
	# A launch: the file loads whole and becomes the copy.
	w = _launch()
	_expect(w.zl == 900 and w.respect == 30 and w.load_note == "" and w.bad_path == "" and not w.blocked and w._extra.is_empty(),
			"a whole file: %s, note '%s', extra %s" % [w.summary(), w.load_note, w._extra])
	_expect(_bytes(copy) == good, "a launch did not keep the copy %s" % copy)
	w.free()
	# Every kind of damage, with a good copy beside it: the copy is loaded and written back, the
	# damaged file is kept byte for byte.
	var line := text.rfind("\n", int(text.length() * 0.6)) + 1
	var kinds := {
		"empty": [PackedByteArray(), "empty"],
		"cut at a line": [good.slice(0, text.left(line).to_utf8_buffer().size()), "cut short"],
		"cut inside the first section": [good.slice(0, 10), "empty"],
		"cut after the seal": ["[save]\n\nsealed=true\nversion=2\n".to_utf8_buffer(), "cut short"],
		"sealed without zl": [text.replace("zl=900\n", "").to_utf8_buffer(), "invalid wallet"],
		"sealed without respect": [text.replace("respect=30\n", "").to_utf8_buffer(), "invalid wallet"],
		"sealed with fractional zl": [text.replace("zl=900\n", "zl=900.5\n").to_utf8_buffer(), "invalid wallet"],
		"sealed with text respect": [text.replace("respect=30\n", "respect=\"30\"\n").to_utf8_buffer(), "invalid wallet"],
		"plain text": ["this is not a save\nzl=5\n".to_utf8_buffer(), "not a save"],
		"not text": [PackedByteArray([91, 115, 0, 255, 13, 7, 200, 1, 2, 3]), "not text"],
	}
	for kind: String in kinds:
		var broken: PackedByteArray = kinds[kind][0]
		_put(_scratch_bad, broken)
		w = _launch()
		_expect(w.load_note == "restored" and w.bad_why == str(kinds[kind][1]), "%s: note '%s', why '%s'" % [kind, w.load_note, w.bad_why])
		_expect(w.zl == 900 and w.respect == 30 and w.notes.size() == 2 and w.ladder.has("halina") and w.keep.get("podwozka_ratings") == [5, 4, 5],
				"%s: the copy's record was not loaded: %s" % [kind, w.summary()])
		_expect(w.jobs.get("kebab") == 1 and w.district_jobs.get("wola") == 1, "%s: the copy's job counts were not loaded" % kind)
		_expect(w.meet_rematch() == {"stake": 50, "earned": true} and QuestBook.cut_short(w.intro, "meet"),
				"%s: the copy's accepted rematch was not loaded" % kind)
		_expect(w.bad_path != "" and _bytes(w.bad_path) == broken, "%s: the damaged file was not kept as it was (%s)" % [kind, w.bad_path])
		_expect(_bytes(_scratch_bad) == good and _bytes(copy) == good, "%s: the copy was not written back, or was changed" % kind)
		w.pay(10, 0)
		var after := ConfigFile.new()
		_expect(Wallet.read_whole(_scratch_bad, after) == "" and int(after.get_value("wallet", "zl", 0)) == 910, "%s: the next write: %s" % [kind, after.get_value("wallet", "zl", "-")])
		_drop(w.bad_path)
		w.free()
		_put(_scratch_bad, good)
	# The primary's temporary name is unavailable throughout the interrupted restore.
	var interrupted: PackedByteArray = kinds["cut at a line"][0]
	_put(_scratch_bad, interrupted)
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(_scratch_bad + ".tmp"))
	var print_errors := Engine.print_error_messages
	Engine.print_error_messages = false  # the deliberately blocked copy prints an engine error
	w = _launch()
	Engine.print_error_messages = print_errors
	w.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_scratch_bad + ".tmp"))
	w = _launch()
	_expect(w.zl == 900 and w.load_note == "restored" and _bytes(copy) == good,
			"the launch after an interrupted restore recovers the good backup and warns the player")
	_drop(w.bad_path)
	w.free()
	# No copy: a fresh start, the damaged file kept, and the next write makes a whole file.
	_drop(copy)
	var cut: PackedByteArray = kinds["cut at a line"][0]
	_put(_scratch_bad, cut)
	w = _launch()
	_expect(w.load_note == "lost" and w.zl == 0 and w.loaded_version == 0 and w.notes.is_empty(), "no copy: note '%s', %s" % [w.load_note, w.summary()])
	_expect(_bytes(w.bad_path) == cut and not FileAccess.file_exists(_scratch_bad) and not FileAccess.file_exists(copy),
			"no copy: the damaged file not kept, or a file written at load")
	w.pay(5, 0)
	var fresh := ConfigFile.new()
	_expect(Wallet.read_whole(_scratch_bad, fresh) == "" and int(fresh.get_value("wallet", "zl", 0)) == 5, "no copy: the first write after a fresh start")
	_drop(w.bad_path)
	w.free()
	# A damaged copy too: a fresh start, and the damaged copy is left where it is.
	_put(_scratch_bad, cut)
	_put(copy, cut)
	w = _launch()
	_expect(w.load_note == "lost" and w.zl == 0 and _bytes(copy) == cut, "a damaged copy: note '%s', %d zł" % [w.load_note, w.zl])
	_drop(w.bad_path)
	w.free()
	# A missing file is a fresh start even with a copy beside it (deleting the save resets).
	_drop(_scratch_bad)
	_put(copy, good)
	w = _launch()
	_expect(w.zl == 0 and w.load_note == "" and w.loaded_version == 0 and _bytes(copy) == good and not FileAccess.file_exists(_scratch_bad),
			"a missing file with a copy: %d zł, note '%s'" % [w.zl, w.load_note])
	w.free()
	# A write that fails (the temp file's name is taken by a folder) leaves the old file as it was.
	_put(_scratch_bad, good)
	w = _launch()
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(_scratch_bad + ".tmp"))
	w.pay(1, 0)
	_expect(w.save_failures == 1 and w.save_error != OK and _bytes(_scratch_bad) == good, "a failed write: failures %d, error %d, file changed %s" % [
			w.save_failures, w.save_error, _bytes(_scratch_bad) != good])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_scratch_bad + ".tmp"))
	w.save()
	var later := ConfigFile.new()
	_expect(w.save_error == OK and w.save_failures == 1 and Wallet.read_whole(_scratch_bad, later) == "" and int(later.get_value("wallet", "zl", 0)) == 901,
			"the write after a failed one: error %d, %s zł" % [w.save_error, later.get_value("wallet", "zl", "-")])
	w.free()
	# An unsealed file (every save before TD-8, and what an older build writes back): loads whole,
	# and the next write seals it. One cut before [wallet] is caught without the seal.
	var old := ConfigFile.new()
	old.set_value("save", "version", 2)
	old.set_value("wallet", "zl", 321)
	old.set_value("jobs", "kebab", 2)
	old.set_value("end", "ok", true)  # as an older build writes a newer file back: no seal, the end kept
	old.save(_scratch_bad)
	w = _launch()
	_expect(w.zl == 321 and w.jobs.get("kebab") == 2 and w.load_note == "" and not w._extra.has("end"),
			"an unsealed file: %d zł, %s jobs, note '%s', extra %s" % [w.zl, w.jobs, w.load_note, w._extra])
	w.save()
	_expect(_bytes(_scratch_bad).get_string_from_utf8().begins_with("[save]\n\nsealed=true\n"), "an unsealed file was not sealed by the next write")
	w.free()
	_drop(copy)
	_put(_scratch_bad, "[save]\n\nversion=2\n".to_utf8_buffer())
	w = _launch()
	_expect(w.load_note == "lost" and w.bad_why == "cut short", "an unsealed file cut before [wallet]: note '%s', why '%s'" % [w.load_note, w.bad_why])
	_drop(w.bad_path)
	w.free()
	# Only the last BAD_KEPT damaged files are kept.
	for i in Wallet.BAD_KEPT + 2:
		_put(_scratch_bad, ("plain %d\n" % i).to_utf8_buffer())
		w = _launch()
		w.free()
	var probe := Wallet.new()
	probe.path = _scratch_bad
	var kept := probe.bad_files()
	var last := ""
	for f in kept:
		last += _bytes(f).get_string_from_utf8().strip_edges() + ", "
	_expect(kept.size() == Wallet.BAD_KEPT and last == "plain 2, plain 3, plain 4, ", "damaged files kept: %d (%s)" % [kept.size(), last])
	probe.free()
	_clean_bad()


## Android safety (2026-12-22): one bad job count or meet checkpoint is mended and the rest of the record
## stays, with a good copy beside it, a stale one and none; the file as it was is kept aside.
func _mended() -> void:
	_clean_bad()
	var copy := _scratch_bad.get_basename() + ".bak.cfg"
	var w := Wallet.new()
	w.path = _scratch_bad
	w.district = "wola"
	w.set_meet_rematch(50, true)
	w.pay(100, 1, "kebab")
	var stale := _bytes(_scratch_bad)  # the last launch's copy: less money, one kebab
	w.pay(800, 29, "kebab")
	w.free()
	var text := _bytes(_scratch_bad).get_string_from_utf8()
	var bad_meet := ConfigFile.new()
	bad_meet.parse(text)
	bad_meet.set_value("keep", Wallet.MEET_REMATCH_KEY, {"stake": "50", "earned": true})
	bad_meet.set_value("keep", Wallet.MEET_NIGHT_KEY, {"tier": 9})
	var unsealed := text.replace("sealed=true\n", "")
	# kind -> [the file, the kebabs with the copy, without it, the wola jobs with it, without it]
	var kinds := {
		"an array job count": [text.replace("kebab=2\n", "kebab=[]\n"), 1, 0, 2, 2],
		"a fractional job count": [text.replace("kebab=2\n", "kebab=1.5\n"), 1, 0, 2, 2],
		"a negative job count": [text.replace("kebab=2\n", "kebab=-1\n"), 1, 0, 2, 2],
		"a text district count": [text.replace("wola=2\n", "wola=\"1\"\n"), 2, 2, 1, 0],
		"an unsealed fractional job count": [unsealed.replace("kebab=2\n", "kebab=1.5\n"), 1, 0, 2, 2],
		"two bad meet checkpoints": [bad_meet.encode_to_text(), 2, 2, 2, 2],
	}
	for kind: String in kinds:
		for with_copy: bool in [true, false]:
			var row: Array = kinds[kind]
			var broken: PackedByteArray = str(row[0]).to_utf8_buffer()
			_put(_scratch_bad, broken)
			if with_copy:
				_put(copy, stale)
			else:
				_drop(copy)
			w = _launch()
			_expect(w.load_note == "repaired" and w.zl == 900 and w.respect == 30 and not w.blocked, "%s (copy %s): note '%s', %s" % [kind, with_copy, w.load_note, w.summary()])
			_expect(int(w.jobs.get("kebab", 0)) == row[1 if with_copy else 2] and int(w.district_jobs.get("wola", 0)) == row[3 if with_copy else 4],
					"%s (copy %s): jobs %s, districts %s" % [kind, with_copy, w.jobs, w.district_jobs])
			_expect(w.meet_night().is_empty() and w.meet_rematch().is_empty() == (kind == "two bad meet checkpoints"), "%s: the meet's checkpoints %s %s" % [kind, w.meet_night(), w.meet_rematch()])
			_expect(_bytes(w.bad_path) == broken, "%s: the file as it was is not kept" % kind)
			_drop(w.bad_path)
			w.free()
			w = _launch()
			_expect(w.load_note == "" and w.zl == 900, "%s: the mended record is not on the disk (note '%s')" % [kind, w.load_note])
			w.free()
	_clean_bad()


## Android safety: NEW GAME keeps the career, a second one does not replace it with an untouched one, the
## previous game comes back and can be swapped back, and no failure or crash on the way loses either.
func _previous_game() -> void:
	_clean_bad()
	var w := _launch()
	_expect(not w.previous_ready() and not w.restore_previous(), "a previous game out of nothing")
	var prev: String = w.previous_path()
	var parked: String = w._parked_path()
	w.pay(900, 30, "kebab")
	_expect(w.start_over() and w.start_over() and w.zl == 0 and w.previous_ready(), "NEW GAME twice: the career is not kept")
	# An untouched new game: the old one simply comes back.
	_expect(w.restore_previous() and w.blocked and not FileAccess.file_exists(prev), "the previous game over an untouched one")
	w.pay(5, 0)  # the scene still running must not write over it
	w.flush()
	w.free()
	w = _launch()
	_expect(w.zl == 900 and w.jobs.get("kebab") == 1 and not w.previous_ready(), "the previous game after the reload: %s" % w.summary())
	# Both careers have progress: they change places, and back.
	w.start_over()
	w.pay(70, 0, "kebab")
	_expect(w.restore_previous(), "the swap was refused")
	w.free()
	w = _launch()
	_expect(w.zl == 900 and w.previous_ready() and not FileAccess.file_exists(parked), "the swap: %s" % w.summary())
	_expect(w.restore_previous(), "the swap back was refused")
	w.free()
	w = _launch()
	_expect(w.zl == 70 and w.previous_ready(), "the swap back: %s" % w.summary())
	w.free()
	# A crash inside the swap: after the parking (nothing changed yet), and after the save's replacement.
	var now := _bytes(_scratch_bad)
	var before := _bytes(prev)
	_put(parked, now)
	w = _launch()
	_expect(w.zl == 70 and _bytes(prev) == before and not FileAccess.file_exists(parked), "a crash after the parking")
	w.free()
	_put(parked, now)
	_put(_scratch_bad, before)
	w = _launch()
	_expect(w.zl == 900 and _bytes(prev) == now and not FileAccess.file_exists(parked), "a crash before the swap's last step loses the newer career")
	w.free()
	# A write that fails: both files as they were.
	now = _bytes(_scratch_bad)
	before = _bytes(prev)
	w = _launch()
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(parked + ".tmp"))
	var print_errors := Engine.print_error_messages
	Engine.print_error_messages = false
	_expect(not w.restore_previous() and not w.blocked and _bytes(prev) == before and Wallet.read_whole(_scratch_bad, ConfigFile.new()) == "", "a failed swap changed a file")
	Engine.print_error_messages = print_errors
	DirAccess.remove_absolute(ProjectSettings.globalize_path(parked + ".tmp"))
	w.free()
	# A cut, or a newer build's, previous game is not offered; neither is any with --nosave.
	for bad: PackedByteArray in [before.slice(0, before.size() / 2), before.get_string_from_utf8().replace("version=%d" % Wallet.VERSION, "version=%d" % (Wallet.VERSION + 1)).to_utf8_buffer()]:
		_put(prev, bad)
		w = _launch()
		_expect(not w.previous_ready() and not w.restore_previous() and _bytes(prev) == bad, "a previous game that cannot be read is offered")
		w.free()
	_put(prev, before)
	w = Wallet.new()
	w.path = _scratch_bad
	w.persistent = false
	_expect(not w.previous_ready() and not w.restore_previous() and _bytes(prev) == before, "--nosave restores a game")
	w.free()
	_drop(prev)
	_clean_bad()


## The first kebab on the museum's wall (jobs.gd EXHIBIT_KEY, 2027-01-01): its time and the first pay are one write, so an app
## killed round the delivery has both or neither; an unfinished start begins again, a finished one never does; NEW GAME takes
## the banner down, and the previous game and the save's copy bring it back.
func _museum_kebab() -> void:
	var key := Jobs.EXHIBIT_KEY
	_clean_bad()
	var w := _launch()
	w.save()
	w.keep_progress("other", 1)  # on the way: nothing of the delivery is written yet
	w.flush()
	var before := _bytes(_scratch_bad)
	w.keep_progress(key, 39)  # jobs.gd `_kebab_result`: the time, then the pay that writes it
	_expect(_bytes(_scratch_bad) == before, "the banner's time is written before the pay")
	w.free()  # killed between the two
	w = _launch()
	_expect(w.zl == 0 and not w.keep.has(key) and First10.first_win_due(w), "killed before the pay: not a clean start again (%s)" % w.summary())
	w.keep_progress(key, 39)
	w.pay(100, 0, "kebab")
	w.free()  # killed right after the pay, before anything else is written
	w = _launch()
	_expect(w.zl == 100 and w.keep.get(key) == 39 and not First10.first_win_due(w) and not First10.first_launch(w),
			"killed after the pay: the start comes again, or the pay or the banner is lost (%s)" % w.summary())
	w.flush()
	w.free()
	var whole := _bytes(_scratch_bad)
	_put(_scratch_bad, whole.slice(0, whole.size() / 2))
	w = _launch()
	_expect(w.zl == 100 and w.keep.get(key) == 39, "a damaged save's copy lost the banner (%s)" % w.summary())
	_expect(w.start_over() and not w.keep.has(key) and First10.first_win_due(w), "NEW GAME keeps the banner")
	w.free()
	w = _launch()
	_expect(not w.keep.has(key), "NEW GAME's file keeps the banner")
	_expect(w.restore_previous(), "the previous game with a banner was refused")
	w.free()
	w = _launch()
	_expect(w.zl == 100 and w.keep.get(key) == 39, "the previous game lost its banner (%s)" % w.summary())
	w.free()
	# A save from before the banner, its first kebab delivered elsewhere: no banner, and no new start.
	_clean_bad()
	w = _launch()
	w.pay(85, 0, "kebab")
	w.free()
	w = _launch()
	_expect(w.zl == 85 and not w.keep.has(key) and not First10.first_win_due(w), "an older finished save starts again or gets a banner (%s)" % w.summary())
	w.free()
	_clean_bad()


## Simulate app termination on either side of the fresh candidate's atomic replacement.
func _interrupted_new_game() -> void:
	var active := ConfigFile.new()
	active.set_value("wallet", "zl", 150)
	var prior := ConfigFile.new()
	prior.set_value("wallet", "zl", 20)
	var fresh := ConfigFile.new()
	fresh.set_value("wallet", "zl", 0)
	for committed: bool in [false, true]:
		var w := Wallet.new()
		w.path = _scratch_bad
		active.save(w.path)
		prior.save(w.previous_path())
		fresh.save(w._new_path())
		active.save(w._outgoing_path())
		if committed:
			DirAccess.rename_absolute(ProjectSettings.globalize_path(w._new_path()), ProjectSettings.globalize_path(w.path))
		w.free()
		w = _launch()
		var kept := ConfigFile.new()
		_expect(w.zl == (0 if committed else 150) and Wallet.read_whole(w.previous_path(), kept) == ""
				and kept.get_value("wallet", "zl", -1) == (150 if committed else 20),
				"New Game interruption: the previous career changes only at the fresh career's commit")
		_expect(not FileAccess.file_exists(w._outgoing_path()) and not FileAccess.file_exists(w._new_path()),
				"New Game interruption: launch finishes the pending file operation")
		w.free()
		_clean_bad()


## Android safety (ADR-0052): the files Android may back up are the save, the previous game and the
## settings under the names the game uses, and nothing else. The plugin is an editor script: read as text.
func _android_backup() -> void:
	var w := Wallet.new()
	var want := [w.path.get_file(), w.previous_path().get_file(), Settings.PATH.get_file()]
	w.free()
	var plugin := FileAccess.get_file_as_string("res://addons/nw_android_export/plugin.gd")
	_expect(plugin.contains("const KEPT := %s" % JSON.stringify(want).replace(",", ", ")), "the Android backup's files are not exactly %s" % [want])
	_expect(FileAccess.get_file_as_string("res://export_presets.cfg").contains("user_data_backup/allow=true"), "the Android preset has the backup off")
	# A settings file that came with a backup from another phone: the graphics start again, the rest stays.
	for same: bool in [true, false]:
		var s := Settings.new()
		s.path = _scratch_set
		s.device = "old phone"
		s.quality = Settings.ULTRA
		s.image_full = true
		s.auto_drop = 2
		s.load_bar = {"scripts": 900}
		s.stats = false
		s.save()
		var t := Settings.new()
		t.path = _scratch_set
		t.device = "old phone" if same else "new phone"
		t.load_file()
		_expect(not t.stats and (t.quality == Settings.ULTRA) == same and t.image_full == same and (t.auto_drop == 2) == same and t.load_bar.is_empty() != same,
				"settings on the %s phone: quality %d, full %s, drop %d, bar %s, stats %s" % ["same" if same else "new", t.quality, t.image_full, t.auto_drop, t.load_bar, t.stats])
	_drop(_scratch_set)


## A settlement keeps the old record on disk until all its changes are ready to write.
func _settlement() -> void:
	var w := Wallet.new()
	w.path = _scratch
	w.pay(100, 0)
	var before := w.write_count()
	var old := _bytes(_scratch)
	var result: String = w.settle(func() -> String:
		w.pay(30)
		w.keep_set("settled_reward", true)
		_expect(_bytes(_scratch) == old, "a settlement changed the disk before its callback returned")
		return "paid"
	)
	_expect(result == "paid" and w.write_count() == before + 1, "a settlement returns its result and writes once")
	var back := Wallet.new()
	back.path = _scratch
	back.load_save()
	_expect(back.zl == 130 and back.keep.get("settled_reward") == true, "the settlement reloads with both changes")
	back.free()
	w.free()


func _skip_round_trip() -> void:
	var w := Wallet.new()
	w.path = _scratch_dir.path_join("skip-round-trip.cfg")
	w.intro = {"opening_rules": 1, Wallet.FIRST_WIN_KEY: Wallet.FIRST_WIN_SKIPPED, "tajny": 2, "tajny_bribe": 1}
	w.keep = {"run_origin": {"tajny": {"launch": 1, "run": 1}}, "player_choice": 12}
	w.zl = 140
	w.respect = 9
	w.save()
	var old_path := w.path
	var old_bytes := _bytes(old_path)
	var old_intro := w.intro.duplicate()
	var old_keep := w.keep.duplicate(true)
	w.path = old_path + "/skip.cfg"  # parent is a file, so the atomic replacement must fail
	_expect(not w.commit_chapter_skip("tajny", Tajny.retire_checkpoint)
			and w.intro == old_intro and w.keep == old_keep and _bytes(old_path) == old_bytes,
			"a failed skip write keeps the live and persisted checkpoint")
	w.path = old_path
	_expect(w.commit_chapter_skip("tajny", Tajny.retire_checkpoint)
			and not w.commit_chapter_skip("tajny", Tajny.retire_checkpoint), "double confirm has one settlement")
	w.free()
	var loaded := Wallet.new()
	loaded.path = old_path
	loaded.load_save()
	_expect(loaded.loaded_version == Wallet.VERSION and loaded.migrated_from == 0
			and loaded.intro.get(Wallet.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED
			and StoryArc.is_skipped("tajny", loaded.intro) and not StoryArc.is_done("tajny", loaded.intro, loaded.jobs)
			and First10.heli_available(loaded) and not Tajny.is_due(loaded) and not loaded.intro.has(Tajny.STAGE_KEY)
			and loaded.intro.has(Tajny.ADVANCE_USED) and loaded.intro.has(Tajny.BRIBE_USED)
			and loaded.keep.get(Wallet.OWED_CHAPTER_ID_KEY) == "tesla"
			and loaded.keep.get("player_choice") == 12 and loaded.zl == 140 and loaded.respect == 9 and loaded.jobs.is_empty(),
			"paid Tajny skip survives reload with no payout, earned mark or old run")
	loaded.free()


## Another invocation may have the same fixture names in a sibling directory.
func _clean_preserving_sibling() -> void:
	var sibling := _scratch_dir + "-sibling"
	_expect(DirAccess.make_dir_absolute(ProjectSettings.globalize_path(sibling)) == OK, "the sibling fixture directory is created")
	var sibling_file := sibling.path_join(_scratch.get_file())
	var sibling_backup := sibling_file.get_basename() + ".v2.cfg"
	var fixture := _v1_fixture()
	_expect(fixture.save(sibling_file) == OK and fixture.save(sibling_backup) == OK, "the sibling writes its save and backup")
	var old_fixture := _bytes(sibling_file)
	var old_backup := _bytes(sibling_backup)
	_clean()
	_expect(not old_fixture.is_empty() and _bytes(sibling_file) == old_fixture and _bytes(sibling_backup) == old_backup,
			"save cleanup leaves the sibling's fixture and backup intact")
	_drop(sibling_file)
	_drop(sibling_backup)
	_expect(DirAccess.remove_absolute(ProjectSettings.globalize_path(sibling)) == OK, "the sibling fixture is cleaned up")


func _clean() -> void:
	_clean_bad()
	_clean_flush()
	for name: String in DirAccess.get_files_at(_scratch_dir):
		_drop(_scratch_dir.path_join(name))
	_expect(DirAccess.remove_absolute(ProjectSettings.globalize_path(_scratch_dir)) == OK, "the invocation removed its scratch directory")
