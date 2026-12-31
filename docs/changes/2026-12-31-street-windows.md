- Ordinary houses look lived in from behind the car: windows set into the wall with frames and bars, stairwell doors with a light over them, and painted shopfronts with a door, goods in the window and a lit board.
- At night a lit window close by keeps its bars and curtains instead of turning into a flat yellow patch.
- Houses that had only bare ledges on their street side show their windows again.
- Houses stand on the pavement: on every slope the ground floors, doors and shop windows had been sunk into it, up to two metres on Hoża.
- Side streets are lined with parked cars, on the pavement by the kerb.
- New benches on pavements that stood empty.

## Backlog
- fixed: walls with no house type (parts of houses, yard houses) drew flat dark rectangles for windows; they take a house type's drawing now. Their share of lit rooms at night is the house type's own; before, any untyped wall over 35 m was lit like an office
- fixed: 110 of 650 photo fronts stood behind the measured wall of their own house, so only their ledges showed (`photo_fronts_party.py --check` holds it)
- fixed: pillars, steps and yard sheds had lit shop windows
- fixed: the shader drew every plain house's ground floor from the foot of its wall, which the bake sinks 0.7 m into the ground, and street blocks and photo fronts stood on the lowest corner of their outline; all three now count from the pavement in front (`_stand_lod2`, `_stand_lift`; verify step `floorlevel` measures it in metres of wall)
- fixed: behind the car the mapped walks lay on the grey pavement as pale stripes; one grey there now, unchanged from above
- fixed: parked cars stood on 14 % of side-street length; `tools/bake_street_seats.py` adds rows where a pavement leaves 1.4 m to walk
- found: two photo fronts (Solec 22, Bracka 16) have a wing over 1.5 m in front of them and stay hidden
- found: `game/data/street_bollards.json` holds places for bollards; nothing draws them yet
