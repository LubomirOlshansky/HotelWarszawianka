# Pomnik Wincentego Witosa (al. Ujazdowskie / Wiejska)

Site key `witos` in `game/scripts/landmarks/ujazdow.gd` (`_find_witos`, `_build_witos`).
Modelling queue v2 row 24 (missing), Gemini lane. Today the game shows the generic OSM statue
stand-in from game/data/monuments.json (`statue`, -28.8, 697.78, "Wincenty Witos"); this site
replaces it (the stand-in joins SKIP in tools/bake_monuments.py and leaves monuments.json).

Sources: Google Photorealistic 3D Tiles via Cesium ion, 2026-11-28 (`refs/witos/3dtiles/`: eight
orbits at pitch -25, top-down); Google Street View, 2026-11-28 (`refs/witos/streetview/`: the
h090 frame shows the statue on its pedestal with the steps); Mapillary (`refs/witos/street/`).
Reference only, gitignored, never copied.

## Identity

The bronze statue of Wincenty Witos (1998) on its granite square at the corner of al. Ujazdowskie
and Wiejska, by the Sejm. What makes it read as itself from the iso camera:
1. A tall dark bronze figure #3a3a34 striding forward in a long open coat, about 3.6 m tall.
2. A tall pale granite pedestal #cfccc4, a plain slightly tapered block about 2.2 x 2.2 m and
   4.0 m tall, on a two-step base.
3. The paved granite square around it #bdb8ae with a wide flight of low steps across the square
   in front of the statue, and two long dark green hedges #3f5a36 in low granite troughs beside it.

## Massing

Centre (-28.8, 697.78), ground = `_ground_under`. The statue faces the street corner (work out
the facing from the 3D top view: the steps run across the square in front of the figure; the
stand-in's yaw 0.184 is a hint).
- Base: two granite steps 0-0.3 m and 0.3-0.6 m (4.4 m and 3.6 m square).
- Pedestal: 2.2 m square at the bottom, 1.9 m at the top, 0.6-4.6 m, a thin cap slab 4.6-4.8 m.
- Figure: 4.8-8.4 m: legs apart in stride, long coat as a flared frustum, torso, shoulders, head;
  one arm forward a little.
- Square: a low granite flight of three 0.15 m steps about 12 m wide, 5 m in front of the
  pedestal; two hedges in troughs 8 x 1.2 m, 0-1.0 m, either side behind it.

## Facade

No building facade; kit parts not needed. Pedestal and steps are plain boxes with a lighter top
face; the figure is a few low-poly boxes and frustums, like `_build_wyszynski`.

## Roof

None; the figure's head and shoulders are the top. Keep nothing thin and tall (no flagpole).

## Colour and material

Bronze #3a3a34, granite #cfccc4 (tops a touch lighter), paving and steps #bdb8ae, hedge #3f5a36,
troughs #b5b0a6. All M_STONE. No new material, light or node. No inscription text.

## Ground and night

Collision: the pedestal square (2.4 m) and the two hedge troughs. At night nothing glows.

## Detail level and budget

L2 (a monument on a corner square). Budget 700 triangles; set `"witos": 700` in both
game/tools/check_mesh_quality.gd BUDGET and game/tools/check_sites.gd BUDGET.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wi_figure | striding figure in a long coat | 3.6 m tall | on the pedestal | M_STONE #3a3a34 | 1 |
| wi_pedestal | tapered granite block, cap slab | 2.2 m square, 0.6-4.8 m | centre | M_STONE #cfccc4 | 2 |
| wi_base | two granite steps | 4.4 / 3.6 m square | under the pedestal | M_STONE #cfccc4 | 2 |
| wi_steps | low flight of three steps | 12 m wide | in front of the statue | M_STONE #bdb8ae | 3 |
| wi_hedges | hedges in granite troughs | 8 x 1.2 x 1.0 m | either side behind | M_STONE #3f5a36 / #b5b0a6 | 3 |
| collision | pedestal and troughs | full height | centre, troughs | (collider) | 1 |

As built, 2026-11-28: layout follows the 3D Tiles top-down/orbit views and Street View (`h090`):
the figure faces NNW (`WI_FWD = (-0.1830, -0.9831)`, matching yaw 0.184 and the north kerb) across
an elevated granite terrace (`0-0.45 m`) behind the 11.8 m wide front flight of three steps; the
two granite hedge troughs follow 3D Tiles asymmetrically — one running along the west flank of the
steps and terrace (`10.4 x 1.35 m`) and the second framing the rear behind the monument
(`12.28 x 1.50 m`) — paired with a low east granite cheek curb and two short flanking granite
planters beside the stepped base; the pedestal includes the square plinth block (`0.93-1.38 m`),
bevelled cap (`4.66-4.76 m`) and dark bronze footplate (`4.76-4.86 m`) seen in Street View, and the
striding figure tops out at `8.40 m` above ground (432 triangles, budget 700).
