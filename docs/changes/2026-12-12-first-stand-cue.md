- At the first kebab stand, a fast driver now hears "Puść gaz!": the stand only takes orders from slow cars. Winning Kebabulo's race now also counts as your first success.

## Backlog
- fixed: new players drove past the first stand too fast and never got an order (PostHog: 50 reach the stand, 18 order). first10 now shows a lift-off line inside 45 m above 13 m/s, at most twice per run, and logs guide_beat "stand_slow".
- fixed: E6. A player who wins Kebabulo's race before any delivery kept HELI and the phone hidden. Wallet.first_success (a delivery or a won race) now gates both, and first10 counts a paid race as the first win.

## Roadmap
- adds: "Engagement: first money at the first stand (engagement plan item 1)"

## Decisions
- none: inside existing owners (first10 guide beats, Wallet counters); no global architecture change
