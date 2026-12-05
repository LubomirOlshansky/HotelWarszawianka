- The cars feel more different now: every car still jumps off the line, but from about 60 km/h each one pulls in its own way (Bawarka and the Mjata keep pulling, the Paszat's top end is a rumour, the Kadilak takes its time), engine upgrades are felt on every straight, and nitro still kicks hard but now tops out at ×1.15 of your car's top speed instead of ×1.3, so you can see where you're going.

## Backlog
- changed: car.gd two-zone pull: full pull to the knee (58 % of the car's top, blended ±2.1 m/s), then the car's `high` share (hatch 0.75, Paszat 0.6 ... Bawarka 0.7); launch 0-50 km/h unchanged; hatch still at its top in 3.5 s (was 3.0), every car at 90 % of its top within 90 m
- changed: engine stage adds +10 % top-end pull a level (still +4 % top, +8 % launch; classes and Moc unchanged); Mirek's blurb says so
- changed: nitro top ×1.3 → ×1.15, pull kick ×2.2 kept (F 2026-12-05 on the card)
- added: check_car_balance (quick group): launch, reach, knee floor, stage gain, pinned classes, sight at top and in nitro vs stopping distance; prints the table
- kept: the Zieleniecka drag runs on its own gearing (street_meet.gd sets high_mult 1 and restores it); drag times unchanged
- todo (backlog): Realnie's brakes must follow the balance; found: with Realnie's gentler brakes (11 m/s²) an A car's stopping distance at stage-3 top (~105 m) is longer than the rising chase's widest view (~81 m); arcade brakes are fine; parked for the handling feel pass
- found: rivals use their own AI acceleration, not car.gd; by the car maths the player loses ~0.1-0.24 s per corner exit at engine stage 0 (≤0.09 s at stage 3), so the Trzy mosty final wants a Mac Autopilot / phone look (phone check 20zzbalance1)

## Roadmap
- ticked: "Driving camera and controls rework: car balance (PR 4)"
