- Thin street lamps and young trees tip over when you hit them. Older trees, traffic lights and track masts stop the car. Trees close enough to the carriageway to block a lane give way.

## Backlog

- fixed: the car could drive through mapped trunks, street lamps, traffic signals and overhead-line masts

## Roadmap

- added: "Roadside posts: verify falls, solid stops and frame time on the phone"

## Evidence

The soft-fences setting also controls roadside posts. A fall takes one fence-sized share of speed under the existing cap. The trunk and any crown or shadow pieces turn together around the foot. Lamp halos and wet-road streaks go dark with their supports. Fallen posts come back under the fences' repair rule, at an activity's nearby repair or on reset.

Roadside posts are filed by `map_builder.gd` and owned at runtime by `soft_things.gd`. Solid posts use six wall bodies shared around the player. Merged bollards, signs and landmark dressing retain their existing behaviour.

The merged street-detail inventory has 150 bollards, 141 stop posts and two parking signs. The six pilot D-6 signs are also in merged dressing. Station builds add 176 lamp posts and 102 two-post name boards to merged rail scenery. Authored examples include Pasaż Wiecha's 11 Y masts and the six obelisk lamps at Wiadukt Markiewicza. Decorative Krakowskie Przedmieście chandeliers and the baked light map use shared emission, so their light is outside per-head switching.
