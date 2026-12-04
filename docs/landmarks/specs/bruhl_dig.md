# Pałac Brühla archaeological dig

## Identity

`bruhl_dig`, Wierzbowa 1, at the northwest corner of Plac Piłsudskiego. The game shows the works
as photographed on 2026-06-03. Recognisable features are the broad sandy cut, low red-brick
cellar runs and broken vaults, the silver-grey fence with red-and-white panels, and the yellow
excavator across the open staging area. The 25-view June sheet is
`refs/saski_reel/sheets/photos_recent_reconstruction.jpg`.

## Massing

3D check: refs/saski_reel/3dtiles_area/saski_reel_top.png 2026-12-03 (render date). The tiles
predate the dig and show lawns and paths. The cut's extent comes from the June 2026 photos,
aligned to the game map by the Metropolitan, Hotel Europejski and Teatr Wielki sightlines.
The operator's spring field report covers more than 8,000 m² across the palace grounds, including
the main block, southern wing, former ministry pavilion and garden. That is the investigation area.
The game's fence and cellar plan are approximate, with the staging area and open excavation both
inside the fence. [Pałac Saski field report](https://palacsaski.pl/aktualnosci/pierwsze-miesiace-badan-archeologicznych-sezon-2026)

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Fenced site | Saxon Garden park and paths northwest of `grob` | Green wedge between the garden, theatre street and square | fixed in the 2026 scene as disturbed ground and a perimeter fence |
| Archaeological cut | No Brühl building part | Open ground | differs because the June photos show a shallow cut and exposed brick |
| Metropolitan and Teatr Wielki | Buildings opposite the northern boundary | Curved glass block and theatre mass | not ours, kept as city landmarks |
| Tomb of the Unknown Soldier | `grob` near (-866, -769) | Arcade at the square's west edge | not ours, leave its forecourt clear |

## Facade and exposed faces

Keep the rim low and broken. The brickwork reads as interrupted parallel and cross walls, with a
few connected rooms, varied crowns, open bays and retained earth. Put short barrel-vault fragments
in the central grid. The square edge has see-through grey panels at roughly three-metre intervals.
Use intermittent red-and-white safety panels, with a more opaque grey run on the west.

## Roof

The excavation is open to the sky. The reference top view shows the lawn, and the June photos show
the broken barrel curves, an excavator cab and temporary tents beyond the works. Leave the tents
out of the permanent scene because their duration is unconfirmed. The June sheet does not identify
a permanent site hut inside this perimeter.

## Colour and material

Use `M_STONE` vertex colours. Pale sand covers the floor, with broad irregular patches of
trodden brown earth and grey rubble. Earth banks are darker than the floor. Dusty mortar and
varied crowns break up the burnt-red brick. The red-and-white safety panels, yellow excavator
and blue hoses are small accents against the grey fence.

## Ground

Fence the wedge southwest of the road in front of the Metropolitan and northwest of the Tomb.
Use the city's sunken-ground pipeline before the lawn and terrain are drawn. The main sand floor
sits about 2.3 m below the reference grade. Sloping banks rise to a narrow lawn shoulder
inside the fence, which follows the original ground level. Keep the pavement and Tomb approach
available. Cars can pass through the fence panels.

## Night and hours

Night check: no night photo (works site), family default

Family: floodlit stone

Profile: industrial

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | Two small temporary lamps at the excavation rim | Warm white | all night | `M_LAMP` fixture faces |

By day and in rain: Low sun lights the soil banks and brick crowns. In rain the damp cut and
nearby paving pick up the warm fixture highlights. Leave the floor and the surrounding ruin dark.

## Detail level and budget

L2. Budget 3000 triangles for the merged landmark surface. Allocate up to 1500 to the fence,
500 to the cut and banks, 500 to the masonry and 500 to the machinery, equipment and lamps.
Check the full footprint on the turntable, exposed faces on the four-time closeup sheet, and
location and scale in the two requested city cameras.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| cut | Irregular floor and graded banks | About 2.3 m down | Inside fence, with open staging space | Sand and umber, `M_STONE` | Wide low excavation |
| cellars | Broken parallel and cross walls, two vault fragments | Walls 0.4–1.0 m thick with varied crowns | Central and southern cut | Brick and dusty mortar, `M_STONE` | Exposed room plan |
| fence | Open steel panels and intermittent safety boards | About 2 m high | Entire perimeter | Grey, red and chalk white, `M_STONE` | Active works enclosure |
| spoil | Irregular sand heaps, scattered rubble and concrete stubs | Heaps about 1–2 m high | Staging and beside trenches | Sand, brick, concrete, `M_STONE` | Excavated material |
| excavator | Tracked house, glazed cab, elbowed boom and bucket | About 6 m long including arm | North staging area | Yellow, charcoal and grey blue, `M_STONE` | Works machinery |
| equipment | Rod pile, hoses and survey markers | Rod pile about 4 m across | Near the centre and alongside walls | Rust, blue and white, `M_STONE` | Archaeology in progress |
| lamps | Two slim poles with small heads | About 3 m high | Opposite banks | Grey metal and warm white, `M_LAMP` faces | Works site after dusk |
