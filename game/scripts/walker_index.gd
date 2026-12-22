extends RefCounted
## Traffic's spatial index of people. Each owner publishes its current figures at its own
## movement cadence. Buckets cover the whole predicted step so walkers can approach from outside
## the car's corridor. Traffic checks only buckets touched by the car's swept path.

enum Layer { PAVEMENT, CROWD_WALKERS, CROWD_SITES, CITY_LIFE }

const CELL := 8.0
const LOOK := 1.0
const LEVEL_GAP := 2.5

## A layer keeps its high-water storage. Each cell points into reusable linked entries, which
## hold one walker id each. A walker shares its endpoints across all the cells it touches.
class Buckets:
	var heads: Dictionary[Vector2i, int] = {}
	var starts := PackedVector3Array()
	var ends := PackedVector3Array()
	var ids := PackedInt32Array()
	var next := PackedInt32Array()
	var walkers := 0
	var entries := 0

## Whether anybody reads the index now (traffic.gd sets it each frame: a racer is out). The
## publishers skip their adds while nobody does (Mac bench #1573: people +0.09 ms a frame
## outside races); they still clear, and publish again the frame a racer comes out.
var wanted := true

## Each publisher's "publish what you have now" call (pedestrians, crowds, city life register in
## setup). Publishers skip their adds while nobody reads, so the index is stale or empty the
## frame demand starts; the first shortcut commitment can come on that same frame, before any
## publisher's own tick (review R20-G1). set_wanted() runs them all on the flip.
var _publishers: Array[Callable] = []

var _layers: Array[Buckets] = [Buckets.new(), Buckets.new(), Buckets.new(), Buckets.new()]


func add_publisher(publish_now: Callable) -> void:
	if not _publishers.has(publish_now):
		_publishers.append(publish_now)


## Traffic's once-a-frame demand. Turning on refreshes every layer before anyone reads it.
func set_wanted(on: bool) -> void:
	if on == wanted:
		return
	wanted = on
	if not on:
		return
	for publish_now in _publishers:
		if publish_now.is_valid():
			publish_now.call()


func clear(layer: Layer) -> void:
	var buckets := _layers[layer]
	buckets.heads.clear()
	buckets.walkers = 0
	buckets.entries = 0


func is_empty() -> bool:
	for buckets in _layers:
		if buckets.walkers > 0:
			return false
	return true


## Publish a foot position and velocity in m/s. The linear prediction lasts one second.
func add(layer: Layer, at: Vector3, velocity := Vector3.ZERO) -> void:
	if not at.is_finite() or not velocity.is_finite():
		return
	var to := at + velocity * LOOK
	if not to.is_finite():
		return
	var buckets := _layers[layer]
	var id := buckets.walkers
	buckets.walkers += 1
	if id == buckets.starts.size():
		buckets.starts.append(at)
		buckets.ends.append(to)
	else:
		buckets.starts[id] = at
		buckets.ends[id] = to
	var lo := _cell(minf(at.x, to.x), minf(at.z, to.z))
	var hi := _cell(maxf(at.x, to.x), maxf(at.z, to.z))
	for x in range(lo.x, hi.x + 1):
		for z in range(lo.y, hi.y + 1):
			var key := Vector2i(x, z)
			var entry := buckets.entries
			var previous: int = buckets.heads.get(key, -1)
			if entry == buckets.ids.size():
				buckets.ids.append(id)
				buckets.next.append(previous)
			else:
				buckets.ids[entry] = id
				buckets.next[entry] = previous
			buckets.heads[key] = entry
			buckets.entries += 1


## First occupied fraction along a sampled car segment, or INF. Return the near edge of
## the clearance so the driver can brake before reaching the person's position.
func first_hit(a: Vector2, b: Vector2, y0: float, y1: float, radius: float) -> float:
	var lo := _cell(minf(a.x, b.x) - radius, minf(a.y, b.y) - radius)
	var hi := _cell(maxf(a.x, b.x) + radius, maxf(a.y, b.y) + radius)
	var axis := b - a
	var lensq := axis.length_squared()
	var nearest := INF
	for buckets in _layers:
		if buckets.walkers == 0:
			continue
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				var key := Vector2i(x, z)
				var entry: int = buckets.heads.get(key, -1)
				while entry >= 0:
					var id := buckets.ids[entry]
					entry = buckets.next[entry]
					var from := buckets.starts[id]
					var to := buckets.ends[id]
					var p := Vector2(from.x, from.z)
					var q := Vector2(to.x, to.z)
					var near := Geometry2D.get_closest_points_between_segments(a, b, p, q)
					var dist_sq := near[0].distance_squared_to(near[1])
					if dist_sq > radius * radius:
						continue
					var along := (near[0] - a).dot(axis) / lensq if lensq > 0.000001 else 0.0
					var move := q - p
					var t := (near[1] - p).dot(move) / move.length_squared() if move != Vector2.ZERO else 0.0
					if absf(lerpf(y0, y1, along) - lerpf(from.y, to.y, t)) <= LEVEL_GAP:
						var near_edge := along - sqrt((radius * radius - dist_sq) / maxf(lensq, 0.000001))
						nearest = minf(nearest, maxf(near_edge, 0.0))
	return nearest


static func _cell(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / CELL), floori(z / CELL))
