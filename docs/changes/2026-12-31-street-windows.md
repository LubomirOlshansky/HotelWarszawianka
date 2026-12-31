- Ordinary houses look lived in from behind the car: windows set into the wall with frames and bars, stairwell doors with a light over them, and painted shopfronts with a door, goods in the window and a lit board.
- At night a lit window close by keeps its bars and curtains instead of turning into a flat yellow patch.
- Houses that had only bare ledges on their street side show their windows again.
- A thousand new benches on pavements that stood empty.

## Backlog
- fixed: walls with no house type (parts of houses, yard houses) drew flat dark rectangles for windows; they take a house type's drawing now. Their share of lit rooms at night is the house type's own; before, any untyped wall over 35 m was lit like an office
- fixed: 110 of 650 photo fronts stood behind the measured wall of their own house, so only their ledges showed (`photo_fronts_party.py --check` holds it)
- fixed: pillars, steps and yard sheds had lit shop windows
- found: two photo fronts (Solec 22, Bracka 16) have a wing over 1.5 m in front of them and stay hidden
- found: `game/data/street_bollards.json` holds places for bollards; nothing draws them yet
