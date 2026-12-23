- Fabryka Norblina looks like itself now: copper walls under the glass offices, roof gardens, the white lane houses, the machine hall with its lantern, the glass rolling hall, the food hall and a big blue mural on the corner.
- The trams on Prosta run through grass.

## Backlog
- fixed: Norblin's copper walls were flat and glowed one orange at night, its old halls all had one roof, the rolling hall was too low
- fixed: the office blocks had two courts that are roof gardens in reality
- found: the map data still carves those two courts and plants four planes in them (tools/planted_trees.py COURTS, PLACES norblin), hidden inside the blocks now
- fixed: Norblin's old houses stop the car where they are drawn (they were solid by the map's outlines, so the new food hall let it through)
