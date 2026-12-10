- KEBAB FM's host now tells you what is on in the city: today's coffee rave and where, a running club out on the streets, a match evening at Łazienkowska, the morning and evening rush, Fat Thursday and 11 listopada.

## Backlog
- added: Wawa-life, the living city plan (docs/design/wawa-life.md, F 2026-12-05, plan v2 after Fable and Astra critique): no director, every happening keeps its own hours on the game clock; order radio "what's on", gatherings and queues, "what's new" after an update, moment gaps into pacing.json, rush hour (after T2), closures and the Nowy Świat promenade, road works, small moments, a far-crowd bench.
- added: step 1, city_now.gd asks packs.gd, fans.gd, rave.gd, crowds.gd, city_life.gd and event_day.gd what is on; dialogue.gd's host names one fact with a chance of 0.45 per KEBAB FM or MORDOR FM line, never one of the last four; 14 lines in `radio_city`, café streets in `radio_city_where`; check `check_city_now` (verify step `citynow`). main.gd wiring rides on three existing lines (no new lines).
- found: map marks for what the radio names (step 1b in the design page) wait; the full map has no "on now" layer yet.

## Roadmap
- added: "Wawa-life: the city tells what is on, gathers and closes streets (docs/design/wawa-life.md steps 2 to 8)"

## Decisions
- ADR-0021
