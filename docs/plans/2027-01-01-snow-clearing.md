# Snow clearing: "Zima znowu zaskoczyła" (F 2026-12-31)

F asked for a winter mission where you clear snow with a tractor. Design page (games research, six
missions on one surface-clearing mechanic): https://claude.ai/artifact/3Viia3417ZA9tsXev42juA

## First version
Plac Konstytucji's car park island (`tools/mdm_ground.py` ISLAND). A parody tractor "NIEDŹWIEDŹ 330"
with a front blade. Snow lies on the asphalt; the blade clears it, a wall of snow grows in front of
the blade and is pushed into a dump zone; a full blade spills to the sides. A percentage counts;
85 % wins, 100 % gives the third star; the last patches light up by themselves. No fail state and no
hard time limit. Jokes: a buried parked car brings out its owner in slippers, snow on the tram
tracks makes the tram ring, a snowman, a chair holding a parking spot. Offered in Zima, and from
1 December to the end of February also in Lato, lending snow for the run only.

## Parts and their interfaces (built in parallel; keep these names)

Coordinates are world X, Z as `Vector2`.

**A. The surface** (`game/scripts/snow_field.gd`, `snow_surface.gd`, `game/shaders/snow_field.gdshader`,
`game/tools/check_snow_field.gd`). Reusable by later cleaning missions (sweeping, washing, mowing).
- `SnowField` (RefCounted, data only, deterministic, no nodes):
  - `static func make(area: PackedVector2Array, holes: Array = [], cell := 0.5) -> SnowField`
  - `func set_dump(zone: PackedVector2Array) -> void`
  - `func push(left: Vector2, right: Vector2) -> void`: the blade's two ends this frame; clears what the
    blade swept since the last call; `func lift() -> void` forgets the last segment (blade up, jumps)
  - `var load: float` (0..1, snow carried by the blade), `var dumped: float` (cells' worth)
  - `func cleared_share() -> float` (0..1 of the snow cells), `func leftovers(max_n := 12) -> Array`
    (Vector2 centres of the biggest remaining patches)
  - `func snow_at(p: Vector2) -> float` (0 clear, 1 fresh, above 1 a spilled bank), `var dirty: bool`
- `SnowSurface` (Node3D): `func setup(field: SnowField, ground: Callable) -> void` (`ground.call(x, z)`
  returns the height), updates itself while `field.dirty`, at most 10 times a second; draws the snow
  ~0.2 m thick with the cleared track and side banks, readable from above AND from the low camera
  behind the car. Budget: at most 3 draw calls, no change to the city's shaders, no allocation per
  frame. `func highlight(points: Array) -> void`, `func load_wall(left, right, load) -> void` (the
  snow heap in front of the blade).

**B. The tractor** (`car.gd`, `models.gd`, a model script, `game/tools/check_tractor.gd`).
- `car.set_model("tractor")`, a lent vehicle in `car.BORROWED` like "ogorek": slow (about 28 km/h),
  heavy, tight turning, its own engine note, wider collision box; the player's own car returns with
  `set_model(<what it was>)`. Low-poly flat-colour model in the game's style: orange cab, big rear
  wheels, small front wheels, a 3 m blade, a beacon light. Parody name only, no real brand.
- `func blade_segment() -> Array` on the car: `[left: Vector2, right: Vector2]` in world X, Z for
  the tractor, `[]` for anything else.

**C. The mission** (`game/scripts/snow_clear.gd`, `game/data/snow_clear.json`, words in
`game/data/dialogue.json` group `snow_clear`, dev flags, one join line in `main.gd`,
`game/tools/check_snow_clear.gd`).
- An activity of the kit (`extends activity.gd`, docs/architecture/extending.md): start circle on the
  island, map and QUESTS entry, offer and result cards with AGAIN, ✕ ends it and restores the car and
  the weather, record in `wallet.keep.snow_clear`, pay like similar jobs.
- Flags `--snow-clear=go` (straight to the start) and `=bot` (a test driver clears the square).
- Uses A and B only through the names above.
