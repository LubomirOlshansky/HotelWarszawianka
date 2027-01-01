- Photo Mode stays easy to leave when a delivery starts, and the first delivery choice waits until you return to driving.
- Pause works during driving lessons. The opening offers work with Android Back and the kebab tasting works with a gamepad.
- Replays keep their story partners and medals. Interrupted jobs remember their progress or what they owe you.
- Delivery directions follow the road level you are driving on. Pickup time waits while you pause, and other counters leave your reserved order alone.

## Backlog

- fixed: CROSS-01, Photo Mode releases queued and playing target looks
- fixed: CROSS-02, the first delivery choice waits for the HUD to return
- fixed: SV03, Mirek's remote roof gift leaves the workshop visit and its reward available
- fixed: OP-01, Pause taps reach the button during a driving lesson
- fixed: OP-02, the story-first boar hunt resumes after closing the game and clears its handoff when resolved
- fixed: OP-03, both Tasting 2.0 actions can be selected with keys or a gamepad
- fixed: OP-05, Android Back respects the first delivery choice's grace period and then dismisses it
- fixed: OP-04, MOB-02 and W03, the opening host responds to the shot's actual skip
- fixed: REC01, a player-caused bike hit restarts Kebabulo's clean-drive dare
- fixed: M01, Mati's walk-up replay can upgrade the Smoła medal
- fixed: M02, returning to DESKA for Kuba's replay opens his chapter match
- fixed: M03, stand estimates and delivery progress use the car's road level
- fixed: M04, food orders, bus bookings and boarding grace count unpaused play time
- fixed: M05, a short order reserves its own stand until the reservation ends
- fixed: M06, leaving the boar hunt uses the message for the active stage
- fixed: SV04, a closed Coffee Run refunds the coffees the player paid for, once
- fixed: SV05, a restored DESKA result pays the amount and respect from the original visit

## Evidence

Each requested regression failed before its fix and passed afterward. The delivery checks use the committed lane graph. Live touch play, renderer checks and `check_offer_pairs.gd` need the prebuilt city.
