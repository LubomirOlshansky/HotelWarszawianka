extends SceneTree
## Records Hrabia's laps for the stadium's final (data/drift_hrabia.json, read by drift_tandem.gd): the test driver
## (drift_pilot.gd) drives the player's own car (drift_body.gd) from a standstill, and a lap without a spin or a wall is
## kept, with its points, until it has rolled ROLL s past the finish. Run it again after a change to the car's physics,
## the track or the points (check_drift_event T1 says when): it writes the same file for the same code.
##   godot --headless --path game --script res://tools/record_drift_rival.gd   (~1 min)

const Body := preload("res://scripts/drift_body.gd")
const Points := preload("res://scripts/drift_points.gd")
const Pilot := preload("res://scripts/drift_pilot.gd")
const Yard := preload("res://scripts/drift_yard.gd")
const DriftLine := preload("res://scripts/drift_line.gd")
const Tandem := preload("res://scripts/drift_tandem.gd")

const DT := 1.0 / 60.0
const EVERY := 4
const LAPS := 3
const ROLL := 1.5
## The slides he aims for (°), tried in turn with new seeds.
const WANT := [44.0, 40.0, 47.0]
const LATE := 0.08
const SHAKE := 0.2
const TRIES := 12


func _initialize() -> void:
	var line := DriftLine.load_track("osemka")
	var ground := Yard.ground(line)
	var laps: Array = []
	for n in LAPS:
		for k in TRIES:
			var rows := _lap(line, ground, float(WANT[n]), n * 100 + k)
			if not rows.is_empty():
				laps.append(rows)
				break
	if laps.size() < LAPS:
		print("record_drift_rival: only %d clean laps" % laps.size())
		quit(1)
		return
	var text := PackedStringArray()
	for rows: Array in laps:
		var out := PackedStringArray()
		for row: Array in rows:
			out.append("[%d,%d,%d,%d,%d,%d]" % row)
		text.append("[" + ",".join(out) + "]")
	var f := FileAccess.open(Tandem.DATA, FileAccess.WRITE)
	f.store_string("{\n\"_note\": \"Hrabia's laps, recorded by tools/record_drift_rival.gd; a row is x cm, z cm, yaw 0.1 deg, front wheels deg, metre dm, points.\",\n\"hz\": %d,\n\"laps\": [\n%s\n]\n}\n" % [
			60 / EVERY, ",\n".join(text)])
	f.close()
	quit(0)


func _lap(line: RefCounted, ground: Body.Ground, want: float, sd: int) -> Array:
	var d := Pilot.new()
	d.want = want
	d.late = LATE
	d.shake = SHAKE
	d.rng.seed = sd
	var b := Body.new()
	var p := Points.new()
	b.place(line.at(Tandem.CHASE_AT), line.yaw_at(Tandem.CHASE_AT))
	p.start_at(Tandem.CHASE_AT)
	var rows: Array = []
	var yaw := b.yaw
	var over := 0.0
	var i := 0
	while over < ROLL and i < 60 * 45:
		if i % EVERY == 0:
			rows.append([roundi(b.pos.x * 100.0), roundi(b.pos.y * 100.0), roundi(rad_to_deg(yaw) * 10.0), roundi(rad_to_deg(b.wheel)),
					roundi(p.s * 10.0), roundi(p.total + p.pile)])
		if p.finished:
			over += DT
			b.steer = 0.0
			b.gas = 0.4
		else:
			d.drive(b, line, ground, p.s, DT)
		var was := b.yaw
		b.step(DT, ground)
		yaw += wrapf(b.yaw - was, -PI, PI)
		if not p.finished:
			p.tick(b, line, DT)
		i += 1
	print("record_drift_rival: want %.0f, seed %d: %.1f s, %d points, %d spins, %d walls, deepest %.0f" % [want, sd, i * DT, p.total, p.spins, p.hits, p.best_angle])
	return rows if p.finished and p.spins == 0 and p.hits == 0 and p.total > 3600.0 else []
