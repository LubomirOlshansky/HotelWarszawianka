- Kebabulo's first night is quicker: fewer words between the kebab, the tasting and the race home. Stopping at Kemal's walks you straight in, the review card itself calls the race, the race names the church and then Kemal's, and falling behind tells you second place still gets the sticker.

## Backlog
- fixed: engagement plan P08 (#5): only 13 of 50 players who reached the first stand got a first win; Kebabulo's chapter 1 asked for a WEJDŹ card at the door and a separate race card after the livestream, and its lines were long
- fixed: the stop at Kemal's door needed a second tap (the WEJDŹ card); the stop now opens the stand once (Kemal's own hello and "(Kolejki nie ma.)" are the greeting)
- fixed: the race call is on the RECENZJA card (one place); TASTED is saved before the grid; a skipped tasting or a restored run still gets Kebabulo's short briefing card
- fixed: the race hint names the church on Plac Trzech Krzyży, then Kemal; at Kemal's without the church it points back; behind the Porsza it says silver still sticks; the result still needs the player's own finish
- found: the words a player reads from I'M IN to PARAGON on the plain run, measured by check_tajny `_reading` (whitespace tokens with a letter or digit, over 70 lines of tajny_klient, kebab_stand and palm_tasting): 400 Polish / 497 English before, 353 / 437 after; the stand (25 lines) and the fan's photo are the next biggest blocks, untouched here
- found: the acceptance-to-receipt time (target at most about 240 s with reading) can only be timed on the phone or in PostHog's tk_* beats (tk_accepted to tk_paragon)

## Roadmap
- added: "First win: Kebabulo's chapter 1 from yes to the receipt in about four minutes with reading (engagement P08)"

## Decisions
- none: a pacing and copy change inside the opening's own owner (tajny_klient.gd, its stand and tasting views, dialogue.json); no new owner, event, saved value or per-frame system
