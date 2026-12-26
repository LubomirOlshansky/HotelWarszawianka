# Why reels came back: 15 threads from first draft to final (26 December 2026)

F asked which kinds of reels we make, what we keep missing, and how to need fewer rounds. Four readers (Sonnet) went through 15 reel threads and the notes of
about ten older reels. Times run from the thread's first message and are read from message times; some versions may be missing. Reels marked open had no final yes on 25 December.

## Kinds and rounds

| Reel | Kind | Versions F saw | First video | Accepted |
| --- | --- | --- | --- | --- |
| Night drive | night, music | about 24 files | first draft video 10 Dec | after 18 days |
| Młotek lights | night, music | about 12 looks | 1.1 h | about 26 h |
| Karowa summer | place | 7 | not noted | next day |
| Karowa winter | place | 5 | 3.3 h | not noted |
| Karowa, 8 weeks | before-after | 8 | not noted | about 24 h, 9 h of it waiting for the Mac |
| Zamek Ujazdowski | place | 6 | not noted | about 24 h |
| Hala Mirowska | place | turned down twice | not noted | open after 36 h |
| Footbridge | place | 2, the first turned down | not noted | open |
| Zamkowy, Zbawiciela, POLIN, Legia | place | 1 to 5 | not noted | open |
| Rajd Barbórka | event | 5 drafts, final, 2 sound fixes | 0.7 h | about 9 h |
| Techno rave | event | 4 drafts, final turned down | 1.1 h | open |
| New Year | event | 7 | 0.6 h | open after 31 h |
| Helicopter, Save the TESŁO | gameplay | 8 drafts, final | not noted | 39.5 h, about 22 h of it waiting for the Mac |

Where it was noted, the first video came within about three hours (not the night drive). The time goes into versions 2 to 8 and into waiting.

## What F corrected, most frequent first

| Fault | Seen in | Caught now by |
| --- | --- | --- |
| Something vanishes, pops up or drives through something | night drive, helicopter, Młotek, Karowa, rally | `tools/reel_check.py`, `reel-check` 1 and 2 |
| First second weak, silent or not clearly Warsaw; the best shot late | night drive, Młotek, New Year, rally, before-after, helicopter | the page in `shoot-video`, the tool, `reel-check` 3 |
| Too long, too slow, or torn cuts | Karowa (24 to 8 s), New Year (18 to 10 s), rally (15 to 12 s) | length per kind, the tool; cuts by eye |
| Blocky or wrong close up | night drive's cars, New Year's car, rally car, trams, people, boars | photo beside the still before filming |
| A story nobody understands or that doesn't happen there | Hala, New Year's carp, footbridge, Legia, rave | `ideas.md`, the viewer who doesn't know |
| Old build, unmerged part, stand-in | night drive, Karowa, before-after | `still_place.py film`, `reel-check` 2 |
| Something F liked was changed, or something nobody asked for added | helicopter, rave, night drive, rally | the "F liked" list, `reel-check` 4 |
| Vehicles or people where they may not be | Karowa, night drive, Zbawiciela | `tools/reel_traffic.py` |
| Words: place, size, too fast, misread letters | Karowa, night drive, rally | house way in `shoot-video` |
| Sound: none, engines, the shout lost, one track only | Karowa, rally, Młotek, New Year | house way in `shoot-video`, the tool |
| Half-size or soft picture | night drive, before-after | the tool |

## Where the hours went besides

- The Mac busy or asleep: 9, 10 and about 22 hours on three reels.
- Places whose models were not merged yet: 11 and 17 hours.
- Films made again: all of the night drive once because of half size, the rave once because it was filmed before F's yes to the draft.

## Causes

- **Nobody looked at the finished file with F's eyes.** The checks were about takes (frozen, wrong size) and layouts, not about the video that was sent.
- **The maker knows the story**, so an unclear one looks clear.
- **F's notes were kept in the thread, not as a list**, so a later version lost what an earlier one had right.
- **The vanishing van was our own rig**, not the game: it cleared cars from the lane ahead in every picture (read in the code of the night rig, which is not on main).

## What the tool finds, tried on finished files

| File | Result |
| --- | --- |
| Night drive, FINAL-d (F asked about the van at 0:21) | van found at 21.73 s; three other rows, lamps and reflections |
| Zamek Ujazdowski, final | nothing |
| Młotek, final | two rows, both lights that switch on as planned |
| New Year 5 and 7, helicopter | a full list of fireworks and captions: use the cut without words, judge fireworks by eye |
| Detail in the finest pixels | full size 7 to 38 %, the same takes blown up from half size 0.8 to 1.9 %; the New Year files are near 2 % |

The viewer who doesn't know the story, tried once (agent `critic`, half a minute, on New Year version 3): called the carp on the car a "random fish" a week late
and named the seconds that repeat. F had sent that version back for the carp, and the next ones for length. The viewer liked the opening that F didn't.

Not found by the tool: slow fades, small things in fast shots, cars that drive through each other. Whether reels now take fewer rounds shows only in the next ones:
count the versions F sees until the yes; most finished reels above took five or more.

## Outside sources

- Instagram's head named watch time, likes and sends as the main signals in January 2025, sends most for people who don't follow yet
  ([Social Pilot's summary](https://www.socialpilot.co/blog/instagram-reels-algorithm), a second-hand source).
- For game clips: the hook in the first half second, understood within about five seconds, the best picture first in a before-after, a series with a number
  ([presskit.gg field guide](https://presskit.gg/field-guides/tiktok-indie-game-marketing), advice, not a measurement).
