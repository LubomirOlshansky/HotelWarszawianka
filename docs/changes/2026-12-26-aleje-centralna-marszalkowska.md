- The streets behind Aleje Jerozolimskie, from Warszawa Centralna to Marszałkowska, look like themselves: 68 houses and offices on Nowogrodzka, Poznańska, Pankiewicza, Żurawia, Wspólna and Marszałkowska are rebuilt whole, with their real roofs, courts, balconies and colours.
- The yards behind the houses have fences, bins, hedges, café tables and a playground.

## Backlog

- fixed: the ten-storey block on Marszałkowska between Żurawia and Wspólna was missing from the city
- fixed: generic houses and photo overlays between Emilii Plater and Marszałkowska hid the real balcony rhythms and roof shapes
- fixed: old plain copies of five new houses stood over them (thin map strips on the front, and scan houses whose centre lies in a court), one of them in the Powstańców set; `check_fronts.gd` and `front_set.py old` now find both kinds. The scan run that `specs/dsp.md` says to keep at Żurawia 47 is one of these and is replaced
- found: a long beige slab at about x -830, z 1075 is missing; the game shows a bare brown lot there

## Evidence

Eight single buildings: marszalkowska_85, marszalkowska_87, wspolna_47, wolf_marszalkowska, pko_marszalkowska, roma_office, nowogrodzka_urzad and nowogrodzka_palac (specs in `docs/landmarks/specs/`). Two street sets: `nowogrodzka_zachod` (19 houses, 34,373 triangles) and `wspolna` (41 houses, 37,594 triangles). The place script `aleje_yards.gd` holds the small things (15,078 of 16,000 triangles).

The shapes come from the 3D view and the LoD2 roofs, the fronts from dated street photos. Shaded rear walls and some roof fittings are approximate.

The ground of the place (parked cars, yard paving, setts on Poznańska, trees) is a map pass and lands with the next joint map batch, not here. The cobbles on Poznańska are drawn as plain road for now: their own ground layer changes the shader for old Adreno phones, which needs a phone run first, so it is left for a later change.
