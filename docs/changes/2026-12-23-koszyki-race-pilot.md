- A test race seen from behind the car: a lap past Hala Koszyki and round the Nobu Hotel, between barriers, against three rivals (settings, DEV page, KOSZYKI; KOSZYKI FROM ABOVE is the same lap in the usual view). The houses round the hairpin are the real ones on Wilcza and Koszykowa: the optician, the pharmacy, the white tenement with its gate, the old house with the bay windows, the kiosk. On one stretch there is no barrier: the houses are the edge, and bollards, bins and hire scooters fly.

## Backlog
- fixed: in the High test view a tree between the camera and the car goes whole instead of being cut into a ring
- found: tree trunks near the middle of the screen are drawn half see-through in every view, because their material never gets the car's place (map_builder.gd `trunk_mat`)
- found: the Nobu Hotel's upper floors stand out over the pavement but are not solid in the city; in this race they are (street level data `overhangs`)
- found: from above a street's fronts are seen edge-on or not at all, so street level work does nothing for the normal view
- found: in the High view a pole or a lamp post right before the lens is not faded, and in the Wisłostrada tunnel the lens sits above the grass (`_low_deck` asks `map._decks_at`, which has no tunnel lids)
- found: the race from behind the car keeps the zoom, helicopter and phone buttons on the screen; none of them helps in a race
