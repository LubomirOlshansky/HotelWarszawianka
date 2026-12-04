- The office-chair race on floor 45 now looks like an office: navy carpet, rows of desks, the lift core with the parody bank's logo, a kitchen with an espresso machine, glass meeting rooms and Wola far below the windows; riders sit on their chairs and kick, coworkers jump up and cheer as you pass, rivals and the office talk back in short lines, and the result card says how far you were from the next chair and what cost you most. Still on the DEV page.

## Backlog
- fixed: the office-chair race's look was a grey box (chair-race.md 13.2 B, E, F, G); the floor, the riders, the crowd, the item and hazard sprites, the words (dialogue.json `chair_*`), the sounds and the result card are in, and the race's rules did not move (critique-2 item 11: the held race digests unchanged)
- fixed: the office-chair race's card showed the gap from the other chair's speed at the moment you crossed (a spinning rival read 1.5 s for 0.4); the race now runs on until the next chair is in and the card shows the real gap (critique-2 item 14), and the cost line is in measured seconds
- fixed: the office-chair race's AGAIN could start the next race under a thumb still tapping KICK at the finish; it now arms only after every finger has lifted (critique-2 item 13)
- found: the office-chair race's crowd and coworker sprites are drawn in code at about 10 x 16 px; on the phone they may want a PixelLab pass (PHONE-CHECK 15zzchairs2c)
- found: the office-chair race's window wall faces north by default (Wola's roofs below); which way floor 45 of the real tower looks over the track is not measured


## Roadmap
- ticked: "Open Space Grand Prix: 2c the floor-45 look"; 3a the staff door, the look upgrade and 3b after hours stay open
