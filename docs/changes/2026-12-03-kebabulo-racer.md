- Kebabulo races you straight back to the kebab now: faster, with shortcuts, and no more waiting in queues at the lights.

## Backlog

- fixed: Kebabulo's race back drove Halina's gentle first-race profile with no shortcuts, stood out every queue at a red (18 s before Rondo Czterdziestolatka in Low traffic, 24 s at Rondo Dmowskiego in Busy) and, as Kemal's door is on the south carriageway, drove 280 m past the shop to turn round at Żelazna. Now his own racer profile (ladder.gd KEBABULO_RACER: Seba's pace, every shortcut, his nerve in a queue), and the finish circle reaches both carriageways. Race time on clear roads 96.8 to 58.0 s, Low traffic 125.8 to 81.9 s, Busy 285 to 148 s (game/tools/check_kebabulo_race.gd, verify `kebabulorace`).
- found: other story goals on one carriageway of a dual road may make a racer (or the player) drive past and turn round the same way; tajny_klient.gd `race_finish` could serve them.

## Roadmap

- ticked: "Story: Tajny klient's race back feels like a race (F's playtest 2026-12-03)"
