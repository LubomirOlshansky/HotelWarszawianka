- Some taxi drivers have a fare, a deadline and no mirrors: one stops dead in your lane, another swings round right in front of you. There is always just enough room to dodge.

## Backlog
- found: a ŁUBER sticker on the kamikaze's liftback needs a change in both of its bodies
- found: while the radio's ticker is up, no driver or passer-by can be heard from behind the car (messages.gd `street_slot_open`), so about every third taxi acts without its line
- found: pushing a car with the gas held gets no word from its driver (chatter.gd counts it as struggling)
- found, older than this change, in the blind picture check: the mesh fence and handrail run into each other south of Plac Konstytucji, a street sign's two plates float apart at the far junction in Powiśle, a brown house there fades to black at night
- fixed: a town car that a street scene borrows now really slows and stops (`Driver.set_pace` in traffic.gd): with the town's manners off `_drive` reads the other pace, so a borrowed taxi flashed its hazards and drove on
- found: the cap on the streak's pay (three minutes) starts again with a new launch of the game
- fixed: no taxi stops beside or up to 60 m before a lane shut by road works, where it would close the street
- fixed: a scene a mission promised that has no room here gives its turn to the next promised one, holds the delivery van for one round only, and a roof load no longer takes its turn
- fixed: no taxi is sent while a crash, a pursuit or road works are on the street
