- Rivals who take shortcuts through yards no longer slip past people on their first cut, still watch for people after you quit a race, and no longer sit reversing forever when your car is parked right behind them.

## Backlog
- fixed: R20-G1 (a rival could commit to a shortcut on the frame the people index switched on, before any pedestrian was published; the index now refreshes every publisher on the flip)
- fixed: R20-G2 (quitting a race while the rival was inside a shortcut switched the people index off; a committed cut now keeps it wanted until the car leaves the cut)
- fixed: R20-G3 (a rival backing out of a blocked shortcut stayed stuck when any car or the player held its rear, not only the player, so it stays S2; after 1.5 s with no reverse progress it re-runs the forward walker sweep and drives on through the cut once clear, counting the cut as taken again)
- fixed: R20 S3 crowds (an ended crowd walk could leave invisible walkers in the people index)

## Decisions
- none: a fix inside one owner (traffic.gd's people index, walker_index.gd); publishers register a publish-now call with it, no new owner, pattern across systems, budget or gate
