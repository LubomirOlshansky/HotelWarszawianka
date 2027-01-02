- Ordinary shops have names you can read from behind the car, warm light under the ceiling at night, and no two alike side by side. A few are shut for the night behind shutters.
- Houses cut out of one long block have their own window spacing, storey heights and cornices.

## Backlog
- fixed: a shop's hanging sign hid its own name on the approach, and words could be cut by a pipe or a projecting wall
- fixed: shop lighting drew darkness twice after closing shops, which left streets too dark
- fixed: shops on measured photo fronts (Wilcza 23 and 25) had no boards
- fixed: generic neon could repeat a painted word, cross a venue's name or hang in front of a recessed wall
- fixed: the old Adreno shader painted shop trim on home windows
- fixed: the new signs and shop rooms took every house off the Nothing Phone 1 (Adreno 642L), first as a failed link, then with a clean log; old Adrenos keep plain panes and blank boards
- found: old Adrenos need the shop words another way (a small texture is the next thing to try); only a picture from the phone proves it, the log doesn't
- found: some shops and doors open onto grass where the pavement is missing
- found: at night a few shop panes are one flat amber panel
- found: stepped house fronts and more varied shop rows scored worse in a blind test (7.2 to 5.4 of 12), because the new rows lose shops; not in this change

## Roadmap
- added: "Ordinary street shops: readable signs and varied night windows from behind the car"

## Evidence

- Blind critic, day and night, sides mixed: the 22 pictures of 52 that changed went from 6.1 to 8.5 of 12, better in 22 of 22. Most of the rest show hand-built houses, which this change leaves alone.
- Words are left off a board only where most of an approach sees the word cut.
- Speed: the first version cost the Galaxy A56 about 0.25 to 0.5 ms behind the car. The wall shader carried the shop's kind as one more value through its fullest part; AMD's compiler gave every wall 96 registers instead of 80. The kind now travels inside the wall's height and the registers are back at 80; the walls in ten pictures (day and night) are the same. The phone number is still to be measured.
