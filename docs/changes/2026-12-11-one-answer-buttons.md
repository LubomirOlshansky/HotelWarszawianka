- Every offer now answers the same way: BIORĘ / NIE TERAZ (TAKE / NOT NOW), on the call card, the side card and the phone. The KEBAB FM host sometimes reads an ad for Mirek's garage while you can afford something there.

## Backlog
- fixed (one offer model PR 6): offers said ACCEPT/SKIP, JADĘ/NIE DZIŚ, JADĘ!/NIE TERAZ, WCHODZĘ… depending on who asked (F 10 Dec, "reduce all these mechanics to one"); players had no hint on the radio that Mirek's garage exists (F 10 Dec, Mirek's garage beat 4)
- added: activity.gd `OFFER_BUTTONS`; dialogue.gd `garage_ad` + radio_host lines `garage`; garage.gd wires it in `setup`; ADR-0037 one offer slot; check_activity source rule (no own "buttons" on an offer), check_radio garage ad, check_garage wiring
- found: tajny_klient's scripted opening keeps its own words (another thread owns the first minutes)

## Roadmap
- ticked: "One way in: every job offered in one slot, one job at a time, CO TERAZ? phone" (PR 6 of 6)
- fixed (Codex review of PR 6): M/K (pad A/X) answer every kit call and offer card (activity.gd `_press_own`); the rescue offer had 3 buttons (now BIORĘ / NIE TERAZ, NIE TERAZ closes it); the last old labels (in-person quest card, phone WEŹ/POMIŃ, deliveries and Leżak GO!, the count-down) say the one answer; Mirek's ad only on KEBAB FM and never during Pędzik's courier race (the status is a chase); the ad's callable is a garage method; the source rule follows the inheritance chain (drift_event.gd)
