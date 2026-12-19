- Ordinary houses between Hoża and Wilcza get balcony stacks clear of signs, shopfronts and corners. Exposed courtyard and rear walls keep windows that can light up at night. Low coping finishes flat roofs, with a few chimney stacks at party walls.

## Backlog

- fixed: H01, the house-types census now shares the ordinary OSM eligibility rule and bounds centre.
- fixed: H02, the photo-front check scores overlapping host outlines and reports unmatched fronts.
- fixed: H03, pitched fallback roofs fit the ridge to the footprint. Flat roof dressing uses supported coping, and flat-roof chimney stacks require a mapped party wall.
- fixed: A01–A02, street dressing builds on both roofless map stand-ins and the covered-yard check uses the shared flat map.
- fixed: A03, photo-front accuracy uses exact ratios. The modern minimum is 64.70% against the audited baseline of 22/34 (64.7059%). The classic minimum stays at 60%.
- fixed: A04–A06, LoD2 stair strips face the traced courtyard, balcony stacks follow the shader's floor and bay grid, and exposed rear walls retain shop-free windows.
- fixed: A07–A08, the bake checks the Marszałkowska 83 setback and Hoża return against the photo fronts. LoD2 roles require the wall to lie inside the district and match the host outline or one of its traced courts.
- fixed: The Poznańska HOTEL neon and placed shopfronts reserve their façade bays. Balcony, oriel and loggia edges clear either end of the wall by at least one bay.
- fixed: Relief keeps off any stretch of a wall that a neighbouring house touches (the bake calls a wall a party wall only when most of it adjoins), so no balcony stack hangs at the cream corner house's east end. One merged mesh per sector holds all relief (was a node and draw call per part, +9 on the Poznańska probe).
- fixed: Relief keeps 1.5 bays (was 1) clear of either end of a wall run, and a house standing within 3 m in front of the wall also ends the free stretch (was touching only), so no stack hangs at a corner or beside a neighbour's jog. The relief node casts no shadow: it was +2 draws and objects a sector (main and shadow pass), now +1 per sector with relief. `tools/check_house_relief.py` (in the `housezones` step) asserts the margin on the pilot outlines. A zero-cost merge into the wall mesh would lose the late clearing of storefront bays, so it stays one node per relief sector.
- fixed: The exposed walls of service wings use the courtyard window shader. A traced court on the measured side of a wall takes precedence over a conflicting outline role.

## Roadmap

- added: Review the Hoża–Poznańska wall roles pilot on both city paths at driving zoom.

## Decisions

- none: yard props removed from the pilot (planters 22-55 m from mapped paths, not visible at driving zoom); no global architecture change.
