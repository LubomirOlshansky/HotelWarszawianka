- Behind the scenes: the game now sees which offers you take and which runs you finish, to make better ones

## Backlog
- fixed: offers, starts and saved results can be joined across a chapter restart and a held receipt
- found: rival races have no GO signal and a quit also signals a loss before the result card closes
- found: a rough jar delivery leaves braking and cornering stress in the next order
- found: store privacy answers do not change: still anonymous app-activity analytics with the same random install ID; the privacy page (EN+PL) names offer and result counts and deploys with this merge
- found: `keep.run_origin` is not cleared when a run is dropped (✕): harmless, the entry is keyed by the chapter checkpoint and is overwritten at the next start of that checkpoint or cleared at its settlement; it only labels stats

## Decisions
- none: PlayStats stays the only analytics owner; activities emit one `attempt` signal through the Activities director, and Wallet confirms a paid result only after its write succeeded (inside existing owners)
