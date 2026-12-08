- Rainy nights on the bridges look calmer: the river under Most Świętokrzyski no longer shows the street's puddles, the deck stops mirroring the lit stays into white smears, the deck lamps' reflections no longer run into one glare, and lamps on the river in the rain read as long broken streaks instead of round blotches.

## Backlog
- fixed: the surface map writes a deck's road over the water under it, so the post pass laid street puddles on the river under bridges; the deck's own wet road and puddles mirrored the glowing stays; the river's lamp columns had a wide core and wash that merged neighbouring lamps (Codex review 2026-12-08: narrower core, fainter wash, rain breaks them up)
- found: on the phone, check the river beside Most Świętokrzyski in the rain at night (phone check 20zzwetdeck1)

## Decisions
- none: a shader fix of a misread surface map (no new owner, pattern or default); its root cause is guarded by check_deck_surface.gd
