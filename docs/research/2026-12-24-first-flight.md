# A guided first flight on loan

24 December 2026. For the plan [first flight](../plans/2026-12-24-first-flight.md). Searches by a Sonnet subagent (19), applied by Opus 5.6.

## 1. Question

- **Player problem:** new players stop before the helicopter. On build 21, 18 of 28 were gone by minute five, five of them on the 1.9 km drive to Kemal.
- **Today:** the helicopter opens when chapter 1 is cleared (`first10.gd` `heli_available`). Owners: `tajny_klient.gd` for the chapter, `heli.gd` for the flying.
- **Limits:** a small car seen from above, one thumb, a phone, short sessions, a flight of 950 m.
- **Decide:** how much the game helps, what it teaches, how the helicopter is taken back, what happens to a player who flies off or does nothing.

## 2. What others do, and what we know of the result

- **Help that is not seen.** Iron Man VR pushes the player round buildings with invisible "bumpers" and lowers thrust in tight places ([developer blog, 2019](https://blog.playstation.com/2019/07/18/how-marvels-iron-man-vr-nails-flying/)). Marvel's Spider-Man wanted the player to feel like the hero in the very first swing: it attaches by itself, buildings nudge you to the middle of the street, a fall costs nothing ([The Ringer, 2018, director quoted](https://www.theringer.com/2018/09/24/video-games/marvels-spider-man-swing-success)).
- **Teach by doing, few words.** George Fan (Plants vs. Zombies): at most eight words on screen, spread the teaching out, hint only to those who go wrong ([talk write-up, 2012](https://gamedeveloper.com/design/gdc-2012-10-tutorial-tips-from-i-plants-vs-zombies-i-creator-george-fan)). A test on 45,000 players: tutorials helped in a complex game and did nothing measurable in two simple ones ([CHI 2012, abstract](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/)).
- **Openings made of short beats.** Forza Horizon 5 planned its opening as moments of 15 to 20 seconds ([developer quotes](https://www.theloadout.com/forza-horizon-5/opening-drive)).
- **Power shown, then taken.** Players in one forum thread mostly dislike it when it feels arbitrary ([Giant Bomb, small sample](https://www.giantbomb.com/forums/general-discussion-30/these-lose-all-of-your-abilities-missions-need-to--255842/)). Metroid Dread's director calls it a must, but there it is a habit of the series ([2024, translated](https://www.nintendolife.com/news/2024/06/metroid-dread-director-on-samus-losing-her-abilities-yes-it-has-to-be-like-that)).
- **What people hate about flying lessons.** San Andreas' flight school: failure and restarts ([Vice, opinion](https://www.vice.com/en/article/learning-to-fly-a-tribute-to-the-most-hated-mission-in-grand-theft-auto-san-andreas-443/)). GTA V's helicopters: too many inputs at once ([Steam forum](https://steamcommunity.com/app/271590/discussions/0/611704730318246077)).

**Not found:** any game that lends a vehicle in minute one with numbers on who stayed; numbers on players who sit idle; numbers on a "drive instead" button. So the build has to measure this itself.

## 3. What fits us

| Option | Player feels | Cost | Risk |
| --- | --- | ---: | --- |
| A. A ride: the game flies, the player watches | a film | 1.5 days | the first toy is not a toy |
| B. **Guided:** it flies by itself, the thumb steers inside a wide corridor, the game holds height and lands | "I'm flying" in the first second, cannot fail | 2.5 days | the corridor may feel like a wall |
| C. Free flight with an arrow | full freedom | 1 day | two height buttons, landing and getting lost in minute one: what players hate elsewhere |

## 4. Recommendation

**B.** It teaches one thing, steering with the thumb. Height waits for the earned helicopter. It is called a loan from the first word, and the landing says when it comes back. We would not copy a flight school, a fail state, a long tutorial card or a hard wall.
