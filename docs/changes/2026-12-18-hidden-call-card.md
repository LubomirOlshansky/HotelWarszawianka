- Incoming calls start their countdown when the HUD lays out a visible card. A cover pauses the timer and ringtone. If Kebabulo's first-win ring is displaced before it appears, the pending invitation can ring again when the call gate reopens. The wallet records the presentation and clears the pending invitation together.
- The first delivery receipt measures its text at the 330-point ticket width. The payout and the NICE! button keep their rows, and the body scrolls when the available height is too short.

## Backlog

- fixed: build 21 test "nothing after the first delivery": a call could ring behind a hidden card, count as shown and leave no retry, pin or QUESTS entry; guarded by check_call_cards (dismissed optional card at 1266x585, hidden ring past its timeout, retry after displacement)
- fixed: PT-109 the first receipt clipped its last lines at phone aspect; guarded by check_hud (real first receipt, PL+EN, 1266x585 and 1280x720, reduced height scroll)

## Roadmap

- none: build 21 fix

## Decisions

- none: a fix of the call lifecycle, no new owner or pattern
