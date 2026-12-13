- Messages on screen stay out of your way while you drive: chatter never covers the road ahead, your car or the turn sign, and offers move beside a moving car.
- Less to read while driving: radio chatter and discoveries share a small reading allowance, fast driving and turns stay quiet, calls wait until you are through a turn, and moving captions appear in full at once.
- Radio hosts and passengers use short captions while you drive (the full line when you stop), and songs show just the title.
- When you stop, a MISSED chip lets you read the radio lines and messages you drove past, in full.
- Fixed lost messages: the rave password always reaches the screen (also with the sound off), the police trap report survives a station change, and notes and toasts no longer cut each other off.

## Backlog
- fixed: HUD messages critique S2 "navigation loses to speech", S2 "rave password can be lost", S2 "cards cover the car" (moving), S3 toast priority lost, S3 deferred notes overwrite, S3 station change erases police report, S3 race reactions deleted, S3 covered text spends its time, S4 chatter counts before panel accepts
- fixed: separate queues could show old directions or several unrelated messages during a turn
- fixed: touching the radio could give an unrelated caption the priority of a station choice
- fixed: the message director found lines by value (two lines with the same words could retire or charge each other) and took its full per-frame path in reverse; check_messages guards both
- found: on a 667 pt phone a big offer at speed only fits as title + buttons; short moving offers (part 4) should make that rare
- found: 29 radio lines still run long once a long street name (Tokarzewskiego-Karaszewicza) or the three speed traps are filled in; listed in pacing.json lengths.known_over
- found: the opening greeting caption can be dropped by the new-player quiet (its audio still plays)

## Roadmap
- added: "HUD messages: zones, length budget, reading budget per driving state, one queue"
