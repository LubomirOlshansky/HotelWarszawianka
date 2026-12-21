- At night, Most Świętokrzyski’s pylon is lit from the deck up, the cables fade toward the summit, and the red beacon reads as a smaller point.

## Backlog

- fixed: the stays of Most Świętokrzyski shone at one brightness along their whole length and overpowered the pylon in the night reel. The shaft’s wash now fades from deck level.

## Roadmap

- added: Verify the night lighting on Most Świętokrzyski in the take-7 grade on both city paths.

## Decisions

- Graded membrane stays replace `M_LAMP` on the cables. A constant glow made the two fans crowd
  the pylon, so the new profile fades from the deck toward the shaft. The beacon keeps `M_LAMP`.
- Deck-relative stone emission gives the pylon its uplight. Real lights would add lighting work
  to the night view on phones.
- The existing facade kit and building shader carry both profiles in the mesh UVs. A separate
  emitter would duplicate that path and add another render object.

## Evidence

Compare the take-7 frame in `film_2am` and measure linearized screen luminance on the shaft and both stay fans. The target is below 0.45, including lamp wash. Check the stays in motion for shimmer.

### Stone and membrane material parameters

The parameter is the fractional part of `UV2.x`. The facade kit and landmark builders write it,
and `building.gdshader` selects the look. The shader cannot read GDScript constants, so
`check_deck_surface` compares the two named copies and guards the bridge's reserved fractions.

| Material | Parameter | Builder use | `building.gdshader` look |
| --- | ---: | --- | --- |
| `M_STONE` | `0.0` | Default facade kit stone, including the pylon cap | Plain stone grain and cornice |
| `M_STONE` | `0.125` | MDM and Praga courtyard window grids | `court_grid` on walls (`0.10 < param < 0.15`) |
| `M_STONE` | `0.375` | Świętokrzyski footing and shaft (`SWIETO_PYLON_PARAM`) | Deck-relative uplight and suppression of lamp wash within `0.01` of the parameter |
| `M_STONE` | `0.5` | `M_STONE_LIT`, including cathedral gables | Warm floodlight from the stone branch's `step(0.25, param)` fallback |
| `M_STONE` | `0.625` | `FLOOD_RED` nightclub facades | Low red uplight (`0.61 < param < 0.64`) |
| `M_STONE` | `0.65` | `FLOOD_SOFT` on small monuments and the Rotunda | Reduced-strength palace wash |
| `M_STONE` | `0.75` | Default `FLOOD_CREAM` on floodlit landmarks, also declared as `M_STONE_FLOOD` | Full cream palace wash |
| `M_STONE` | `0.85` | `FLOOD_WARM` on stone facades | Amber palace wash |
| `M_STONE` | `0.95` | `FLOOD_COOL` on stone facades | Cool LED palace wash |
| `M_MEMBRANE` | `0.0` | Plain membrane on stadium roofs, the MSN light well, Deski court, grill and VHS ghosts | Faint warm emission with gain `0.18` |
| `M_MEMBRANE` | `0.5` | MSN walls, Poniatowskiego towers, Kładka fascia and the Novotel car park mural | Brighter warm emission with gain `0.7` (`param > 0.25`) |
| `M_MEMBRANE` | `0.75` | Both Świętokrzyski stay fans (`SWIETO_STAY_PARAM`) | Emission graded along the beam within `0.01` of the parameter |
