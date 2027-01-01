extends RefCounted
## Models for everything that moves: the player's hatchback, traffic, taxis, vans, the city
## bus, tram cars, pedestrians, the rivals' cars, the police and city-guard cars, and the
## parked cars the map builder places. Fronts face -Z, like the player's car. Vertex UV.x
## picks how actor.gdshader colours a part: PAINT takes the instance paint, FIXED keeps the
## vertex colour, TROUSERS uses the palette; HEAD_LAMP, TAIL_LAMP, LIT_WINDOW and LIT_SIGN
## keep their colour and glow when the city's lights are on; BLINK (loop 1: the roadwork
## lamps) glows and blinks, UV.y shifting its beat (loop 2c: the police lamps take turns);
## HERO (the look loop: the player's car, car.gd) keeps its colour and lights from within at
## night by UV.y. headlight_pools() is the light the lamps throw on the road.
##
## Loop 2c (car models; the user asked for nicer cars): vehicles are no longer boxes but
## shaped pieces in a Shape: a body lofted from its side profile (a sloped bonnet, the nose,
## the rear deck), a glasshouse narrower at the roof, glass panes with pillars between them,
## six- or eight-sided wheels in dark arches with hub caps, bumpers, number plates, lamps
## and a grille, all flat-shaded. A traffic kind (one MultiMesh in traffic.gd) is one
## family mesh whose vertices carry up to four shapes of the same parts (family(): CUSTOM0
## to CUSTOM2, read by actor.gdshader), and the instance's custom alpha picks the shape: a
## hatch, a saloon, an estate and an SUV share one draw call. A part one shape doesn't
## have shrinks to a point in that shape (Shape.hide()).

const Tiers := preload("res://scripts/tiers.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Ogorek := preload("res://scripts/ogorek.gd")  # the sightseeing bus
const RoofLoads := preload("res://scripts/roof_loads.gd")  # Mirek's loads on the player's roof
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Access := preload("res://scripts/access.gd")
const LorryModel := preload("res://scripts/lorry_model.gd")

const PAINT := 0.0
const FIXED := 1.0
const TROUSERS := 2.0
const HEAD_LAMP := 3.0
const TAIL_LAMP := 4.0
const LIT_WINDOW := 5.0
const LIT_SIGN := 6.0
const BLINK := 7.0
const HERO := 8.0
## Road life (2026-11-26): a traffic car's dressing, drawn only in its mode (actor.gdshader DRESS;
## traffic.gd Driver.dress): 9 the driving school's L box, 10 a wedding car's ribbons and flowers.
const DRESS_L := 9.0
const DRESS_WEDDING := 10.0
## Chain fronts (props.gd): custom RGB colours the fascia, alpha selects the interior.
const SHOP_FASCIA := 11.0
const SHOP_GLASS := 12.0
const SHOP_DISPLAY := 13.0
## ...and its plain frame (no glow): hidden with the rest where the wall faces away from the camera.
const SHOP_FRAME := 14.0
## Family-only amber corners. UV.y identifies left/right at the nose (1/2) and tail (3/4).
## Vans use the negative IDs so their legacy hazard mode can still flash the same lenses.
const TRAFFIC_SIGNAL := 15.0
const CAR_SIGNAL_SIZE := Vector3(0.30, 0.13, 0.18)
const TAXI_SIGNAL_SIZE := Vector3(0.32, 0.14, 0.19)
const VAN_SIGNAL_SIZE := Vector3(0.35, 0.16, 0.21)
const BUS_SIGNAL_SIZE := Vector3(0.40, 0.18, 0.24)
## The front-facing lens and its extra upper face both respond to traffic lamp bits.
const ROAD_LAMP_FACE := 2.0
const ROAD_LAMP_LIP := 1.0
const HAZARD := Color("#ffa51e")
## The Polish L sign: a blue square, a white L.
const L_BLUE := Color("#1f5fbf")
## Loop 2c: added to UV.x on a family mesh's vertices (actor.gdshader then reads CUSTOM0..2).
const MORPH := 16.0

const GLASS := Color("#34404e")
const TYRE := Color("#2a2a2e")
const HEADLIGHT := Color("#fff3c4")
const TAIL := Color("#b3241f")
const TRIM := Color("#3a3b3f")
## Loop 2c: the dark of a wheel arch, the hub caps, the grille and the number plates.
const WELL := Color("#121214")
const HUB := Color("#8c8f94")
const GRILLE := Color("#26282b")
const PLATE := Color("#eceae2")
## Fixed glass used by both parked shaders (parked.gdshaderinc).
const PARKED_GLASS := Color("#5b6573")

## Loop 2c: traffic.gd's kinds (CAR, TAXI, VAN, BUS: one MultiMesh each) and the shapes each
## draws: its share of that kind's cars, the box it takes up (width, height, length: the
## lane spacing and the bodies near the player) and its paints. Red and orange belong to the
## player's car and the jobs (art bible, reserved colours), saturated blue to the police: no
## paint here is any of them. Warsaw's buses keep their red and yellow.
const TRAFFIC := [
	[
		{"name": "hatch", "share": 0.36, "size": Vector3(1.74, 1.5, 3.95),
			"paint": ["#e9e9e6", "#b8bcc0", "#6f7378", "#2f4566", "#6a7487", "#cdbb9a", "#4c6650", "#8a9470", "#5d6f8a", "#f2f2ee"]},
		{"name": "saloon", "share": 0.26, "size": Vector3(1.8, 1.45, 4.6),
			"paint": ["#2b2c2f", "#b8bcc0", "#24324a", "#6f7378", "#e9e9e6", "#4a4440", "#3d4b5c"]},
		{"name": "estate", "share": 0.22, "size": Vector3(1.8, 1.55, 4.65),
			"paint": ["#b8bcc0", "#e9e9e6", "#4c6650", "#2f4566", "#cdbb9a", "#6f7378", "#5b4f63"]},
		{"name": "suv", "share": 0.16, "size": Vector3(1.88, 1.78, 4.5),
			"paint": ["#2b2c2f", "#e9e9e6", "#6f7378", "#5d6b4e", "#24324a", "#8c8f94"]},
	],
	[
		{"name": "taxi", "share": 0.5, "size": Vector3(1.78, 1.7, 4.6),
			"paint": ["#f2f2ee", "#e9e9e6", "#d6d8da"]},
		{"name": "podwozka", "share": 0.5, "size": Vector3(1.92, 2.2, 4.75),
			"paint": ["#f2f2ee", "#1c1d20", "#6f7378", "#b8bcc0", "#e9e9e6", "#24324a"]},
		# City-life satire #1 (loud_cars.gd): never a random taxi (share 0); traffic.gd makes a
		# few of its cars loud ones in this shape. Loud paints, none of them the player's red
		# and orange or the police's blue: lime, acid yellow, violet, matte black, teal, pearl,
		# pink, mint.
		{"name": "supercar", "share": 0.0, "size": Vector3(1.98, 1.2, 4.55),
			"paint": ["#a6e22e", "#e8f03a", "#7b3fd1", "#1a1a1d", "#16a39a", "#f4f1ea", "#ff5fb4", "#7ef0c4"]},
		# Crazy drivers (traffic.gd CRAZY_*, docs/design/crazy-drivers.md): the Pasatini 1.9 TDJ,
		# never a random taxi (share 0); one at most in traffic, in Janusz paints (traffic.gd
		# PASAT_PAINT; these are the same).
		{"name": "pasatini", "share": 0.0, "size": Vector3(1.8, 1.55, 4.65),
			"paint": ["#1d1e21", "#3a3d42", "#2f3d33", "#2a3340", "#8c9096"]},
	],
	[
		{"name": "panel van", "share": 0.6, "size": Vector3(2.0, 2.45, 5.2),
			"paint": ["#f2f2ee", "#e9e9e6", "#d8d2c2", "#b8bcc0", "#2f4566", "#6a7487", "#4c6650"]},
		{"name": "box van", "share": 0.4, "size": Vector3(2.1, 2.8, 5.4),
			"paint": ["#f2f2ee", "#e9e9e6", "#d8d2c2", "#b8bcc0"]},
		# Road life stage 2 (F, 2026-11-23: "евакуатори з машинами на дорогах"): the laweta, a
		# tow truck with a flat platform, empty and with a car on it (_van(VAN_TOW), VAN_TOW_LOADED;
		# crash_scenes.gd's "Odholowanie" scene loads one). Never a random van (share 0): traffic.gd
		# makes TOW_CHANCE of its vans one with its own generator. The VAN family holds four shapes.
		{"name": "tow truck", "share": 0.0, "size": Vector3(2.24, 2.3, 6.6),
			"paint": ["#f2f2ee", "#e9e9e6", "#2b2c2f", "#d8d2c2"]},
		{"name": "tow truck loaded", "share": 0.0, "size": Vector3(2.24, 2.8, 6.6),
			"paint": ["#f2f2ee", "#e9e9e6", "#2b2c2f", "#d8d2c2"]},
	],
	[
		# Shape 0 the articulated bus (buses.gd's hub ring always takes it), shape 1 the solo bus.
		{"name": "bus", "share": 0.6, "size": Vector3(2.5, 3.2, 18.0), "paint": ["#ffffff"]},
		{"name": "solo bus", "share": 0.4, "size": Vector3(2.5, 3.2, 12.0), "paint": ["#ffffff"]},
		# Road life stage 3 (F, 2026-11-23): the fire engine (straż pożarna, bus_shape(BUS_FIRE)),
		# never a random bus (share 0): road_life.gd sends one on a call (traffic.gd add_fire_engine).
		{"name": "fire engine", "share": 0.0, "size": Vector3(2.5, 3.4, 8.4), "paint": ["#ffffff"]},
		# The long-haul lorry (F 2026-12-23), never a random bus: lorries.gd says where one spawns, and
		# its looks are fleet_looks.gd LORRY_LIVERIES.
		{"name": "lorry", "share": 0.0, "size": Vector3(2.5, 3.9, 16.5), "paint": ["#ffffff"]},
	],
	# POLICE draws police_mesh() (its own shapes, police.md section 9).
	[],
	# BIKE (F 2026-12-20, bike_riders.gd: the meshes and the crash): mopeds and motorbikes in the
	# lanes, each with its character: `top` its top speed (km/h; 0: the road's), `pace` the range of
	# its share of the road's speed, `pull` its pull away (traffic.gd accel_factor).
	[
		{"name": "skuter", "share": 0.35, "size": Vector3(0.75, 1.75, 1.85), "top": 45.0, "pace": Vector2(0.9, 1.0), "pull": 0.85,
			"paint": ["#a8d8c8", "#efe6cf", "#1d1e21", "#7a2f3a", "#f2f2ee", "#c9c25a", "#8c9096"]},
		{"name": "dostawa", "share": 0.3, "size": Vector3(0.75, 1.75, 1.95), "top": 55.0, "pace": Vector2(1.05, 1.15), "pull": 1.2,
			"paint": ["#1d1e21", "#f2f2ee", "#6f7378"]},
		{"name": "scigacz", "share": 0.2, "size": Vector3(0.8, 1.55, 2.1), "top": 0.0, "pace": Vector2(1.2, 1.35), "pull": 2.2,
			"paint": ["#a6e22e", "#f2f2ee", "#1a1a1d", "#e8f03a", "#7b3fd1", "#16a39a"]},
		{"name": "chopper", "share": 0.15, "size": Vector3(0.95, 1.7, 2.45), "top": 0.0, "pace": Vector2(0.95, 1.05), "pull": 1.3,
			"paint": ["#1a1a1d", "#efe6cf", "#2f3d33", "#5b4f63", "#c3c8ce"]},
	],
]
## Loop 2c, for loop 3g: the police car's and the city guards' paint (police.md section 9).
const POLICE_WHITE := Color("#f2f2ee")
## The patrol car's and van's silver paint (the real radiowozy are silver, not white).
const POLICE_SILVER := Color("#c3c8ce")
const GUARD_MUSTARD := Color("#e3b33a")
## The crash scenes: the ambulance's paint and its red band and lettering.
const AMBULANCE_YELLOW := Color("#f2cf1d")
const AMBULANCE_RED := Color("#d9262c")
const BEACON_BLUE := Color("#3d7bff")
const BEACON_RED := Color("#ff3b3b")
const BEACON_AMBER := Color("#ffb21e")

enum Beacon { LEGACY, BLUE, GROUP }
## Change this after the matched night clips have been reviewed.
const PRODUCTION_BEACON := Beacon.LEGACY
const BEACON_WRAP := 120.0
static var emergency_pattern := PRODUCTION_BEACON
static var emergency_lights := Vector4.ZERO
var _beacon_time := 0.0
## The light settings of the last sample; none yet, so the first paused frame samples too.
var _beacon_access := Vector2(-1.0, -1.0)

static var _material: ShaderMaterial
static var _glow_material: ShaderMaterial
static var _umbrella: ArrayMesh
static var _car_bodies: Dictionary[bool, ArrayMesh] = {}
static var _taxi_bodies: Dictionary[bool, ArrayMesh] = {}
static var _van_bodies: Dictionary[bool, ArrayMesh] = {}
static var _bus_bodies: Dictionary[bool, ArrayMesh] = {}
static var _police_bodies: Dictionary[bool, ArrayMesh] = {}


## Loop 2c: the triangles of a model before they become a mesh, flat-shaded, with each
## triangle's colour and part code. Families need the same parts in the same order in every
## shape; a part a shape doesn't have is drawn with hide() on, so its vertices land on one
## point. `xform` moves (or scales) everything added after it is set.
class Shape:
	extends RefCounted

	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	## Per triangle: 1 if its corners were swapped to face outwards, and 1 if it has an area
	## (family() takes each triangle's winding from a shape where it has one).
	var flip := PackedByteArray()
	var solid := PackedByteArray()
	var xform := Transform3D.IDENTITY
	var _hidden := false
	var _anchor := Vector3.ZERO
	## When set, the normal every triangle takes (quad_flat: one normal for a whole quad).
	var _flat := Vector3.ZERO

	## Leaves out what follows (it shrinks to `at`) until show().
	func hide(at: Vector3) -> void:
		_hidden = true
		_anchor = xform * at

	func show() -> void:
		_hidden = false

	## Hides what follows unless `keep`.
	func keep_if(keep: bool, at: Vector3) -> void:
		if keep:
			show()
		else:
			hide(at)

	## One triangle facing `out` (roughly); `f` is [colour, uv] (Models.fin()).
	func tri(a: Vector3, b: Vector3, c: Vector3, f: Array, out: Vector3) -> void:
		a = xform * a
		b = xform * b
		c = xform * c
		out = xform.basis * out
		var cr := (b - a).cross(c - a)
		var swap := cr.dot(out) > 0.0
		if swap:
			var t := b
			b = c
			c = t
			cr = -cr
		var has_area := cr.length_squared() > 1e-12
		# Godot's front faces are clockwise: (b - a) x (c - a) points away from the viewer.
		var n := -cr.normalized() if has_area else out.normalized()
		if _flat != Vector3.ZERO:
			n = _flat
		flip.append(1 if swap else 0)
		solid.append(1 if has_area else 0)
		var colour: Color = f[0]
		var part: Vector2 = f[1]
		for p: Vector3 in [a, b, c]:
			pos.append(_anchor if _hidden else p)
			nrm.append(n)
			col.append(colour)
			uv.append(part)

	## A convex quad a, b, c, d (in order round it).
	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, f: Array, out: Vector3) -> void:
		tri(a, b, c, f, out)
		tri(a, c, d, f, out)

	## A quad that shades as one face (its two triangles share the diagonals' normal), so a
	## slightly twisted pane or panel does not split into two tones like a cut gem.
	func quad_flat(a: Vector3, b: Vector3, c: Vector3, d: Vector3, f: Array, out: Vector3) -> void:
		var n := (c - a).cross(d - b)
		if n.length_squared() < 1e-12:
			quad(a, b, c, d, f, out)
			return
		n = (xform.basis * n).normalized()
		if n.dot(xform.basis * out) < 0.0:
			n = -n
		_flat = n
		tri(a, b, c, f, out)
		tri(a, c, d, f, out)
		_flat = Vector3.ZERO

	## Smooth a set of adjoining faces while keeping hard creases and material edges.
	func smooth_from(first: int) -> void:
		var at_vertex := {}
		for i in range(first, pos.size()):
			var p := pos[i]
			if not at_vertex.has(p):
				at_vertex[p] = []
			at_vertex[p].append(i)
		var original := nrm.slice(first)
		for i in range(first, pos.size()):
			var normal := original[i - first]
			var sum := Vector3.ZERO
			for j: int in at_vertex[pos[i]]:
				var adjacent := original[j - first]
				if col[i] == col[j] and normal.dot(adjacent) > 0.7:
					sum += adjacent
			nrm[i] = sum.normalized()

	## A box with outward faces; the bottom only if asked (nobody sees it).
	func box(centre: Vector3, size: Vector3, f: Array, bottom := false) -> void:
		var h := size * 0.5
		for axis in 3:
			for sgn: float in [-1.0, 1.0]:
				if axis == 1 and sgn < 0.0 and not bottom:
					continue
				var n := Vector3.ZERO
				n[axis] = sgn
				var u := Vector3.ZERO
				u[(axis + 1) % 3] = h[(axis + 1) % 3]
				var v := Vector3.ZERO
				v[(axis + 2) % 3] = h[(axis + 2) % 3]
				var c := centre + n * h[axis]
				quad(c - u - v, c + u - v, c + u + v, c - u + v, f, n)

	## Mount the purchased wing in the body mesh. Narrow cars keep its end plates inside the mirrors.
	func gt_wing(wz: float, foot: float, trim: Array, stripes: Array, span := 1.9) -> void:
		var wy := foot + 0.28
		for sgn: float in [-1.0, 1.0]:
			box(Vector3(sgn * 0.5, (foot + wy) * 0.5, wz), Vector3(0.07, wy - foot, 0.14), trim)
			box(Vector3(sgn * span * 0.5, wy + 0.06, wz), Vector3(0.04, 0.24, 0.5), trim)
		box(Vector3(0.0, wy + 0.03, wz), Vector3(span, 0.06, 0.46), stripes)

	## A flat rectangle across x = `x` (a side), from y0 to y1 and z0 to z1, facing sgn.
	func side_rect(x: float, sgn: float, y0: float, y1: float, z0: float, z1: float, f: Array) -> void:
		quad(Vector3(x, y0, z0), Vector3(x, y0, z1), Vector3(x, y1, z1), Vector3(x, y1, z0), f, Vector3(sgn, 0, 0))

	## A shell lofted along the length: `profile` is the side view as (z, y) points going
	## round a convex outline, `half` the half-width at each point. `edges[i]` colours the
	## face from point i to i + 1 (null: none, as under the car), `side` both side faces
	## (empty: none).
	func loft(profile: PackedVector2Array, half: PackedFloat32Array, edges: Array, side: Array) -> void:
		var n := profile.size()
		var mid := Vector2.ZERO
		for q in profile:
			mid += q
		mid /= n
		for i in n:
			if edges[i] == null:
				continue
			var j := (i + 1) % n
			var a := profile[i]
			var b := profile[j]
			var e := (a + b) * 0.5 - mid
			quad(Vector3(-half[i], a.y, a.x), Vector3(half[i], a.y, a.x), Vector3(half[j], b.y, b.x),
					Vector3(-half[j], b.y, b.x), edges[i], Vector3(0.0, e.y, e.x))
		if side.is_empty():
			return
		for sgn: float in [-1.0, 1.0]:
			for k in range(1, n - 1):
				tri(Vector3(half[0] * sgn, profile[0].y, profile[0].x),
						Vector3(half[k] * sgn, profile[k].y, profile[k].x),
						Vector3(half[k + 1] * sgn, profile[k + 1].y, profile[k + 1].x), side, Vector3(sgn, 0, 0))

	## The face of a loft from point i to i + 1 as [c0, c1, c2, c3, out]: u runs across
	## (c0 -> c1, left to right), v along the profile (c0 -> c3).
	func edge_face(profile: PackedVector2Array, half: PackedFloat32Array, i: int) -> Array:
		var j := (i + 1) % profile.size()
		var a := profile[i]
		var b := profile[j]
		var mid := Vector2.ZERO
		for q in profile:
			mid += q
		mid /= profile.size()
		var e := (a + b) * 0.5 - mid
		return [Vector3(-half[i], a.y, a.x), Vector3(half[i], a.y, a.x), Vector3(half[j], b.y, b.x),
				Vector3(-half[j], b.y, b.x), Vector3(0.0, e.y, e.x)]

	## A four-point loft's side (sgn) as [c0, c1, c2, c3, out]: u runs along the bottom
	## (point 0 -> 3) and the top (1 -> 2), v from the bottom up.
	func side_face(profile: PackedVector2Array, half: PackedFloat32Array, sgn: float) -> Array:
		var p := func(k: int) -> Vector3: return Vector3(half[k] * sgn, profile[k].y, profile[k].x)
		return [p.call(0), p.call(3), p.call(2), p.call(1), Vector3(sgn, 0, 0)]

	## A pane laid on `face` (edge_face / side_face) over u0..u1, v0..v1, `lift` off it.
	func pane(face: Array, u0: float, u1: float, v0: float, v1: float, f: Array, lift := 0.012, lamp_lip := 0.0) -> void:
		pane_quad(face, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), f, lift, lamp_lip)

	## Like pane(), with independent corners in face coordinates for tapered glass and lamps.
	func pane_quad(face: Array, a: Vector2, b: Vector2, c: Vector2, d: Vector2, f: Array, lift := 0.012, lamp_lip := 0.0) -> void:
		var normal := face_normal(face)
		var offset := normal * lift
		var p := face_point(face, a) + offset
		var q := face_point(face, b) + offset
		var r := face_point(face, c) + offset
		var t := face_point(face, d) + offset
		quad(p, q, r, t, f, face[4])
		if lamp_lip > 0.0:
			var reach := Vector3(0.0, -0.024, signf(normal.z) * lamp_lip)
			var left := p if p.y > t.y else t
			var right := q if q.y > r.y else r
			quad(left, right, right + reach, left + reach, [f[0], Vector2(f[1].x, ROAD_LAMP_LIP)], Vector3.UP)

	static func face_point(face: Array, at: Vector2, lift := 0.0) -> Vector3:
		var bottom: Vector3 = face[0].lerp(face[1], at.x)
		var top: Vector3 = face[3].lerp(face[2], at.x)
		var point := bottom.lerp(top, at.y)
		return point if lift == 0.0 else point + face_normal(face) * lift

	static func face_normal(face: Array) -> Vector3:
		var c0: Vector3 = face[0]
		var c1: Vector3 = face[1]
		var c2: Vector3 = face[2]
		var c3: Vector3 = face[3]
		var out: Vector3 = face[4]
		var n := (c1 - c0).cross(c3 - c0)
		if n.length_squared() < 1e-10:
			n = (c2 - c3).cross(c3 - c0)
		n = n.normalized() if n.length_squared() > 1e-10 else out.normalized()
		return -n if n.dot(out) < 0.0 else n

	## A wheel turning about x, its outer face towards sgn: a `sides`-gon tyre with a flat
	## bottom on the ground and a hub cap. No inner face (nobody sees it).
	func wheel(centre: Vector3, r: float, width: float, sides: int, sgn: float, tyre: Array, hub: Array,
			slots := 0, open_bottom := false, hub_scale := 0.55, hub_lift := 0.012) -> void:
		var xo := centre.x + sgn * width * 0.5
		var xi := centre.x - sgn * width * 0.5
		var ring: Array[Vector2] = []
		for k in sides:
			var a := deg_to_rad(270.0 - 180.0 / sides + 360.0 * k / sides)
			ring.append(Vector2(cos(a), sin(a)) * r)
		var at := func(x: float, k: int, scale: float) -> Vector3:
			var q: Vector2 = ring[k % sides] * scale
			return Vector3(x, centre.y + q.y, centre.z + q.x)
		for k in range(1, sides - 1):
			tri(at.call(xo, 0, 1.0), at.call(xo, k, 1.0), at.call(xo, k + 1, 1.0), tyre, Vector3(sgn, 0, 0))
		for k in range(sides, slots):
			tri(centre, centre, centre, tyre, Vector3(sgn, 0, 0))
		# Segment zero lies flat on the road. Preserve all elevated tread on lean cars.
		for k in range(1 if open_bottom else 0, sides):
			var q: Vector2 = (ring[k] + ring[(k + 1) % sides]) * 0.5
			quad(at.call(xi, k, 1.0), at.call(xo, k, 1.0), at.call(xo, k + 1, 1.0), at.call(xi, k + 1, 1.0), tyre,
					Vector3(0, q.y, q.x))
		for k in range(sides, slots):
			quad(centre, centre, centre, centre, tyre, Vector3(sgn, 0, 0))
		var xh := xo + sgn * hub_lift
		for k in range(1, sides - 1):
			tri(at.call(xh, 0, hub_scale), at.call(xh, k, hub_scale), at.call(xh, k + 1, hub_scale), hub, Vector3(sgn, 0, 0))
		for k in range(sides, slots):
			tri(centre, centre, centre, hub, Vector3(sgn, 0, 0))

	## The dark arch over a wheel on a side (x, facing sgn): the part of a circle round
	## (zc, yc) above the sill line, in `steps` pieces.
	func arch(x: float, sgn: float, zc: float, yc: float, r: float, sill: float, f: Array, steps := 4) -> void:
		var a0 := asin(clampf((sill - yc) / r, -1.0, 1.0))
		var pts: Array[Vector3] = []
		for k in steps + 1:
			var a := lerpf(a0, PI - a0, float(k) / steps)
			pts.append(Vector3(x, yc + sin(a) * r, zc + cos(a) * r))
		for k in range(1, steps):
			tri(pts[0], pts[k], pts[k + 1], f, Vector3(sgn, 0, 0))

	## The triangles so far as a plain mesh (no shapes).
	func mesh(omit_degenerate := false) -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in pos.size():
			if omit_degenerate and solid[i / 3] == 0:
				continue
			st.set_color(col[i])
			st.set_normal(nrm[i])
			st.set_uv(uv[i])
			st.add_vertex(pos[i])
		st.index()
		return st.commit()


## A colour and part for a Shape's faces: [colour, Vector2(part, UV.y)].
static func fin(colour: Color, part := FIXED, y := 0.0) -> Array:
	return [colour, Vector2(part, y)]


## The one material every model uses (cheap to batch, one shader to compile).
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://shaders/actor.gdshader")
		FleetLooks.dress_material(_material)
	return _material


static func set_emergency_pattern(pattern: int) -> void:
	emergency_pattern = pattern as Beacon
	material().set_shader_parameter("blue_bar", pattern != Beacon.LEGACY)


## The game's beacon clock, with the production light pattern set (a DEV --bar-test changes it later).
static func production_clock() -> RefCounted:
	set_emergency_pattern(PRODUCTION_BEACON)
	return new()


## One clock per game. Lenses and road halos use the same sample for the frame.
func advance_beacon(dt: float) -> void:
	_beacon_time = fposmod(_beacon_time + dt, BEACON_WRAP)
	_beacon_access = Access.lights_pushed
	set_emergency_sample(emergency_sample(_beacon_time, emergency_pattern, Access.calm))


## While paused, resample at the same phase if the light settings change.
func refresh_beacon_access() -> bool:
	if _beacon_access == Access.lights_pushed:
		return false
	advance_beacon(0.0)
	return true


## A change that crosses the detail threshold (Settings or Auto's live steps) asks the car and the
## traffic pools for their other bodies; each swaps when it next stands still (car.gd
## `detail_pending`, traffic.gd `body_upgrade_pending`), so a rebuild never lands mid-drive
## (audit 18 Dec, PR #1687, ADR-0042). A drop to lean swaps at once.
static func _set_road_detail(rich: bool, traffic = null, car = null) -> void:
	var changed := rich != rich_road
	rich_road = rich
	if changed and traffic != null:
		traffic.request_body_detail(rich)
	if changed and car != null and has_rich_body(str(PLAYER_BODIES.get(car.model, ""))):
		car.detail_pending = true


## Left and right roof gains, guard gain, and auxiliary strength relative to each side.
## All periods fit exactly into the 120 s clock. The guard always keeps its amber beat.
static func emergency_sample(t: float, pattern: int, calm: bool) -> Vector4:
	if calm:
		return Vector4(0.5, 0.5, 0.5, 0.65)
	# Sample hard edges consistently when accumulated frame deltas land on the boundary.
	var guard := float(fposmod(t * 1.5 + 1e-9, 1.0) >= 0.5)
	match pattern:
		Beacon.BLUE:
			# Centre each 40 ms crossfade on the handoff, keeping the total gain at one.
			var from_left_peak := absf(fposmod(t + 0.125, 0.5) - 0.25)
			var right := smoothstep(0.125 - 0.02, 0.125 + 0.02, from_left_peak)
			return Vector4(1.0 - right, right, guard, 0.50)
		Beacon.GROUP:
			var phase := fposmod(t * 1.25, 1.0) * 0.8
			var side_time := phase if phase < 0.4 else phase - 0.4
			var emphasis := smoothstep(0.14, 0.18, side_time) * (1.0 - smoothstep(0.32, 0.40, side_time))
			var roof := lerpf(1.0, 0.88, emphasis)
			return Vector4(roof * _beacon_envelope(phase, 0.32, 0.06),
					roof * _beacon_envelope(phase - 0.4, 0.32, 0.06), guard,
					lerpf(0.22, 0.65, emphasis))
	var left := float(fposmod(t * 2.5 + 1e-9, 1.0) >= 0.5)
	return Vector4(left, 1.0 - left, guard, 0.50)


static func _beacon_envelope(t: float, duration: float, edge: float) -> float:
	return smoothstep(0.0, edge, t) * (1.0 - smoothstep(duration - edge, duration, t))


static func set_emergency_sample(sample: Vector4) -> void:
	emergency_lights = sample
	RenderingServer.global_shader_parameter_set("emergency_lights", sample)


## An axis-aligned box with outward faces. `leg` marks pedestrian legs (+1 / -1).
static func box(st: SurfaceTool, centre: Vector3, size: Vector3, colour: Color, part := FIXED, leg := 0.0) -> void:
	var h := size * 0.5
	st.set_color(colour)
	st.set_uv(Vector2(part, leg))
	for axis in 3:
		for sgn in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = sgn
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = h[(axis + 1) % 3]
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = h[(axis + 2) % 3]
			box_face(st, centre + n * h[axis], u, v, n)


## A box's side: the rectangle of half axes `u` and `v` round `c`, seen from where `n` points. The
## colour and UV are what the tool holds: tens of thousands of boxes are poured at a launch, so
## they are set once a box and not once a corner (2026-12-22).
static func box_face(st: SurfaceTool, c: Vector3, u: Vector3, v: Vector3, n: Vector3) -> void:
	var q0 := c - u - v
	var q1 := c + u - v
	var q2 := c + u + v
	var q3 := c - u + v
	st.set_normal(n)
	# Godot's front faces are clockwise: (b - a) x (c - a) points away from the viewer.
	if (q1 - q0).cross(q2 - q0).dot(n) > 0.0:
		var t := q1
		q1 = q3
		q3 = t
	st.add_vertex(q0)
	st.add_vertex(q1)
	st.add_vertex(q2)
	st.add_vertex(q0)
	st.add_vertex(q2)
	st.add_vertex(q3)


## The triangles of one surface's arrays (indexed or not).
static func arrays_triangles(arrays: Array) -> int:
	if arrays.size() < Mesh.ARRAY_MAX or arrays[Mesh.ARRAY_VERTEX] == null:
		return 0
	if arrays[Mesh.ARRAY_INDEX] != null:
		return (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3


## Appends a prop's arrays (`SurfaceTool.commit_to_arrays` of this kit's boxes: positions, normals,
## colours, the part id in UV, no index) to `st`, moved by `xf`. Use it in place of
## `SurfaceTool.append_from`, which reads the mesh back from the graphics chip on every call and
## stops the renderer for it: 20,000 of them were 69 s on the A56 (Circle Back, 2026-12-18).
static func append_arrays(st: SurfaceTool, arrays: Array, xf: Transform3D) -> void:
	var at: PackedVector3Array = xf * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	var n: PackedVector3Array = Transform3D(xf.basis, Vector3.ZERO) * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i in at.size():
		st.set_color(c[i])
		st.set_normal(n[i])
		st.set_uv(uv[i])
		st.add_vertex(at[i])


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## The additive material for light on the road (glow.gdshader), shared by every
## vehicle; shown only at night (the game hides the nodes by day).
static func glow_material() -> ShaderMaterial:
	if _glow_material == null:
		_glow_material = ShaderMaterial.new()
		_glow_material.shader = load("res://shaders/glow.gdshader")
		_glow_material.render_priority = 1
	return _glow_material


## Headlight light on the road ahead of a vehicle whose front is `half_length`
## ahead of its origin (fronts face -Z): one soft fan the width of the car that
## widens and fades over `reach` metres, brightest a few metres ahead and dark at
## its edges; and a faint red glow behind. A grid of vertices carries the falloff
## in their colour's alpha (`peak` sets the strength). With `player_lamps`, the fan has
## two near lobes that merge into one beam and the tail streaks start under the rear lamps.
## With `twin` (traffic), the same two lobes and two tail streaks from the rear corners
## (F, 2026-12-10: other cars had a round red blob, ours two streaks).
## Without `lobes` it is one fan that swells slowly, for a lens behind the car.
## The shader lifts the mesh over the road layers.
static func headlight_pools(half_length: float, spread := 0.6, reach := 13.0, tail := true,
		peak := 0.42, player_lamps: Mesh = null, twin := false, lobes := true,
		tail_starts: Array[Vector3] = []) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if player_lamps != null or twin:
		st.set_uv(Vector2.ZERO)
	var warm := Color(1.0, 0.84, 0.58)
	var y := 0.15
	var rings := 7
	var cols := 8
	var grid := []
	for i in rings + 1:
		var t := float(i) / rings
		var distance := t * reach
		var row := []
		var half_w := spread + 0.35 + distance * 0.3
		var along := smoothstep(0.0, 0.18 if lobes else 0.5, t) * pow(1.0 - t, 1.6 if lobes else 1.1)
		var near := 1.0 - smoothstep(3.0, 6.5, distance) if lobes and (player_lamps != null or twin) else 0.0
		for j in cols + 1:
			var u := float(j) / cols * 2.0 - 1.0
			var p := Vector3(u * half_w, y, -half_length - 0.2 - distance)
			var across := 1.0 - u * u
			across *= across
			if near > 0.0:
				var from_lamp := absf(absf(p.x) - 0.72)
				var lobe := 1.28 * (1.0 - smoothstep(0.0, 0.68, from_lamp))
				across = lerpf(across, lobe, near)
			row.append([p, peak * along * across])
		grid.append(row)
	for i in rings:
		for j in cols:
			var a: Array = grid[i][j]
			var b: Array = grid[i][j + 1]
			var c: Array = grid[i + 1][j + 1]
			var d: Array = grid[i + 1][j]
			for v in [a, b, c, a, c, d]:
				_glow_vertex(st, v[0], Color(warm, v[1]))
	if tail and player_lamps != null:
		_tail_streaks(st, player_lamps, y, tail_starts)
	elif tail and twin:
		# Rear lamps sit about 0.15 m inside the body's side; a bus is wider.
		var lamp_x := 1.05 if spread > 0.7 else 0.68
		_streak_pair(st, [Vector3(-lamp_x, y, half_length), Vector3(lamp_x, y, half_length)])
	elif tail:
		var red := Color(1.0, 0.08, 0.05)
		var centre := Vector3(0.0, y, half_length + 0.9)
		var n := 12
		for k in n:
			var a0 := TAU * k / n
			var a1 := TAU * (k + 1) / n
			_glow_vertex(st, centre, Color(red, 0.16))
			_glow_vertex(st, centre + Vector3(cos(a0) * 1.6, 0.0, sin(a0) * 1.3), Color(red, 0.0))
			_glow_vertex(st, centre + Vector3(cos(a1) * 1.6, 0.0, sin(a1) * 1.3), Color(red, 0.0))
	return st.commit()


## Fit the anchors once from the lamp mesh. The player's wet marks reuse the same anchors.
static func _tail_streaks(st: SurfaceTool, lamps: Mesh, y: float, starts: Array[Vector3]) -> void:
	starts.clear()
	if lamps.get_surface_count() == 0:
		return
	var vertices: PackedVector3Array = lamps.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for side: float in [-1.0, 1.0]:
		var inner := INF
		var outer := 0.0
		var rear := -INF
		for p: Vector3 in vertices:
			outer = maxf(outer, p.x * side)
		for p: Vector3 in vertices:
			var x := p.x * side
			# The third brake lamp in the middle of the glass isn't one of the pair.
			if x > outer * 0.5:
				inner = minf(inner, x)
				rear = maxf(rear, p.z)
		if inner == INF:
			continue
		starts.append(Vector3(side * (inner + outer) * 0.5, y, rear))
	_streak_pair(st, starts)


## One red streak behind each lamp position in `starts`, full brake length; UV.y is the
## fraction along it, so glow.gdshader shortens it from the lamp while cruising.
static func _streak_pair(st: SurfaceTool, starts: Array) -> void:
	const BRAKE_LENGTH := 1.6
	var red := Color(1.0, 0.08, 0.05)
	for start: Vector3 in starts:
		var shoulder := start + Vector3(0.0, 0.0, BRAKE_LENGTH / 3.0)
		var tip := start + Vector3(0.0, 0.0, BRAKE_LENGTH)
		var wide := Vector3.RIGHT * 0.28
		var narrow := Vector3.RIGHT * 0.15
		var points: Array[Vector3] = [
			start - wide, start, start + wide,
			shoulder - narrow, shoulder, shoulder + narrow, tip,
		]
		var alpha: Array[float] = [0.0, 0.34, 0.0, 0.0, 0.12, 0.0, 0.0]
		for k: int in [0, 1, 4, 0, 4, 3, 1, 2, 5, 1, 5, 4, 3, 4, 6, 4, 5, 6]:
			var p := points[k]
			st.set_uv(Vector2(0.0, (p.z - start.z) / BRAKE_LENGTH))
			_glow_vertex(st, p, Color(red, alpha[k]))


static func _glow_vertex(st: SurfaceTool, p: Vector3, c: Color) -> void:
	st.set_color(c)
	st.set_normal(Vector3.UP)
	st.add_vertex(p)


# --- loop 2c: the vehicles -------------------------------------------------------------

## Loop 2c: one mesh holding up to four shapes with the same parts (the first is the mesh's
## own; the others go in CUSTOM0..2 as position and packed normal, see actor.gdshader). A
## shape's triangles keep the winding of the first shape in which they have an area.
static func family(shapes: Array, part_offset := MORPH) -> ArrayMesh:
	var st := family_tool(shapes, part_offset)
	return st.commit() if st != null else (shapes[0] as Shape).mesh()


## family()'s triangles before they reach the renderer (figure_detail.gd builds them on a worker);
## null when the shapes differ.
static func family_tool(shapes: Array, part_offset := MORPH) -> SurfaceTool:
	var base: Shape = shapes[0]
	var count := base.pos.size()
	var chans: Array[Shape] = []
	for k in 3:
		chans.append(shapes[k + 1] if k + 1 < shapes.size() else base)
	for s: Shape in shapes:
		if s.pos.size() != count:
			push_error("models: a family's shapes differ (%d vs %d vertices)" % [s.pos.size(), count])
			return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ch in 3:
		st.set_custom_format(ch, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for t in count / 3:
		var canon := -1
		for s: Shape in shapes:
			if s.solid[t] == 1:
				if canon < 0:
					canon = s.flip[t]
				elif s.flip[t] != canon:
					push_warning("models: triangle %d faces the other way in one shape" % t)
		if canon < 0:
			canon = base.flip[t]
		for k in 3:
			for ch in 3:
				var s := chans[ch]
				var o := t * 3 + (k if s.flip[t] == canon or k == 0 else 3 - k)
				st.set_custom(ch, Color(s.pos[o].x, s.pos[o].y, s.pos[o].z, _pack_normal(s.nrm[o])))
			var o0 := t * 3 + (k if base.flip[t] == canon or k == 0 else 3 - k)
			st.set_color(base.col[o0])
			st.set_normal(base.nrm[o0])
			st.set_uv(Vector2(base.uv[o0].x + part_offset, base.uv[o0].y))
			st.add_vertex(base.pos[o0])
	st.index()
	return st


## A unit normal as one float: octahedral, 12 bits a coordinate (exact in a 32-bit float);
## actor.gdshader unpacks it.
static func _pack_normal(n: Vector3) -> float:
	var s := absf(n.x) + absf(n.y) + absf(n.z)
	if s < 1e-6:
		n = Vector3.UP
		s = 1.0
	var e := Vector2(n.x, n.y) / s
	if n.z < 0.0:
		e = Vector2((1.0 - absf(e.y)) * (1.0 if e.x >= 0.0 else -1.0), (1.0 - absf(e.x)) * (1.0 if e.y >= 0.0 else -1.0))
	var u := roundi((e.x * 0.5 + 0.5) * 4095.0)
	var v := roundi((e.y * 0.5 + 0.5) * 4095.0)
	return float(u * 4096 + v)


## The measurements of one body (metres; the front at -L/2): its length L and half-width W,
## the sill, the bumper tops front and back, the bonnet's front edge (nose, nose_in from
## the front), the windscreen's foot (cowl_z, cowl_y), the rear window's foot (belt_z,
## belt_y), the end of the rear deck (tail_y, tail_in), the roof (roof_y from roof_z0 to
## roof_z1), the glasshouse's half-width at its foot and at the roof (gw0, gw1), the wheels
## (r, axle_f, axle_r) and where the B pillar stands (bp, 0..1 along the side windows).
static func spec(name: String) -> Dictionary:
	var p := {"L": 4.0, "W": 0.87, "sill": 0.3, "bump_f": 0.54, "bump_r": 0.52, "nose": 0.8, "nose_in": 0.14,
			"cowl_z": -0.8, "cowl_y": 0.95, "belt_z": 1.7, "belt_y": 0.98, "tail_y": 0.96, "tail_in": 0.06,
			"roof_y": 1.48, "roof_z0": -0.15, "roof_z1": 1.5, "gw0": 0.83, "gw1": 0.7, "r": 0.3,
			"axle_f": -1.3, "axle_r": 1.25, "bp": 0.5, "rear_pane": true, "rails": false,
			"ws_v": Vector2(0.07, 0.93), "rw_v": Vector2(0.1, 0.92), "sp_v": Vector2(0.1, 0.9), "sides": 6}
	match name:
		"hatch":
			p.merge({"L": 3.95, "W": 0.86, "axle_f": -1.28, "axle_r": 1.24}, true)
		"saloon":
			p.merge({"L": 4.6, "W": 0.89, "bump_f": 0.52, "bump_r": 0.56, "nose": 0.78, "nose_in": 0.16,
					"cowl_z": -0.95, "cowl_y": 0.96, "belt_z": 1.18, "belt_y": 1.0, "tail_y": 1.0, "tail_in": 0.1,
					"roof_y": 1.43, "roof_z0": -0.22, "roof_z1": 0.68, "gw0": 0.85, "gw1": 0.7, "r": 0.31,
					"axle_f": -1.42, "axle_r": 1.38, "bp": 0.52}, true)
		"estate":
			p.merge({"L": 4.65, "W": 0.89, "bump_f": 0.52, "bump_r": 0.52, "nose": 0.78, "nose_in": 0.16,
					"cowl_z": -0.95, "cowl_y": 0.96, "belt_z": 2.2, "belt_y": 0.99, "tail_y": 0.97, "tail_in": 0.06,
					"roof_y": 1.47, "roof_z0": -0.22, "roof_z1": 2.02, "gw0": 0.85, "gw1": 0.72, "r": 0.31,
					"axle_f": -1.42, "axle_r": 1.4, "bp": 0.4, "rails": true}, true)
		"suv":
			p.merge({"L": 4.5, "W": 0.93, "sill": 0.46, "bump_f": 0.74, "bump_r": 0.74, "nose": 1.02, "nose_in": 0.14,
					"cowl_z": -0.9, "cowl_y": 1.13, "belt_z": 1.95, "belt_y": 1.16, "tail_y": 1.13, "tail_in": 0.06,
					"roof_y": 1.74, "roof_z0": -0.12, "roof_z1": 1.8, "gw0": 0.88, "gw1": 0.77, "r": 0.37,
					"axle_f": -1.4, "axle_r": 1.36, "bp": 0.46, "rails": true}, true)
		"panel van":
			p.merge({"L": 5.2, "W": 0.99, "sill": 0.4, "bump_f": 0.62, "bump_r": 0.56, "nose": 0.98, "nose_in": 0.16,
					"cowl_z": -1.8, "cowl_y": 1.12, "belt_z": 2.6, "belt_y": 1.12, "tail_y": 1.12, "tail_in": 0.0,
					"roof_y": 2.42, "roof_z0": -0.95, "roof_z1": 2.6, "gw0": 0.97, "gw1": 0.92, "r": 0.34,
					"axle_f": -1.72, "axle_r": 1.72, "bp": 0.17, "rear_pane": false,
					"ws_v": Vector2(0.05, 0.62), "rw_v": Vector2(0.55, 0.85), "sp_v": Vector2(0.3, 0.62)}, true)
		"box van":
			p.merge({"L": 5.4, "W": 0.99, "sill": 0.42, "bump_f": 0.64, "bump_r": 0.58, "nose": 0.98, "nose_in": 0.16,
					"cowl_z": -1.85, "cowl_y": 1.12, "belt_z": -0.42, "belt_y": 1.12, "tail_y": 1.0, "tail_in": 0.0,
					"roof_y": 2.08, "roof_z0": -1.22, "roof_z1": -0.55, "gw0": 0.97, "gw1": 0.9, "r": 0.34,
					"axle_f": -1.8, "axle_r": 1.75, "bp": 0.85, "rear_pane": false,
					"ws_v": Vector2(0.06, 0.9), "rw_v": Vector2(0.3, 0.8), "sp_v": Vector2(0.18, 0.88)}, true)
		"tow truck":
			# Road life stage 2: the box van's cab moved to the front of a 6.6 m chassis.
			p.merge({"L": 6.6, "W": 0.99, "sill": 0.42, "bump_f": 0.64, "bump_r": 0.5, "nose": 0.98, "nose_in": 0.16,
					"cowl_z": -2.45, "cowl_y": 1.12, "belt_z": -1.02, "belt_y": 1.1, "tail_y": 1.06, "tail_in": 0.0,
					"roof_y": 2.08, "roof_z0": -1.82, "roof_z1": -1.15, "gw0": 0.97, "gw1": 0.9, "r": 0.34,
					"axle_f": -2.4, "axle_r": 1.95, "bp": 0.85, "rear_pane": false,
					"ws_v": Vector2(0.06, 0.9), "rw_v": Vector2(0.3, 0.8), "sp_v": Vector2(0.18, 0.88)}, true)
		"player":
			# The player's hatch: shorter overhangs, a lower roof with more rake, wider.
			p.merge({"L": 4.0, "W": 0.9, "sill": 0.28, "bump_f": 0.5, "bump_r": 0.5, "nose": 0.79, "nose_in": 0.18,
					"cowl_z": -0.74, "cowl_y": 0.96, "belt_z": 1.66, "belt_y": 1.0, "tail_y": 0.98, "tail_in": 0.1,
					"roof_y": 1.44, "roof_z0": -0.06, "roof_z1": 1.42, "gw0": 0.85, "gw1": 0.69, "r": 0.32,
					"axle_f": -1.3, "axle_r": 1.3, "bp": 0.5, "sides": 8}, true)
		"player_tt":
			# G13: the shop's "Ołdi TT" (a parody of a certain Bavarian-Ingolstadt coupe): the
			# player's footprint (the collision box is shared) but a lower, wider, rounder
			# coupe, a short glasshouse, bigger wheels.
			p.merge({"L": 4.1, "W": 0.94, "sill": 0.22, "bump_f": 0.44, "bump_r": 0.46, "nose": 0.7, "nose_in": 0.26,
					"cowl_z": -0.5, "cowl_y": 0.88, "belt_z": 1.55, "belt_y": 0.92, "tail_y": 0.9, "tail_in": 0.18,
					"roof_y": 1.26, "roof_z0": 0.12, "roof_z1": 0.72, "gw0": 0.86, "gw1": 0.6, "r": 0.34,
					"axle_f": -1.28, "axle_r": 1.26, "bp": 0.55, "sides": 8}, true)
		# C1a/C1b (F 2026-11-27): the shop's meme cars, parodies with no badges, each within the
		# collision box's footprint (car.gd 1.8 x 4.0 m, bodies up to 4.45 long as the TT's 4.1).
		"player_bolonez":
			# FSŁ Bolonez Karo: a long flat bonnet, an upright windscreen, a squared roof and a long
			# fastback hatch down to a cut-off tail; tall and boxy.
			p.merge({"L": 4.34, "W": 0.87, "sill": 0.31, "bump_f": 0.58, "bump_r": 0.58, "nose": 0.84, "nose_in": 0.08,
					"cowl_z": -0.55, "cowl_y": 1.0, "belt_z": 1.98, "belt_y": 1.05, "tail_y": 1.04, "tail_in": 0.03,
					"roof_y": 1.5, "roof_z0": -0.05, "roof_z1": 1.12, "gw0": 0.82, "gw1": 0.7, "r": 0.3,
					"axle_f": -1.3, "axle_r": 1.34, "bp": 0.44, "sides": 8, "ws_v": Vector2(0.08, 0.92),
					"rw_v": Vector2(0.08, 0.9)}, true)
		"player_paszat":
			# Paszat B5 TDI: a lowered estate, a long roof to an upright tailgate, roof rails.
			p.merge({"L": 4.45, "W": 0.88, "sill": 0.24, "bump_f": 0.5, "bump_r": 0.52, "nose": 0.76, "nose_in": 0.18,
					"cowl_z": -0.92, "cowl_y": 0.94, "belt_z": 2.02, "belt_y": 0.98, "tail_y": 0.96, "tail_in": 0.05,
					"roof_y": 1.39, "roof_z0": -0.22, "roof_z1": 1.86, "gw0": 0.84, "gw1": 0.71, "r": 0.3,
					"axle_f": -1.4, "axle_r": 1.36, "bp": 0.4, "rails": true, "sides": 8}, true)
		"player_bawarka":
			# Bawarka Darka: a squat Bavarian-style two-door race coupe, low on big wheels, a long
			# bonnet, a short boot; the flares, splitter, skirts and the GT wing in player_meshes.
			p.merge({"L": 4.45, "W": 0.94, "sill": 0.17, "bump_f": 0.42, "bump_r": 0.48, "nose": 0.68, "nose_in": 0.22,
					"cowl_z": -0.55, "cowl_y": 0.9, "belt_z": 1.42, "belt_y": 0.96, "tail_y": 0.96, "tail_in": 0.14,
					"roof_y": 1.3, "roof_z0": 0.0, "roof_z1": 0.84, "gw0": 0.84, "gw1": 0.66, "r": 0.36,
					"axle_f": -1.38, "axle_r": 1.34, "bp": 0.58, "sides": 8}, true)
		"coupe":
			p.merge({"L": 4.4, "W": 0.92, "sill": 0.22, "bump_f": 0.44, "bump_r": 0.46, "nose": 0.66, "nose_in": 0.2,
					"cowl_z": -0.5, "cowl_y": 0.86, "belt_z": 1.75, "belt_y": 0.9, "tail_y": 0.9, "tail_in": 0.12,
					"roof_y": 1.22, "roof_z0": 0.15, "roof_z1": 0.85, "gw0": 0.84, "gw1": 0.66, "r": 0.31,
					"axle_f": -1.4, "axle_r": 1.42, "bp": 0.55, "rear_pane": true}, true)
		"supercar":
			# City-life satire #1 (loud_cars.gd): the loud supercar, no marque: low, wide, a long
			# nose, the cabin pushed back, a short glasshouse, big wheels (six-sided like the
			# rest of its family: the taxis' MultiMesh).
			p.merge({"L": 4.55, "W": 0.98, "sill": 0.16, "bump_f": 0.36, "bump_r": 0.42, "nose": 0.6, "nose_in": 0.28,
					"cowl_z": -0.35, "cowl_y": 0.78, "belt_z": 1.3, "belt_y": 0.84, "tail_y": 0.86, "tail_in": 0.1,
					"roof_y": 1.12, "roof_z0": 0.15, "roof_z1": 0.72, "gw0": 0.86, "gw1": 0.6, "r": 0.34,
					"axle_f": -1.42, "axle_r": 1.4, "bp": 0.62}, true)
		"liftback":
			# The city taxi (2026-11-19, F: "toyota prius"): Warsaw's taxis are mostly hybrid
			# liftbacks, no marque: a low wedge nose, a long raked windscreen, the roof's peak
			# forward, one long sloping rear pane down to a high, cut-off tail.
			p.merge({"L": 4.6, "W": 0.88, "sill": 0.3, "bump_f": 0.5, "bump_r": 0.6, "nose": 0.74, "nose_in": 0.18,
					"cowl_z": -1.02, "cowl_y": 0.92, "belt_z": 2.1, "belt_y": 1.03, "tail_y": 1.03, "tail_in": 0.04,
					"roof_y": 1.46, "roof_z0": -0.38, "roof_z1": 0.42, "gw0": 0.84, "gw1": 0.68, "r": 0.31,
					"axle_f": -1.4, "axle_r": 1.36, "bp": 0.5}, true)
		"crossover":
			# Łuber's car (2026-11-19, F: "tesla y"): an electric crossover, no marque: a smooth
			# rounded nose with no grille height, a tall body, a fastback roof falling in one curve
			# to a short tail.
			p.merge({"L": 4.75, "W": 0.95, "sill": 0.4, "bump_f": 0.62, "bump_r": 0.68, "nose": 0.9, "nose_in": 0.22,
					"cowl_z": -1.0, "cowl_y": 1.06, "belt_z": 2.12, "belt_y": 1.1, "tail_y": 1.1, "tail_in": 0.08,
					"roof_y": 1.64, "roof_z0": -0.2, "roof_z1": 0.72, "gw0": 0.9, "gw1": 0.72, "r": 0.37,
					"axle_f": -1.45, "axle_r": 1.45, "bp": 0.48}, true)
		"city car":
			p.merge({"L": 3.4, "W": 0.8, "sill": 0.3, "bump_f": 0.52, "bump_r": 0.52, "nose": 0.82, "nose_in": 0.14,
					"cowl_z": -0.85, "cowl_y": 0.98, "belt_z": 1.48, "belt_y": 1.0, "tail_y": 0.98, "tail_in": 0.04,
					"roof_y": 1.54, "roof_z0": -0.32, "roof_z1": 1.34, "gw0": 0.77, "gw1": 0.66, "r": 0.28,
					"axle_f": -1.08, "axle_r": 1.06, "bp": 0.48}, true)
	return p


## One body from spec(): the lofted lower body, the glasshouse, its panes, bumpers, plates,
## grille, lamps (`lamps` false: the player's car has its own), wheels in arches and roof
## rails. `paint` colours the body, `roof` the roof, `glass` the panes.
static func _vehicle(s: Shape, p: Dictionary, paint: Array, roof: Array = [], glass: Array = [],
		lamps := true, wheel_slots := 0, roof_rails := true, powered_lamps := true, traffic_lamps := false) -> void:
	if roof.is_empty():
		roof = paint
	if glass.is_empty():
		glass = fin(GLASS)
	var trim := fin(TRIM)
	var L: float = p["L"]
	var W: float = p["W"]
	var pilot: bool = p.get("road_pilot", false)
	var sill: float = p["sill"]
	var hl := -L * 0.5
	var lower := _lower(p)
	var lw := _body_widths(lower, p)
	var lower_edges := [paint, paint, paint, paint, paint, paint, paint, null]
	var integrated_bumpers: bool = p.get("integrated_bumpers", false)
	if integrated_bumpers:
		lower_edges[0] = trim
		lower_edges[6] = trim
	if wheel_slots > 0:
		s.loft(lower, lw, lower_edges, [])
		_road_lower_sides(s, lower, lw, paint, pilot)
	else:
		s.loft(lower, lw, lower_edges, paint)
	var gw0: float = p["gw0"]
	var gw1: float = p["gw1"]
	var roof_y: float = p["roof_y"]
	var house := PackedVector2Array([Vector2(p["cowl_z"], p["cowl_y"]), Vector2(p["roof_z0"], roof_y),
			Vector2(p["roof_z1"], roof_y), Vector2(p["belt_z"], p["belt_y"])])
	var hw := PackedFloat32Array([gw0, gw1, gw1, gw0])
	s.loft(house, hw, [paint, roof, paint, null], paint)
	# Glass: the windscreen and the rear window inside their frames, two side windows a side
	# with the B pillar between them (a van shows only the cab's).
	var ws: Vector2 = p["ws_v"]
	var rw: Vector2 = p["rw_v"]
	var sp: Vector2 = p["sp_v"]
	var bp: float = p["bp"]
	s.pane(s.edge_face(house, hw, 0), 0.06, 0.94, ws.x, ws.y, glass)
	s.pane(s.edge_face(house, hw, 2), 0.08, 0.92, 1.0 - rw.y, 1.0 - rw.x, glass)
	var mid_house := Vector3(0.0, (p["cowl_y"] + roof_y) * 0.5, (p["roof_z0"] + p["roof_z1"]) * 0.5)
	for sgn: float in [-1.0, 1.0]:
		var side := s.side_face(house, hw, sgn)
		s.pane(side, 0.05, bp - 0.035, sp.x, sp.y, glass)
		s.keep_if(p["rear_pane"], mid_house)
		if pilot:
			var rear: Vector2 = p["rear_side"]
			s.pane_quad(side, Vector2(bp + 0.035, sp.x), Vector2(rear.x, sp.x),
					Vector2(rear.y, sp.y), Vector2(bp + 0.035, sp.y), glass)
		else:
			s.pane(side, bp + 0.035, 0.95, sp.x, sp.y, glass)
		s.show()
	# Bumpers, plates, the grille.
	if integrated_bumpers:
		_bumper_plates(s, lower, lw, false)
	else:
		var bump_h := 0.22
		for e: float in [-1.0, 1.0]:
			var bump_width := (lw[1] if e < 0.0 else lw[6]) * 2.0 + (0.0 if pilot else 0.04)
			s.box(Vector3(0.0, sill + bump_h * 0.5 - 0.05, -e * (hl + 0.1)), Vector3(bump_width, bump_h, 0.34), trim)
			var z := -e * (hl - 0.07 - 0.004)
			s.quad(Vector3(-0.26, sill - 0.01, z), Vector3(0.26, sill - 0.01, z), Vector3(0.26, sill + 0.1, z),
					Vector3(-0.26, sill + 0.1, z), fin(PLATE), Vector3(0, 0, e))
	var nose := s.edge_face(lower, lw, 1)
	var smooth_nose: bool = p.get("smooth_nose", false)
	if smooth_nose:
		s.hide(Vector3(0.0, sill, hl))
	s.pane(nose, 0.32, 0.68, 0.26 if pilot else 0.15, 0.68 if pilot else 0.75, fin(GRILLE))
	if smooth_nose:
		s.show()
	if lamps:
		var back := s.edge_face(lower, lw, 5)
		var head_finish := fin(HEADLIGHT, HEAD_LAMP if powered_lamps else FIXED, ROAD_LAMP_FACE if traffic_lamps else 0.0)
		var tail_finish := fin(TAIL, TAIL_LAMP if powered_lamps else FIXED, ROAD_LAMP_FACE if traffic_lamps else 0.0)
		var lip := 0.14 if traffic_lamps else 0.0
		if pilot:
			# The outer tip rises towards the swept corner, with a darker slot between lamps.
			_lamp_pair(s, nose, Vector2(0.045, 0.32), Vector2(0.27, 0.40),
					Vector2(0.31, 0.68), Vector2(0.055, 0.91), head_finish, 0.012, lip)
			var inner := 0.23 if p.has("quarter_glass") else 0.34
			var low := 0.13 if p.has("quarter_glass") else 0.30
			_lamp_pair(s, back, Vector2(0.045, 0.06), Vector2(inner, 0.13),
					Vector2(inner - 0.025, low + 0.22), Vector2(0.065, 0.55), tail_finish, 0.012, lip)
		else:
			s.pane(nose, 0.05, 0.27, 0.3, 0.9, head_finish, 0.012, lip)
			s.pane(nose, 0.73, 0.95, 0.3, 0.9, head_finish, 0.012, lip)
			var thin: bool = p.get("thin_tails", false)
			s.pane(back, 0.04, 0.34 if thin else 0.25, 0.35 if thin else 0.08, 0.50 if thin else 0.7, tail_finish, 0.012, lip)
			s.pane(back, 0.66 if thin else 0.75, 0.96, 0.35 if thin else 0.08, 0.50 if thin else 0.7, tail_finish, 0.012, lip)
	# Wheels in their arches.
	var r: float = p["r"]
	var sides: int = p["sides"]
	var wc := r * cos(PI / sides)
	var tyre_w := 0.24
	for z: float in [p["axle_f"], p["axle_r"]]:
		for sgn: float in [-1.0, 1.0]:
			s.arch(sgn * (W + 0.006), sgn, z, wc, r + 0.07, sill, fin(WELL))
			s.wheel(Vector3(sgn * (W + 0.02 - tyre_w * 0.5), wc, z), r, tyre_w, sides, sgn,
					fin(TYRE), fin(HUB), wheel_slots, false, p.get("hub_scale", 0.55))
	if not roof_rails:
		return
	# Roof rails (estates and SUVs).
	s.keep_if(p["rails"], mid_house)
	var rail_len: float = p["roof_z1"] - p["roof_z0"] - 0.3
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * (gw1 - 0.1), roof_y + 0.035, (p["roof_z0"] + p["roof_z1"]) * 0.5 + 0.05),
				Vector3(0.06, 0.07, rail_len), trim)
	s.show()


## Split the lower sides at nose and tail shoulders. The door and both arches sit on
## the full-width middle section, while each end tapers in its own plane.
static func _road_lower_sides(s: Shape, lower: PackedVector2Array, lw: PackedFloat32Array,
		paint: Array, pilot: bool, bumper: Array = []) -> void:
	for sgn: float in [-1.0, 1.0]:
		var side := PackedVector3Array()
		for i in lower.size():
			side.append(Vector3(sgn * lw[i], lower[i].y, lower[i].x))
		var out := Vector3(sgn, 0.0, 0.0)
		if not pilot:
			for i in range(1, side.size() - 1):
				s.tri(side[0], side[i], side[i + 1], paint, out)
			# Reserve the two section triangles while keeping the stock side outline.
			s.quad(side[0], side[0], side[0], side[0], paint, out)
			continue
		var front_sill := Vector3(side[2].x, side[0].y, side[2].z)
		var rear_sill := Vector3(side[5].x, side[7].y, side[5].z)
		var corner := paint if bumper.is_empty() else bumper
		s.tri(side[0], side[1], side[2], corner, out)
		s.tri(side[0], side[2], front_sill, paint, out)
		for i in range(2, 5):
			s.tri(front_sill, side[i], side[i + 1], paint, out)
		s.tri(front_sill, side[5], rear_sill, paint, out)
		s.tri(rear_sill, side[5], side[6], paint, out)
		s.tri(rear_sill, side[6], side[7], corner, out)


static func _lamp_pair(s: Shape, face: Array, a: Vector2, b: Vector2, c: Vector2, d: Vector2,
		finish: Array, lift := 0.012, lamp_lip := 0.0) -> void:
	s.pane_quad(face, a, b, c, d, finish, lift, lamp_lip)
	var flip := Vector2(-1.0, 1.0)
	s.pane_quad(face, b * flip + Vector2.RIGHT, a * flip + Vector2.RIGHT,
			d * flip + Vector2.RIGHT, c * flip + Vector2.RIGHT, finish, lift, lamp_lip)


static func _bumper_plates(s: Shape, lower: PackedVector2Array, widths: PackedFloat32Array, strips: bool) -> void:
	for edge: int in [0, 6]:
		var face := s.edge_face(lower, widths, edge)
		var base := lower[0].y + 0.035
		var v0 := inverse_lerp(lower[edge].y, lower[edge + 1].y, base)
		var v1 := inverse_lerp(lower[edge].y, lower[edge + 1].y, base + 0.10)
		var width0 := 2.0 * lerpf(widths[edge], widths[edge + 1], v0)
		var width1 := 2.0 * lerpf(widths[edge], widths[edge + 1], v1)
		var left := Vector2(0.5 - 0.26 / width0, v0)
		var right := Vector2(0.5 + 0.26 / width0, v0)
		var top_right := Vector2(0.5 + 0.26 / width1, v1)
		var top_left := Vector2(0.5 - 0.26 / width1, v1)
		s.pane_quad(face, left, right, top_right, top_left, fin(PLATE), 0.006)
		if strips:
			var start := left if edge == 6 else right
			var top := top_left if edge == 6 else top_right
			var across := 0.075 if edge == 6 else -0.075
			s.pane_quad(face, start, start + Vector2(across / width0, 0.0),
					top + Vector2(across / width1, 0.0), top, fin(L_BLUE), 0.008)


## Moving POLICE uses the stock shell builder. The additional parts collapse on
## siblings, and all four bodies share the same wheel slots at each detail.
static func _road_vehicle(s: Shape, p: Dictionary, rich: bool, roof_rails := true) -> void:
	var pilot: bool = p.get("road_pilot", false)
	if rich:
		p["sides"] = 8
	_traffic_vehicle(s, p, fin(Color.WHITE, PAINT), CAR_SIGNAL_SIZE, false, false, 8 if rich else 6, roof_rails)
	var W: float = p["W"]
	var sill: float = p["sill"]
	var anchor := Vector3(0.0, sill, 0.0)
	s.keep_if(pilot, anchor)
	for e: float in [-1.0, 1.0]:
		var x := -0.26 * e
		var z: float = e * (p["L"] * 0.5 + 0.076)
		s.quad(Vector3(x, sill - 0.01, z), Vector3(x + 0.075 * e, sill - 0.01, z),
				Vector3(x + 0.075 * e, sill + 0.1, z), Vector3(x, sill + 0.1, z),
				fin(L_BLUE), Vector3(0.0, 0.0, e))
	if rich:
		var lower := _lower(p)
		var lw := _body_widths(lower, p)
		# A cool upper DRL, about 8 cm high at the outboard end, set off the warm headlamp.
		_lamp_pair(s, s.edge_face(lower, lw, 1), Vector2(0.035, 0.60), Vector2(0.29, 0.43),
				Vector2(0.315, 0.70), Vector2(0.05, 0.98), fin(Color("#e0edff"), HEAD_LAMP), 0.017)
		var tail_inner := 0.225 if p.has("quarter_glass") else 0.34
		_lamp_pair(s, s.edge_face(lower, lw, 5), Vector2(0.06, 0.62), Vector2(tail_inner, 0.61),
				Vector2(tail_inner - 0.035, 0.80), Vector2(0.085, 0.86), fin(Color("#e34c42"), TAIL_LAMP))
		var r: float = p["r"]
		for z: float in [p["axle_f"], p["axle_r"]]:
			for sgn: float in [-1.0, 1.0]:
				s.arch(sgn * (W + 0.004), sgn, z, r * cos(PI / 8.0), r + 0.105, sill, fin(Color("#262a30")))
		for sgn: float in [-1.0, 1.0]:
			var foot := Vector3(sgn * (W - 0.09), p["cowl_y"] + 0.015, p["cowl_z"] + 0.08)
			var tip := foot + Vector3(sgn * 0.22, 0.055, 0.075)
			var rear := foot + Vector3(sgn * 0.03, 0.055, 0.18)
			var crown := foot + Vector3(sgn * 0.11, 0.13, 0.09)
			s.tri(foot, tip, crown, fin(Color("#30343b")), Vector3.FORWARD)
			s.tri(tip, rear, crown, fin(Color("#30343b")), Vector3.BACK)
			s.tri(rear, foot, crown, fin(Color("#30343b")), Vector3.UP)
		s.keep_if(pilot and not p.has("quarter_glass"), anchor)
		s.pane(s.edge_face(lower, lw, 5), 0.35, 0.65, 0.015, 0.17, fin(Color("#aeb4bf"), PAINT))
	s.show()


## Keep the existing lenses and give traffic an upper face for the orthographic camera.
static func _rect_lamp_pair(s: Shape, face: Array, u: Vector2, v: Vector2, head: bool, traffic_lamps: bool, lift := 0.012) -> void:
	var lens := fin(HEADLIGHT if head else TAIL, HEAD_LAMP if head else TAIL_LAMP, ROAD_LAMP_FACE if traffic_lamps else 0.0)
	var lip := 0.14 if traffic_lamps else 0.0
	s.pane(face, u.x, u.y, v.x, v.y, lens, lift, lip)
	s.pane(face, 1.0 - u.y, 1.0 - u.x, v.x, v.y, lens, lift, lip)


## Four amber lenses, each with an end face, an outboard face and a raked top with a brighter
## centre. The van's negative IDs preserve its existing mode-2 hazard beat.
static func _indicator_pair(s: Shape, half_width: float, y: float, z: float, size: Vector3,
		front: bool, van := false) -> void:
	var end := -1.0 if front else 1.0
	for side: float in [-1.0, 1.0]:
		var id := (1.0 if side < 0.0 else 2.0) + (0.0 if front else 2.0)
		if van:
			id = -id
		var rim := fin(HAZARD.darkened(0.22), TRAFFIC_SIGNAL, id)
		var a := Vector3(side * half_width, y, z)
		var b := a - Vector3(side * size.x, 0.0, 0.0)
		var back := Vector3(0.0, size.y * 0.28, -end * size.z)
		var down := Vector3.DOWN * size.y
		s.quad(a, b, b + down, a + down, rim, Vector3(0.0, 0.0, end))
		s.quad(a, a + down, a + back + down, a + back, rim, Vector3(side, 0.0, 0.0))
		if van:
			s.quad(a + down, b + down, b + back + down, a + back + down, rim, Vector3.DOWN)
		var centre := (a + b + back) * 0.5
		var corners := [a, a + back, b + back, b]
		for i in 4:
			s.tri(centre, corners[i], corners[(i + 1) % 4], rim, Vector3.UP)
			s.col[s.col.size() - 3] = HAZARD  # tri() keeps its first vertex when it flips winding


## Mount a signal to the outside edge of its own raked lamp face.
static func _face_indicators(s: Shape, face: Array, size: Vector3, front: bool, van: bool) -> void:
	var top: Vector3 = face[2] if face[2].y > face[1].y else face[1]
	var bottom: Vector3 = face[1] if face[2].y > face[1].y else face[2]
	var edge := top.lerp(bottom, minf(1.0, size.y / (top.y - bottom.y)))
	var end := -1.0 if front else 1.0
	_indicator_pair(s, maxf(top.x, edge.x) + 0.021, top.y + 0.02, edge.z + end * 0.024, size, front, van)


static func _traffic_vehicle(s: Shape, p: Dictionary, paint: Array, size: Vector3,
		van := false, tow := false, wheel_slots := 0, roof_rails := true) -> void:
	_vehicle(s, p, paint, [], [], true, wheel_slots, roof_rails, true, true)
	var lower := _lower(p)
	var lw := _body_widths(lower, p)
	_face_indicators(s, s.edge_face(lower, lw, 1), size, true, van)
	if tow:
		_indicator_pair(s, 1.142, TOW_LOAD_AT.y + 0.09, p["L"] * 0.5 + 0.15, size, false, van)
	else:
		_face_indicators(s, s.edge_face(lower, lw, 5), size, false, van)


## Loop 2c: traffic.gd's mesh for a kind (0 cars, 1 taxis, 2 vans, 3 the bus): a family of the
## shapes in TRAFFIC[kind], in that order.
static func traffic_mesh(kind: int, rich: bool = rich_road) -> ArrayMesh:
	var mesh := _traffic_mesh(kind, rich)
	return blocky(mesh, 4, BLOCK_VAN) if kind == 2 else blocky(mesh)


static var _blocky: Dictionary[ArrayMesh, ArrayMesh] = {}
const BLOCK_CAR := Vector3(0.36, 0.34, 0.40)
const BLOCK_VAN := Vector3(0.5, 0.5, 0.5)
const BLOCK_PLAYER := Vector3(0.3, 0.3, 0.32)


## A vehicle as the Blocks level (tiers.gd) draws it, made once a mesh; the mesh itself on every other level.
## `shapes`: how many of a family's outlines matter there (block_city.gd vehicle()).
static func blocky(mesh: ArrayMesh, shapes := 1, cell := BLOCK_CAR) -> ArrayMesh:
	if not Tiers.blocks:
		return mesh
	if not _blocky.has(mesh):
		# loaded here: block_city.gd preloads this script
		_blocky[mesh] = load("res://scripts/block_city.gd").vehicle(mesh, cell, shapes)
	return _blocky[mesh]


static func _traffic_mesh(kind: int, rich: bool) -> ArrayMesh:
	match kind:
		0:
			if _car_bodies.has(rich):
				return _car_bodies[rich]
			var mesh := family(_road_cars(rich))
			_car_bodies[rich] = mesh
			return mesh
		1:
			if not _taxi_bodies.has(rich):
				var shapes: Array = []
				for shape in TRAFFIC[1].size():
					shapes.append(_taxi(shape, false, rich))
				_taxi_bodies[rich] = family(shapes)
			return _taxi_bodies[rich]
		2:
			if not _van_bodies.has(rich):
				_van_bodies[rich] = family([_van(VAN_PANEL, rich), _van(VAN_BOX, rich),
						_van(VAN_TOW, rich), _van(VAN_TOW_LOADED, rich)])
			return _van_bodies[rich]
	return bus_mesh(rich)


static func _road_cars(rich: bool) -> Array:
	var shapes: Array = []
	for chassis in TRAFFIC[0].size():
		var s := Shape.new()
		var p := spec(TRAFFIC[0][chassis]["name"])
		if chassis == 1:
			p.merge({"road_pilot": true, "nose": 0.74, "nose_in": 0.41,
					"cowl_z": -0.99, "cowl_y": 0.95, "belt_z": 1.27, "belt_y": 0.95,
					"tail_y": 0.95, "tail_in": 0.17, "roof_y": 1.39,
					"roof_z0": -0.19, "roof_z1": 0.61, "gw1": 0.65,
					"rw_v": Vector2(0.17, 0.90), "sp_v": Vector2(0.15, 0.89),
					"rear_side": Vector2(0.87, 0.74)}, true)
		elif chassis == 3:
			p["gw1"] = 0.71
		_road_car(s, p, chassis, rich)
		shapes.append(s)
	return shapes


## Front foot, roof start/end and height, rear foot, front/rear roof half-width, pillar.
const ROAD_CABINS := [
	[[-1.36, -0.77, 1.27, 1.53, 1.53, 0.76, 0.77, 0.43],
		[-1.02, -0.26, 0.99, 1.49, 1.78, 0.68, 0.48, 0.57]],
	[[-1.05, -0.27, 0.89, 1.43, 2.11, 0.65, 0.58, 0.49],
		[-0.66, -0.23, 1.04, 1.45, 1.19, 0.76, 0.76, 0.55]],
	[[-1.15, -0.61, 2.08, 1.55, 2.22, 0.79, 0.80, 0.42],
		[-1.06, -0.43, 0.42, 1.53, 0.50, 0.73, 0.73, 0.53]],
	[[-1.01, -0.26, 0.58, 1.61, 2.10, 0.72, 0.54, 0.57],
		[-1.34, -0.89, 1.99, 1.77, 2.13, 0.83, 0.83, 0.34]],
]


static func _car_finish(colour: Color, part: float, group: int, role := 0) -> Array:
	return fin(colour, part, -float(16 + group * 4 + role))


static func _road_car(s: Shape, p: Dictionary, chassis: int, rich: bool) -> void:
	var paint := _car_finish(Color.WHITE, PAINT, 0)
	var trim := _car_finish(TRIM, FIXED, 0, 2)
	var lower := _lower(p)
	var deck_y := lower[3].y
	# The three cabins land on a common deck. Keep A's original front and rear feet.
	lower[3].x = minf(lower[3].x, minf(ROAD_CABINS[chassis][0][0], ROAD_CABINS[chassis][1][0]))
	lower[4].x = maxf(lower[4].x, maxf(ROAD_CABINS[chassis][0][4], ROAD_CABINS[chassis][1][4]))
	lower[4].y = deck_y
	lower[5].y = deck_y
	lower[7].x = lower[6].x - 0.025
	var lw := _body_widths(lower, p)
	if chassis != 1:
		lw[0] -= 0.13
		lw[1] -= 0.15
		lw[6] -= 0.09
		lw[7] -= 0.08
	s.loft(lower, lw, [trim, paint, paint, paint, paint, paint, trim, null], [])
	_road_lower_sides(s, lower, lw, paint, true, trim)
	_bumper_plates(s, lower, lw, rich)
	var nose := s.edge_face(lower, lw, 1)
	var tail := s.edge_face(lower, lw, 5)
	s.pane(nose, 0.32, 0.68, 0.24, 0.71, fin(GRILLE))
	_lamp_pair(s, nose, Vector2(0.045, 0.32), Vector2(0.27, 0.40),
			Vector2(0.31, 0.68), Vector2(0.055, 0.91), fin(HEADLIGHT, HEAD_LAMP, ROAD_LAMP_FACE), 0.012, 0.14)
	_lamp_pair(s, tail, Vector2(0.045, 0.13), Vector2(0.34, 0.25),
			Vector2(0.315, 0.65), Vector2(0.065, 0.57), fin(TAIL, TAIL_LAMP, ROAD_LAMP_FACE), 0.012, 0.14)
	_face_indicators(s, nose, CAR_SIGNAL_SIZE, true, false)
	_face_indicators(s, tail, CAR_SIGNAL_SIZE, false, false)
	if rich:
		_lamp_pair(s, nose, Vector2(0.035, 0.60), Vector2(0.29, 0.43),
				Vector2(0.315, 0.70), Vector2(0.05, 0.98), fin(Color("#e0edff"), HEAD_LAMP), 0.017)
		_lamp_pair(s, tail, Vector2(0.06, 0.63), Vector2(0.34, 0.64),
				Vector2(0.305, 0.83), Vector2(0.085, 0.90), fin(Color("#e34c42"), TAIL_LAMP))
		s.keep_if(chassis == 1, Vector3(0.0, deck_y, lower[5].x))
		s.pane(tail, 0.35, 0.65, 0.015, 0.17, _car_finish(Color("#aeb4bf"), PAINT, 1))
		s.show()
	var sides := 8 if rich else 6
	var r: float = p["r"]
	var W: float = p["W"]
	var wc := r * cos(PI / sides)
	var hub := _car_finish(HUB, FIXED, 0, 3)
	for z: float in [p["axle_f"], p["axle_r"]]:
		for side: float in [-1.0, 1.0]:
			if rich:
				s.arch(side * (W + 0.004), side, z, wc, r + 0.105, p["sill"], trim)
			s.arch(side * (W + 0.006), side, z, wc, r + 0.07, p["sill"], fin(WELL), 4 if rich else 3)
			s.wheel(Vector3(side * (W - 0.10), wc, z), r, 0.24, sides, side, fin(TYRE), hub, 0, not rich)
	_road_cabin(s, p, [p["cowl_z"], p["roof_z0"], p["roof_z1"], p["roof_y"], p["belt_z"],
			p["gw1"], p["gw1"], p["bp"]], 1, true)
	for cabin in 2:
		var broad_rear := cabin == 0 and chassis in [1, 3] or cabin == 1 and chassis == 0
		_road_cabin(s, p, ROAD_CABINS[chassis][cabin], cabin + 2, rich, broad_rear)
	var roof_y: float = p["roof_y"]
	var deck := Vector3(0.0, deck_y, 0.0)
	s.keep_if(p["rails"], deck)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (p["gw1"] - 0.12)
		var rails := _car_finish(TRIM, FIXED, 1, 2)
		var front: float = p["roof_z0"] + 0.18
		var rear: float = p["roof_z1"] - 0.12
		s.quad(Vector3(x - side * 0.075, roof_y, front), Vector3(x + side * 0.075, roof_y + 0.065, front),
				Vector3(x + side * 0.075, roof_y + 0.065, rear), Vector3(x - side * 0.075, roof_y, rear), rails, Vector3.UP)
	s.keep_if(chassis == 2, deck)
	s.quad(Vector3(-0.67, deck_y + 0.012, 0.5), Vector3(0.67, deck_y + 0.012, 0.5),
			Vector3(0.63, deck_y + 0.012, 2.12), Vector3(-0.63, deck_y + 0.012, 2.12),
			_car_finish(Color("#51545a"), FIXED, 3), Vector3.UP)
	s.show()
	if rich:
		for side: float in [-1.0, 1.0]:
			var foot := Vector3(side * (W - 0.09), deck_y + 0.015, p["cowl_z"] + 0.08)
			var tip := foot + Vector3(side * 0.22, 0.055, 0.075)
			var rear := foot + Vector3(side * 0.03, 0.055, 0.18)
			var crown := foot + Vector3(side * 0.11, 0.13, 0.09)
			var mirror := _car_finish(Color("#30343b"), FIXED, 1, 2)
			s.tri(foot, tip, crown, mirror, Vector3.FORWARD)
			s.tri(tip, rear, crown, mirror, Vector3.BACK)
			s.tri(rear, foot, crown, mirror, Vector3.UP)
	_dress(s, p, lower[2], lower[3])


static func _road_cabin(s: Shape, p: Dictionary, profile: Array, group: int, framed: bool, broad_rear := false) -> void:
	var y: float = p["cowl_y"]
	var house := PackedVector2Array([Vector2(profile[0], y), Vector2(profile[1], profile[3]),
			Vector2(profile[2], profile[3]), Vector2(profile[4], y)])
	var hw := PackedFloat32Array([p["gw0"], profile[5], profile[6], p["gw0"]])
	var paint := _car_finish(Color.WHITE, PAINT, group)
	var roof := _car_finish(Color.WHITE, PAINT, group, 1)
	var glass := _car_finish(GLASS, FIXED, group)
	var shell := paint if framed else glass
	s.loft(house, hw, [shell, roof, shell, null], shell)
	var pillar: float = profile[7]
	if framed:
		var ws: Vector2 = p["ws_v"] if group == 1 else Vector2(0.1, 0.91)
		var rw: Vector2 = p["rw_v"] if group == 1 else Vector2(0.1, 0.88)
		var rear_margin := 0.035 if broad_rear else 0.08
		if broad_rear:
			rw.x = 0.025
		s.pane(s.edge_face(house, hw, 0), 0.06, 0.94, ws.x, ws.y, glass)
		s.pane(s.edge_face(house, hw, 2), rear_margin, 1.0 - rear_margin, 1.0 - rw.y, 1.0 - rw.x, glass)
	for side: float in [-1.0, 1.0]:
		var face := s.side_face(house, hw, side)
		if framed:
			var sp: Vector2 = p["sp_v"] if group == 1 else Vector2(0.11, 0.91)
			var rear: Vector2 = p.get("rear_side", Vector2(0.92, 0.92)) if group == 1 else Vector2(0.93, 0.89)
			s.pane(face, 0.06, pillar - 0.035, sp.x, sp.y, glass)
			s.pane_quad(face, Vector2(pillar + 0.035, sp.x), Vector2(rear.x, sp.x),
					Vector2(rear.y, sp.y), Vector2(pillar + 0.035, sp.y), glass)
		else:
			s.pane(face, pillar - 0.035, pillar + 0.035, 0.0, 1.0, paint)


## Road life (2026-11-26): a traffic car's two dressings, in every CAR shape (the family's parts
## match), shown by actor.gdshader only in their mode: the Elka's roof box (a blue box, a white L
## on its front and back) and a wedding car's white ribbons from the mirrors to the bonnet's nose,
## a bouquet on the nose and a bow on each mirror.
static func _dress(s: Shape, p: Dictionary, bonnet: Vector2, deck: Vector2) -> void:
	var L: float = p["L"]
	var W: float = p["W"]
	var roof_y: float = p["roof_y"]
	var rz := (float(p["roof_z0"]) + float(p["roof_z1"])) * 0.5
	var blue := fin(L_BLUE, DRESS_L)
	var white := fin(Color("#f4f4f0"), DRESS_L)
	s.box(Vector3(0.0, roof_y + 0.16, rz), Vector3(0.62, 0.32, 0.42), blue)
	for e: float in [-1.0, 1.0]:
		var z := rz + e * 0.215
		# Looking at that face, the viewer's right is +x * e: the stem on the left, the foot to the right.
		var out := Vector3(0.0, 0.0, e)
		s.quad(Vector3(-e * 0.095, roof_y + 0.13, z), Vector3(-e * 0.025, roof_y + 0.13, z),
				Vector3(-e * 0.025, roof_y + 0.3, z), Vector3(-e * 0.095, roof_y + 0.3, z), white, out)
		s.quad(Vector3(-e * 0.095, roof_y + 0.06, z), Vector3(e * 0.115, roof_y + 0.06, z),
				Vector3(e * 0.115, roof_y + 0.13, z), Vector3(-e * 0.095, roof_y + 0.13, z), white, out)
	var rib := fin(Color("#f8f8f4"), DRESS_WEDDING)
	var pilot: bool = p.get("road_pilot", false)
	var nose_z := bonnet.x + 0.17 if pilot else -L * 0.5 + 0.32
	var cowl_z: float = p["cowl_z"]
	var cowl_y: float = p["cowl_y"] + 0.03
	var bonnet_y := func(z: float) -> float:
		return lerpf(bonnet.y, deck.y, clampf(inverse_lerp(bonnet.x, deck.x, z), 0.0, 1.0)) + 0.018
	var nose_y: float = bonnet_y.call(nose_z)
	for sgn: float in [-1.0, 1.0]:
		var bow := Vector3(sgn * (W + 0.035), cowl_y + 0.045, cowl_z + 0.11)
		var a := Vector3(sgn * (W - 0.02), cowl_y, maxf(cowl_z + 0.05, deck.x + 0.11))
		var b := Vector3(sgn * 0.05, nose_y, nose_z)
		var side := Vector3(0.0, 0.0, 0.09)
		var corners := PackedVector3Array([a - side, a + side, b + side, b - side])
		for i in corners.size():
			corners[i].y = bonnet_y.call(corners[i].z)
		var split0 := corners[0].lerp(corners[3], inverse_lerp(corners[0].z, corners[3].z, deck.x))
		var split1 := corners[1].lerp(corners[2], inverse_lerp(corners[1].z, corners[2].z, deck.x))
		split0.y = deck.y + 0.018
		split1.y = split0.y
		s.quad(corners[0], corners[1], split1, split0, rib, Vector3.UP)
		s.quad(split0, split1, corners[2], corners[3], rib, Vector3.UP)
		var bow_white := fin(Color("#f0eee8"), DRESS_WEDDING)
		var span := Vector3(0.09, 0.0, 0.0)
		var rise := Vector3(0.0, 0.08, 0.03)
		s.tri(bow, bow - span - rise, bow - span + rise, bow_white, Vector3.FORWARD)
		s.tri(bow, bow + span + rise, bow + span - rise, bow_white, Vector3.FORWARD)
	s.box(Vector3(0.0, nose_y + 0.07, nose_z), Vector3(0.38, 0.16, 0.28), fin(Color("#ffffff"), DRESS_WEDDING))
	for x: float in [-0.09, 0.09]:
		var c := Vector3(x, nose_y + 0.16, nose_z + x * 0.33)
		var u := Vector3(0.08, 0.0, 0.0)
		var v := Vector3(0.0, 0.0, 0.075)
		var pink := fin(Color("#f29bb8"), DRESS_WEDDING)
		s.quad(c - u - v, c + u - v, c + u + v, c - u + v, pink, Vector3.UP)


## The city taxi (an invented livery: a white hybrid liftback with a yellow band of dark squares along
## the doors and a lit yellow roof sign) or Łuber, the app taxi (parodies.md 3.1: an electric crossover
## in its own paint with a phone standing on the roof, its screen lit). City-life satire #1
## (loud_cars.gd, 2026-11-02): `which` 2 is the loud supercar that shares the taxis' MultiMesh
## (no draw call of its own): a low, wide wedge with no badge and no marque, a carbon wing on
## two struts, four exhaust tips, black side intakes and a splitter. Every shape adds the same
## parts in the same order (family() morphs between them): the roof sign, the phone, the
## supercar's kit; a part another shape owns is hidden. Crazy drivers (2026-11-05): `which` 3 is
## the Pasatini 1.9 TDJ (a parody of a certain cult German estate, no badge): spec("estate") with
## its roof rails, a dark sun strip over the windscreen, a boot-lip spoiler on the roof's end and
## two chrome exhaust tips. The family then holds four shapes, the most it takes.
const TAXI_CITY := 0
const TAXI_APP := 1
const TAXI_SUPERCAR := 2
const TAXI_PASAT := 3
static func _taxi(which: int, parked := false, rich := false) -> Shape:
	var s := Shape.new()
	var city := which == TAXI_CITY
	var p := spec(["liftback", "crossover", "supercar", "estate"][which])
	p["integrated_bumpers"] = not parked
	if rich and not parked:
		p["sides"] = 8
	if which == TAXI_APP:
		p["smooth_nose"] = true
	elif which == TAXI_SUPERCAR:
		p.merge({"gw1": 0.56, "belt_z": 1.19, "tail_y": 0.84, "thin_tails": true,
				"front_inset": 0.18, "rear_inset": 0.10}, true)
	elif which == TAXI_PASAT:
		p.merge({"sill": 0.21, "gw1": 0.75, "hub_scale": 0.76, "r": 0.32,
				"belt_z": 2.00, "tail_in": 0.11}, true)
	var paint := fin(Color.WHITE, PAINT)
	if parked:
		_vehicle(s, p, paint)
		# The white paint is fixed and the driving lamps are off while waiting at a rank.
		for i in s.uv.size():
			if s.uv[i].x in [PAINT, HEAD_LAMP, TAIL_LAMP]:
				s.uv[i].x = FIXED
	else:
		_traffic_vehicle(s, p, paint, TAXI_SIGNAL_SIZE)
	var roof_y: float = p["roof_y"]
	var mid := Vector3(0.0, roof_y - 0.2, (p["roof_z0"] + p["roof_z1"]) * 0.5)
	var W: float = p["W"]
	var yellow := Color("#f3c72b")
	s.keep_if(city, mid)
	s.box(mid + Vector3(0.0, 0.31, -0.05), Vector3(0.72, 0.2, 0.3), fin(yellow, LIT_SIGN))
	s.box(mid + Vector3(0.0, 0.215, -0.05), Vector3(0.5, 0.03, 0.22), fin(GRILLE))
	var y0: float = p["belt_y"] - 0.3
	var z0: float = p["axle_f"] + 0.42
	var z1: float = p["axle_r"] - 0.42
	var squares := 8
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W + 0.01), sgn, y0, y0 + 0.17, z0, z1, fin(yellow))
		for k in squares:
			if k % 2 == 1:
				continue
			var za := lerpf(z0, z1, float(k) / squares)
			var zb := lerpf(z0, z1, float(k + 1) / squares)
			s.side_rect(sgn * (W + 0.018), sgn, y0 + 0.02, y0 + 0.15, za, zb, fin(Color("#1f1f22")))
	if parked:
		return s
	s.keep_if(which == TAXI_APP, mid)
	# The phone: an upright dark bezel, its screen lit both sides, a row of five dark stars.
	var phone := Vector3(0.0, roof_y + 0.28, mid.z + 0.1)
	s.box(phone, Vector3(0.08, 0.5, 0.32), fin(Color("#1f1f22")))
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * 0.045
		s.side_rect(x, sgn, phone.y - 0.2, phone.y + 0.21, phone.z - 0.13, phone.z + 0.13, fin(Color("#e8f4ff"), LIT_SIGN))
		for k in 5:
			var zc := phone.z - 0.1 + k * 0.05
			s.side_rect(x + sgn * 0.004, sgn, phone.y - 0.15, phone.y - 0.11, zc - 0.016, zc + 0.016, fin(Color("#1f1f22")))
	var tail := Vector3(0.0, p["tail_y"], p["L"] * 0.5)
	s.keep_if(which == TAXI_SUPERCAR, tail)
	_taxi_wedge(s, p)
	s.keep_if(which == TAXI_PASAT, tail)
	_taxi_wagon(s, p)
	s.show()
	if rich:
		_taxi_rich(s, p)
	return s


static func _taxi_wedge(s: Shape, p: Dictionary) -> void:
	var carbon := fin(Color("#1c1d20"))
	var z: float = p["L"] * 0.5
	var w: float = p["W"]
	var sill: float = p["sill"]
	var wing_z := z - 0.42
	var wing_y: float = p["tail_y"] + 0.24
	var lower := _lower(p)
	var widths := _body_widths(lower, p)
	var rear_bumper := s.edge_face(lower, widths, 6)
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * 0.51, wing_y - 0.125, wing_z), Vector3(0.07, 0.25, 0.18), carbon)
		for face: float in [-1.0, 1.0]:
			s.side_rect(side * (w - 0.035) + face * 0.008, face, wing_y - 0.05, wing_y + 0.10,
					wing_z - 0.23, wing_z + 0.24, carbon)
	s.box(Vector3(0.0, wing_y + 0.025, wing_z), Vector3(w * 2.0 - 0.07, 0.05, 0.37), carbon)
	s.quad(Vector3(-w + 0.04, wing_y + 0.053, wing_z - 0.18), Vector3(w - 0.04, wing_y + 0.053, wing_z - 0.18),
			Vector3(w - 0.04, wing_y + 0.053, wing_z + 0.07), Vector3(-w + 0.04, wing_y + 0.053, wing_z + 0.07),
			fin(Color("#bfc3c7")), Vector3.UP)
	for x: float in [-0.60, -0.43, 0.43, 0.60]:
		_taxi_exhaust(s, rear_bumper, x, 0.65, fin(Color("#7d8086")))
	for side: float in [-1.0, 1.0]:
		var inlet := Vector3(side * (w + 0.01), sill + 0.16, 0.27)
		var top := Vector3(inlet.x, inlet.y + 0.36, 0.97)
		var base := Vector3(inlet.x, inlet.y + 0.035, 1.02)
		s.tri(inlet, top, base, fin(WELL), Vector3(side, 0, 0))
		s.tri(inlet, base, base - Vector3.UP * 0.055, carbon, Vector3(side, 0, 0))
		var point := Vector3(0.0, sill + 0.015, -z - 0.29)
		var end := Vector3(side * (w - 0.08), point.y, -z - 0.11)
		s.quad(point, end, end + Vector3.BACK * 0.24, point + Vector3.BACK * 0.40, carbon, Vector3.UP)
		s.quad(point, end, end - Vector3.UP * 0.05, point - Vector3.UP * 0.05, carbon, Vector3.FORWARD)
		var r: float = p["r"]
		s.arch(side * (w + 0.004), side, p["axle_f"], r * cos(PI / p["sides"]), r + 0.11,
				sill + 0.13, fin(Color("#363840")))
	var l := Vector3(-w + 0.10, sill - 0.07, z + 0.13)
	var right := Vector3(-l.x, l.y, l.z)
	var join := Vector3(0.0, 0.095, -0.19)
	s.quad(l, right, right + join, l + join, carbon, Vector3.BACK)
	for x: float in [-0.58, 0.58]:
		var foot := Vector3(x, l.y - 0.018, l.z)
		for side: float in [-1.0, 1.0]:
			s.tri(foot, foot + Vector3(0.0, 0.045, -0.04), foot + join, carbon, Vector3(side, 0, 0))
	_lamp_pair(s, s.edge_face(lower, widths, 2), Vector2(0.055, 0.05), Vector2(0.23, 0.12),
			Vector2(0.30, 0.87), Vector2(0.09, 0.62), carbon)
	_lamp_pair(s, s.edge_face(lower, widths, 5), Vector2(0.07, 0.55), Vector2(0.35, 0.55),
			Vector2(0.34, 0.65), Vector2(0.09, 0.65), fin(Color("#d33932"), TAIL_LAMP))


static func _taxi_wagon(s: Shape, p: Dictionary) -> void:
	var w: float = p["W"]
	var roof_y: float = p["roof_y"]
	var sill: float = p["sill"]
	var dark := fin(Color("#141518"))
	var house := PackedVector2Array([Vector2(p["cowl_z"], p["cowl_y"]),
			Vector2(p["roof_z0"], roof_y), Vector2(p["roof_z1"], roof_y), Vector2(p["belt_z"], p["belt_y"])])
	var hw := PackedFloat32Array([p["gw0"], p["gw1"], p["gw1"], p["gw0"]])
	s.pane(s.edge_face(house, hw, 0), 0.045, 0.955, 0.46, 0.98, dark, 0.019)
	s.box(Vector3(0.0, roof_y + 0.025, p["roof_z1"] + 0.17), Vector3(p["gw1"] * 2.04, 0.08, 0.53), fin(Color("#383c40")))
	for side: float in [-1.0, 1.0]:
		s.side_rect(side * (w + 0.018), side, sill, sill + 0.10, -0.99, 0.98, dark)
	var lower := _lower(p)
	var widths := _body_widths(lower, p)
	var tail := s.edge_face(lower, widths, 5)
	var lamp := fin(Color("#e35342"), TAIL_LAMP)
	_lamp_pair(s, tail, Vector2(0.045, 0.01), Vector2(0.36, 0.01), Vector2(0.36, 0.21),
			Vector2(0.045, 0.21), lamp, 0.020)
	_lamp_pair(s, s.edge_face(lower, widths, 4), Vector2(0.045, 0.05), Vector2(0.36, 0.22), Vector2(0.36, 0.996),
			Vector2(0.045, 0.996), lamp)
	var bumper := s.edge_face(lower, widths, 6)
	s.pane(bumper, 0.045, 0.34, 0.37, 0.96, dark, 0.007)
	s.pane(bumper, 0.66, 0.955, 0.37, 0.96, dark, 0.007)
	for x: float in [-0.56, -0.40]:
		_taxi_exhaust(s, bumper, x, 0.68, fin(Color("#c9ccd1")))


## Flat metal rim with a dark inset, four triangles per pipe.
static func _taxi_exhaust(s: Shape, bumper: Array, x: float, v: float, rim: Array) -> void:
	var width: float = bumper[1].x - bumper[0].x
	var height: float = bumper[0].y - bumper[3].y
	var u := 0.5 + x / width
	s.pane(bumper, u - 0.071 / width, u + 0.071 / width, v - 0.051 / height, v + 0.051 / height, rim, 0.013)
	s.pane(bumper, u - 0.049 / width, u + 0.049 / width, v - 0.030 / height, v + 0.030 / height, fin(WELL), 0.015)


static func _taxi_rich(s: Shape, p: Dictionary) -> void:
	var w: float = p["W"]
	var sill: float = p["sill"]
	var r: float = p["r"]
	var lower := _lower(p)
	var lw := _body_widths(lower, p)
	var nose := s.edge_face(lower, lw, 1)
	var tail := s.edge_face(lower, lw, 5)
	var trim := fin(Color("#30343b"))
	var paint := fin(Color("#aeb4bf"), PAINT)
	_lamp_pair(s, nose, Vector2(0.035, 0.61), Vector2(0.28, 0.55),
			Vector2(0.29, 0.77), Vector2(0.06, 0.96), fin(Color("#e0edff"), HEAD_LAMP), 0.022)
	_lamp_pair(s, tail, Vector2(0.06, 0.07), Vector2(0.26, 0.07),
			Vector2(0.23, 0.20), Vector2(0.08, 0.20), fin(Color("#e34c42"), TAIL_LAMP), 0.017)
	_lamp_pair(s, nose, Vector2(0.04, 0.05), Vector2(0.25, 0.05),
			Vector2(0.21, 0.23), Vector2(0.07, 0.28), trim)
	_lamp_pair(s, tail, Vector2(0.04, 0.90), Vector2(0.19, 0.90),
			Vector2(0.16, 0.99), Vector2(0.07, 0.99), trim, 0.018)
	for side: float in [-1.0, 1.0]:
		for axle: float in [p["axle_f"], p["axle_r"]]:
			s.arch(side * (w + 0.005), side, axle, r * cos(PI / 8.0), r + 0.095, sill, trim)
		s.side_rect(side * (w + 0.012), side, sill + 0.14, sill + 0.19, -0.99, 0.91, paint)
		var foot := Vector3(side * (w - 0.10), p["cowl_y"] + 0.01, p["cowl_z"] + 0.08)
		var tip := foot + Vector3(side * 0.21, 0.045, 0.07)
		var rear := foot + Vector3(side * 0.035, 0.047, 0.19)
		var crown := foot + Vector3(side * 0.10, 0.12, 0.09)
		s.tri(foot, tip, crown, trim, Vector3.FORWARD)
		s.tri(tip, rear, crown, trim, Vector3.BACK)
		s.tri(rear, foot, crown, trim, Vector3.UP)


## The city taxi without the traffic family's hidden variants. Its roof sign uses the actor
## shader's night emission on the same mesh, so it follows the parked instance when pushed.
static func parked_taxi_mesh() -> ArrayMesh:
	return _taxi(TAXI_CITY, true).mesh()


## A panel van, or a box van (a short cab under a tall box that reaches over it), or (road life
## stage 2) the laweta: the box van's cab on a longer chassis carrying a flat aluminium platform
## with two ramp tips at the back, a headboard behind the cab and a yellow beacon bar on its roof
## (lit at night), empty or with a car on the platform (a hatch in TOW_LOAD_PAINT, the paint of the
## car crash_scenes.gd's "Odholowanie" loads, so the loaded truck takes over from that car without
## a jump). Every shape adds the same parts in the same order (family()); the box van's box and the
## tow's platform hide where they don't belong. The fixed hatch folds into the deck when empty.
const VAN_PANEL := 0
const VAN_BOX := 1
const VAN_TOW := 2
const VAN_TOW_LOADED := 3
const TOW_LOAD_PAINT := Color("#5d6f8a")
## The loaded car's place on the laweta (its origin: the middle of its wheels' footprint).
const TOW_LOAD_AT := Vector3(0.0, 1.27, 1.3)
const TOW_PLATFORM := Color("#a3a8ae")
const TOW_BEACON := Color("#ffc21a")
static func _van(which: int, rich := false) -> Shape:
	var s := Shape.new()
	var boxed := which == VAN_BOX
	var tow := which >= VAN_TOW
	var p := spec("tow truck" if tow else "box van" if boxed else "panel van")
	var paint := fin(Color.WHITE, PAINT)
	if rich:
		p["sides"] = 8
	_traffic_vehicle(s, p, paint, VAN_SIGNAL_SIZE, true, tow, 0, false)
	var L: float = p["L"]
	var roof_y: float = p["roof_y"]
	var trim := fin(TRIM)
	# The mirrors replace the shell's unused roof-rail slots.
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * 1.035, 1.21, float(p["cowl_z"]) + 0.17), Vector3(0.22, 0.15, 0.17), trim)
	_van_delivery(s, which, p, rich)
	# The laweta's kit (spec("tow truck") is 6.6 m: the cab ends at z -1.0, the platform runs to
	# the tail and a little past it).
	s.keep_if(tow, Vector3(0.0, 1.1, 1.0))
	var z0 := -0.95
	var z1 := L * 0.5 + 0.12
	var top := TOW_LOAD_AT.y
	var alu := fin(TOW_PLATFORM)
	var dark := fin(Color("#3a3d42"))
	s.box(Vector3(0.0, top - 0.07, (z0 + z1) * 0.5), Vector3(2.24, 0.14, z1 - z0), alu, true)
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 1.1, top + 0.03, (z0 + z1) * 0.5), Vector3(0.06, 0.08, z1 - z0), dark)
		# The ramp tips, sloping from the platform's end down towards the road.
		var x0 := sgn * 0.95 - 0.28
		var x1 := sgn * 0.95 + 0.28
		s.quad(Vector3(x0, top, z1), Vector3(x1, top, z1), Vector3(x1, top - 0.38, z1 + 0.42),
				Vector3(x0, top - 0.38, z1 + 0.42), alu, Vector3(0.0, 0.7, 0.7))
		# The ramp covers the chassis tail lamp from above. Put a red lens inboard of it.
		var tx := sgn * 0.5 - 0.16
		s.quad(Vector3(tx, top + 0.012, z1 - 0.1), Vector3(tx + 0.32, top + 0.012, z1 - 0.1),
				Vector3(tx + 0.32, top + 0.012, z1 + 0.045), Vector3(tx, top + 0.012, z1 + 0.045),
				fin(TAIL, TAIL_LAMP, ROAD_LAMP_LIP), Vector3.UP)
		# The yellow-and-black stripes on the platform's sides.
		s.side_rect(sgn * 1.125, sgn, top - 0.13, top - 0.03, z0 + 0.2, z1 - 0.2, fin(TOW_BEACON))
	# The headboard behind the cab: two posts and two bars.
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 1.0, top + 0.5, z0 + 0.05), Vector3(0.09, 1.0, 0.09), dark)
	s.box(Vector3(0.0, top + 0.97, z0 + 0.05), Vector3(2.08, 0.08, 0.09), dark)
	s.box(Vector3(0.0, top + 0.55, z0 + 0.05), Vector3(2.08, 0.06, 0.06), dark)
	# The beacon bar on the cab's roof.
	var roof_mid := (float(p["roof_z0"]) + float(p["roof_z1"])) * 0.5
	s.box(Vector3(0.0, roof_y + 0.04, roof_mid), Vector3(1.3, 0.06, 0.24), dark)
	s.box(Vector3(0.0, roof_y + 0.12, roof_mid), Vector3(1.16, 0.12, 0.2), fin(TOW_BEACON, LIT_SIGN))
	s.show()
	s.keep_if(which == VAN_TOW_LOADED, TOW_LOAD_AT)
	s.xform = Transform3D(Basis.IDENTITY, TOW_LOAD_AT)
	_tow_cargo(s, rich)
	s.xform = Transform3D.IDENTITY
	s.show()
	return s


## The stepped box shares one roof and side shell across the overhang and main cargo bay.
static func _van_delivery(s: Shape, which: int, p: Dictionary, rich: bool) -> void:
	var boxed := which == VAN_BOX
	var end: float = p["L"] * 0.5
	var anchor := Vector3(0.0, 1.4, 0.4)
	var paint := fin(Color.WHITE, PAINT)
	s.keep_if(boxed, anchor)
	var tail_y: float = p["tail_y"]
	var base_z := -0.36
	var base_y := lerpf(p["belt_y"], tail_y, inverse_lerp(p["belt_z"], end, base_z)) if boxed else tail_y
	var box_profile := PackedVector2Array([Vector2(end, 2.76), Vector2(end, tail_y),
			Vector2(base_z, base_y), Vector2(base_z, 2.10), Vector2(-1.25, 2.10), Vector2(-1.25, 2.76)])
	s.loft(box_profile, PackedFloat32Array([1.04, 1.04, 1.04, 1.04, 1.04, 1.04]),
			[paint, paint, paint, null, paint, paint], paint)
	s.quad(Vector3(-1.04, 2.10, -1.25), Vector3(1.04, 2.10, -1.25),
			Vector3(1.04, 2.10, -0.36), Vector3(-1.04, 2.10, -0.36), paint, Vector3.DOWN)
	s.keep_if(which < VAN_TOW, anchor)
	var seam := fin(Color("#353940"))
	var diagonal := fin(Color("#b8c4ce"), PAINT)
	var house := PackedVector2Array([Vector2(p["cowl_z"], p["cowl_y"]), Vector2(p["roof_z0"], p["roof_y"]),
			Vector2(p["roof_z1"], p["roof_y"]), Vector2(p["belt_z"], p["belt_y"])])
	var widths := PackedFloat32Array([p["gw0"], p["gw1"], p["gw1"], p["gw0"]])
	var rear := s.edge_face(box_profile, _widths(box_profile, 1.04), 0) if boxed else s.edge_face(house, widths, 2)
	s.pane(rear, 0.493, 0.507, 0.07, 0.93, seam, 0.018)
	for side: float in [-1.0, 1.0]:
		var flank := [Vector3(side * 1.04, base_y, base_z), Vector3(side * 1.04, tail_y, end),
				Vector3(side * 1.04, 2.76, end), Vector3(side * 1.04, 2.76, base_z),
				Vector3(side, 0, 0)] if boxed else s.side_face(house, widths, side)
		s.pane(flank, 0.48, 0.94, 0.25, 0.276, seam)
		s.pane(flank, 0.445, 0.454, 0.07, 0.91, seam)
		s.pane_quad(flank, Vector2(0.57, 0.08), Vector2(0.69, 0.08),
				Vector2(0.91, 0.87), Vector2(0.79, 0.87), diagonal, 0.008)
		if rich:
			s.pane(flank, 0.415, 0.46, 0.21, 0.245, seam, 0.016)
			s.pane(flank, 0.46, 0.94, 0.056, 0.071, seam)
	if rich:
		for x: float in [0.44, 0.56]:
			s.pane(rear, x - 0.018, x + 0.018, 0.53, 0.565, seam, 0.016)
		var hinge := fin(Color("#6b7178"))
		for x: float in [0.11, 0.89]:
			for v: float in [0.10, 0.78]:
				s.pane(rear, x - 0.032, x + 0.032, v, v + 0.035, hinge, 0.018)
	_van_livery(s, boxed, p, rich)
	s.show()


## Courier liveries (fleet_looks.gd LIVERIES): two bands on the roof, which the camera sees most,
## one along each sill, and with `rich` a name plate on each flank (the shader writes the brand on
## it). One mesh for all of them; the shader keeps the instance's own (+0 draw calls).
static func _van_livery(s: Shape, boxed: bool, p: Dictionary, rich: bool) -> void:
	var roof: float = p["roof_y"] if not boxed else 2.76
	var half := 1.0 if boxed else 0.88
	var end: float = p["L"] * 0.5
	var band := fin(Color.WHITE, FIXED, -32.0)
	for span: Vector2 in [Vector2(0.15, 1.05), Vector2(1.3, 1.55)]:
		s.quad(Vector3(-half, roof + 0.016, span.x), Vector3(half, roof + 0.016, span.x),
				Vector3(half, roof + 0.016, span.y), Vector3(-half, roof + 0.016, span.y), band, Vector3.UP)
	for side: float in [-1.0, 1.0]:
		s.side_rect(side * 1.05 if boxed else side * 1.012, side, 0.74, 1.08, -1.2, end - 0.16, band)
	if not rich:
		return
	var mid := Vector2(1.18, 2.02) if boxed else Vector2(1.15, 1.7)
	var y0 := mid.y - 0.242
	var y1 := mid.y + 0.242
	var z0 := mid.x - 1.408
	var z1 := mid.x + 1.37
	for side: float in [-1.0, 1.0]:
		# The panel van's flank leans in from the belt to the roof.
		var x0 := 1.062 if boxed else lerpf(0.97, 0.92, inverse_lerp(1.12, 2.42, y0)) + 0.025
		var x1 := 1.062 if boxed else lerpf(0.97, 0.92, inverse_lerp(1.12, 2.42, y1)) + 0.025
		s.quad(Vector3(side * x0, y0, z0), Vector3(side * x0, y0, z1), Vector3(side * x1, y1, z1),
				Vector3(side * x1, y1, z0), fin(Color.WHITE, FIXED, -33.0), Vector3(side, 0, 0))


## The hitched car keeps the hatch's wheelbase, roof height and footprint at the end
## of the lift. Every lamp is a fixed lens because the truck supplies the lighting.
static func _tow_cargo(s: Shape, rich: bool) -> void:
	var p := spec("hatch")
	var L: float = p["L"]
	var W: float = p["W"]
	var paint := fin(TOW_LOAD_PAINT)
	var lo := PackedVector2Array([Vector2(-L * 0.5, 0.34), Vector2(-L * 0.5, 0.82),
			Vector2(L * 0.5, 0.96), Vector2(L * 0.5, 0.34)])
	var lw := PackedFloat32Array([W - 0.10, W - 0.10, W - 0.04, W - 0.04])
	s.loft(lo, lw, [paint, paint, paint, null], paint)
	var glass_front_y := lerpf(lo[1].y, lo[2].y, inverse_lerp(lo[1].x, lo[2].x, -0.8))
	var glass_rear_y := lerpf(lo[1].y, lo[2].y, inverse_lerp(lo[1].x, lo[2].x, 1.7))
	var house := PackedVector2Array([Vector2(-0.8, glass_front_y), Vector2(-0.15, p["roof_y"]),
			Vector2(1.50, p["roof_y"]), Vector2(1.7, glass_rear_y)])
	var hw := PackedFloat32Array([0.76, 0.70, 0.70, 0.76])
	var glass := fin(GLASS)
	s.loft(house, hw, [glass, paint, glass, null], glass)
	for span: Vector2 in [Vector2(0.05, 0.22), Vector2(0.78, 0.95)]:
		s.pane(s.edge_face(lo, lw, 0), span.x, span.y, 0.52, 0.78, fin(HEADLIGHT))
		s.pane(s.edge_face(lo, lw, 2), span.x, span.y, 0.25, 0.52, fin(TAIL))
	var sides := 7 if rich else 5
	var r: float = p["r"]
	for axle: float in [p["axle_f"], p["axle_r"]]:
		for side: float in [-1.0, 1.0]:
			s.wheel(Vector3(side * (W - 0.10), r * cos(PI / sides), axle), r, 0.22, sides, side,
					fin(TYRE), fin(HUB), 0, true)
	if rich:
		for side: float in [-1.0, 1.0]:
			var flank := s.side_face(house, hw, side)
			s.pane(flank, 0.0, 1.0, 0.0, 0.17, paint)
			s.pane(flank, 0.48, 0.54, 0.17, 1.0, paint)


## Warsaw's city buses, red below the windows and yellow above (the Rondo night photos,
## 2026-10-31; street photos at our stops, 2026-11-07): shape 0 the 18 m articulated bus, shape 1
## the 12 m solo bus that runs beside it on many lines (TRAFFIC's shares), one family in the BUS
## MultiMesh (+0 draw calls). A long dark window band (lit at night) with pillars, a big
## windscreen under a lit destination display, doors on the right, the air-conditioning box on the
## roof. The articulated bus: a front section (z -9 to 3), the black bellows (3 to 3.7) and a rear
## section (3.7 to 9) on its own axle, three doors (the rear one behind the bellows, clear of the
## axle). The solo bus: the front section alone (z -6 to 6) with its axles where a 12 m bus has
## them, a third door behind the rear axle, its own tail lamps and back window; the rear section's
## and the bellows' parts collapse out of sight. Its length is TRAFFIC's size.z (traffic.gd's
## LENGTH keeps the longest).
static func bus_mesh(rich: bool = rich_road) -> ArrayMesh:
	if not _bus_bodies.has(rich):
		_bus_bodies[rich] = family([bus_shape(BUS_ARTIC, rich), bus_shape(BUS_SOLO, rich), bus_shape(BUS_FIRE, rich),
				bus_shape(BUS_LORRY, rich)])
	return blocky(_bus_bodies[rich], 3, BLOCK_VAN)   # no lorry there (lorries.gd wants)


## The BUS family's shapes: the articulated bus, the solo bus and (road life stage 3) the fire
## engine, which hides every bus part (shrunk to a point by Shape.xform) and adds its own.
const BUS_ARTIC := 0
const BUS_SOLO := 1
const BUS_FIRE := 2
## The long-haul lorry (lorry_model.gd): its origin is the hitch, not its middle (lorries.gd).
const BUS_LORRY := 3
const FIRE_RED := Color("#c4161c")
## A Shape.xform that shrinks what follows to one point (a part this shape doesn't have, even one
## whose builder calls show() on its way).
static func gone(at: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3.ZERO), at)


## One of the buses (bus_mesh) as a Shape, so traffic.gd's night signs can join it.
static func bus_shape(which: int, rich := false, boarding := false) -> Shape:
	var solo := which == BUS_SOLO
	var fire := which == BUS_FIRE
	var lorry := which == BUS_LORRY
	# The fire engine and the lorry have none of the bus: every bus part goes to one point.
	var none := gone(Vector3(0.0, 1.5, 0.0)) if fire or lorry else Transform3D.IDENTITY
	var s := Shape.new()
	var red := fin(Color("#c8282a"))
	var yellow := fin(Color("#f2c12e"))
	var W := 1.25
	var door_z: Array[float] = []
	var rear_door_z: Array[float] = []
	if boarding:
		door_z.assign([-5.0, -0.6, 4.25] if solo else [-5.0, -0.6])
		if not solo:
			rear_door_z.append(4.8)
	var pane_lift := 0.043 if boarding else 0.012
	s.xform = none * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.0 if solo or fire else -3.0))
	var lower := PackedVector2Array([Vector2(-5.96, 0.36), Vector2(-6.0, 0.6), Vector2(-5.98, 1.0),
			Vector2(-5.96, 1.04), Vector2(5.97, 1.15), Vector2(5.99, 1.15), Vector2(6.0, 0.6), Vector2(5.96, 0.36)])
	var lw := PackedFloat32Array([W, W, W, W, W, W, W, W])
	_bus_shell(s, lower, lw, [red, red, red, red, red, red, red, null], red, door_z)
	var house := PackedVector2Array([Vector2(-5.96, 1.04), Vector2(-5.82, 2.98), Vector2(5.97, 2.98), Vector2(5.97, 1.15)])
	var hw := PackedFloat32Array([W, W - 0.03, W - 0.03, W])
	_bus_shell(s, house, hw, [yellow, yellow, yellow, null], yellow, door_z)
	var glass := fin(GLASS, LIT_WINDOW)
	s.pane(s.edge_face(house, hw, 0), 0.04, 0.96, 0.03, 0.8, fin(GLASS), pane_lift)
	s.pane(s.edge_face(house, hw, 0), 0.12, 0.88, 0.84, 0.96, fin(Color("#f0c674"), LIT_SIGN), pane_lift)
	var bands := [Vector2(0.01, 0.12), Vector2(0.14, 0.33), Vector2(0.35, 0.52), Vector2(0.54, 0.73), Vector2(0.75, 0.96)]
	for sgn: float in [-1.0, 1.0]:
		var side := s.side_face(house, hw, sgn)
		for b: Vector2 in bands:
			_bus_window(s, side, b, glass, door_z if sgn > 0.0 else [], pane_lift)
	# Doors on the right (+x): the front one ahead of the front axle and one mid-section.
	if boarding:
		for z in door_z:
			_bus_open_door(s, z)
	else:
		for z: float in [-5.0, -0.6]:
			_bus_door(s, z, rich)
	s.box(Vector3(0.0, 3.12, 1.0), Vector3(1.7, 0.28, 3.2), fin(Color("#d9d4c8")))
	_rect_lamp_pair(s, s.edge_face(lower, lw, 1), Vector2(0.05, 0.22), Vector2(0.25, 0.85), true, not boarding, pane_lift)
	s.box(Vector3(0.0, 0.3, -5.92), Vector3(2.54, 0.2, 0.2), fin(TRIM))
	# The section's back end: tail lamps and a back window (the solo bus's own; on the
	# articulated bus they sit inside the bellows).
	_rect_lamp_pair(s, s.edge_face(lower, lw, 5), Vector2(0.04, 0.18), Vector2(0.1, 0.9), false, not boarding, pane_lift)
	s.pane(s.edge_face(house, hw, 2), 0.1, 0.9, 0.12, 0.5, fin(GLASS), pane_lift)
	var r := 0.48
	var sides := 8 if rich else 6
	var wc := r * cos(PI / sides)
	# A 12 m bus's axles: 2.7 m behind its front, 3.4 m ahead of its back.
	for z: float in ([-3.3, 2.6] if solo else [-3.9, 3.4]):
		for sgn: float in [-1.0, 1.0]:
			if not boarding:
				s.arch(sgn * (W + 0.006), sgn, z, wc, r + 0.08, 0.36, fin(WELL))
			s.wheel(Vector3(sgn * (W + (0.065 if boarding else 0.02) - 0.15), wc, z), r, 0.3, sides, sgn,
					fin(TYRE), fin(HUB), 0, false, 0.042 if boarding else 0.012)
	# The third door: behind the solo bus's rear axle, or behind the articulated bus's bellows.
	s.xform = none
	if not boarding:
		_bus_door(s, 4.25 if solo else 4.8, rich)
	# The rear section: its own lower and upper bodies with square ends, an axle.
	s.keep_if(not solo, Vector3(0.0, 1.5, 0.0))
	var rl := PackedVector2Array([Vector2(3.7, 0.36), Vector2(3.7, 1.15), Vector2(8.97, 1.15), Vector2(9.0, 0.6),
			Vector2(8.96, 0.36)])
	var rlw := PackedFloat32Array([W, W, W, W, W])
	_bus_shell(s, rl, rlw, [red, red, red, red, null], red, rear_door_z)
	var rh := PackedVector2Array([Vector2(3.7, 1.15), Vector2(3.7, 2.98), Vector2(9.0, 2.98), Vector2(9.0, 1.15)])
	var rhw := PackedFloat32Array([W - 0.03, W - 0.03, W - 0.03, W - 0.03])
	_bus_shell(s, rh, rhw, [yellow, yellow, yellow, null], yellow, rear_door_z)
	for z in rear_door_z:
		_bus_open_door(s, z)
	var rb := [Vector2(0.02, 0.2), Vector2(0.24, 0.46), Vector2(0.5, 0.72), Vector2(0.76, 0.97)]
	for sgn: float in [-1.0, 1.0]:
		var rside := s.side_face(rh, rhw, sgn)
		for b: Vector2 in rb:
			_bus_window(s, rside, b, glass, rear_door_z if sgn > 0.0 else [], pane_lift)
	_rect_lamp_pair(s, s.edge_face(rl, rlw, 2), Vector2(0.04, 0.18), Vector2(0.1, 0.7), false, not boarding, pane_lift)
	s.pane(s.edge_face(rh, rhw, 2), 0.1, 0.9, 0.12, 0.5, fin(GLASS), pane_lift)
	s.box(Vector3(0.0, 0.3, 8.92), Vector3(2.54, 0.2, 0.2), fin(TRIM))
	for sgn: float in [-1.0, 1.0]:
		if not boarding:
			s.arch(sgn * (W + 0.006), sgn, 7.4, wc, r + 0.08, 0.36, fin(WELL))
		s.wheel(Vector3(sgn * (W + (0.065 if boarding else 0.02) - 0.15), wc, 7.4), r, 0.3, sides, sgn,
				fin(TYRE), fin(HUB), 0, false, 0.042 if boarding else 0.012)
	# The articulation: black bellows, a turntable plate and a roof cover across the gap.
	var bellows := fin(Color("#1c1d20"))
	s.box(Vector3(0.0, 1.915 if boarding else 1.95, 3.35), Vector3(2.3, 2.03 if boarding else 2.1, 0.8), bellows)
	s.box(Vector3(0.0, 0.62, 3.35), Vector3(2.3, 0.5, 0.8), fin(TRIM))
	for side: float in [-1.0, 1.0]:
		for z: float in [3.2, 3.5]:
			s.side_rect(side * (1.18 if boarding else 1.152), side, 0.88, 2.99, z, z + 0.045, fin(Color("#34363b")))
	s.show()
	if boarding:
		s.xform = Transform3D.IDENTITY
		return s
	s.xform = Transform3D.IDENTITY if fire else gone(Vector3(0.0, 1.5, 0.0))
	_fire_engine(s, rich)
	s.xform = Transform3D.IDENTITY if lorry else gone(Vector3(0.0, 1.5, 0.0))
	LorryModel.build(s, rich)
	s.xform = Transform3D.IDENTITY
	s.show()
	var half_length := 4.2 if fire else (6.0 if solo else 9.0)
	_indicator_pair(s, W + 0.021, 1.06, (-half_length if not lorry else -LorryModel.FRONT) - 0.028, BUS_SIGNAL_SIZE, true)
	_indicator_pair(s, W + 0.021, 1.14, (half_length if not lorry else LorryModel.REAR) + 0.028, BUS_SIGNAL_SIZE, false)
	return s


## The same bus shell with openings in its right side for the stationary boarding pose.
static func _bus_shell(s: Shape, profile: PackedVector2Array, widths: PackedFloat32Array,
		edges: Array, finish: Array, doors: Array[float]) -> void:
	if doors.is_empty():
		s.loft(profile, widths, edges, finish)
		return
	s.loft(profile, widths, edges, [])
	for k in range(1, profile.size() - 1):
		s.tri(Vector3(-widths[0], profile[0].y, profile[0].x),
				Vector3(-widths[k], profile[k].y, profile[k].x),
				Vector3(-widths[k + 1], profile[k + 1].y, profile[k + 1].x), finish, Vector3.LEFT)
	var pieces: Array[PackedVector2Array] = [profile]
	for z in doors:
		var hole := PackedVector2Array([Vector2(z - 0.56, 0.43), Vector2(z + 0.56, 0.43),
				Vector2(z + 0.56, 2.60), Vector2(z - 0.56, 2.60)])
		var rest: Array[PackedVector2Array] = []
		for piece in pieces:
			rest.append_array(Geometry2D.clip_polygons(piece, hole))
		pieces = rest
	var bottom := profile[0].y
	var top := bottom
	for p in profile:
		top = maxf(top, p.y)
	for piece in pieces:
		var indices := Geometry2D.triangulate_polygon(piece)
		for k in range(0, indices.size(), 3):
			var triangle: Array[Vector3] = []
			for i in 3:
				var p := piece[indices[k + i]]
				var x := lerpf(widths[0], widths[1], (p.y - bottom) / (top - bottom)) if widths[0] != widths[1] else widths[0]
				triangle.append(Vector3(x, p.y, p.x))
			s.tri(triangle[0], triangle[1], triangle[2], finish, Vector3.RIGHT)


## Split a window around the open door rather than leaving a pane over the gap.
static func _bus_window(s: Shape, side: Array, band: Vector2, glass: Array, doors: Array, lift: float) -> void:
	var from: float = side[0].z
	var length: float = side[1].z - from
	var u := band.x
	for z: float in doors:
		var left := (z - 0.61 - from) / length
		var right := (z + 0.61 - from) / length
		if left >= band.y:
			break
		if left > u:
			s.pane(side, u, minf(left, band.y), 0.28, 0.82, glass, lift)
		u = maxf(u, right)
	if u < band.y:
		s.pane(side, u, band.y, 0.28, 0.82, glass, lift)


static func _bus_open_door(s: Shape, z: float) -> void:
	var jamb := fin(Color("#555954"))
	var void_finish := fin(Color("#253139"))
	s.side_rect(0.76, 1.0, 0.43, 2.60, z - 0.56, z + 0.56, void_finish)
	s.box(Vector3(1.00, 0.47, z), Vector3(0.49, 0.08, 1.12), jamb)
	for side: float in [-1.0, 1.0]:
		var hinge := z + side * 0.54
		s.box(Vector3(1.29, 0.93, hinge - side * 0.06), Vector3(0.52, 0.94, 0.08), jamb)
		s.box(Vector3(1.31, 1.98, hinge - side * 0.09), Vector3(0.50, 1.16, 0.06), fin(Color("#67808a")))
		s.box(Vector3(1.49, 1.05, hinge - side * 0.15), Vector3(0.054, 0.43, 0.065), fin(Color("#f2c12e")))


static func _bus_door(s: Shape, z: float, rich: bool) -> void:
	s.side_rect(1.264, 1.0, 0.42, 2.6, z - 0.6, z + 0.6, fin(Color("#2d3640")))
	if rich:
		for offset: float in [-0.27, 0.27]:
			var pane_z := z + offset
			s.side_rect(1.268, 1.0, 1.17, 2.51, pane_z - 0.24, pane_z + 0.24, fin(GLASS, LIT_WINDOW))
		s.side_rect(1.268, 1.0, 0.44, 2.58, z - 0.022, z + 0.022, fin(Color("#677079")))


## The fire engine (straż pożarna; a Polish GBA-style truck, no badge): 8.4 m, a red cab with a big
## windscreen and a white band, a red body with grey roller-shutter lockers on both sides, a silver
## ladder on the roof, a blue light bar on the cab and blue grille and rear strips (BLINK: with
## traffic.gd's lights on they flash as the police's do), headlamps, tail lamps, six wheels.
## Its front is -z.
static func _fire_engine(s: Shape, rich: bool) -> void:
	var red := fin(FIRE_RED)
	var white := fin(Color("#f2f2ee"))
	var W := 1.25
	# The cab and the body (the bottoms nobody sees), the chassis under them.
	s.box(Vector3(0.0, 0.95, -3.2), Vector3(2.5, 1.0, 2.0), red)
	s.box(Vector3(0.0, 2.2, -3.25), Vector3(2.46, 1.5, 1.9), red)
	s.box(Vector3(0.0, 1.85, 0.95), Vector3(2.5, 2.7, 6.5), red)
	s.box(Vector3(0.0, 0.45, 0.4), Vector3(2.2, 0.3, 7.4), fin(TRIM))
	# The cab's glass: the windscreen, a side window each side; the white band all round.
	s.quad(Vector3(-1.08, 1.62, -4.206), Vector3(1.08, 1.62, -4.206), Vector3(1.08, 2.78, -4.206),
			Vector3(-1.08, 2.78, -4.206), fin(GLASS), Vector3(0, 0, -1))
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W - 0.015), sgn, 1.72, 2.7, -4.05, -3.05, fin(GLASS))
		var reflected := fin(white[0], BLINK, 6.0 if sgn < 0.0 else 6.5)
		s.side_rect(sgn * (W + 0.006), sgn, 1.18, 1.36, -4.18, 4.18, reflected)
	s.quad(Vector3(-1.25, 1.18, -4.21), Vector3(1.25, 1.18, -4.21), Vector3(1.25, 1.36, -4.21),
			Vector3(-1.25, 1.36, -4.21), white, Vector3(0, 0, -1))
	# The lockers: three roller shutters a side, darker lines across them.
	var shutter := fin(Color("#b9bdc2"))
	var line := fin(Color("#8d9298"))
	for sgn: float in [-1.0, 1.0]:
		for z: Vector2 in [Vector2(-2.1, -0.25), Vector2(-0.05, 1.8), Vector2(2.0, 3.95)]:
			s.side_rect(sgn * (W + 0.012), sgn, 1.48, 3.0, z.x, z.y, shutter)
			for y: float in [1.9, 2.3, 2.7]:
				s.side_rect(sgn * (W + 0.018), sgn, y, y + 0.04, z.x, z.y, line)
			if rich:
				var centre := (z.x + z.y) * 0.5
				s.side_rect(sgn * (W + 0.022), sgn, 1.58, 1.65, centre - 0.19, centre + 0.19, fin(TRIM))
	# The ladder: two rails and rungs on the roof, on two low stands.
	var alu := fin(Color("#c9ccd1"))
	for x: float in [-0.45, 0.45]:
		s.box(Vector3(x, 3.36, 1.0), Vector3(0.08, 0.08, 5.8), alu)
	for k in 9:
		var z := -1.8 + k * 0.7
		s.quad(Vector3(-0.45, 3.385, z - 0.03), Vector3(0.45, 3.385, z - 0.03),
				Vector3(0.45, 3.385, z + 0.03), Vector3(-0.45, 3.385, z + 0.03), alu, Vector3.UP)
	for z: float in [-1.4, 3.4]:
		s.box(Vector3(0.0, 3.26, z), Vector3(1.1, 0.12, 0.14), fin(TRIM))
	# The cab's roof bar and the grille and rear strips share the blue groups.
	_beacon_housing(s, Vector3(0.0, 3.0, -3.6))
	_beacon_lens(s, Vector3(-0.37, 3.095, -3.6), BEACON_BLUE, 0.0)
	_beacon_lens(s, Vector3(0.37, 3.095, -3.6), BEACON_BLUE, 0.5)
	# The front: grille, headlamps, bumper; the back: tail lamps and its bumper.
	s.quad(Vector3(-0.62, 0.78, -4.208), Vector3(0.62, 0.78, -4.208), Vector3(0.62, 1.1, -4.208),
			Vector3(-0.62, 1.1, -4.208), fin(GRILLE), Vector3(0, 0, -1))
	for side: float in [-1.0, 1.0]:
		var lamp := fin(BEACON_BLUE, BLINK, 2.0 if side < 0.0 else 2.5)
		var x := side * 0.30
		s.quad(Vector3(x - 0.13, 0.99, -4.212), Vector3(x + 0.13, 0.99, -4.212),
				Vector3(x + 0.13, 1.07, -4.212), Vector3(x - 0.13, 1.07, -4.212), lamp, Vector3(0, 0, -1))
		x = side * 1.02
		s.quad(Vector3(x - 0.13, 2.89, 4.206), Vector3(x + 0.13, 2.89, 4.206),
				Vector3(x + 0.13, 2.97, 4.206), Vector3(x - 0.13, 2.97, 4.206), lamp, Vector3(0, 0, 1))
	for x: float in [-0.95, 0.95]:
		var head := [Vector3(x - 0.2, 0.72, -4.209), Vector3(x + 0.2, 0.72, -4.209),
				Vector3(x + 0.2, 0.95, -4.209), Vector3(x - 0.2, 0.95, -4.209), Vector3.FORWARD]
		var tail := [Vector3(x - 0.18, 0.7, 4.205), Vector3(x + 0.18, 0.7, 4.205),
				Vector3(x + 0.18, 1.0, 4.205), Vector3(x - 0.18, 1.0, 4.205), Vector3.BACK]
		s.pane(head, 0.0, 1.0, 0.0, 1.0, fin(HEADLIGHT, HEAD_LAMP, ROAD_LAMP_FACE), 0.0, 0.12)
		s.pane(tail, 0.0, 1.0, 0.0, 1.0, fin(TAIL, TAIL_LAMP, ROAD_LAMP_FACE), 0.0, 0.12)
	s.box(Vector3(0.0, 0.48, -4.28), Vector3(2.55, 0.26, 0.18), fin(TRIM))
	s.box(Vector3(0.0, 0.48, 4.25), Vector3(2.5, 0.22, 0.14), fin(TRIM))
	# The wheels: one axle under the cab, two at the back.
	var r := 0.5
	var wc := r * cos(PI / 6.0)
	for z: float in [-2.9, 2.0, 3.25]:
		for sgn: float in [-1.0, 1.0]:
			s.arch(sgn * (W + 0.006), sgn, z, wc, r + 0.08, 0.5, fin(WELL))
			s.wheel(Vector3(sgn * (W + 0.02 - 0.15), wc, z), r, 0.3, 6, sgn, fin(TYRE), fin(HUB))


## Loop 2c, for loop 3g: the police estate and the city guards' car in one family (police.md
## section 9): shape 0 the patrol car, an original silver estate (its paint, POLICE_SILVER)
## in Polish livery: a blue band on the doors with "POLICJA" in the pixel
## font (readable only zoomed in), white checks, fluorescent accents, a blue
## bonnet panel and a light bar whose blue and red lamps blink in turns (BLINK); shape 1 the
## guards' compact wagon at 0.88 scale, mustard (GUARD_MUSTARD) with a dark red band and
## two amber lamps; shape 3 the patrol van, a silver VW-Crafter-style panel van (the "suka") with
## the same band over a dark skirt, a black mesh window behind the cab and grille and rear strips.
## The crash scenes (crash_scenes.gd, 2026-11-01): shape 2 the ambulance (karetka), the panel
## van in AMBULANCE_YELLOW with a red band, "AMBULANS" in red above it and two blue lamps, so the
## scene's ambulance rides in the POLICE MultiMesh with the patrol car (+0 draw calls).
static func police_mesh(rich: bool = rich_road) -> ArrayMesh:
	if not _police_bodies.has(rich):
		_police_bodies[rich] = family([_police(0, rich), _police(1, rich), _police(2, rich), _police(3, rich)])
	return blocky(_police_bodies[rich], 4)


## Shape `which` of the police family: 0 the patrol estate, 1 the guards' car, 2 the ambulance,
## 3 the patrol van. Every shape adds the same parts in the same order (family() morphs
## between them); a part another shape owns is hidden.
static func _police(which: int, rich: bool) -> Shape:
	var patrol := which == 0
	var guard := which == 1
	var amb := which == 2
	var van := which == 3
	var liv := patrol or van
	var s := Shape.new()
	if guard:
		s.xform = Transform3D(Basis.from_scale(Vector3.ONE * 0.88), Vector3.ZERO)
	var p := spec("panel van" if (amb or van) else "estate")
	if not (amb or van):
		p.merge({"L": 4.7, "rails": false}, true)
	if patrol:
		p.merge({"road_pilot": true, "nose_in": 0.29, "cowl_z": -1.06, "cowl_y": 0.96,
				"roof_z0": -0.04, "roof_z1": 1.93, "gw1": 0.69, "roof_y": 1.46,
				"belt_z": 2.18, "belt_y": 0.96, "tail_in": 0.10, "rw_v": Vector2(0.08, 0.94),
				"rear_side": Vector2(0.73, 0.74), "quarter_glass": true}, true)
	elif guard:
		p.merge({"roof_y": 1.54, "roof_z0": -0.38, "roof_z1": 1.66, "gw1": 0.77,
				"belt_z": 2.12, "bp": 0.47}, true)
	elif amb:
		p.merge({"roof_y": 2.48, "roof_z0": -0.76, "gw1": 0.96,
				"bp": 0.20, "rw_v": Vector2(0.22, 0.72)}, true)
	_road_vehicle(s, p, rich, false)
	var W: float = p["W"]
	var L: float = p["L"]
	var roof_y: float = p["roof_y"]
	var bar := Vector3(0.0, roof_y + 0.04, -0.7 if van else -0.05)
	var mid := Vector3(0.0, roof_y - 0.2, 0.3)
	# The doors' band: from behind the front arch to before the rear one (the van's runs
	# nearly the whole side, higher up).
	var z0: float = p["axle_f"] + 0.42
	var z1: float = p["axle_r"] - 0.42
	var y0 := 0.44
	var y1 := 0.88
	if van:
		z0 = -L * 0.5 + 0.3
		z1 = L * 0.5 - 0.1
		y0 = 0.82
		y1 = 1.26
	var blue := fin(Color("#1f4fd8"))
	s.keep_if(liv, mid)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W + 0.01), sgn, y0, y1, z0, z1, blue)
	# The van's dark lower skirt and the black mesh window behind the cab.
	s.keep_if(van, mid)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W + 0.008), sgn, 0.44, 0.8, z0 + 0.2, z1 - 0.1, fin(Color("#2a2d33")))
	for sgn: float in [-1.0, 1.0]:
		for ys: Vector2 in [Vector2(y1 + 0.02, y1 + 0.08), Vector2(y0 - 0.08, y0 - 0.02)]:
			for k in 3:
				var z := lerpf(z0, z1, (float(k) + 0.5) / 3.0)
				s.side_rect(sgn * (W + 0.012), sgn, ys.x, ys.y, z - 0.16, z + 0.16, fin(Color("#1a45bd")))
	# The estate's blue bonnet field and white bonnet lettering.
	var lower := _lower(p)
	var bonnet := s.edge_face(lower, _body_widths(lower, p), 2)
	s.keep_if(patrol, mid)
	s.pane(bonnet, 0.14, 0.86, 0.16, 0.86, fin(Color("#2254dd")))
	var letters := _text_rects("POLICJA")
	var wide := PixelFont.width("POLICJA") * 0.018
	for r: Rect2i in letters:
		var u := 0.5 + wide * 0.5 - r.position.x * 0.018
		var v := 0.73 - (r.position.y - PixelFont.BODY) * 0.065
		s.pane(bonnet, u - r.size.x * 0.018, u, v - r.size.y * 0.065, v, fin(Color("#f5f6ef")), 0.018)
	var fluo := fin(Color("#d4e74a"))
	for u: Vector2 in [Vector2(0.095, 0.133), Vector2(0.867, 0.905)]:
		s.pane(bonnet, u.x, u.y, 0.16, 0.86, fluo)
	var house := PackedVector2Array([Vector2(p["cowl_z"], p["cowl_y"]), Vector2(p["roof_z0"], roof_y),
			Vector2(p["roof_z1"], roof_y), Vector2(p["belt_z"], p["belt_y"])])
	var hw := PackedFloat32Array([p["gw0"], p["gw1"], p["gw1"], p["gw0"]])
	s.keep_if(van, mid)
	for sgn: float in [-1.0, 1.0]:
		s.pane(s.side_face(house, hw, sgn), 0.42, 0.86, 0.29, 0.73, fin(Color("#1d2025")))
	s.keep_if(patrol, mid)
	for sgn: float in [-1.0, 1.0]:
		var side := s.side_face(house, hw, sgn)
		s.pane_quad(side, Vector2(0.78, 0.12), Vector2(0.95, 0.18),
				Vector2(0.91, 0.83), Vector2(0.79, 0.9), fin(Color("#232e3c")))
		# The shoulder stays on the full-width side, above the blue field.
		s.side_rect(sgn * (W + 0.006), sgn, 0.899, 0.96, p["cowl_z"], p["belt_z"],
				fin(Color("#aebac9")))
		for k in [0, 2, 4, 6]:
			var za := z0 + float(k) * (z1 - z0) / 8.0
			s.side_rect(sgn * (W + 0.008), sgn, y0 - 0.075, y0 - 0.015,
					za, za + 0.14, fin(Color("#e5ebf2")))
	s.keep_if(guard, mid)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W + 0.01), sgn, y0 + 0.08, y1 - 0.08, z0, z1, fin(Color("#7a2430")))
	# The ambulance's red band, low along the whole side between the arches.
	s.keep_if(amb, mid)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W + 0.01), sgn, 0.46, 0.6, z0 - 0.3, z1 + 0.3, fin(Color("#c52429")))
	# The service bodies use the slots recovered from the checker strips.
	for sgn: float in [-1.0, 1.0]:
		var side := s.side_face(house, hw, sgn)
		s.keep_if(amb, mid)
		s.pane(side, 0.48, 0.74, 0.35, 0.72, fin(Color("#3c4651")))
		s.pane(side, 0.25, 0.96, 0.83, 0.90, fin(Color("#bd2529")))
	var widths := _body_widths(lower, p)
	s.keep_if(guard, mid)
	s.pane(s.edge_face(lower, widths, 5), 0.15, 0.85, 0.74, 0.94, fin(Color("#7a2430")))
	s.keep_if(van, mid)
	s.pane(s.edge_face(lower, widths, 1), 0.31, 0.69, 0.08, 0.27, fin(TRIM), 0.018)
	# Each shade uses its own family slots; the blue left lens is shared across emergency roles.
	s.show()
	_beacon_housing(s, bar)
	var left := bar + Vector3(-0.37, 0.095, 0.0)
	var right := bar + Vector3(0.37, 0.095, 0.0)
	s.keep_if(not guard, mid)
	_beacon_lens(s, left, BEACON_BLUE, 0.0)
	s.keep_if(liv, mid)
	_beacon_lens(s, right, BEACON_RED, 0.5)
	s.keep_if(amb, mid)
	_beacon_lens(s, right, BEACON_BLUE, 0.5)
	s.keep_if(guard, mid)
	_beacon_lens(s, left, BEACON_AMBER, 0.0)
	_beacon_lens(s, right, BEACON_AMBER, 0.0)
	for face: Array in [s.edge_face(lower, widths, 1), s.edge_face(lower, widths, 5)]:
		s.keep_if(not guard, mid)
		s.pane(face, 0.35, 0.47, 0.45, 0.63, fin(BEACON_BLUE, BLINK, 2.0), 0.022)
		s.keep_if(liv, mid)
		s.pane(face, 0.53, 0.65, 0.45, 0.63, fin(BEACON_RED, BLINK, 2.5), 0.022)
		s.keep_if(amb, mid)
		s.pane(face, 0.53, 0.65, 0.45, 0.63, fin(BEACON_BLUE, BLINK, 2.5), 0.022)
	# POLICJA on the band, both sides reading from the front of the letters (left side front
	# to back, right side back to front). Condense the estate lettering to leave a blue margin.
	s.keep_if(liv, mid)
	_side_text(s, letters, PixelFont.width("POLICJA"), W, (z0 + z1) * 0.5, (y0 + y1) * 0.5,
			fin(POLICE_WHITE), 0.044 if patrol else 0.05)
	# AMBULANS in red above the ambulance's band, on the box behind the cab.
	s.keep_if(amb, mid)
	_side_text(s, _text_rects("AMBULANS"), PixelFont.width("AMBULANS"), W,
			(z0 + z1) * 0.5 + 0.3, 0.84, fin(AMBULANCE_RED))
	s.show()
	return s


static func _beacon_housing(s: Shape, at: Vector3) -> void:
	s.box(at, Vector3(1.50, 0.07, 0.32), fin(GRILLE))
	# The lenses close the divider's two sides.
	var dark := fin(WELL)
	var top := at.y + 0.135
	for end: float in [-1.0, 1.0]:
		var z := at.z + end * 0.13
		s.quad(Vector3(at.x - 0.07, at.y + 0.035, z), Vector3(at.x + 0.07, at.y + 0.035, z),
				Vector3(at.x + 0.07, top, z), Vector3(at.x - 0.07, top, z), dark, Vector3(0, 0, end))
	s.quad(Vector3(at.x - 0.07, top, at.z - 0.13), Vector3(at.x + 0.07, top, at.z - 0.13),
			Vector3(at.x + 0.07, top, at.z + 0.13), Vector3(at.x - 0.07, top, at.z + 0.13), dark, Vector3.UP)


static func _beacon_lens(s: Shape, at: Vector3, colour: Color, phase: float) -> void:
	s.box(at, Vector3(0.60, 0.12, 0.26), fin(colour, BLINK, phase))
	var core := fin(colour, BLINK, 4.0 + phase)
	var top := at.y + 0.06
	for end: float in [-1.0, 1.0]:
		var z := at.z + end * 0.131
		s.quad(Vector3(at.x - 0.18, top - 0.04, z), Vector3(at.x + 0.18, top - 0.04, z),
				Vector3(at.x + 0.18, top, z), Vector3(at.x - 0.18, top, z), core, Vector3(0, 0, end))
	var y := top + 0.001
	s.quad(Vector3(at.x - 0.18, y, at.z - 0.13), Vector3(at.x + 0.18, y, at.z - 0.13),
			Vector3(at.x + 0.18, y, at.z + 0.13), Vector3(at.x - 0.18, y, at.z + 0.13), core, Vector3.UP)


## Merge matching vertical runs across columns without changing the font's pixel mask.
static func _text_rects(label: String) -> Array[Rect2i]:
	var columns: Array[PackedInt32Array] = []
	columns.resize(PixelFont.width(label))
	PixelFont.each_pixel(label, 0, func(col: int, row: int) -> void: columns[col].append(row))
	var rects: Array[Rect2i] = []
	var previous := {}
	for col in columns.size():
		var rows := columns[col]
		rows.sort()
		var current := {}
		var i := 0
		while i < rows.size():
			var first := rows[i]
			var end := first + 1
			i += 1
			while i < rows.size() and rows[i] == end:
				end += 1
				i += 1
			var run := Vector2i(first, end - first)
			if previous.has(run):
				var at: int = previous[run]
				rects[at].size.x += 1
				current[run] = at
			else:
				current[run] = rects.size()
				rects.append(Rect2i(col, first, 1, run.y))
		previous = current
	return rects


## Draw the pixel rectangles centred at (zc, yc), reading left to right on both sides.
static func _side_text(s: Shape, rects: Array[Rect2i], width: int, W: float, zc: float, yc: float,
		f: Array, px := 0.05) -> void:
	const ROW_HEIGHT := 0.05
	for sgn: float in [-1.0, 1.0]:
		# Seen from +x the text runs towards -z, from -x towards +z.
		var x := sgn * (W + 0.02)
		var start := zc + sgn * width * px * 0.5
		var top := yc + (3.5 + PixelFont.BODY) * ROW_HEIGHT
		for r: Rect2i in rects:
			var za := start - sgn * r.position.x * px
			var zb := za - sgn * r.size.x * px
			var yt := top - r.position.y * ROW_HEIGHT
			s.side_rect(x, sgn, yt - r.size.y * ROW_HEIGHT, yt, minf(za, zb), maxf(za, zb), f)


## The ordinary parked car is one surface with four outlines inside the existing collider.
## UV.x identifies the paint roles in parked.gdshaderinc. Older meshes have no parked tags.
const PARKED_BODY := -32.0
const PARKED_ROOF := -33.0
const PARKED_WINDOW := -34.0
const PARKED_WHEEL := -35.0
const PARKED_BUMPER := -36.0
# Roof front Z, roof rear Z, rear glass foot Z, shoulders Y, roof Y.
const PARKED_OUTLINES := [
	[-0.20, 1.30, 1.72, 0.91, 1.40],
	[-0.18, 0.56, 1.18, 0.89, 1.37],
	[-0.32, 1.72, 1.88, 0.92, 1.44],
	[-0.44, 0.80, 1.75, 1.00, 1.50],
]
# Project each traffic chassis's three cabin banks to hatch, saloon, estate or crossover.
const PARKED_PROJECTION := [[0, 0, 3], [1, 1, 1], [2, 2, 1], [3, 3, 2]]


## RGB is the fleet swatch in sRGB. Alpha is 4 * outline + finish, as used by placed cars.
## Use the original bay coordinates and seed, so reordering, streaming and shoves keep the look.
static func parked_paint(x: float, z: float, seed: int) -> Color:
	var mixed := (roundi(x * 100.0) * 73856093 ^ roundi(z * 100.0) * 19349663 ^ seed * 83492791 ^ 0x9e3779b9) & 0xffffffff
	for _pass in 2:
		mixed = ((mixed ^ (mixed >> 16)) * 0x45d9f3b) & 0xffffffff
	mixed ^= mixed >> 16
	var roll := mixed % (100 * FleetLooks.TABLE_SIZE)
	var chassis := FleetLooks.body_shape(TRAFFIC[0], (float(roll) + 0.5) / (100.0 * FleetLooks.TABLE_SIZE))
	var look := FleetLooks.sample(chassis, roll)
	var outline: int = PARKED_PROJECTION[chassis][look >> 7]
	return Color(FleetLooks.SWATCHES[look & 31], float(4 * outline + ((look >> 5) & 3)))


static func parked_mesh() -> ArrayMesh:
	var shapes: Array[Shape] = []
	for profile: Array in PARKED_OUTLINES:
		shapes.append(_parked_saloon(profile))
	var mesh := family(shapes, 0.0)
	# The renderer culls using the base mesh, so cover the taller alternate outlines too.
	mesh.custom_aabb = AABB(Vector3(-0.9, 0.0, -2.1), Vector3(1.8, 1.5, 4.2))
	return blocky(mesh)


## One parked outline (PARKED_OUTLINES) in its plain vertex colours, for a place that dresses a car up
## (krzyzy_square.gd's wedding car): no paint roles, so it needs no instance paint.
static func parked_shape_plain(outline: int) -> Shape:
	var s := _parked_saloon(PARKED_OUTLINES[outline])
	s.uv.fill(Vector2(FIXED, 0.0))
	return s


## The profiles share the same end stampings, so the fixed-colour lenses, plates and wheels
## can keep their finish while the parked shader morphs the painted shell and glass.
static func _parked_saloon(profile: Array) -> Shape:
	var s := Shape.new()
	var body := fin(Color.WHITE, PARKED_BODY)
	var trim := fin(Color.WHITE, PARKED_BUMPER)
	var deck: float = profile[3]
	var lower := PackedVector3Array()
	var upper := PackedVector3Array()
	var widths := PackedFloat32Array([0.69, 0.86, 0.86, 0.86, 0.86, 0.71])
	var lengths := PackedFloat32Array([-2.06, -1.93, -0.85, profile[2], 1.96, 2.06])
	var heights := PackedFloat32Array([0.71, 0.77, deck, deck, 0.78, 0.74])
	for i in lengths.size():
		lower.append(Vector3(widths[i], 0.27, lengths[i]))
		upper.append(Vector3(widths[i], heights[i], lengths[i]))
	for i in lengths.size() - 1:
		var a := upper[i]
		var b := upper[i + 1]
		s.quad(a, b, _parked_left(b), _parked_left(a), body, Vector3.UP)
		for side: float in [-1.0, 1.0]:
			var mirror := Vector3(side, 1.0, 1.0)
			s.quad(lower[i] * mirror, lower[i + 1] * mirror, b * mirror, a * mirror,
					body, Vector3(side, 0.0, 0.0))
	for i in [0, 5]:
		var end := Vector3(0.0, 0.0, signf(lengths[i]))
		# The bumper tag turns to body paint at 0.5 m, vertex by vertex: both its rows stay below that,
		# so the bumper is one flat colour and doesn't fade up the car.
		var lip := Vector3(widths[i], 0.49, lengths[i])
		s.quad(lower[i], lip, _parked_left(lip), _parked_left(lower[i]), trim, end)
		s.quad(lip, upper[i], _parked_left(upper[i]), _parked_left(lip), body, end)
	for i in [0, 1, 4]:
		var next: int = 4 if i == 1 else i + 1
		s.quad(lower[i], lower[next], _parked_left(lower[next]), _parked_left(lower[i]), trim, Vector3.DOWN)

	var roof: float = profile[4]
	var foot := PackedVector3Array()
	var rail := PackedVector3Array()
	var crown := PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		foot.append(Vector3(side * 0.81, deck, -0.85))
		rail.append(Vector3(side * 0.71, roof - 0.055, float(profile[0]) - 0.06))
		crown.append(Vector3(side * 0.655, roof, profile[0]))
	for side: float in [1.0, -1.0]:
		foot.append(Vector3(side * 0.81, deck, profile[2]))
		rail.append(Vector3(side * 0.71, roof - 0.055, float(profile[1]) + 0.045))
		crown.append(Vector3(side * 0.655, roof, profile[1]))
	var glass := fin(PARKED_GLASS, PARKED_WINDOW)
	var outward := [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT]
	for i in 4:
		var j := (i + 1) % 4
		s.quad(foot[i], foot[j], rail[j], rail[i], glass, outward[i])
		s.quad(rail[i], rail[j], crown[j], crown[i], body, outward[i] + Vector3.UP)
	s.quad(crown[0], crown[1], crown[2], crown[3], fin(Color.WHITE, PARKED_ROOF), Vector3.UP)
	_parked_end(s, -1.0, 0.69, fin(Color("#dedbc1")))
	_parked_end(s, 1.0, 0.71, fin(Color("#b6292e")))
	for z: float in [-1.35, 1.30]:
		for side: float in [-1.0, 1.0]:
			_parked_wheel(s, side, z)
	return s


static func _parked_left(p: Vector3) -> Vector3:
	return Vector3(-p.x, p.y, p.z)


## The lamps share an edge with the corner lens. All the end details use fixed paint
## and no emissive tags. The dark plate surround reads as a recess at street distance.
static func _parked_end(s: Shape, end: float, corner: float, lens: Array) -> void:
	var out := Vector3(0.0, 0.0, end)
	var z := end * 2.078
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(side * corner, 0.55, z)
		var top := edge + Vector3(0.0, 0.105, 0.0)
		var inside := Vector3(side * (corner - 0.28), 0.55, z)
		s.quad(inside, edge, top, inside + Vector3(0.0, 0.105, 0.0), lens, out)
		s.tri(edge, top, Vector3(side * 0.815, 0.60, end * 2.01),
				lens, Vector3(side, 0.0, end))
		if end > 0.0:
			s.quad(Vector3(side * 0.48, 0.36, z), Vector3(side * 0.63, 0.36, z),
					Vector3(side * 0.63, 0.395, z), Vector3(side * 0.48, 0.395, z),
					fin(Color("#7d2026")), out)
	if end < 0.0:
		s.quad(Vector3(-0.36, 0.55, z), Vector3(0.36, 0.55, z),
				Vector3(0.36, 0.635, z), Vector3(-0.36, 0.635, z), fin(Color("#25292e")), out)
		return
	var y := 0.49
	s.quad(Vector3(-0.28, y - 0.072, z), Vector3(0.28, y - 0.072, z),
			Vector3(0.28, y + 0.072, z), Vector3(-0.28, y + 0.072, z), fin(Color("#2d3035")), out)
	var face := end * 2.093
	s.quad(Vector3(-0.245, y - 0.049, face), Vector3(-0.204, y - 0.049, face),
			Vector3(-0.204, y + 0.049, face), Vector3(-0.245, y + 0.049, face), fin(Color("#35588a")), out)
	s.quad(Vector3(-0.204, y - 0.049, face), Vector3(0.245, y - 0.049, face),
			Vector3(0.245, y + 0.049, face), Vector3(-0.204, y + 0.049, face), fin(Color("#dadbd4")), out)


## The octagon gets the silhouette and a flat contact patch. The four inner corners close
## the tyre inside the sill with enough tread width to read from behind.
static func _parked_wheel(s: Shape, side: float, z: float) -> void:
	var out := Vector3(side, 0.0, 0.0)
	var tyre := fin(TYRE)
	var tread := PackedVector2Array([
			Vector2(-0.117, 0.0), Vector2(0.117, 0.0), Vector2(0.282, 0.165), Vector2(0.282, 0.399),
			Vector2(0.117, 0.564), Vector2(-0.117, 0.564), Vector2(-0.282, 0.399), Vector2(-0.282, 0.165)])
	var ring := PackedVector3Array()
	for p in tread:
		ring.append(Vector3(side * 0.884, p.y, z + p.x))
	var core := PackedVector3Array([Vector3(side * 0.69, 0.0, z), Vector3(side * 0.69, 0.282, z + 0.282),
			Vector3(side * 0.69, 0.564, z), Vector3(side * 0.69, 0.282, z - 0.282)])
	for i in 4:
		var a := ring[2 * i]
		var b := ring[2 * i + 1]
		var c := ring[(2 * i + 2) % 8]
		var j := (i + 1) % 4
		var radial := Vector3(0.0, b.y - 0.282, b.z - z)
		s.tri(a, b, core[i], tyre, radial)
		s.quad(b, c, core[j], core[i], tyre, radial)
	s.quad(core[0], core[1], core[2], core[3], tyre, -out)
	for i in range(1, 7):
		s.tri(ring[0], ring[i], ring[i + 1], tyre, out)
	var x := side * 0.899
	s.quad(Vector3(x, 0.123, z), Vector3(x, 0.282, z + 0.159), Vector3(x, 0.441, z),
			Vector3(x, 0.282, z - 0.159), fin(Color("#a3a9ae"), PARKED_WHEEL), out)


## Loop 2c: the player's hatchback (car.gd): [body, head lamps, tail lamps] (three draw
## calls). The body takes `paint` and `stripes` (the hero part and its glow) and keeps its
## twin white stripes over the bonnet, the roof and the tailgate; black bumpers, a roof
## spoiler, round head lamps and light hub caps make it the one retro hot hatch in town.
## G13: `kind` "player" (the hatch) or "player_tt" (the shop's coupe, no roof spoiler); C1b: the
## meme cars "player_bolonez", "player_paszat", "player_mjata", "player_kadilak", "player_gr86", "player_porsza", "player_bawarka" and "player_mruczelago"
## (car.gd BODIES) wear their own kit (`_player_kit`) and lamps instead of the twin stripes; the
## Bawarka keeps Darek's silver and blue whatever the paint.
## `wing` (F 2026-11-24, bought at Mirek's: upgrades.gd LOOKS "wing"): a GT wing on two struts, its
## plate in the stripes' colour, in the body's one mesh (no new draw call). `roof`: a load on the roof
## (upgrades.gd ROOFS, roof_loads.gd), in that mesh too.
## The shop's cars (upgrades.gd CARS ids) and their bodies here (car.gd, the garage's stage).
const PLAYER_BODIES := {"hatch": "player", "tt": "player_tt", "bolonez": "player_bolonez", "paszat": "player_paszat",
		"mjata": "player_mjata", "kadilak": "player_kadilak", "gr86": "player_gr86", "porsza": "player_porsza",
		"bawarka": "player_bawarka", "mruczelago": "player_mruczelago"}


## Register the detailed builder alongside the kind used by the stage and road.
const RICH_BODIES := {"player_bolonez": Bolonez, "player": StripedHatch,
		"player_paszat": Paszat,
		"player_mjata": Mjata,
		"player_kadilak": Kadilak,
		"player_bawarka": Bawarka,
		"player_mruczelago": Mruczelago}


## Behind sees these rears at the same distance at every tier. Blocks converts them in player_meshes.
const ALWAYS_RICH := ["player", "player_bolonez", "player_paszat", "player_mjata", "player_kadilak",
		"player_bawarka", "player_mruczelago"]
const REGISTRATIONS := {"player": "WWA 0873", "player_bolonez": "WWF 1989", "player_paszat": "W0 TEDEI",
		"player_mjata": "W0 MJATA", "player_kadilak": "W0 SOFA", "player_bawarka": "W0 DAREK",
		"player_mruczelago": "W0 MRUCZY"}

## Whether other road cars take their rich body: main.gd `_set_quality` sets it from the quality (High and
## up). Kept here, not read from tiers.gd, so the city bake never depends on the quality tables.
static var rich_road := true
## --film-car (dev_flags.gd): the Bolonez wears film_car.gd's close-up body, for videos only. Nothing
## in the game sets it.
static var film_body := false
## Rich bodies already built (see player_meshes); a few paints and looks, cleared when full.
static var _rich_cache: Dictionary = {}
static var _reverse_panes: Dictionary[String, Shape] = {}
static var _reverse_meshes: Dictionary[String, ArrayMesh] = {}
const RICH_CACHE_MAX := 8


static func has_rich_body(kind: String) -> bool:
	return RICH_BODIES.has(kind)


## How high the reversing fan lies: under this the ground seen through a street lens is drawn over it
## (ground.gdshader LENS_LIFT; the headlights' light is raised for the same reason, car.gd BEAMS_UP).
const REVERSE_FAN_UP := 0.26


## Both lit panes and the low, feathered road fan share a draw. Only the fan takes
## the clock's alpha, with a few cached strengths to cover the dawn and dusk fade.
static func reversing_mesh(kind: String, half_length: float, strength := 4,
		rich := true, blocks := false) -> ArrayMesh:
	if not has_rich_body(kind) or lent_bodies.has(kind):
		return null
	var detailed := rich or kind in ALWAYS_RICH
	var key := "%s|%.3f|%d|%s|%s" % [kind, half_length, strength, detailed, blocks]
	if _reverse_meshes.has(key):
		return _reverse_meshes[key]
	var panes: Shape
	if detailed:
		if not _reverse_panes.has(kind):
			_player_bodies(fin(Color.WHITE, HERO), fin(Color.WHITE, HERO), kind, false, true)
		panes = _reverse_panes[kind]
	else:
		# The two sports cars' simpler shells have no split lens. Put the panes
		# on the inboard ends of their existing lamps when that shell is fitted.
		var lower: Array = SCULPT[kind]["lower"]
		var z := float(lower[-1][0])
		var race := kind == "player_bawarka"
		panes = Shape.new()
		for side: float in [-1.0, 1.0]:
			var normal := Vector3(side * 0.25, 0.2, 1) if race else Vector3(0, 0.1, 1)
			var centre := Vector3(side * 0.455, 0.821 if race else 0.72, z + (0.065 if race else 0.029))
			_plate(panes, centre, Vector2(0.093, 0.096), normal, fin(Color.WHITE))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := panes.pos
	if blocks:
		var block_city: GDScript = load("res://scripts/block_city.gd")
		var lens_blocks: ArrayMesh = block_city.lamps(panes.mesh(), BLOCK_PLAYER)
		faces = lens_blocks.get_faces()
	for p in faces:
		_glow_vertex(st, p, Color.WHITE)
	var peak := 0.30 * clampf(strength / 4.0, 0.0, 1.0)
	var root := half_length + 0.04
	var near_l := Vector3(-0.68, REVERSE_FAN_UP, root)
	var near_r := Vector3(0.68, REVERSE_FAN_UP, root)
	var mid_l := Vector3(-1.36, REVERSE_FAN_UP, root + 1.7)
	var mid_r := Vector3(1.36, REVERSE_FAN_UP, root + 1.7)
	var far_l := Vector3(-1.64, REVERSE_FAN_UP, root + 4.5)
	var far_r := Vector3(1.64, REVERSE_FAN_UP, root + 4.5)
	var centre := Vector3(0, REVERSE_FAN_UP, root + 0.96)
	var edge := Color(1, 1, 1, 0)
	var rim: Array[Vector3] = [near_l, near_r, mid_r, far_r, far_l, mid_l]
	for i in rim.size():
		_glow_vertex(st, centre, Color(1, 1, 1, peak))
		_glow_vertex(st, rim[i], edge)
		_glow_vertex(st, rim[(i + 1) % rim.size()], edge)
	st.index()
	var mesh := st.commit()
	_reverse_meshes[key] = mesh
	return mesh


## The player's car with what stands on its roof: `_player_bodies` and, for a `roof` load, its triangles
## joined to the body's one surface. The lamps are the car's own.
static func player_meshes(paint: Array, stripes: Array, kind := "player", wing := false,
		rich: bool = rich_road, roof := "") -> Array[ArrayMesh]:
	var bare := _player_bodies(paint, stripes, kind, wing, rich)
	if Tiers.blocks and kind != "player_bike":   # a bicycle is too thin for blocks
		var blocks: GDScript = load("res://scripts/block_city.gd")
		bare = [blocks.vehicle(bare[0], BLOCK_PLAYER, 1, stripes[0]), blocks.lamps(bare[1], BLOCK_PLAYER),
				blocks.lamps(bare[2], BLOCK_PLAYER)] as Array[ArrayMesh]
	if roof == "" or not RoofLoads.fits(kind):
		return bare
	var load_shape := Shape.new()
	RoofLoads.add(load_shape, roof, kind, wing)
	return [_joined(bare[0], load_shape.mesh(true)), bare[1], bare[2]]


## The first surfaces of two meshes as one: `b`'s vertices after `a`'s, its indices moved up by them.
static func _joined(a: ArrayMesh, b: ArrayMesh) -> ArrayMesh:
	var had := a.surface_get_arrays(0)
	var more := b.surface_get_arrays(0)
	var pos: PackedVector3Array = had[Mesh.ARRAY_VERTEX]
	var normal: PackedVector3Array = had[Mesh.ARRAY_NORMAL]
	var colour: PackedColorArray = had[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = had[Mesh.ARRAY_TEX_UV]
	var index: PackedInt32Array = had[Mesh.ARRAY_INDEX]
	var first := pos.size()
	pos.append_array(more[Mesh.ARRAY_VERTEX])
	normal.append_array(more[Mesh.ARRAY_NORMAL])
	colour.append_array(more[Mesh.ARRAY_COLOR])
	uv.append_array(more[Mesh.ARRAY_TEX_UV])
	for i: int in more[Mesh.ARRAY_INDEX]:
		index.append(first + i)
	# The channels the actor material reads, no others (the engine hands back filled-in tangents).
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = pos
	out[Mesh.ARRAY_NORMAL] = normal
	out[Mesh.ARRAY_COLOR] = colour
	out[Mesh.ARRAY_TEX_UV] = uv
	out[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return mesh


## Cars an activity lends that the garage doesn't have: "player_ID" and what gives its meshes [body, headlamps, tail lamps].
## The activity puts its car here itself (rally.gd), so that this script, which the city's bake reads, doesn't load it.
static var lent_bodies: Dictionary[String, Callable] = {}


## Road and garage use the current tier at build time. Car sheets request full detail.
static func _player_bodies(paint: Array, stripes: Array, kind: String, wing: bool,
		rich: bool) -> Array[ArrayMesh]:
	if (rich or kind in ALWAYS_RICH) and has_rich_body(kind):
		# A rich body takes ~30 ms to build on a desktop CPU (several times that on a weak phone),
		# so each (kind, paint, stripes, wing) is built once and kept (audit 18 Dec, PR #1687).
		var key := "%s|%s|%s|%s" % [kind, str(paint), str(stripes), wing]
		if _rich_cache.has(key):
			return _rich_cache[key]
		var detailed: HeroBody = RICH_BODIES[kind].new()
		if REGISTRATIONS.has(kind):
			detailed.registration = REGISTRATIONS[kind]
			detailed.letters = _text_rects(detailed.registration)
		detailed.build(paint, stripes, wing)
		if not _reverse_panes.has(kind):
			_reverse_panes[kind] = detailed.reversing
		var built: Array[ArrayMesh] = [detailed.mesh(true), detailed.heads.mesh(), detailed.tails.mesh()]
		if _rich_cache.size() >= RICH_CACHE_MAX:
			_rich_cache.clear()
		_rich_cache[key] = built
		return built
	if kind == "player_bike":
		return player_bike_meshes(paint, stripes)
	if kind == "player_ogorek":
		return ogorek_meshes()
	if lent_bodies.has(kind):
		return lent_bodies[kind].call()
	if SCULPT.has(kind):
		return _sculpt_meshes(kind, paint, stripes, wing)
	var s := Shape.new()
	var p := spec(kind)
	var classic := kind in ["player", "player_tt"]
	# The Bawarka wears Darek's own livery whatever paint is on the other cars: silver over a deep
	# blue (our own pattern, not any game's), its glow as the silver paint's.
	var blue := fin(Color("#1d3f8f"), HERO, 0.4)
	var sky := fin(Color("#5aa8e6"), HERO, 0.6)
	if kind == "player_bawarka":
		paint = fin(Color("#9aa3ae"), HERO, 1.1)
	var glass_c := Color("#2f3f52")
	_vehicle(s, p, paint, [], fin(glass_c), false)
	var lower := _lower(p)
	var W: float = p["W"]
	var L: float = p["L"]
	var lw := _widths(lower, W)
	var house := PackedVector2Array([Vector2(p["cowl_z"], p["cowl_y"]), Vector2(p["roof_z0"], p["roof_y"]),
			Vector2(p["roof_z1"], p["roof_y"]), Vector2(p["belt_z"], p["belt_y"])])
	var hw := PackedFloat32Array([p["gw0"], p["gw1"], p["gw1"], p["gw0"]])
	var gw1: float = p["gw1"]
	var roof_y: float = p["roof_y"]
	var tail_y: float = p["tail_y"]
	var tail_z: float = L * 0.5 - float(p["tail_in"])
	var r: float = p["r"]
	var trim := fin(TRIM)
	var black := fin(Color("#1c1d21"))
	if classic:
		# Twin stripes, 0.3 m wide either side of the middle: the bonnet, the roof, the tailgate.
		var stripe_x := [Vector2(0.1, 0.4), Vector2(-0.4, -0.1)]
		for face: Array in [s.edge_face(lower, lw, 2), s.edge_face(lower, lw, 4), s.edge_face(lower, lw, 5)]:
			for sx: Vector2 in stripe_x:
				s.pane(face, (sx.x + W) / (2.0 * W), (sx.y + W) / (2.0 * W), 0.0, 1.0, stripes, 0.01)
		var top := s.edge_face(house, hw, 1)
		for sx: Vector2 in stripe_x:
			s.pane(top, (sx.x + gw1) / (2.0 * gw1), (sx.y + gw1) / (2.0 * gw1), 0.0, 1.0, stripes, 0.01)
		var nose := s.edge_face(lower, lw, 1)
		for sx: Vector2 in stripe_x:
			s.pane(nose, (sx.x + W) / (2.0 * W), (sx.y + W) / (2.0 * W), 0.0, 1.0, stripes, 0.01)
		# A roof spoiler over the tailgate (no mirrors: at the 80 m view they'd be one pixel).
		if kind == "player":
			s.box(Vector3(0.0, roof_y - 0.01, p["roof_z1"] + 0.1), Vector3(1.3, 0.06, 0.3), trim)
		else:
			# The coupe's spoiler is a thin lip on the boot lid instead.
			s.box(Vector3(0.0, tail_y + 0.04, tail_z - 0.12), Vector3(1.5, 0.05, 0.22), trim)
			# F 2026-11-27 ("the TT must be there, nice models"): the round arches bulging out of the
			# flanks (a half-ring of paint over each wheel) and the polished round fuel cap.
			var rr: float = float(p["r"]) + 0.1
			var wy0: float = float(p["r"]) * cos(PI / 8.0)
			for z: float in [p["axle_f"], p["axle_r"]]:
				for sgn: float in [-1.0, 1.0]:
					for k in 5:
						var a := lerpf(0.15, PI - 0.15, (k + 0.5) / 5.0)
						s.box(Vector3(sgn * (W + 0.02), wy0 + sin(a) * rr, z + cos(a) * rr), Vector3(0.05, 0.1, 0.16), paint)
			var cap_at := Vector3(W + 0.035, float(p["belt_y"]) - 0.16, float(p["axle_r"]) - 0.05)
			s.box(cap_at, Vector3(0.02, 0.13, 0.13), fin(Color("#d4d7dc")))
	# The bought GT wing: on the hatch over the tailgate's top, on the others over the boot lid;
	# the Bawarka keeps its own wing.
	if wing and kind != "player_bawarka":
		var hatchy := kind in ["player", "player_bolonez", "player_paszat"]
		var wy: float = roof_y + 0.28 if hatchy else tail_y + 0.42
		var wz: float = float(p["roof_z1"]) + 0.02 if hatchy else tail_z - 0.3
		var foot: float = roof_y if hatchy else tail_y
		var span := W * 2.0 + 0.16
		for sgn: float in [-1.0, 1.0]:
			s.box(Vector3(sgn * 0.5, (foot + wy) * 0.5, wz), Vector3(0.07, wy - foot, 0.14), trim)
			s.box(Vector3(sgn * span * 0.5, wy + 0.06, wz), Vector3(0.04, 0.24, 0.5), trim)
		s.box(Vector3(0.0, wy + 0.03, wz), Vector3(span, 0.06, 0.46), stripes)
	# Hub caps over the plain wheels: light retro steel on the hatch and most, black steelies on the
	# Paszat, dark five-spoke race rims on the Bawarka.
	var cap := Color("#d8dadc")
	match kind:
		"player_paszat":
			cap = Color("#232427")
		"player_bawarka":
			cap = Color("#3b3e45")
	var wc := r * cos(PI / 8.0)
	for z: float in [p["axle_f"], p["axle_r"]]:
		for sgn: float in [-1.0, 1.0]:
			var x := sgn * (W + 0.02 + 0.016)
			var ring: Array[Vector3] = []
			var cap_r := r * (0.62 if kind == "player_bawarka" else 0.42)
			for k in 8:
				var a := TAU * (k + 0.5) / 8.0
				ring.append(Vector3(x, wc + sin(a) * cap_r, z + cos(a) * cap_r))
			for k in range(1, 7):
				s.tri(ring[0], ring[k], ring[k + 1], fin(cap), Vector3(sgn, 0, 0))
			if kind == "player_bawarka":
				# The rim's centre nut, so the big rim reads as a wheel and not a disc.
				s.box(Vector3(x + sgn * 0.01, wc, z), Vector3(0.02, 0.09, 0.09), fin(Color("#16171a")))
	var body := s.mesh()
	return [body, _player_heads(kind, lower, lw, W), _player_tails(kind, p, lower, lw, W)]


## The head lamps for `kind`: round octagons on the hatch and the TT, flat panes on the rest (their
## shapes are each car's face).
static func _player_heads(kind: String, lower: PackedVector2Array, lw: PackedFloat32Array, W: float) -> ArrayMesh:
	var heads := Shape.new()
	var face := heads.edge_face(lower, lw, 1)
	if kind in ["player", "player_tt"]:
		for sgn: float in [-1.0, 1.0]:
			var c := Vector3(sgn * 0.6, 0.0, 0.0)
			var c0: Vector3 = face[0]
			var c1: Vector3 = face[1]
			var c2: Vector3 = face[2]
			var c3: Vector3 = face[3]
			var u := (c.x + W) / (2.0 * W)
			var centre: Vector3 = c0.lerp(c1, u).lerp(c3.lerp(c2, u), 0.55)
			var n: Vector3 = (c1 - c0).cross(c3 - c0).normalized()
			if n.dot(Vector3(0, 0, -1)) < 0.0:
				n = -n
			var up := (c3 - c0).normalized()
			var right := Vector3.RIGHT
			var ring: Array[Vector3] = []
			for k in 8:
				var a := TAU * (k + 0.5) / 8.0
				ring.append(centre + n * 0.02 + right * cos(a) * 0.15 + up * sin(a) * 0.15)
			for k in range(1, 7):
				heads.tri(ring[0], ring[k], ring[k + 1], fin(Color.WHITE), n)
		return heads.mesh()
	# [u0, u1, v0, v1] of the left lamp on the nose (the right one mirrored).
	var box: Array = {"player_bolonez": [0.04, 0.3, 0.3, 0.85], "player_paszat": [0.04, 0.3, 0.4, 0.92],
			"player_bawarka": [0.05, 0.28, 0.5, 0.88]}.get(kind, [0.05, 0.27, 0.3, 0.9])
	for mirror: bool in [false, true]:
		var u0: float = 1.0 - float(box[1]) if mirror else float(box[0])
		var u1: float = 1.0 - float(box[0]) if mirror else float(box[1])
		if kind == "player_bawarka":
			# Two lamps a side in one housing (a twin-lamp face, no grille copied).
			var mid := (u0 + u1) * 0.5
			heads.pane(face, u0, mid - 0.01, box[2], box[3], fin(Color.WHITE), 0.02)
			heads.pane(face, mid + 0.01, u1, box[2], box[3], fin(Color.WHITE), 0.02)
		else:
			heads.pane(face, u0, u1, box[2], box[3], fin(Color.WHITE), 0.02)
	return heads.mesh()


## The tail lamps for `kind`, on the back and wrapping over the rear deck so the camera above sees
## them.
static func _player_tails(kind: String, p: Dictionary, lower: PackedVector2Array, lw: PackedFloat32Array, W: float) -> ArrayMesh:
	var tails := Shape.new()
	var back := tails.edge_face(lower, lw, 5)
	var deck := tails.edge_face(lower, lw, 4)
	match kind:
		"player_bolonez", "player_paszat":
			# Tall lamps up the tailgate's sides (a hatch's and an estate's).
			tails.pane(back, 0.02, 0.2, 0.05, 0.9, fin(Color.WHITE), 0.02)
			tails.pane(back, 0.8, 0.98, 0.05, 0.9, fin(Color.WHITE), 0.02)
			tails.pane(deck, 0.02, 0.2, 0.75, 1.0, fin(Color.WHITE), 0.02)
			tails.pane(deck, 0.8, 0.98, 0.75, 1.0, fin(Color.WHITE), 0.02)
		_:
			tails.pane(back, 0.03, 0.3 if kind == "player_bawarka" else 0.26, 0.2, 0.75, fin(Color.WHITE), 0.02)
			tails.pane(back, 0.7 if kind == "player_bawarka" else 0.74, 0.97, 0.2, 0.75, fin(Color.WHITE), 0.02)
			tails.pane(deck, 0.03, 0.26, 0.72, 1.0, fin(Color.WHITE), 0.02)
			tails.pane(deck, 0.74, 0.97, 0.72, 1.0, fin(Color.WHITE), 0.02)
	return tails.mesh()


## How many boxes `tyre_ring` gives.
const TYRE_RING := 8


## A bicycle wheel of the light rider meshes, `d` m across and `w` wide: a ring of TYRE_RING boxes
## [centre, size] (top, bottom, front, back and four corners). A single box a wheel read as a flat
## black slab by the rider's feet from behind the car (31 Dec 2026). The tyre is 0.3 of the radius
## thick: at 0.2 a far wheel broke up into four black sticks.
static func tyre_ring(centre: Vector3, d: float, w: float) -> Array:
	var r := d * 0.5
	var t := r * 0.3
	var out: Array = []
	for sgn: float in [-1.0, 1.0]:
		out.append([centre + Vector3(0, sgn * (r - t * 0.5), 0), Vector3(w, t, r)])
		out.append([centre + Vector3(0, 0, sgn * (r - t * 0.5)), Vector3(w, r, t)])
	for y: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			out.append([centre + Vector3(0, y, z) * r * 0.6, Vector3(w, r * 0.44, r * 0.44)])
	return out


## The coffee run (coffee_run.gd): the player on a ROWERILO city bike, [body, head lamp, tail
## lamp] like the cars (three draw calls, the same material). Facing -Z, the rider's shirt is the
## hero paint (lit from within at night like the car), the helmet the stripes. The bike is drawn
## 1.6x life size: at the 80 m view a true 1.8 m bike is a few pixels, and the joke needs reading.
static func player_bike_meshes(paint: Array, stripes: Array) -> Array[ArrayMesh]:
	var k := 1.6
	var s := Shape.new()
	var tyre := fin(TYRE)
	var cream := fin(Color("#efe6cf"))
	var grey := fin(Color("#8a8d91"))
	var skin := fin(Color("#e2b48c"))
	var jeans := fin(Color("#33415c"))
	var black := fin(Color("#202024"))
	# Wheels: dark discs with light hubs, the cream step-through frame, mudguards, the basket.
	for z: float in [-0.55, 0.55]:
		for q: Array in tyre_ring(Vector3(0, 0.34, z), 0.68, 0.07):
			s.box(q[0] * k, q[1] * k, tyre)
		s.box(Vector3(0, 0.34, z) * k, Vector3(0.09, 0.18, 0.18) * k, grey)
		s.box(Vector3(0, 0.7, z) * k, Vector3(0.12, 0.04, 0.5) * k, cream)
	s.box(Vector3(0, 0.45, 0.0) * k, Vector3(0.07, 0.07, 1.0) * k, cream)
	s.box(Vector3(0, 0.62, -0.42) * k, Vector3(0.07, 0.5, 0.07) * k, cream)
	s.box(Vector3(0, 0.62, 0.2) * k, Vector3(0.07, 0.42, 0.07) * k, cream)
	s.box(Vector3(0, 0.88, -0.66) * k, Vector3(0.4, 0.26, 0.32) * k, grey)
	# A paper cup in the basket (the run's whole point) and the handlebar.
	s.box(Vector3(0.06, 1.06, -0.66) * k, Vector3(0.1, 0.14, 0.1) * k, fin(Color("#f4efe4")))
	s.box(Vector3(0.06, 1.14, -0.66) * k, Vector3(0.11, 0.03, 0.11) * k, fin(Color("#6b4a32")))
	s.box(Vector3(0, 1.02, -0.46) * k, Vector3(0.56, 0.04, 0.05) * k, black)
	s.box(Vector3(0, 0.9, 0.24) * k, Vector3(0.14, 0.05, 0.22) * k, black)
	# The rider: legs on the pedals, the shirt in the car's paint, arms to the bar, a helmet.
	s.box(Vector3(-0.11, 0.66, 0.06) * k, Vector3(0.14, 0.5, 0.16) * k, jeans)
	s.box(Vector3(0.11, 0.62, -0.04) * k, Vector3(0.14, 0.5, 0.16) * k, jeans)
	s.box(Vector3(0, 1.24, 0.12) * k, Vector3(0.44, 0.56, 0.28) * k, paint)
	for x: float in [-0.24, 0.24]:
		s.box(Vector3(x, 1.12, -0.17) * k, Vector3(0.1, 0.1, 0.5) * k, paint)
	s.box(Vector3(0, 1.64, 0.02) * k, Vector3(0.24, 0.24, 0.24) * k, skin)
	s.box(Vector3(0, 1.79, 0.04) * k, Vector3(0.3, 0.12, 0.34) * k, stripes)
	var body := s.mesh()
	var heads := Shape.new()
	heads.box(Vector3(0, 0.92, -0.83) * k, Vector3(0.12, 0.1, 0.04) * k, fin(Color.WHITE))
	var tails := Shape.new()
	tails.box(Vector3(0, 0.74, 0.82) * k, Vector3(0.12, 0.08, 0.04) * k, fin(Color.WHITE))
	return [body, heads.mesh(), tails.mesh()]


static var _ogorek: Array[ArrayMesh] = []


## The sightseeing bus (ogorek.gd), built once: it has one livery, whatever the player's paint is.
static func ogorek_meshes() -> Array[ArrayMesh]:
	if _ogorek.is_empty():
		var parts: Array[Shape] = [Shape.new(), Shape.new(), Shape.new()]
		Ogorek.build(parts[0], parts[1], parts[2], _text_rects(Ogorek.NAME), PixelFont.width(Ogorek.NAME), passengers)
		for part in parts:
			_ogorek.append(part.mesh(true))
	return _ogorek


static var _rival_meshes: Dictionary[int, ArrayMesh] = {}


static func rival_mesh(style: int, rich: bool = rich_road) -> ArrayMesh:
	var key := style * 2 + int(rich)
	if not _rival_meshes.has(key):
		_rival_meshes[key] = _build_rival(style, rich)
	return blocky(_rival_meshes[key])


const SPORT_SIDE_RECESS := 0.034
const SPORT_WING_HALF_DEPTH := 0.20
const SEBA_WING := Vector2(1.95, 1.15)  # z, underside y
const BARTEK_WING := Vector2(1.53, 1.47)


static func rival_profile(style: int) -> Dictionary:
	var p: Dictionary
	match style:
		0:
			p = spec("coupe")
			p.merge({"W": 0.945, "front_inset": 0.045, "rear_inset": 0.025, "gw1": 0.63,
					"roof_y": 1.19, "cowl_z": -0.62, "r": 0.34}, true)
		1:
			p = spec("estate")
			p.merge({"L": 4.7, "W": 0.945, "gw0": 0.84, "gw1": 0.74, "roof_z1": 2.04}, true)
		2:
			p = spec("estate")
			p.merge({"L": 3.4, "W": 0.785, "gw0": 0.745, "gw1": 0.64, "cowl_z": -0.68,
					"roof_z0": -0.20, "roof_z1": 1.42, "belt_z": 1.60, "tail_y": 0.99,
					"axle_f": -1.05, "axle_r": 1.05, "r": 0.29}, true)
		3:
			p = spec("panel van")
			p.merge({"gw0": 0.95, "belt_z": 2.515, "roof_z1": 2.51, "tail_in": 0.07}, true)
		4:
			p = spec("saloon")
			p.merge({"L": 4.8, "W": 0.945, "axle_f": -1.5, "axle_r": 1.48, "belt_z": 1.29,
					"roof_z1": 0.76, "belt_y": 1.14, "tail_y": 1.22, "bump_r": 0.66, "roof_y": 1.51}, true)
		_:
			p = spec("hatch")
			p.merge({"L": 3.9, "W": 0.895, "roof_z1": 1.38, "belt_z": 1.64,
					"roof_y": 1.49, "gw1": 0.72}, true)
	return p


static func rival_signal_anchors(style: int) -> Dictionary:
	var wing := Vector2.ZERO
	if style == 0:
		wing = SEBA_WING
	elif style == 5:
		wing = BARTEK_WING
	var anchors := sport_signal_anchors(rival_profile(style))
	if wing != Vector2.ZERO:
		anchors["high"] = Vector3(0, wing.y + 0.0275, wing.x + SPORT_WING_HALF_DEPTH + 0.012)
	return anchors


static func _build_rival(style: int, rich: bool) -> ArrayMesh:
	var s := Shape.new()
	var p := rival_profile(style)
	var lower := _lower(p)
	var widths := sport_widths(lower, p)
	var house := sport_house(p)
	var hw := sport_house_widths(p)
	var roof := s.edge_face(house, hw, 1)
	match style:
		0:  # Seba's flared coupé
			var purple := fin(Color("#823fd0"))
			sport_body(s, p, purple, fin(Color("#512a79")), fin(GLASS), rich)
			var pink := fin(Color("#ff63dc"))
			for face: Array in [s.edge_face(lower, widths, 2), s.edge_face(lower, widths, 4)]:
				for u: Vector2 in [Vector2(0.28, 0.45), Vector2(0.55, 0.72)]:
					s.pane(face, u.x, u.y, 0.02, 0.98, pink, 0.006)
			for u: Vector2 in [Vector2(0.22, 0.43), Vector2(0.57, 0.78)]:
				s.pane(roof, u.x, u.y, 0.02, 0.98, pink, 0.006)
			sport_wing(s, SEBA_WING.x, 0.90, SEBA_WING.y, 1.9, fin(TRIM), 0.16, pink)
		1:  # Mike's graphite estate and broad roof pod
			var graphite := fin(Color("#535965"))
			sport_body(s, p, graphite, graphite, fin(Color("#141922")), rich)
			s.loft(PackedVector2Array([Vector2(-0.12, 1.465), Vector2(0.22, 1.77),
					Vector2(1.55, 1.77), Vector2(1.96, 1.465)]),
					PackedFloat32Array([0.56, 0.68, 0.63, 0.47]),
					[fin(TRIM), fin(Color("#8a919a")), fin(Color("#3d434e")), null], fin(TRIM))
		2:  # Janusz's short ex-taxi wagon
			var lime := fin(Color("#a9df43"))
			sport_body(s, p, lime, lime, fin(Color("#253328")), rich)
			s.box(Vector3(0, 1.535, 0.10), Vector3(0.62, 0.13, 0.29), fin(TRIM))
			s.quad(Vector3(-0.31, 1.601, -0.045), Vector3(0.31, 1.601, -0.045),
					Vector3(0.31, 1.601, 0.245), Vector3(-0.31, 1.601, 0.245),
					fin(Color("#ffd94a")), Vector3.UP)
			var glass := s.edge_face(house, hw, 2)
			var out := Shape.face_normal(glass)
			var mount := Shape.face_point(glass, Vector2(0.5, 0.50))
			sport_disc(s, mount + out * 0.035, out, 0.24, 0.025,
					fin(Color("#85917f")), fin(TRIM), 0.72, 0.039)
		3:  # Słoik's pickle van
			var white := fin(Color("#f4f3e8"))
			sport_body(s, p, white, white, fin(GLASS), rich)
			var green := fin(Color("#6c9e2d"))
			s.pane_quad(s.side_face(house, hw, 1), Vector2(0.19, 0.12), Vector2(0.90, 1.0),
					Vector2(0.74, 1.0), Vector2(0.19, 0.38), green, 0.006)
			s.pane_quad(s.side_face(house, hw, -1), Vector2(0.19, 0.10), Vector2(0.82, 0.58),
					Vector2(0.82, 0.85), Vector2(0.19, 0.30), green)
			s.pane_quad(roof, Vector2(0.80, 0.82), Vector2(1.0, 0.74),
					Vector2(1.0, 0.90), Vector2(0.80, 0.99), green, 0.006)
			s.box(Vector3(0, 2.456, 0.73), Vector3(1.65, 0.08, 1.90), fin(TRIM))
			for k in 4:
				var x := -0.42 + (k % 2) * 0.84
				var z := 0.27 + int(k >= 2) * 0.85
				var pale := k in [0, 3]
				var jar := fin(Color("#839e32") if pale else Color("#b8a34b"))
				s.box(Vector3(x, 2.643, z), Vector3(0.38, 0.30, 0.38), jar)
				s.box(Vector3(x, 2.813, z), Vector3(0.44, 0.045, 0.44),
						fin(Color("#f1e8c8") if pale else Color("#99b440")))
		4:  # Zbyszek's gold-checkered taxi
			var black := fin(Color("#24252a"))
			sport_body(s, p, black, black, fin(GLASS), rich)
			var gold := fin(Color("#f6bf36"))
			s.box(Vector3(0, float(p["roof_y"]) + 0.12, 0.20), Vector3(0.99, 0.24, 0.35),
					fin(Color("#ffcd42"), LIT_SIGN))
			var shoulder := s.edge_face(lower, widths, 4)
			for side: float in [-1, 1]:
				var x: float = side * (p["W"] - SPORT_SIDE_RECESS + 0.004)
				s.side_rect(x, side, 0.53, 0.82, -1.03, 1.03, fin(Color("#8f6930")))
				for k in 5:
					var y := 0.53 + 0.145 * (k % 2)
					s.side_rect(x + side * 0.003, side, y, y + 0.145, -1.03 + k * 0.412,
							-1.03 + (k + 1) * 0.412, gold)
				var u := Vector2(0.05, 0.19) if side < 0 else Vector2(0.81, 0.95)
				s.pane(shoulder, u.x, u.y, 0.08, 0.48, gold, 0.008)
		_:  # Bartek's bright hatch and roof speaker
			var green := fin(Color("#69e747"))
			var pink := fin(Color("#e738b9"))
			sport_body(s, p, green, green, fin(GLASS), rich)
			s.box(Vector3(0, 1.548, 0.59), Vector3(0.76, 0.12, 0.68), fin(TRIM))
			sport_disc(s, Vector3(0, 1.65, 0.59), Vector3.UP, 0.32, 0.032,
					pink, fin(Color("#523a64")), 0.80, 0.046)
			sport_wing(s, BARTEK_WING.x, 1.03, BARTEK_WING.y, 1.76, pink)
			sport_endplates(s, BARTEK_WING.x, BARTEK_WING.y, 1.76, fin(Color("#ff64cc")))
	return s.mesh(true)


## In a sporting profile W is the lateral limit at the hub. The painted side and
## arch sit 34 mm and 29 mm inboard respectively, with the tyre 12 mm inboard.
static func sport_widths(lower: PackedVector2Array, p: Dictionary) -> PackedFloat32Array:
	var widths := _body_widths(lower, p)
	for i in widths.size():
		widths[i] -= SPORT_SIDE_RECESS
	return widths


static func sport_house(p: Dictionary) -> PackedVector2Array:
	return PackedVector2Array([Vector2(p["cowl_z"], p["cowl_y"]), Vector2(p["roof_z0"], p["roof_y"]),
			Vector2(p["roof_z1"], p["roof_y"]), Vector2(p["belt_z"], p["belt_y"])])


static func sport_house_widths(p: Dictionary) -> PackedFloat32Array:
	return PackedFloat32Array([p["gw0"], p["gw1"], p["gw1"], p["gw0"]])


## Right-hand lamp mounts from the same exterior faces as the body. RaceSignals
## mirrors the paired mounts and keeps the road pools based on the driver's size.
static func sport_signal_anchors(p: Dictionary) -> Dictionary:
	var shape := Shape.new()
	var lower := _lower(p)
	var widths := sport_widths(lower, p)
	var nose := shape.edge_face(lower, widths, 1)
	var back := shape.edge_face(lower, widths, 5)
	var rear_glass := shape.edge_face(sport_house(p), sport_house_widths(p), 2)
	return {
		"head": Shape.face_point(nose, Vector2(0.82, 0.59), 0.022),
		"tail": Shape.face_point(back, Vector2(0.82, 0.37), 0.022),
		"high": Shape.face_point(rear_glass, Vector2(0.50, 0.76), 0.022),
		"front_turn": Shape.face_point(nose, Vector2(0.90, 0.35), 0.022),
		"rear_turn": Shape.face_point(back, Vector2(0.90, 0.23), 0.022),
		"side_turn": Vector3(widths[2] + 0.022, float(p["nose"]) - 0.10,
				lerpf(lower[2].x, lower[3].x, 0.65)),
	}


## A fixed-colour sporting shell. Keep the bumpers and arches inside the body surface
## budget so the details that change the silhouette fit in the same draw.
static func sport_body(s: Shape, p: Dictionary, paint: Array, roof: Array, glass: Array,
		rich: bool, custom_heads := false, custom_tails := false) -> void:
	var trim := fin(TRIM)
	var lower := _lower(p)
	var widths := sport_widths(lower, p)
	s.loft(lower, widths, [trim, paint, paint, paint, paint, paint, trim, null], [])
	_road_lower_sides(s, lower, widths, paint, true, trim)
	var house := sport_house(p)
	var hw := sport_house_widths(p)
	s.loft(house, hw, [paint, roof, paint, null], paint)
	var ws: Vector2 = p["ws_v"]
	s.pane(s.edge_face(house, hw, 0), 0.045, 0.955, ws.x, ws.y, glass, 0.006)
	if p["rear_pane"]:
		s.pane(s.edge_face(house, hw, 2), 0.06, 0.94, 0.06, 0.94, glass, 0.006)
	for side: float in [-1, 1]:
		var face := s.side_face(house, hw, side)
		var split: float = p["bp"]
		var sill: Vector2 = p["sp_v"]
		s.pane(face, 0.04, split - 0.025, sill.x, sill.y, glass, 0.006)
		if p["rear_pane"]:
			s.pane(face, split + 0.025, 0.95, sill.x, sill.y, glass, 0.006)
		var sides := 8 if rich else 6
		var r: float = p["r"]
		var w: float = p["W"]
		for z: float in [p["axle_f"], p["axle_r"]]:
			var y := r * cos(PI / sides)
			if rich:
				s.arch(side * (w - SPORT_SIDE_RECESS + 0.005), side, z, y, r + 0.045, p["sill"], fin(WELL))
			s.wheel(Vector3(side * (w - 0.127), y, z), r, 0.23, sides, side,
					fin(TYRE), fin(HUB), 0, true, 0.62)
	var nose := s.edge_face(lower, widths, 1)
	var back := s.edge_face(lower, widths, 5)
	if not p.get("split_grille", false):
		s.pane(nose, 0.32, 0.68, 0.22, 0.73, fin(GRILLE))
	if not custom_heads:
		for u: Vector2 in [Vector2(0.04, 0.27), Vector2(0.73, 0.96)]:
			s.pane(nose, u.x, u.y, 0.34, 0.84, fin(HEADLIGHT, HEAD_LAMP))
	if not custom_tails:
		for u: Vector2 in [Vector2(0.04, 0.28), Vector2(0.72, 0.96)]:
			s.pane(back, u.x, u.y, 0.18, 0.56, fin(TAIL, TAIL_LAMP))
	if rich:
		s.pane(back, 0.38, 0.62, 0.56, 0.78, fin(PLATE))
		for u: Vector2 in [Vector2(0.08, 0.26), Vector2(0.74, 0.92)]:
			s.pane(nose, u.x, u.y, 0.21, 0.31, trim)


## Two open-ended uprights meet the deck and blade. A raised middle makes an arched profile.
static func sport_wing(s: Shape, z: float, foot: float, blade: float, span: float,
		finish: Array, arch := 0.0, centre_top: Array = []) -> void:
	var half := span * 0.5
	var support := half * 0.58
	for side: float in [-1, 1]:
		var x := side * support
		s.side_rect(x - 0.052, -1, foot, blade, z - 0.08, z + 0.08, finish)
		s.side_rect(x + 0.052, 1, foot, blade, z - 0.08, z + 0.08, finish)
		for end: float in [-1, 1]:
			var edge := z + end * 0.08
			s.quad(Vector3(x - 0.052, foot, edge), Vector3(x + 0.052, foot, edge),
					Vector3(x + 0.052, blade, edge), Vector3(x - 0.052, blade, edge),
					finish, Vector3(0, 0, end))
	var stations := [-half, -support, support, half] if arch > 0.0 else [-half, half]
	for i in stations.size() - 1:
		var a := Vector3(stations[i], blade, z)
		var b := Vector3(stations[i + 1], blade, z)
		var front := Vector3.FORWARD * SPORT_WING_HALF_DEPTH
		var rear := Vector3.BACK * SPORT_WING_HALF_DEPTH
		var top := Vector3.UP * 0.055
		if arch > 0.0 and i == 0:
			a.y -= arch
		elif i == 2:
			b.y -= arch
		if i == 1 and not centre_top.is_empty():
			s.quad(a + front + top, b + front + top, b + rear + top, a + rear + top, centre_top, Vector3.UP)
		else:
			s.quad(a + front + top, b + front + top, b + rear + top, a + rear + top, finish, Vector3.UP)
		s.quad(a + front, b + front, b + front + top, a + front + top, finish, Vector3.FORWARD)
		s.quad(a + rear, b + rear, b + rear + top, a + rear + top, finish, Vector3.BACK)
		s.quad(a + front, b + front, b + rear, a + rear, finish, Vector3.DOWN)
		if i == 0:
			s.quad(a + rear, a + front, a + front + top, a + rear + top, finish, Vector3.LEFT)
		if i == stations.size() - 2:
			s.quad(b + front, b + rear, b + rear + top, b + front + top, finish, Vector3.RIGHT)


## The blade closes the bottom of each endplate.
static func sport_endplates(s: Shape, z: float, blade: float, span: float, finish: Array) -> void:
	for side: float in [-1, 1]:
		var outer := side * (span * 0.5 - 0.003)
		var inset := Vector3(-side * 0.048, 0, 0)
		var front := Vector3(outer, blade + 0.025, z - SPORT_WING_HALF_DEPTH)
		var rear := Vector3(outer, blade + 0.025, z + SPORT_WING_HALF_DEPTH)
		var peak := Vector3(outer, blade + 0.17, z + 0.075)
		s.tri(front, rear, peak, finish, Vector3.RIGHT * side)
		s.tri(front + inset, rear + inset, peak + inset, finish, Vector3.LEFT * side)
		s.quad(front, peak, peak + inset, front + inset, finish, Vector3.UP)
		s.quad(peak, rear, rear + inset, peak + inset, finish, Vector3.UP)


## An octagonal rim with an inset face, used for lamps and speaker cones. A skirt
## extends back into the mounting surface and flares slightly at its base.
static func sport_disc(s: Shape, centre: Vector3, out: Vector3, radius: float, recess: float,
		rim: Array, inset: Array, inner := 0.62, skirt := 0.0) -> void:
	var right := Vector3.RIGHT
	var up := out.cross(right)
	var ring: Array[Vector3] = []
	for i in 8:
		var a := TAU * i / 8.0
		ring.append((right * cos(a) + up * sin(a)) * radius)
	var back := centre - out * recess
	if rim.is_empty():
		inner = 1.0
	else:
		for i in 8:
			var a := ring[i]
			var b := ring[(i + 1) % 8]
			s.quad(centre + a, centre + b, back + b * inner, back + a * inner, rim, out)
			if skirt > 0.0:
				var base := centre - out * skirt
				s.quad(centre + b, centre + a, base + a * 1.05, base + b * 1.05,
						rim, a + b)
	for i in range(1, 7):
		s.tri(back + ring[0] * inner, back + ring[i] * inner, back + ring[i + 1] * inner, inset, out)


## The lower-body profile _vehicle() lofts for spec p (for laying panes on it).
static func _lower(p: Dictionary) -> PackedVector2Array:
	var hl: float = -p["L"] * 0.5
	return PackedVector2Array([Vector2(hl + 0.06, p["sill"]), Vector2(hl, p["bump_f"]),
			Vector2(hl + p["nose_in"], p["nose"]), Vector2(p["cowl_z"], p["cowl_y"]),
			Vector2(p["belt_z"], p["belt_y"]), Vector2(-hl - p["tail_in"], p["tail_y"]),
			Vector2(-hl, p["bump_r"]), Vector2(-hl - 0.06, p["sill"])])


static func _widths(profile: PackedVector2Array, w: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(profile.size())
	out.fill(w)
	return out


static func _body_widths(profile: PackedVector2Array, p: Dictionary) -> PackedFloat32Array:
	var w: float = p["W"]
	if p.has("front_inset"):
		var front: float = w - p["front_inset"]
		var rear: float = w - p["rear_inset"]
		return PackedFloat32Array([front, front, w, w, w, w, rear, rear])
	if p.get("road_pilot", false):
		var front_width := w - 0.25
		var rear_width := w - 0.13
		return PackedFloat32Array([
				lerpf(front_width, w, inverse_lerp(profile[1].x, profile[2].x, profile[0].x)),
				front_width, w, w, w, w, rear_width,
				lerpf(rear_width, w, inverse_lerp(profile[6].x, profile[5].x, profile[7].x))])
	return _widths(profile, w)


## F's ask (2026-11-07): people riding inside the trams and buses. Seated (and now and then
## standing) passengers painted just outside one window band of a vehicle's side face (`face`,
## Shape.side_face; the band from u0 to u1 of its length, the window from v0 to v1 of its height):
## a seat every PASSENGER_PITCH m, taken on about three in four by a hash of `seed` and the seat,
## each a pair of shoulders in a shirt colour, a head and hair; a stander's head sits higher. Not
## lit: at night they are dark shapes against the lit window. Part of the vehicle's own mesh, so
## +0 draw calls; 6 triangles a passenger, ~100 a tram car.
const PASSENGER_PITCH := 0.8
const PASSENGER_SHIRTS := ["#2f3e5c", "#8c2f2f", "#d9d2c0", "#3e5a3a", "#5a5a60", "#c97a2b", "#1f2024", "#7a8fa8",
		"#b54a6a", "#e6e1d3"]
const PASSENGER_SKIN := ["#e2b48c", "#c99a74", "#a77452", "#f0c9a5"]
const PASSENGER_HAIR := ["#2a1f18", "#4a3426", "#8a6a3c", "#bdbab2", "#141414"]


static func passengers(s: Shape, face: Array, u0: float, u1: float, v0: float, v1: float, seed: int, hair_gap := 0.002) -> void:
	var c0: Vector3 = face[0]
	var c1: Vector3 = face[1]
	var c3: Vector3 = face[3]
	var length := c0.distance_to(c1)
	var height := c0.distance_to(c3)
	if length < 0.1 or height < 0.1:
		return
	var seats := int(floorf((u1 - u0) * length / PASSENGER_PITCH))
	var dv := (v1 - v0) / 0.51  # the shares below are of a tram's 0.51 window band
	for k in seats:
		var h := absi(hash(seed * 7919 + k * 104729))
		if h % 4 == 0:
			continue
		var u := u0 + (k + 0.5) * (u1 - u0) / float(seats)
		var hu := 0.2 / length
		var stand := 0.12 * dv if h % 7 == 0 else 0.0
		var shirt := fin(Color(PASSENGER_SHIRTS[(h >> 3) % PASSENGER_SHIRTS.size()]))
		var skin := fin(Color(PASSENGER_SKIN[(h >> 7) % PASSENGER_SKIN.size()]))
		var hair := fin(Color(PASSENGER_HAIR[(h >> 11) % PASSENGER_HAIR.size()]))
		s.pane(face, u - hu, u + hu, v0, v0 + 0.1 * dv + stand, shirt, 0.022)
		var hh := 0.11 / length
		s.pane(face, u - hh, u + hh, v0 + 0.1 * dv + stand, v0 + 0.2 * dv + stand, skin, 0.022)
		s.pane(face, u - hh * 1.1, u + hh * 1.1, v0 + 0.18 * dv + stand, v0 + 0.225 * dv + stand, hair, 0.022 + hair_gap)


## The black mask frames blue-black glass. Fixed windscreen vertices carry a marker for the check.
const TRAM_GLASS := Color("#181d21")
const PANE_BLUE := Color("#1f282f")
const SCREEN_TAG := 0.5


## A 10.5 m CLASSIC car. The trailing cab uses the same nose towards its outer end.
static func tram_mesh(cab: bool, rear := false) -> ArrayMesh:
	return _low_floor_tram(cab, rear, false)


## Both low-floor trams use three meshes. Splitting the middle shell at two recessed folds
## gives the train five visible sections without adding instances.
static func _low_floor_tram(cab: bool, rear: bool, smile: bool) -> ArrayMesh:
	var s := Shape.new()
	var yellow := fin(Color("#f2bf1a"))
	var red := fin(Color("#bf242a"))
	var dark := fin(Color("#242324"))
	var glass := fin(TRAM_GLASS)
	var eave := 3.06 if smile else 3.03
	var crown := 3.38 if smile else 3.33
	var heights := PackedFloat32Array([0.31, 0.48, 0.98, 1.55, 2.99 if smile else 2.63,
			eave, crown - 0.09, crown])
	var widths := PackedFloat32Array([1.12, 1.2, 1.2, 1.2, 1.2, 1.2, 1.13, 0.97])
	var spans := PackedVector2Array([Vector2(-5.25, 5.25)] if cab else [
		Vector2(-5.25, -2.85), Vector2(-2.35, 2.35), Vector2(2.85, 5.25)])
	for i in spans.size():
		var span := spans[i]
		var doors := PackedFloat32Array([-3.57, 2.50] if cab else (
				[span.x + 1.19] if i != 1 else [-1.65, 1.65]))
		var nose := 0.0 if not cab else (1.05 if smile else 0.81)
		var rows: Array[PackedVector2Array] = []
		for j in heights.size():
			var rake := clampf((heights[j] - 0.98) / (eave - 0.98), 0.0, 1.0)
			var tip := span.x - (0.22 if cab and not smile else 0.0)
			tip += 0.14 if j == 0 else 0.0
			tip += rake * (0.60 if smile else 0.80)
			tip += 1.2 - widths[j] if j >= 6 else 0.0
			if not cab:
				tip = span.x
			var w := widths[j]
			var near := span.x + nose + (1.2 - widths[j] if cab and j >= 6 else 0.0)
			rows.append(PackedVector2Array([Vector2(-w * 0.53, tip), Vector2(w * 0.53, tip),
				Vector2(w * 0.89, lerpf(tip, near, 0.41)), Vector2(w, near), Vector2(w, span.y),
				Vector2(-w, span.y), Vector2(-w, near), Vector2(-w * 0.89, lerpf(tip, near, 0.41))]))
		## Only the exposed hull gets faces. The bellows continue the shell across each open rim.
		for j in heights.size() - 1:
			var lo := heights[j]
			var hi := heights[j + 1]
			if j == 2 and smile:
				pass # The side glass continues across this join.
			elif j >= 1 and j <= 4:
				for k: int in [3, 5]:
					var side := 1.0 if k == 3 else -1.0
					_tram_side(s, side, span.x + nose, span.y, heights[2] if smile and j == 3 else lo, hi,
							doors, yellow, glass, j == 3)
			else:
				for k: int in [3, 5]:
					var wall := _tram_face(rows[j], rows[j + 1], k, lo, hi)
					s.pane(wall, 0, 1, 0, 1, dark if j == 0 else red, 0.0)
			if cab:
				_tram_nose(s, _tram_face(rows[j], rows[j + 1], 0, lo, hi), j, 0, rear, smile, yellow, red, glass, dark)
				for k: int in [1, 2, 6, 7]:
					_tram_nose(s, _tram_face(rows[j], rows[j + 1], k, lo, hi), j, k, rear, smile, yellow, red, glass, dark)
		for j: int in [0, heights.size() - 1]:
			var plan := rows[j]
			var out := Vector3.DOWN if j == 0 else Vector3.UP
			var finish := dark if j == 0 else fin(Color("#af5755") if not smile else Color("#cf3533"))
			for k in range(1, plan.size() - 1):
				s.tri(_tram_at(plan[0], heights[j]), _tram_at(plan[k], heights[j]), _tram_at(plan[k + 1], heights[j]), finish, out)
	if cab:
		_tram_fold(s, heights, widths, 5.25, 5.59, dark, true)
		_tram_roof_box(s, 0.78, crown, Vector2(1.38, 2.60), fin(Color("#9b938b")), dark, 0.024)
	else:
		for joint: Vector2 in [Vector2(-5.25, -5.59), Vector2(5.25, 5.59),
				Vector2(-2.85, -2.35), Vector2(2.35, 2.85)]:
			_tram_fold(s, heights, widths, joint.x, joint.y, dark, absf(joint.x) > 5.0)
		_tram_single_arm(s, 0.0, crown, dark, fin(Color("#817b74")))
		for z: float in [-4.0, 4.0]:
			_tram_roof_box(s, z, crown, Vector2(1.22, 1.10), fin(Color("#9b938b")), dark, 0.024)
	for z: float in ([-1.90] if cab else [0.0]):
		s.box(Vector3(0, 0.20, z), Vector3(1.98, 0.36, 1.8), dark, true)
		if not smile:
			_tram_bogie_cover(s, z, yellow, dark)
	for side: float in [-1.0, 1.0]:
		if cab:
			var sign := [Vector3(side * 1.2, 2.31, -2.90), Vector3(side * 1.2, 2.31, -2.54),
				Vector3(side * 1.2, 2.54, -2.54), Vector3(side * 1.2, 2.54, -2.90), Vector3.RIGHT * side]
			_tram_letters(s, sign, "24", Rect2(0.1, 0.12, 0.80, 0.72))
			if not rear:
				var at := Vector3(side * 1.23, 2.56, spans[0].x + (1.00 if smile else 0.77))
				s.box(at, Vector3(0.18, 0.055, 0.08), dark)
				s.box(at + Vector3(side * 0.105, -0.055, 0.0), Vector3(0.075, 0.15, 0.12), dark)
			# The city's red ring, without a letter, on the long panel between the bogie and the second door.
			if not smile:
				var hub := Vector3(side * 1.222, 1.02, 0.45)
				for k in 12:
					var u := Vector3(0, cos(TAU * k / 12.0), sin(TAU * k / 12.0))
					var v := Vector3(0, cos(TAU * (k + 1) / 12.0), sin(TAU * (k + 1) / 12.0))
					s.quad(hub + u * 0.38, hub + v * 0.38, hub + v * 0.29, hub + u * 0.29, red, Vector3.RIGHT * side)
	return s.mesh(true)


## Trim the glazing around the posts while keeping the side sheet and door openings in place.
static func _tram_side(s: Shape, side: float, z0: float, z1: float, y0: float, y1: float,
		doors: PackedFloat32Array, yellow: Array, mask: Array, window: bool) -> void:
	var x := side * 1.2
	var lit := fin(PANE_BLUE, LIT_WINDOW)
	var start := z0
	for door: float in doors:
		var edge := door - 0.60
		_tram_bays(s, side, start, edge, y0, y1, yellow, mask, window)
		var end := door + 0.60
		if y0 < 1.55 or window:
			s.side_rect(x, side, y0, y1, edge, door - 0.016, lit)
			s.side_rect(x, side, y0, y1, door - 0.016, door + 0.016, mask)
			s.side_rect(x, side, y0, y1, door + 0.016, end, lit)
		else:
			s.side_rect(x, side, y0, y1, edge, end, yellow)
		start = end
	_tram_bays(s, side, start, z1, y0, y1, yellow, mask, window)


## Two shapes per seated passenger keep the lit saloon legible within the middle car's budget.
static func _tram_bays(s: Shape, side: float, from: float, to: float, y0: float, y1: float,
		yellow: Array, mask: Array, window: bool) -> void:
	var x := side * 1.2
	if not window:
		s.side_rect(x, side, y0, y1, from, to, yellow)
		return
	# The SMILE's black sheet runs down below its seats; only the windows above them light up.
	if y0 < 1.4:
		s.side_rect(x, side, y0, 1.45, from, to, mask)
		y0 = 1.45
	var count := maxi(1, roundi((to - from) / 1.45))
	var pitch := (to - from) / count
	var lit := fin(PANE_BLUE, LIT_WINDOW)
	for i in count:
		var a := from + i * pitch
		s.side_rect(x, side, y0, y1, a, a + 0.029, mask)
		s.side_rect(x, side, y0, y1, a + 0.029, a + pitch, lit)
		if pitch < 0.86:
			continue
		var z := a + pitch * (0.37 if (roundi(a) + i) % 2 == 0 else 0.64)
		var ink := fin(Color("#33363a") if i % 2 == 0 else Color("#4b3b39"))
		var p := Vector3(x + side * 0.024, y0, z)
		s.quad(p + Vector3(0, 0, -0.22), p + Vector3(0, 0, 0.22),
				p + Vector3(0, 0.26, 0.115), p + Vector3(0, 0.26, -0.115), ink, Vector3.RIGHT * side)
		s.side_rect(p.x, side, y0 + 0.26, y0 + 0.48, z - 0.097, z + 0.097, fin(Color("#29282a")))


## Draw the glazing into the shell and tint its vertices by height. The fixed marker lets
## the geometry check recognise the entire gradient while the lower rear pane glows softly.
static func _windscreen(s: Shape, face: Array, pane: Rect2, base: float, top: float,
		lit := false, lift := 0.0) -> void:
	var first := s.pos.size()
	var finish := fin(PANE_BLUE, LIT_WINDOW, -0.24) if lit else fin(PANE_BLUE, FIXED, SCREEN_TAG)
	s.pane(face, pane.position.x, pane.end.x, pane.position.y, pane.end.y, finish, lift)
	for i in range(first, s.pos.size()):
		var shade := smoothstep(0.5, 1.0, inverse_lerp(base, top, s.pos[i].y))
		s.col[i] = PANE_BLUE.lerp(Color("#8495a1"), shade * 0.42)


## A short blade follows the glass rake and sits clear of the glass surface.
static func _windscreen_wiper(s: Shape, face: Array, u: float, v: float, width: float, rise: float) -> void:
	s.pane_quad(face, Vector2(u, v), Vector2(u + width, v + rise),
			Vector2(u + width, v + rise + 0.045), Vector2(u, v + 0.045),
			fin(Color("#13181c")), 0.024)


## The end glass wraps round the shoulders. The Smile has a yellow arch and a curved chin seam.
static func _tram_nose(s: Shape, face: Array, row: int, k: int, rear: bool, smile: bool,
		yellow: Array, red: Array, glass: Array, dark: Array) -> void:
	var corner := k == 2 or k == 6
	var finish := yellow
	if row == 0 or (row == 1 and corner and not smile):
		finish = dark
	elif row >= 5:
		finish = red
	elif row >= 2 and (not smile or (row < 4 and not corner)):
		finish = glass
	var glazed := finish == glass
	if glazed:
		var left := 0.018 if k in [0, 1, 2] else 0.025
		var right := 0.018 if k in [0, 6, 7] else 0.025
		var v0 := 0.028 if row == 2 else 0.0
		var v1 := 1.0
		if smile and row == 3:
			v1 = 0.97 if k == 0 else 0.91
		elif not smile and row == 4:
			v1 = 0.97
		s.pane(face, 0, left, 0, 1, glass, 0.0)
		s.pane(face, 1.0 - right, 1, 0, 1, glass, 0.0)
		if v0 > 0:
			s.pane(face, left, 1.0 - right, 0, v0, glass, 0.0)
		if v1 < 1:
			s.pane(face, left, 1.0 - right, v1, 1, yellow if smile else glass, 0.0)
		var top := 2.94 if smile else 2.88
		_windscreen(s, face, Rect2(left, v0, 1.0 - left - right, v1 - v0), 0.98, top)
		if row == 2:
			if rear and not corner:
				_windscreen(s, face, Rect2(0.08, 0.15, 0.84, 0.76), 0.98, top, true, 0.024)
			elif not rear and k == 0:
				_windscreen_wiper(s, face, 0.38, 0.19, 0.44, 0.28)
	elif smile and row == 1:
		var left := 0.61 if k == 6 else (0.34 if k == 2 or k == 7 else 0.18)
		var right := 0.61 if k == 2 else (0.34 if k == 1 or k == 6 else 0.18)
		var a := Vector2(0, left)
		var b := Vector2(1, right)
		var c := b + Vector2.DOWN * 0.11
		var d := a + Vector2.DOWN * 0.11
		s.pane_quad(face, Vector2.ZERO, Vector2.RIGHT, b, a, yellow, 0.0)
		s.pane_quad(face, a, b, c, d, dark, 0.0)
		s.pane_quad(face, d, c, Vector2.ONE, Vector2.DOWN, yellow, 0.0)
	else:
		s.pane(face, 0, 1, 0, 1, finish, 0.0)
	if row == 1 and (k == 1 or k == 7):
		var lamp := fin(TAIL, TAIL_LAMP) if rear else fin(HEADLIGHT, HEAD_LAMP)
		s.pane(face, 0.07, 0.93, 0.33, 0.85, dark, 0.024)
		s.pane(face, 0.16, 0.84, 0.43, 0.77 if rear else 0.64, lamp, 0.048)
	if k == 0 and row == 1:
		var lip := Rect2(0.02, 0.0, 0.96, 0.105)
		s.pane(face, lip.position.x, lip.end.x, lip.position.y, lip.end.y, dark, 0.024)
		var seam := fin(Color("#4b4543"))
		s.pane(face, 0.36, 0.64, 0.35, 0.38, seam, 0.024)
		for u: float in [0.36, 0.623]:
			s.pane(face, u, u + 0.017, 0.23, 0.35, seam, 0.024)
	if k == 0 and row == (3 if smile else 4):
		_tram_letters(s, face, "24 CENTRUM", Rect2(0.12, 0.78 if smile else 0.18, 0.76, 0.12 if smile else 0.48))


## Each fold is a closed cross-section through the rubber. Lay ribs into the profile so the
## grey-brown folds continue over the roof with no strips floating above it.
static func _tram_fold(s: Shape, ys: PackedFloat32Array, ws: PackedFloat32Array,
		from: float, to: float, dark: Array, cap: bool) -> void:
	var rim := PackedVector2Array()
	for i: int in [0, 1, 5, 6, 7]:
		rim.append(Vector2(ws[i], ys[i]))
	for i: int in [7, 6, 5, 1, 0]:
		rim.append(Vector2(-ws[i], ys[i]))
	var previous := from
	var inset := 0.0
	var finish := fin(Color("#514a45"))
	var steps := 4 if cap else 6
	for step in steps:
		var z := lerpf(from, to, float(step + 1) / steps)
		var next := 0.135 if step % 2 == 0 else 0.093
		if step == steps - 1:
			next = 0.135 if cap else 0.0
		for i in rim.size():
			var a := rim[i]
			var b := rim[(i + 1) % rim.size()]
			var out := Vector3(b.y - a.y, a.x - b.x, 0.0)
			var p := _tram_fold_point(a, z, next)
			var q := _tram_fold_point(b, z, next)
			s.quad(_tram_fold_point(a, previous, inset), _tram_fold_point(b, previous, inset), q, p, finish, out)
			if cap and step == steps - 1:
				s.tri(Vector3(0, 1.7, z), p, q, dark, Vector3.BACK * signf(to - from))
		previous = z
		inset = next


## Pull a bellows rib inward around the centre of the car body.
static func _tram_fold_point(p: Vector2, z: float, inset: float) -> Vector3:
	return Vector3(p.x * (1.0 - inset), lerpf(p.y, 1.72, inset), z)


## The flattened arch uses a dark contour, a raised yellow cover and four stamped slats.
static func _tram_bogie_cover(s: Shape, z: float, yellow: Array, dark: Array) -> void:
	for side: float in [-1.0, 1.0]:
		var base := Vector3(side * 1.222, 0.49, z)
		for i in 8:
			var a := Vector3(0, sin(PI * i / 8.0) * 0.49, cos(PI * i / 8.0) * 1.01)
			var b := Vector3(0, sin(PI * (i + 1) / 8.0) * 0.49, cos(PI * (i + 1) / 8.0) * 1.01)
			var p := base + a * Vector3(1, 0.91, 0.95) + Vector3(side * 0.024, 0.01, 0)
			var q := base + b * Vector3(1, 0.91, 0.95) + Vector3(side * 0.024, 0.01, 0)
			s.quad(base + a, base + b, q, p, dark, Vector3.RIGHT * side)
			s.tri(base + Vector3(side * 0.024, 0.01, 0), p, q, yellow, Vector3.RIGHT * side)
		s.quad(base + Vector3(0, 0, -1.01), base + Vector3(0, 0, 1.01),
				base + Vector3(side * 0.024, 0.01, 0.9595), base + Vector3(side * 0.024, 0.01, -0.9595), dark, Vector3.DOWN)
		var slat := fin(Color("#b08f24"))
		for i in 4:
			var y := 0.56 + i * 0.077
			var w := 0.77 - i * 0.071
			s.side_rect(side * 1.268, side, y, y + 0.022, z - w, z + w, slat)


## The shared pixel font keeps the amber signs readable without a texture or another material.
static func _tram_letters(s: Shape, face: Array, label: String, ink: Rect2) -> void:
	var unit := ink.size / Vector2(PixelFont.width(label), 7)
	var finish := fin(Color("#ffad39"), LIT_SIGN)
	var outward := Shape.face_normal(face)
	var edge: Vector3 = face[1] - face[0]
	var flip := edge.dot(Vector3.UP.cross(outward)) < 0.0
	for r: Rect2i in _text_rects(label):
		var x := PixelFont.width(label) - r.end.x if flip else r.position.x
		var p := ink.position + Vector2(x, 7 - (r.end.y - PixelFont.BODY)) * unit
		s.pane(face, p.x, p.x + r.size.x * unit.x, p.y, p.y + r.size.y * unit.y, finish, 0.024)


## Amber matrix letters sit on the inset route display. The same pixel font is used on buses.
static func _tram_route(s: Shape, face: Array) -> void:
	const ROUTE := "24 CENTRUM"
	const CELL := Vector2(0.0108, 0.0105)
	var right := 0.5 + PixelFont.width(ROUTE) * CELL.x * 0.5
	var ink := fin(Color("#f0c674"), LIT_SIGN)
	for pixels: Rect2i in _text_rects(ROUTE):
		var u0 := right - pixels.end.x * CELL.x
		var u1 := right - pixels.position.x * CELL.x
		var v0 := 0.918 - (pixels.end.y - PixelFont.BODY) * CELL.y
		var v1 := 0.918 - (pixels.position.y - PixelFont.BODY) * CELL.y
		s.pane(face, u0, u1, v0, v1, ink, 0.030)


## Chamfered plan, starting on the driver's glass, so the rake meets both corners without seams.
static func _tram_plan(w: float, nose: float, rear: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-w + cut, nose), Vector2(w - cut, nose), Vector2(w, nose + cut),
			Vector2(w, rear - cut), Vector2(w - cut, rear), Vector2(-w + cut, rear),
			Vector2(-w, rear - cut), Vector2(-w, nose + cut)])


static func _tram_at(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## A face on consecutive plan stations, including the rake and roof bevel.
static func _tram_face(a: PackedVector2Array, b: PackedVector2Array, k: int, y0: float, y1: float) -> Array:
	var j := (k + 1) % a.size()
	var edge := a[j] - a[k]
	return [_tram_at(a[k], y0), _tram_at(a[j], y0), _tram_at(b[j], y1), _tram_at(b[k], y1),
			Vector3(edge.y, 0, -edge.x)]


static func _tram_band(s: Shape, a: PackedVector2Array, b: PackedVector2Array, y0: float, y1: float, f: Array) -> void:
	for k in a.size():
		var face := _tram_face(a, b, k, y0, y1)
		s.quad(face[0], face[1], face[2], face[3], f, face[4])


## Glass gets one broad sky reflection above a calm dark field. Interpolate vertex colour so the
## transition does not need a shader and both triangles read as the same pane.
static func _tram_glass(s: Shape, face: Array, rect: Rect2, lift: float, f: Array) -> void:
	var v := lerpf(rect.position.y, rect.end.y, 0.77)
	s.pane(face, rect.position.x, rect.end.x, rect.position.y, v, f, lift)
	var start := s.pos.size()
	s.pane(face, rect.position.x, rect.end.x, v, rect.end.y, f, lift)
	var y := Shape.face_point(face, rect.end, lift).y
	var base: Color = f[0]
	for k in range(start, s.pos.size()):
		if is_equal_approx(s.pos[k].y, y):
			s.col[k] = base.lerp(Color("#9bafbe"), 0.52)


## A continuous four-sided frame with short returns to the lower pane. Its edges sit 3.3 cm
## above the insert, so a side-on look still sees a proper recess.
static func _tram_recess(s: Shape, face: Array, rect: Rect2, inset: Vector2, frame: Array, fill: Array,
		sky := false) -> void:
	var inner := Rect2(rect.position + inset, rect.size - inset * 2.0)
	var a := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var b := [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]
	for k in 4:
		var j := (k + 1) % 4
		s.pane_quad(face, a[k], a[j], b[j], b[k], frame, 0.048)
		var lo := Shape.face_point(face, b[k], 0.015)
		var hi := Shape.face_point(face, b[j], 0.015)
		var centre := Shape.face_point(face, inner.get_center(), 0.015)
		s.quad(lo, hi, Shape.face_point(face, b[j], 0.048), Shape.face_point(face, b[k], 0.048),
				frame, centre - (lo + hi) * 0.5)
		s.quad(Shape.face_point(face, a[k]), Shape.face_point(face, a[j]),
				Shape.face_point(face, a[j], 0.048), Shape.face_point(face, a[k], 0.048), frame,
				(Shape.face_point(face, a[k]) + Shape.face_point(face, a[j])) * 0.5 - centre)
	if sky:
		_tram_glass(s, face, inner, 0.015, fill)
	else:
		s.pane(face, inner.position.x, inner.end.x, inner.position.y, inner.end.y, fill, 0.015)


## Door leaves and rubber join sit under the yellow surround, with handrails out near the edges.
static func _tram_door(s: Shape, side: Array, sign_x: float, z: float, z0: float, z1: float, frame: Array, glass: Array) -> void:
	var u := inverse_lerp(z0, z1, z - 0.65)
	var span := 1.30 / (z1 - z0)
	var door := fin(Color("#4b5258"))
	_tram_recess(s, side, Rect2(u, 0.014, span, 0.853), Vector2(0.005, 0.015), frame, door)
	var x := 1.2 * sign_x
	s.side_rect(x + sign_x * 0.030, sign_x, 0.68, 2.70, z - 0.015, z + 0.015, frame)
	var rail := fin(Color("#af9b52"))
	for leaf: float in [-0.3, 0.3]:
		var c := z + leaf
		var g := Rect2(inverse_lerp(z0, z1, c - 0.211), 0.375, 0.422 / (z1 - z0), 0.421)
		_tram_glass(s, side, g, 0.030, glass)
		s.box(Vector3(x + sign_x * 0.044, 1.55, z + leaf * 1.69), Vector3(0.044, 0.74, 0.039), rail, true)


## Low, bevelled equipment casing with broad vent slots visible from the chase view.
static func _tram_roof_box(s: Shape, z: float, y: float, size: Vector2, f: Array, vent: Array, lift := 0.015) -> void:
	var w := size.x * 0.5
	var l := size.y * 0.5
	var box := PackedVector2Array([Vector2(z - l, y), Vector2(z - l + 0.10, y + 0.22),
			Vector2(z + l - 0.10, y + 0.22), Vector2(z + l, y)])
	s.loft(box, PackedFloat32Array([w, w - 0.09, w - 0.09, w]), [f, f, f, null], f)
	for dz: float in [-0.21, 0.0, 0.21]:
		var c := Vector3(0, y + 0.22 + lift, z + dz)
		var u := Vector3.RIGHT * (w - 0.17)
		var v := Vector3.BACK * 0.045
		s.quad(c - u - v, c + u - v, c + u + v, c - u + v, vent, Vector3.UP)


## The current single-arm gear forms a clear angle in profile. The lower fork meets one upper arm.
static func _tram_single_arm(s: Shape, z: float, y: float, finish: Array, shoe: Array) -> void:
	s.box(Vector3(0, y + 0.05, z), Vector3(1.20, 0.13, 1.12), finish)
	var elbow := Vector3(0, y + 0.53, z - 0.50)
	var head := Vector3(0, y + 0.94, z + 0.16)
	for side: float in [-1.0, 1.0]:
		_tram_strut(s, Vector3(side * 0.22, y + 0.11, z + 0.39), elbow, 0.074, finish)
	_tram_strut(s, elbow, head, 0.065, finish)
	s.box(head + Vector3.UP * 0.026, Vector3(1.38, 0.052, 0.106), shoe, true)


## The CLASSIC's single-arm linkage, crosshead and contact shoe stand on two insulated feet.
static func _tram_pantograph(s: Shape, z: float, y: float, dark: Array, grey: Array) -> void:
	s.box(Vector3(0, y + 0.05, z), Vector3(1.30, 0.15, 1.21), dark)
	for x: float in [-0.23, 0.23]:
		var foot := Vector3(x, y + 0.19, z + 0.40)
		var elbow := Vector3(x, y + 0.58, z - 0.49)
		var top := Vector3(x * 0.66, y + 0.91, z + 0.14)
		s.box(foot - Vector3.UP * 0.065, Vector3(0.23, 0.15, 0.28), grey)
		_tram_strut(s, foot, elbow, 0.076, dark)
		_tram_strut(s, elbow, top, 0.046, dark)
	_tram_strut(s, Vector3(0, y + 0.16, z - 0.34), Vector3(0, y + 0.87, z + 0.11), 0.041, dark)
	s.box(Vector3(0, y + 0.92, z + 0.14), Vector3(0.52, 0.055, 0.24), dark, true)
	s.box(Vector3(0, y + 0.97, z + 0.14), Vector3(1.38, 0.065, 0.106), grey, true)


static func _tram_strut(s: Shape, a: Vector3, b: Vector3, width: float, f: Array) -> void:
	var axis := b - a
	s.xform = Transform3D(Basis.looking_at(axis.normalized(), Vector3.RIGHT), (a + b) * 0.5)
	s.box(Vector3.ZERO, Vector3(width, width, axis.length() + width * 0.5), f, true)
	s.xform = Transform3D.IDENTITY


## A pedestrian 1.75 m tall: trousers (palette), shirt (instance paint), skin, hair.
## A rain umbrella over a person (F, 2026-11-19, teaser 2: "model the people with umbrellas"):
## an eight-panel canopy in the instance's shirt colour (PAINT, alternate panels a shade darker,
## a darker underside) on a dark shaft in the right hand, in person_mesh's space. Drawn by
## umbrella_twin's MultiMesh from the people's own instance buffer, only while it rains.
static func umbrella_mesh() -> ArrayMesh:
	if _umbrella != null:
		return _umbrella
	var st := _begin()
	# The stick stands in the raised hand (PERSON "phone_fore", which actor.gdshader's umbrella_up
	# lifts in the rain), and the rim clears a cap.
	var hand := umbrella_hand()
	var top := Vector3(0.14, 2.32, hand.z + 0.02)
	const R := 0.6
	const RIM := 2.1
	box(st, Vector3(hand.x, (hand.y - 0.1 + top.y) * 0.5, hand.z), Vector3(0.035, top.y - hand.y + 0.1, 0.035), Color("#1c1c22"), FIXED)
	for k in 8:
		var a0 := TAU * k / 8.0
		var a1 := TAU * (k + 1) / 8.0
		var p0 := Vector3(top.x + cos(a0) * R, RIM, top.z + sin(a0) * R)
		var p1 := Vector3(top.x + cos(a1) * R, RIM, top.z + sin(a1) * R)
		var n := (p0 - top).cross(p1 - top).normalized()
		if n.y < 0.0:
			n = -n
		var shade := 1.0 if k % 2 == 0 else 0.82
		for face in [1.0, -1.0]:
			var tri: Array[Vector3] = [top, p0, p1]
			var fn: Vector3 = n * face
			if (tri[1] - tri[0]).cross(tri[2] - tri[0]).dot(fn) > 0.0:
				tri = [top, p1, p0]
			var c := Color(shade, shade, shade) if face > 0.0 else Color(0.45, 0.45, 0.45)
			for v in tri:
				st.set_color(c)
				st.set_normal(fn)
				st.set_uv(Vector2(PAINT, 0.0))
				st.add_vertex(v)
	box(st, top + Vector3(0, 0.05, 0), Vector3(0.04, 0.1, 0.04), Color("#1c1c22"), FIXED)
	_umbrella = st.commit()
	return _umbrella


## Where the raised forearm holds the umbrella's stick: the phone forearm's upper end, in the
## standing figure.
static func umbrella_hand() -> Vector3:
	for p: Array in PERSON:
		if p[0] == "phone_fore":
			var at: Vector3 = p[1]
			var size: Vector3 = p[2]
			return at + Vector3(0.0, size.y * 0.5 - 0.04, 0.0)
	return Vector3.ZERO


## A hidden twin of a people MultiMeshInstance3D (already in the tree) that draws umbrella_mesh
## from the same instance buffer: send it the buffer the people get and call `rain_sync`. +1 draw
## call while it rains and people are shown, none otherwise.
static func umbrella_twin(src: MultiMeshInstance3D) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = umbrella_mesh()
	mm.instance_count = src.multimesh.instance_count
	mm.custom_aabb = src.multimesh.custom_aabb
	var mmi := MultiMeshInstance3D.new()
	mmi.name = src.name + "Umbrellas"
	mmi.multimesh = mm
	mmi.material_override = src.material_override
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mmi.visible = false
	src.get_parent().add_child(mmi)
	return mmi


## Keeps an umbrella twin in step with its people: shown when they are and it rains, the same
## visible count and box. Sends `buf` too when given (whenever the people's buffer is sent, rain or
## not, so the umbrellas are in place the moment the rain starts).
static func rain_sync(twin: MultiMeshInstance3D, src: MultiMeshInstance3D, raining: bool, buf := PackedFloat32Array()) -> void:
	if twin == null:
		return
	var on := raining and src.visible and src.is_visible_in_tree()
	if not buf.is_empty():
		InstanceBuffers.send(twin.multimesh.get_rid(), buf)
	twin.multimesh.visible_instance_count = src.multimesh.visible_instance_count
	twin.multimesh.custom_aabb = src.multimesh.custom_aabb
	if twin.visible != on:
		twin.visible = on
		src.set_instance_shader_parameter("umbrella_up", on)


## The pedestrian figure (F 2026-12-22, livelier-places A2; the A1 pilot sheet in PR #1895) as one
## table: name, centre, size, colour, part, UV.y mark, parent row (-1: the body), joint (in the
## figure's rest frame), and whether only the rich figure has it. Faces -z, feet at y 0. Knees and
## elbows (thigh/shin, upper/fore) so it can sit on a bench and hold a phone. A pose turns a row about
## its joint and carries its children with it (person_shape), so every pose keeps every row and the
## walkers' poses share one family mesh (walker_family, shared with the bike-riders thread).
## UV.y marks: +1 / -1 the left / right leg (actor.gdshader swings them); LOOK + bit a row drawn only
## for a figure whose look has that bit, NOT_LOOK + bit a row drawn only without it (person_look).
const SKIN := Color("#d9a47b")
const HAIR := Color("#3b2a20")
const SHOE := Color("#24211f")
const LOOK := 20.0
const NOT_LOOK := 40.0
## The looks (bits of person_look's number, actor.gdshader reads them from INSTANCE_CUSTOM.a / 16).
const LOOK_BAG := 0
const LOOK_PACK := 1
const LOOK_LONG_HAIR := 2
const LOOK_COAT := 3
const LOOK_PHONE := 4
## These only people_models.gd's figure has (Ultra up); the box one passes them by.
const LOOK_CAP := 5
const LOOK_BEANIE := 6
const LOOK_FAIR := 7
const LOOK_FAIR_LONG := 8
const LOOK_SCARF := 9
const LOOKS := 10
const PERSON := [
	["thigh_l", Vector3(-0.1, 0.655, 0), Vector3(0.17, 0.41, 0.2), Color.WHITE, TROUSERS, -1.0, -1, Vector3(-0.1, 0.86, 0), false],
	["shin_l", Vector3(-0.1, 0.235, 0.01), Vector3(0.15, 0.43, 0.18), Color.WHITE, TROUSERS, -1.0, 0, Vector3(-0.1, 0.45, 0), false],
	["thigh_r", Vector3(0.1, 0.655, 0), Vector3(0.17, 0.41, 0.2), Color.WHITE, TROUSERS, 1.0, -1, Vector3(0.1, 0.86, 0), false],
	["shin_r", Vector3(0.1, 0.235, 0.01), Vector3(0.15, 0.43, 0.18), Color.WHITE, TROUSERS, 1.0, 2, Vector3(0.1, 0.45, 0), false],
	["torso", Vector3(0, 1.14, 0), Vector3(0.46, 0.62, 0.27), Color.WHITE, PAINT, 0.0, -1, Vector3(0, 0.86, 0), false],
	["upper_l", Vector3(-0.29, 1.27, 0), Vector3(0.12, 0.3, 0.15), Color.WHITE, PAINT, 0.0, 4, Vector3(-0.29, 1.4, 0), false],
	["fore_l", Vector3(-0.29, 0.98, 0), Vector3(0.11, 0.3, 0.13), Color.WHITE, PAINT, 0.0, 5, Vector3(-0.29, 1.12, 0), false],
	["upper_r", Vector3(0.29, 1.27, 0), Vector3(0.12, 0.3, 0.15), Color.WHITE, PAINT, 0.0, 4, Vector3(0.29, 1.4, 0), false],
	["fore_r", Vector3(0.29, 0.98, 0), Vector3(0.11, 0.3, 0.13), Color.WHITE, PAINT, NOT_LOOK + LOOK_PHONE, 7, Vector3(0.29, 1.12, 0), false],
	["head", Vector3(0, 1.6, -0.01), Vector3(0.24, 0.26, 0.25), SKIN, FIXED, 0.0, 4, Vector3(0, 1.46, 0), false],
	["hair", Vector3(0, 1.72, 0.025), Vector3(0.27, 0.1, 0.28), HAIR, FIXED, 0.0, 9, Vector3(0, 1.46, 0), false],
	# The looks: a tote from the right hand, a flat pack between the shoulder blades, the right
	# forearm up at the ear (a phone; the hanging forearm folds away), long hair, a coat's skirt.
	["bag", Vector3(0.3, 0.7, 0), Vector3(0.1, 0.34, 0.32), Color("#b8563a"), FIXED, LOOK + LOOK_BAG, 8, Vector3(0.29, 1.12, 0), false],
	["pack", Vector3(0, 1.16, 0.2), Vector3(0.32, 0.42, 0.16), Color("#3f5f6b"), FIXED, LOOK + LOOK_PACK, 4, Vector3(0, 0.86, 0), false],
	["phone_fore", Vector3(0.22, 1.32, -0.08), Vector3(0.11, 0.3, 0.13), Color.WHITE, PAINT, LOOK + LOOK_PHONE, 7, Vector3(0.29, 1.12, 0), false],
	["long_hair", Vector3(0, 1.5, 0.12), Vector3(0.28, 0.36, 0.08), HAIR, FIXED, LOOK + LOOK_LONG_HAIR, 9, Vector3(0, 1.46, 0), true],
	["coat", Vector3(0, 0.7, 0.0), Vector3(0.44, 0.34, 0.28), Color.WHITE, PAINT, LOOK + LOOK_COAT, 4, Vector3(0, 0.86, 0), true],
	# Shoes: a dark sole and toe (rich only).
	["shoe_l", Vector3(-0.1, 0.035, -0.04), Vector3(0.16, 0.07, 0.28), SHOE, FIXED, -1.0, 1, Vector3(-0.1, 0.45, 0), true],
	["shoe_r", Vector3(0.1, 0.035, -0.04), Vector3(0.16, 0.07, 0.28), SHOE, FIXED, 1.0, 3, Vector3(0.1, 0.45, 0), true],
]
## Hip height (the upper body turns about it).
const PERSON_HIP := Vector3(0, 0.86, 0)
## The walkers' dive poses (Astra 6.3 reactions plan 2.2, Opus review: discrete poses, no shader
## blend): per row [x, y, z] degrees about its joint (children follow); "upper" leans the whole upper
## body about the hip, "drop" lowers the whole figure (m). Feet stay the origin for an upright figure.
const PERSON_LEAP := {"thigh_r": Vector3(80, 0, 0), "thigh_l": Vector3(-40, 0, 0), "upper_l": Vector3(40, 0, -115),
		"upper_r": Vector3(55, 0, 100), "upper": Vector3(-25, 0, 0)}
const PERSON_CATCH := {"thigh_l": Vector3(84, 0, 6), "thigh_r": Vector3(70, 0, -8), "upper_l": Vector3(-55, 0, -12),
		"upper_r": Vector3(105, 0, 25), "upper": Vector3(8, 0, 0), "drop": 0.68}
## Sitting on a seat at 0.45 m: thighs forward, shins down, hands on the knees.
const PERSON_SIT := {"thigh_l": Vector3(90, 0, -3), "thigh_r": Vector3(90, 0, 3), "shin_l": Vector3(-90, 0, 0), "shin_r": Vector3(-90, 0, 0),
		"upper_l": Vector3(20, 0, 0), "upper_r": Vector3(20, 0, 0), "fore_l": Vector3(50, 0, 0), "fore_r": Vector3(50, 0, 0), "drop": 0.41}
## The A1 sheet's poses (game/tools/people_sheet.gd); looks go in the same dictionary as names.
const PILOT_POSES := {
	"walk": {},
	"wait": {"upper_l": Vector3(0, 0, -5), "upper_r": Vector3(0, 0, 5), "fore_l": Vector3(25, 0, 0), "fore_r": Vector3(25, 0, 0),
		"thigh_l": Vector3(0, 0, -4), "thigh_r": Vector3(0, 0, 4)},
	"phone": {"phone": true, "head": Vector3(-15, 0, 0)},
	"shopper": {"bag": true, "upper_r": Vector3(0, 0, 8)},
	"backpack": {"pack": true, "upper_l": Vector3(-8, 0, 0), "upper_r": Vector3(-8, 0, 0), "fore_l": Vector3(35, 0, 0), "fore_r": Vector3(35, 0, 0)},
	"sit": PERSON_SIT,
}
## A look row's name in a sheet pose dictionary, by bit.
const LOOK_NAMES := ["bag", "pack", "long_hair", "coat", "phone"]


## The figure in `pose` as a Shape. `rich` false leaves out the rich-only rows (shoes, long hair, the
## coat). A look row is always built and marked for the shader (the game picks the look per person)
## unless `pose` names looks (the sheet), which then folds away the rows the figure doesn't have.
static func person_shape(pose := {}, rich := true, static_clothes := false) -> Shape:
	var s := Shape.new()
	var root := Transform3D(Basis.IDENTITY, Vector3(0, -float(pose.get("drop", 0.0)), 0))
	var upper := _about(PERSON_HIP, pose.get("upper", Vector3.ZERO))
	var sheet := false
	for n: String in LOOK_NAMES:
		sheet = sheet or pose.has(n)
	var xf: Array[Transform3D] = []
	for p: Array in PERSON:
		var parent: Transform3D = root if int(p[6]) < 0 else xf[int(p[6])]
		if p[0] == "torso":
			parent = root * upper
		var turn: Variant = pose.get(p[0], Vector3.ZERO)
		var x := parent * _about(p[7], turn if turn is Vector3 else Vector3.ZERO)
		xf.append(x)
		if p[8] and not rich or static_clothes and str(p[0]).begins_with("shoe"):
			continue
		var mark: float = p[5]
		var shown := true
		if sheet and mark > LOOK - 0.5:
			var bit := int(roundf(mark - (NOT_LOOK if mark > NOT_LOOK - 0.5 else LOOK)))
			shown = bool(pose.get(LOOK_NAMES[bit], false)) == (mark < NOT_LOOK - 0.5)
			mark = 0.0
		s.xform = x
		if not shown:
			s.hide(p[1])
		if static_clothes and p[0] == "coat":
			s.box(Vector3(0, 0.655, 0.02), Vector3(0.41, 0.335, 0.38), fin(p[3], p[4], mark))
		else:
			s.box(p[1], p[2], fin(p[3], p[4], mark))
		s.show()
	s.xform = Transform3D.IDENTITY
	return s


## A turn of `deg` (x, then y, then z degrees) about point `at`.
static func _about(at: Vector3, deg: Vector3) -> Transform3D:
	if deg == Vector3.ZERO:
		return Transform3D.IDENTITY
	var b := Basis.from_euler(Vector3(deg_to_rad(deg.x), deg_to_rad(deg.y), deg_to_rad(deg.z)), EULER_ORDER_XYZ)
	return Transform3D(Basis.IDENTITY, at) * Transform3D(b, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -at)


## A person's look as the number actor.gdshader reads (INSTANCE_CUSTOM.a's 16s): one per person,
## from `key` alone (no shared RNG drawn), so a person keeps his look and the walkers' draws stay
## as they were. About 15 % carry a tote, 12 % a pack, 10 % are on the phone, 35 % have long hair,
## 30 % (55 % in winter) wear a coat; caps, beanies, fair hair and scarves come on top.
static func person_look(key: int, winter := false) -> int:
	var h := hash(key * 2654435761 + 97)
	var bag := h % 100
	var look := 0
	if bag < 15:
		look |= 1 << LOOK_BAG
	elif bag < 27:
		look |= 1 << LOOK_PACK
	if (h / 100) % 100 < 10:
		look |= 1 << LOOK_PHONE
	if (h / 10000) % 100 < 35:
		look |= 1 << LOOK_LONG_HAIR
	if (h / 1000000) % 100 < (55 if winter else 30):
		look |= 1 << LOOK_COAT
	# On the head, the hair's colour and round the neck: a second number, so the five above stay as they were.
	h = hash(key * 104729 + 41)
	if h % 100 < 14:
		look |= 1 << LOOK_CAP
	elif h % 100 < (45 if winter else 26):
		look |= 1 << LOOK_BEANIE
	if (h / 100) % 100 < 35:
		look |= 1 << (LOOK_FAIR_LONG if look & 1 << LOOK_LONG_HAIR else LOOK_FAIR)
	if (h / 10000) % 100 < (45 if winter else 18):
		look |= 1 << LOOK_SCARF
	return look


## The walkers' mesh (pedestrians.gd): a family of the figure walking (shapes 0 and 1: a walker's
## own alpha 0..1 rounds to either), leaping and catching his fall (shapes 2, 3; pedestrians.gd
## pose_alpha picks them during a dive). The same look as person_mesh by construction.
static func walker_family() -> ArrayMesh:
	return figure(family([person_shape(), person_shape(), person_shape(PERSON_LEAP), person_shape(PERSON_CATCH)]), "walker")


## Everyone else's figure (crowds, stops, trains, clubs...): the same figure standing; its looks
## follow the instance's alpha like the walkers' (none below 16).
static func person_mesh() -> ArrayMesh:
	return figure(person_shape().mesh(), "person")


## Names a light figure's mesh for figure_detail.gd, which draws the detailed one of that name in its
## place from High up.
static func figure(mesh: ArrayMesh, what: String) -> ArrayMesh:
	mesh.set_meta("figure", what)
	return mesh


## The A1 sheet's figure: simple or rich in a PILOT_POSES pose (looks folded as the pose says).
static func person_v2(rich: bool, pose := {}) -> ArrayMesh:
	var p := pose.duplicate()
	for n: String in LOOK_NAMES:
		if not p.has(n):
			p[n] = false
	return person_shape(p, rich).mesh()


# --- C1b v2: the sculpted shop cars (F 2026-11-27: "boring; model them like the real cars, the way
# GTA copies them") --------------------------------------------------------------------------------
# Each car is a table of cross-sections along its length (front at -Z): the lower body's
# [z, bottom y, shoulder y, crown y, half-width] (`lower`; the ring is the bottom edge, the widest
# point, the shoulder and the crown, so the nose and tail taper in plan and the arches bulge), and
# the glasshouse's [z, base y, roof y, base half-width, roof half-width, kind] (`house`; `kind`
# colours the piece to the next section: "ws" windscreen, "win" side glass under the roof, "pil" a
# painted pillar, "rq" a painted quarter with the roof, "rw" a rear window with painted sides,
# "rwg" glass all round). `shape` = [bottom inset, widest point's height share, shoulder inset,
# roof crown]. Decals hug the body (`_decal`), so liveries, strips and badges-without-badges follow
# its curves. Every car stays one body mesh plus the two lamp meshes (+0 draw calls).

## Unlike a closed glasshouse the roadster frame is built separately.
## Both the exterior kit and the driver's view use these passenger-side corners.
const MJATA_FOOT := Vector3(0.8, 0.82, -0.36)
const MJATA_HEADER := Vector3(0.7, 1.16, -0.02)

## The shop cars' tables (see above). Wheels: [front axle z, rear axle z, radius, tyre width].
const SCULPT := {
	# v6 (F 2026-11-27, "the TT is modelled badly", "the shape is all different", photos of an 8J;
	# numbers from an art-director comparison with them): the
	# 8J coupe: 4.18 m, a 2.47 m wheelbase, a long low bonnet, a raked windscreen, a flat roof arc
	# falling as a fastback to a short high tail, a hard shoulder line, flared arches.
	"player_tt": {
		"shape": [0.9, 0.6, 0.88, 0.08], "wheels": [-1.19, 1.28, 0.34, 0.25],
		"lower": [[-2.09, 0.22, 0.66, 0.69, 0.56], [-2.03, 0.18, 0.7, 0.74, 0.63], [-1.85, 0.16, 0.76, 0.81, 0.85],
				[-1.5, 0.16, 0.82, 0.87, 0.89], [-1.19, 0.16, 0.85, 0.9, 0.9], [-0.82, 0.16, 0.91, 0.94, 0.88],
				[-0.1, 0.16, 0.93, 0.96, 0.87], [0.6, 0.16, 0.95, 0.98, 0.87], [1.28, 0.16, 0.97, 1.0, 0.9],
				[1.62, 0.18, 0.98, 1.01, 0.89], [1.92, 0.2, 0.97, 1.0, 0.84], [2.09, 0.3, 0.87, 0.89, 0.68]],
		"house": [[-0.82, 0.92, 0.92, 0.72, 0.72, "ws"], [-0.42, 0.92, 1.11, 0.74, 0.63, "ws"], [-0.1, 0.93, 1.23, 0.74, 0.58, "win"],
				[0.28, 0.94, 1.27, 0.74, 0.58, "win"], [0.8, 0.95, 1.22, 0.72, 0.56, "rw"], [1.25, 0.96, 1.08, 0.69, 0.54, "rw"],
				[1.62, 0.99, 0.99, 0.6, 0.6, ""]]},
	# v3: the Caro's real 2.51 m wheelbase and long rear overhang, narrow (0.83) on a track tucked
	# 9 cm inside the body (`wheels`' fifth value), lower belt and roof, the small third window.
	"player_bolonez": {
		"shape": [0.97, 0.42, 0.96, 0.02], "wheels": [-1.36, 1.15, 0.29, 0.2, 0.09],
		"lower": [[-2.17, 0.31, 0.74, 0.78, 0.81], [-2.02, 0.3, 0.78, 0.8, 0.83], [-1.36, 0.3, 0.85, 0.86, 0.83],
				[-0.55, 0.3, 0.92, 0.93, 0.83], [0.5, 0.3, 0.95, 0.96, 0.83], [1.15, 0.3, 0.96, 0.97, 0.83],
				[1.98, 0.32, 0.97, 0.98, 0.83], [2.17, 0.36, 0.95, 0.97, 0.81]],
		"house": [[-0.55, 0.93, 0.93, 0.8, 0.8, "ws"], [-0.02, 0.94, 1.41, 0.78, 0.68, "win"], [0.42, 0.95, 1.42, 0.79, 0.68, "pil"],
				[0.52, 0.95, 1.42, 0.79, 0.68, "win"], [0.92, 0.96, 1.41, 0.8, 0.68, "pil"], [1.0, 0.96, 1.41, 0.8, 0.68, "win"],
				[1.2, 0.97, 1.38, 0.8, 0.68, "rw"], [1.98, 0.98, 0.98, 0.81, 0.81, ""]]},
	# v3: the B5's 4.67 m and long nose, a blunt face, one bowed roof arc.
	"player_paszat": {
		"shape": [0.93, 0.5, 0.9, 0.04], "wheels": [-1.385, 1.318, 0.32, 0.22],
		"lower": [[-2.335, 0.3, 0.66, 0.7, 0.78], [-2.2, 0.24, 0.74, 0.77, 0.86], [-1.85, 0.23, 0.8, 0.82, 0.88],
				[-1.385, 0.23, 0.85, 0.86, 0.89], [-0.95, 0.23, 0.9, 0.91, 0.88], [0.3, 0.23, 0.95, 0.96, 0.88],
				[1.318, 0.23, 0.97, 0.98, 0.89], [1.95, 0.25, 0.97, 0.98, 0.88], [2.25, 0.29, 0.96, 0.97, 0.86],
				[2.335, 0.33, 0.92, 0.94, 0.82]],
		"house": [[-0.95, 0.92, 0.92, 0.84, 0.84, "ws"], [-0.33, 0.94, 1.38, 0.83, 0.68, "win"], [0.25, 0.96, 1.47, 0.84, 0.69, "pil"],
				[0.33, 0.96, 1.47, 0.84, 0.69, "win"], [1.05, 0.97, 1.46, 0.84, 0.69, "pil"], [1.13, 0.97, 1.455, 0.84, 0.69, "win"],
				[1.95, 0.97, 1.38, 0.84, 0.67, "rw"], [2.23, 0.97, 0.98, 0.84, 0.8, ""]]},
	# v3: the A80's bubble cabin moved forward with the hatch glass almost to the tail, the long
	# overhangs, a rounder nose, the coke-bottle plan (0.91 front arch, 0.86 door, 0.95 haunch).
	# v3: an upright three-box coupe again (the E46's 1.0 m roof and flat boot), the short front
	# overhang, square flares over both axles.
	"player_bawarka": {
		"shape": [0.95, 0.45, 0.92, 0.03], "wheels": [-1.47, 1.26, 0.36, 0.3],
		"lower": [[-2.25, 0.15, 0.62, 0.66, 0.86], [-2.12, 0.14, 0.68, 0.71, 0.95], [-1.85, 0.14, 0.74, 0.76, 1.0],
				[-1.47, 0.14, 0.78, 0.8, 1.0], [-1.1, 0.14, 0.82, 0.84, 0.99], [-0.82, 0.14, 0.86, 0.88, 0.92],
				[0.4, 0.14, 0.9, 0.92, 0.92], [0.9, 0.14, 0.94, 0.95, 0.99], [1.26, 0.14, 0.96, 0.97, 1.0],
				[1.62, 0.16, 0.97, 0.98, 1.0], [2.12, 0.22, 0.97, 0.98, 0.93], [2.25, 0.28, 0.92, 0.94, 0.86]],
		"house": [[-0.82, 0.9, 0.9, 0.84, 0.84, "ws"], [-0.2, 0.92, 1.29, 0.82, 0.62, "win"], [0.3, 0.93, 1.31, 0.83, 0.62, "win"],
				[0.8, 0.94, 1.3, 0.84, 0.62, "rq"], [0.95, 0.95, 1.27, 0.85, 0.62, "rw"], [1.47, 0.97, 0.97, 0.86, 0.86, ""]]},
	# Candidates from F's photos (2026-11-27; F picks up to six for the shop). Parodies, no badges.
	# Lambordżini Mruczelago: a 4.6 m wedge, cab forward, the long engine deck, scoops, a wing.
	"player_mruczelago": {
		"shape": [0.92, 0.5, 0.9, 0.03], "wheels": [-1.25, 1.415, 0.33, 0.32],
		"lower": [[-2.29, 0.2, 0.4, 0.42, 0.72], [-2.16, 0.14, 0.46, 0.47, 0.88], [-1.75, 0.12, 0.6, 0.59, 0.97],
				[-1.25, 0.12, 0.74, 0.72, 0.99], [-0.95, 0.12, 0.8, 0.79, 0.97], [-0.3, 0.12, 0.84, 0.85, 0.95],
				[0.5, 0.12, 0.87, 0.88, 0.98], [1.0, 0.12, 0.89, 0.9, 1.02], [1.415, 0.12, 0.9, 0.91, 1.03],
				[1.85, 0.15, 0.9, 0.91, 1.01], [2.17, 0.22, 0.88, 0.89, 0.95], [2.29, 0.32, 0.82, 0.84, 0.86]],
		"house": [[-0.95, 0.79, 0.79, 0.84, 0.84, "ws"], [-0.1, 0.84, 1.1, 0.8, 0.6, "win"], [0.3, 0.85, 1.1, 0.8, 0.6, "rq"],
				[0.55, 0.86, 1.07, 0.82, 0.56, "rw"], [1.3, 0.89, 0.98, 0.86, 0.5, "rw"], [1.95, 0.89, 0.89, 0.6, 0.6, ""]]},
	# Porsza 911 Kaczy Ogon: the classic rear-engined coupe (a backdated one), the front wings
	# standing above the bonnet with round lamps, one arc from the windscreen to the ducktail.
	"player_porsza": {
		"shape": [0.9, 0.5, 0.9, 0.06], "wheels": [-1.26, 1.01, 0.31, 0.26],
		"lower": [[-2.08, 0.3, 0.46, 0.42, 0.62], [-1.98, 0.22, 0.66, 0.5, 0.76], [-1.8, 0.2, 0.72, 0.58, 0.78],
				[-1.26, 0.2, 0.76, 0.68, 0.8], [-0.9, 0.2, 0.8, 0.78, 0.77], [-0.7, 0.2, 0.83, 0.84, 0.76],
				[0.3, 0.2, 0.86, 0.87, 0.76], [0.7, 0.2, 0.86, 0.87, 0.87], [1.01, 0.2, 0.85, 0.85, 0.94],
				[1.45, 0.22, 0.8, 0.78, 0.93], [1.85, 0.26, 0.72, 0.7, 0.83], [2.08, 0.32, 0.62, 0.62, 0.7]],
		"house": [[-0.7, 0.83, 0.83, 0.66, 0.66, "ws"], [-0.18, 0.85, 1.24, 0.66, 0.53, "win"], [0.1, 0.86, 1.26, 0.66, 0.53, "win"],
				[0.7, 0.86, 1.17, 0.66, 0.53, "rw"], [1.2, 0.82, 0.98, 0.66, 0.53, "rq"], [1.72, 0.73, 0.78, 0.62, 0.56, "rq"],
				[1.95, 0.65, 0.94, 0.68, 0.68, "rq"], [2.0, 0.64, 0.64, 0.68, 0.68, ""]]},
	# Tojota GieR 86: a long bonnet, the cabin set back, a short fastback deck with a lip.
	"player_gr86": {
		"shape": [0.9, 0.5, 0.88, 0.05], "wheels": [-1.29, 1.28, 0.33, 0.25],
		"lower": [[-2.13, 0.22, 0.5, 0.56, 0.74], [-2.03, 0.17, 0.6, 0.65, 0.86], [-1.75, 0.16, 0.68, 0.72, 0.9],
				[-1.29, 0.16, 0.74, 0.78, 0.92], [-0.7, 0.16, 0.8, 0.83, 0.88], [0.3, 0.16, 0.86, 0.88, 0.87],
				[1.0, 0.16, 0.9, 0.92, 0.91], [1.28, 0.16, 0.91, 0.93, 0.93], [1.7, 0.18, 0.93, 0.95, 0.91],
				[2.03, 0.24, 0.98, 1.0, 0.87], [2.13, 0.3, 0.9, 0.92, 0.8]],
		"house": [[-0.55, 0.84, 0.84, 0.8, 0.8, "ws"], [0.08, 0.85, 1.24, 0.77, 0.58, "win"], [0.35, 0.86, 1.27, 0.77, 0.57, "win"],
				[0.75, 0.88, 1.23, 0.78, 0.58, "rq"], [0.95, 0.89, 1.17, 0.79, 0.6, "rw"], [1.72, 0.93, 0.93, 0.8, 0.8, ""]]},
	# Kadilak Bruhem: the 5.6 m American land yacht, three boxes, a formal vinyl roof, chrome.
	"player_kadilak": {
		"shape": [0.98, 0.5, 0.97, 0.01], "wheels": [-1.7, 1.37, 0.34, 0.24],
		"lower": [[-2.8, 0.3, 0.82, 0.85, 0.92], [-2.7, 0.26, 0.88, 0.9, 0.96], [-1.7, 0.26, 0.94, 0.95, 0.97],
				[-0.75, 0.26, 0.98, 0.99, 0.97], [0.5, 0.26, 1.0, 1.01, 0.97], [1.37, 0.26, 1.0, 1.01, 0.97],
				[2.6, 0.28, 1.01, 0.97, 0.97], [2.8, 0.32, 0.97, 0.93, 0.95]],
		"house": [[-0.95, 0.98, 0.98, 0.92, 0.92, "ws"], [-0.42, 1.0, 1.42, 0.88, 0.78, "win"], [0.3, 1.0, 1.44, 0.88, 0.78, "pil"],
				[0.4, 1.0, 1.44, 0.88, 0.78, "win"], [1.0, 1.01, 1.44, 0.88, 0.78, "rq"], [1.42, 1.01, 1.41, 0.88, 0.78, "rw"],
				[1.62, 1.01, 1.01, 0.9, 0.9, ""]]},
	# Original late-1930s reel saloon. The cabin starts behind the long bonnet.
	"player_saloon30": {
		"shape": [0.91, 0.50, 0.92, 0.07], "wheels": [-1.40, 1.32, 0.365, 0.14], "track": 1.41,
		"lower": [[-2.20, 0.31, 0.92, 0.995, 0.31], [-2.06, 0.29, 0.96, 1.02, 0.35],
				[-1.40, 0.28, 0.97, 1.04, 0.38], [-0.92, 0.27, 0.99, 1.06, 0.47],
				[-0.66, 0.26, 1.00, 1.065, 0.57], [-0.44, 0.26, 1.02, 1.06, 0.62],
				[0.25, 0.26, 1.03, 1.07, 0.65], [0.95, 0.26, 1.03, 1.07, 0.64],
				[1.46, 0.28, 0.97, 1.03, 0.61], [1.82, 0.30, 0.84, 0.90, 0.56],
				[2.08, 0.35, 0.65, 0.73, 0.43]],
		"house": [[-0.66, 1.01, 1.01, 0.52, 0.52, "ws"], [-0.51, 1.03, 1.45, 0.57, 0.52, "pil"],
				[-0.39, 1.04, 1.51, 0.59, 0.53, "win"], [0.20, 1.04, 1.54, 0.62, 0.55, "pil"],
				[0.29, 1.04, 1.54, 0.62, 0.55, "win"], [0.91, 1.04, 1.51, 0.60, 0.52, "rq"],
				[1.16, 1.04, 1.43, 0.58, 0.47, "rw"], [1.52, 0.97, 1.21, 0.56, 0.37, "rq"],
				[1.90, 0.80, 0.83, 0.40, 0.26, ""]]},
	# Madża Mjata (F 2026-11-27 "where is the MX-5 cabrio"): the first small roadster, roof down:
	# 3.97 m, a 2.27 m wheelbase, low round nose, the cockpit open behind a framed windscreen
	# (the kit builds it, so no glasshouse here).
	"player_mjata": {
		"shape": [0.9, 0.5, 0.86, 0.04], "wheels": [-1.15, 1.11, 0.29, 0.21],
		"lower": [[-1.985, 0.3, 0.48, 0.5, 0.66], [-1.88, 0.22, 0.58, 0.61, 0.8], [-1.55, 0.2, 0.66, 0.68, 0.84],
				[-1.15, 0.2, 0.71, 0.73, 0.85], [-0.75, 0.2, 0.75, 0.77, 0.83], [-0.35, 0.2, 0.79, 0.81, 0.82],
				[0.4, 0.2, 0.83, 0.85, 0.82], [0.85, 0.2, 0.85, 0.86, 0.84], [1.11, 0.2, 0.86, 0.87, 0.85],
				[1.6, 0.22, 0.87, 0.88, 0.83], [1.88, 0.28, 0.86, 0.87, 0.79], [1.985, 0.34, 0.79, 0.81, 0.74]],
		"house": []},
}


## The lower body's half ring at section `st` (bottom, widest, shoulder, crown) as (x, y).
static func _ring(st: Array, shape: Array) -> Array[Vector2]:
	var w: float = st[4]
	var yb: float = st[1]
	var ys: float = st[2]
	return [Vector2(w * float(shape[0]), yb), Vector2(w, lerpf(yb, ys, float(shape[1]))), Vector2(w * float(shape[2]), ys),
			Vector2(0.0, float(st[3]))]


## The half-width of the ring at height `y` (0 above the crown, the bottom's below it).
static func _ring_x(ring: Array[Vector2], y: float) -> float:
	if y <= ring[0].y:
		return ring[0].x
	for k in ring.size() - 1:
		var a := ring[k]
		var b := ring[k + 1]
		if y <= b.y or k == ring.size() - 2:
			return lerpf(a.x, b.x, clampf((y - a.y) / maxf(b.y - a.y, 0.001), 0.0, 1.0))
	return 0.0


## The body's side at (z, y): its x, between the two sections round z.
static func _side_x(c: Dictionary, z: float, y: float) -> float:
	var lower: Array = c["lower"]
	var shape: Array = c["shape"]
	if z <= float(lower[0][0]):
		return _ring_x(_ring(lower[0], shape), y)
	for i in lower.size() - 1:
		var a: Array = lower[i]
		var b: Array = lower[i + 1]
		if z <= float(b[0]):
			var t := (z - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001)
			return lerpf(_ring_x(_ring(a, shape), y), _ring_x(_ring(b, shape), y), t)
	return _ring_x(_ring(lower[lower.size() - 1], shape), y)


## The top surface's height at (z, x) (the shoulder to the crown), and the section's widest half.
static func _top_y(c: Dictionary, z: float, x: float) -> float:
	var lower: Array = c["lower"]
	var shape: Array = c["shape"]
	var at := func(st: Array) -> float:
		var r := _ring(st, shape)
		return lerpf(r[3].y, r[2].y, clampf(absf(x) / maxf(r[2].x, 0.01), 0.0, 1.0))
	if z <= float(lower[0][0]):
		return at.call(lower[0])
	for i in lower.size() - 1:
		var a: Array = lower[i]
		var b: Array = lower[i + 1]
		if z <= float(b[0]):
			var t := (z - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001)
			return lerpf(at.call(a), at.call(b), t)
	return at.call(lower[lower.size() - 1])


## A decal on side `sgn`: the quad (z, y) a, b, c, d (in order round it) laid on the body in a
## grid of pieces, `lift` m off it, so it follows the flank's curve.
static func _decal(s: Shape, c: Dictionary, sgn: float, q: Array, f: Array, lift := 0.012, n := 6) -> void:
	var at := func(u: float, v: float) -> Vector3:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var cc: Vector2 = q[2]
		var d: Vector2 = q[3]
		var p := a.lerp(b, u).lerp(d.lerp(cc, u), v)
		return Vector3(sgn * (_side_x(c, p.x, p.y) + lift), p.y, p.x)
	for i in n:
		for j in 2:
			var u0 := float(i) / n
			var u1 := float(i + 1) / n
			var v0 := j * 0.5
			var v1 := v0 + 0.5
			s.quad(at.call(u0, v0), at.call(u1, v0), at.call(u1, v1), at.call(u0, v1), f, Vector3(sgn, 0, 0))


## A decal on the top (bonnet, boot): x from x0 to x1, z from z0 to z1, laid on the top surface.
static func _top_decal(s: Shape, c: Dictionary, x0: float, x1: float, z0: float, z1: float, f: Array, lift := 0.012, n := 6) -> void:
	for i in n:
		var za := lerpf(z0, z1, float(i) / n)
		var zb := lerpf(z0, z1, float(i + 1) / n)
		var p := func(x: float, z: float) -> Vector3: return Vector3(x, _top_y(c, z, x) + lift, z)
		s.quad(p.call(x0, za), p.call(x1, za), p.call(x1, zb), p.call(x0, zb), f, Vector3.UP)


## A flat lamp or panel standing on the nose or the tail: centre `at`, `size` (x, y), facing `out`
## (tilted as the face is); `round` makes it an octagon.
static func _plate(s: Shape, at: Vector3, size: Vector2, out: Vector3, f: Array, round := false) -> void:
	var n := out.normalized()
	var right := Vector3.UP.cross(n).normalized() if absf(n.y) < 0.95 else Vector3.RIGHT
	var up := n.cross(right).normalized()
	if round:
		var ring: Array[Vector3] = []
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			ring.append(at + right * cos(a) * size.x * 0.5 + up * sin(a) * size.y * 0.5)
		for k in range(1, 7):
			s.tri(ring[0], ring[k], ring[k + 1], f, n)
		return
	var hx := right * size.x * 0.5
	var hy := up * size.y * 0.5
	s.quad(at - hx - hy, at + hx - hy, at + hx + hy, at - hx + hy, f, n)


## The sculpted body of `kind` (SCULPT): the lower body lofted through its sections, the caps,
## the glasshouse by its kinds, the wheels in their arches. `paint` the body, `roof` the roof.
static func _sculpt(s: Shape, c: Dictionary, paint: Array, roof: Array, glass: Array, rim: Color) -> void:
	var first := s.pos.size()
	var lower: Array = c["lower"]
	var shape: Array = c["shape"]
	var rings: Array = []
	for st: Array in lower:
		rings.append(_ring(st, shape))
	for i in lower.size() - 1:
		var za: float = lower[i][0]
		var zb: float = lower[i + 1][0]
		var ra: Array[Vector2] = rings[i]
		var rb: Array[Vector2] = rings[i + 1]
		var cy := (float(lower[i][1]) + float(lower[i][3])) * 0.5
		for k in 3:
			for sgn: float in [-1.0, 1.0]:
				var a0 := Vector3(sgn * ra[k].x, ra[k].y, za)
				var a1 := Vector3(sgn * ra[k + 1].x, ra[k + 1].y, za)
				var b1 := Vector3(sgn * rb[k + 1].x, rb[k + 1].y, zb)
				var b0 := Vector3(sgn * rb[k].x, rb[k].y, zb)
				var mid := (a0 + a1 + b0 + b1) * 0.25
				s.quad_flat(a0, a1, b1, b0, paint, mid - Vector3(0.0, cy, mid.z))
	# The nose and the tail: a fan over each end's full ring.
	for e in [0, lower.size() - 1]:
		var r: Array[Vector2] = rings[e]
		var z: float = lower[e][0]
		var pts: Array[Vector3] = []
		for k in range(r.size() - 1, -1, -1):
			pts.append(Vector3(-r[k].x, r[k].y, z))
		for k in range(1, r.size()):
			pts.append(Vector3(r[k].x, r[k].y, z))
		var out := Vector3(0, 0, -1) if e == 0 else Vector3(0, 0, 1)
		for k in range(1, pts.size() - 1):
			s.tri(pts[0], pts[k], pts[k + 1], paint, out)
	# The glasshouse.
	var house: Array = c["house"]
	var crown: float = shape[3]
	for i in house.size() - 1:
		var a: Array = house[i]
		var b: Array = house[i + 1]
		var kind: String = a[5]
		var side_f: Array = glass if kind in ["ws", "win", "rwg"] else paint
		var top_f: Array = glass if kind in ["ws", "rw", "rwg"] else roof
		var ring := func(h: Array) -> Array[Vector2]:
			return [Vector2(h[3], h[1]), Vector2(h[4], h[2]), Vector2(0.0, float(h[2]) + (crown if float(h[2]) > float(h[1]) + 0.05 else 0.0))]
		var ra: Array[Vector2] = ring.call(a)
		var rb: Array[Vector2] = ring.call(b)
		for k in 2:
			for sgn: float in [-1.0, 1.0]:
				var p0 := Vector3(sgn * ra[k].x, ra[k].y, a[0])
				var p1 := Vector3(sgn * ra[k + 1].x, ra[k + 1].y, a[0])
				var q1 := Vector3(sgn * rb[k + 1].x, rb[k + 1].y, b[0])
				var q0 := Vector3(sgn * rb[k].x, rb[k].y, b[0])
				var mid := (p0 + p1 + q0 + q1) * 0.25
				var f: Array = side_f if k == 0 else top_f
				var out := mid - Vector3(0.0, float(a[1]) - 0.3, mid.z)
				s.quad_flat(p0, p1, q1, q0, f, out)
	# Wheels in their arches.
	var wl: Array = c["wheels"]
	var r: float = wl[2]
	var tw: float = wl[3]
	# A track narrower than the body (the Bolonez): the wheels tucked this far inside the arches.
	var inset: float = float(wl[4]) if wl.size() > 4 else 0.0
	var track: float = c.get("track", 0.0)
	if track > 0.0:
		s.smooth_from(first)
	var sides := 16 if track > 0.0 else 10
	var wc := r * cos(PI / sides)
	for z: float in [wl[0], wl[1]]:
		if track > 0.0:
			for sgn: float in [-1.0, 1.0]:
				_saloon30_wheel(s, Vector3(sgn * track * 0.5, wc, z), r, tw, sides, sgn)
			continue
		var sill := _side_bottom(c, z)
		# The arch stands just outside the flank's widest point over the wheel (the flank bulges
		# above the hub, so the arch's top would hide inside it at the hub's width).
		var w := 0.0
		for k in 6:
			w = maxf(w, _side_x(c, z, lerpf(sill, wc + r + 0.07, k / 5.0)))
			w = maxf(w, _side_x(c, z - r, lerpf(sill, wc + r + 0.07, k / 5.0)))
			w = maxf(w, _side_x(c, z + r, lerpf(sill, wc + r + 0.07, k / 5.0)))
		for sgn: float in [-1.0, 1.0]:
			s.arch(sgn * (w + 0.008), sgn, z, wc, r + 0.07, sill, fin(WELL), 6)
			s.wheel(Vector3(sgn * (w + 0.02 - tw * 0.5 - inset), wc, z), r, tw, sides, sgn, fin(TYRE), fin(rim))


## The lower body's bottom height at z.
static func _side_bottom(c: Dictionary, z: float) -> float:
	var lower: Array = c["lower"]
	for i in lower.size() - 1:
		if z <= float(lower[i + 1][0]):
			var t := (z - float(lower[i][0])) / maxf(float(lower[i + 1][0]) - float(lower[i][0]), 0.001)
			return lerpf(float(lower[i][1]), float(lower[i + 1][1]), t)
	return float(lower[lower.size() - 1][1])


## C1b v2: [body, heads, tails] of a sculpted shop car: the body, then each car's signature parts
## (its face, its tail, its kit), from photos of the real cars it parodies (no badges, no logos).
static func _sculpt_meshes(kind: String, paint: Array, stripes: Array, wing: bool) -> Array[ArrayMesh]:
	var c: Dictionary = SCULPT[kind]
	var s := Shape.new()
	var heads := Shape.new()
	var tails := Shape.new()
	var glass := fin(Color("#2f3f52"))
	var black := fin(Color("#1c1d21"))
	var chrome := fin(Color("#d4d7dc"))
	var trim := fin(TRIM)
	var lamp := fin(Color.WHITE)
	var blue := fin(Color("#1d3f8f"), HERO, 0.4)
	var sky := fin(Color("#5aa8e6"), HERO, 0.6)
	var roof := paint
	var rim := Color("#c9ccd1")
	if kind == "player_saloon30":
		paint = fin(Color("#17191d"), HERO, 1.0)
		_sculpt(s, c, paint, paint, fin(Color("#38424c")), rim)
		_saloon30_trim(s, heads, tails, c, paint, chrome)
		return [s.mesh(true), heads.mesh(), tails.mesh()]
	if kind == "player_bawarka":
		paint = fin(Color("#a3abb6"), HERO, 1.1)
		roof = blue
		rim = Color("#d6d9de")
	match kind:
		"player_kadilak":
			roof = fin(Color("#4a5160"), HERO, 1.0)  # the vinyl: darker and greyer than any paint
			rim = Color("#dfe2e6")
		"player_mruczelago":
			rim = Color("#a5a9b0")
			roof = chrome  # the photo car's silver roof, pillars and wing on any paint
		"player_gr86":
			rim = Color("#222326")
		"player_bolonez":
			rim = Color("#9a9da3")
		"player_tt":
			glass = fin(Color("#1e2632"))
		"player_paszat":
			# The lowered-TDI meme: silver alloys, dark glass.
			rim = Color("#c4c8ce")
			glass = fin(Color("#26303d"))
	_sculpt(s, c, paint, roof, glass, rim)
	# Mirrors at the windscreen's foot and a dark seal along the side windows' foot (the window
	# line reads from the 80 m camera, and every real car has both).
	var house: Array = c["house"]
	for sgn: float in ([-1.0, 1.0] if house.size() >= 2 else []):
		var h1: Array = house[1]
		var z_end: float = house[house.size() - 2][0]
		var y_end: float = house[house.size() - 2][1]
		if kind == "player_tt":
			z_end = 0.8
		elif kind == "player_porsza":
			# The roof runs on into the engine lid: the seal stops at the side window's end.
			z_end = 0.7
			y_end = 0.86
		elif kind == "player_mruczelago":
			z_end = 0.3
			y_end = 0.85
		# The mirror sits on the door against the glass (a gap under it threw a shadow bar).
		s.box(Vector3(sgn * (maxf(float(h1[3]) + 0.07, _side_x(c, float(house[0][0]) + 0.24, float(h1[1])) + 0.05)), float(h1[1]) + 0.05, float(house[0][0]) + 0.24), Vector3(0.14, 0.1, 0.1), blue if kind == "player_bawarka" else chrome if kind == "player_tt" else black if kind == "player_gr86" else paint)
		var ys := float(h1[1])
		_decal(s, c, sgn, [Vector2(float(house[0][0]) + 0.1, ys - 0.045), Vector2(z_end, y_end - 0.045),
				Vector2(z_end, y_end - 0.005), Vector2(float(house[0][0]) + 0.1, ys - 0.005)], black, 0.01, 6)
	var lower: Array = c["lower"]
	var zf: float = lower[0][0]
	var zr: float = lower[lower.size() - 1][0]
	match kind:
		"player_tt":
			# The 8J coupe (v6, from F's photos; no rings, no badge): the tall single-frame grille in a
			# chrome surround filling the face with the plate across it, lamps high on the nose's
			# corner facets sweeping back with their LED strips, corner intakes with round fogs and a
			# chrome bar, tails wrapping the corners, a diffuser with a pipe a side, the round alloy
			# fuel cap on the right haunch, the lip on the deck.
			_plate(s, Vector3(0.0, 0.45, -2.096), Vector2(0.74, 0.42), Vector3(0, 0, -1), chrome)
			_plate(s, Vector3(0.0, 0.45, -2.102), Vector2(0.68, 0.36), Vector3(0, 0, -1), black)
			for y: float in [0.33, 0.41, 0.49, 0.57]:
				_plate(s, Vector3(0.0, y, -2.106), Vector2(0.64, 0.01), Vector3(0, 0, -1), fin(Color("#55585e")))
			_plate(s, Vector3(0.0, 0.4, -2.11), Vector2(0.5, 0.11), Vector3(0, 0, -1), fin(PLATE))
			for sgn: float in [-1.0, 1.0]:
				# The 8J lamp (TTS / TT RS): a big swept glass, inner end by the grille, outer end climbing
				# back into the wing; two round lenses inside, the LED "wave" along its lower edge.
				var ln := Vector3(sgn * 0.6, 0.22, -0.77)
				# Smoked glass, a step lighter than the paint, so the swept outline reads on a black car.
				var smoke := fin(Color("#454c57"))
				_plate(s, Vector3(sgn * 0.6, 0.625, -2.03), Vector2(0.29, 0.17), ln, smoke)
				_plate(s, Vector3(sgn * 0.73, 0.69, -1.905), Vector2(0.29, 0.16), ln, smoke)
				_plate(heads, Vector3(sgn * 0.57, 0.64, -2.042), Vector2(0.11, 0.11), ln, lamp, true)
				_plate(heads, Vector3(sgn * 0.68, 0.67, -1.972), Vector2(0.11, 0.11), ln, lamp, true)
				_plate(heads, Vector3(sgn * 0.6, 0.555, -2.042), Vector2(0.25, 0.03), ln, lamp)
				_plate(heads, Vector3(sgn * 0.73, 0.62, -1.915), Vector2(0.26, 0.03), ln, lamp)
				_plate(heads, Vector3(sgn * 0.81, 0.7, -1.85), Vector2(0.08, 0.05), ln, lamp)
				var inn := Vector3(sgn * 0.65, -0.14, -0.75)
				_plate(s, Vector3(sgn * 0.63, 0.35, -2.013), Vector2(0.25, 0.13), inn, black)
				_plate(s, Vector3(sgn * 0.68, 0.345, -1.976), Vector2(0.09, 0.09), inn, fin(Color("#d9dde2")), true)
				_plate(s, Vector3(sgn * 0.61, 0.35, -2.034), Vector2(0.2, 0.015), inn, chrome)
				_plate(s, Vector3(sgn * 0.48, 0.81, 2.1), Vector2(0.27, 0.13), Vector3(0, 0, 1), black)
				_plate(tails, Vector3(sgn * 0.48, 0.81, 2.104), Vector2(0.24, 0.1), Vector3(0, 0, 1), lamp)
				var tn := Vector3(sgn * 0.7, 0.24, 0.67)
				_plate(s, Vector3(sgn * 0.712, 0.812, 2.007), Vector2(0.26, 0.13), tn, black)
				_plate(tails, Vector3(sgn * 0.712, 0.812, 2.011), Vector2(0.23, 0.1), tn, lamp)
				_plate(s, Vector3(sgn * 0.42, 0.3, zr + 0.012), Vector2(0.12, 0.09), Vector3(0, 0, 1), chrome, true)
			_decal(s, c, 1.0, [Vector2(0.86, 0.8), Vector2(1.02, 0.8), Vector2(1.02, 0.92), Vector2(0.86, 0.92)], chrome, 0.016, 2)
			_plate(s, Vector3(0.0, 0.6, zr + 0.006), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.36, zr + 0.006), Vector2(1.0, 0.14), Vector3(0, 0, 1), black)
			# The deck lip is the active spoiler, its own mesh (tt_spoiler; car.gd raises it).
		"player_bolonez":
			# The Caro (v3): thin wide lamps with a slim grille between, bumpers as big as a fridge
			# (flush with the sides), a black sill, a wide black side strip, the small third window,
			# wide tail blocks with the plate between, the black lip under the hatch glass.
			_plate(s, Vector3(0.0, 0.7, zf - 0.006), Vector2(0.5, 0.09), Vector3(0, 0, -1), black)
			_plate(s, Vector3(0.0, 0.7, zf - 0.01), Vector2(0.46, 0.02), Vector3(0, 0, -1), chrome)
			for sgn: float in [-1.0, 1.0]:
				_plate(s, Vector3(sgn * 0.55, 0.7, zf - 0.006), Vector2(0.4, 0.15), Vector3(0, 0, -1), black)
				_plate(heads, Vector3(sgn * 0.55, 0.7, zf - 0.012), Vector2(0.36, 0.11), Vector3(0, 0, -1), lamp)
				_plate(s, Vector3(sgn * 0.55, 0.705, zr + 0.006), Vector2(0.46, 0.21), Vector3(0, 0, 1), black)
				_plate(tails, Vector3(sgn * 0.55, 0.705, zr + 0.012), Vector2(0.42, 0.17), Vector3(0, 0, 1), lamp)
				_decal(s, c, sgn, [Vector2(-1.9, 0.5), Vector2(1.95, 0.5), Vector2(1.95, 0.64), Vector2(-1.9, 0.64)], black)
				_decal(s, c, sgn, [Vector2(-1.0, 0.3), Vector2(0.9, 0.3), Vector2(0.9, 0.38), Vector2(-1.0, 0.38)], black)
				s.box(Vector3(sgn * 0.7, 0.24, 1.5), Vector3(0.18, 0.22, 0.02), black)
				_plate(s, Vector3(sgn * 0.55, 0.38, zf - 0.13), Vector2(0.13, 0.09), Vector3(0, 0, -1), fin(Color("#f4e7b0")), true)
			_plate(s, Vector3(0.0, 0.72, zr + 0.008), Vector2(0.44, 0.11), Vector3(0, 0, 1), fin(PLATE))
			s.box(Vector3(0.0, 0.99, 1.96), Vector3(1.5, 0.04, 0.08), black)
			for e: float in [-1.0, 1.0]:
				var z := zf - 0.04 if e < 0.0 else zr + 0.04
				s.box(Vector3(0.0, 0.42, z), Vector3(1.64, 0.26, 0.18), black)
			_plate(s, Vector3(0.0, 0.42, zf - 0.132), Vector2(0.5, 0.11), Vector3(0, 0, -1), fin(PLATE))
		"player_paszat":
			# The B5 estate (v3): one-piece lamps either side of a chrome grille, a blunt face, the
			# tails on the body's corners below the glass (wrapping round the sides), rails on feet,
			# a sun strip, dark rear glass, silver alloys, the tow hitch (the TDI's pipe turns down).
			_plate(s, Vector3(0.0, 0.64, zf - 0.006), Vector2(0.56, 0.14), Vector3(0, 0, -1), chrome)
			_plate(s, Vector3(0.0, 0.64, zf - 0.01), Vector2(0.5, 0.1), Vector3(0, 0, -1), black)
			_plate(s, Vector3(0.0, 0.64, zf - 0.014), Vector2(0.5, 0.02), Vector3(0, 0, -1), chrome)
			_plate(s, Vector3(0.0, 0.42, zf - 0.006), Vector2(0.5, 0.11), Vector3(0, 0, -1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.3, zf - 0.006), Vector2(1.2, 0.1), Vector3(0, 0, -1), black)
			for sgn: float in [-1.0, 1.0]:
				_plate(heads, Vector3(sgn * 0.56, 0.66, zf + 0.03), Vector2(0.44, 0.17), Vector3(sgn * 0.3, 0.3, -1), lamp)
				_plate(tails, Vector3(sgn * 0.62, 0.84, zr + 0.01), Vector2(0.32, 0.3), Vector3(0, 0, 1), lamp)
				_decal(tails, c, sgn, [Vector2(2.18, 0.7), Vector2(2.3, 0.7), Vector2(2.3, 0.98), Vector2(2.18, 0.98)], lamp, 0.014, 2)
				for z: float in [-0.12, 1.78]:
					s.box(Vector3(sgn * 0.6, 1.475, z), Vector3(0.05, 0.05, 0.08), black)
				s.box(Vector3(sgn * 0.6, 1.51, 0.83), Vector3(0.04, 0.035, 1.98), trim)
				_decal(s, c, sgn, [Vector2(-1.9, 0.5), Vector2(2.0, 0.5), Vector2(2.0, 0.54), Vector2(-1.9, 0.54)], trim)
			_plate(s, Vector3(0.0, 0.62, zr + 0.006), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.36, zr + 0.006), Vector2(1.4, 0.12), Vector3(0, 0, 1), black)
			_plate(s, Vector3(0.0, 1.32, -0.45), Vector2(1.5, 0.08), Vector3(0, 0.6, -1), black)
			s.box(Vector3(0.0, 0.27, zr + 0.04), Vector3(0.08, 0.06, 0.1), black)
		"player_bawarka":
			# Darek's race coupe (v3, a Bavarian-style two-door, no badges, no kidney grille): twin
			# lamps a side, two low wide slots with a body-colour bar between, a wide low intake, a
			# short splitter, skirts, two bonnet vents, the GT wing on the boot lid; the livery is our
			# own: silver over deep blue below a line rising to the tail, a sky-blue edge, the blue
			# roof, two blue bands down the bonnet's left, 87 on the doors; L-shaped tails.
			for sgn: float in [-1.0, 1.0]:
				for u: float in [0.45, 0.7]:
					_plate(heads, Vector3(sgn * u, 0.57, zf + 0.05), Vector2(0.22, 0.14), Vector3(sgn * 0.3, 0.45, -1), lamp)
				_plate(s, Vector3(sgn * 0.16, 0.5, zf - 0.006), Vector2(0.24, 0.08), Vector3(0, 0, -1), black)
				_plate(tails, Vector3(sgn * 0.6, 0.82, zr + 0.01), Vector2(0.42, 0.14), Vector3(sgn * 0.25, 0.2, 1), lamp)
				_plate(tails, Vector3(sgn * 0.78, 0.7, zr - 0.01), Vector2(0.1, 0.18), Vector3(sgn * 0.4, 0.1, 1), lamp)
				_decal(s, c, sgn, [Vector2(-0.95, 0.18), Vector2(2.0, 0.18), Vector2(2.0, 0.86), Vector2(-0.95, 0.5)], blue, 0.012, 8)
				_decal(s, c, sgn, [Vector2(-0.95, 0.5), Vector2(2.0, 0.86), Vector2(2.0, 0.92), Vector2(-0.95, 0.56)], sky, 0.014, 8)
				_decal(s, c, sgn, [Vector2(-1.05, 0.45), Vector2(-0.9, 0.45), Vector2(-0.9, 0.66), Vector2(-1.05, 0.66)], black, 0.016, 1)
				_decal(s, c, sgn, [Vector2(-0.3, 0.42), Vector2(0.18, 0.42), Vector2(0.18, 0.76), Vector2(-0.3, 0.76)], fin(Color("#f2f2ee")), 0.018, 3)
				_digits(s, c, sgn, 0.59, -0.06, blue)
				s.box(Vector3(sgn * 0.98, 0.18, -0.1), Vector3(0.08, 0.1, 1.9), black)
				s.box(Vector3(sgn * 0.45, (0.97 + 1.28) * 0.5, zr - 0.2), Vector3(0.04, 0.31, 0.12), black)
				s.box(Vector3(sgn * 0.9, 1.3, zr - 0.15), Vector3(0.03, 0.18, 0.36), black)
				_plate(s, Vector3(sgn * 0.3, 0.26, zr + 0.01), Vector2(0.11, 0.09), Vector3(0, 0, 1), chrome, true)
				_top_decal(s, c, sgn * 0.18 - 0.14, sgn * 0.18 + 0.14, -1.25, -0.95, black, 0.014, 2)
			_plate(s, Vector3(0.0, 0.3, zf - 0.006), Vector2(1.3, 0.18), Vector3(0, 0, -1), black)
			s.box(Vector3(0.0, 0.1, zf - 0.04), Vector3(1.86, 0.04, 0.16), black)
			s.box(Vector3(0.0, 1.3, zr - 0.15), Vector3(1.8, 0.05, 0.3), black)
			s.box(Vector3(0.0, 1.335, zr - 0.02), Vector3(1.76, 0.02, 0.05), sky)
			_top_decal(s, c, -0.66, -0.46, zf + 0.12, -0.82, blue)
			_top_decal(s, c, -0.42, -0.36, zf + 0.12, -0.82, sky)
			_plate(s, Vector3(0.0, 0.5, zr + 0.006), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.3, zr + 0.006), Vector2(1.3, 0.14), Vector3(0, 0, 1), black)
		"player_mjata":
			# The roadster, roof down: the pop-up lamps raised (the meme's grin), the oval mouth, a
			# framed windscreen, the open cockpit (two seats, the wheel on the left, the soft top
			# folded behind), round mirrors on the doors, wide tails, one pipe on the right.
			var cabin := fin(Color("#1b1c1f"))
			var seat := fin(Color("#2b2a2c"))
			var ws_z0 := MJATA_FOOT.z
			var ws_z1 := MJATA_HEADER.z
			var ws_y0 := MJATA_FOOT.y
			var ws_y1 := MJATA_HEADER.y
			_top_decal(s, c, -0.7, 0.7, ws_z0 + 0.04, 0.82, cabin, 0.014, 4)
			for sgn: float in [-1.0, 1.0]:
				# The pop-up pods stand on the bonnet's front, their round lamps facing ahead.
				var px := sgn * 0.5
				var pz := -1.6
				var py := _top_y(c, pz, px)
				s.box(Vector3(px, py + 0.08, pz + 0.04), Vector3(0.34, 0.16, 0.26), paint)
				_plate(s, Vector3(px, py + 0.08, pz - 0.092), Vector2(0.3, 0.14), Vector3(0, 0, -1), black)
				_plate(heads, Vector3(px, py + 0.08, pz - 0.1), Vector2(0.13, 0.12), Vector3(0, 0, -1), lamp, true)
				# Small amber corners and a parking lamp at the mouth's sides.
				_plate(heads, Vector3(sgn * 0.52, 0.42, zf + 0.03), Vector2(0.2, 0.07), Vector3(sgn * 0.3, 0.1, -1), lamp)
				_decal(s, c, sgn, [Vector2(-1.6, 0.55), Vector2(-1.5, 0.55), Vector2(-1.5, 0.6), Vector2(-1.6, 0.6)], fin(Color("#e3902a")), 0.014, 1)
				# The wide tails at each corner, wrapping a little round the sides.
				_plate(tails, Vector3(sgn * 0.5, 0.68, zr + 0.012), Vector2(0.5, 0.14), Vector3(sgn * 0.2, 0.1, 1), lamp)
				# Seats: a cushion, a back raked behind, a headrest the camera sees.
				var sx := sgn * 0.36
				s.box(Vector3(sx, 0.9, 0.3), Vector3(0.44, 0.08, 0.42), seat)
				s.box(Vector3(sx, 1.0, 0.56), Vector3(0.44, 0.3, 0.1), seat)
				s.box(Vector3(sx, 1.2, 0.6), Vector3(0.24, 0.14, 0.08), seat)
				# A round mirror on each door, just behind the windscreen's foot.
				s.box(Vector3(sgn * 0.9, ws_y0 + 0.12, ws_z0 + 0.18), Vector3(0.1, 0.09, 0.05), paint)
				s.box(Vector3(sgn * 0.84, ws_y0 + 0.07, ws_z0 + 0.18), Vector3(0.08, 0.04, 0.04), black)
				# The windscreen's pillar on this side, a dark strip up the glass's edge.
				var pa := Vector3(sgn * MJATA_FOOT.x, ws_y0, ws_z0)
				var pb := Vector3(sgn * MJATA_HEADER.x, ws_y1, ws_z1)
				var inn := Vector3(-sgn * 0.05, 0.0, 0.0)
				s.quad(pa, pb, pb + inn, pa + inn, black, Vector3(0, 0.6, -1))
				s.quad(pa, pa + inn, pb + inn, pb, black, Vector3(0, -0.6, 1))
				s.quad(pa, pb, pb + Vector3(0, 0, 0.05), pa + Vector3(0, 0, 0.05), black, Vector3(sgn, 0, 0))
			# The windscreen: glass to the front, its dark back to the cockpit (both faces), the header.
			var a0 := MJATA_FOOT * Vector3(-1, 1, 1)
			var a1 := MJATA_FOOT
			var b1 := MJATA_HEADER
			var b0 := MJATA_HEADER * Vector3(-1, 1, 1)
			s.quad(a0, a1, b1, b0, glass, Vector3(0, 0.6, -1))
			s.quad(a0, b0, b1, a1, fin(Color("#23303e")), Vector3(0, -0.6, 1))
			s.box(Vector3(0.0, ws_y1 + 0.02, ws_z1 + 0.01), Vector3(1.44, 0.05, 0.06), black)
			s.box(Vector3(0.0, ws_y0 + 0.02, ws_z0 - 0.02), Vector3(1.62, 0.04, 0.08), black)
			# The wheel on the driver's (left, -x) side and the dash's top.
			s.box(Vector3(-0.36, 0.98, -0.02), Vector3(0.34, 0.3, 0.04), black)
			s.box(Vector3(0.0, 0.88, -0.2), Vector3(1.4, 0.08, 0.2), cabin)
			# The soft top folded behind the seats, under its black boot.
			s.box(Vector3(0.0, 0.92, 0.78), Vector3(1.42, 0.1, 0.24), cabin)
			# The oval mouth, the front plate over it, the rear plate, the pipe on the right.
			_plate(s, Vector3(0.0, 0.36, zf - 0.006), Vector2(0.64, 0.15), Vector3(0, -0.15, -1), black, true)
			_plate(s, Vector3(0.0, 0.4, zf - 0.012), Vector2(0.5, 0.11), Vector3(0, 0, -1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.6, zr + 0.008), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.45, 0.3, zr + 0.01), Vector2(0.09, 0.08), Vector3(0, 0, 1), chrome, true)
		"player_mruczelago":
			# The wedge (cab forward, Fable's v2): long blade lamps along the wings, big black intakes,
			# the plate low, the side scoops on the shoulders behind the doors, three slats over the
			# engine glass, hexagon-ish tails, the wing at roof height on end struts at the very tail.
			for sgn: float in [-1.0, 1.0]:
				var x0 := minf(sgn * 0.44, sgn * 0.74)
				var x1 := maxf(sgn * 0.44, sgn * 0.74)
				_top_decal(s, c, x0 - 0.02, x1 + 0.02, -2.14, -1.58, black, 0.012, 2)
				_top_decal(heads, c, x0, x1, -2.12, -1.6, lamp, 0.02, 2)
				_plate(s, Vector3(sgn * 0.55, 0.3, -2.25), Vector2(0.5, 0.18), Vector3(sgn * 0.2, -0.1, -1), black)
				_decal(s, c, sgn, [Vector2(0.75, 0.5), Vector2(1.2, 0.5), Vector2(1.2, 0.82), Vector2(0.75, 0.7)], black, 0.014, 2)
				s.box(Vector3(sgn * 0.78, 0.93, 0.75), Vector3(0.16, 0.1, 0.5), black)
				_plate(s, Vector3(sgn * 0.6, 0.72, zr + 0.01), Vector2(0.48, 0.18), Vector3(0, 0.1, 1), black)
				_plate(tails, Vector3(sgn * 0.6, 0.72, zr + 0.015), Vector2(0.4, 0.12), Vector3(0, 0.1, 1), lamp)
				s.box(Vector3(sgn * 0.78, 1.0, 2.12), Vector3(0.05, 0.24, 0.14), paint)
			for zy: Array in [[0.8, 1.08], [1.1, 1.045], [1.4, 1.005], [1.7, 0.965]]:
				s.box(Vector3(0.0, float(zy[1]), float(zy[0])), Vector3(1.0, 0.04, 0.16), paint)
			_plate(s, Vector3(0.0, 0.42, zf - 0.006), Vector2(0.5, 0.11), Vector3(0, 0, -1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.5, zr + 0.008), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.3, zr + 0.008), Vector2(1.3, 0.16), Vector3(0, 0, 1), black)
			for sgn: float in [-1.0, 1.0]:
				_plate(s, Vector3(sgn * 0.08, 0.3, zr + 0.014), Vector2(0.11, 0.1), Vector3(0, 0, 1), chrome, true)
			s.box(Vector3(0.0, 1.12, 2.12), Vector3(1.96, 0.05, 0.34), chrome)
		"player_porsza":
			# The classic (Fable's v2: one arc from the roof to the ducktail): round lamps on the
			# wings' fronts with chrome rings, amber corners, the black lip, the side stripe, the
			# engine grille on the lid, slim tails (no centre bar, as on F's photo car), two pipes.
			for sgn: float in [-1.0, 1.0]:
				_plate(s, Vector3(sgn * 0.5, 0.54, -2.04), Vector2(0.2, 0.2), Vector3(0, 0.6, -1), chrome, true)
				_plate(heads, Vector3(sgn * 0.5, 0.542, -2.046), Vector2(0.16, 0.16), Vector3(0, 0.6, -1), lamp, true)
				_plate(s, Vector3(sgn * 0.5, 0.38, zf - 0.006), Vector2(0.18, 0.06), Vector3(0, 0, -1), fin(Color("#e3902a")))
				_decal(s, c, sgn, [Vector2(-1.45, 0.3), Vector2(1.3, 0.3), Vector2(1.3, 0.36), Vector2(-1.45, 0.36)], stripes)
				_plate(tails, Vector3(sgn * 0.46, 0.54, zr + 0.01), Vector2(0.3, 0.1), Vector3(sgn * 0.3, 0.1, 1), lamp)
				_plate(s, Vector3(sgn * 0.42, 0.26, zr + 0.01), Vector2(0.09, 0.08), Vector3(0, 0, 1), chrome, true)
			_plate(s, Vector3(0.0, 0.3, zf - 0.006), Vector2(1.2, 0.08), Vector3(0, 0, -1), black)
			_plate(s, Vector3(0.0, 0.42, zf - 0.008), Vector2(0.5, 0.11), Vector3(0, 0, -1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.4, zr + 0.008), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.975, 1.42), Vector2(0.56, 0.3), Vector3(0, 1, 0.38), black)
		"player_gr86":
			# The 86: a wide low black mesh mouth, slim lamps swept up the corners, the slit vents
			# behind the front wheels, the raised ducktail with a black bar under it joining wide
			# tails, two pipes.
			_plate(s, Vector3(0.0, 0.32, zf - 0.006), Vector2(0.9, 0.24), Vector3(0, 0, -1), black)
			_plate(s, Vector3(0.0, 0.34, zf - 0.012), Vector2(0.44, 0.11), Vector3(0, 0, -1), fin(PLATE))
			# The black bonnet (F's photo of the pair): the one paint-proof mark apart from the TT.
			for k in 4:
				_top_decal(s, c, -0.6 + k * 0.3, -0.3 + k * 0.3, -1.95, -0.6, black, 0.014, 6)
			for sgn: float in [-1.0, 1.0]:
				_plate(s, Vector3(sgn * 0.6, 0.6, zf + 0.09), Vector2(0.4, 0.13), Vector3(sgn * 0.55, 0.45, -1), black)
				_plate(heads, Vector3(sgn * 0.6, 0.6, zf + 0.086), Vector2(0.34, 0.08), Vector3(sgn * 0.55, 0.45, -1), lamp)
				_decal(s, c, sgn, [Vector2(-0.9, 0.36), Vector2(-0.84, 0.36), Vector2(-0.84, 0.66), Vector2(-0.9, 0.66)], black, 0.014, 1)
				_plate(s, Vector3(sgn * 0.58, 0.8, zr + 0.01), Vector2(0.5, 0.16), Vector3(sgn * 0.3, 0.15, 1), black)
				_plate(tails, Vector3(sgn * 0.58, 0.8, zr + 0.014), Vector2(0.44, 0.12), Vector3(sgn * 0.3, 0.15, 1), lamp)
				_plate(s, Vector3(sgn * 0.55, 0.26, zr + 0.01), Vector2(0.11, 0.1), Vector3(0, 0, 1), chrome, true)
			_plate(s, Vector3(0.0, 0.86, zr + 0.008), Vector2(1.5, 0.07), Vector3(0, 0.1, 1), black)
			_plate(s, Vector3(0.0, 0.56, zr + 0.006), Vector2(0.5, 0.11), Vector3(0, 0, 1), fin(PLATE))
			_plate(s, Vector3(0.0, 0.3, zr + 0.006), Vector2(1.2, 0.12), Vector3(0, 0, 1), black)
		"player_kadilak":
			# The land yacht: the chrome waterfall grille, square quad lamps with amber corners, the
			# bonnet ornament, chrome bumpers like park benches, a chrome rocker, tall tails in the
			# rear wings.
			_plate(s, Vector3(0.0, 0.68, zf - 0.006), Vector2(0.78, 0.32), Vector3(0, 0, -1), chrome)
			_plate(s, Vector3(0.0, 0.68, zf - 0.012), Vector2(0.7, 0.26), Vector3(0, 0, -1), black)
			for k in 7:
				_plate(s, Vector3(-0.3 + k * 0.1, 0.68, zf - 0.016), Vector2(0.02, 0.26), Vector3(0, 0, -1), chrome)
			s.box(Vector3(0.0, 0.88, zf + 0.12), Vector3(0.05, 0.08, 0.08), chrome)
			for sgn: float in [-1.0, 1.0]:
				for u: float in [0.5, 0.68]:
					_plate(heads, Vector3(sgn * u, 0.7, zf - 0.008), Vector2(0.16, 0.14), Vector3(0, 0, -1), lamp)
				_plate(s, Vector3(sgn * 0.86, 0.7, zf - 0.008), Vector2(0.12, 0.14), Vector3(0, 0, -1), fin(Color("#e3902a")))
				_decal(s, c, sgn, [Vector2(-2.6, 0.3), Vector2(2.6, 0.3), Vector2(2.6, 0.48), Vector2(-2.6, 0.48)], fin(Color("#aab0b8")), 0.012, 8)
				_decal(s, c, sgn, [Vector2(-2.6, 0.48), Vector2(2.6, 0.48), Vector2(2.6, 0.51), Vector2(-2.6, 0.51)], chrome, 0.014, 8)
				_plate(tails, Vector3(sgn * 0.86, 0.68, zr + 0.01), Vector2(0.14, 0.4), Vector3(0, 0, 1), lamp)
			# Chrome bumpers like park benches, wrapping round the corners.
			for e: float in [-1.0, 1.0]:
				var z := zf - 0.05 if e < 0.0 else zr + 0.05
				s.box(Vector3(0.0, 0.46, z), Vector3(2.0, 0.2, 0.14), chrome)
				for sgn: float in [-1.0, 1.0]:
					s.box(Vector3(sgn * 0.97, 0.46, z - e * 0.15), Vector3(0.06, 0.2, 0.3), chrome)
				_plate(s, Vector3(0.0, 0.46, z + e * 0.072), Vector2(0.5, 0.11), Vector3(0, 0, e), fin(PLATE))
	# The bought GT wing, on the cars that have no wing of their own (over the boot or the roof's end).
	if wing and kind not in ["player_bawarka", "player_mruczelago"]:
		var hatchy := kind in ["player_bolonez", "player_paszat"]
		var wz: float = (float(c["house"][c["house"].size() - 2][0]) + 0.05) if hatchy else (zr - 0.3)
		var foot: float = float(c["house"][c["house"].size() - 2][2]) if hatchy else _top_y(c, zr - 0.3, 0.5)
		s.gt_wing(wz, foot, trim, stripes)
	return [s.mesh(), heads.mesh(), tails.mesh()]


## The white sidewall sits on the tyre face, with slender spokes in the recessed centre.
static func _saloon30_wheel(s: Shape, centre: Vector3, r: float, width: float, sides: int, side: float) -> void:
	var tyre := fin(TYRE)
	var hub := fin(Color("#b4b6b6"))
	s.wheel(centre, r, width, sides, side, tyre, tyre)
	var normal := Vector3(side, 0.0, 0.0)
	var face := centre + normal * (width * 0.5 + 0.014)
	var white := fin(Color("#e8e0ce"))
	var rim := fin(Color("#8f9397"))
	for k in sides:
		var a := 1.5 * PI + TAU * (k - 0.5) / sides
		var b := a + TAU / sides
		var v := Vector3(0.0, sin(a), cos(a)) * r
		var w := Vector3(0.0, sin(b), cos(b)) * r
		s.quad(face + v * 0.78, face + w * 0.78, face + w * 0.96, face + v * 0.96, white, normal)
		s.quad(face + v * 0.61, face + w * 0.61, face + w * 0.68, face + v * 0.68, rim, normal)
		var tangent := Vector3(0.0, cos(a), -sin(a))
		s.quad(face + v * 0.13 - tangent * 0.014, face + v * 0.66 - tangent * 0.008,
				face + v * 0.66 + tangent * 0.008, face + v * 0.13 + tangent * 0.014, rim, normal)
	_plate(s, face + normal * 0.008, Vector2(0.14, 0.14), normal, hub, true)


## Swept wheel wings are separate from the bonnet. Each section spans the tyre with
## bevelled outer and inner shoulders. The ends flow into the running boards.
static func _saloon30_wing(s: Shape, axle: float, x: float, side: float, sections: Array, paint: Array) -> void:
	var first := s.pos.size()
	var rings: Array[PackedVector3Array] = []
	for st: Vector3 in sections:
		var z := axle + st.x
		var h := st.y
		var w := st.z
		rings.append(PackedVector3Array([
			Vector3(side * (x - w), h - 0.085, z), Vector3(side * (x - w * 0.72), h - 0.022, z),
			Vector3(side * x, h, z), Vector3(side * (x + w * 0.72), h - 0.030, z),
			Vector3(side * (x + w), h - 0.10, z), Vector3(side * (x + w * 0.93), h - 0.125, z),
			Vector3(side * (x - w * 0.93), h - 0.11, z),
		]))
	var normals := [Vector3(-side, 1, 0), Vector3.UP, Vector3.UP, Vector3(side, 1, 0),
			Vector3(side, -1, 0), Vector3.DOWN, Vector3(-side, -1, 0)]
	for i in rings.size() - 1:
		var a := rings[i]
		var b := rings[i + 1]
		for j in a.size():
			var k := (j + 1) % a.size()
			s.quad_flat(a[j], b[j], b[k], a[k], paint, normals[j])
	for end in [0, rings.size() - 1]:
		var ring := rings[end]
		var n := Vector3.FORWARD if end == 0 else Vector3.BACK
		for j in range(1, ring.size() - 1):
			s.tri(ring[0], ring[j], ring[j + 1], paint, n)
	s.smooth_from(first)


## An eight-sided round housing running along Z, for the lights and covered spare.
static func _saloon30_housing(s: Shape, xy: Vector2, profile: Array[Vector2], finish: Array) -> void:
	for i in profile.size() - 1:
		var a := profile[i]
		var b := profile[i + 1]
		for k in 8:
			var t := TAU * (k + 0.5) / 8.0
			var p := Vector2(cos(t), sin(t))
			var q := Vector2(cos(t + TAU / 8.0), sin(t + TAU / 8.0))
			var ap := xy + p * a.y
			var aq := xy + q * a.y
			var bp := xy + p * b.y
			var bq := xy + q * b.y
			s.quad_flat(Vector3(ap.x, ap.y, a.x), Vector3(aq.x, aq.y, a.x),
					Vector3(bq.x, bq.y, b.x), Vector3(bp.x, bp.y, b.x), finish, Vector3(p.x + q.x, p.y + q.y, 0))
	for end in [0, profile.size() - 1]:
		var cap := profile[end]
		var n := Vector3.FORWARD if end == 0 else Vector3.BACK
		_plate(s, Vector3(xy.x, xy.y, cap.x), Vector2.ONE * cap.y * 2.0, n, finish, true)


static func _saloon30_trim(s: Shape, heads: Shape, tails: Shape, c: Dictionary, paint: Array, chrome: Array) -> void:
	var dark := fin(Color("#121418"))
	# A simple upright rectangle with a plain chrome lip and dark vertical radiator core.
	s.box(Vector3(0.0, 0.716, -2.192), Vector3(0.55, 0.56, 0.075), paint, true)
	_plate(s, Vector3(0.0, 0.714, -2.232), Vector2(0.53, 0.542), Vector3.FORWARD, chrome)
	_plate(s, Vector3(0.0, 0.714, -2.235), Vector2(0.472, 0.487), Vector3.FORWARD, dark)
	for k in 12:
		_plate(s, Vector3(-0.215 + k * 0.039, 0.714, -2.237), Vector2(0.012, 0.473),
				Vector3.FORWARD, fin(Color("#53565a")))
	# The bright centre mullion follows the actual windscreen rake.
	s.quad(Vector3(-0.016, 1.018, -0.67), Vector3(0.016, 1.018, -0.67),
			Vector3(0.016, 1.527, -0.518), Vector3(-0.016, 1.527, -0.518), chrome, Vector3.FORWARD)
	_top_decal(s, c, -0.011, 0.011, -2.16, -0.73, chrome, 0.006, 9)
	var wl: Array = c["wheels"]
	var x := float(c["track"]) * 0.5
	for side: float in [-1.0, 1.0]:
		_saloon30_wing(s, wl[0], x, side, [Vector3(-0.65, 0.43, 0.10), Vector3(-0.49, 0.64, 0.139),
				Vector3(-0.34, 0.77, 0.145), Vector3(-0.12, 0.83, 0.145), Vector3(0.13, 0.81, 0.145),
				Vector3(0.35, 0.70, 0.145), Vector3(0.55, 0.47, 0.133), Vector3(0.72, 0.34, 0.106)], paint)
		_saloon30_wing(s, wl[1], x, side, [Vector3(-0.67, 0.34, 0.106), Vector3(-0.47, 0.58, 0.136),
				Vector3(-0.28, 0.75, 0.145), Vector3(-0.05, 0.80, 0.145), Vector3(0.20, 0.77, 0.143),
				Vector3(0.40, 0.64, 0.13), Vector3(0.56, 0.45, 0.107), Vector3(0.66, 0.37, 0.076)], paint)
		s.box(Vector3(side * 0.679, 0.267, -0.012), Vector3(0.24, 0.074, 1.42), paint, true)
		s.box(Vector3(side * 0.794, 0.289, -0.012), Vector3(0.021, 0.027, 1.41), chrome)
		s.box(Vector3(side * (x - 0.035), 0.77, -1.79), Vector3(0.052, 0.22, 0.064), chrome)
		var lamp := Vector2(side * (x - 0.043), 0.902)
		_saloon30_housing(s, lamp, [Vector2(-1.94, 0.143), Vector2(-1.87, 0.147),
				Vector2(-1.73, 0.118), Vector2(-1.67, 0.065)], chrome)
		_plate(heads, Vector3(lamp.x, lamp.y, -1.941), Vector2(0.253, 0.253), Vector3.FORWARD, fin(Color.WHITE), true)
		var tail := Vector2(side * (x - 0.01), 0.494)
		_saloon30_housing(s, tail, [Vector2(1.84, 0.075), Vector2(1.965, 0.075)], chrome)
		_plate(tails, Vector3(tail.x, tail.y, 1.967), Vector2(0.122, 0.122), Vector3.BACK, fin(Color.WHITE), true)
		# Two doors per flank, defined by their shuts, handles and the window pillars.
		for z: float in [-0.48, 0.25, 1.04]:
			var foot := 0.325 if z < 1.0 else 0.60
			_decal(s, c, side, [Vector2(z - 0.010, foot), Vector2(z + 0.010, foot),
					Vector2(z + 0.010, 1.026), Vector2(z - 0.010, 1.026)], dark, 0.007, 3)
		for z: float in [0.12, 0.90]:
			_decal(s, c, side, [Vector2(z - 0.064, 0.925), Vector2(z + 0.064, 0.925),
					Vector2(z + 0.064, 0.95), Vector2(z - 0.064, 0.95)], chrome, 0.012, 2)
		_decal(s, c, side, [Vector2(-0.49, 0.996), Vector2(0.97, 0.995),
				Vector2(0.97, 1.012), Vector2(-0.49, 1.013)], chrome, 0.011, 6)
		for i in 6:
			var z := -1.44 + i * 0.082
			_decal(s, c, side, [Vector2(z, 0.74), Vector2(z + 0.042, 0.74),
					Vector2(z + 0.021, 0.91), Vector2(z - 0.021, 0.91)], dark, 0.008, 1)
		s.box(Vector3(side * 0.30, 0.38, -2.18), Vector3(0.060, 0.08, 0.20), dark)
		s.box(Vector3(side * 0.32, 0.37, 2.12), Vector3(0.065, 0.08, 0.19), dark)
	_saloon30_housing(s, Vector2(0.0, 0.727), [Vector2(1.84, 0.275), Vector2(2.085, 0.307),
			Vector2(2.135, 0.307), Vector2(2.225, 0.266)], paint)
	_plate(s, Vector3(0.0, 0.727, 2.227), Vector2(0.49, 0.49), Vector3.BACK, fin(Color("#282a2d")), true)
	s.box(Vector3(0.0, 0.38, -2.285), Vector3(1.48, 0.067, 0.054), chrome, true)
	s.box(Vector3(0.0, 0.37, 2.253), Vector3(1.40, 0.067, 0.065), chrome, true)


## The TT's active spoiler (F 2026-11-27: "a small spoiler that slides out", as on the 8J): a blade
## in the paint with a dark underside, lying flush on the deck's end; car.gd lifts it SPOILER_LIFT
## with speed. Its own small mesh in the body's material (+1 draw call, the TT only).
const SPOILER_LIFT := 0.08
static func tt_spoiler(paint: Array) -> ArrayMesh:
	var s := Shape.new()
	var y := _top_y(SCULPT["player_tt"], 1.88, 0.0)
	s.box(Vector3(0.0, y + 0.02, 1.88), Vector3(1.2, 0.03, 0.16), paint)
	s.box(Vector3(0.0, y - 0.01, 1.88), Vector3(1.12, 0.03, 0.12), fin(TRIM), true)
	return s.mesh()


## "87" as two seven-segment digits on a door (side `sgn`), centred on (y, z), laid on the body.
static func _digits(s: Shape, c: Dictionary, sgn: float, y: float, z: float, f: Array) -> void:
	var h := 0.12
	var w := 0.09
	var t := 0.026
	# A reader facing the right side (+x) reads from the tail to the nose (larger z first).
	var first := 0.065 * sgn
	var bar := func(z0: float, z1: float, y0: float, y1: float) -> void:
		_decal(s, c, sgn, [Vector2(z0, y0), Vector2(z1, y0), Vector2(z1, y1), Vector2(z0, y1)], f, 0.024, 1)
	for d in 2:
		var cz := z + (first if d == 0 else -first)
		# The digit's right edge (as read) is towards -z on the right side, +z on the left.
		var rz := cz - sgn * w * 0.5
		var lz := cz + sgn * w * 0.5
		bar.call(minf(lz, rz), maxf(lz, rz), y + h - t * 0.5, y + h + t * 0.5)
		bar.call(rz - t * 0.5, rz + t * 0.5, y - h, y + h)
		if d == 0:
			bar.call(minf(lz, rz), maxf(lz, rz), y - t * 0.5, y + t * 0.5)
			bar.call(minf(lz, rz), maxf(lz, rz), y - h - t * 0.5, y - h + t * 0.5)
			bar.call(lz - t * 0.5, lz + t * 0.5, y - h, y + h)


## Close-up parts built with the same flat faces and finishes as the road cars. Build the
## right half in +X and mirror it via Shape.xform so the winding and lighting follow it.
class HeroBody extends Shape:
	static func fixed(colour: Color) -> Array:
		return [colour, Vector2(FIXED, 0.0)]

	const AXLE_Y := 0.295
	var enamel: Array
	var registration := ""
	var letters: Array[Rect2i]
	var window_base := Vector2(0.763, 0.909)
	var window_lean := 0.31
	var heads := Shape.new()
	var tails := Shape.new()
	var reversing := Shape.new()
	var rubber := fixed(Color("#222429"))
	var plastic := fixed(Color("#34363b"))
	var gap := fixed(Color("#101117"))
	var silver := fixed(Color("#c3c7ca"))
	var glass := fixed(Color("#233242"))
	var lamp := fixed(Color.WHITE)

	## Subclasses fill the same three surfaces and give the wing its roof attachment.
	func build(_paint: Array, _stripes: Array, _wing: bool) -> void:
		pass


	## Build a matching pair of body, lamp and reversing details.
	func mirror(side: float) -> void:
		xform.basis = Basis.from_scale(Vector3(side, 1, 1))
		heads.xform = xform
		tails.xform = xform
		reversing.xform = xform

	## A solid bezel returns into the rear sheet along all four edges.
	func rear_bezel(z: float, bottom: Vector3, top: Vector3, depth: float) -> void:
		panel(self, z, bottom, top, gap)
		var ring: Array[Vector3] = [Vector3(bottom.x, bottom.z, z), Vector3(bottom.y, bottom.z, z),
				Vector3(top.y, top.z, z), Vector3(top.x, top.z, z)]
		var normals: Array[Vector3] = [Vector3.DOWN, Vector3.RIGHT, Vector3.UP, Vector3.LEFT]
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			quad(a, b, b - Vector3.BACK * depth, a - Vector3.BACK * depth, gap, normals[i])

	## The bright lens sits 14 mm proud of the clear block. Both share its outline.
	func clear_panel(z: float, bottom: Vector3, top: Vector3, finish: Array) -> void:
		panel(self, z, bottom, top, finish)
		panel(reversing, z + 0.014, bottom, top, lamp)

	## Draw the registration directly in the mesh with the garage's pixel font.
	func _plate_face(y: float, z: float) -> void:
		panel(self, z, Vector3(-0.28, 0.28, y - 0.061), Vector3(-0.28, 0.28, y + 0.061), fixed(PLATE))
		panel(self, z + 0.014, Vector3(-0.28, -0.234, y - 0.061),
				Vector3(-0.28, -0.234, y + 0.061), fixed(Color("#21549b")))
		var px := 0.475 / PixelFont.width(registration)
		for r in letters:
			var left := -0.215 + px * r.position.x
			var right := left + px * r.size.x
			var top := y + 0.042 - 0.012 * (r.position.y - PixelFont.BODY)
			panel(self, z + 0.014, Vector3(left, right, top - r.size.y * 0.012), Vector3(left, right, top), gap)

	## A two-centimetre surround follows the fascia with a shallow return to the plate.
	func rear_registration(y: float, z: float, rim: Array, half_height := 0.081, depth := 0.02) -> void:
		var surround: Array[Vector2] = [Vector2(-0.30, -half_height), Vector2(0.30, -half_height),
				Vector2(0.30, half_height), Vector2(-0.30, half_height)]
		for i in surround.size():
			var a := surround[i]
			var b := surround[(i + 1) % surround.size()]
			var outside_a := Vector3(a.x, a.y + y, z + 0.014)
			var outside_b := Vector3(b.x, b.y + y, z + 0.014)
			var inside_a := Vector3(signf(a.x) * 0.28, signf(a.y) * 0.061 + y, z)
			var inside_b := Vector3(signf(b.x) * 0.28, signf(b.y) * 0.061 + y, z)
			quad(outside_a, outside_b, inside_b, inside_a, rim, Vector3.BACK)
			quad(outside_a, outside_b, outside_b - Vector3.BACK * depth, outside_a - Vector3.BACK * depth,
					rim, Vector3(a.x + b.x, a.y + b.y, 0))
		_plate_face(y, z)

	## A short, dark steel outlet stays tucked into the underbody with its bore facing aft.
	func short_tailpipe(outlet: Vector3) -> void:
		var old := xform
		xform = Transform3D(Basis(Vector3.UP, -PI / 2), outlet)
		var steel := fixed(Color("#65686b"))
		turn(Vector3.ZERO, [Vector2(-0.24, 0.034), Vector2(0, 0.034), Vector2(0, 0.027),
				Vector2(-0.038, 0.027), Vector2(-0.038, 0)], [plastic, steel, rubber, gap], 10)
		xform = old

	## Fit the common glass graphics to the opening, with a continuous chamfer
	## from the roof and pillars to the inset pane.
	func inset_backlight(lower: Array[Vector3], upper: Array[Vector3], cover: Array, wipe: bool, stop_half: float) -> void:
		var slope := upper[0] - lower[0]
		var normal := slope.cross(Vector3.LEFT).normalized()
		var base := lower[0] - normal * 0.027
		var low_width := lower[2].x - 0.025
		var high_width := upper[2].x - 0.025
		var screen := func(x: float, t: float, lift := 0.0) -> Vector3:
			var width := lerpf(low_width, high_width, inverse_lerp(0.046, 0.952, t))
			var hatch_width := lerpf(0.558, 0.45, inverse_lerp(0.046, 0.952, t))
			return base + slope * t + Vector3.RIGHT * x * width / hatch_width + normal * lift
		var foot: Vector3 = screen.call(0.558, 0.046)
		var head: Vector3 = screen.call(0.45, 0.952)
		quad(lower[0], lower[1], foot, screen.call(0.0, 0.046), rubber, normal)
		tri(lower[1], lower[2], foot, rubber, normal)
		quad(upper[0], upper[1], head, screen.call(0.0, 0.952), rubber, normal)
		tri(upper[1], upper[2], head, rubber, normal)
		quad(lower[2], upper[2], head, foot, rubber, normal)
		_glass_layers(screen, cover)
		# Each half supplies half the stop lens. The wiper crosses the centreline once.
		var stop_lower: Vector3 = screen.call(0.0, 0.846, 0.014)
		var stop_upper: Vector3 = screen.call(0.0, 0.901, 0.014)
		var stop_edge := Vector3.RIGHT * stop_half
		tails.quad(stop_lower, stop_lower + stop_edge, stop_upper + stop_edge, stop_upper, lamp, normal)
		if wipe and xform.basis.x.x > 0.0:
			var pivot: Vector3 = screen.call(-0.265, 0.073, 0.037)
			var tip: Vector3 = screen.call(0.085, 0.176, 0.037)
			line([pivot, tip], 0.016, normal, plastic)
			line([screen.call(-0.123, 0.145, 0.050), screen.call(0.369, 0.198, 0.050)], 0.019, normal, gap)

	## The sky band sits over the shelf and seat silhouettes. Three copper traces
	## stay separate from the shapes underneath at grazing angles.
	func _glass_layers(screen: Callable, cover: Array) -> void:
		var foot: Vector3 = screen.call(0.558, 0.046)
		var head: Vector3 = screen.call(0.45, 0.952)
		var split := foot.lerp(head, (0.66 - 0.046) / (0.952 - 0.046))
		quad(screen.call(0, 0.046), foot, split, screen.call(0, 0.66), fixed(Color("#354958")), Vector3.BACK)
		quad(screen.call(0, 0.66), split, head, screen.call(0, 0.952), fixed(Color("#698399")), Vector3.BACK)
		# Silhouettes in the lower reflection. Shelf, shoulders and headrests
		# occupy adjacent regions, with three muted copper heater traces above.
		var seat := fixed(Color("#273846"))
		quad(screen.call(0, 0.05, 0.014), screen.call(0.55, 0.05, 0.014),
				screen.call(0.531, 0.182, 0.014), screen.call(0, 0.182, 0.014), cover, Vector3.BACK)
		quad(screen.call(0.042, 0.182, 0.014), screen.call(0.496, 0.182, 0.014),
				screen.call(0.44, 0.34, 0.014), screen.call(0.098, 0.34, 0.014), seat, Vector3.BACK)
		quad(screen.call(0.16, 0.34, 0.014), screen.call(0.378, 0.34, 0.014),
				screen.call(0.378, 0.507, 0.014), screen.call(0.16, 0.507, 0.014), seat, Vector3.BACK)
		quad(screen.call(0.16, 0.507, 0.014), screen.call(0.378, 0.507, 0.014),
				screen.call(0.353, 0.55, 0.014), screen.call(0.185, 0.55, 0.014), seat, Vector3.BACK)
		for t: float in [0.235, 0.416, 0.597]:
			var x := 0.55 - 0.12 * t
			quad(screen.call(0, t, 0.028), screen.call(x, t, 0.028), screen.call(x, t + 0.012, 0.028),
					screen.call(0, t + 0.012, 0.028), fixed(Color("#605958")), Vector3.BACK)

	## The red reflectors stay on the body below the main lenses.
	func reflector(z: float, inner: float, outer: float, y: float) -> void:
		panel(self, z, Vector3(inner, outer, y), Vector3(inner, outer, y + 0.039), fixed(Color("#b62c24")))

	## Scale the garage's glow without changing the shared paint or stripe finish.
	func _shade(f: Array, share: float, dark := 0.0) -> Array:
		var tag: Vector2 = f[1]
		if tag.x == HERO:
			tag.y *= share
		return [(f[0] as Color).darkened(dark), tag]

	func _course(target: Shape, a: Vector2, b: Vector2, bottom: float, top: float, f: Array) -> void:
		target.quad(Vector3(a.x, bottom, a.y), Vector3(b.x, bottom, b.y),
				Vector3(b.x, top, b.y), Vector3(a.x, top, a.y), f, Vector3(a.y - b.y, 0, b.x - a.x))

	## Fade the glass up towards a cool sky reflection. Do it on the vertices so
	## the windscreen, side windows and rear light share the opaque body material.
	func tint_from(first: int, bottom: float, top: float) -> void:
		var base: Color = glass[0]
		for i in range(first, pos.size()):
			var t := clampf(inverse_lerp(bottom, top, pos[i].y), 0.0, 1.0)
			col[i] = base.lerp(Color("#52697c"), t)

	## Flat strip along a panel edge. The points include the clearance from the panel.
	func line(points: Array[Vector3], width: float, face: Vector3, finish: Array) -> void:
		for i in points.size() - 1:
			var a := points[i]
			var b := points[i + 1]
			var v := face.cross(b - a).normalized() * width * 0.5
			quad(a - v, a + v, b + v, b - v, finish, face)

	## Revolve a tyre or rim cross-section from the axle's inboard side to the outer face.
	## Each point is (offset along axle, radius). Each interval has its own finish.
	func turn(hub: Vector3, profile: Array[Vector2], finishes: Array, sides: int) -> void:
		for i in sides:
			var a := Vector3.UP.rotated(Vector3.RIGHT, TAU * i / sides)
			var b := Vector3.UP.rotated(Vector3.RIGHT, TAU * ((i + 1) % sides) / sides)
			for j in profile.size() - 1:
				var p := profile[j]
				var q := profile[j + 1]
				var u := hub + Vector3.RIGHT * p.x
				var v := hub + Vector3.RIGHT * q.x
				var normal := (a + b) * 0.5 * (q.x - p.x) + Vector3.RIGHT * (p.y - q.y)
				if q.y == 0.0:
					tri(u + a * p.y, u + b * p.y, v, finishes[j], normal)
				elif p.y == 0.0:
					tri(u, v + a * q.y, v + b * q.y, finishes[j], normal)
				else:
					quad(u + a * p.y, u + b * p.y, v + b * q.y, v + a * q.y, finishes[j], normal)

	## A crowned tread, two shoulders, raised bead and rolled steel lip. The cover sits
	## over the recessed dark steel dish. Keep the tread off the arch even at the top.
	func steel_wheel(hub: Vector3, radius: float, width: float, rim: float, sides := 32) -> void:
		var w := width * 0.5
		var tyre := fixed(Color("#27272a"))
		var tread := fixed(Color("#1c1c1e"))
		var first := pos.size()
		turn(hub, [Vector2(-w, 0), Vector2(-w, radius - 0.04), Vector2(-w * 0.84, radius - 0.009),
				Vector2(-w * 0.68, radius), Vector2(-0.026, radius), Vector2(-0.019, radius),
				Vector2(0.019, radius), Vector2(0.026, radius), Vector2(w * 0.68, radius), Vector2(w * 0.84, radius - 0.009),
				Vector2(w, radius - 0.04), Vector2(w, rim + 0.054), Vector2(w - 0.006, rim + 0.023),
				Vector2(w - 0.003, rim + 0.014), Vector2(w - 0.01, rim + 0.007),
				Vector2(w, rim + 0.005), Vector2(w, rim - 0.002), Vector2(w - 0.011, rim - 0.007),
				Vector2(w - 0.011, 0)],
				[gap, tyre, tread, tread, gap, tread, gap, tread, tread, tyre, tyre, tyre, rubber, gap, plastic, silver, plastic, gap], sides)
		smooth_from(first)

	## One inboard disc, crowned tread and a shallow hub dish. Leave the broad
	## outer shoulder intact and spend the saved sections on the visible rim.
	func road_wheel(hub: Vector3, radius: float, width: float, rim: float, sides: int, cap := true) -> void:
		var w := width * 0.5
		var tread := fixed(Color("#222225"))
		var profile: Array[Vector2] = [Vector2(-w, 0), Vector2(-w, radius - 0.038), Vector2(-w * 0.71, radius),
				Vector2(w * 0.71, radius), Vector2(w, radius - 0.034), Vector2(w, rim + 0.008)]
		var finishes := [gap, rubber, tread, rubber, rubber]
		if cap:
			profile.append_array([Vector2(w - 0.015, rim - 0.008), Vector2(w - 0.015, 0)])
			finishes.append_array([plastic, gap])
		var first := pos.size()
		turn(hub, profile, finishes, sides)
		smooth_from(first)

	## A clear opening through the side sheet. Return the flared lip into a dark
	## wheelhouse behind the tyre. Straight legs below the axle meet the sill.
	func arch_liner(z: float, flare: Array) -> void:
		var hub := Vector3(0, AXLE_Y, z)
		for i in range(-1, 15):
			var a := Vector3.FORWARD.rotated(Vector3.RIGHT, PI * clampi(i, 0, 14) / 14.0)
			var b := Vector3.FORWARD.rotated(Vector3.RIGHT, PI * clampi(i + 1, 0, 14) / 14.0)
			var u := hub + Vector3.DOWN * (0.065 if i == -1 else 0.0)
			var v := hub + Vector3.DOWN * (0.065 if i == 14 else 0.0)
			var ua := u + a * 0.38 + Vector3.RIGHT * 0.812
			var va := v + b * 0.38 + Vector3.RIGHT * 0.812
			var ub := u + a * 0.349 + Vector3.RIGHT * 0.833
			var vb := v + b * 0.349 + Vector3.RIGHT * 0.833
			var uc := u + a * 0.34 + Vector3.RIGHT * 0.828
			var vc := v + b * 0.34 + Vector3.RIGHT * 0.828
			var ud := u + a * 0.34 + Vector3.RIGHT * 0.55
			var vd := v + b * 0.34 + Vector3.RIGHT * 0.55
			if i >= 0 and i < 14:
				quad(ua, va, Vector3(0.812, 0.68, va.z), Vector3(0.812, 0.68, ua.z), enamel, Vector3.RIGHT)
			quad_flat(ua, va, vb, ub, flare, Vector3.RIGHT)
			quad_flat(ub, vb, vc, uc, flare, Vector3.RIGHT)
			quad(uc, vc, vd, ud, gap, -a - b)
			tri(ud, vd, Vector3(0.55, 0.23, z), gap, Vector3.RIGHT)
		box(Vector3(0.708, 0.228, z + 0.35), Vector3(0.203, 0.187, 0.018), rubber)

	## A trapezoidal lens or fascia panel. Rows are (inside X, outside X, height).
	func panel(target: Shape, z: float, bottom: Vector3, top: Vector3, f: Array) -> void:
		target.quad(Vector3(bottom.x, bottom.z, z), Vector3(bottom.y, bottom.z, z),
				Vector3(top.y, top.z, z), Vector3(top.x, top.z, z), f, Vector3(0, 0, signf(z)))

	func _pane(z: float, y: float, lift := 0.0) -> Vector3:
		return Vector3(window_base.x - (y - window_base.y) * window_lean + lift, y, z)

	## Each pane gets a continuous rubber surround, including clipped corners.
	func _window(outline: Array[Vector2]) -> void:
		var border: Array[Vector3] = []
		for p in outline:
			border.append(_pane(p.x, p.y, 0.005))
		var first := pos.size()
		for i in range(1, border.size() - 1):
			tri(border[0], border[i], border[i + 1], glass, Vector3.RIGHT)
		tint_from(first, 0.938, 1.35)
		for i in border.size():
			border[i].x += 0.003
		border.append(border[0])
		line(border, 0.024, Vector3.RIGHT, rubber)

	## Short pedestal and a tapered mirror case, with a rear-facing silvered insert.
	func mirror_case(z: float, rise: float) -> void:
		box(Vector3(0.768, 0.969 + rise, z - 0.068), Vector3(0.088, 0.044, 0.072), rubber, true)
		var outline: Array[Vector2] = [Vector2(0.755, 0.972), Vector2(0.875, 0.976), Vector2(0.897, 0.992),
				Vector2(0.894, 1.052), Vector2(0.878, 1.069), Vector2(0.769, 1.064), Vector2(0.746, 1.035)]
		var centre := Vector2(0.823, 1.018)
		for i in outline.size():
			var p := outline[i]
			var q := outline[(i + 1) % outline.size()]
			var a := Vector3(p.x, p.y + rise, z)
			var b := Vector3(q.x, q.y + rise, z)
			var c := Vector3(centre.x, centre.y + rise, z)
			var d := c + Vector3.FORWARD * 0.099
			var e := d.lerp(a + Vector3.FORWARD * 0.099, 0.76)
			var f := d.lerp(b + Vector3.FORWARD * 0.099, 0.76)
			quad(a, b, f, e, plastic, a + b - c * 2)
			tri(d, e, f, rubber, Vector3.FORWARD)
			quad(a, b, c.lerp(b, 0.815), c.lerp(a, 0.815), rubber, Vector3.BACK)
			tri(c, c.lerp(a, 0.815), c.lerp(b, 0.815), fixed(Color("#849aa9")), Vector3.BACK)

## FSŁ Bolonez Karo. Dimensions from refs/cars/bolonez, in metres. Z is measured from
## the bumper midpoint. The sill, side glass and hatch follow the MR '93 drawing.
class Bolonez extends HeroBody:
	const FRONT := -1.349
	const REAR := 1.16
	const HATCH := Vector2(1.085, 1.335)

	func build(paint: Array, stripes: Array, wing: bool) -> void:
		enamel = paint
		for side: float in [1.0, -1.0]:
			mirror(side)
			_wheel(Vector3(0.687, AXLE_Y, FRONT))
			_wheel(Vector3(0.676, AXLE_Y, REAR))
			_flank()
			arch_liner(FRONT, enamel)
			arch_liner(REAR, enamel)
			_bumper(-1.0, FRONT)
			_bumper(1.0, REAR)
			_cabin(_bonnet())
			_windows()
			_end_panel(-2.07, 0.772)
			_end_panel(2.07, 0.839)
			_front()
			_rear()
		mirror(1.0)
		_centre_trim()
		rear_registration(0.707, 2.090, plastic)
		short_tailpipe(Vector3(0.405, 0.211, 2.146))
		_wipers()
		box(Vector3(0, 0.245, 0), Vector3(1.12, 0.075, 4.11), gap, true)
		box(Vector3(0, 0.249, -0.095), Vector3(1.608, 0.04, 1.73), rubber, true)
		if wing:
			# Same mount as _sculpt_meshes, 5 cm aft of the roof break.
			gt_wing(HATCH.x + 0.05, HATCH.y, plastic, stripes, 1.75)

	## The four swept vents are openings in the cover. The scalloped inner edges roll
	## down towards the steel behind them. Four recessed studs surround a plain cap.
	func _wheel(hub: Vector3) -> void:
		road_wheel(hub, AXLE_Y, 0.185, 0.165, 20)
		var light := fixed(Color("#dde0df"))
		var grey := fixed(Color("#858990"))
		turn(hub, [Vector2(0.083, 0.159), Vector2(0.098, 0.157), Vector2(0.103, 0.149),
				Vector2(0.103, 0.141)], [grey, light, silver], 24)
		turn(hub, [Vector2(0.109, 0.084), Vector2(0.115, 0)], [silver], 24)
		const CURVE := [0.141, 0.096, 0.091, 0.141]
		for i in 24:
			var a := Vector3.UP.rotated(Vector3.RIGHT, TAU * i / 24.0)
			var b := Vector3.UP.rotated(Vector3.RIGHT, TAU * ((i + 1) % 24) / 24.0)
			var inner := hub + Vector3.RIGHT * 0.109
			var outer := hub + Vector3.RIGHT * 0.103
			var k := (i + 1) % 6
			if k >= 3:
				quad(inner + a * 0.084, inner + b * 0.084, outer + b * 0.141, outer + a * 0.141, silver, Vector3.RIGHT)
				continue
			var p := outer + a * float(CURVE[k])
			var q := outer + b * float(CURVE[k + 1])
			var drop := Vector3.LEFT * 0.017
			quad(inner + a * 0.084, inner + b * 0.084, q, p, silver, Vector3.RIGHT)
			var pa := p + drop + a * (0.0 if k == 0 else 0.008)
			var qb := q + drop + b * (0.0 if k == 2 else 0.008)
			quad(p, q, qb, pa, grey, a + b)
			quad(outer + a * 0.141, outer + b * 0.141, outer + b * 0.141 + drop,
					outer + a * 0.141 + drop, light, -a - b)
		# Square valve access between two vents.
		var valve := hub + Vector3(0.109, -0.096, 0.096)
		quad(valve + Vector3.UP * 0.016, valve + Vector3.BACK * 0.016, valve + Vector3.DOWN * 0.016,
				valve + Vector3.FORWARD * 0.016, gap, Vector3.RIGHT)
		for i in 4:
			var bolt := hub + Vector3.UP.rotated(Vector3.RIGHT, TAU * (i + 0.5) / 4.0) * 0.05
			turn(bolt, [Vector2(0.111, 0.015), Vector2(0.116, 0.011), Vector2(0.116, 0)], [grey, light], 5)

	## The upper flank rolls inward above the handles. Follow it with the shut lines.
	func _side(z: float, y: float, lift := 0.0) -> Vector3:
		return Vector3(0.812 - maxf(y - 0.68, 0.0) * 0.15 + lift, y, z)

	func _flank() -> void:
		var start := FRONT + 0.38
		var end := REAR - 0.38
		side_rect(0.812, 1, 0.23, 0.68, start, end, enamel)
		side_rect(0.812, 1, 0.554, 0.68, -2.07, FRONT - 0.38, enamel)
		side_rect(0.812, 1, 0.554, 0.68, REAR + 0.38, 2.07, _shade(enamel, 0.55))
		side_rect(0.812, 1, 0.23, 0.554, -1.98, FRONT - 0.38, rubber)
		side_rect(0.812, 1, 0.23, 0.554, REAR + 0.38, 1.98, rubber)
		box(Vector3(0.795, 0.272, (start + end) / 2), Vector3(0.047, 0.092, end - start), plastic, true)
		# Pinched waist below the windows, continuing along the front wings.
		var belt: Array[Vector2] = [Vector2(-2.07, 0.772), Vector2(-1.91, 0.816), Vector2(-1.42, 0.867),
				Vector2(-0.94, 0.89), Vector2(1.93, 0.89), Vector2(2.07, 0.839)]
		for i in belt.size() - 1:
			var a := belt[i]
			var b := belt[i + 1]
			var p := _side(a.x, a.y)
			var q := _side(b.x, b.y)
			quad_flat(_side(a.x, 0.68), _side(b.x, 0.68), q, p, enamel, Vector3.RIGHT)
			quad_flat(p, q, Vector3(0.763, b.y + 0.019, b.x), Vector3(0.763, a.y + 0.019, a.x), enamel, Vector3.RIGHT)
		for z: float in [-0.84, 0.14]:
			var top := z + (0.02 if z < 0 else 0.01)
			line([_side(z, 0.313, 0.004), _side(z - 0.01, 0.55, 0.004), _side(z, 0.68, 0.004),
					_side(top, 0.89, 0.004), Vector3(0.767, 0.912, top)], 0.009, Vector3.RIGHT, gap)
		line([_side(1.083, 0.89, 0.004), _side(1.069, 0.74, 0.004), _side(1.045, 0.69, 0.004),
				_side(0.9, 0.59, 0.004), _side(0.8, 0.465, 0.004), _side(0.754, 0.314, 0.004)], 0.009, Vector3.RIGHT, gap)
		# Three separate mouldings with a fine bright upper edge and a dark undercut.
		for limits: Vector2 in [Vector2(-1.032, -0.856), Vector2(-0.844, 0.124), Vector2(0.136, 0.845)]:
			var mid := (limits.x + limits.y) * 0.5
			box(Vector3(0.816, 0.54, mid), Vector3(0.024, 0.075, limits.y - limits.x), rubber, true)
			side_rect(0.829, 1, 0.516, 0.569, limits.x, limits.y, plastic)
			side_rect(0.83, 1, 0.567, 0.574, limits.x, limits.y, fixed(Color("#797c82")))
		for z: float in [0.027, 0.93]:
			box(_side(z, 0.79), Vector3(0.025, 0.08, 0.158), rubber, true)
			side_rect(0.81, 1, 0.763, 0.806, z - 0.062, z + 0.047, gap)
			box(Vector3(0.814, 0.799, z - 0.007), Vector3(0.012, 0.021, 0.108), plastic, true)
			side_rect(0.811, 1, 0.783, 0.795, z + 0.055, z + 0.067, silver)
		box(_side(-1.046, 0.741), Vector3(0.019, 0.049, 0.093), rubber)
		side_rect(0.816, 1, 0.723, 0.759, -1.087, -1.005, fixed(Color("#e98528")))
		side_rect(0.817, 1, 0.747, 0.754, -1.082, -1.01, fixed(Color("#ffc774")))

	## Wrap the moulded bumper round a chamfered corner. Each row gives its height,
	## projection in Z and half width, from the chin up to the shelf below the lamps.
	func _bumper(direction: float, axle: float) -> void:
		var rows: Array[Vector3] = [Vector3(0.225, 2.087, 0.815), Vector3(0.313, 2.123, 0.823),
				Vector3(0.37, 2.151, 0.829), Vector3(0.466, 2.152, 0.832), Vector3(0.509, 2.144, 0.83),
				Vector3(0.516, 2.132, 0.821), Vector3(0.537, 2.132, 0.821), Vector3(0.548, 2.115, 0.819),
				Vector3(0.554, 2.07, 0.812)]
		var finishes := [rubber, plastic, plastic, plastic, rubber, rubber, plastic, plastic]
		if direction > 0:
			# The lower skirt steps 4 cm inside the rounded, full-width bumper.
			rows[0].x += 0.012
			rows[0].y -= 0.004
			rows[1].y -= 0.04
			finishes[1] = rubber
		var prev: Array[Vector3] = []
		for i in rows.size():
			var row := rows[i]
			var z := direction * row.y
			if direction > 0 and i < rows.size() - 1:
				z += 0.018
			var edge := axle + direction * (0.38 if row.x < 0.33 else lerpf(0.38, 0.278, (row.x - 0.33) / 0.228))
			# A constant bevel down the corner keeps each face planar. The top
			# shelf meets the square corner at the exact foot of the fender.
			var ring: Array[Vector3] = [Vector3(0, row.x, z), Vector3(0.71, row.x, z),
					Vector3(row.z - 0.007, row.x, z - direction * 0.021), Vector3(row.z, row.x, z - direction * 0.045),
					Vector3(row.z, row.x, edge)]
			if i == rows.size() - 1:
				ring[2] = Vector3(0.812, row.x, z)
				ring[3] = ring[2]
			if i > 0:
				var out := Vector3.UP if i == rows.size() - 1 else Vector3(1, 0, direction)
				for j in ring.size() - 1:
					if ring[j] == ring[j + 1]:
						tri(prev[j], prev[j + 1], ring[j], finishes[i - 1], out)
					else:
						quad_flat(prev[j], prev[j + 1], ring[j + 1], ring[j], finishes[i - 1], out)
				var inset := Vector3.LEFT * 0.023
				quad(prev[4], ring[4], ring[4] + inset, prev[4] + inset, rubber, Vector3(0, 0, -direction))
			else:
				for j in ring.size() - 1:
					tri(Vector3(0, row.x, edge), ring[j], ring[j + 1], rubber, Vector3.DOWN)
			prev = ring

	## Pressed bonnet ribs flank a flat centre. The narrow bands at the wings are the
	## panel gaps, part of the loft so they stay flush through the roll at the nose.
	func _bonnet() -> Array[Vector3]:
		var prev: Array[Vector3] = []
		for p: Vector2 in [Vector2(-2.07, 0.791), Vector2(-1.91, 0.835), Vector2(-1.42, 0.886), Vector2(-0.94, 0.909)]:
			var x := 0.685 + (p.x + 2.07) * 0.038
			var row: Array[Vector3] = [Vector3(0, p.y + 0.024, p.x), Vector3(0.282, p.y + 0.024, p.x),
					Vector3(0.303, p.y + 0.016, p.x), Vector3(x, p.y + 0.007, p.x),
					Vector3(x + 0.009, p.y + 0.007, p.x), Vector3(0.763, p.y, p.x)]
			if not prev.is_empty():
				for j in row.size() - 1:
					quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], gap if j == 3 else enamel, Vector3.UP)
			prev = row
		for i in 22:
			var x := 0.04 + i * 0.027
			var y := 0.936 if x < 0.3 else 0.928 - (x - 0.303) * 0.021
			line([Vector3(x, y - 0.004, -1.033), Vector3(x, y, -0.96)], 0.013, Vector3.UP, rubber)
		box(Vector3(0.396, 0.917, -1.086), Vector3(0.032, 0.012, 0.024), rubber)
		return prev

	## The screen and hatch are glazed in the roof loft itself. The centre is flat
	## across the blades, the last few centimetres turn down into the pillars.
	func _cabin(hood: Array[Vector3]) -> void:
		var profile: Array[Vector2] = [Vector2(-0.94, 0.909), Vector2(-0.917, 0.927), Vector2(-0.397, 1.332),
				Vector2(-0.373, 1.35), Vector2(-0.294, 1.38), Vector2(0.08, 1.39), Vector2(0.72, 1.38),
				Vector2(1.016, 1.359), HATCH, Vector2(1.146, 1.304), Vector2(1.786, 0.982),
				Vector2(1.823, 0.963), Vector2(1.93, 0.909), Vector2(2.07, 0.858)]
		var prev: Array[Vector3] = [hood[0], hood[1], hood[2], hood[3], hood[5]]
		for i in range(1, profile.size()):
			var z := profile[i].x
			var y := profile[i].y
			var x := _pane(z, y).x if z <= 1.93 else 0.763
			var crown := y + 0.03
			var row: Array[Vector3] = [Vector3(0, crown, z), Vector3(x - 0.118, crown, z),
					Vector3(x - 0.068, y + 0.022, z), Vector3(x - 0.046, y + 0.016, z), Vector3(x, y, z)]
			var pane := i == 2 or i == 10
			var seal := i in [1, 3, 9, 11]
			for j in row.size() - 1:
				if i == 10 and j < 2:
					if j == 0:
						inset_backlight(row, prev, fixed(Color("#475761")), true, 0.09)
					continue
				var f := enamel
				if i >= 12:
					f = _shade(enamel, 0.4, 0.045)
				elif i in [4, 5, 6, 7, 8] and j >= 2:
					f = _shade(enamel, 0.7, 0.09)
				if j < 3:
					if pane:
						f = glass if j < 2 else gap
					elif seal:
						f = gap
				# The bonnet's shut line is one extra band at the foot of the screen.
				if i == 1 and j == 3:
					tri(hood[3], hood[4], row[3], gap, Vector3.UP)
					prev[3] = hood[4]
				var first := pos.size()
				quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], f, Vector3.UP)
				if pane and j < 2:
					tint_from(first, 0.95, 1.35)
			if i <= 12:
				quad(prev[4], row[4], Vector3(0.763, 0.909, z), Vector3(0.763, 0.909, prev[4].z), enamel, Vector3.RIGHT)
			if i in [4, 5, 6, 7, 8]:
				# In the paint: a black hairline here breaks into dashes from behind.
				var gutter := Vector3.UP * 0.009
				quad(prev[4], prev[4] + gutter, row[4] + gutter, row[4], enamel, Vector3.RIGHT)
				quad(prev[4] + gutter, row[4] + gutter, row[4] + Vector3.LEFT * 0.023,
						prev[4] + Vector3.LEFT * 0.023, enamel, Vector3.UP)
			if i == 8:
				line([row[0] + Vector3.UP * 0.004, row[1] + Vector3.UP * 0.004], 0.012, Vector3.UP, gap)
			if i == 12:
				var shut: Array[Vector3] = []
				for p in row:
					shut.append(p + Vector3.UP * 0.014)
				line(shut, 0.014, Vector3.UP, gap)
			prev = row

	func _windows() -> void:
		_window([Vector2(-0.772, 0.939), Vector2(0.095, 0.939), Vector2(0.114, 1.348),
				Vector2(-0.298, 1.341), Vector2(-0.368, 1.315), Vector2(-0.771, 0.989)])
		_window([Vector2(0.202, 0.939), Vector2(1.049, 0.939), Vector2(1.03, 0.996),
				Vector2(0.795, 1.327), Vector2(0.218, 1.347)])
		_window([Vector2(1.159, 0.942), Vector2(1.481, 0.942), Vector2(1.514, 0.961),
				Vector2(1.52, 1.012), Vector2(1.5, 1.04), Vector2(0.985, 1.313), Vector2(0.896, 1.321)])
		line([_pane(0.797, 0.94, 0.011), _pane(0.795, 1.327, 0.011)], 0.026, Vector3.RIGHT, rubber)
		line([_pane(0.15, 0.909, 0.006), _pane(0.169, 1.372, 0.006)], 0.009, Vector3.RIGHT, gap)
		line([_pane(1.083, 0.909, 0.006), _pane(1.08, 0.982, 0.006), _pane(0.819, 1.351, 0.006)],
				0.009, Vector3.RIGHT, gap)
		line([_pane(-0.82, 0.909, 0.006), _pane(-0.808, 0.999, 0.006), _pane(-0.325, 1.357, 0.006),
				_pane(0.169, 1.372, 0.006), _pane(0.819, 1.351, 0.006)], 0.009, Vector3.RIGHT, gap)
		line([_pane(-0.815, 0.919, 0.01), _pane(1.078, 0.919, 0.01)], 0.017, Vector3.RIGHT, plastic)
		tri(_pane(-0.777, 0.939, 0.012), _pane(-0.648, 0.939, 0.012), _pane(-0.648, 1.087, 0.012), rubber, Vector3.RIGHT)
		mirror_case(-0.645, 0.0)

	## Both front wipers park in the same direction. The single rear one pivots
	## below the glass, offset to the left of the hatch centre.
	func _wipers() -> void:
		for x: float in [-0.55, 0.052]:
			box(Vector3(x, 0.961, -0.914), Vector3(0.042, 0.033, 0.037), rubber, true)
			line([Vector3(x, 0.977, -0.917), Vector3(x + 0.29, 1.023, -0.852)], 0.017, Vector3.FORWARD, plastic)
			line([Vector3(x + 0.061, 1.009, -0.864), Vector3(x + 0.29, 1.023, -0.852),
					Vector3(x + 0.52, 1.027, -0.844)], 0.018, Vector3(0, 0.78, -1), gap)

	func _end_panel(z: float, y: float) -> void:
		var row: Array[Vector3] = [Vector3(0, 0.554, z), _side(z, 0.554), _side(z, 0.68), _side(z, y),
				Vector3(0.763, y + 0.019, z)]
		if z < 0:
			row.append_array([Vector3(0.694, 0.798, z), Vector3(0.685, 0.798, z), Vector3(0.303, 0.807, z),
					Vector3(0.282, 0.815, z), Vector3(0, 0.815, z)])
		else:
			row.append_array([Vector3(0.717, 0.874, z), Vector3(0.695, 0.88, z), Vector3(0.645, 0.888, z),
					Vector3(0, 0.888, z)])
		var finish := _shade(enamel, 0.35, 0.06) if z > 0.0 else enamel
		for i in range(1, row.size() - 1):
			tri(row[0], row[i], row[i + 1], finish, Vector3(0, 0, signf(z)))

	## The grille widens upwards to meet the swept inner edges of the reflectors.
	## Only white bulbs live on the emissive mesh. The fluting, gaskets and amber
	## indicators retain their own colours even with the headlamps switched on.
	func _front() -> void:
		var lens := fixed(Color("#b5b7ab"))
		var glint := fixed(Color("#e7e6d7"))
		var amber := fixed(Color("#e08b35"))
		panel(self, -2.077, Vector3(0, 0.379, 0.605), Vector3(0, 0.461, 0.76), gap)
		for i in 4:
			var y := 0.615 + 0.037 * i
			var x := 0.361 + 0.018 * i
			quad(Vector3(0, y, -2.09), Vector3(x, y, -2.09), Vector3(x + 0.005, y + 0.01, -2.09),
					Vector3(0, y + 0.01, -2.09), plastic, Vector3.FORWARD)
			quad(Vector3(0, y + 0.01, -2.09), Vector3(x + 0.005, y + 0.01, -2.09),
					Vector3(x + 0.009, y + 0.018, -2.077), Vector3(0, y + 0.018, -2.077), rubber, Vector3.UP)
		# Headlamp surround returns into the wing, with a narrow wraparound indicator.
		panel(self, -2.093, Vector3(0.35, 0.81, 0.597), Vector3(0.428, 0.795, 0.781), rubber)
		panel(self, -2.095, Vector3(0.366, 0.701, 0.609), Vector3(0.435, 0.691, 0.77), lens)
		panel(heads, -2.098, Vector3(0.381, 0.684, 0.62), Vector3(0.443, 0.675, 0.757), lamp)
		panel(self, -2.101, Vector3(0.453, 0.662, 0.629), Vector3(0.456, 0.661, 0.639), silver)
		for i in 6:
			var x := 0.445 + i * 0.04
			panel(self, -2.102, Vector3(x, x + 0.004, 0.645), Vector3(x - 0.005, x - 0.001, 0.754), glint if i % 3 else lens)
		panel(self, -2.096, Vector3(0.712, 0.801, 0.61), Vector3(0.701, 0.787, 0.769), glint)
		panel(self, -2.1, Vector3(0.724, 0.789, 0.636), Vector3(0.718, 0.78, 0.746), fixed(Color("#ffca87")))
		panel(self, -2.102, Vector3(0.735, 0.777, 0.665), Vector3(0.731, 0.771, 0.724), amber)
		_lamp_case(-2.093, Vector3(0.35, 0.81, 0.597), Vector3(0.428, 0.795, 0.781), lens)
		# Lower air intake and two plain recessed fog lights.
		quad(Vector3(0, 0.268, -2.111), Vector3(0.34, 0.268, -2.111), Vector3(0.398, 0.356, -2.15),
				Vector3(0, 0.356, -2.15), gap, Vector3.FORWARD)
		for y: float in [0.29, 0.32, 0.348]:
			var z := -2.12 - (y - 0.268) * 0.44
			panel(self, z, Vector3(0, 0.35, y), Vector3(0, 0.353, y + 0.009), plastic)
		# The surround stops at the lens opening. No face spans the recess.
		var corners: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
		var centre := Vector3(0.537, 0.309, -2.164)
		for i in 4:
			var a := Vector3(corners[i].x, corners[i].y, 0)
			var b := Vector3(corners[(i + 1) % 4].x, corners[(i + 1) % 4].y, 0)
			var u := centre + a * Vector3(0.112, 0.058, 0)
			var v := centre + b * Vector3(0.112, 0.058, 0)
			quad(u, v, v + Vector3.BACK * 0.07, u + Vector3.BACK * 0.07, rubber, a + b)
			quad(u, v, centre + b * Vector3(0.089, 0.039, 0) + Vector3.BACK * 0.013,
					centre + a * Vector3(0.089, 0.039, 0) + Vector3.BACK * 0.013, gap, Vector3.FORWARD)
		panel(heads, -2.151, Vector3(0.448, 0.626, 0.27), Vector3(0.448, 0.626, 0.348), lamp)

	## Wrap the lens to the wing along the crease at 68 cm. The old single diagonal
	## cut through the end of the wing, leaving triangular patches at oblique angles.
	func _lamp_case(z: float, bottom: Vector3, top: Vector3, lens: Array, upper: Array = []) -> void:
		var end := signf(z) * 2.07
		var back := signf(z) * 2.018
		var last: Array[Vector3] = []
		for y: float in [bottom.z, 0.68, 0.731, top.z]:
			var t := inverse_lerp(bottom.z, top.z, y)
			var edge := Vector3(lerpf(bottom.y, top.y, t), y, z)
			var row: Array[Vector3] = [Vector3(lerpf(bottom.x, top.x, t), y, z), edge,
					_side(end, y, 0.007), _side(back, y, 0.007), _side(back, y)]
			if last.is_empty() or y == top.z:
				var normal := Vector3.DOWN if last.is_empty() else Vector3.UP
				var root := Vector3(row[0].x, y, end)
				quad(row[0], edge, row[2], root, rubber, normal)
				quad(row[2], row[3], row[4], _side(end, y), rubber, normal)
			if not last.is_empty():
				var f := upper if y > 0.731 and not upper.is_empty() else lens
				quad_flat(last[1], row[1], row[2], last[2], f, Vector3.RIGHT)
				quad_flat(last[2], row[2], row[3], last[3], f, Vector3.RIGHT)
				quad(last[3], row[3], row[4], last[4], rubber, Vector3(0, 0, -signf(z)))
				var depth := Vector3(0, 0, end - z)
				quad(last[0], row[0], row[0] + depth, last[0] + depth, rubber, Vector3.LEFT)
			last = row

	## Wide red and amber blocks sit at the ends of the hatch’s black plate band.
	func _rear() -> void:
		var red := fixed(Color("#85201f"))
		var amber := fixed(Color("#f18426"))
		panel(self, 2.075, Vector3(0, 0.545, 0.585), Vector3(0, 0.592, 0.831), plastic)
		panel(self, 2.079, Vector3(0, 0.531, 0.601), Vector3(0, 0.574, 0.815), rubber)
		line([Vector3(0.764, 0.864, 2.076), Vector3(0.757, 0.837, 2.076), Vector3(0.586, 0.837, 2.076),
				Vector3(0.532, 0.584, 2.076), Vector3(0, 0.584, 2.076)], 0.01, Vector3.BACK, gap)
		panel(self, 2.087, Vector3(0.516, 0.811, 0.579), Vector3(0.571, 0.789, 0.844), gap)
		panel(tails, 2.102, Vector3(0.533, 0.799, 0.595), Vector3(0.562, 0.784, 0.724), lamp)
		# The white insert and amber surround tile the same face of the lens.
		panel(self, 2.102, Vector3(0.572, 0.79, 0.733), Vector3(0.574, 0.789, 0.741), amber)
		panel(self, 2.102, Vector3(0.574, 0.585, 0.741), Vector3(0.589, 0.601, 0.805), amber)
		panel(self, 2.102, Vector3(0.68, 0.789, 0.741), Vector3(0.68, 0.782, 0.805), amber)
		panel(self, 2.102, Vector3(0.589, 0.782, 0.805), Vector3(0.593, 0.78, 0.821), amber)
		clear_panel(2.102, Vector3(0.585, 0.68, 0.741), Vector3(0.601, 0.68, 0.805), fixed(Color("#eee3ce")))
		_lamp_case(2.087, Vector3(0.516, 0.811, 0.579), Vector3(0.571, 0.789, 0.844), red, amber)
		reflector(2.114, 0.47, 0.638, 0.263)

	## Front plate and the small metal fittings that stay on this shell.
	func _centre_trim() -> void:
		box(Vector3(0, 0.433, -2.157), Vector3(0.566, 0.144, 0.022), gap, true)
		panel(self, -2.17, Vector3(-0.259, 0.259, 0.378), Vector3(-0.259, 0.259, 0.488), fixed(PLATE))
		for r: float in [0.049, 0.033]:
			var z := -2.1 + r * 0.1
			quad(Vector3(0, 0.686 + r, z), Vector3(r, 0.686, z), Vector3(0, 0.686 - r, z),
					Vector3(-r, 0.686, z), silver if r > 0.04 else rubber, Vector3.FORWARD)
		box(Vector3(0.135, 0.574, 2.08), Vector3(0.14, 0.026, 0.028), rubber)
		var door: Array[Vector3] = []
		for p: Vector2 in [Vector2(1.656, 0.656), Vector2(1.82, 0.656), Vector2(1.836, 0.765),
				Vector2(1.66, 0.765), Vector2(1.656, 0.656)]:
			door.append(_side(p.x, p.y, 0.005) * Vector3(-1, 1, 1))
		line(door, 0.007, Vector3.LEFT, gap)
		side_rect(-0.819, -1, 0.694, 0.711, 1.795, 1.812, rubber)


## Three-door hot hatch. Build each flank with a continuous return through the
## wheel openings. The two stripes share their edges with the painted panels.
class StripedHatch extends HeroBody:
	const FRONT := -1.203
	const REAR := 1.315
	const BELT := 0.925
	const NOSE := -1.91
	const CHIN := -1.878
	const TAIL_Z := 1.865
	const TRACK := 0.772
	const SILL := 0.775
	const REAR_HEM := 0.495
	var bands: Array
	var flank: Array
	var low: Array
	var rear_panel: Array
	var rear_low: Array
	var rear_stripes: Array
	var haunch: Array
	var bright := fixed(Color("#e1e1dc"))
	var steel := fixed(Color("#90959a"))
	var amber := fixed(Color("#f59325"))
	var mud := fixed(Color("#19191e"))


	func build(paint: Array, stripes: Array, wing: bool) -> void:
		enamel = paint
		bands = stripes
		flank = _shade(paint, 0.52)
		low = _shade(paint, 0.45, 0.12)
		# Keep the lamps distinct from the factory red at night.
		rear_panel = _shade(paint, 0.35)
		rear_low = _shade(paint, 0.35, 0.12)
		rear_stripes = _shade(stripes, 0.5)
		haunch = _shade(paint, 0.6)
		window_base = Vector2(0.742, BELT)
		window_lean = 0.365
		for side: float in [1.0, -1.0]:
			mirror(side)
			for z: float in [FRONT, REAR]:
				_pepperpot(Vector3(TRACK, AXLE_Y, z))
				_arch(z)
			_shell()
			_glasshouse()
			_side_trim()
			_front_bumper()
			_face()
			_tail()
			_rear_bumper()
		xform = Transform3D.IDENTITY
		tails.xform = xform
		_fittings()
		if wing:
			gt_wing(1.265, 1.39, plastic, stripes, 1.75)

	## One flat inboard disc and one broad tread. Spend the radial steps on the
	## eight openings of the pressed rim, with a single dark dish behind them.
	func _pepperpot(hub: Vector3) -> void:
		var tyre := fixed(Color("#29292d"))
		turn(hub, [Vector2(-0.105, 0), Vector2(-0.105, 0.27), Vector2(-0.081, AXLE_Y),
				Vector2(0.081, AXLE_Y), Vector2(0.105, 0.27), Vector2(0.105, 0.208),
				Vector2(0.099, 0.193), Vector2(0.108, 0.184), Vector2(0.108, 0.17),
				Vector2(0.098, 0.155)], [gap, mud, mud, rubber, tyre, rubber, steel, bright, silver], 24)
		turn(hub, [Vector2(0.078, 0.176), Vector2(0.078, 0)], [gap], 24)
		turn(hub, [Vector2(0.11, 0.099), Vector2(0.116, 0.075), Vector2(0.116, 0.036),
				Vector2(0.121, 0.029), Vector2(0.121, 0)], [silver, bright, steel, rubber], 24)
		for i in 24:
			var a := Vector3.UP.rotated(Vector3.RIGHT, TAU * i / 24.0)
			var b := Vector3.UP.rotated(Vector3.RIGHT, TAU * ((i + 1) % 24) / 24.0)
			var u := hub + Vector3.RIGHT * 0.11
			var v := hub + Vector3.RIGHT * 0.098
			var ia := u + a * 0.099
			var ib := u + b * 0.099
			var oa := v + a * 0.155
			var ob := v + b * 0.155
			if i % 3 != 1:
				quad_flat(ia, ib, ob, oa, silver, Vector3.RIGHT)
			else:
				var d := Vector3.LEFT * 0.034
				quad(ia, ib, ib + d, ia + d, steel, a + b)
				quad(oa, ob, ob + d, oa + d, steel, -a - b)
				quad(ia, oa, oa + d, ia + d, bright, b - a)
				quad(ib, ob, ob + d, ib + d, steel, a - b)
		for i in 4:
			var lug := hub + Vector3.UP.rotated(Vector3.RIGHT, i * PI * 0.5) * 0.055
			turn(lug, [Vector2(0.116, 0.014), Vector2(0.126, 0.011), Vector2(0.126, 0)], [steel, plastic], 6)

	## A box flare with clipped corners. Its trailing leg at the back rises
	## directly into the bumper, leaving daylight around the tyre at road level.
	func _arch(z: float) -> void:
		var back := z == REAR
		var hem := REAR_HEM if back else 0.23
		var side := rear_panel if back else flank
		var top := haunch if back else enamel
		var cut: Array[Vector2] = [Vector2(-0.344, 0.23), Vector2(-0.344, 0.4),
				Vector2(-0.27, 0.545), Vector2(-0.16, 0.621), Vector2(0.16, 0.621),
				Vector2(0.27, 0.545), Vector2(0.344, maxf(hem, 0.4))]
		var outer: Array[Vector2] = [Vector2(-0.445, 0.23), Vector2(-0.445, 0.43),
				Vector2(-0.339, 0.608), Vector2(-0.21, 0.699), Vector2(0.21, 0.699),
				Vector2(0.339, 0.608), Vector2(0.445, maxf(hem, 0.43))]
		if not back:
			cut.append(Vector2(0.344, hem))
			outer.append(Vector2(0.445, hem))
		var prev: Array[Vector3] = []
		for i in cut.size():
			var p := cut[i]
			var q := outer[i]
			var bulge := clampf((0.445 - absf(q.x)) / 0.235, 0, 1)
			var w := SILL + bulge * (0.092 if back else 0.065)
			var edge := Vector3(0.897, p.y, z + p.x)
			var lip := Vector3(0.897, lerpf(p.y, q.y, 0.38), z + lerpf(p.x, q.x, 0.38))
			var root := Vector3(w, q.y, z + q.x)
			var row: Array[Vector3] = [Vector3(0.58, edge.y, edge.z), edge, lip, root,
					Vector3(w, 0.735, root.z)]
			if i > 0:
				var inward := Vector3(0, cut[i - 1].x - p.x, p.y - cut[i - 1].y)
				quad(prev[0], row[0], edge, prev[1], gap, inward)
				tri(prev[0], row[0], Vector3(0.58, 0.23, z), mud, Vector3.RIGHT)
				quad(prev[1], edge, lip, prev[2], plastic, Vector3.RIGHT)
				quad_flat(prev[2], lip, root, prev[3], top if i == 4 else side, Vector3.RIGHT)
				if root.z != prev[3].z:
					quad_flat(prev[3], root, row[4], prev[4], side, Vector3.RIGHT)
					_shoulder(prev[4], row[4], back)
			if i == 0 or i == cut.size() - 1:
				var inner := Vector3(0.58, root.y, root.z)
				quad(row[0], edge, lip, inner, mud, Vector3.DOWN)
				tri(lip, root, inner, mud, Vector3.DOWN)
			prev = row

	## The waist pinches between the axles. Carry the rear swelling up into
	## a broad shelf beside the narrower cabin, visible over the tail lights.
	func _shoulder(a: Vector3, b: Vector3, back: bool) -> void:
		var deck: Array[Vector3] = []
		var ridge: Array[Vector3] = []
		for p: Vector3 in [a, b]:
			var t := clampf((-0.69 - p.z) / (-0.69 - NOSE), 0, 1)
			deck.append(Vector3(lerpf(window_base.x, 0.765, t), lerpf(BELT, 0.78, t), p.z))
			ridge.append(Vector3(p.x + 0.012, lerpf(0.846, 0.756, t), p.z))
		quad_flat(a, b, ridge[1], ridge[0], rear_panel if back else flank, Vector3.RIGHT)
		quad_flat(ridge[0], ridge[1], deck[1], deck[0], haunch if back else enamel, Vector3.UP)
		if a.z < -0.7:
			_join(_row(deck[0], 0.025), _row(deck[1], 0.025), Vector3.UP)

	## A common cross section keeps the paint breaks flush through every fold.
	func _row(edge: Vector3, crown := 0.0) -> Array[Vector3]:
		var y := edge.y + crown
		var z := edge.z
		return [Vector3(0, y, z), Vector3(0.09, y, z), Vector3(0.365, y, z),
				Vector3(edge.x - 0.09, y, z), Vector3(edge.x - 0.04, y - crown * 0.27, z), edge]

	func _join(a: Array[Vector3], b: Array[Vector3], normal: Vector3, body: Array = [], stripe: Array = []) -> void:
		for i in a.size() - 1:
			var f := enamel if body.is_empty() else body
			if i == 1:
				f = bands if stripe.is_empty() else stripe
			elif i == 4 and normal == Vector3.UP and body.is_empty():
				f = _shade(enamel, 0.72, 0.055)
			quad_flat(a[i], a[i + 1], b[i + 1], b[i], f, normal)

	func _shell() -> void:
		for ends: Vector2 in [Vector2(NOSE, FRONT - 0.445), Vector2(FRONT + 0.445, -0.69),
				Vector2(-0.69, REAR - 0.445), Vector2(REAR + 0.445, TAIL_Z)]:
			var back := ends.x > REAR
			_shoulder(Vector3(SILL, 0.735, ends.x), Vector3(SILL, 0.735, ends.y), back)
			var hem := REAR_HEM if back else 0.23
			var z := CHIN if ends.x < -1.9 else ends.x
			var foot := Vector3(SILL, hem, z)
			var top := Vector3(SILL, 0.735, ends.x)
			quad(foot, Vector3(SILL, hem, ends.y), Vector3(SILL, 0.735, ends.y), top, rear_low if back else low, Vector3.RIGHT)
			if ends.x < -1.9:
				tri(foot, Vector3(SILL, 0.438, NOSE), top, low, Vector3.RIGHT)
			quad(Vector3(0.58, hem, z), Vector3(SILL, hem, z), Vector3(SILL, hem, ends.y),
					Vector3(0.58, hem, ends.y), mud, Vector3.DOWN)
		# Close the floor between the wheel tubs and sweep it up to the rear hem.
		var floor_edge := Vector3(0.58, 0.23, CHIN)
		for end: Vector3 in [Vector3(0.58, 0.23, REAR), Vector3(0.58, REAR_HEM, REAR + 0.344),
				Vector3(0.58, REAR_HEM, TAIL_Z)]:
			quad(Vector3(0, floor_edge.y, floor_edge.z), floor_edge, end, Vector3(0, end.y, end.z), mud, Vector3.DOWN)
			floor_edge = end
		var nose := _row(Vector3(SILL, 0.735, NOSE))
		_join(_row(Vector3(SILL, 0.438, NOSE)), nose, Vector3.FORWARD)
		var bonnet := _row(Vector3(0.765, 0.78, NOSE), 0.025)
		_join(nose, bonnet, Vector3.FORWARD)
		tri(nose[5], Vector3(0.787, 0.756, NOSE), bonnet[5], flank, Vector3.FORWARD)
		_join(_row(Vector3(SILL, 0.23, CHIN)), _row(Vector3(SILL, 0.438, NOSE)), Vector3.FORWARD,
				_shade(enamel, 0.45, 0.1), _shade(bands, 0.45, 0.1))
		for i in 8:
			var x := 0.125 + i * 0.032
			line([Vector3(x, 0.941, -0.89), Vector3(x, 0.956, -0.765)], 0.015, Vector3.UP, rubber)

	func _glasshouse() -> void:
		var prev := _row(_pane(-0.69, BELT), 0.025)
		for p: Vector2 in [Vector2(-0.66, 0.954), Vector2(-0.286, 1.331),
				Vector2(-0.247, 1.36), Vector2(-0.155, 1.374), Vector2(0.4, 1.385),
				Vector2(1.16, 1.37)]:
			var roof := p.x > -0.25
			var row := _row(_pane(p.x, p.y), 0.052 if roof else 0.025)
			_house_side(prev[5], row[5])
			if p.x < -0.24:
				var first := pos.size()
				var screen := is_equal_approx(p.x, -0.286)
				for i in 5:
					var f := (glass if screen else rubber) if i < 3 else flank
					quad_flat(prev[i], row[i], row[i + 1], prev[i + 1], f, Vector3.UP)
					if i == 2 and screen:
						tint_from(first, 0.97, 1.36)
			else:
				_join(prev, row, Vector3.UP)
				var rail := Vector3(0.021, 0.015, 0)
				var base := Vector3(0.018, -0.01, 0)
				quad(prev[5] + base, row[5] + base, row[5] + rail, prev[5] + rail, rubber, Vector3.RIGHT)
				quad(prev[5] + rail, row[5] + rail, row[5], prev[5], plastic, Vector3.UP)
				quad(prev[5], row[5], row[5] + base, prev[5] + base, rubber, Vector3.DOWN)
			prev = row
		_spoiler(prev)
		_backlight()

	func _house_side(a: Vector3, b: Vector3) -> void:
		quad(a, b, _pane(b.z, BELT), _pane(a.z, BELT), flank, Vector3.RIGHT)

	## A folded extension of the roof with a kicked-up trailing edge. The
	## underside returns to the top of the window, below the optional GT feet.
	func _spoiler(front: Array[Vector3]) -> void:
		var root := _pane(1.3, 1.33)
		_house_side(front[5], root)
		var tip := _row(Vector3(0.625, 1.411, 1.432), 0.042)
		_join(front, tip, Vector3.UP)
		var lip := _row(Vector3(0.625, 1.379, 1.449), 0.026)
		var bottom := _frame(root)
		for i in 5:
			quad_flat(tip[i], tip[i + 1], lip[i + 1], lip[i], plastic, Vector3.BACK)
			quad_flat(lip[i], lip[i + 1], bottom[i + 1], bottom[i], rubber, Vector3.DOWN)
		quad_flat(front[5], tip[5], lip[5], root, _shade(enamel, 0.55, 0.09), Vector3.RIGHT)
		panel(tails, 1.463, Vector3(0, 0.213, 1.412), Vector3(0, 0.213, 1.437), lamp)

	## Rear screen coordinates. t goes up the slope, lift is measured normal
	## to the opaque pane, so the fittings stay clear even at grazing angles.
	func _screen(x: float, t: float, lift := 0.0) -> Vector3:
		var up := Vector3(0, 0.336, -0.46)
		return Vector3(x, 0.994, 1.76) + up * t + up.cross(Vector3.LEFT).normalized() * lift

	## Raise the pressed surround 26 mm off the pane and roll the outer
	## edge down to the side. The spoiler and hatch ledge use these same edges.
	func _frame(edge: Vector3) -> Array[Vector3]:
		var row := _row(edge)
		row[3] = edge + Vector3.LEFT * 0.126
		for i in 4:
			row[i] += Vector3(0, 0.021, 0.015)
		row[4] = edge + Vector3(-0.065, 0.034, 0.021)
		return row

	func _backlight() -> void:
		var a := _pane(1.76, 0.994)
		var b := _pane(1.3, 1.33)
		_house_side(b, a)
		_house_side(a, _pane(TAIL_Z, BELT))
		# The seal is a bevel down to the window. The two outer folds make
		# thick C pillars with a narrow sky-facing facet.
		var lower := _frame(a)
		var upper := _frame(b)
		var shade := _shade(enamel, 0.7, 0.13)
		for i in [3, 4]:
			var first := pos.size()
			quad_flat(lower[i], upper[i], upper[i + 1], lower[i + 1], enamel if i == 3 else flank, Vector3.BACK)
			for j in range(first, pos.size()):
				if pos[j].y > 1.3:
					col[j] = shade[0]
					uv[j] = shade[1]
		var foot := _screen(0.558, 0.046)
		var head := _screen(0.45, 0.952)
		quad(foot, head, upper[3], lower[3], rubber, Vector3.LEFT)
		quad(lower[0], lower[3], foot, _screen(0, 0.046), rubber, Vector3.UP)
		quad(upper[0], upper[3], head, _screen(0, 0.952), rubber, Vector3.BACK)
		_glass_layers(_screen, fixed(Color("#475761")))
		_join(lower, _row(_pane(TAIL_Z, BELT), 0.024), Vector3.UP, rear_panel, rear_stripes)

	## Recess the side windows within their rubber surrounds. The clipped
	## quarter window leaves a generous painted pillar aft of the rear seat.
	func _side_window(outline: Array[Vector2]) -> void:
		var centre := Vector2.ZERO
		for p in outline:
			centre += p
		centre /= outline.size()
		var first := pos.size()
		for i in outline.size():
			var a := outline[i]
			var b := outline[(i + 1) % outline.size()]
			tri(_pane(centre.x, centre.y, 0.015), _pane(a.x, a.y, 0.015), _pane(b.x, b.y, 0.015), glass, Vector3.RIGHT)
		tint_from(first, 0.96, 1.34)
		for i in outline.size():
			var a := outline[i]
			var b := outline[(i + 1) % outline.size()]
			var u := a + (a - centre).normalized() * 0.027
			var v := b + (b - centre).normalized() * 0.027
			quad(_pane(a.x, a.y, 0.015), _pane(b.x, b.y, 0.015), _pane(v.x, v.y), _pane(u.x, u.y), rubber, Vector3.RIGHT)

	func _side_trim() -> void:
		_side_window([Vector2(-0.551, 0.97), Vector2(0.377, 0.97), Vector2(0.417, 1.323),
				Vector2(0.399, 1.336), Vector2(-0.18, 1.322), Vector2(-0.228, 1.3), Vector2(-0.555, 1.0)])
		_side_window([Vector2(0.498, 0.97), Vector2(1.197, 0.97), Vector2(1.29, 1.017),
				Vector2(1.315, 1.088), Vector2(1.082, 1.307), Vector2(1.034, 1.328), Vector2(0.536, 1.333)])
		line([_pane(-0.255, 0.971, 0.032), _pane(-0.212, 1.317, 0.032)], 0.024, Vector3.RIGHT, rubber)
		mirror_case(-0.186, 0.037)
		for z: float in [-0.688, 0.427]:
			line([_pane(z, BELT, 0.015), Vector3(0.803, 0.846, z), Vector3(0.79, 0.735, z),
					Vector3(0.79, 0.296, z)], 0.012, Vector3.RIGHT, rubber)
		box(Vector3(0.779, 0.437, 0.055), Vector3(0.057, 0.074, 1.66), rubber, true)
		box(Vector3(0.779, 0.259, 0.055), Vector3(0.067, 0.062, 1.66), plastic, true)
		box(Vector3(0.786, 0.812, 0.299), Vector3(0.032, 0.065, 0.167), rubber, true)
		side_rect(0.816, 1, 0.809, 0.828, 0.234, 0.361, steel)
		side_rect(0.79, 1, 0.603, 0.644, -1.812, -1.714, amber)

	## Wrap the bumper around the nose. The indicators share its front face.
	func _front_bumper() -> void:
		var edge := FRONT - 0.445
		var y := 0.458
		var prev: Array[Vector3] = []
		for section: Vector3 in [Vector3(-0.08, 1.971, 0.83), Vector3(-0.051, 2, 0.845),
				Vector3(0.05, 2, 0.845), Vector3(0.071, 1.985, 0.835), Vector3(0.081, 1.976, 0.828)]:
			var h := y + section.x
			var z := -section.y
			var w := section.z
			var row: Array[Vector3] = [Vector3(0, h, z), Vector3(w - 0.069, h, z),
					Vector3(w - 0.019, h, z + 0.019), Vector3(w, h, z + 0.063),
					Vector3(w, h, edge), Vector3(0.755, h, edge)]
			if prev.is_empty() or section.x > 0.075:
				var out := Vector3.UP if section.x > 0 else Vector3.DOWN
				for j in row.size() - 1:
					tri(Vector3(0, h, edge), row[j], row[j + 1], plastic, out)
			if not prev.is_empty():
				for j in row.size() - 1:
					if j == 0 and is_equal_approx(section.x, 0.05):
						panel(self, z, Vector3(0, 0.51, prev[0].y), Vector3(0, 0.51, h), rubber)
						panel(self, z, Vector3(0.51, 0.718, prev[0].y), Vector3(0.51, 0.718, h), amber)
						panel(self, z, Vector3(0.718, prev[1].x, prev[0].y), Vector3(0.718, row[1].x, h), rubber)
						continue
					var out := Vector3(1, 0, -1 if j < 4 else 1)
					quad_flat(prev[j], prev[j + 1], row[j + 1], row[j], rubber if section.x < 0.06 else plastic, out)
			prev = row

	## Outer headlights and smaller inboard driving lamps share the same lit surface.
	## Their mounting sleeves reach through the grille slats to the backing panel.
	func _round_light(x: float, radius: float) -> void:
		var centre := Vector3(x, 0.654, -1.957)
		for i in 20:
			var a := Vector3.UP.rotated(Vector3.BACK, TAU * i / 20.0) * radius
			var b := Vector3.UP.rotated(Vector3.BACK, TAU * ((i + 1) % 20) / 20.0) * radius
			var back := centre + Vector3.BACK * 0.047
			var lip := centre + Vector3.FORWARD * 0.005
			quad(centre + a, centre + b, back + b, back + a, gap, a + b)
			quad(centre + a, centre + b, lip + b * 0.87, lip + a * 0.87, steel, Vector3.FORWARD)
			heads.tri(lip + Vector3.FORWARD * 0.012, lip + a * 0.87, lip + b * 0.87, lamp, Vector3.FORWARD)

	func _face() -> void:
		var red := fixed(Color("#c42227"))
		panel(self, -1.924, Vector3(0, 0.751, 0.544), Vector3(0, 0.746, 0.772), gap)
		for i in 7:
			var y := 0.57 + i * 0.029
			panel(self, -1.938, Vector3(0, 0.732, y), Vector3(0, 0.732, y + 0.011), plastic)
		line([Vector3(0, 0.759, -1.952), Vector3(0.726, 0.759, -1.952), Vector3(0.731, 0.557, -1.952),
				Vector3(0, 0.557, -1.952)], 0.014, Vector3.FORWARD, red)
		_round_light(0.611, 0.112)
		_round_light(0.397, 0.081)
		# The intake slots follow the steeper apron beneath the bumper.
		for y: float in [0.277, 0.31, 0.343]:
			var z := lerpf(CHIN, NOSE, inverse_lerp(0.23, 0.438, y)) - 0.015
			quad(Vector3(0.307, y, z), Vector3(0.672, y, z), Vector3(0.672, y + 0.015, z - 0.002),
					Vector3(0.307, y + 0.015, z - 0.002), rubber, Vector3.FORWARD)
		# A solid rubber chin turns under the apron all the way to the arch.
		var arch := FRONT - 0.445
		var toe := Vector3(0.761, 0.176, CHIN + 0.016)
		var heel := Vector3(0.761, 0.194, arch)
		quad(Vector3(0, 0.23, CHIN), Vector3(SILL, 0.23, CHIN), toe, Vector3(0, toe.y, toe.z), rubber, Vector3.FORWARD)
		quad_flat(Vector3(SILL, 0.23, CHIN), Vector3(SILL, 0.23, arch), heel, toe, rubber, Vector3.RIGHT)
		quad(Vector3(0, toe.y, toe.z), toe, heel, Vector3(0, heel.y, arch), mud, Vector3.DOWN)
		quad(Vector3(0, heel.y, arch), heel, Vector3(SILL, 0.23, arch), Vector3(0, 0.23, arch), mud, Vector3.BACK)

	## Press in the hatch below a projecting ledge, then step back once
	## more for the plate. The side returns meet the lamp panel at the seam.
	func _tail() -> void:
		var deck := _row(_pane(TAIL_Z, BELT), 0.024)
		var brow := _row(Vector3(0.698, 0.884, 1.894))
		var gate := _row(Vector3(0.675, 0.846, 1.851))
		_join(deck, brow, Vector3.BACK, rear_panel, rear_stripes)
		_join(brow, gate, Vector3.BACK, rear_low, _shade(bands, 0.5, 0.13))
		var corner := Vector3(0.787, 0.846, TAIL_Z)
		var seam := Vector3(0.33, 0.846, 1.851)
		tri(deck[5], brow[5], corner, rear_panel, Vector3.BACK)
		tri(brow[5], gate[5], corner, rubber, Vector3.BACK)
		var knee := Vector3(0.33, 0.735, 1.851)
		quad(seam, gate[5], Vector3(SILL, 0.735, TAIL_Z), knee, rear_low, Vector3.BACK)
		tri(gate[5], corner, Vector3(SILL, 0.735, TAIL_Z), rear_low, Vector3.BACK)
		quad(knee, Vector3(SILL, 0.735, TAIL_Z), Vector3(SILL, 0.586, TAIL_Z), Vector3(0.33, 0.586, 1.851), rear_low, Vector3.BACK)
		quad(Vector3(0.33, 0.586, 1.851), Vector3(SILL, 0.586, TAIL_Z),
				Vector3(SILL, REAR_HEM, TAIL_Z), Vector3(0.33, REAR_HEM, TAIL_Z), rear_low, Vector3.BACK)
		# Stripe ends are part of the pressing, just above the number-plate well.
		panel(self, 1.851, Vector3(0, 0.09, 0.768), Vector3(0, 0.09, 0.846), rear_panel)
		panel(self, 1.851, Vector3(0.09, 0.33, 0.768), Vector3(0.09, 0.33, 0.846), rear_stripes)
		quad(Vector3(0, REAR_HEM, TAIL_Z), Vector3(0.33, REAR_HEM, TAIL_Z),
				Vector3(0.33, 0.586, 1.851), Vector3(0, 0.586, 1.851), rear_low, Vector3.BACK)
		panel(self, 1.851, Vector3(0.31, 0.33, 0.586), Vector3(0.31, 0.33, 0.768), rear_panel)
		for y: float in [0.586, 0.768]:
			var h := 0.604 if y < 0.7 else 0.75
			quad(Vector3(0, y, 1.851), Vector3(0.31, y, 1.851), Vector3(0.294, h, 1.802),
					Vector3(0, h, 1.802), plastic, Vector3.BACK)
		quad(Vector3(0.31, 0.586, 1.851), Vector3(0.31, 0.768, 1.851),
				Vector3(0.294, 0.75, 1.802), Vector3(0.294, 0.604, 1.802), rubber, Vector3.BACK)
		panel(self, 1.802, Vector3(0, 0.294, 0.604), Vector3(0, 0.294, 0.75), gap)
		_cluster()

	## Horizontal lens courses bend around the rear corner together. Their
	## dark backing returns into the quarter panel along both long edges.
	func _cluster() -> void:
		const BASE := 0.563
		const TOP := 0.863
		var back: Array[Vector2] = [Vector2(0.33, 1.91), Vector2(0.527, 1.91),
				Vector2(0.718, 1.91), Vector2(0.817, 1.829), Vector2(0.821, 1.715)]
		var inner: Array[Vector2] = [Vector2(0.33, 1.822), Vector2(0.527, 1.822),
				Vector2(0.69, 1.822), Vector2(0.748, 1.804), Vector2(0.75, 1.715)]
		var lens: Array[Vector2] = [Vector2(0.356, 1.925), Vector2(0.527, 1.925),
				Vector2(0.725, 1.925), Vector2(0.833, 1.836), Vector2(0.837, 1.735)]
		for i in range(4):
			var a := back[i]
			var b := back[i + 1]
			_course(self, a, b, BASE, TOP, gap)
			for y: float in [BASE, TOP]:
				quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(inner[i + 1].x, y, inner[i + 1].y),
						Vector3(inner[i].x, y, inner[i].y), gap, Vector3.UP if y == TOP else Vector3.DOWN)
			a = lens[i]
			b = lens[i + 1]
			if i == 0:
				b.x -= 0.01
			elif i == 1:
				a.x += 0.01
			_course(tails, a, b, BASE + 0.05, BASE + 0.19, lamp)
			_course(self, a, b, BASE + 0.21, TOP - 0.04, bright if i == 0 else amber)
			if i == 0:
				_course(reversing, a + Vector2(0, 0.014), b + Vector2(0, 0.014), BASE + 0.21, TOP - 0.04, lamp)
		_course(self, inner[0], back[0], BASE, TOP, gap)
		_course(self, back[4], inner[4], BASE, TOP, gap)


	## A 90 mm rubber face with swept ends. Each row runs across the back,
	## round the chamfer and into the flank. Only the bottom rises over the tyres.
	func _rear_bumper() -> void:
		var blade: Array[Vector3] = [Vector3(0, 0.426, 1.984), Vector3(0.59, 0.426, 1.984),
				Vector3(0.655, 0.45, 1.94), Vector3(0.72, 0.495, 1.887),
				Vector3(0.797, 0.48, 1.848), Vector3(0.797, 0.48, 1.77)]
		var inset: Array[Vector2] = [Vector2(0, 1.83), Vector2(0.57, 1.83), Vector2(0.62, 1.812),
				Vector2(0.669, 1.8), Vector2(0.72, 1.791), Vector2(0.72, 1.77)]
		var finishes := [rubber, plastic, rear_panel, rear_panel, gap]
		var prev: Array[Vector3] = []
		for i in blade.size():
			var base := blade[i]
			var out := Vector3.BACK
			if i >= 4:
				out = Vector3.RIGHT
			elif i >= 2:
				out = Vector3(0.6, 0, 0.8)
			var top := Vector3(base.x, 0.516, base.z)
			var cap := top + Vector3.UP * 0.019
			var row: Array[Vector3] = [base, top, top + out * 0.016, cap, cap - out * 0.045,
					Vector3(inset[i].x, 0.519, inset[i].y)]
			if i > 0:
				for j in finishes.size():
					var normal := Vector3(1, 0, 1)
					if j == 1:
						normal = Vector3.DOWN
					elif j >= 3:
						normal = Vector3.UP
					quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], finishes[j], normal)
				tri(Vector3(0, 0.474, 1.77), prev[0], base, mud, Vector3.DOWN)
			prev = row
		# Return the end of the cap into the body at the rear arch.
		tri(prev[1], prev[2], prev[3], rear_panel, Vector3.FORWARD)
		quad(prev[0], prev[3], prev[4], prev[5], rubber, Vector3.FORWARD)
		tri(prev[0], prev[5], Vector3(0, 0.474, 1.77), mud, Vector3.FORWARD)
		panel(self, 1.998, Vector3(0.43, 0.574, 0.451), Vector3(0.43, 0.574, 0.491), fixed(Color("#ad2421")))
		_valance()

	## Keep the centre deep and lift the two outer thirds by 40 mm.
	func _valance() -> void:
		var centre := Vector3(0, 0.29, 1.84)
		var knee := Vector3(0.2, 0.29, 1.84)
		var end := Vector3(0.576, 0.33, 1.84)
		var top := Vector3(0.59, REAR_HEM, 1.875)
		quad(centre, knee, Vector3(knee.x, top.y, top.z), Vector3(0, top.y, top.z), plastic, Vector3.BACK)
		quad_flat(knee, end, top, Vector3(knee.x, top.y, top.z), plastic, Vector3.BACK)
		var front := Vector3.FORWARD * 0.43
		quad_flat(end, top, Vector3(top.x, top.y, 1.674), end + front, mud, Vector3.RIGHT)
		quad(centre, knee, knee + front, centre + front, mud, Vector3.DOWN)
		quad(knee, end, end + front, knee + front, mud, Vector3.DOWN)

	func _plate() -> void:
		_plate_face(0.677, 1.816)
		box(Vector3(0, 0.819, 1.875), Vector3(0.218, 0.054, 0.079), rubber, true)
		panel(self, 1.928, Vector3(-0.016, 0.016, 0.805), Vector3(-0.016, 0.016, 0.834), steel)
		box(Vector3(0, 0.781, 1.87), Vector3(0.137, 0.022, 0.052), plastic, true)
		panel(self, 1.91, Vector3(-0.044, 0.044, 0.776), Vector3(-0.044, 0.044, 0.786), bright)

	func _fittings() -> void:
		box(Vector3(0, 0.302, -1.895), Vector3(0.563, 0.148, 0.055), rubber, true)
		panel(self, -1.936, Vector3(-0.26, 0.26, 0.247), Vector3(-0.26, 0.26, 0.357), fixed(PLATE))
		_plate()
		for x: float in [-0.575, 0.029]:
			box(Vector3(x, 0.978, -0.669), Vector3(0.037, 0.031, 0.042), rubber)
			line([Vector3(x, 0.991, -0.679), Vector3(x + 0.303, 1.04, -0.625)], 0.018, Vector3.FORWARD, plastic)
			line([Vector3(x + 0.069, 1.033, -0.634), Vector3(x + 0.554, 1.043, -0.623)], 0.019, Vector3.FORWARD, gap)
		box(_screen(0.47, 0.028, 0.035), Vector3(0.054, 0.052, 0.056), rubber, true)
		var normal := Vector3(0, 0.46, 0.336).normalized()
		line([_screen(0.47, 0.028, 0.049), _screen(0.167, 0.302, 0.049)], 0.022, normal, plastic)
		line([_screen(0.412, 0.264, 0.063), _screen(-0.124, 0.35, 0.063)], 0.021, normal, gap)
		turn(Vector3(0.861, 0.791, 1.4), [Vector2(-0.013, 0.059), Vector2(0.02, 0.059),
				Vector2(0.023, 0.046), Vector2(0.023, 0)], [rubber, steel, plastic], 12)
		# Expose the dark steel barrels beneath the valance, with a rolled
		# rim and a recessed bore at the end of each pipe.
		var pipe := fixed(Color("#50545b"))
		for x: float in [-0.505, -0.4]:
			xform = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(x, 0.337, 1.667))
			turn(Vector3.ZERO, [Vector2(0, 0.043), Vector2(0.268, 0.043), Vector2(0.282, 0.047),
					Vector2(0.295, 0.047), Vector2(0.295, 0.034), Vector2(0.244, 0.034), Vector2(0.244, 0)],
					[pipe, plastic, pipe, steel, rubber, gap], 12)
		xform = Transform3D.IDENTITY


## Common coachwork for the longer cars. Wheel openings are cut through the side
## sheet at the actual axle stations. Each profile point is (z, deck height,
## half width), including the taper ahead of the wheels and behind the rear axle.
class Coachwork extends HeroBody:
	const BUMPER_HEM := 0.27
	const VALANCE_SETBACK := 0.08
	var chrome := fixed(Color("#d4d7dc"))
	var clear_lens := fixed(Color("#e7e8e1"))
	var steel := fixed(Color("#858e99"))
	var red := fixed(Color("#971e27"))
	var amber := fixed(Color("#ee922c"))
	var half: float
	var width: float
	var radius: float
	var sill: float
	var front: float
	var rear: float
	var profile: Array[Vector3]
	var well: float
	var trim: Array
	var deck_gap := Vector2.ZERO
	var deck_half := 0.635
	var shade_rear := false
	var tail_lift := 0.0

	func chassis(paint: Array, length: float, w: float, axles: Vector2, tyre: float, floor_y: float) -> void:
		enamel = paint
		trim = paint
		half = length * 0.5
		width = w
		front = axles.x
		rear = axles.y
		radius = tyre
		well = radius + 0.055
		sill = floor_y
		window_base.x = w - 0.064
		box(Vector3(0, sill + 0.023, 0), Vector3(1.03, 0.055, length - 0.35), gap, true)
		box(Vector3(0, sill + 0.026, (front + rear) * 0.5), Vector3(w * 2 - 0.015, 0.052, rear - front - 2 * well), rubber, true)

	func section(z: float) -> Vector3:
		for i in profile.size() - 1:
			var a := profile[i]
			var b := profile[i + 1]
			if z <= b.x:
				return a.lerp(b, clampf(inverse_lerp(a.x, b.x, z), 0, 1))
		return profile[-1]

	## The shoulder turns into a narrow raised fender before meeting the bonnet.
	func ring(z: float, bottom: float) -> Array[Vector3]:
		var p := section(z)
		if tail_lift > sill and z >= rear + well - 0.0001:
			bottom = maxf(bottom, tail_lift)
		return [Vector3(p.z, bottom, z), Vector3(p.z, p.y - 0.055, z),
				Vector3(p.z - 0.018, p.y - 0.019, z), Vector3(p.z - 0.064, p.y, z),
				Vector3(0, p.y, z)]

	func skin(a: Array[Vector3], b: Array[Vector3]) -> void:
		if deck_gap.x < deck_gap.y and a[0].z >= deck_gap.x and b[0].z <= deck_gap.y:
			a = a.duplicate()
			b = b.duplicate()
			a[4].x = deck_half
			b[4].x = deck_half
		for j in 4:
			var f := enamel
			if shade_rear and a[0].z > rear - well:
				f = _shade(enamel, 0.48 if j == 0 else 0.62, 0.12 if j == 0 else 0.039)
			quad_flat(a[j], b[j], b[j + 1], a[j + 1], f, Vector3(1, 1, 0))

	func shell(close_tail := true) -> void:
		var first := pos.size()
		var last := profile[0].x
		for axle: float in [front, rear, profile[-1].x + well]:
			var end := axle - well
			var prev := ring(last, sill)
			for p in profile:
				if p.x > last + 0.0001 and p.x < end - 0.0001:
					var row := ring(p.x, sill)
					skin(prev, row)
					prev = row
			skin(prev, ring(end, sill))
			if axle > rear:
				break
			_arch(axle)
			last = axle + well
		for z: float in [profile[0].x, profile[-1].x]:
			if z > 0.0 and not close_tail:
				continue
			var row := ring(z, sill)
			var f := _shade(enamel, 0.35, 0.06) if z > 0 and shade_rear else enamel
			for i in 4:
				tri(Vector3(0, sill, z), row[i], row[i + 1], f, Vector3(0, 0, z))
		smooth_from(first)

	func _arch(axle: float) -> void:
		var prev: Array[Vector3] = []
		var lip: Array[Vector3] = []
		var raised_rear_hem := tail_lift > sill and axle == rear
		var liner_floor := Vector3(width - 0.36, sill, axle)
		for i in range(-1, 18):
			var axis := Vector3.FORWARD.rotated(Vector3.RIGHT, PI * clampi(i, 0, 16) / 16.0)
			var leg := tail_lift if raised_rear_hem and i > 16 else sill
			var hub := Vector3(width, leg if i < 0 or i > 16 else radius, axle)
			var p := hub + axis * well
			var row := ring(p.z, p.y)
			var edge := hub + axis * (well - 0.027) + Vector3.RIGHT * 0.021
			var loop: Array[Vector3] = [row[0], edge, edge - axis * 0.009 + Vector3.LEFT * 0.006,
					hub + axis * (well - 0.036) + Vector3.LEFT * 0.36]
			if i >= 0:
				if i > 0 and i <= 16:
					skin(prev, row)
				for j in 3:
					var normal := Vector3.RIGHT if j < 2 else -axis
					quad_flat(lip[j], loop[j], loop[j + 1], lip[j + 1], trim if j < 2 else gap, normal)
				tri(lip[3], loop[3], liner_floor, gap, Vector3.RIGHT)
			prev = row
			lip = loop

	## Roof profile includes both screens. Only the middle spans of the screens
	## are glazed. A narrow band of rubber separates them from each pillar.
	func greenhouse(points: Array[Vector2], windshield: int, backlight: int, roof: Array, pillar: Array,
			cover: Array = [], wipe := false, stop_half := 0.09, framed := false) -> void:
		window_base.y = points[0].y
		var prev: Array[Vector3] = []
		for i in points.size():
			var p := points[i]
			var edge := _pane(p.x, p.y)
			var h := p.y + minf(0.022, (p.y - window_base.y) * 0.25)
			var row: Array[Vector3] = [Vector3(0, h, p.x), Vector3(edge.x - 0.102, h, p.x),
					Vector3(edge.x - 0.058, lerpf(p.y, h, 0.74), p.x), Vector3(edge.x - 0.039, lerpf(p.y, h, 0.55), p.x), edge]
			if i > 0:
				var pane := i == windshield or i == backlight
				var seal := absi(i - windshield) == 1 or absi(i - backlight) == 1
				for j in 4:
					if framed and pane and j < 2:
						if j == 0:
							if i == backlight:
								framed_screen(row[0], row[2], prev[0], prev[2], true, stop_half)
							else:
								framed_screen(prev[0], prev[2], row[0], row[2], false)
						continue
					if i == backlight and j < 2 and not cover.is_empty():
						if j == 0:
							inset_backlight(row, prev, cover, wipe, stop_half)
						continue
					var f := _shade(roof, 0.7, 0.09) if shade_rear and j >= 2 else roof
					if pane or seal:
						f = pillar if j == 3 else (glass if pane and j < 2 else rubber)
					var start := pos.size()
					quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], f, Vector3.UP)
					if f == glass:
						tint_from(start, window_base.y, points[windshield].y)
				quad(prev[4], edge, _pane(p.x, window_base.y), _pane(prev[4].z, window_base.y), pillar, Vector3.RIGHT)
				if i > windshield and i < backlight and not framed:
					line([prev[4] + Vector3.UP * 0.005, edge + Vector3.UP * 0.005], 0.018, Vector3.UP, rubber)
			prev = row

	## One continuous bumper, including the returns along the wings. Rows specify
	## height, inset from the bumper tip and finish of the strip below the row.
	## A central plate slot returns its chrome edges down to the plate frame.
	func bumper(dir: float, rows: Array, reach: float, plate_slot := Vector3.ZERO) -> void:
		var prev: Array[Vector3] = []
		for r: Array in rows:
			var y: float = r[0]
			var z := dir * (half - float(r[1]) - (0.015 if dir < 0 else 0.0))
			var w := width + 0.014 - float(r[1]) * 0.21
			var row: Array[Vector3] = [Vector3(0, y, z), Vector3(w - 0.156, y, z),
					Vector3(w - 0.051, y, z - dir * 0.025), Vector3(w, y, z - dir * 0.102),
					Vector3(w, y, dir * (half - reach)), Vector3(w - 0.06, y, dir * (half - reach))]
			if not prev.is_empty():
				var slot := plate_slot.x > 0.0 and y > plate_slot.y + 0.0001 and y <= plate_slot.z + 0.0001
				for j in 5:
					if j == 0 and slot:
						var a := Vector3(plate_slot.x, prev[0].y, prev[0].z)
						var b := Vector3(plate_slot.x, y, z)
						var inner_a := Vector3(a.x, a.y, half - 0.011)
						var inner_b := Vector3(b.x, b.y, half - 0.011)
						quad(a, b, row[1], prev[1], r[2], Vector3.BACK)
						quad(a, inner_a, inner_b, b, r[2], Vector3.LEFT)
						if is_equal_approx(a.y, plate_slot.y):
							quad(prev[0], a, inner_a, Vector3(0, a.y, inner_a.z), r[2], Vector3.UP)
						if is_equal_approx(y, plate_slot.z):
							quad(row[0], b, inner_b, Vector3(0, b.y, inner_b.z), r[2], Vector3.DOWN)
					else:
						quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], r[2], Vector3(1, 0, dir if j < 4 else -dir))
			if prev.is_empty() or r == rows[-1]:
				for j in 4:
					tri(Vector3(0, y, row[4].z), row[j], row[j + 1], r[2], Vector3.DOWN if prev.is_empty() else Vector3.UP)
			prev = row

	func rect(target: Shape, z: float, x0: float, x1: float, y0: float, y1: float, f: Array) -> void:
		panel(target, z, Vector3(x0, x1, y0), Vector3(x0, x1, y1), f)

	func oval(target: Shape, c: Vector3, rx: float, ry: float, f: Array, sides := 16, face := 0.0,
			depth := 0.0) -> void:
		var v := Vector3(rx, 0, 0)
		for i in range(1, sides - 1):
			var a := TAU * i / sides
			var b := TAU * (i + 1) / sides
			target.tri(c + v, c + Vector3(rx*cos(a), ry*sin(a), 0), c + Vector3(rx*cos(b), ry*sin(b), 0),
					f, Vector3(0, 0, signf(c.z) if face == 0 else face))

		if depth > 0.0:
			var a := c + v
			for i in range(1, sides + 1):
				var angle := TAU * (i % sides) / sides
				var b := c + Vector3(rx * cos(angle), ry * sin(angle), 0)
				target.quad(a, b, b - Vector3.BACK * depth, a - Vector3.BACK * depth, f, a + b - c * 2.0)
				a = b

	func plate(y: float, z: float, depth := 0.04) -> void:
		var d := signf(z)
		box(Vector3(0, y, z - d * (0.005 + depth * 0.5)), Vector3(0.549, 0.14, depth), rubber, true)
		rect(self, z, -0.256, 0.256, y - 0.054, y + 0.054, fixed(PLATE))

	func pipe(x: float, y: float, down := 0.0) -> void:
		xform = Transform3D(Basis(Vector3.UP, -PI / 2).rotated(Vector3.RIGHT, down), Vector3(x, y, half - 0.315))
		turn(Vector3.ZERO, [Vector2(0, 0.038), Vector2(0.304, 0.038), Vector2(0.304, 0.03),
				Vector2(0.26, 0.03), Vector2(0.26, 0)], [steel, chrome, rubber, gap], 12)
		xform = Transform3D.IDENTITY

	func door(z: float, handle_z: float, finish: Array, bottom := -1.0) -> void:
		var y := window_base.y - 0.123
		var base := sill + 0.064 if bottom < 0 else bottom
		line([Vector3(width + 0.004, base, z), Vector3(width + 0.004, window_base.y - 0.055, z),
				Vector3(width - 0.014, window_base.y - 0.016, z), _pane(z, window_base.y, 0.006)], 0.009, Vector3.RIGHT, gap)
		if handle_z != z:
			box(Vector3(width, y, handle_z), Vector3(0.018, 0.052, 0.153), rubber, true)
			box(Vector3(width + 0.014, y + 0.009, handle_z), Vector3(0.021, 0.026, 0.128), finish, true)

	func wipers(z: float, y: float, slope: float) -> void:
		for x: float in [-0.58, 0.037]:
			box(Vector3(x, y, z), Vector3(0.04, 0.031, 0.04), rubber)
			var pivot := Vector3(x, y + 0.008, z)
			var tip := Vector3(x + 0.306, y + 0.064 * slope + 0.018, z + 0.064)
			line([pivot, tip], 0.016, Vector3.UP, plastic)
			line([tip - Vector3(0.224, 0.009, 0.013), tip + Vector3(0.228, 0.009, 0.013)], 0.024, Vector3.UP, gap)

	## A strip following the deck, including the panel break at each station.
	func bonnet(x: float, breadth: float, end: float, f: Array) -> void:
		var points: Array[Vector3] = []
		for p in profile:
			if p.x <= end:
				points.append(Vector3(x, p.y + 0.004, p.x))
		line(points, breadth, Vector3.UP, f)


	## A short round bar for roll hoops, brightwork and the steering rim.
	func tube(a: Vector3, b: Vector3, r: float, f: Array, sides := 6) -> void:
		var axis := (b - a).normalized()
		var v := axis.cross(Vector3.UP if absf(axis.y) < 0.95 else Vector3.RIGHT).normalized() * r
		for i in sides:
			var u := v.rotated(axis, TAU / sides)
			quad(a + v, b + v, b + u, a + u, f, v + u)
			v = u

	## A dished alloy wheel with raised spokes over a steel brake rotor.
	## The flanks of each spoke drop back towards the barrel.
	func alloy(z: float, tyre: float, rim: float, count: int, breadth: float, f: Array, sweep := 0.0, compact := false) -> void:
		var hub := Vector3(width - tyre * 0.5 - 0.013, radius, z)
		if compact:
			road_wheel(hub, radius, tyre, rim, 20)
		else:
			steel_wheel(hub, radius, tyre, rim, 28)
		var c := hub + Vector3.RIGHT * (tyre * 0.5)
		turn(c, [Vector2(-0.01, rim - 0.006), Vector2(0.006, rim - 0.01), Vector2(0.006, rim - 0.021),
				Vector2(-0.008, rim - 0.027)], [steel, chrome, f], 20 if compact else 28)
		turn(c, [Vector2(-0.007, rim * 0.71), Vector2(-0.007, 0)], [steel], 24)
		turn(c, [Vector2(0.003, 0.069), Vector2(0.019, 0.059), Vector2(0.019, 0.027),
				Vector2(0.024, 0.023), Vector2(0.024, 0)], [f, f, chrome, plastic], 16)
		for i in count:
			var axis := Vector3.UP.rotated(Vector3.RIGHT, TAU * i / count)
			var prev: Array[Vector3] = []
			var spoke: Array[Vector3] = [Vector3(0.061, 0.01, 0.83), Vector3(rim * 0.62, 0.018, 1),
					Vector3(rim - 0.014, 0.004, 1.18)]
			if compact:
				spoke.remove_at(1)
			for p in spoke:
				var u := axis.rotated(Vector3.RIGHT, sweep * (p.x / rim - 0.3))
				var v := Vector3.RIGHT.cross(u) * p.z * breadth * 0.5
				var base := c + u * p.x
				var peak := base + Vector3.RIGHT * p.y
				var row: Array[Vector3] = [base - v, peak - v * 0.77, peak + v * 0.77, base + v]
				if not prev.is_empty():
					for j in 3:
						quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], f, Vector3.RIGHT)
				prev = row
		for i in (4 if count == 8 else 5):
			var lug := c + Vector3.UP.rotated(Vector3.RIGHT, TAU * i / (4 if count == 8 else 5)) * 0.043
			turn(lug, [Vector2(0.02, 0.009), Vector2(0.023, 0.006), Vector2(0.023, 0)], [rubber, steel], 6)


	## A recessed screen with a continuous rubber return and a broad sky band.
	## The stop lens sits high on the backlight, where the wing leaves the glass visible.
	func framed_screen(foot: Vector3, foot_edge: Vector3, head: Vector3, head_edge: Vector3,
			backlight: bool, stop_half := 0.0) -> void:
		var slope := head - foot
		var normal := slope.cross(Vector3.LEFT if backlight else Vector3.RIGHT).normalized()
		var a := foot + slope * 0.045 - normal * 0.025
		var b := head - slope * 0.045 - normal * 0.025
		var u := a.lerp(b, 0.67)
		var right_a := a + Vector3.RIGHT * (foot_edge.x - 0.032)
		var right_b := b + Vector3.RIGHT * (head_edge.x - 0.032)
		var right_u := right_a.lerp(right_b, 0.67)
		quad(foot, foot_edge, right_a, a, rubber, normal)
		quad(foot_edge, head_edge, right_b, right_a, rubber, normal)
		quad(head_edge, head, b, right_b, rubber, normal)
		var first := pos.size()
		quad(a, right_a, right_u, u, glass, normal)
		quad(u, right_u, right_b, b, glass, normal)
		tint_from(first, u.y, b.y)
		if stop_half > 0.0:
			var low := a.lerp(b, 0.82) + normal * 0.014
			var high := a.lerp(b, 0.91) + normal * 0.014
			var end := Vector3.RIGHT * stop_half
			tails.quad(low, low + end, high + end, high, lamp, normal)

	## The side window sits below the rubber frame's crest. Both fit the pillar's rake.
	func framed_side(outline: Array[Vector2], low: float, high: float) -> void:
		var centre := Vector2.ZERO
		for p in outline:
			centre += p
		centre /= outline.size()
		var outer: Array[Vector3] = []
		var inner: Array[Vector3] = []
		for p in outline:
			var edge := p + (p - centre).normalized() * 0.017
			outer.append(_pane(edge.x, edge.y, 0.032))
			inner.append(_pane(p.x, p.y, 0.015))
		for i in inner.size():
			var j := (i + 1) % inner.size()
			quad(outer[i], outer[j], inner[j], inner[i], rubber, Vector3.RIGHT)
			var mid := (outer[i] + outer[j]) * 0.5
			quad(outer[i], outer[j], outer[j] - Vector3.RIGHT * 0.032,
					outer[i] - Vector3.RIGHT * 0.032, rubber, Vector3(0, mid.y - centre.y, mid.z - centre.x))
		var first := pos.size()
		for i in range(1, inner.size() - 1):
			tri(inner[0], inner[i], inner[i + 1], glass, Vector3.RIGHT)
		tint_from(first, low, high)

	## A moulded bumper wraps the same plan at each height. Its level hem joins
	## the flank and its underside returns over the recessed valance.
	func rear_apron(top: float, waist: Vector3, floor_z: float, plate_y: float, shoulder: Array,
			fascia: Array, bumper_finish: Array, bumper_centre: Array) -> void:
		var tail := ring(profile[-1].x, sill)
		var z := waist.z
		var top_edge := Vector3(waist.x, top, z)
		var side_seam := Vector3(tail[0].x, waist.y, tail[0].z)
		for i in range(1, 4):
			var a := Vector3(tail[i].x / tail[1].x * waist.x, top, z)
			var b := Vector3(tail[i + 1].x / tail[1].x * waist.x, top, z)
			quad_flat(tail[i], tail[i + 1], b, a, shoulder, Vector3.UP)
		quad(tail[1], top_edge, waist, side_seam, shoulder, Vector3.RIGHT)
		var plan: Array[Vector2] = [Vector2.ZERO, Vector2(0.30, 0), Vector2(0.54, 0.015),
				Vector2(0.70, 0.082), Vector2(0.775, 0.092), Vector2(waist.x, 0.101)]
		var prev: Array[Vector3] = []
		for p in plan:
			var face := half - p.y
			var row: Array[Vector3] = [Vector3(p.x, waist.y, z), Vector3(p.x, 0.546, z - 0.014),
					Vector3(p.x, 0.521, face - 0.020), Vector3(p.x, 0.480, face),
					Vector3(p.x, 0.307, face), Vector3(p.x, BUMPER_HEM, face - 0.023)]
			if not prev.is_empty():
				var a := prev[0]
				var b := row[0]
				var top_a := Vector3(a.x, top, z)
				var top_b := Vector3(b.x, top, z)
				var centre := is_equal_approx(p.x, 0.30)
				if centre:
					var low := Vector3(0, plate_y - 0.081, z)
					var high := Vector3(0, plate_y + 0.081, z)
					quad(a, b, low + Vector3.RIGHT * b.x, low, fascia, Vector3.BACK)
					quad(high, high + Vector3.RIGHT * b.x, top_b, top_a, fascia, Vector3.BACK)
				else:
					quad(a, b, top_b, top_a, fascia, Vector3.BACK)
				var finish := bumper_centre if centre else bumper_finish
				quad(a, b, row[1], prev[1], gap, Vector3.BACK)
				quad_flat(prev[1], row[1], row[2], prev[2], finish, Vector3.UP)
				for j in range(2, 5):
					quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], finish, Vector3.BACK)
				var floor_a := Vector3(a.x, BUMPER_HEM, minf(prev[5].z, floor_z))
				var floor_b := Vector3(b.x, BUMPER_HEM, minf(row[5].z, floor_z))
				quad(prev[5], row[5], floor_b, floor_a, rubber, Vector3.DOWN)
			prev = row
		for i in prev.size() - 1:
			var a := Vector3(tail[0].x, prev[i].y, tail[0].z)
			var b := Vector3(tail[0].x, prev[i + 1].y, tail[0].z)
			quad(prev[i], prev[i + 1], b, a, gap if i == 0 else bumper_finish, Vector3.RIGHT)
		tri(prev[-1], tail[0], Vector3(prev[-1].x, BUMPER_HEM, minf(prev[-1].z, floor_z)), rubber, Vector3.DOWN)

	## Recess the valance beneath the bumper and mount the diffuser fins on it.
	func rear_valance(half_span: float, fins: Vector2, floor_z: float) -> void:
		var z := half - VALANCE_SETBACK
		var heel := Vector3(half_span, 0.16, z)
		var lip := Vector3(half_span, BUMPER_HEM, z)
		var front := Vector3.FORWARD * 0.17
		panel(self, z, Vector3(0, half_span, heel.y), Vector3(0, half_span, lip.y), gap)
		quad(heel, lip, lip + front, heel + front, gap, Vector3.RIGHT)
		quad(Vector3(0, heel.y, z), heel, heel + front, Vector3(0, heel.y, z) + front, gap, Vector3.DOWN)
		var sill_top := Vector3(0, lip.y, minf(floor_z, z))
		quad(sill_top, sill_top + Vector3.RIGHT * half_span, lip + front,
				Vector3(0, lip.y, z) + front, gap, Vector3.UP)
		for x: float in [fins.x, fins.y]:
			box(Vector3(x, 0.214, z + 0.008), Vector3(0.022, 0.096, 0.045), rubber, true)

	## Turn the same inset round for the nose, with a deeper return into the splitter.
	func nose_registration(y: float, depth: float) -> void:
		var old := xform
		xform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		rear_registration(y, half - 0.014, rubber, 0.081, depth)
		xform = old

	## A broad tread, one machined rim edge and five spokes over a single dark dish.
	func sport_wheel(z: float, tyre: float, rim: float, spoke: Array, lip_finish: Array) -> void:
		var hub := Vector3(width - tyre * 0.5 + 0.009, radius, z)
		road_wheel(hub, radius, tyre, rim, 24, false)
		var face := hub + Vector3.RIGHT * (tyre * 0.5)
		turn(face, [Vector2(0, rim + 0.008), Vector2(0.012, rim - 0.004),
				Vector2(0.006, rim - 0.018), Vector2(-0.014, rim - 0.030), Vector2(-0.014, 0)],
				[lip_finish, lip_finish, spoke, gap], 24)
		turn(face, [Vector2(0.011, 0.069), Vector2(0.023, 0.053), Vector2(0.023, 0)],
				[spoke, lip_finish], 12)
		for i in 5:
			var axis := Vector3.UP.rotated(Vector3.RIGHT, TAU * i / 5)
			var across := Vector3.RIGHT.cross(axis)
			var a := face + axis * 0.059
			var b := face + axis * (rim - 0.017)
			var raised := Vector3.RIGHT * 0.022
			quad(a - across * 0.025 + raised, b - across * 0.041 + raised,
					b + across * 0.032 + raised, a + across * 0.022 + raised, spoke, Vector3.RIGHT)
			quad(a - across * 0.025, b - across * 0.041, b - across * 0.041 + raised,
					a - across * 0.025 + raised, lip_finish, -across)
			quad(a + across * 0.022, b + across * 0.032, b + across * 0.032 + raised,
					a + across * 0.022 + raised, spoke, across)

	## A solid wing section. Each spanwise facet takes its own finish.
	func wing_section(half_span: float, section_yz: Array[Vector2], finishes: Array) -> void:
		for i in section_yz.size():
			var a := section_yz[i]
			var b := section_yz[(i + 1) % section_yz.size()]
			quad(Vector3(-half_span, a.x, a.y), Vector3(half_span, a.x, a.y),
					Vector3(half_span, b.x, b.y), Vector3(-half_span, b.x, b.y),
					finishes[i], Vector3(0, a.y - b.y, b.x - a.x))
		for side: float in [-1, 1]:
			for i in range(1, section_yz.size() - 1):
				var a := section_yz[0]
				var b := section_yz[i]
				var c := section_yz[i + 1]
				tri(Vector3(side * half_span, a.x, a.y), Vector3(side * half_span, b.x, b.y),
						Vector3(side * half_span, c.x, c.y), plastic, Vector3.RIGHT * side)


## B5.5 Variant. Long shallow bonnet, dark continuous greenhouse and high rear
## light clusters. The 15-inch steels have a depressed hub and pierced flange.
class Paszat extends Coachwork:
	func build(paint: Array, stripes: Array, wing: bool) -> void:
		chassis(paint, 4.67, 0.85, Vector2(-1.385, 1.318), 0.317, 0.164)
		shade_rear = true
		profile = [Vector3(-2.235, 0.738, 0.802), Vector3(-2.104, 0.786, 0.836),
				Vector3(-1.78, 0.85, width), Vector3(-1.39, 0.907, width), Vector3(-1.12, 0.94, width),
				Vector3(2.166, 0.94, width), Vector3(2.235, 0.94, 0.812)]
		glass = fixed(Color("#141c29"))
		window_lean = 0.267
		for side: float in [-1.0, 1.0]:
			mirror(side)
			shell()
			for z: float in [front, rear]:
				_wheel(Vector3(0.748, radius, z))
			greenhouse([Vector2(-1.01, 0.94), Vector2(-0.963, 0.966), Vector2(-0.319, 1.322),
					Vector2(-0.265, 1.349), Vector2(-0.093, 1.395), Vector2(0.24, 1.423),
					Vector2(1.235, 1.421), Vector2(1.853, 1.39), Vector2(1.915, 1.355),
					Vector2(2.142, 0.981), Vector2(2.166, 0.94)], 2, 9, enamel, rubber, fixed(Color("#50616b")), true)
			_window([Vector2(-0.875, 0.96), Vector2(0.119, 0.978), Vector2(0.191, 1.36),
					Vector2(-0.039, 1.351), Vector2(-0.223, 1.307), Vector2(-0.424, 1.216)])
			_window([Vector2(0.21, 0.978), Vector2(1.041, 0.997), Vector2(1.012, 1.364), Vector2(0.276, 1.365)])
			_window([Vector2(1.122, 0.999), Vector2(1.942, 1.021), Vector2(1.779, 1.331), Vector2(1.089, 1.36)])
			quad(_pane(1.807, 1.339, 0.006), _pane(1.985, 0.976, 0.006),
					_pane(2.137, 0.976, 0.006), _pane(1.897, 1.339, 0.006), enamel, Vector3.RIGHT)
			line([_pane(-0.89, 0.95, 0.015), _pane(1.966, 1.008, 0.015)], 0.014, Vector3.RIGHT, chrome)
			mirror_case(-0.594, 0.04)
			door(-0.881, -0.881, enamel)
			door(0.163, 0.043, enamel)
			door(1.079, 0.952, enamel, 0.604)
			line([Vector3(0.854, 0.604, 1.079), Vector3(0.854, 0.455, 0.948),
					Vector3(0.854, 0.223, 0.899)], 0.009, Vector3.RIGHT, gap)
			box(Vector3(0.85, 0.519, -0.048), Vector3(0.025, 0.056, 1.84), rubber, true)
			side_rect(0.865, 1, 0.53, 0.542, -0.966, 0.865, silver)
			side_rect(0.854, 1, 0.715, 0.748, -1.046, -0.963, clear_lens)
			bonnet(0.692, 0.009, -1.12, gap)
			# Rails follow the crown and turn down into three feet.
			for z: float in [-0.093, 0.87, 1.808]:
				box(Vector3(0.586, 1.434, z), Vector3(0.056, 0.09, 0.117), rubber, true)
			box(Vector3(0.586, 1.478, 0.857), Vector3(0.044, 0.038, 2.021), plastic, true)
			bumper(-1, [[0.17, 0.065, rubber], [0.224, 0.028, rubber], [0.375, 0.012, enamel],
					[0.422, 0, enamel], [0.484, 0, rubber], [0.495, 0.002, chrome],
					[0.534, 0.018, enamel], [0.557, 0.064, enamel]], 0.49)
			var rear_paint := _shade(enamel, 0.43, 0.07)
			bumper(1, [[0.178, 0.065, rubber], [0.224, 0.04, gap], [0.375, 0.012, rear_paint],
					[0.422, 0, rear_paint], [0.484, 0, rubber], [0.495, 0.002, chrome],
					[0.534, 0.018, rear_paint], [0.557, 0.064, rear_paint]], 0.49)
			_lights()
		mirror(1.0)
		plate(0.43, -2.335)
		rear_registration(0.712, 2.241, rubber)
		box(Vector3(0, 0.836, 2.249), Vector3(0.339, 0.032, 0.044), rubber, true)
		short_tailpipe(Vector3(-0.535, 0.153, 2.302))
		wipers(-0.963, 0.973, 0.57)
		if wing:
			gt_wing(1.903, 1.37, plastic, stripes, 1.75)

	func _wheel(hub: Vector3) -> void:
		road_wheel(hub, radius, 0.195, 0.191, 20)
		var dark := fixed(Color("#42454b"))
		turn(hub, [Vector2(0.088, 0.184), Vector2(0.103, 0.17), Vector2(0.096, 0.149),
				Vector2(0.119, 0.095), Vector2(0.104, 0.068), Vector2(0.120, 0.025), Vector2(0.12, 0)],
				[plastic, rubber, dark, dark, plastic, gap], 20)
		for i in 14:
			var hole := hub + Vector3.UP.rotated(Vector3.RIGHT, TAU * i / 14) * 0.137
			turn(hole, [Vector2(0.114, 0.018), Vector2(0.114, 0)], [gap], 6)
		for i in 5:
			var bolt := hub + Vector3.UP.rotated(Vector3.RIGHT, TAU * i / 5) * 0.054
			turn(bolt, [Vector2(0.104, 0.01), Vector2(0.116, 0.01), Vector2(0.116, 0)], [plastic, steel], 4)

	func _lights() -> void:
		panel(self, -2.243, Vector3(0, 0.282, 0.544), Vector3(0, 0.368, 0.729), chrome)
		panel(self, -2.247, Vector3(0, 0.272, 0.555), Vector3(0, 0.351, 0.72), gap)
		for i in 4:
			var y := 0.573 + i * 0.039
			var x := 0.278 + i * 0.018
			rect(self, -2.257, 0, x, y, y + 0.009, silver)
		panel(self, -2.245, Vector3(0.331, 0.8, 0.553), Vector3(0.414, 0.755, 0.722), gap)
		panel(self, -2.25, Vector3(0.345, 0.786, 0.564), Vector3(0.421, 0.749, 0.714), silver)
		for x: float in [0.459, 0.673]:
			oval(self, Vector3(x, 0.64, -2.253), 0.069, 0.069, steel, 12)
			oval(heads, Vector3(x, 0.64, -2.258), 0.053, 0.053, lamp, 12)
		oval(self, Vector3(0.566, 0.64, -2.255), 0.037, 0.037, amber)
		rect(self, -2.326, 0, 0.345, 0.23, 0.352, gap)
		rect(self, -2.326, 0.399, 0.671, 0.229, 0.351, gap)
		for y: float in [0.253, 0.287, 0.321]:
			rect(self, -2.33, 0, 0.345, y, y + 0.009, plastic)
			rect(self, -2.33, 0.399, 0.671, y, y + 0.009, plastic)
		oval(heads, Vector3(0.562, 0.29, -2.333), 0.044, 0.044, lamp)
		# Two red rounds and a pale crossbar together in each upright corner lamp.
		rear_bezel(2.241, Vector3(0.532, 0.814, 0.564), Vector3(0.559, 0.797, 0.925), 0.023)
		panel(self, 2.254, Vector3(0.547, 0.803, 0.578), Vector3(0.571, 0.784, 0.91), red)
		for y: float in [0.653, 0.835]:
			oval(tails, Vector3(0.654, y, 2.268), 0.078, 0.071, lamp, 16)
		clear_panel(2.268, Vector3(0.561, 0.759, 0.729), Vector3(0.561, 0.759, 0.765), clear_lens)
		rect(self, 2.268, 0.759, 0.789, 0.729, 0.765, amber)
		panel(self, 2.254, Vector3(0.805, 0.816, 0.58), Vector3(0.785, 0.803, 0.903), red)
		var base := Vector3(0.816, 0.58, 2.254)
		var top := Vector3(0.803, 0.903, 2.254)
		for p: Vector2 in [Vector2(0.819, 2.235), Vector2(0.850, 2.166), Vector2(0.850, 2.075)]:
			var a := Vector3(p.x, base.y, p.y)
			var b := Vector3(p.x - 0.007, top.y, p.y)
			quad_flat(base, top, b, a, red, Vector3.RIGHT)
			base = a
			top = b
		line([Vector3(0.548, 0.924, 2.248), Vector3(0.519, 0.565, 2.248),
				Vector3(0, 0.565, 2.248)], 0.014, Vector3.BACK, gap)
		reflector(2.249, 0.366, 0.504, 0.596)


## NA roadster. Leave a real opening between the scuttle and folded top so
## the seats, dashboard and transmission tunnel sit down inside the body.
class Mjata extends Coachwork:
	func build(paint: Array, stripes: Array, wing: bool) -> void:
		chassis(paint, 3.97, 0.816, Vector2(-1.159, 1.106), 0.289, 0.185)
		shade_rear = true
		deck_gap = Vector2(-0.323, 0.758)
		profile = [Vector3(-1.885, 0.568, 0.697), Vector3(-1.763, 0.625, 0.775),
				Vector3(-1.51, 0.687, width), Vector3(front, 0.741, width), Vector3(-0.724, 0.796, width),
				Vector3(deck_gap.x, 0.804, width), Vector3(0.22, 0.786, width), Vector3(deck_gap.y, 0.813, width),
				Vector3(1.326, 0.862, width), Vector3(1.598, 0.853, width), Vector3(1.885, 0.791, 0.73)]
		window_base.y = 0.79
		for side: float in [-1, 1]:
			mirror(side)
			shell()
			for z: float in [front, rear]:
				alloy(z, 0.185, 0.178, 8, 0.045, silver, 0.0, true)
			bonnet(0.66, 0.008, -0.323, gap)
			door(-0.545, -0.545, chrome)
			door(0.58, 0.46, chrome)
			side_rect(width + 0.003, 1, 0.437, 0.449, -0.83, 0.77, plastic)
			side_rect(width + 0.003, 1, 0.511, 0.545, -0.727, -0.679, amber)
			box(Vector3(0.811, 0.211, -0.026), Vector3(0.032, 0.055, 1.57), rubber, true)
			bumper(-1, [[0.18, 0.084, rubber], [0.208, 0.044, enamel], [0.357, 0.008, enamel],
					[0.424, 0, enamel], [0.434, 0, plastic], [0.456, 0.016, enamel], [0.466, 0.08, enamel]], 0.477)
			var rear_paint := _shade(enamel, 0.47, 0.08)
			bumper(1, [[0.211, 0.078, gap], [0.271, 0.04, gap], [0.441, 0, rear_paint],
					[0.497, 0.023, rear_paint], [0.51, 0.073, rear_paint]], 0.517)
			_lamps()
			_seat()
		mirror(1.0)
		_cockpit()
		oval(self, Vector3(0, 0.303, -1.969), 0.397, 0.082, rubber, 16)
		oval(self, Vector3(0, 0.305, -1.974), 0.378, 0.068, gap, 16)
		plate(0.415, -1.985)
		rear_registration(0.635, 1.891, rubber)
		rect(tails, 1.900, -0.069, 0.069, 0.747, 0.770, lamp)
		short_tailpipe(Vector3(0.448, 0.194, 1.953))
		if wing:
			gt_wing(1.685, 0.824, plastic, stripes, 1.75)

	## Hinged pods taper to the bonnet behind the lights. Keep the circular
	## lenses facing forward and the little parking lights below them.
	func _lamps() -> void:
		var z := -1.706
		var a := Vector3(0.352, 0.625, z)
		var b := Vector3(0.652, 0.625, z)
		var c := Vector3(0.652, 0.862, z)
		var d := Vector3(0.352, 0.862, z)
		var e := Vector3(0.352, 0.706, -1.321)
		var f := Vector3(0.652, 0.706, -1.321)
		var lip := Vector3.DOWN * 0.016
		quad(a, b, c + lip, d + lip, rubber, Vector3.FORWARD)
		tri(a, d, e, plastic, Vector3.LEFT)
		tri(b, c, f, plastic, Vector3.RIGHT)
		quad(c, d, e, f, enamel, Vector3.UP)
		quad(c, d, d + lip, c + lip, enamel, Vector3.FORWARD)
		oval(self, Vector3(0.502, 0.743, z - 0.004), 0.106, 0.106, gap, 16)
		oval(self, Vector3(0.502, 0.743, z - 0.008), 0.094, 0.094, silver, 16)
		oval(heads, Vector3(0.502, 0.743, z - 0.012), 0.084, 0.084, lamp, 16)
		oval(self, Vector3(0.493, 0.513, -1.891), 0.164, 0.045, rubber)
		oval(self, Vector3(0.493, 0.513, -1.895), 0.154, 0.037, clear_lens)
		oval(self, Vector3(0.59, 0.513, -1.899), 0.04, 0.026, amber)
		# One thin outline holds a red and an amber round with the small reverse lens inside.
		oval(self, Vector3(0.515, 0.638, 1.893), 0.215, 0.107, gap, 20, 0.0, 0.013)
		oval(self, Vector3(0.515, 0.638, 1.905), 0.207, 0.099, red, 20)
		oval(tails, Vector3(0.425, 0.638, 1.917), 0.084, 0.083, lamp, 16)
		oval(self, Vector3(0.625, 0.638, 1.917), 0.072, 0.067, amber, 16)
		oval(self, Vector3(0.425, 0.638, 1.929), 0.038, 0.038, clear_lens, 12)
		oval(reversing, Vector3(0.425, 0.638, 1.943), 0.038, 0.038, lamp, 12)
		reflector(1.899, 0.513, 0.662, 0.507)
		line([Vector3(0.657, section(1.602).y + 0.009, 1.602),
				Vector3(0.641, section(1.818).y + 0.009, 1.818),
				Vector3(0.57, section(1.851).y + 0.009, 1.851),
				Vector3(0, section(1.851).y + 0.009, 1.851)], 0.012, Vector3.UP, gap)

	func _seat() -> void:
		var upholstery := fixed(Color("#41404a"))
		box(Vector3(0.36, 0.519, 0.275), Vector3(0.435, 0.109, 0.404), upholstery)
		box(Vector3(0.36, 0.794, 0.506), Vector3(0.418, 0.486, 0.104), rubber, true)
		box(Vector3(0.36, 0.784, 0.456), Vector3(0.286, 0.433, 0.068), upholstery)
		box(Vector3(0.36, 1.073, 0.51), Vector3(0.251, 0.165, 0.118), plastic, true)
		for x: float in [0.184, 0.536]:
			box(Vector3(x, 0.773, 0.433), Vector3(0.076, 0.399, 0.093), plastic)
			box(Vector3(x, 0.566, 0.251), Vector3(0.083, 0.071, 0.34), plastic)
		var prev := Vector3(0.545, 0.81, 0.638)
		for i in 9:
			var angle := PI * i / 8
			var p := Vector3(0.36 + cos(angle) * 0.185, 1.01 + sin(angle) * 0.185, 0.638)
			tube(prev, p, 0.024, silver, 5)
			prev = p
		tube(prev, Vector3(0.175, 0.81, 0.638), 0.024, silver, 5)
		side_rect(0.635, -1, 0.4, 0.813, -0.323, 0.758, rubber)
		box(Vector3(0.642, 0.792, 0.223), Vector3(0.046, 0.048, 1.111), plastic, true)
		# A small oval mirror on a stalk.
		tube(Vector3(0.766, 0.749, -0.19), Vector3(0.824, 0.884, -0.197), 0.022, plastic)
		var centre := Vector3(0.821, 0.891, -0.192)
		for i in 16:
			var a := TAU * i / 16
			var b := TAU * (i + 1) / 16
			var u := centre + Vector3(0.078 * cos(a), 0.052 * sin(a), 0)
			var v := centre + Vector3(0.078 * cos(b), 0.052 * sin(b), 0)
			tri(u, v, centre + Vector3.FORWARD * 0.063, enamel, Vector3.FORWARD)
		oval(self, centre, 0.078, 0.052, silver, 16, 1)
		# Framed screen and the inside of the pillars.
		var a := Vector3(0.747, 0.798, -0.474)
		var b := Vector3(0.655, 1.176, 0.0)
		var low := Vector3(0, a.y, a.z)
		var high := Vector3(0, b.y, b.z)
		var start := pos.size()
		quad(low, a, b, high, glass, Vector3.FORWARD)
		tint_from(start, a.y, b.y)
		quad(low, a, b, high, glass, Vector3.BACK)
		tube(a, b, 0.035, enamel, 8)
		tube(low, a, 0.026, rubber)
		tube(high, b, 0.033, enamel, 8)

	func _cockpit() -> void:
		box(Vector3(0, 0.418, 0.211), Vector3(1.30, 0.05, 1.112), gap)
		box(Vector3(0, 0.664, -0.225), Vector3(1.282, 0.316, 0.25), rubber, true)
		box(Vector3(0, 0.559, 0.26), Vector3(0.159, 0.248, 0.756), plastic)
		box(Vector3(0, 0.672, 0.748), Vector3(1.29, 0.337, 0.119), rubber)
		box(Vector3(0, 0.847, 0.84), Vector3(1.364, 0.083, 0.231), plastic, true)
		# The NA's circular eyeball vents face the seats.
		for x: float in [-0.557, -0.058, 0.058, 0.557]:
			oval(self, Vector3(x, 0.766, -0.096), 0.045, 0.045, steel, 12, 1)
			oval(self, Vector3(x, 0.766, -0.092), 0.038, 0.038, gap, 12, 1)
			for y: float in [0.754, 0.773]:
				line([Vector3(x - 0.032, y, -0.089), Vector3(x + 0.032, y, -0.089)],
						0.007, Vector3.BACK, plastic)
		box(Vector3(-0.345, 0.834, -0.173), Vector3(0.36, 0.146, 0.145), plastic)
		for x: float in [-0.41, -0.28]:
			oval(self, Vector3(x, 0.843, -0.096), 0.052, 0.052, gap, 16, 1)
			line([Vector3(x, 0.843, -0.094), Vector3(x - 0.026, 0.86, -0.094)], 0.006, Vector3.BACK, red)
		var hub := Vector3(-0.346, 0.825, 0.066)
		for i in 12:
			var p := hub + Vector3.UP.rotated(Vector3.BACK, TAU * i / 12) * 0.151
			var q := hub + Vector3.UP.rotated(Vector3.BACK, TAU * (i + 1) / 12) * 0.151
			tube(p, q, 0.017, rubber)
			if i in [3, 6, 9]:
				tube(p, hub, 0.017, steel)
		tube(Vector3(-0.346, 0.8, -0.139), hub, 0.038, rubber)
		box(hub, Vector3(0.11, 0.084, 0.065), rubber, true)
		tube(Vector3(0, 0.656, 0.128), Vector3(0, 0.778, 0.148), 0.022, silver)
		box(Vector3(0, 0.79, 0.15), Vector3(0.05, 0.05, 0.05), rubber, true)
		wipers(-0.451, 0.826, 0.79)


## Brougham. The thin waist pinstripe, formal roof with opera lights, skirted
## rear wheels and long boot are proportioned from the broadside photograph.
class Kadilak extends Coachwork:
	var gold := fixed(Color("#d2b377"))

	func build(paint: Array, stripes: Array, wing: bool) -> void:
		chassis(paint, 5.6, 0.861, Vector2(-1.82, 1.266), 0.356, 0.254)
		shade_rear = true
		profile = [Vector3(-2.682, 0.917, 0.838), Vector3(-2.42, 0.941, width),
				Vector3(-1.111, 0.992, width), Vector3(1.578, 0.992, width),
				Vector3(2.461, 0.951, width), Vector3(2.682, 0.931, 0.849)]
		var vinyl := [Color("#4a5160"), Vector2(HERO, 1.0)]
		window_lean = 0.203
		for side: float in [-1, 1]:
			mirror(side)
			shell()
			for z: float in [front, rear]:
				_whitewall(z)
			greenhouse([Vector2(-1.049, 0.992), Vector2(-1.024, 1.016), Vector2(-0.539, 1.392),
					Vector2(-0.511, 1.412), Vector2(-0.403, 1.432), Vector2(0.713, 1.441),
					Vector2(1.271, 1.424), Vector2(1.335, 1.355), Vector2(1.49, 1.078),
					Vector2(1.549, 0.992)], 2, 8, vinyl, vinyl, fixed(Color("#46525d")), false, 0.108)
			_framed([Vector2(-0.942, 1.025), Vector2(-0.284, 1.025), Vector2(-0.169, 1.394),
					Vector2(-0.457, 1.389)])
			_framed([Vector2(-0.206, 1.025), Vector2(0.546, 1.025),
					Vector2(0.512, 1.393), Vector2(-0.098, 1.394)])
			_framed([Vector2(0.604, 1.041), Vector2(0.751, 1.041),
					Vector2(0.713, 1.379), Vector2(0.575, 1.392)])
			door(-1.139, -1.139, chrome)
			door(-0.243, -0.377, chrome)
			door(0.837, 0.679, chrome)
			line([_pane(0.837, 0.995, 0.007), _pane(0.777, 1.419, 0.007)], 0.011, Vector3.RIGHT, gap)
			line([_pane(-1.015, 1.0, 0.011), _pane(1.528, 1.0, 0.011)], 0.02, Vector3.RIGHT, chrome)
			line([_pane(1.018, 1.005, 0.009), _pane(1.155, 1.047, 0.009),
					_pane(1.46, 1.052, 0.009)], 0.016, Vector3.RIGHT, silver)
			side_rect(0.864, 1, 0.838, 0.848, -2.476, 2.477, gold)
			for ends: Vector2 in [Vector2(-2.42, front - well), Vector2(front + well, rear - well), Vector2(rear + well, 2.45)]:
				side_rect(0.864, 1, 0.257, 0.368, ends.x, ends.y, silver)
				side_rect(0.865, 1, 0.363, 0.383, ends.x, ends.y, chrome)
				side_rect(0.865, 1, 0.486, 0.505, ends.x, ends.y, chrome)
			box(Vector3(0.813, 1.018, -0.854), Vector3(0.05, 0.116, 0.052), chrome, true)
			box(Vector3(0.82, 1.09, -0.841), Vector3(0.154, 0.1, 0.073), silver, true)
			quad(Vector3(0.758, 1.053, -0.801), Vector3(0.883, 1.053, -0.801),
					Vector3(0.883, 1.124, -0.801), Vector3(0.758, 1.124, -0.801), glass, Vector3.BACK)
			bonnet(0.711, 0.011, -1.111, gap)
			bonnet(0.748, 0.014, -1.111, chrome)
			bonnet(0.007, 0.014, -1.111, silver)
			bumper(-1, [[0.292, 0.053, steel], [0.349, 0.008, silver], [0.413, 0, chrome],
					[0.459, 0, rubber], [0.488, 0.007, chrome], [0.518, 0.051, silver]], 0.457)
			bumper(1, [[0.292, 0.053, gap], [0.349, 0.008, steel], [0.413, 0, chrome],
					[0.459, 0, rubber], [0.488, 0.007, chrome], [0.518, 0.051, silver]], 0.457,
					Vector3(0.30, 0.349, 0.488))
			_fascias()
		mirror(1.0)
		plate(0.397, -2.8)
		rear_registration(0.4185, 2.775, chrome, 0.0695)
		short_tailpipe(Vector3(0.518, 0.265, 2.765))
		wipers(-1.022, 1.023, 0.797)
		tube(Vector3(0, 0.918, -2.499), Vector3(0, 0.987, -2.499), 0.012, silver)
		for i in 12:
			var base := Vector3(0, 1.02, -2.499)
			tube(base + Vector3.UP.rotated(Vector3.BACK, TAU * i / 12) * 0.036,
					base + Vector3.UP.rotated(Vector3.BACK, TAU * (i + 1) / 12) * 0.036, 0.007, chrome, 5)
		if wing:
			gt_wing(2.5, 0.938, plastic, stripes, 1.75)

	func _framed(points: Array[Vector2]) -> void:
		_window(points)
		for i in points.size():
			var a := points[i - 1]
			var b := points[i]
			line([_pane(a.x, a.y, 0.014), _pane(b.x, b.y, 0.014)], 0.013, Vector3.RIGHT, chrome)

	## Both arches have flat crowns. The rear skirt extends across the tyre,
	## with the liner tucked behind the sidewall so the opening stays dark.
	func _arch(axle: float) -> void:
		var h := 0.784 if axle == front else 0.614
		var prev: Array[Vector3] = []
		for point: Vector2 in [Vector2(-well, sill), Vector2(-0.39, h - 0.124), Vector2(-0.358, h - 0.049),
				Vector2(-0.285, h - 0.009), Vector2(0.0, h), Vector2(0.285, h - 0.009),
				Vector2(0.358, h - 0.049), Vector2(0.39, h - 0.124), Vector2(well, sill)]:
			var row := ring(axle + point.x, point.y)
			if not prev.is_empty():
				skin(prev, row)
				var a := prev[0]
				var b := row[0]
				line([a + Vector3.RIGHT * 0.007, b + Vector3.RIGHT * 0.007], 0.021, Vector3.RIGHT, chrome)
				quad(a, b, b + Vector3.LEFT * 0.344, a + Vector3.LEFT * 0.344, gap, Vector3.DOWN)
				tri(a + Vector3.LEFT * 0.344, b + Vector3.LEFT * 0.344, Vector3(0.517, sill, axle), gap, Vector3.RIGHT)
			prev = row

	func _whitewall(z: float) -> void:
		var hub := Vector3(0.734, radius, z)
		road_wheel(hub, radius, 0.222, 0.191, 24)
		var c := hub + Vector3.RIGHT * 0.112
		turn(c, [Vector2(0.001, 0.288), Vector2(0.001, 0.219)], [fixed(Color("#f4eddb"))], 28)
		turn(c, [Vector2(-0.009, 0.185), Vector2(0.008, 0.178), Vector2(0.009, 0.162),
				Vector2(-0.006, 0.149)], [steel, chrome, steel], 28)
		turn(c, [Vector2(-0.004, 0.089), Vector2(0.021, 0.065), Vector2(0.022, 0.042),
				Vector2(0.025, 0.035), Vector2(0.025, 0)], [silver, chrome, gold, red], 20)
		for i in 28:
			var angle := TAU * i / 28
			var rim := c + Vector3.UP.rotated(Vector3.RIGHT, angle) * 0.162
			for offset: float in [-0.54, 0.54]:
				var spoke := c + Vector3.UP.rotated(Vector3.RIGHT, angle + offset) * 0.072
				line([rim, spoke + Vector3.RIGHT * 0.015], 0.006, Vector3.RIGHT, chrome if offset > 0 else steel)

	func _fascias() -> void:
		rect(self, -2.709, 0, 0.379, 0.472, 0.915, chrome)
		rect(self, -2.717, 0, 0.358, 0.483, 0.895, gap)
		for i in 10:
			var x := 0.004 + i * 0.035
			rect(self, -2.728, x, x + 0.013, 0.49, 0.889, silver)
		for y: float in [0.564, 0.676, 0.788]:
			rect(self, -2.733, 0, 0.36, y, y + 0.006, steel)
		box(Vector3(0.315, 0.433, -2.76), Vector3(0.058, 0.257, 0.078), chrome, true)
		rect(self, -2.8, 0.298, 0.332, 0.32, 0.546, rubber)
		rect(self, -2.693, 0.391, 0.843, 0.56, 0.837, chrome)
		rect(self, -2.696, 0.408, 0.826, 0.574, 0.819, rubber)
		rect(heads, -2.702, 0.423, 0.71, 0.593, 0.798, lamp)
		rect(self, -2.704, 0.722, 0.822, 0.594, 0.801, clear_lens)
		rect(self, -2.709, 0.722, 0.822, 0.594, 0.647, amber)
		for i in 5:
			var x := 0.736 + i * 0.017
			rect(self, -2.708, x, x + 0.005, 0.659, 0.791, silver)
		quad(Vector3(0.843, 0.56, -2.693), Vector3(0.843, 0.837, -2.693),
				Vector3(0.858, 0.837, -2.581), Vector3(0.858, 0.56, -2.581), chrome, Vector3.RIGHT)
		side_rect(0.859, 1, 0.594, 0.797, -2.685, -2.601, amber)
		for y: float in [0.686, 0.725, 0.764]:
			side_rect(0.862, 1, y, y + 0.01, -2.685, -2.601, silver)
		# Tall lenses sit inside the chrome fin mouldings.
		box(Vector3(0.789, 0.67, 2.707), Vector3(0.157, 0.554, 0.089), silver, true)
		rect(self, 2.761, 0.726, 0.852, 0.472, 0.489, chrome)
		rect(self, 2.761, 0.726, 0.852, 0.902, 0.919, chrome)
		rect(self, 2.761, 0.726, 0.737, 0.489, 0.902, chrome)
		rect(self, 2.761, 0.841, 0.852, 0.489, 0.902, chrome)
		rect(self, 2.761, 0.737, 0.841, 0.489, 0.902, rubber)
		rect(tails, 2.775, 0.749, 0.829, 0.507, 0.782, lamp)
		clear_panel(2.775, Vector3(0.749, 0.829, 0.795), Vector3(0.749, 0.829, 0.854), clear_lens)
		rect(self, 2.775, 0.749, 0.829, 0.865, 0.889, amber)
		side_rect(0.871, 1, 0.531, 0.796, 2.683, 2.733, red)
		line([Vector3(0.688, 1.002, 1.578), Vector3(0.688, 0.96, 2.461),
				Vector3(0.688, 0.942, 2.62), Vector3(0.613, 0.942, 2.62),
				Vector3(0, 0.942, 2.62)], 0.013, Vector3.UP, gap)
		rect(self, 2.695, 0.321, 0.708, 0.551, 0.577, red)
		rect(self, 2.695, 0.323, 0.711, 0.529, 0.548, chrome)


## Darek's two-door racer. Square flares frame the recessed doors, and the
## silver-over-blue livery carries through to the coupe's own tall wing.
class Bawarka extends Coachwork:
	const FASCIA := 2.186
	const BUMPER_FLOOR := 2.137
	const BOOT_FRONT := 1.777
	var blue := [Color("#1d3f8f"), Vector2(HERO, 0.4)]
	var sky := [Color("#5aa8e6"), Vector2(HERO, 0.6)]

	func build(_paint: Array, _stripes: Array, _wing: bool) -> void:
		var wheels: Array = SCULPT["player_bawarka"]["wheels"]
		chassis([Color("#a3abb6"), Vector2(HERO, 1.1)], 4.5, 0.858, Vector2(wheels[0], wheels[1]), 0.332, 0.144)
		tail_lift = BUMPER_HEM
		shade_rear = true
		profile = [Vector3(-2.15, 0.716, 0.786), Vector3(-2.009, 0.762, 0.835),
				Vector3(-1.86, 0.794, width), Vector3(-1.47, 0.83, width), Vector3(-1.12, 0.862, width),
				Vector3(-0.886, 0.899, width), Vector3(-0.850, 0.899, 0.831),
				Vector3(0.396, 0.899, 0.831), Vector3(0.432, 0.899, width), Vector3(0.84, 0.899, width),
				Vector3(BOOT_FRONT, 0.899, width), Vector3(1.807, 0.914, width), Vector3(1.861, 0.933, width),
				Vector3(2.025, 0.928, 0.85), Vector3(2.093, 0.922, 0.835),
				Vector3(2.124, 0.919, 0.829), Vector3(2.15, 0.916, 0.823)]
		window_lean = 0.383
		var graphite := fixed(Color("#444952"))
		for side: float in [-1.0, 1.0]:
			mirror(side)
			shell(false)
			sport_wheel(front, 0.243, 0.232, graphite, fixed(Color("#656c77")))
			sport_wheel(rear, 0.276, 0.232, graphite, fixed(Color("#656c77")))
			greenhouse([Vector2(-0.863, 0.899), Vector2(-0.823, 0.922), Vector2(-0.248, 1.249),
					Vector2(-0.206, 1.271), Vector2(-0.038, 1.3), Vector2(0.374, 1.313),
					Vector2(0.806, 1.299), Vector2(0.922, 1.269), Vector2(0.978, 1.237),
					Vector2(1.519, 0.929), Vector2(1.579, 0.899)], 2, 9, blue, enamel, [], false, 0.12, true)
			framed_side([Vector2(-0.687, 0.935), Vector2(0.363, 0.951), Vector2(0.429, 1.250),
					Vector2(-0.019, 1.24), Vector2(-0.213, 1.193), Vector2(-0.649, 0.975)], 1.08, 1.25)
			framed_side([Vector2(0.443, 0.953), Vector2(1.133, 0.985), Vector2(1.194, 1.045),
					Vector2(0.895, 1.225), Vector2(0.778, 1.246), Vector2(0.502, 1.252)], 1.08, 1.25)
			mirror_case(-0.464, -0.017)
			box(Vector3(0.833, 0.764, 0.269), Vector3(0.037, 0.034, 0.136), rubber, true)
			box(Vector3(0.845, 0.177, -0.207), Vector3(0.052, 0.081, 1.254), _shade(blue, 0.55, 0.09), true)
			side_rect(0.847, 1, 0.457, 0.493, -0.832, 0.382, rubber)
			_number(side)
			_nose()
			_stern()
		mirror(1.0)
		_hood_mark(-0.565, 0.176, blue)
		_hood_mark(-0.442, 0.038, sky)
		wipers(-0.814, 0.935, 0.586)
		wing_section(0.865, [Vector2(1.276, 1.919), Vector2(1.278, 2.137),
				Vector2(1.310, 2.163), Vector2(1.331, 2.111), Vector2(1.314, 1.929)],
				[rubber, plastic, _shade(sky, 0.58), plastic, rubber])
		nose_registration(0.439, 0.062)
		rear_registration(0.728, FASCIA - 0.014, rubber)
		short_tailpipe(Vector3(-0.386, 0.212, half - 0.052))
		short_tailpipe(Vector3(-0.475, 0.212, half - 0.052))

	## Let the bands follow the stamped doors and end at the wheel opening.
	func skin(a: Array[Vector3], b: Array[Vector3]) -> void:
		var p := a[0]
		var q := b[0]
		var rear_side := a[0].z >= 0.84
		var fold := is_equal_approx(a[0].z, -0.886) or is_equal_approx(a[0].z, 0.396)
		var finishes: Array = [blue, sky, enamel]
		for i in 3:
			var u := a[1]
			var v := b[1]
			if i < 2:
				u.y = clampf(0.524 + u.z * 0.145 + i * 0.048, p.y, u.y)
				v.y = clampf(0.524 + v.z * 0.145 + i * 0.048, q.y, v.y)
			var f: Array = finishes[i]
			if rear_side or fold:
				f = _shade(f, 0.60, 0.10 if fold else 0.04)
			quad_flat(p, q, v, u, f, Vector3.RIGHT)
			p = u
			q = v
		for j in range(1, 3):
			quad_flat(a[j], b[j], b[j + 1], a[j + 1], enamel, Vector3(1, 1, 0))
		if b[0].z > BOOT_FRONT and a[0].z < 2.124:
			var row_a := _boot_row(a[3])
			var row_b := _boot_row(b[3])
			for j in row_a.size() - 1:
				var f := _shade(enamel, 0.42, 0.12) if j == 1 or j == 2 else enamel
				quad_flat(row_a[j], row_b[j], row_b[j + 1], row_a[j + 1], f, Vector3.UP)
		else:
			quad_flat(a[3], b[3], b[4], a[4], enamel, Vector3.UP)

	## The lid sits a little below the wing tops, with a shallow return pressed
	## into the deck along its sides and across the trailing edge.
	func _boot_row(edge: Vector3) -> Array[Vector3]:
		var depth := 0.021 * smoothstep(BOOT_FRONT, 1.807, edge.z) * (1.0 - smoothstep(2.093, 2.124, edge.z))
		return [edge, Vector3(0.680, edge.y, edge.z), Vector3(0.652, edge.y - depth, edge.z),
				Vector3(0.625, edge.y - depth * 0.62, edge.z), Vector3(0, edge.y - depth * 0.62, edge.z)]

	## Block race numbers read from either side of the coupe.
	func _number(side: float) -> void:
		side_rect(0.847, 1, 0.511, 0.733, -0.232, 0.129, fixed(Color("#dee1e3")))
		for i in 2:
			var z := -0.051 + (0.066 if i == 0 else -0.066) * side
			var right := z - side * 0.043
			var left := z + side * 0.043
			side_rect(0.861, 1, 0.687, 0.708, z - 0.053, z + 0.053, blue)
			side_rect(0.861, 1, 0.538, 0.687, right - 0.011, right + 0.011, blue)
			if i == 0:
				side_rect(0.861, 1, 0.538, 0.687, left - 0.011, left + 0.011, blue)
				for y: float in [0.538, 0.612]:
					side_rect(0.861, 1, y, y + 0.021, z - 0.032, z + 0.032, blue)

	func _hood_mark(x: float, breadth: float, finish: Array) -> void:
		var points: Array[Vector3] = []
		for p in profile:
			if p.x <= -0.886:
				points.append(Vector3(x, p.y + 0.015, p.x))
		line(points, breadth, Vector3.UP, finish)

	## Keep the square four-lamp nose. The indicator shares the dark housing.
	func _nose() -> void:
		bumper(-1, [[0.112, 0.021, gap], [0.156, 0, rubber], [0.359, 0.021, blue],
				[0.414, 0, blue], [0.466, 0, rubber], [0.499, 0.036, enamel]], 0.371)
		panel(self, -2.165, Vector3(0, 0.274, 0.519), Vector3(0, 0.253, 0.687), gap)
		for y: float in [0.549, 0.592, 0.635, 0.674]:
			rect(self, -2.179, 0, 0.246, y, y + 0.013, steel)
		panel(self, -2.165, Vector3(0.294, 0.782, 0.525), Vector3(0.311, 0.745, 0.697), rubber)
		for x: float in [0.411, 0.579]:
			oval(self, Vector3(x, 0.61, -2.179), 0.073, 0.073, steel, 12)
			oval(heads, Vector3(x, 0.61, -2.193), 0.058, 0.058, lamp, 12)
		panel(self, -2.179, Vector3(0.670, 0.757, 0.550), Vector3(0.670, 0.730, 0.657), amber)
		rect(self, -2.232, 0.022, 0.389, 0.209, 0.331, gap)
		rect(self, -2.232, 0.466, 0.640, 0.213, 0.317, rubber)
		rect(heads, -2.246, 0.488, 0.619, 0.231, 0.298, lamp)

	## A full-width blue bumper and a separate, level diffuser between the tyres.
	func _stern() -> void:
		var shoulder := _shade(enamel, 0.48, 0.045)
		var bumper_blue := _shade(blue, 0.52, 0.08)
		rear_apron(0.854, Vector3(0.834, 0.581, FASCIA), BUMPER_FLOOR, 0.728,
				shoulder, _shade(enamel, 0.34, 0.084), bumper_blue, bumper_blue)
		rear_valance(0.577, Vector2(0.140, 0.296), BUMPER_FLOOR)
		reflector(FASCIA + 0.014, 0.403, 0.546, 0.585)
		_tail_cluster()
		box(Vector3(0.462, 1.090, 1.938), Vector3(0.050, 0.376, 0.132), rubber, true)
		box(Vector3(0.865, 1.288, 2.021), Vector3(0.049, 0.137, 0.270), plastic, true)

	## The long red bar turns the corner. The upper shelf within the housing
	## holds the reversing pane and a narrow amber section.
	func _tail_cluster() -> void:
		var back := FASCIA + 0.015
		var lens := back + 0.014
		rear_bezel(back, Vector3(0.381, 0.767, 0.644), Vector3(0.411, 0.767, 0.824), 0.027)
		var route: Array[Vector2] = [Vector2(0.767, back), Vector2(0.833, 2.188), Vector2(0.841, 2.082)]
		for i in route.size() - 1:
			_course(self, route[i], route[i + 1], 0.644, 0.824, rubber)
		_course(tails, Vector2(0.780, lens), Vector2(0.830, 2.203), 0.670, 0.794, lamp)
		quad(Vector3(0.753, 0.670, lens), Vector3(0.780, 0.670, lens), Vector3(0.780, 0.794, lens),
				Vector3(0.753, 0.794, lens), lamp, Vector3.BACK)
		# The upper leg is part of the same L, with the bar running uninterrupted below it.
		panel(tails, lens, Vector3(0.397, 0.753, 0.661), Vector3(0.416, 0.753, 0.710), lamp)
		rect(tails, lens, 0.689, 0.753, 0.710, 0.801, lamp)
		clear_panel(lens, Vector3(0.425, 0.587, 0.737), Vector3(0.433, 0.587, 0.795), clear_lens)
		rect(self, lens, 0.604, 0.674, 0.739, 0.795, amber)


## Cab-forward V12 wedge. The engine deck falls between the painted buttresses
## and the rear grille keeps the illuminated forks distinct from the body paint.
class Mruczelago extends Coachwork:
	const FASCIA := 2.228
	const BUMPER_FLOOR := 2.175
	const PLATE_Y := 0.650

	func build(paint: Array, stripes: Array, _wing: bool) -> void:
		var wheels: Array = SCULPT["player_mruczelago"]["wheels"]
		chassis(paint, 4.58, 0.868, Vector2(wheels[0], wheels[1]), 0.33, 0.119)
		tail_lift = BUMPER_HEM
		shade_rear = true
		deck_gap = Vector2(0.734, 1.885)
		deck_half = 0.492
		profile = [Vector3(-2.19, 0.43, 0.729), Vector3(-1.918, 0.548, 0.819),
				Vector3(-1.636, 0.671, width), Vector3(-1.487, 0.748, width),
				Vector3(-1.25, 0.783, width), Vector3(-0.865, 0.794, width), Vector3(-0.818, 0.794, 0.838),
				Vector3(0.416, 0.794, 0.838), Vector3(0.492, 0.797, width), Vector3(deck_gap.x, 0.802, width),
				Vector3(1.021, 0.809, width), Vector3(1.407, 0.878, width),
				Vector3(deck_gap.y, 0.876, width), Vector3(2.19, 0.801, 0.817)]
		window_base.y = 0.794
		window_lean = 0.575
		glass = fixed(Color("#14212c"))
		var alloy_ink := fixed(Color("#727984"))
		for side: float in [-1.0, 1.0]:
			mirror(side)
			shell(false)
			sport_wheel(front, 0.251, 0.229, alloy_ink, steel)
			sport_wheel(rear, 0.336, 0.235, alloy_ink, steel)
			_canopy(stripes)
			_scoops()
			_nose()
			_stern()
		mirror(1.0)
		wipers(-0.933, 0.815, 0.35)
		nose_registration(0.268, 0.09)
		rear_registration(PLATE_Y, FASCIA - 0.014, rubber)
		rect(tails, FASCIA + 0.014, -0.101, 0.101, 0.754, 0.780, lamp)
		wing_section(0.883, [Vector2(1.102, 1.939), Vector2(1.100, 2.206),
				Vector2(1.127, 2.270), Vector2(1.155, 2.223), Vector2(1.137, 1.951)],
				[plastic, rubber, _shade(stripes, 0.55, 0.06), stripes, _shade(stripes, 0.72, 0.08)])

	## The low roof crown has its own colour and a broad edge chamfer.
	## The small rear pane closes the gap above four vanes in the engine deck.
	func _canopy(stripes: Array) -> void:
		var prev: Array[Vector3] = []
		for point: Vector2 in [Vector2(-0.965, 0.794), Vector2(-0.916, 0.812), Vector2(-0.147, 1.084),
				Vector2(-0.086, 1.104), Vector2(0.22, 1.113), Vector2(0.505, 1.091)]:
			var edge := _pane(point.x, point.y)
			var y := point.y + minf(0.018, (point.y - 0.794) * 0.25)
			var row: Array[Vector3] = [Vector3(0, y, point.x), Vector3(edge.x - 0.083, y, point.x),
					Vector3(edge.x - 0.052, lerpf(point.y, y, 0.55), point.x), edge]
			if not prev.is_empty():
				if point.x == -0.147:
					framed_screen(prev[0], prev[1], row[0], row[1], false)
				else:
					quad_flat(prev[0], prev[1], row[1], row[0], stripes, Vector3.UP)
				quad_flat(prev[1], prev[2], row[2], row[1], _shade(stripes, 0.62, 0.14), Vector3.UP)
				quad_flat(prev[2], prev[3], row[3], row[2], _shade(enamel, 0.58, 0.09), Vector3.UP)
				quad(prev[3], edge, _pane(point.x, 0.794), _pane(prev[3].z, 0.794), rubber, Vector3.RIGHT)
			prev = row
		var corner := _pane(1.015, 0.797)
		tri(prev[3], corner, _pane(0.505, 0.794), rubber, Vector3.RIGHT)
		framed_side([Vector2(-0.813, 0.825), Vector2(0.284, 0.843), Vector2(0.260, 1.063),
				Vector2(-0.062, 1.057), Vector2(-0.149, 1.029)], 0.955, 1.063)
		framed_side([Vector2(0.367, 0.845), Vector2(0.661, 0.870), Vector2(0.443, 1.048),
				Vector2(0.353, 1.058)], 0.955, 1.063)
		var a := Vector3(deck_half, 1.051, deck_gap.x)
		var b := Vector3(deck_half, 0.876, deck_gap.y)
		var c := Vector3(0.794, 0.897, deck_gap.y)
		var header := Vector3(0.485, 1.109, 0.505)
		framed_screen(Vector3(0, a.y, a.z), a, Vector3(0, header.y, header.z), header, true)
		quad(Vector3(0, a.y, a.z), a, b, Vector3(0, b.y, b.z), gap, Vector3.UP)
		var flank := _shade(enamel, 0.56, 0.051)
		quad_flat(header, prev[1], prev[2], a, flank, Vector3.UP)
		quad_flat(a, prev[2], prev[3], b, flank, Vector3.UP)
		tri(prev[3], c, b, flank, Vector3.UP)
		tri(prev[3], corner, c, flank, Vector3.RIGHT)
		var deck := section(c.z)
		quad(corner, c, Vector3(c.x, deck.y - 0.024, c.z),
				Vector3(c.x, corner.y, corner.z), flank, Vector3.RIGHT)
		tri(b, c, Vector3(c.x, deck.y, c.z), flank, Vector3.BACK)
		for i in 4:
			var p := a.lerp(b, 0.031 + i * 0.238)
			var q := a.lerp(b, 0.212 + i * 0.238)
			var leading := p + Vector3.UP * 0.018
			var trailing := q + Vector3.UP * 0.044
			quad(Vector3(0, leading.y, leading.z), leading, trailing,
					Vector3(0, trailing.y, trailing.z), plastic, Vector3.UP)
			quad(Vector3(0, p.y, p.z), p, leading, Vector3(0, leading.y, leading.z), rubber, Vector3.FORWARD)
			rect(self, q.z, 0, q.x, q.y, trailing.y, rubber)
			quad(p, q, trailing, leading, rubber, Vector3.RIGHT)
		tube(Vector3(0.758, 0.778, -0.718), Vector3(0.806, 0.871, -0.708), 0.022, rubber)
		mirror_case(-0.651, -0.119)

	## The closed scissor door ends just ahead of one recessed sill intake.
	func _scoops() -> void:
		line([Vector3(0.854, 0.753, -0.802), Vector3(0.854, 0.327, -0.693),
				Vector3(0.854, 0.369, 0.345), Vector3(0.854, 0.719, 0.397)],
				0.014, Vector3.RIGHT, _shade(enamel, 0.28, 0.6))
		side_rect(0.854, 1, 0.689, 0.714, 0.257, 0.369, rubber)
		side_rect(0.853, 1, 0.119, 0.145, -0.793, 0.406, rubber)
		var toe := Vector2(0.565, 0.153)
		var heel := Vector2(0.983, 0.191)
		var rise := Vector2(-0.054, 0.231)
		var outline: Array[Vector2] = [toe, heel, heel + rise, toe + rise]
		var centre := (toe + heel + rise) * 0.5
		var inset: Array[Vector3] = []
		var lip_ring: Array[Vector3] = []
		for p in outline:
			var edge := p + (p - centre).normalized() * 0.017
			inset.append(Vector3(width + 0.013, p.y, p.x))
			lip_ring.append(Vector3(width + 0.027, edge.y, edge.x))
		quad(inset[0], inset[1], inset[2], inset[3], gap, Vector3.RIGHT)
		for i in inset.size():
			var j := (i + 1) % inset.size()
			var a := lip_ring[i]
			var b := lip_ring[j]
			quad(a, b, inset[j], inset[i], _shade(enamel, 0.55, 0.17), Vector3.RIGHT)
			var mid := (a + b) * 0.5
			quad(a, b, Vector3(width, b.y, b.z), Vector3(width, a.y, a.z),
					enamel, Vector3(0, mid.y - centre.y, mid.z - centre.x))
		var root := Vector3(0.853, 0.786, 0.617)
		var lip := Vector3(0.878, 0.932, 1.168)
		var base := Vector3(0.885, 0.822, 1.163)
		var end := Vector3(0.847, 0.891, 1.724)
		var shoulder := Vector3(0.693, 0.975, 0.776)
		tri(root, lip, base, gap, Vector3.RIGHT)
		tri(root, lip, shoulder, enamel, Vector3.UP)
		tri(root, shoulder, _pane(0.617, 0.794), enamel, Vector3.FORWARD)
		quad_flat(shoulder, lip, end, Vector3(0.701, 0.927, 1.69), _shade(enamel, 0.58), Vector3.UP)
		tri(lip, base, end, _shade(enamel, 0.48, 0.09), Vector3.RIGHT)

	## The projectors and the indicator sit together along the nose's low rake.
	func _nose() -> void:
		bumper(-1, [[0.109, 0, rubber], [0.147, 0.015, enamel], [0.321, 0.056, enamel],
				[0.37, 0.073, enamel]], 0.486)
		quad(Vector3(0.351, 0.159, -2.274), Vector3(0.731, 0.159, -2.274),
				Vector3(0.643, 0.33, -2.234), Vector3(0.376, 0.33, -2.234), gap, Vector3.FORWARD)
		for y: float in [0.206, 0.269]:
			rect(self, -2.289 + (y - 0.159) * 0.234, 0.40, 0.64, y, y + 0.014, rubber)
		var old := xform
		var tilt := Transform3D(Basis(Vector3.RIGHT, atan2(1.0, 0.434)), Vector3(0, 0.451, -2.172))
		xform = old * tilt
		heads.xform = xform
		panel(self, -0.015, Vector3(0.414, 0.584, 0.0), Vector3(0.480, 0.733, 0.554), gap)
		panel(self, -0.029, Vector3(0.426, 0.577, 0.015), Vector3(0.489, 0.716, 0.540), glass)
		for p: Vector2 in [Vector2(0.497, 0.164), Vector2(0.592, 0.307)]:
			oval(self, Vector3(p.x, p.y, -0.043), 0.058, 0.075, steel, 12)
			oval(heads, Vector3(p.x, p.y, -0.057), 0.040, 0.051, lamp, 12)
		panel(self, -0.043, Vector3(0.534, 0.681, 0.457), Vector3(0.542, 0.691, 0.480), amber)
		xform = old
		heads.xform = old

	## The grille reads as a single dark band around the plate and across both
	## corners. The low wing mounts and the paired exhaust stay tucked inboard.
	func _stern() -> void:
		rear_apron(0.796, Vector3(0.844, 0.565, FASCIA), BUMPER_FLOOR, PLATE_Y,
				_shade(enamel, 0.42, 0.05), gap, _shade(enamel, 0.48, 0.10), rubber)
		rear_valance(0.529, Vector2(0.239, 0.411), BUMPER_FLOOR)
		rect(self, FASCIA + 0.014, 0.325, 0.407, 0.666, 0.681, plastic)
		rect(self, FASCIA + 0.014, 0.325, 0.407, 0.638, 0.653, plastic)
		rect(self, FASCIA + 0.014, 0.352, 0.499, 0.572, 0.597, fixed(Color("#b62c24")))
		_tail_cluster()
		box(Vector3(0.750, 0.951, 2.076), Vector3(0.046, 0.305, 0.133), _shade(enamel, 0.53), true)
		box(Vector3(0.866, 1.124, 2.094), Vector3(0.037, 0.070, 0.304), plastic, true)
		var old := xform
		xform = old * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(0.079, 0.214, half - 0.031))
		turn(Vector3.ZERO, [Vector2(-0.245, 0.048), Vector2(0, 0.048), Vector2(0, 0.037),
				Vector2(-0.052, 0.037), Vector2(-0.052, 0)], [steel, steel, rubber, gap], 12)
		xform = old

	## Each broad fork sweeps outward. The upper arm turns into the corner
	## while the amber and clear panes both sit low in the same housing.
	func _tail_cluster() -> void:
		var back := FASCIA + 0.015
		var lens := back + 0.014
		rear_bezel(back, Vector3(0.416, 0.802, 0.597), Vector3(0.431, 0.802, 0.796), 0.029)
		var route: Array[Vector2] = [Vector2(0.802, back), Vector2(0.837, 2.232), Vector2(0.850, 2.116)]
		for i in route.size() - 1:
			_course(self, route[i], route[i + 1], 0.597, 0.796, rubber)
		_fork(self, lens, 1.0, fixed(Color("#a6252c")))
		_fork(tails, lens + 0.014, 0.5, lamp)
		rect(self, lens, 0.549, 0.629, 0.611, 0.641, amber)
		clear_panel(lens, Vector3(0.460, 0.516, 0.615), Vector3(0.460, 0.516, 0.637), clear_lens)

	## The vivid red lens keeps the full fork. Only its narrower inner ribbon
	## emits light, so the brake glow leaves a red border even at night.
	func _fork(target: Shape, z: float, fill: float, finish: Array) -> void:
		var join := lerpf(0.704, 0.707, fill)
		var low := lerpf(0.704, 0.655, fill)
		var high := lerpf(0.704, 0.753, fill)
		var upper_floor := lerpf(0.750, 0.719, fill)
		var upper_roof := lerpf(0.750, 0.781, fill)
		var lower_floor := lerpf(0.646, 0.610, fill)
		var lower_roof := lerpf(0.646, 0.682, fill)
		rect(target, z, 0.447, 0.650, low, high, finish)
		target.quad(Vector3(0.650, join, z), Vector3(0.790, upper_floor, z),
				Vector3(0.790, upper_roof, z), Vector3(0.650, high, z), finish, Vector3.BACK)
		target.quad(Vector3(0.650, low, z), Vector3(0.787, lower_floor, z),
				Vector3(0.787, lower_roof, z), Vector3(0.650, join, z), finish, Vector3.BACK)
		_course(target, Vector2(0.790, z), Vector2(0.830, z - 0.009), upper_floor, upper_roof, finish)
