- Warsaw's drivers can honk when the car directly ahead blocks their lane. They wait quietly at red lights and behind buses that are boarding.

## Roadmap

- added: "Living street S5a2: horns for direct traffic obstructions"

## Evidence

`traffic_manners.gd` makes one horn decision per stopped obstruction and applies the driver's
temperament cooldown. `sfx.gd` admits road horns and records requests, admissions and positional
playback by cause. Ordinary NPC-to-NPC horns use a 38 m, same-level listen range, a four-second
minimum gap and two admissions per rolling 20 seconds. The existing 2.5-second guard also
covers player-obstruction, green-light, bump and emergency horns. Wedding and scripted crazy
drivers keep their own cadence. The green-light joke spends the same episode's horn request
as a general reaction to the player. Player-block and bump signals still reach the dogs.

The existing gap lookup identifies a binding parked or independently stalled leader and a
standing player. A swept cut-in candidate belongs to S5b and a town wrong-way candidate to S5d.
The existing crazy-driver cut-in horn retains its scripted cause. Ordinary NPC-to-NPC horns
use the existing horn assets and positional voices. This adds zero draw calls.

An interleaved Godot 4.7.2 headless fixture timed eight directly obstructed drivers for 12,000
frames per version. The obstruction decisions took 16.370 µs mean and 23 µs p95 with S5a1,
and 15.891 µs mean and 22 µs p95 with S5a2. The fixture isolates the changed traffic logic.
The rendered city and phone mix still need checking.

The headless runtime census completed a matched 120-moving-second Marszałkowska run at seed 17.
Both versions recorded zero horn requests in view, zero lane changes and identical speed
percentiles in both minutes. S5a2 recorded zero NPC-to-NPC admissions. This sample preceded
the final parked-police exclusion. The fixture covers that exclusion, but the route sample
cannot establish the audible horn rate or the NPC-to-NPC share.

Racebench, raceplanner and rivals matched S5a1 on gameplay output after excluding wall-clock
profiling. The traffic, sound, city-life, road-life, police and flag checks passed.

Effective rate at the player: when the player blocks a car, the manners layer decides once per episode (a Normal driver about 0.65 of episodes reach the horn wait), then `sfx.horn` keeps its old 0.7 roll, so a Normal driver honks at the player in about 0.65 × 0.7 ≈ 0.46 of blocks. `claim_green_horn` spends the green-light request before admission, so a horn refused by the cooldown also loses that green-light line (accepted; the next green tries again).
