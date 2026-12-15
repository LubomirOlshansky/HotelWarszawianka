# Chapter skip and replay

The seven main chapters advance in order on an earned finish or a confirmed skip. A skip gives no money, respect, job credit, medal, inscription or sticker. Clearing Tajny klient opens HELI and LISTA. The dawn dedication still requires seven earned finishes.

In Wiślana Szprotka, each elimination counts as one attempt, including rounds started with AGAIN. The third elimination offers RETRY, QUIT and SKIP. Three minutes of controllable race time without passing a checkpoint also makes skip available in PHONE → STORY. The beta fallback for any current chapter is DEV → Test device (stats), then PHONE → STORY → Having trouble? The confirmation requires an explicit choice. An unrelated decision or activity can hold it.

PHONE → STORY → Chapters lists the current and locked chapters, earned medals and skipped chapters. Choose a cleared chapter to replay it. A first genuine finish replaces a skip and earns the normal chapter credit. Replays preserve the current friend, the existing SMS and the voluntary route. A skipped successor handoff offers a neutral introduction. An unseen successor remains pending if the handoff cannot appear.

## Save data

Wallet v4 records skips in `intro.qskip_<id>` and persists Szprotka’s failure count, skip eligibility and elapsed stall time. A successful skip writes clearance, matching checkpoint removal and successor priority together. A failed write restores the previous facts and leaves the run recoverable. The v4 migration freezes legacy job-derived credit and keeps existing medals, flight access, payouts and valid run marks.

Tajny’s consumed advance and bribe survive checkpoint retirement. A skipped unopened order can still receive its advance when accepted for replay. Tajny replay starts from a new order after relaunch. Its previous purchases and payouts remain in the wallet. Chapters 2–7 retain the Activity kit’s restart behavior and replay marker. The phone lists each cleared chapter even when its activity is temporarily unavailable.

## Coverage and follow-up

The regression cases cover clearance versus awards, failed writes, reload, consecutive skips, replay settlement, the phone confirmation and chapters list, three Szprotka eliminations, and the analytics allowlist. The Build 21 cut leaves other chapters’ automatic failure and stall hooks, automatic unavailable-start counting, and unrelated opening, route and collection changes for later work.

## Left for Claude

- Run the headless Godot regression checks in a workspace with the project’s Godot executable.
- Capture Polish and English STORY, confirmation, skipped finale, replay and HELI/LISTA screens in both control modes.
- Play repeated Szprotka eliminations, consecutive skips, paid Tajny replay and app-background recovery on device.
- Verify the planned left-turn lane and customer stop on the rendered city. Run `bake_city` if road data changes.
