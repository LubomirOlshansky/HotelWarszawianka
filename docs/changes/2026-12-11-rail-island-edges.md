- Railway: the island platforms west of Plac Zawiszy have straight edges along their tracks, with no more kinks at their west ends.

## Backlog
- fixed: railway: the island platforms rail_yard.gd builds from OSM footways between two tracks followed the footway's own line. Where the footway jogs 2 m across the island (the west ends towards Główna), the edges, measured square to that jog, kinked by up to 3.3 m (F, build 20 M2 item 4). The island now runs midway between its two tracks' edges, measured square to its direction over 9 m. A short footway lying on a longer island no longer makes a second, overlapping island, and an end where the footway hooks off the island is trimmed
- found: the earlier note "the platforms break on the 512 m sector line x = -2560" (2026-12-10) was this jog: the kink sits at x -2507..-2520 and -2566..-2575, not on the sector line
- added: check_rail_network KINK: each island's drawn edge against the chord two samples each side; any sample more than 0.6 m off fails (main: 55, now 0)

## Roadmap
- added: "Railway: island platforms straight along their tracks (docs/design/rail-network.md)"

## Decisions
- none: a fix inside rail_yard.gd's island shape; the owner is unchanged
