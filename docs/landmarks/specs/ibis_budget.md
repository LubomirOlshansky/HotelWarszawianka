# ibis budget Warszawa Centrum

## 1. Identity

The long, thin hotel at Zagórna 1 stands between the shared drop-off and
Wybrzeże Kościuszkowskie. Small square windows perforate the pale slab above
a recessed base. The ends taper in plan, and the narrow south stair and
sign volume projects beside the parapet. A pale duct line runs down the
dark flat roof. [Hotel operator](https://all.accor.com/hotel/6401/index.en.shtml)

## 2. Massing

3D check: refs/ibis_budget/3dtiles/ibis_budget_top.png 2026-12-01

`python3 -I tools/massing_parts.py 1185,780,1260,865 --heights`. The image
manifest records the render date as 2026-12-03. Use the
named ten-corner outline for replacement. Orient the model from the
northwest court corner (1199.8, 799.4) toward (1239.5, 850.3). Five
guest-room rows plus the base give six levels at about 3.2 m, supported
by the 19 m LoD2 band. Use 19.0 m to the dark roof deck and 19.55 m to
the pale rim.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Budget guest slab at 1224, 822 | Named 67 × 15 m outline, 849 m², 20.8 m tag. LoD2 band 19 m over 722 m² | Five full window rows over a sixth ground level. Angled north and south ends, long flat dark roof and pale rim | fixed: model guest slab over a 3.2 m base, with a 19.55 m roof edge and angled ends |
| Recessed ground base and court lobby | West-side outline step around the middle of the long front. No separate map polygon | Low, glazed north half with a shallow grey roof edge. Upper slab overhangs the south half, leaving a dark undercroft | fixed: pale slab over a 1.6 m ground recess to the south and shallow projecting lobby strip to the north |
| Riverside grey base | No separate outline, against the river-facing side of the slab | Dark two-storey rectangular field toward the north, tapering with the slab at the north end | fixed: ground outline follows the inset with a dark shoulder to 6.35 m |
| South stair and sign volume | Eastern step at the south end of the named outline, about 6 × 7 m | Flat-roofed, mostly blind vertical core beside the angled south end, about half a floor below the main roof | fixed: separate light grey core with an 18.0 m lid |
| Roof plant | No separate map footprint | One long pale duct down the roof, two short turns near the ends and a row of low dark units beside it. Dull red track on the court side | fixed: pale duct and representative rectangular equipment groups on the dark deck |
| Styles at 1198, 848 | Separate named 1085 m² L outline, tagged 20.8 m | The capture shows excavation. Later street photos show the white L across the drive | not ours: ibis Styles at Zagórna 1a |
| Sawicki tenement just west of this survey box | Separate 17-corner outline centred at 1175, 838 | Pale masonry with a green mansard on the far side of the Styles excavation | not ours: the adjoining tenement |

## 3. Facade

Above the 3.2 m ground level, use five rows of small near-square
casements with `Bars.NONE` and no sill. Reserve about 1.05 m width
and 1.25 m pane height. The square-on river side reads as a long group
of 17 small axes, a blind gap and two pairs of fields near the north
end. From the south, use `kit_rhythm` with
`[-0.6, 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1, -1.3, 1,1, -0.6, 1,1, -0.5]`.
The grey base interrupts the lowest row in this group. Check the
outer north pair against the street view before facade sign-off.

The court face has a screenshot count of about 19 room axes, some
obscured at the north by the tenement. Use working weights from north
to south `[-0.6, 1,1,1,1,1,1,1,1,1, -0.55, 1,1,1,1,1,1,1,1,1,1, -0.7]`.
On the angled ends put two sparse columns on the north
(`[-1.2, 1, 1, -1.2]`), and one near the exposed edge above the
south core (`[-2.4, 1, -0.6]`), using simple panes on the sheltered
return. Use `kit_arcade` at the recessed base and shallow
`kit_shade` under the slab ends and above the lobby glass. No balcony
or loggia detail is visible.

## 4. Roof

The top view shows a dark flat membrane within a light parapet. A rusty-red
walk runs along the court side, set in from the rim. Place the dominant pale
duct on the long axis, turning toward the northern bank of rooftop equipment
and toward the south stair core. Represent the line of rooftop machinery
with seven low groups and two larger end units. The small separate grey
core cap is lower than the main deck.

## 5. Colour and material

Use cool off-white `#d7d6d0` walls, grey-blue `#818991` accent at the
base, and charcoal `#444b52` window frames, with muted blue-grey glass.
The deck is charcoal grey `#545557`, the muted track `#805d5d`, and
the duct pale grey `#aeb2b4`. M_STONE handles the shell and roof,
M_PANE the guest windows, M_PAVILION the lobby and M_LAMP the letters.

## 6. Ground

Keep the shared drive and parking aisles free. Put the ground-level lobby
and its glass under the north half of the court-facing front where the long
wing slightly projects. Keep the three arrival panes warm and the surrounding
glass quieter. The south side has a recessed column line under the overhang.
Collision follows the solid base and stair core.

## 7. Night and hours

Night check: refs/ibis_budget/night/ibis_budget_night_1.jpg 2026-08-26

Family: neon and letters, residential grid

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | outer south core and roofline near its river-facing end | blue-cyan | all night, cutoff unverified | plain IBIS text, shared pixel font in M_LAMP |
| lobby | court-facing ground floor under the north half | warm white | all night | kit_lobby |

By day and in rain: The white court face warms in low southwest sun. The
river-facing glazing reflects the cooler sky. Wet paving reflects the warm
lobby and a small blue sign highlight, with the letters brighter than the
guest windows and the lit ground.

## 8. Detail level and budget

L2 triangle budget 2200, set before the build. The facade plan is 1893
triangles. The base allowance includes the shell, distinct roof plant,
lit glass and lettering.
Use the top and orbit turntable for Phase 1. Check the facade with the four
lighting rows at driving zoom in Phase 2.

```sh
python3 -I tools/facade_budget.py casement:215 panes:25 arcade:1:6 arcade:1:5 shade:7 --base=465 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | tapered four-corner prism | about 65 × 14 m, rim at 19.55 m | diagonal to Zagórna | M_STONE off-white | Five hotel rows under a continuous pale rim |
| plinth | stepped prism | 3.2 m high, 1.6 m inset at south | under the upper slab | M_STONE base grey | Recessed lower level and projecting lobby edge |
| riverside shoulder | low box | about 27 × 1.3 m, top 6.35 m | northeastern half | M_STONE grey-blue | Two-storey base below the pale wall |
| core | flat prism | about 6 × 7 m, lid at 18.0 m | southeast end | M_STONE light grey | Projecting vertical sign volume |
| roof plant | flat duct and equipment boxes | about 48 m duct, seven low groups and two end units | flat main roof | M_STONE grey and light metal | Strong lengthwise roof pattern |
| guest windows | kit_casements Bars.NONE and return panes | 1.05 × 1.25 m, five rows | long faces and angled ends | M_PANE and charcoal frame | Small windows in long pale walls |
| base glazing | kit_arcade, kit_panes, kit_shade and kit_lobby | 3.2 m ground floor | court side | M_STONE, M_PANE and M_PAVILION | Glazed entrance and dark undercroft |
| signs | plain pixel letters | small high sign and short roof letters | south core and river end | M_LAMP blue-cyan | Blue night signature |
