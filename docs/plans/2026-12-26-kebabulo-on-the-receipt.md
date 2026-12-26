# Kebabulo's job on the first receipt: build plan

26 December 2026. First of the five steps F approved ("okay implement with codex/claude"). The research is the engagement
review's; the numbers are build 23's (29 new players: 22 delivered, 17 took the job, 12 finished the chapter; of the 12 who did
not take it one was there at minute five, none at minute ten). Few players, so a hint and not proof.

**Goal:** more new players take Kebabulo's job right after the first delivery.
**Measure:** `job_done` (first kebab) to `tk_accepted` within 30 s; then `tk_shop`, a second activity within five minutes, and quits
straight after. If more take the job but fewer reach Kemal's, the exit has only moved.

## What the player meets

1. The first receipt: the sum, the stars, the customer's line and "Saved you as Delivers", and right under them "Kebabulo needs a secret
   customer. Borrow his helicopter." / "Kebabulo szuka tajnego klienta. Pożycza swój śmigłowiec.", then PHONE UNLOCKED. The second,
   small sum and "The city is yours." go. Buttons: **TAKE THE JOB** (gold) and **LATER**, not "NICE!".
2. TAKE THE JOB closes the receipt and opens his FLY / DRIVE card at once. No ringing call before it or after it.
3. LATER does what LATER on his call does: the toast "Kebabulo is in your phone", the two things to do close by, his call after 90 s, in
   his first call's words (he has not rung before, so no "Me again").
4. No answer (20 s, as his call; or the car drives off): the receipt goes and he rings about ten seconds later, as today.
5. No "tap the map" hint while his invitation, or the two things after LATER, is open.

## How

- **The money is settled first.** The pay, the first win and the owed call (`tajny_win_call`) are saved in one write before the card is built. The
  buttons only decide about the job, so an app closed on the receipt comes back with the money and the ordinary call.
- **The offer** (`tajny_klient.gd`): `receipt_offer(closing)` gives the line, the buttons and the life, or {} when the call isn't owed or the chapter can't
  start now (a chase); then the receipt is today's. The words name the helicopter only when `lends_heli()` says so (today's
  `_lends`, made public; the map's poster will ask the same function).
- **The answer:** `receipt_answer(index)`. 0 goes through the story's own `_handoff` (story_quests.gd), which opens the offer card without a ring. The offer card's
  presentation already consumes the owed call; it also arms the 90 s re-ring there, which today only the ring does, so a FLY / DRIVE card nobody
  answers still calls back. If the start is refused (a chase began meanwhile) nothing is consumed: a toast says so and he rings later. 1 presents
  the chapter, arms the re-ring, clears the owed call and runs the same refusal as the call's LATER.
- **The receipt** (`jobs.gd`) asks through two Callables that first10.gd wires beside `call_first`, keeps the answer as a snapshot, finishes
  its own run first, then passes the press on. Keys M and K press the two buttons.
- **Hints** (`hints.gd`): the minimap hint waits while his call is owed.
- **Stats:** `guide_beat` `tk_receipt` with shown, take, later, blocked or expired.

## Checks

`check_tajny` (take, later, expiry, refused start, no loan, reload on the receipt, offer card timed out: the call rings exactly as often as it should),
`check_job_play` (the real order's receipt, both keys), `check_hud` (the card fits, PL and EN, large text), `check_first10` (hint). Then the game from the title
with touches, and the break-it list.

## What the critique changed (an Opus critic, same day)

- The job stood last on the card, where a small screen with large text would have scrolled it away. It stands under the customer's line, and the check reads it unscrolled.
- The call after LATER would have said "Me again" from a man who never rang; the map hint would only have moved to just after LATER.
- **The ceiling:** seven of the twelve who didn't take the job never finished the delivery, so this step can win about five of 29. Compare takers per first delivery (17 of 22 on build 23).
- This replaces the pause of 8 December (congratulations and the money, then stop, then his call), on F's yes of 26 December.
- Not done: his face on the receipt, the "Delivers? Kebabulo here." joke on the FLY / DRIVE card.
