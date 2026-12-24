- The long black car at Hotel Warszawa now stands the way its one-way street runs.

## Backlog
- fixed: the guest's long car at Hotel Warszawa pointed its nose against the one-way west side of Plac Powstańców Warszawy; `check_place_scripts.gd` now holds every vehicle a place stands at a kerb to the lane beside it
- fixed: the ten next still-shot reels have their street cards (`tools/reel_streets/`): bus lines by day and by night, weight limits, one-ways and bikes against them, from OpenStreetMap of 24 December
- found: the driving game's long buses go on every main road, with or without a real line (Aleja Jana Pawła II north of Rondo Radosława has only night lines), and never on Nowy Świat, Miodowa or Tamka, which do have lines (`traffic.gd`)
- found: `centrum.json` roads leave out the one-way mark where OpenStreetMap says only `junction=roundabout` (Plac Zbawiciela); the lane graph has it right
