- Rivals check the full length of wrong-way shortcuts and can back up past a dead end to find a usable junction. The race stays open for the player to finish. Police detour around recently blocked roads and can use them again once the block is forgotten. Rivals at a map edge or roadworks barrier now hold and re-land out of view instead of teleporting.

## Backlog

- fixed: R0a wrong-way hops now check the player's footprint and level along the full connector
- fixed: CH-07 map-edge and roadworks holds clamp forward travel and retry landings at most once a second. Re-placement requires both ends to be out of view and awards no race progress. Departure and landing pairs stay recorded for the objective so long portal loops trigger a detour. Genuine finishes on open roads keep their normal approach pace.
- fixed: a rival can back past a second dead end, as on Polna. A stall leaves the race open and the result follows the usual finish rules.
- fixed: a U-turn blocked after entry waits, backs out along the curve, then pauses before retrying. Police, job and Łuber test autopilots report blocked ghosts and end the affected attempt.
- fixed: police retargets preserve each chaser's recent blocks, refused hops, and active recovery. Boundary road exclusions share the same expiry. While private distances are being computed in slices, chasers keep moving by the time plan or hold their turn. The cached baseline is restored when the exclusions expire.

## Roadmap

- added: "R0a racer safety guards for long wrong-way hops, map-edge recovery, and chase retarget memory"

## Decisions

- ADR-0039
