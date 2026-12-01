- Łuber's "recalculating" no longer sends you back behind the car, and its clock now counts the new road.
- Carrying a car with the helicopter, a roof in the way now tells you to climb.
- The office chair race from the developer page waits for you instead of silently refusing.
- The map's NEXT line follows the secret client's current step.

## Backlog
- fixed: PT-66, traffic.gd out-of-bounds errors when the title is tapped while the city builds
- fixed: PT-70, no "climb" hint when a roof holds the loaded helicopter
- fixed: PT-71, --chairs= and --drift= did not hide the title
- fixed: PT-72, the first DEV → CHAIRS press refused silently (now queued up to 20 s, log names the blocker)
- fixed: PT-73, NEXT said "Deliver a kebab" during the Tajny opening; --tajny=race and --meet-at=drag left the skipped leg's toast up
- fixed: PT-76, Łuber reroute was the fallback quirk, turned back behind the car and kept the old ETA; offset pickups now board on a lane
- found: BOKIEM (drift DEV button) still refuses a busy press instead of queueing it like CHAIRS
- found: Łuber autopilot ghost: an offset pickup across a divided road routes to the kerb edge's downstream junction, and the pickup timer counts from the pin, not the legal loop to the boarding lane
