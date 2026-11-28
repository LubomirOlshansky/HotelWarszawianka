# Intraco (Stawki 2)

Site key `intraco` in `game/scripts/landmarks/muranow.gd` (`_find_intraco`, `_build_intraco`).
F's priority (2026-11-28 16:26 UTC: "intraco треба замоделити"), Gemini lane. Today the map shows
a plain prism. Intraco Prime (the low new building next door, queue row 51) is not this site.

Sources: Google Photorealistic 3D Tiles via Cesium ion, 2026-11-28 (`refs/intraco/3dtiles/`:
eight orbits at pitch -25 and the top); Google Street View, 2026-11-28 (`refs/intraco/streetview/`:
the glass shaft over the green podium from Stawki, the car park and the Andersa side). Reference
only, gitignored, never copied. OpenStreetMap landmark "Intraco" (9 nodes, about 65 x 61 m,
x -1895 to -1830, z -2299 to -2237), found by name; it holds the tower and the podium round it.

## Identity

The 1975 office tower Intraco I, one of Warsaw's first glass high-rises. What makes it read as
itself from the iso camera:
1. A tall plain slab-like shaft wrapped entirely in dark teal-green mirror glass #2f5a5a in a fine
   square mullion grid #1f3a3a, flat-topped, about 107 m to the roof (38 storeys).
2. The shaft's narrow ends are stepped: a vertical recessed notch runs up one corner (see the 3D top
   and the orbit views), so the slab is not a simple box.
3. A low two-storey podium round its foot in flat dark green metal panels #1f4a40 with a band of
   dark ribbon windows, an entrance canopy on the car-park side; a grey flat roof on the podium.
4. On the roof: a dark plant storey and a grey flat roof. The real roof mast is left out on
   purpose (helicopter rule: nothing tall and thin).

## Massing

Ground = `_ground_under`; work out the shaft's footprint, its long axis and the corner notch from
the 3D top view and the orbits (the OSM outline is the podium plus tower; print the frame once).
- Podium: the outline (simplified), 0-7.0 m, flat roof.
- Shaft: a slab inside the outline, about 22 x 40 m (measure on the top view), 0-104.0 m, with the
  stepped corner notch about 4 x 4 m running the full height.
- Crown: a set-back dark plant storey 104.0-107.5 m.

## Facade

The shaft is a tower over 12 storeys: by docs/design/facade-kit.md section 9 it keeps a tower skin
(`M_SKIN` with the S_MIRROR or S_GRID style, whichever reads closer to the photo's dark teal mirror
grid) for the whole shaft, in the photo's glass colour, and takes real parts only where the eye
lands: thin mullion lines at the notch edges and the shaft corners (kit_pilaster or kit_ledge in
the mullion colour), a dark band at the plant storey. Podium: kit_casements ribbon windows in the
rhythm seen in Street View (kit_rhythm), dark green panel wall, kit_shade over the ribbon and the
entrance canopy, kit_door for the entrance. No signs, shop names, logos or banners (the real
podium carries restaurant and bank signs: leave them all out).

## Roof

Shaft: grey flat roof #8a8d90 with the dark plant storey #2c3436 set back, a few plain plant boxes;
no mast. Podium: grey flat roof with a parapet.

## Colour and material

Glass #2f5a5a, mullions #1f3a3a, podium panels #1f4a40, roofs #8a8d90, plant storey #2c3436. Shaft
in M_SKIN (an existing mode), the rest M_STONE (glass by the kit). No new material, light or node:
one site mesh.

## Ground and night

Collision: the podium outline and the shaft. At night the tower skin's own night look; the podium's
entrance glows softly (M_PAVILION); nothing else.

## Detail level and budget

L3 (a skyline landmark F asked for). Triangle budget 3000 (a skinned tower is cheap; the budget
goes to the podium front and the crown). Set `"intraco": 3000` in both
game/tools/check_mesh_quality.gd BUDGET and game/tools/check_sites.gd BUDGET.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| int_shaft | glass slab with a stepped corner notch, mirror grid skin | about 22 x 40 m, 0-104.0 m | centre of the outline | M_SKIN #2f5a5a | 1 |
| int_notch | recessed corner notch with mullion edges | about 4 x 4 m, full height | one corner | M_SKIN / M_STONE #1f3a3a | 2 |
| int_crown | set-back dark plant storey, flat roof | 104.0-107.5 m | shaft top | M_STONE #2c3436 | 4 |
| int_podium | two-storey dark green panel podium, ribbon windows, canopy | 0-7.0 m | outline | M_STONE #1f4a40 | 3 |
| collision | podium outline and shaft | full height | outline | (collider) | 1 |

As built, 2026-11-28: Measured from the 3D Tiles top view (`refs/intraco/3dtiles/intraco_top.png`) and orbits, the shaft is 46.3 x 18.4 m aligned with the podium's north edge (ENE-WSW) and set along the north side of the 58.1 x 54.0 m podium (6.5 m from the north edge, leaving ~29 m of podium roof south toward Stawki) rather than centred, and carries symmetric full-height central vertical recessed notches (5.8 m wide x 1.7 m deep) on both narrow east and west ends rather than a single 4 x 4 m corner notch. Shaft glass uses `S_MIRROR` tuned to `#204e4c` so the daylight sky blend stays deep teal-green with subtle mullions instead of washing out pale blue, with a dark base flashing collar (`7.0-7.75 m`) to ground the shaft on the podium roof and prevent a stray lit slit at night. Podium adds the real south entrance recess, metallic-grey canopy (`#7b8488` / `#969ea2` coping), roof skylight pavilion with dressed casements, two glazed north corner stair/vent towers, and muted steel-teal window frames (`#748a88`, clear of the dark `#1f4a40` wall). Old street block `238560043` skipped in `fronts.gd` `LM_BLOCKS`.
