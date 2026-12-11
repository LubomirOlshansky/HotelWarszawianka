- Every offer now answers the same way: BIORĘ / NIE TERAZ (TAKE / NOT NOW), on the call card, the side card and the phone. The KEBAB FM host sometimes reads an ad for Mirek's garage while you can afford something there.

## Backlog
- fixed (one offer model PR 6): offers said ACCEPT/SKIP, JADĘ/NIE DZIŚ, JADĘ!/NIE TERAZ, WCHODZĘ… depending on who asked (F 10 Dec, "reduce all these mechanics to one"); players had no hint on the radio that Mirek's garage exists (F 10 Dec, Mirek's garage beat 4)
- added: activity.gd `OFFER_BUTTONS`; dialogue.gd `garage_ad` + radio_host lines `garage`; garage.gd wires it in `setup`; ADR-0037 one offer slot; check_activity source rule (no own "buttons" on an offer), check_radio garage ad, check_garage wiring
- found: tajny_klient's scripted opening keeps its own words (another thread owns the first minutes)

## Roadmap
- ticked: "One way in: every job offered in one slot, one job at a time, CO TERAZ? phone" (PR 6 of 6)
