- The main story mission is now a bold gold spot on the minimap and the big map, always there, and it follows the chapter's goal while you play it; the other quest badges are smaller.
- After a story chapter ends, the next friend rings within seconds, also when you come out of Smoła's club or finish padel in the air.

## Backlog
- fixed: build 21 playtest (F, 21 Dec): out of Smoła nothing happened (Darek's call held by the friends' call pacing, ~4 min on F's phone); after padel the next card said the chair race can't start and silently cancelled Aga's call
- fixed: the Smoła result card names the next chapter like the other chapters' cards

## Evidence
- Real game, headless, with a scratch (uncommitted) start that marks chapters 1-5 done and leaves Smoła's room at 25 s: `-- --nosave --notitle --stories-log --rave-club`. Before, `call_ok` refused Darek for ~17 s after the club; after, `friend call: meet rings` ~6 s out of the room.
- PostHog, F's session 21 Dec: `chapter_done smola` 18:55:10, `call meet` 18:58:59 (3 relaunches between); `handoff chairs blocked` 18:38:07 after padel, no chairs call (F met Aga in person).
