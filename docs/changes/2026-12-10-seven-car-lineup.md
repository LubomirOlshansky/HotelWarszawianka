- Mirek's garage now sells seven cars, each with its own job: the hatch, Bolonez, Paszat, Mjata, Kadilak, Bawarka and the Mruczelago. If you already bought the TT, the GieR 86 or the Porsza, it stays yours.

## Backlog
- fixed: an owned car's tile ("masz · gratis") overflowed its 58 pt button on a tablet-size screen
- found: the live drag pulled with each car's own fade (Paszat 0.85, Kadilak 0.9) while Tadek's simulator used 0.6; now both use street_meet.gd DRAG_FADE. Before, a clean run of the Paszat (13.28 s) and the Kadilak (14.62 s) could not beat their own Tadek (12.07 s and 12.58 s); now every car's clean run sits within 0.05 s of its simulator and beats its Tadek (check_street_meet, every car)

## Roadmap
- ticked: "Driving feel rethink: speed curves, steering, cars, upgrades, nitro (6 PRs, design 2026-12-10)" (PR 2 of 6: line-up and drag curve)
