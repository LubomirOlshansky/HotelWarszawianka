- Less of a stutter when the first kebab order and other cards come up.

## Backlog
- fixed: the game read its whole file of lines (536 KB) again at the first word of each of 14 scripts, in the frame the card came up
- found: an order's address is still looked up in the frame its card comes up (a distance search over the whole street graph, about 7 ms in the cloud)

## Evidence
On the Nothing Phone every view-bench drive had a frame of 75 to 82 ms near frame 3300, with no streaming in it. It is the first
kebab order. In the same drive headless in the cloud, that step of `jobs.gd` takes 29.9 ms before (25.6 and 26.3 in two more
runs) and 13.8 after: `quest_book.gd` parsed `dialogue.json` for the ticket's words.

`lines_file.gd` reads the file once, while the city is built, and every script that shows its words asks there.
A drive and 16 checks ran with the shared lines made read-only: nothing writes into them. Step `architecture` fails when another
script names the file. The phone's own number is not measured.

`hud.gd` asked for two of its words while the scripts load, which would now keep the file's 5 MB from that moment on, so it asks
when it shows them. `check_load_memory` then measures 750 MB and 0.549 KB a line, the same as main.
