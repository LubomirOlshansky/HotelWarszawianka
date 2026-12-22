- Walkers who jump out of your way now really leap: arms up, legs split, they land on their seat, look round and spring back up (some just hop, some take two quick bounds). Mopeds and motorbikes now ride in the city's traffic: a 50 cc scooter, a delivery moped with a food box, a sport bike and a chopper, each with its own speed and pull. Hit one and the rider flies off spread-eagled, tucks round onto his back, slides, sits up holding his helmet and jumps up shaking his fist; your car only feels a light bump. No reward for it.

## Backlog
- fixed: the thrown rider's flight is planned (Astra 6.3 plan section 4): he lands on his back, not helmet first after 1.5 turns, and is up in about 2 s instead of 4 (four new poses from one table that also gives his ground contact)
- fixed: the four bikes read apart at the driving zoom (Astra plan 5.2): the skuter's broad shield with cream cheeks and mirrors, the delivery moped's big teal box with a cream band, the sport bike's wide nose and high tail, the chopper's long bars and twin pipes; the riderless crash bike drops its 14 empty rider slots
- fixed: a diving walker no longer swings his legs in the air (gait off for the dive, trousers kept); a bumped Kukuryźnik/Pędzik tips away from the car, not towards it (Astra F03/F06)
- fixed: walkers' dives no longer pivot on their feet and lie flat ("they just lie down", F 20 Dec): Models.walker_family (walk, walk, leap, catch from one PERSON table; no shader change: dive alpha 4 + shape + folded trousers), pedestrians.gd dive_sample/dive_place/dive_kind
- found: Kukuryźnik/Pędzik bump reactions (moving recovery, duo stays up, Pędzik dismount), the rider running back to his bike, the lying bike blocking its lane: phase B of the reactions plan
- found: bikes' riding style (lane filtering, wheelies, the delivery rider's hurry) not built yet

## Roadmap
- added: "Mopeds and motorbikes in traffic you can knock over (rider fly-off, light car answer)"

## Decisions
- none: bikes are a new kind in the existing traffic pool and the crash pool follows city life's pattern (one MultiMesh per kind, asleep when empty); no owner, pattern, tier or gate changes. Test flag `--bike-throws` added for the audit's busy-pool probe and bench.
