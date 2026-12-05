# Plac Zamkowy tree: look v2

**Player-visible:** the Christmas tree now reads as a dark spruce studded with dense blue point lights (a few ice, white and warm ones), with bigger white teardrop baubles, a larger gold star and thinner light strings.

**Found/fixed:** art review against 2026 photos: the teal glow looked flat. Foliage is now M_LAMP+0.9 (shader point-light cells, still gated by `tree_light`), 16 rings of drops, star 1.6 m.

**Roadmap:** ticks nothing new; extends the Plac Zamkowy Christmas line. Zamkowy 8,097 tris (budget 8,300), shader budget OK, no new draw calls.
