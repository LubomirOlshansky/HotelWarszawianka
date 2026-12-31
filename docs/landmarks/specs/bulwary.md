# The Vistula boulevards' dressing

The Powiśle boulevard has three dressing sites. The six riverside bar pavilions
(`bulwary_pawilony`) have their own [pavilion spec](bulwary_pawilony.md). This sheet covers
the small bars (`bulwary_bary`) and the timber strips by the river (`bulwary_pomosty`).

## 1. Identity

Low black modular kiosks serve from open, lit hatches beside the white pavilion. Each has a glazed
end and a small timber terrace with a white umbrella. Three older containers keep blue, red and
yellow paint. Timber strips along the river carry rows of leżaki. Signs retain the game's parody words.

## 2. Massing

The black kiosk row follows `refs/blvd/plan_B.png` and `refs/blvd/osm_B.txt`. Sheets 04–10
follow the promenade from the footbridge to the kiosks. Sheets 07–08 also show the separate dark
timber restaurant at plan B u 223–269, built as `bella_italia` and used here as a reference for
the terrace furnishings and night lighting.

3D check: refs/blvd/plan_B.png 2026-12-26 (orthographic plan, no 3D view was read for these kiosks; their heights come from the panoramas on sheets 07 to 10)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Modular kiosk row | Six mapped units and one existing infill before Punkt widokowy | Street panoramas show a row of low black boxes with flat roofs | fixed as black-panel modules with lit hatches and glazed ends |
| Older containers and other small bars | Mapped groups in the park and farther south | Group footprints come from the map | fixed as low kiosks with three coloured containers in the older park group |
| Dark timber restaurant | Separate retail outline on plan B | Sheets 07–08 show a raked timber facade and a lit pergola | not ours (built by the separate Bella site) |
| Sun decks | Timber strips sited along the shore runs | Low platforms follow the river | match the existing deck-strip locations |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| River front | The café decks and river | 225 | refs/blvd/sheet_08.jpg, refs/blvd/sheet_09.jpg | yes | White umbrellas on timber platforms, open serving hatches |
| Inland back | The cycle path by the white pavilion | 45 | refs/blvd/sheet_08.jpg, refs/blvd/sheet_09.jpg | yes | Horizontal black panels separated by dark joints |
| Ends | Gaps between kiosks | 135 | refs/blvd/sheet_08.jpg, refs/blvd/sheet_09.jpg | no | Glass to one end in a black frame |

## 4. Roof

The small bars have flat roofs with a 0.14 m fascia and a 0.12 m overhang. Their hatches sit
under shallow propped flaps.

## 5. Colour and material

Black kiosk panels `#27292b`, dark glass `#434f55`, white canvas `#f2efe7` and timber `#a37a52`.
The older containers keep blue, red and yellow paint with dark ribs on their backs. The riverside
strips use mixed canvas colours. The existing mesh surface carries `M_STONE`, `M_PAVILION` and
`M_LAMP`.

## 6. Ground

Each module and freestanding deck samples its own footprint with `_ground_under`. The collision
rings follow the modules. The decks and umbrellas are open street furniture.

## Night and hours

Night check: refs/blvd/sheet_09.jpg 2026-08-26
Family: screens and shop glass
Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Glazed ends and the recesses behind the open hatches | warm white | evening | M_PAVILION + 0.75, M_LAMP |
| letters | The signed modules' roof edges | neon | evening | _bulwar_sign |

By day and in rain: white umbrellas and roof edges mark the modules from above. The dark glass
catches the sky between the panels.

## 7. Detail level and budget

L2 exception for the kiosk row and older groups in `bulwary_bary`. The site measures 2930 triangles
against a budget of 3516. The existing `bulwary_pomosty` budget is 1450 triangles.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| kiosk | Panel walls and flat lid | Mapped box, about 2.9 m including roof | Along the promenade | M_STONE black | Black modular bar |
| container | Ribbed walls and flat lid | Mapped box, about 2.8 m including roof | Older group in the park | M_STONE coloured paint | Three original containers |
| glass | Window and frame | One end above a 0.34 m sill | Kiosk end | M_PAVILION | Glazed end |
| hatch | Recess, counter and flap | 68% of the serving face, 1.04–2.09 m above ground | Deck side | M_LAMP, M_PAVILION, timber | Open serving hatch |
| bar deck | Low timber platform and umbrellas | 2.55 m deep | Before each module | M_STONE timber and white canvas | Bar seating |
| sun deck | Low timber platform with leżaki | 10 × 3.2 × 0.25 m | Existing shore spots | M_STONE timber and canvas | Sun decks |
