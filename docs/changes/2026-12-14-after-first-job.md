- After your first delivery, the map and phone show the next story chapter. Mirek waits until you have at least 300 zł and something to buy.
- GŁODNO shows where to collect your kebab. Tap ✕ twice to cancel on the way to the stand or the customer.

## Backlog
- fixed: A nearby workshop could replace Kebabulo as the next goal.
- fixed: A phone pickup had a route but no status or way to cancel.
- found: round 2 R05 (a manual chapter started before the first job resumes at spawn), R07 (a police chase still runs the guided order's clocks), R11 (Kebabulo's missed-call retry state is not saved), R21 (unavailable counters still show their rings) for build 22

## Roadmap
- added: Story guidance after the first job and cancellable food pickups

## Decisions
- none: one story recommendation (StoryQuests.next_guidance) feeds map, phone and receipts inside the story owner; the GŁODNO pickup reuses Activity.status and the director's abort with a fallback callable, no new system.
