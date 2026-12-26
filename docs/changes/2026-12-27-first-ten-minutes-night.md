- START on Janusz's race on the map starts the race at once. Before, he waited in a ring a few streets away.
- Beer pong: the big "You lost" and the words on the buttons are no longer cut off after a match.

## Backlog
- fixed: START on a rival's race (PLAY NOW, the first map of missions) sent the player some 400 m of road to a ring; a ride's card and Kebabulo's call came up over the race on the way
- fixed: THE TAPCZAN's result card covered the lower half of the result word, and "BACK TO THE BAR" ran out of its button

## Evidence
- Found by playing a new player's first map (cloud, touches, --nosave): START on Janusz at 105 s, his ring reached at 173 s, and Kebabulo's call took the race's place there. After the fix: START at 65.9 s, countdown over at 68.7 s, the race to Złote Tarasy (777 m), its result, then Kebabulo's call 90 s later.
- Owner: `rivals.gd` (`start_called`, beside `call_out`), called by `play_start.gd`. The RYWALE list's own row keeps the ring.
- Guards: `check_offer_pairs.gd` (START on a race must be racing, not a pin), `check_tapczan.gd` (words inside the result card's buttons, the result word clear of the chips and the card, both languages).
