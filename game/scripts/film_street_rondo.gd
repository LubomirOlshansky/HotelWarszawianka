extends RefCounted
## The two roundabouts and Jana Pawła II at street level for film_street.gd: tower lobbies, metro canopies, tram stops.
## Drawn into the caller's SurfaceTool in the models' material: LIT_WINDOW and LIT_SIGN glow at night, everything
## else takes the street's light. For reel takes only (film_street.gd); a player's game never loads it.

const Models := preload("res://scripts/models.gd")
const StreetParts := preload("res://scripts/street_parts.gd")


## The front `row` in its wall's frame `xf` (x along the wall from its left end, y up, z out to the street).
## False: not one of these.
static func front(_st: SurfaceTool, _xf: Transform3D, row: Dictionary) -> bool:
	match str(row["k"]):
		_:
			return false


## The thing `kind` at `xf` (z to the street). False: not one of these.
static func thing(_st: SurfaceTool, _xf: Transform3D, kind: String, _long: float, _paint: Color, _row: Dictionary) -> bool:
	match kind:
		_:
			return false
