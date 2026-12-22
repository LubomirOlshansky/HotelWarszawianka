- In the night meet's race the club's racers have names (Bąbel, Kombi, Żaba, Iskra, Kosa, Szefowa, Darek, Lena), and the race line says who is just ahead of you and who is just behind, with the metres. Pass someone into first place and they honk at you; the crowd at the second meet cheers a win and groans at any other place.

## Backlog

- fixed: the race's gap line reaches the screen as the status hint's toast, and the HUD only redrew that toast when the words changed (hud.gd `_hint_shape` ignores digits), so its metres froze at the first value (the 1-on-1 rival race too). A hint that changes only in its numbers now updates the shown toast's words in place (hud.gd `_retext_status_hint`, check_hud case); in a chase the mission card carries the line, live
- found: check_street_meet's stadium tick cap (2 ms) failed once in three runs with 14.5 ms on an unchanged stadium path (a loaded machine); the cap may flake under load

## Roadmap

- added: "Night meet B23 A4: named rivals, nearest-rival gaps, lead horn and crowd answer (current course; Darek's Kapucyńska tip waits for the route move)"

## Decisions

- One rank snapshot every 0.2 s gives the place and the gaps. The player's metres are read once and the status line reuses that place, so the 4 Hz status tick does no second lane search. A side needs two samples in a row to change, a gap within 2 m counts as a tie and is shown on neither side, a finished or inactive rival is dropped at once, and a number that jumps over 30 m in one sample or comes from the off-graph fallback is not shown. The line goes out at most twice a second.
- The lead horn plays once per race, only when the player passes the rival who was shown ahead to take first. It does not play for a grid that starts first, when the rival ahead leaves, on a restored race, under a siren, when that rival is out of view or more than 60 m away, or with effects muted. The crowd answers once on the way to meet 2, only after a raced finish.
