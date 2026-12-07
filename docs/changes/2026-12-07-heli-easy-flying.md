- The helicopter is easier to fly: it lifts itself over towers in its way instead of stopping dead against them, brakes and turns much more firmly, and the camera stays still while you steer so the helicopter goes where your thumb points.

## Backlog
- fixed: a roof taller than the helicopter's height stopped it dead until the player found the climb pad (PT-70's cause, for every flight, not only the tow); it now reads the roofs up to 4.5 s ahead and climbs (up to 26 m/s, slowing if it must) and comes back to its own height after
- fixed: the helicopter braked as slowly as it sped up (26 m and 3.3 s to stop from full speed, so every pad was overshot); now 11 m and 1.6 s, 16 m with a car on the sling
- fixed: the helicopter camera turned under a held stick (main.gd passed `waits=false` although its comment said it waited), so the held way drifted away from the thumb and each small correction re-read the turned screen: the helicopter chased its own camera round in a spiral
- found: LAND over a roof or water is refused with a toast; a landing assist that flies to the nearest open ground needs a bounded, failing spot search first (parked: docs/questions/2026-12-07-heli-landing-assist.md)
- found: a second finger that misses the ▲ ▼ pads can turn into a pinch and drop the stick (Astra critique); worth a phone look
- found: check_landmarks' heli flight passed Domy Szarytek and the port halls only because the old soft brakes slid it 26 m into a wall past an open yard; it now aims at their buildings (the halls at 2.5 m, under their 3.4 m roofs) and flies with the lift off (`auto_lift`), since it proves the roof grid is solid

## Roadmap
- adds: "Helicopter: landing assist to the nearest open ground"

## Decisions
- ADR-0026
