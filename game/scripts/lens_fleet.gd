extends RefCounted
## The bodies traffic wears through the street lens: taxis, vans, buses, services and two-wheelers.
## traffic.gd swaps a kind's whole mesh when the view changes, so nothing is added to the frame's draws.
## Cars have near_cars.gd instead, because there are too many of them to detail every one.
## A maker is one script per kind with `static func shapes(night: bool) -> Array[Models.Shape]`, in the order
## of Models.TRAFFIC[kind] (police: Models.police_mesh, two-wheelers: BikeRiders.shapes).

const Models := preload("res://scripts/models.gd")
const NearCars := preload("res://scripts/near_cars.gd")
## Traffic.Kind to its maker. Loaded when first drawn, so the launch doesn't carry their scripts.
const MAKERS := {
	1: "res://scripts/street_taxis.gd",
	2: "res://scripts/street_vans.gd",
	3: "res://scripts/street_buses.gd",
	4: "res://scripts/street_services.gd",
	5: "res://scripts/street_bikes.gd",
}
const BUS := 3
## Triangles of a whole family after padding.
const MOST := {1: 1400, 2: 1500, 3: 2600, 4: 1700, 5: 900}

static var _made := {}


static func has(kind: int) -> bool:
	return MAKERS.has(kind) and ResourceLoader.exists(MAKERS[kind])


static func shapes(kind: int, night := false) -> Array[Models.Shape]:
	return load(MAKERS[kind]).shapes(night)


## The family of a kind, made once; null for a kind without a maker. Only the bus has another sign at night.
static func mesh(kind: int, night := false) -> ArrayMesh:
	if not has(kind):
		return null
	var key := kind * 2 + int(night and kind == BUS)
	if not _made.has(key):
		_made[key] = Models.family(NearCars.align(shapes(kind, night)))
	return _made[key]
