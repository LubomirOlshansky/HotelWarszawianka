- Warszawa Ochota stands where it really does: the striped saddle-roof hall is up at street level on the Aleje Jerozolimskie bridge with the trains running underneath, its stairs go down along the platform, the sand and grey roof dips to white wedges by the pavement, the WARSZAWA OCHOTA board stands on two posts past the hall, and the WKD kiosk row sits on the pavement by the road.

## Backlog
- fixed (build 20 map row M2, F 10 Dec): the hall stood on the rails. The hall is square, so `_och_frame` took its u axis along the tracks and the deck came out at the cutting floor (8.1 m) instead of the street (14.3 m); `railway.och_hall_frame` now points +u at the side whose ground is highest (the street) and `och_deck_levels` samples the street on both rims.
- fixed (F 10 Dec): the lift shaft on the platform: footbridge lifts are skipped inside a station site (`map_builder._build_footbridge_stairs`, `_marks.replaces`), the site brings its own stairs.
- fixed (F 10 Dec, Street View): roof stripes on top (sand and dark grey), low corners down by the pavement on white plastered wedges instead of struts 3 m up; the high diagonal set by the real orientation.
- fixed (F 10 Dec): the name board left the hall's glass and the footbridge's end; it stands on two posts past the hall's east side, facing west, with a blank blue hexagon (no real brand). The grey kiosk cube became a slim ticket machine; the hole between the footbridge's end and the road is paved (deck strips on both sides).
- fixed (F 10 Dec): the WKD kiosk row (`wkd_ochota`, "pasaż") stood down by the tracks; its slab is at street level, the nine kiosks face the road with awnings.
- guard: check_rail_network HALL: a station hall's deck is within 0.8 m of the street on its street side and the street is at least 3 m above the cutting floor (red on the old axis: "+u side is no street").
- found: the WKD south strip and the Plac Zawiszy west mouth corner (-2437,968) still need the covered-way treatment (Trains.COVERED + MOUTHS); next PR.
- phone check: 21zzochota2.

## Roadmap
- v1.0 checklist: "Beta feedback build 20 fixes" (map row M2 of /mnt/project-files/build20-feedback/PLAN.md v3)

## Decisions
- none: applies the railway height rules (ADR-0020) to one station's frame; the HALL rule extends check_rail_network.
