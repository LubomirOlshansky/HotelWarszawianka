- The office-chair race gets its new look and a new lap. The picture is a sharper pixel art in a three-quarter view: riders on chairs in eight directions, tall windows over the Warsaw skyline and the Palace of Culture, the lift core with its WORK HARD, DRIFT HARDER plate, the gold Goldmen Snacks sign, cheering colleagues in the cubicles, a glass meeting room, a coffee bar and a new race HUD with your place, the lap, your item and a minimap. After the lift lobby the chairs now thread a left-right-left chicane between the cubicles, and the floor comes alive with office life: posters and stand signs every office worker will recognise, a Q4 target board, pizza boxes, rugs, announcements over the PA, named corners (the HR Chicane, the Yoghurt Pass, the Onboarding Hairpin), new shouts from the cubicles and new trash talk from the rivals.

## Backlog
- fixed: the chair race's result card left the office hazards out of "what cost most"
- fixed: the chair race HUD box covered the wall sign; the slip's ✕ sat over the card's corner
- fixed: the player's chair was always drawn last, over riders in front of it (now drawn by foot depth)
- fixed: chair race tags, rival words and crowd bubbles overlapped each other and the wall sign (placed against each other; the HUD in a top band)
- fixed: pixel_kit.gd `sprite` drew a mirrored sprite one width to the right
- fixed: the chair race camera kept the bank sign under the HUD band and the place numeral (tour 19 % of ticks, now about 3 %)
- found: test runs' `--time=` takes a look name (day, dusk, night), not a clock; `--time=22:30` silently gave day (use `--time=night` or `--clock=`)
- found: chair race look, left from the critique: Reply All's travelling envelope and its sent / incoming / hit states, the tow's two-stage cue, fans turning to the apex, the lap-three fog as a dithered mask, the panorama and meeting room from a painted master (chair-race.md 13.10)
- fixed: the chair race tour was one long lap with a single kitchen hairpin and a 32 m straight (Layout A of the track critique: the desk chicane, rev 2)
- fixed: pass 2's zoomed-in look lost the pixel crispness F preferred (back to 20 px a metre, 56 x 68 riders)
- fixed: chair race: the result card's closing line changed while the card was shown
- fixed: STAŻ's clumsy script reached the podium 67 % of races (band 40 to 65); Aga now keeps the rhythm there as in ETAT
- found: chair race tour: the sign sits under the HUD band on about 10 % of ticks on a phone, 14 % on an iPad (pass 2 had 3 %); a lower panel would clear it
- found: chair race: the empty item card's dim box sits over the desk chicane's exit on the window straight
- found: chair race: the phone bench of the look (pass 1 to 3) is still owed

## Roadmap
- added: "Open Space Grand Prix: the look upgrade checked on the phone (PHONE-CHECK 15zzchairsup)"
- added: "Open Space Grand Prix: the desk chicane and corpo life checked on the phone (PHONE-CHECK 15zzchairstrack)"
