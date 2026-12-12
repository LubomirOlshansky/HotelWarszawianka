# ADR-0037: One offer slot: every call, offer and challenge waits its turn in one place and says BIORĘ / NIE TERAZ

- Status: accepted
- Date: 2026-12-11
- PRs: #1491 and the five that follow it on branch claude/project-thread-fd9g9v (rescue call, street offers, focus, CO TERAZ?, this one)
- Area: gameplay
- Owner: game/scripts/offer_slot.gd (`Kind`, `kind_of`, `before`, the inbox), activities.gd (the director: `may_start`, `my_turn`, `outranked`, `inbox`, `take_from_inbox`, `targeted`), activity.gd (`offer_kind`, `set_aside`, `OFFER_BUTTONS`)
- Guards: check_activity (slot order, set-aside, my_turn hold, inbox story, badge signal, the one answer's buttons source rule), check_rescue_play, check_trend_job (DESKA waits, fares outranked), check_map_markers (focus), check_phone_hub (CO TERAZ?)

## Context
F's playtest (10 Dec): after landing the helicopter a WEZWANIE pill sat on screen with no explanation,
while a side card and a challenge flash were also up. The game had 16 ways to offer something and 7 places
on the HUD that showed them (call card, side card ACCEPT/SKIP, challenge strip, context pill, phone apps,
stand rings, what-next star), each with its own words. F: "reduce all these mechanics to one".

## Decision
- Every activity is a job. One offer is up at a time, in the call card's place; an unanswered one goes to the
  phone's inbox (5 real minutes) and the phone button shows a count. Order when several wait:
  story > friend > rescue > request (app, roadside, fares) > rival (`OfferSlot.before`).
- Nothing is offered during a run; offers that came from the road ask `outranked` and wait.
- During a run the minimap shows only that run's target (focus); the arrow follows only the running job.
- Every offer card's buttons are `Activity.OFFER_BUTTONS` = BIORĘ / NIE TERAZ (M/K, pad A/X). A script
  gives no "buttons" of its own on an offer (check_activity's source rule; tajny_klient's scripted
  opening is the one exception).
- The phone button is CO TERAZ?: one suggestion (the next chapter, else an affordable upgrade at Mirek's),
  the missed call to call back, then the apps.

## Consequences
- A new source of offers plugs into the director and `offer_slot.gd` (extending.md "When the game offers
  the next thing"), never a list, clock or button words of its own.
- Rivals still flash their challenge strip, but only when no call of a higher kind waits.

## Revisit when
Build 21's phone playtest: if players still miss offers (inbox count unread), or ask for the old ACCEPT/SKIP.

## History
- 2026-12-11: written (one offer model PR 6, F said yes to all six PRs on 10 Dec).
