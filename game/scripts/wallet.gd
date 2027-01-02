extends Node
## The player's wallet and record, shared by every activity and kept between
## sessions in user://save.cfg (a ConfigFile): złoty and respect, jobs done by kind,
## best times, and the easter eggs found. Races pay the rival's stake, rescues and
## side jobs pay their fares and tips. The garage loop: the złoty buy paint jobs at Warsztat u
## Mirka (garage.gd: `commit_shop`, `paint`, `paints`; the save's [garage] section).
##
## The file carries `[save] version` (VERSION). A file without it is
## version 1 (every save before loop 3h): `migrate` brings it up to date in memory, a copy of the
## old file is kept beside it once (`user://save.v1.cfg`, BACKUP), and the next save writes VERSION.
## Nothing is renamed from v1 to v2, so every section of v1 (wallet, jobs, best, eggs, police,
## keep, notes, chapters, PÓŁNOC FM, tapes, Kadr, the garage) loads as it was; v2 adds the
## districts (discovered, jobs done in each) and the Syrenki. A section this build does not know
## (a newer build's) is kept and written back as it was. A file from a newer version is read but
## never overwritten (`newer`). `--nosave` (persistent false) neither reads nor writes anything.
##
## Safer saves (tech-debt TD-8, 2026-11-12). Before it, a file that could not be read was taken
## for "no save" and the next write, seconds later, replaced it with an empty record; and half a
## file (an app closed mid-write) loaded without an error as a smaller record. Now:
## - every write goes through safe_file.gd: a temp file, read back, then one rename over the old;
## - a file this build writes starts with `[save] sealed=true` and ends with `[end] ok=true`: a
##   sealed file without its end was cut short (`damage`);
## - a damaged file is never written over and never deleted: it is moved aside as
##   `save.bad-<unix time>.cfg` (the last BAD_KEPT are kept) and the last launch's copy
##   (`save.bak.cfg`, made by `keep_copy` each launch from a file that loaded whole) is loaded in
##   its place; without a good copy the game starts fresh; if the file cannot even be moved,
##   nothing is written this session (`blocked`). `load_note` says which, for main.gd's note.
## - a missing file is still a fresh start, copy or no copy (deleting save.cfg resets the game).
##
## Saves when the app leaves (2026-11-15, F's pick after the architecture review). Most changes
## save at once (`pay`, `spend`, `record`, `find_egg`...), but some only change a value and wait for
## the next save: `count_smash`, `count_push`, and other scripts' own writes into `keep` and the
## other sections (a Łuber story heard, Zagłębie's first welcome). iOS can close a background app
## without a word, so main.gd calls `flush` when the app is paused, loses focus or is closed. The
## first write of a session that fails sends `save_failed`, once, for main.gd's note to the player.

signal changed(zl: int, respect: int, gained: int)
## A job count was added. First Steps can add its reward before the same save reaches disk.
signal job_paid(kind: String)
## Only issued after the write containing the race prize succeeded.
signal race_paid(zl: int, bonus: int)
## The first write of this session that failed (the file is as it was): main.gd tells the player once.
signal save_failed(error: int)

const SafeFile := preload("res://scripts/safe_file.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const LessonSteps := preload("res://scripts/lesson_steps.gd")

const PATH := "user://save.cfg"
## A lost drag's pending payout, cashed on reload if the player leaves on the result.
const MEET_POT_KEY := "meet_pending_pot"
## An accepted drag rematch's stake and whether a completed loss earned it.
const MEET_REMATCH_KEY := "meet_rematch"
## The night races lost in a row (ladder.gd LOST_KEY's family), for the easier rematch.
const MEET_LOST_KEY := "race_lost_meet"
## The accepted night's tier and, after the pack race, its finishing place and stake.
const MEET_NIGHT_KEY := "meet_night"
## Legacy chapter number of the friend who should call first after a story result.
const OWED_CHAPTER_KEY := "qowed"
## Stable chapter ID of the friend who should call first after a story result.
const OWED_CHAPTER_ID_KEY := "qowed_id"
## An old PÓŹNIEJ marker migrates to a presented invitation.
const OWED_LATER_KEY := "qowed_later"
const OWED_TIME_KEY := "qowed_time"
## Loop 3h slice 1: the save's format version (1: before loop 3h, no `[save]` section).
const VERSION := 4
## First10 owns the values. A missing key identifies a career from before the choice.
const DELIVERY_CHOICE_KEY := "delivery_choice"
const FIRST_WIN_KEY := "first_win"
const FIRST_WIN_PAID := 1
const FIRST_WIN_SKIPPED := 2
const LEGACY_FLIGHT := "legacy_flight"
## The sections this version reads and writes; any other is kept as it was (`_extra`).
const SECTIONS := ["save", "wallet", "jobs", "best", "eggs", "police", "keep", "notes", "notes_chapters",
		"polnoc", "tapes", "kadr", "kadr_photos", "garage", "districts", "district_jobs", "syrenki", "ladder", "intro", "cassettes", "napkin", "session", "seen", "end"]
## TD-8: the section that ends a file this build writes (`[end] ok=true`), promised by the file's
## first line (`[save] sealed=true`). An older build keeps `[end]` as a section it does not know
## and drops `sealed`, so its file reads as an unsealed one: no end is asked of it.
const END := "end"
## TD-8: how many damaged files are kept aside (the oldest goes first).
const BAD_KEPT := 3
## The easter eggs that count towards "found x/5".
const EGGS := {"palma": "The Palm on Rondo de Gaulle'a", "pigeons": "Pigeons on Plac Defilad",
		"barriers": "The wandering roadworks", "patelnia": "Patelnia by Metro Centrum",
		"syrenka": "The Mermaid on the boulevard"}
## Loop 3h slice 4: the job kinds that are not jobs for the end card's count (`jobs_done`): a race
## is a race, and the courier's bonus rides on a kebab delivery that counts already. Chair race PR 3a
## (chair-race.md 13.9, critique-2 item 18): a one-minute office-chair race ("chair_gp") is not a
## finished job either.
# Astra bug hunt 2026-12-07 A20: river and meet race payouts are also race results.
const NOT_JOBS := ["race", "courier", "chair_gp", "boat_race", "meet_race", "meet_drag"]
## Chair race PR 3a (critique-2 item 18): the paid kinds that do not count as a job done in the
## district the vehicle is in (`district_jobs`): the chair race is played on floor 45, not on Wola's
## streets, and three paid races a day must not grow the district's count.
const NOT_DISTRICT := ["chair_gp"]

var zl := 0
var respect := 0
## Kind ("kebab", "sloik", "rescue", "race") -> how many done.
var jobs := {}
## Key -> best time in seconds.
var best := {}
## Egg id -> true once found (v0.65); loop MW-6: the day it was found (yyyymmdd), or 1 for a find
## saved before MW-6 (its day unknown). Every egg card of data/eggs.json (egg_book.gd) counts.
var eggs := {}
## Loop 3g-1 (police.md section 8.4): the joke notebook ("Zeszyt pouczeń"): cautions written
## today and the day they belong to (yyyymmdd; a new day starts it again), and escapes ever (for
## a later achievement). Never money: nothing the police do takes złoty or respect (road life's
## ambulance can: `lose_respect`).
var cautions_today := 0
var cautions_day := 0
var escapes_total := 0
## Loop 2d-1: other things kept by name (rides.gd: "podwozka_ratings", the last 20 rides' stars,
## and "podwozka_streak", the 5-star rides in a row; ladder.gd: "race_lost_<rung id>", the races
## lost in a row to a rival, for the easier rematch).
var keep := {}
## Loop MW-1: the MOJA WARSZAWA notebook (notebook.gd): place id -> the day it was first found
## (yyyymmdd), and chapter id -> the day it was completed (its reward paid; MW-5's track unlock
## reads it).
var notes := {}
var chapters_done := {}
## Loop MW-5: PÓŁNOC FM's unlocked tracks (radio.gd): track number (1 = the first) -> the day it
## opened (yyyymmdd; the free ones are not listed), and how many finished chapters have been
## turned into tracks already (radio.gd `sync_chapters`).
var tracks := {}
var track_chapters := 0
## Loop MW-6: KASETA's then cards played (tape.gd): card id -> the day (yyyymmdd); and Fotka's Kadr
## spots shot (fotka.gd): spot id -> the day, with the photo's file under user://photos/ in
## `kadr_photos` (spot id -> path).
var tapes := {}
var kadr := {}
var kadr_photos := {}
## Loop MW-6: the egg cards in all (egg_book.gd sets it from data/eggs.json; the five of v0.65 alone
## without it).
var eggs_total := 0
## The garage loop: the paint on the car (garage.gd PAINTS id; "red", the factory paint, by
## default) and the paints bought (id -> the day, yyyymmdd; the factory red is never listed).
var paint := "red"
var paints := {}
## G13 (the upgrade shop, upgrades.gd): the car on the road ("hatch" by default, "tt" the Ołdi TT),
## the cars bought (id -> the day), the parts' levels (tyres, engine: 1-3) and whether the nitro is
## owned. The same [garage] section (keys car, ownc_<id>, tune_<part>, nitro); a save without them
## loads as the hatch, untuned, no nitro, so no version bump (an older build ignores the keys).
var car := "hatch"
var cars := {}
var tune := {}
var nitro := false
## Loop 3h slice 1 (save v2): the districts discovered (districts.gd: id -> the day, yyyymmdd),
## the jobs done in each (id -> count; `pay` counts a job in `district`, the one the vehicle is in),
## and the Syrenki found (the later slice's collectibles: id -> the day).
var districts := {}
var district_jobs := {}
var syrenki := {}
## The first-10 polish (cassettes.gd): the mixtapes taken, id -> the day (YYYYMMDD).
var cassettes := {}
## F 2026-11-26 (story-structure): the napkin's city lines done (napkin.gd), line id -> the real day
## (YYYYMMDD), like `eggs`. The save's [napkin] section; added, so no version bump.
var napkin := {}
## Discover jobs PR 3 (F 2026-12-10, docs/design/discover-jobs.md): the visited map, a bit per 100 m
## square (job_places.gd SEEN_*: 64 x 48), set as the car drives or the heli flies low through it
## (districts.gd), so the next jobs can send the player somewhere new. Private (the public-var
## ratchet): `mark_seen`, `seen`, `seen_count`. The save's [seen] bits, base64; added, so no version
## bump (an older build keeps the section as one it does not know). Saved with the next save.
var _seen := PackedByteArray()
## The visited map's squares (job_places.gd SEEN_BITS, 64 x 48): no bit at or past it is kept.
const SEEN_MAX := 3072
## Older builds carry the unknown [seen] section through New Game but clear [keep].
const SEEN_CAREER_KEY := "seen_career"
## Loop 3h slice 3: the rival ladder (ladder.gd): rung id ("halina" ... "mike", and "trzy_mosty" for
## the final race) -> the day it was first beaten (yyyymmdd). The save's [ladder] section; a v2 file
## without it (slices 1-2) loads as nothing beaten (no version bump: the section is only added).
var ladder := {}
## Loop 3h slice 4: the guided first 10 minutes and the end card (first10.gd): beat id ("finger",
## "order", "race", ... "garage", "done") -> the day it happened (yyyymmdd), and "end_seen" once the
## end card was shown. The save's [intro] section; a v2 file without it loads as nothing seen (no
## version bump: the section is only added).
var intro := {}
## Save and resume (2026-10-31): where the last session's car was, for "KONTYNUUJ" on the next
## launch: x, z, yaw (radians), tunnel (1 when it was on a tunnel's floor) and at (unix seconds).
## main.gd `_remember_spot` keeps it every few seconds and when the app goes to the background.
## The save's [session] section; a file without it resumes at the start (no version bump: the
## section is only added, and an older build keeps it as an unknown section).
var session := {}
## [session] key: unix time of the last write (`away_seconds`).
const SEEN_AT := "seen_at"
var _away := -1
## True once play began this launch (first10.gd `begin` → `played`): only then does a save move
## SEEN_AT, so a launch that never left the title keeps the welcome-back gap.
var _stamp_live := false
## The district the vehicle is in now (districts.gd sets it; not saved).
var district := ""
## False with --nosave: nothing is read or written.
var persistent := true
## Loop MW-5: the save's file (check_radio.gd points it at a scratch file of its own).
var path := PATH
## Loop 3h slice 1: the version of the file as loaded (0: no file), the version it was migrated
## from (0: none), and true when the file is from a newer build (then it is never overwritten).
var loaded_version := 0
var migrated_from := 0
var newer := false
## Sections of the file this version does not know: section -> {key: value}, written back.
var _extra := {}
## TD-8: what happened to a damaged file at load, for main.gd's note to the player: "" (the file
## was whole, or there was none), "restored" (the last launch's copy was loaded), "lost" (no good
## copy: a fresh start) or "blocked" (the file could not be moved aside: nothing is written this
## session), or "newer" (read-only). `bad_why` is what was wrong with a damaged file and
## `bad_path` where it is kept now.
var load_note := ""
var bad_why := ""
var bad_path := ""
var blocked := false
## TD-8: the writes that failed (the file is then as it was) and the last one's error.
var save_failures := 0
var save_error := OK
## The last successful write's frame, when a flush may already match the on-disk record.
var _saved_frame := -1


func _ready() -> void:
	_finish_restore()
	load_save()
	keep_copy()


## A number read from a save file: ints, floats and bools count, anything else (an array, a string, null from
## a hand-edited or foreign file) is the default. A bare int(...) on such a value raises and aborts load_save,
## which drops every section after it (daily review R19-S1).
static func _num(v: Variant, default: Variant) -> Variant:
	if typeof(v) in [TYPE_INT, TYPE_FLOAT, TYPE_BOOL]:
		return type_convert(v, typeof(default))
	return default


func load_save() -> void:
	if not persistent:
		return
	_finish_new_game()
	if not FileAccess.file_exists(path):
		return
	var cfg := ConfigFile.new()
	var why := read_whole(path, cfg)
	if why != "":
		cfg = _recover(why)
		if cfg == null:
			return
	_heal(cfg)
	loaded_version = _num(cfg.get_value("save", "version", 1), 1)
	newer = loaded_version > VERSION
	if newer:
		# Astra bug hunt 2026-12-07 A05: the title dismissal shows why this session is read-only.
		load_note = "newer"
		print("wallet: %s is save version %d, newer than this build's %d: read, never overwritten" % [path, loaded_version, VERSION])
	elif loaded_version < VERSION:
		migrated_from = loaded_version
		var kept := "not kept: --nosave"
		if persistent:
			var copied := SafeFile.copy(path, backup_path(loaded_version))
			kept = "the old file kept as %s" % backup_path(loaded_version) if copied == OK else \
					"the old file could not be copied to %s (%s); the file itself was read whole" % [backup_path(loaded_version), error_string(copied)]
		migrate(cfg, loaded_version)
		print("wallet: save version %d migrated to %d (%s)" % [migrated_from, VERSION, kept])
	_extra.clear()
	for section in cfg.get_sections():
		if not section in SECTIONS:
			_extra[section] = {}
			for key in cfg.get_section_keys(section):
				_extra[section][key] = cfg.get_value(section, key)
	zl = _num(cfg.get_value("wallet", "zl", 0), 0)
	respect = _num(cfg.get_value("wallet", "respect", 0), 0)
	for key in (cfg.get_section_keys("jobs") if cfg.has_section("jobs") else PackedStringArray()):
		jobs[key] = _num(cfg.get_value("jobs", key, 0), 0)
	for key in (cfg.get_section_keys("best") if cfg.has_section("best") else PackedStringArray()):
		var value: Variant = cfg.get_value("best", key, 0.0)
		if key.begins_with("chair_gp_floor38_f2_") or key.begins_with("chair_gp_lap_floor38_f2_"):
			var limit := 3600.0 if key.begins_with("chair_gp_lap_") else 10800.0
			if (value is int or value is float) and value >= 1.0 and value <= limit:
				best[key] = snappedf(float(value), 0.001)
		else:
			best[key] = _num(value, 0.0)
	for key in (cfg.get_section_keys("eggs") if cfg.has_section("eggs") else PackedStringArray()):
		var v: Variant = cfg.get_value("eggs", key, false)
		if v is int and int(v) > 0:
			eggs[key] = int(v)
		elif v is bool and v:
			eggs[key] = 1
	cautions_today = _num(cfg.get_value("police", "cautions_today", 0), 0)
	cautions_day = _num(cfg.get_value("police", "cautions_day", 0), 0)
	escapes_total = _num(cfg.get_value("police", "escapes_total", 0), 0)
	for key in (cfg.get_section_keys("keep") if cfg.has_section("keep") else PackedStringArray()):
		if key != SEEN_CAREER_KEY:
			keep[key] = cfg.get_value("keep", key)
	for key in (cfg.get_section_keys("notes") if cfg.has_section("notes") else PackedStringArray()):
		notes[key] = _num(cfg.get_value("notes", key, 0), 0)
	for key in (cfg.get_section_keys("notes_chapters") if cfg.has_section("notes_chapters") else PackedStringArray()):
		chapters_done[key] = _num(cfg.get_value("notes_chapters", key, 0), 0)
	for key in (cfg.get_section_keys("polnoc") if cfg.has_section("polnoc") else PackedStringArray()):
		if key.begins_with("track_"):
			tracks[int(key.trim_prefix("track_"))] = _num(cfg.get_value("polnoc", key, 0), 0)
	track_chapters = _num(cfg.get_value("polnoc", "chapters", 0), 0)
	for key in (cfg.get_section_keys("tapes") if cfg.has_section("tapes") else PackedStringArray()):
		tapes[key] = _num(cfg.get_value("tapes", key, 0), 0)
	for key in (cfg.get_section_keys("kadr") if cfg.has_section("kadr") else PackedStringArray()):
		kadr[key] = _num(cfg.get_value("kadr", key, 0), 0)
	for key in (cfg.get_section_keys("kadr_photos") if cfg.has_section("kadr_photos") else PackedStringArray()):
		kadr_photos[key] = str(cfg.get_value("kadr_photos", key, ""))
	paint = str(cfg.get_value("garage", "paint", "red"))
	for key in (cfg.get_section_keys("garage") if cfg.has_section("garage") else PackedStringArray()):
		if key.begins_with("own_"):
			paints[key.trim_prefix("own_")] = _num(cfg.get_value("garage", key, 1), 1)
		elif key.begins_with("ownc_"):
			cars[key.trim_prefix("ownc_")] = _num(cfg.get_value("garage", key, 1), 1)
		elif key.begins_with("tune_"):
			tune[key.trim_prefix("tune_")] = clampi(_num(cfg.get_value("garage", key, 0), 0), 0, 3)
	car = str(cfg.get_value("garage", "car", "hatch"))
	if car != "hatch" and not cars.has(car):
		car = "hatch"  # a car not owned (an edited file): back to the hatch
	nitro = bool(cfg.get_value("garage", "nitro", false))
	for key in (cfg.get_section_keys("districts") if cfg.has_section("districts") else PackedStringArray()):
		districts[key] = _num(cfg.get_value("districts", key, 1), 1)
	for key in (cfg.get_section_keys("district_jobs") if cfg.has_section("district_jobs") else PackedStringArray()):
		district_jobs[key] = _num(cfg.get_value("district_jobs", key, 0), 0)
	for key in (cfg.get_section_keys("syrenki") if cfg.has_section("syrenki") else PackedStringArray()):
		syrenki[key] = _num(cfg.get_value("syrenki", key, 1), 1)
	for key in (cfg.get_section_keys("ladder") if cfg.has_section("ladder") else PackedStringArray()):
		ladder[key] = _num(cfg.get_value("ladder", key, 1), 1)
	for key in (cfg.get_section_keys("intro") if cfg.has_section("intro") else PackedStringArray()):
		if key == OWED_CHAPTER_ID_KEY:
			# Migrate the first string IDs. Older v2 builds cast every intro value to int.
			if not keep.has(key):
				set_owed_chapter(str(cfg.get_value("intro", key)))
		else:
			# A hand-edited or foreign value (an array, a dictionary) must not abort the load and drop
			# every later section: keep only numbers, skip the rest.
			var raw: Variant = cfg.get_value("intro", key, 1)
			if typeof(raw) in [TYPE_INT, TYPE_FLOAT, TYPE_BOOL]:
				intro[key] = int(raw)
	LessonSteps.migrate(intro)
	for key in (cfg.get_section_keys("cassettes") if cfg.has_section("cassettes") else PackedStringArray()):
		cassettes[key] = _num(cfg.get_value("cassettes", key, 1), 1)
	for key in (cfg.get_section_keys("napkin") if cfg.has_section("napkin") else PackedStringArray()):
		napkin[key] = _num(cfg.get_value("napkin", key, 1), 1)
	for key in (cfg.get_section_keys("session") if cfg.has_section("session") else PackedStringArray()):
		session[key] = cfg.get_value("session", key)
	_away = away_from(_num(session.get(SEEN_AT, -1), -1), int(Time.get_unix_time_from_system()))
	_seen = PackedByteArray()
	if cfg.has_section("seen") and (not cfg.has_section_key("seen", "career")
			or cfg.get_value("seen", "career") == cfg.get_value("keep", SEEN_CAREER_KEY, false)):
		_seen = _seen_bits(cfg.get_value("seen", "bits", ""))
	if _seen.size() > SEEN_MAX / 8:
		_seen.resize(SEEN_MAX / 8)  # a broken or foreign value: the frame's bits only
	# Older chapter numbers changed when the chair race joined. The debt is to the next chapter.
	if intro.erase(OWED_CHAPTER_KEY) and not keep.has(OWED_CHAPTER_ID_KEY):
		var next := StoryArc.next_id(intro, jobs)
		if next != "":
			set_owed_chapter(next)
	for id: String in StoryArc.ids():
		if intro.has(StoryArc.NEW_KEY + id) or intro.has(StoryArc.RUN_KEY + id):
			intro[StoryArc.PRESENTED_KEY + id] = 1
		if intro.has(StoryArc.RUN_KEY + id):
			intro[StoryArc.STARTED_KEY + id] = 1
	if int(intro.get(StoryArc.TAJNY_NO, 0)) > 0:
		intro[StoryArc.PRESENTED_KEY + StoryArc.TAJNY_KEY] = 1
	if keep.has(OWED_CHAPTER_ID_KEY):
		var raw_owed: Variant = keep[OWED_CHAPTER_ID_KEY]
		var owed: String = String(raw_owed) if raw_owed is String else ""
		var valid_owed := not StoryArc.chapter(owed).is_empty()
		if valid_owed and keep.has(OWED_LATER_KEY):
			intro[StoryArc.PRESENTED_KEY + owed] = 1
		if not valid_owed or StoryArc.presented(intro, owed):
			clear_owed_chapter()
	# Astra bug hunt 2026-12-07 A08, E06: loading ends the night. Clear and credit the pot in one save.
	if not newer and keep.has(MEET_POT_KEY):
		zl += maxi(0, _num(keep[MEET_POT_KEY], 0))
		clear_pending_meet_pot()
		save()
	elif load_note == "repaired":
		save()  # the healed record is on the disk before anything else can go wrong


## TD-8: reads the file `p` into `cfg`. "" when it is whole, else what is wrong with it. The
## bytes are looked at first, so a file that is plainly not a save never reaches the parser.
static func read_whole(p: String, cfg: ConfigFile) -> String:
	var bytes := FileAccess.get_file_as_bytes(p)
	if bytes.is_empty():
		return "empty"
	if bytes.has(0):
		return "not text"
	var i := 0
	while i < bytes.size() and bytes[i] in [9, 10, 13, 32]:
		i += 1
	if i == bytes.size() or bytes[i] != 91:  # "[": every save starts with a section
		return "not a save"
	if cfg.load(p) != OK:
		return "does not parse"
	return damage(cfg)


## TD-8: "" for a whole save, else what is missing. Half a file parses without an error, so the
## parser's OK is not enough: a file with nothing in it, a file that has `[save]` but never got to
## `[wallet]` (every build writes both, in that order), and a sealed file without its `[end]`
## were cut short. A sealed file also needs both integer wallet values to be a good copy.
## One bad job count or meet checkpoint is no damage: `heal` mends it and the rest of the record stays.
static func damage(cfg: ConfigFile) -> String:
	if cfg.get_sections().is_empty():
		return "empty"
	if cfg.has_section("save") and not cfg.has_section("wallet"):
		return "cut short"
	if _yes(cfg.get_value("save", "sealed", false)):
		if not _yes(cfg.get_value(END, "ok", false)):
			return "cut short"
		if not (cfg.get_value("wallet", "zl", false) is int and cfg.get_value("wallet", "respect", false) is int):
			return "invalid wallet"
	return ""


## Android safety (2026-12-22): mends in `cfg` the single values that used to reject the whole file
## (a job count that is no whole number from 0 up, a malformed night-meet checkpoint), and returns
## their names. With the file rejected the player lost everything since the last launch, or, when a
## newer build made a rule stricter and the copy failed it too, the whole career. A bad count takes
## `spare`'s (the last launch's copy) when that is good, else it goes; a bad checkpoint goes (an old one could pay twice).
static func heal(cfg: ConfigFile, spare: ConfigFile = null) -> PackedStringArray:
	var mended := PackedStringArray()
	for section: String in ["jobs", "district_jobs"]:
		for key: String in (cfg.get_section_keys(section) if cfg.has_section(section) else PackedStringArray()):
			if _valid_count(cfg.get_value(section, key)):
				continue
			mended.append(section + "/" + key)
			var good: Variant = spare.get_value(section, key, null) if spare != null else null
			if _valid_count(good):
				cfg.set_value(section, key, good)
			else:
				cfg.erase_section_key(section, key)
	for key: String in [MEET_REMATCH_KEY, MEET_NIGHT_KEY]:
		if not cfg.has_section_key("keep", key):
			continue
		var saved: Variant = cfg.get_value("keep", key)
		if not (_valid_meet_rematch(saved) if key == MEET_REMATCH_KEY else _valid_meet_night(saved)):
			mended.append("keep/" + key)
			cfg.erase_section_key("keep", key)
	return mended


static func _valid_count(v: Variant) -> bool:
	return v is int and v >= 0


## Mends the loaded record (`heal`); the file as it was is kept aside, as a damaged one is. The note
## "repaired" is for the stats only: the player lost nothing worth a message.
func _heal(cfg: ConfigFile) -> void:
	var spare := ConfigFile.new()
	if not FileAccess.file_exists(copy_path()) or read_whole(copy_path(), spare) != "":
		spare = null
	var mended := heal(cfg, spare)
	if mended.is_empty():
		return
	if load_note == "":
		load_note = "repaired"
		bad_why = "invalid " + ", ".join(mended)
		var aside := _bad_name()
		if SafeFile.copy(path, aside) == OK:
			bad_path = aside
			_trim_bad()
	print("wallet: %s had bad values, mended: %s" % [path, ", ".join(mended)])


static func _yes(v: Variant) -> bool:
	return v is bool and v


## TD-8: the last launch's copy of the save (user://save.bak.cfg), which a damaged file falls
## back to.
func copy_path() -> String:
	return path.get_basename() + ".bak.cfg"


## TD-8: the file that loaded whole becomes the copy for the next launch (`_ready`, once a
## launch). Never after a recovery: the copy on disk is then the good one, or there is none.
func keep_copy() -> void:
	if not persistent or blocked or load_note != "" or not FileAccess.file_exists(path):
		return
	var err := SafeFile.copy(path, copy_path())
	if err != OK:
		print("wallet: could not keep a copy of %s as %s (%s)" % [path, copy_path(), error_string(err)])


## TD-8: preserve the damaged file, then load the last launch's copy or start fresh.
## If the damaged file cannot be preserved, block writes for the session.
func _recover(why: String) -> ConfigFile:
	bad_why = why
	var aside := _bad_name()
	var cfg := ConfigFile.new()
	var copy := copy_path()
	var good_copy := FileAccess.file_exists(copy) and read_whole(copy, cfg) == ""
	# Astra bug hunt 2026-12-07 A02: keep the primary present until its atomic replacement.
	var kept := SafeFile.copy(path, aside) if good_copy else DirAccess.rename_absolute(
			ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(aside))
	if kept != OK:
		blocked = true
		load_note = "blocked"
		print("wallet: %s is damaged (%s) and could not be kept aside: nothing is written this session" % [path, why])
		return null
	bad_path = aside
	_trim_bad()
	if good_copy:
		# The copy becomes the save again at once, so a quit before the next write keeps it.
		var err := SafeFile.copy(copy, path)
		load_note = "restored"
		print("wallet: %s was damaged (%s) and is kept as %s; the last launch's copy %s was loaded%s" % [
				path, why, aside, copy, "" if err == OK else " (not yet written back: %s)" % error_string(err)])
		return cfg
	load_note = "lost"
	print("wallet: %s was damaged (%s) and is kept as %s; no good copy, a fresh start" % [path, why, aside])
	return null


## TD-8: the name a damaged file gets beside the save: save.bad-<unix time>.cfg, or -2, -3... after
## the ones already moved aside in the same second (never a name a kept one had: the order holds).
func _bad_name() -> String:
	var now := int(Time.get_unix_time_from_system())
	var n := 1
	for f in bad_files():
		var order := _bad_order(f)
		if order - order % 100 == now * 100:
			n = maxi(n, order % 100 + 1)
	return "%s.bad-%d%s.cfg" % [path.get_basename(), now, "" if n == 1 else "-%d" % n]


## TD-8: the damaged files kept beside the save, in the order they were moved aside.
func bad_files() -> PackedStringArray:
	var dir := path.get_base_dir()
	var lead := path.get_file().get_basename() + ".bad-"
	var found: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(lead) and f.ends_with(".cfg"):
			found.append(dir.path_join(f))
	found.sort_custom(func(x: String, y: String) -> bool: return _bad_order(x) < _bad_order(y))
	return PackedStringArray(found)


## "save.bad-1794000000-2.cfg" -> 179400000002: the second it was moved, then its number.
static func _bad_order(f: String) -> int:
	var parts := f.get_file().get_basename().get_slice(".bad-", 1).split("-")
	return int(parts[0]) * 100 + (int(parts[1]) if parts.size() > 1 else 1)


func _trim_bad() -> void:
	var kept := bad_files()
	for i in maxi(0, kept.size() - BAD_KEPT):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(kept[i]))


## Loop 3h slice 1: where the copy of a version-`version` file goes before it is migrated
## (beside the save: user://save.v1.cfg).
func backup_path(version: int) -> String:
	return path.get_basename() + ".v%d.cfg" % version


## Loop 3h slice 1: brings a save of version `from` up to VERSION in place, one step at a time.
## Returns the version it ends at. Each step only adds or reshapes: progress is never dropped.
static func migrate(cfg: ConfigFile, from: int) -> int:
	var v := from
	if v < 2:
		# 1 -> 2 (loop 3h): an egg saved as `true` (v0.65, before MW-6 kept the day) becomes 1
		# (found, the day unknown), as load_save always read it; the districts, their jobs and
		# the Syrenki start empty (districts.gd discovers, quietly, the districts of the places
		# and eggs already found).
		for key in (cfg.get_section_keys("eggs") if cfg.has_section("eggs") else PackedStringArray()):
			var e: Variant = cfg.get_value("eggs", key, false)
			if e is bool:
				if e:
					cfg.set_value("eggs", key, 1)
				else:
					cfg.erase_section_key("eggs", key)
		v = 2
	if v < 3:
		_migrate_opening(cfg)
		v = 3
	if v < 4:
		var facts := {}
		var counts := {}
		for key in (cfg.get_section_keys("intro") if cfg.has_section("intro") else PackedStringArray()):
			facts[key] = cfg.get_value("intro", key)
		for key in (cfg.get_section_keys("jobs") if cfg.has_section("jobs") else PackedStringArray()):
			counts[key] = cfg.get_value("jobs", key)
		if StoryArc.settle_old(facts, counts):
			for key: String in facts:
				if key.begins_with(StoryArc.DONE_KEY) or key.begins_with(StoryArc.GOLD_KEY):
					cfg.set_value("intro", key, facts[key])
		v = 4
	cfg.set_value("save", "version", v)
	return v


## Freeze chapter credit from pre-opening careers and keep flight earned under the first-pay rule.
static func _migrate_opening(cfg: ConfigFile) -> void:
	var facts := {}
	var counts := {}
	for key in (cfg.get_section_keys("intro") if cfg.has_section("intro") else PackedStringArray()):
		facts[key] = cfg.get_value("intro", key)
	for key in (cfg.get_section_keys("jobs") if cfg.has_section("jobs") else PackedStringArray()):
		counts[key] = cfg.get_value("jobs", key)
	if facts.has(FIRST_WIN_KEY) and not facts.has("done"):
		facts[StoryArc.TAJNY_OWED] = 1
	if StoryArc.is_done(StoryArc.TAJNY_KEY, facts, counts):
		cfg.set_value("intro", StoryArc.DONE_KEY + StoryArc.TAJNY_KEY, 1)
		return
	var paid := false
	for key: String in counts:
		if int(counts[key]) > 0 and is_success_kind(key):
			paid = true
			break
	cfg.set_value("intro", StoryArc.OPENING_RULES, 1)
	if int(facts.get(StoryArc.TAJNY_KEY, 0)) == 0:
		cfg.set_value("intro", StoryArc.TAJNY_OWED, 1)
	if paid:
		cfg.set_value("intro", LEGACY_FLIGHT, 1)
	if paid or facts.has(FIRST_WIN_KEY) or int(facts.get(StoryArc.TAJNY_NO, 0)) > 0:
		var result: Variant = facts.get(FIRST_WIN_KEY)
		# V2 normally wrote an integer marker. Honor any explicit legacy text and use payment for an ambiguous marker.
		var legacy_result: String = String(result) if result is String else ""
		var skipped := legacy_result == "skipped" or (not paid and legacy_result != "paid")
		cfg.set_value("intro", FIRST_WIN_KEY, FIRST_WIN_SKIPPED if skipped else FIRST_WIN_PAID)


## Onboarding phase 2 (13 Dec, plan P4): seconds since the save was last written in play, read once at
## load before this session's first write moves it (-1: unknown: no stamp yet, or a clock that went
## back). first10.gd gives a returning player one short refresher past WELCOME_AWAY_S.
func away_seconds() -> int:
	return _away


## Play began this launch: saves stamp SEEN_AT from now on (`_stamp_live`).
func played() -> void:
	_stamp_live = true


## Pure: the gap from a saved stamp to now (-1 when unknown or in the future).
static func away_from(seen_at: int, now: int) -> int:
	return now - seen_at if seen_at > 0 and now >= seen_at else -1


func save() -> void:
	if _held > 0:
		_held_dirty = true
		return
	_writes += 1
	if persistent and not newer and not blocked:
		_write_config(_save_config())
	if not _receipts.is_empty():
		var receipts := _receipts
		_receipts = []
		if not newer and not blocked and (not persistent or save_error == OK):
			for confirm in receipts:
				if confirm.is_valid():
					confirm.call()


## Astra hunt A03 (build 20): a settlement (the pay, the chapter's medal, its run mark, the next
## friend's priority) is one write, so a crash between them can't leave a paid wallet with an open
## chapter. Saves asked while held wait for the last `release_save`, which writes once if any did.
var _receipts: Array[Callable] = []
var _job_bonus := 0
var _held := 0
var _held_dirty := false
var _writes := 0


## How many times the record was written (or would have been, with --nosave): the checks count
## write boundaries with it.
func write_count() -> int:
	return _writes


func hold_save() -> void:
	_held += 1
	if _held == 1:
		# GDScript has no finally: a script error between hold and release would keep every later
		# save silent until a restart. The hold never outlives the frame it was taken in.
		_drop_stuck_hold.call_deferred()


## End of the frame that took the hold: still held means a release was skipped (an error in the
## settlement): drop the hold and write what waited.
func _drop_stuck_hold() -> void:
	if _held <= 0:
		return
	print("wallet: a save hold was never released; dropped, the record is written now")
	_held = 0
	if _held_dirty:
		_held_dirty = false
		save()


func release_save() -> void:
	_held = maxi(_held - 1, 0)
	if _held == 0 and _held_dirty:
		_held_dirty = false
		save()


## Runs a synchronous settlement and returns its result. Any saves it requests write together.
func settle(fn: Callable) -> Variant:
	hold_save()
	var result: Variant = fn.call()
	release_save()
	return result


## A skip touches career facts only. Roll them back if the atomic replacement fails.
func commit_chapter_skip(id: String, retire_checkpoint: Callable) -> bool:
	if newer or blocked or _held > 0 or id == "" or StoryArc.next_id(intro, jobs) != id:
		return false
	var old_intro := intro.duplicate()
	var old_keep := keep.duplicate(true)
	intro[StoryArc.SKIP_KEY + id] = 1
	intro.erase(StoryArc.RUN_KEY + id)
	intro.erase(StoryArc.NEW_KEY + id)
	clear_run_origin(id)
	StoryArc.clear_attempts(id, intro)
	keep_unset(StoryArc.RERING_KEY + id)
	if retire_checkpoint.is_valid():
		retire_checkpoint.call(intro, keep)
	var miss: Variant = keep.get(StoryArc.MISSED_KEY)
	if miss is Dictionary and miss.get("id") == id:
		keep.erase(StoryArc.MISSED_KEY)
	clear_owed_chapter()
	var next := StoryArc.next_id(intro, jobs)
	if next != "" and not StoryArc.presented(intro, next):
		set_owed_chapter(next)
	save()
	if not persistent or save_error == OK:
		return true
	intro.assign(old_intro)
	keep.assign(old_keep)
	return false


## Build the record before writing it so a reset can save a fresh record before clearing this one.
func _save_config() -> ConfigFile:
	if _stamp_live:
		session[SEEN_AT] = int(Time.get_unix_time_from_system())  # the last time this save was in play
	var cfg := ConfigFile.new()
	cfg.set_value("save", "sealed", true)  # TD-8: the file's first line; `[end]` below must follow
	cfg.set_value("save", "version", VERSION)
	cfg.set_value("wallet", "zl", zl)
	cfg.set_value("wallet", "respect", respect)
	for key in jobs:
		cfg.set_value("jobs", key, jobs[key])
	for key in best:
		cfg.set_value("best", key, best[key])
	for key in eggs:
		cfg.set_value("eggs", key, int(eggs[key]))
	cfg.set_value("police", "cautions_today", cautions_today)
	cfg.set_value("police", "cautions_day", cautions_day)
	cfg.set_value("police", "escapes_total", escapes_total)
	for key in keep:
		cfg.set_value("keep", key, keep[key])
	if not _seen.is_empty():
		cfg.set_value("keep", SEEN_CAREER_KEY, true)
	for key in notes:
		cfg.set_value("notes", key, notes[key])
	for key in chapters_done:
		cfg.set_value("notes_chapters", key, chapters_done[key])
	for n in tracks:
		cfg.set_value("polnoc", "track_%d" % n, tracks[n])
	cfg.set_value("polnoc", "chapters", track_chapters)
	for key in tapes:
		cfg.set_value("tapes", key, tapes[key])
	for key in kadr:
		cfg.set_value("kadr", key, kadr[key])
	for key in kadr_photos:
		cfg.set_value("kadr_photos", key, kadr_photos[key])
	cfg.set_value("garage", "paint", paint)
	for key in paints:
		cfg.set_value("garage", "own_" + str(key), int(paints[key]))
	cfg.set_value("garage", "car", car)
	for key in cars:
		cfg.set_value("garage", "ownc_" + str(key), int(cars[key]))
	for key in tune:
		cfg.set_value("garage", "tune_" + str(key), int(tune[key]))
	cfg.set_value("garage", "nitro", nitro)
	for key in districts:
		cfg.set_value("districts", key, int(districts[key]))
	for key in district_jobs:
		cfg.set_value("district_jobs", key, int(district_jobs[key]))
	for key in syrenki:
		cfg.set_value("syrenki", key, int(syrenki[key]))
	for key in ladder:
		cfg.set_value("ladder", key, int(ladder[key]))
	for key in intro:
		cfg.set_value("intro", key, int(intro[key]))
	for key in cassettes:
		cfg.set_value("cassettes", key, int(cassettes[key]))
	for key in napkin:
		cfg.set_value("napkin", key, int(napkin[key]))
	for key in session:
		cfg.set_value("session", key, session[key])
	if not _seen.is_empty():
		cfg.set_value("seen", "bits", Marshalls.raw_to_base64(_seen))
		cfg.set_value("seen", "career", true)
	for section in _extra:
		for key in _extra[section]:
			cfg.set_value(section, key, _extra[section][key])
	cfg.set_value(END, "ok", true)  # TD-8: the file's last section; without it the file was cut short
	return cfg


## Track the result of an atomic write, including a failed replacement from New Game.
func _write_config(cfg: ConfigFile) -> void:
	_record_write(SafeFile.write(cfg, path))


func _record_write(error: Error) -> void:
	save_error = error
	if save_error == OK:
		_saved_frame = Engine.get_process_frames()
	else:
		save_failures += 1
		if save_failures == 1:
			print("wallet: could not write %s (%s); the file is as it was" % [path, error_string(save_error)])
			save_failed.emit(save_error)


## Save when the app pauses, loses focus or closes, including changes made since a same-frame write.
func flush() -> void:
	if not persistent or newer or blocked:
		return
	var cfg := _save_config()
	# Callers can update kept data after a same-frame save. A failed write must also be retried,
	# so New Game and Bring Back the Previous Game can see storage is writable again.
	if save_error == OK and _saved_frame == Engine.get_process_frames() and cfg.encode_to_text() == FileAccess.get_file_as_string(path):
		return
	_write_config(cfg)


## The city objects plan, step 7 (docs/design/drivable-city-build.md 5.2): a fence or hedge panel
## the player broke (soft_things.gd `broke`, main.gd). Only counters, by kind, kept in the save's
## [keep] section as `smash_<kind>` (no section of their own, no version bump): what a records line
## ("Płoty: 214"), an achievement or a later invoice would read. Written with the next save.
func count_smash(kind: String) -> void:
	var key := "smash_" + kind
	keep[key] = int(keep.get(key, 0)) + 1


## Step 7: how many panels of `kind` (fence, hedge) the player has broken, over every session.
func smashed(kind: String) -> int:
	return int(keep.get("smash_" + kind, 0))


## Step 8a (drivable-city-build.md 5.2): a parked car the player pushed (soft_things.gd `pushed`,
## main.gd), a chain's second car too. One counter in [keep], `pushed_cars`, as the smashes are.
func count_push() -> void:
	keep["pushed_cars"] = int(keep.get("pushed_cars", 0)) + 1


## Step 8a: how many parked cars the player has pushed, over every session.
func pushed_cars() -> int:
	return int(keep.get("pushed_cars", 0))


## Wipes the record (--reset-save). New Game writes the fresh record before clearing this one.
func reset(write := true) -> void:
	zl = 0
	respect = 0
	jobs.clear()
	best.clear()
	eggs.clear()
	cautions_today = 0
	cautions_day = 0
	escapes_total = 0
	keep.clear()
	notes.clear()
	chapters_done.clear()
	tracks.clear()
	track_chapters = 0
	tapes.clear()
	kadr.clear()
	kadr_photos.clear()
	paint = "red"
	paints.clear()
	car = "hatch"
	cars.clear()
	tune.clear()
	nitro = false
	districts.clear()
	district_jobs.clear()
	syrenki.clear()
	ladder.clear()
	intro.clear()
	cassettes.clear()
	napkin.clear()
	session.clear()
	_seen = PackedByteArray()
	if write:
		save()
	changed.emit(zl, respect, 0)


## Save and resume: the path of the copy `start_over` keeps of the old save (user://save.prev.cfg).
func previous_path() -> String:
	return path.get_basename() + ".prev.cfg"


## Android safety (2026-12-22): Settings → BRING BACK THE PREVIOUS GAME. True when `start_over` kept a whole
## save this build can read. Read from the disk once a scene (the panel asks on every sync).
func previous_ready() -> bool:
	if not persistent or newer or blocked:
		return false
	if _previous < 0:
		var cfg := ConfigFile.new()
		_previous = int(not FileAccess.file_exists(_outgoing_path())
				and FileAccess.file_exists(previous_path()) and read_whole(previous_path(), cfg) == ""
				and int(_num(cfg.get_value("save", "version", 1), 1)) <= VERSION)
	return _previous == 1


var _previous := -1


## Where the running career waits while the two files change places.
func _parked_path() -> String:
	return path.get_basename() + ".swap.cfg"


## Android safety: the previous game becomes the save, and this one (when it has any progress) the
## previous, so the step can be taken back. Nothing is written after it (`blocked`): main.gd loads
## the scene, and with it the save, again. False with both files as they were.
func restore_previous() -> bool:
	if not persistent or newer or blocked or not _finish_new_game() or not previous_ready():
		return false
	flush()
	if save_error != OK:
		return false
	if not has_progress():
		if SafeFile.move(previous_path(), path) != OK:
			return false
	else:
		if SafeFile.copy(path, _parked_path()) != OK:
			return false
		if SafeFile.copy(previous_path(), path) != OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_parked_path()))
			return false
		_finish_restore()
	blocked = true
	print("wallet: the previous game is back%s" % (", this one kept as %s" % previous_path() if has_progress() else ""))
	return true


## The swap's last step, and at launch the end of one a crash cut in half: the parked career becomes
## the previous game once that one is the save; before that, it is only a spare copy of the save.
func _finish_restore() -> void:
	if not persistent or not FileAccess.file_exists(_parked_path()):
		return
	if FileAccess.get_file_as_bytes(path) == FileAccess.get_file_as_bytes(previous_path()):
		SafeFile.move(_parked_path(), previous_path())
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_parked_path()))


## Save and resume: anything worth resuming (money, respect, a job, a find, a beaten rival, a
## guide beat, or a spot of the last session). A fresh save offers only "tap to drive".
func has_progress() -> bool:
	# Astra bug hunt 2026-12-07 S2-9 (A16): opening setup can be saved before any play.
	var setup_marks := int(intro.has(StoryArc.TAJNY_OWED)) + int(intro.has("opened")) + int(intro.has(StoryArc.OPENING_RULES)) \
			+ int(intro.has(LessonSteps.DONE_KEY)) + int(intro.has(LessonSteps.STEP_KEY)) \
			+ int(int(intro.get(DELIVERY_CHOICE_KEY, -1)) == 0)
	return zl != 0 or respect != 0 or not (jobs.is_empty() and eggs.is_empty() and notes.is_empty()
			and districts.is_empty() and syrenki.is_empty() and ladder.is_empty() and intro.size() == setup_marks
			and paints.is_empty() and cars.is_empty() and tune.is_empty() and not nitro and kadr.is_empty() and tapes.is_empty() and (session.is_empty() or session.keys() == [SEEN_AT]))  # the stamp alone is no progress


func _new_path() -> String:
	return path.get_basename() + ".new.cfg"


func _outgoing_path() -> String:
	return path.get_basename() + ".outgoing.cfg"


## The fresh candidate is consumed by the atomic replacement of the active save. While it
## still exists, the previous slot must stay as it was. Discard the outgoing copy first so
## another interruption during cleanup cannot be mistaken for a successful replacement.
func _finish_new_game() -> bool:
	var fresh := _new_path()
	var outgoing := _outgoing_path()
	if not FileAccess.file_exists(fresh):
		if not FileAccess.file_exists(outgoing):
			return true
		if SafeFile.move(outgoing, previous_path()) != OK:
			return false
		_previous = -1
		return true
	if FileAccess.file_exists(outgoing) and DirAccess.remove_absolute(ProjectSettings.globalize_path(outgoing)) != OK:
		return false
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(fresh)) == OK


## Save and resume: keep the two existing careers until "NOWA GRA" has committed the fresh one.
## With --nosave, clear the live career in memory.
func start_over() -> bool:
	if newer or blocked:
		return false
	if persistent:
		if not _finish_new_game():
			return false
		# Keep live progress, including a career that has never been written successfully.
		var progressed := has_progress()
		if progressed:
			flush()
			if save_error != OK:
				return false
		var fresh := new()
		fresh._extra = _extra
		fresh.intro[DELIVERY_CHOICE_KEY] = 0
		var cfg: ConfigFile = fresh._save_config()
		fresh.free()
		# A second NEW GAME on an untouched career keeps the real one in the previous slot.
		if FileAccess.file_exists(path) and (progressed or not FileAccess.file_exists(previous_path())):
			if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(previous_path())):
				return false
			var err := SafeFile.write(cfg, _new_path())
			if err == OK:
				err = SafeFile.copy(path, _outgoing_path())
			if err == OK:
				err = SafeFile.move(_new_path(), path)
			_record_write(err)
			if not _finish_new_game():
				push_warning("wallet.gd: New Game file cleanup or previous career promotion is pending")
		else:
			_write_config(cfg)
		if save_error != OK:
			return false
	reset(false)
	intro[DELIVERY_CHOICE_KEY] = 0
	_previous = -1
	print("wallet: a new game%s" % (" (the old save kept as %s)" % previous_path() if persistent else " (not saved)"))
	return true


## Save and resume: write the car's spot after `min_move` metres or a change of level.
## True when written. Old saves pick up a height on their next write.
func remember_spot(pos: Vector3, yaw: float, tunnel: bool, now: int, min_move := 5.0) -> bool:
	# Astra bug hunt 2026-12-07 A14, B-04, D03: stacked roads can share the same x and z.
	if session.has("x") and session.has("z") and session.has("y") \
			and absf(float(session["y"]) - pos.y) < 1.0 \
			and Vector2(float(session["x"]), float(session["z"])).distance_to(Vector2(pos.x, pos.z)) < min_move \
			and bool(int(session.get("tunnel", 0))) == tunnel:
		return false
	session["x"] = snappedf(pos.x, 0.01)
	session["y"] = snappedf(pos.y, 0.01)
	session["z"] = snappedf(pos.z, 0.01)
	session["yaw"] = snappedf(yaw, 0.001)
	session["tunnel"] = 1 if tunnel else 0
	session["at"] = now
	save()
	return true


## Save and resume: [position, yaw, tunnel] or []. Legacy spots have no session["y"].
func resume_spot() -> Array:
	if not session.has("x") or not session.has("z"):
		return []
	return [Vector3(float(session["x"]), float(session.get("y", 0.0)), float(session["z"])), float(session.get("yaw", 0.0)), int(session.get("tunnel", 0)) == 1]


## Missing and older saves have no origin. Ignore malformed pairs.
func run_origin(checkpoint: String) -> Dictionary:
	var origins: Variant = keep.get("run_origin")
	if origins is Dictionary:
		var pair: Variant = origins.get(checkpoint)
		if pair is Dictionary and pair.get("launch") is int and pair.get("run") is int \
				and pair.launch > 0 and pair.run > 0:
			return {"origin_launch": pair.launch, "origin_run": pair.run}
	return {}


## Shares the checkpoint's save. Only the pair of counters survives a restart.
func set_run_origin(checkpoint: String, launch: int, run: int) -> void:
	if checkpoint == "":
		return
	if not keep.get("run_origin") is Dictionary:
		keep["run_origin"] = {}
	keep.run_origin[checkpoint] = {"launch": launch, "run": run}


func clear_run_origin(checkpoint: String) -> void:
	if keep.get("run_origin") is Dictionary:
		keep.run_origin.erase(checkpoint)
		if keep.run_origin.is_empty():
			keep.erase("run_origin")


## Only an owner at a terminal result can request a receipt. Defer through the
## outermost hold. A failed write consumes its receipts too, even if a later save works.
func pay_run(amount: int, gain: int, kind: String, paid: bool, confirm: Callable, checkpoint: String) -> void:
	hold_save()
	clear_run_origin(checkpoint)
	if paid:
		pay(amount, gain, kind)
	else:
		save()
	_receipts.append(confirm.bind(_job_bonus if paid else 0))
	release_save()


## Pays `amount` złoty and `gain` respect, counts a finished job of `kind` (if any)
## and saves.
func pay(amount: int, gain := 0, kind := "") -> void:
	zl += amount
	respect += gain
	if kind != "":
		jobs[kind] = int(jobs.get(kind, 0)) + 1
		if district != "" and not kind in NOT_DISTRICT:
			district_jobs[district] = int(district_jobs.get(district, 0)) + 1
	var paid := zl
	_job_bonus = 0
	if kind != "":
		# Astra bug hunt 2026-12-07 A10, C02: the job and its First Step share one write.
		job_paid.emit(kind)
	if kind == "race":
		_receipts.append(race_paid.emit.bind(amount, _job_bonus))
	save()
	changed.emit(zl, respect, amount + (zl - paid))
	print("wallet: +%d zł, +%d respect (%s) -> %d zł, respect %d" % [amount, gain, kind if kind != "" else "-", zl, respect])


## Adds a reward during job_paid so pay() saves it and emits the total with the job.
func add_job_bonus(amount: int, gain: int) -> void:
	_job_bonus += amount
	zl += amount
	respect += gain


## Presents a story invitation and records a committed attempt in the same write.
func mark_story_invitation(id: String, started: bool) -> void:
	if StoryArc.mark_invitation(intro, id, started):
		save()


func mark_intro(key: String) -> void:
	if not intro.has(key):
		intro[key] = 1
		save()


## Save the next unfinished driving step, or its completion when the lesson retires.
func save_lesson_step(step: int) -> void:
	if step >= 0:
		intro.erase(LessonSteps.DONE_KEY)
		intro[LessonSteps.STEP_KEY] = step
		save()
	else:
		var had_step := intro.erase(LessonSteps.STEP_KEY)
		if had_step or not intro.has(LessonSteps.DONE_KEY):
			intro[LessonSteps.DONE_KEY] = 1
			save()


func count_chapter_failure(id: String) -> int:
	var key := StoryArc.FAILURES_KEY + id
	var count := int(intro.get(key, 0)) + 1
	intro[key] = count
	return count


## Checkpoint and foreground flushes share this progress with the rest of the career.
func chapter_stall_progress(id: String, delta_ms: int, checkpoint: bool) -> int:
	var key := StoryArc.STALLED_KEY + id
	if checkpoint:
		intro.erase(key)
		return 0
	var ms := int(intro.get(key, 0)) + delta_ms
	intro[key] = ms
	return ms


## Records the next friend's priority so it can be saved with the chapter result.
func set_owed_chapter(id: String) -> void:
	keep[OWED_CHAPTER_ID_KEY] = id
	keep.erase(OWED_LATER_KEY)
	keep.erase(OWED_TIME_KEY)


## Clears the next friend's priority and reports whether the caller has a change to save.
func clear_owed_chapter() -> bool:
	keep.erase(OWED_LATER_KEY)
	keep.erase(OWED_TIME_KEY)
	return keep.erase(OWED_CHAPTER_ID_KEY)


## Keeps the unclaimed drag pot for the same save as the result or payout.
func set_pending_meet_pot(amount: int) -> void:
	if amount > 0:
		keep[MEET_POT_KEY] = amount
	else:
		clear_pending_meet_pot()


## Clears the drag pot before payout or rematch. True when a saved pot was pending.
func clear_pending_meet_pot() -> bool:
	return keep.erase(MEET_POT_KEY)


## The countdown keeps its stake even if that stake is zero. The caller saves with the run mark.
func set_meet_rematch(stake: int, earned: bool) -> void:
	keep[MEET_REMATCH_KEY] = {"stake": stake, "earned": earned}


## An accepted rematch's checkpoint, or an empty dictionary for a save without one.
func meet_rematch() -> Dictionary:
	var saved: Variant = keep.get(MEET_REMATCH_KEY)
	return saved if _valid_meet_rematch(saved) else {}


## A checkpoint is usable for both restore and backup recovery only with its full payload.
static func _valid_meet_rematch(saved: Variant) -> bool:
	return saved is Dictionary and saved.get("stake") is int and saved.stake >= 0 and saved.get("earned") is bool


## Clear the countdown before settling or quitting it. The caller saves the associated result.
func clear_meet_rematch() -> void:
	keep.erase(MEET_REMATCH_KEY)


## The night race's place `p` for the easier rematch: the last places add one to the streak lost in a
## row (ladder.gd `ease_of`), a win clears it, a podium leaves it. The caller saves.
func count_meet_race(p: int) -> void:
	if p == 1:
		keep.erase(MEET_LOST_KEY)
	elif p > 3:
		keep[MEET_LOST_KEY] = meet_races_lost() + 1


func meet_races_lost() -> int:
	return int(keep.get(MEET_LOST_KEY, 0))


## The race payment saves its place and stake. The stadium verdict advances the same checkpoint.
func set_meet_night(tier: int, place := 0, stake := 0, raid_resolved := false) -> void:
	keep[MEET_NIGHT_KEY] = {"tier": tier, "place": place, "stake": stake}
	if raid_resolved:
		keep[MEET_NIGHT_KEY]["raid_resolved"] = true


## The resumable night's checkpoint. Older saves can have a run mark with no checkpoint.
func meet_night() -> Dictionary:
	var saved: Variant = keep.get(MEET_NIGHT_KEY)
	return saved if _valid_meet_night(saved) else {}


static func _valid_meet_night(saved: Variant) -> bool:
	return saved is Dictionary and saved.get("tier") is int and saved.tier >= 1 and saved.tier <= 4 \
			and saved.get("place") is int and saved.place >= 0 \
			and saved.get("stake") is int and saved.stake >= 0 \
			and saved.get("raid_resolved", false) is bool and (not saved.get("raid_resolved", false) or saved.place > 0)


## Clear with the run mark at the end of the night.
func clear_meet_night() -> void:
	keep.erase(MEET_NIGHT_KEY)


## Loop 3h slice 4: the jobs finished, of every paid kind but NOT_JOBS (a kebab, słoiki, a rescue,
## a Łuber ride, the round-up, "Na czasie"...). Old saves count from the totals they kept by kind.
func jobs_done() -> int:
	var n := 0
	for k in jobs:
		if not str(k) in NOT_JOBS:
			n += int(jobs[k])
	return n


## The save's first success (F 2026-12-12, engagement plan question 1): a paid job, or a won rival
## race (a street race pays only a win, rivals.gd). HELI and the phone open with it (first10.gd,
## tajny_klient.gd `setup`). `w`: this wallet or a check's stand-in with `jobs` and `jobs_done()`.
static func first_success(w: Node) -> bool:
	return w != null and (int(w.jobs_done()) > 0 or int(w.jobs.get("race", 0)) > 0)


## A payout of `kind` is a first success (see `first_success`).
static func is_success_kind(kind: String) -> bool:
	return kind == "race" or not kind in NOT_JOBS


## A charge with no other saved facts.
func spend(amount: int) -> bool:
	return commit_shop(amount) == ""


## Applies a purchase and its price in one save. The callback stages only the fields backed up here.
## Returns "" on success (also in --nosave), "short" if unaffordable, or "failed" if it cannot be saved.
func commit_shop(price: int, apply := Callable()) -> String:
	if newer or blocked or _held > 0:
		return "failed"
	if price < 0 or (price > 0 and price > zl):
		return "short"
	var old_zl := zl
	var old_paint := paint
	var old_paints := paints.duplicate()
	var old_car := car
	var old_cars := cars.duplicate()
	var old_nitro := nitro
	var old_tune := tune.duplicate()
	var old_keep := keep.duplicate(true)
	var old_respect := respect
	var old_intro := intro.duplicate()
	var old_napkin := napkin.duplicate()
	var old_tracks := tracks.duplicate()
	zl -= price
	if apply.is_valid():
		apply.call()
	save()
	if persistent and save_error != OK:
		zl = old_zl
		paint = old_paint
		paints.assign(old_paints)
		car = old_car
		cars.assign(old_cars)
		nitro = old_nitro
		tune.assign(old_tune)
		keep.assign(old_keep)
		respect = old_respect
		intro.assign(old_intro)
		napkin.assign(old_napkin)
		tracks.assign(old_tracks)
		return "failed"
	if price > 0 or respect != old_respect:
		changed.emit(zl, respect, -price)
	return ""


## Stages a chapter checkpoint for the caller's write.
func stage_intro(facts: Dictionary) -> void:
	intro.merge(facts, true)


## Stages a napkin line and its reward for the purchase write.
func stage_napkin(id: String, date: int, gain: int) -> void:
	napkin[id] = date
	respect += gain


## Stages a PÓŁNOC FM unlock for the caller's write.
func stage_track(n: int, date: int) -> void:
	tracks[n] = date


## A traffic fine and its respect loss land together. Returns the respect taken, or -1 on failure.
func commit_fine(price: int, loss: int, least: int) -> int:
	var taken := clampi(respect - least, 0, maxi(loss, 0))
	if price == 0 and taken == 0:
		return 0
	if commit_shop(price, func() -> void: respect -= taken) != "":
		return -1
	return taken


## Loop 3g-1: respect only (an escape from the police, +15); the złoty are never touched.
func add_respect(gain: int) -> void:
	respect += gain
	save()
	changed.emit(zl, respect, 0)
	print("wallet: +%d respect (police) -> %d zł, respect %d" % [gain, zl, respect])


## Road life (road_life.gd, F 2026-11-23): respect taken for a hit on an ambulance or blocking
## one, at most `loss` and never below `least` (road_rules.gd `respect_floor`: a ladder rung the
## player has opened stays open). Returns what was taken (0: nothing). The police still never
## take any (the notebook below).
func lose_respect(loss: int, least: int) -> int:
	var take := clampi(respect - least, 0, maxi(loss, 0))
	if take == 0:
		return 0
	respect -= take
	save()
	changed.emit(zl, respect, 0)
	print("wallet: -%d respect (road) -> %d zł, respect %d" % [take, zl, respect])
	return take


## Loop 3g-1: a caution in the joke notebook on day `today` (yyyymmdd); returns today's count.
func add_caution(today: int) -> int:
	if cautions_day != today:
		cautions_day = today
		cautions_today = 0
	cautions_today += 1
	save()
	return cautions_today


## Loop 3g-1: the notebook's count for `today` (0 if the last caution was on another day).
func cautions_on(today: int) -> int:
	return cautions_today if cautions_day == today else 0


## Loop 3g-1: an escape counted (never money).
func add_escape() -> void:
	escapes_total += 1
	save()


## Records a time under `key`, snapped to `step` s (0.1 by default; the chair race keeps 0.01 for its
## "REKORD −0,12 S"); true if it beats the best (or is the first). Chair race PR 3a (critique-2 item 17):
## the time is snapped first and then compared, so 17.836 against a kept 17.84 is no record.
func record(key: String, seconds: float, step := 0.1) -> bool:
	var t := snappedf(seconds, step)
	if best.has(key) and float(best[key]) <= t:
		return false
	best[key] = t
	save()
	return true


func best_time(key: String) -> float:
	return float(best.get(key, -1.0))


## Keeps `value` under `key` in [keep] and saves now (chair race PR 3b: the invite, the after-hours ghost
## as base64 text, the medals, the chosen chair; anything another script keeps that must not wait for the
## next save). null erases the key.
func keep_set(key: String, value: Variant) -> void:
	if value == null:
		keep.erase(key)
	else:
		keep[key] = value
	save()


## An equipment toggle is accepted only after a standalone write succeeds.
func try_keep_toggle(key: String, on: bool) -> bool:
	return commit_shop(0, func() -> void: keep_progress(key, on)) == ""


## A running clock updates the next snapshot without writing the file on each tick.
func keep_progress(key: String, value: Variant) -> void:
	keep[key] = value


## Drops `key` from [keep] without a save of its own: the caller's next write takes it (a settlement
## held with `hold_save`, trend_job.gd's padel games, Astra hunt A14).
func keep_unset(key: String) -> void:
	keep.erase(key)


## Owns the look or roof load `id` for nothing, with the values in `kept` that go with it (null erases one), all
## in one write (garage.gd `take_gift`). False, and nothing changed, when it could not be written.
func take_free(id: String, kept: Dictionary) -> bool:
	return commit_shop(0, func() -> void:
		tune[id] = 1
		for key: String in kept:
			if kept[key] == null:
				keep_unset(key)
			else:
				keep_progress(key, kept[key])
	) == ""


## Marks an easter egg found (loop MW-6: on day `date`, yyyymmdd); true the first time.
func find_egg(id: String, date := 1) -> bool:
	if eggs.has(id):
		return false
	eggs[id] = maxi(1, date)
	save()
	return true


## Loop MW-6: every egg card found (the save's ids; the five of v0.65 are cards too).
func eggs_found() -> int:
	return eggs.size()


## Loop MW-6: the egg cards in all (EGGS' five until egg_book.gd says).
func egg_count() -> int:
	return eggs_total if eggs_total > 0 else EGGS.size()


func summary() -> String:
	return "%d zł, respect %d, jobs %s, best %s, eggs %d/%d, notebook %d, tapes %d, kadr %d, paint %s (%d bought), districts %d, syrenki %d, ladder %d, intro %d, resume %s, save v%d" % [zl, respect,
			jobs, best, eggs_found(), egg_count(), notes.size(), tapes.size(), kadr.size(), paint, paints.size(), districts.size(),
			syrenki.size(), ladder.size(), intro.size(), "yes" if session.has("x") else "no", loaded_version]


## "1 240 zł": thousands apart with a space, the Polish way.
static func money(amount: int) -> String:
	var digits := str(absi(amount))
	var out := ""
	while digits.length() > 3:
		out = " " + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	return ("-" if amount < 0 else "") + digits + out + " zł"


# --- the visited map (discover jobs PR 3) ------------------------------------------------------

## Marks square `cell` (job_places.gd `seen_cell`) visited; true when it was new. Saved with the next save.
func mark_seen(cell: int) -> bool:
	if cell < 0 or cell >= SEEN_MAX:
		return false
	var byte := cell >> 3
	if _seen.size() <= byte:
		_seen.resize(byte + 1)
	var bit := 1 << (cell & 7)
	if _seen[byte] & bit:
		return false
	_seen[byte] = _seen[byte] | bit
	return true


## The saved [seen] bits decoded; anything not a base64 string (a hand-edited or broken file) is
## an empty map, never an error (audit #1502).
static func _seen_bits(v: Variant) -> PackedByteArray:
	var t := str(v) if v is String else ""
	var length := t.length()
	var max_length := 4 * ((SEEN_MAX / 8 + 2) / 3)
	if length == 0 or length > max_length or length % 4 != 0:
		return PackedByteArray()
	var padding := t.find("=")
	if padding >= 0:
		if padding < length - 2 or t.substr(padding) not in ["=", "=="]:
			return PackedByteArray()
		length = padding
	for i in length:
		if not (t[i] in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):
			return PackedByteArray()
	return Marshalls.base64_to_raw(t)


func seen(cell: int) -> bool:
	return cell >= 0 and cell < SEEN_MAX and (cell >> 3) < _seen.size() and (_seen[cell >> 3] & (1 << (cell & 7))) != 0


func seen_count() -> int:
	var n := 0
	for b in _seen:
		var v := b
		while v:
			n += v & 1
			v >>= 1
	return n
