## The pixel padel's sounds: a few made here once, chip style (the racket's pok, the bounce, the chime, the
## PETARDA's boom and its flame), the rest are the 3D court's own recordings (glass, fence, net, claps, "ooh").
## The tune is written by tools/pixel_padel/music.py.
extends RefCounted

const RATE := 22050
const FOLDER := "res://audio/padel3d/"
const MUSIC := "res://audio/padel_px/deska_theme.ogg"
const TAKES := {"glass": ["glass_1", "glass_2", "glass_3"], "mesh": ["fence_1", "fence_2"], "net": ["net_1", "net_2"],
	"cheer": ["clap_big_1"], "clap": ["clap_small_1", "clap_small_2"], "ooh": ["ooh_1"]}


## Every effect: name -> its takes, played in turn.
static func make() -> Dictionary:
	var out := {}
	for name: String in TAKES:
		out[name] = []
		for take: String in TAKES[name]:
			(out[name] as Array).append(load(FOLDER + take + ".wav"))
	var r := RandomNumberGenerator.new()
	r.seed = 4
	# Pok: a short knock with a click.
	out["hit"] = [_made(0.1, func(t: float) -> float:
		return (sin(TAU * 620.0 * t) * 0.7 + sin(TAU * 1240.0 * t) * 0.2) * exp(-t * 55.0) + r.randf_range(-1, 1) * exp(-t * 300.0) * 0.5)]
	out["bounce"] = [_made(0.08, func(t: float) -> float:
		return sin(TAU * (190.0 - t * 600.0) * t) * exp(-t * 45.0) * 0.8 + r.randf_range(-1, 1) * exp(-t * 200.0) * 0.2)]
	out["chime"] = [_made(0.35, func(t: float) -> float:
		return signf(sin(TAU * (880.0 if t < 0.12 else 1320.0) * t)) * 0.18 * exp(-fmod(t, 0.12) * 14.0))]
	out["snort"] = [snort(r)]
	out["tick"] = [_made(0.05, func(t: float) -> float: return signf(sin(TAU * 660.0 * t)) * 0.14 * exp(-t * 60.0))]
	# The PETARDA: a falling square with grit; its flame catching: a rising one.
	out["boom"] = [_made(0.5, func(t: float) -> float:
		return signf(sin(TAU * (150.0 * exp(-t * 5.0) + 38.0) * t)) * 0.5 * exp(-t * 7.0) + r.randf_range(-1, 1) * exp(-t * 9.0) * 0.55)]
	out["flame"] = [_made(0.4, func(t: float) -> float:
		return signf(sin(TAU * (330.0 + 220.0 * floorf(t * 12.0)) * t)) * 0.15 * exp(-t * 4.0) + r.randf_range(-1, 1) * 0.1 * sin(PI * t / 0.4))]
	return out


## The boar: two short grunts. The 3D court has the same ones.
static func snort(r: RandomNumberGenerator) -> AudioStreamWAV:
	return _made(0.42, func(t: float) -> float:
		var k := fmod(t, 0.21)
		return signf(sin(TAU * (74.0 + 30.0 * sin(k * 40.0)) * t)) * 0.34 * sin(PI * k / 0.21) + r.randf_range(-1, 1) * 0.16 * sin(PI * k / 0.21))


static func _made(seconds: float, wave: Callable) -> AudioStreamWAV:
	var data := PackedFloat32Array()
	data.resize(int(RATE * seconds))
	for i in data.size():
		data[i] = wave.call(float(i) / RATE)
	return _wav(data, RATE)


static func _wav(data: PackedFloat32Array, rate: int, loop := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size():
		bytes.encode_s16(i * 2, int(clampf(data[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size()
	return w
