- A phone that struggled on Auto now gets its lower quality as soon as you come back to the game, not only after closing it completely.

## Backlog
- fixed: Auto's step down (after 3 minutes under heavy load) waited for a cold launch; a phone resumed from the background kept the old level (Redmi 13C, 12.7 min at 10 fps, still Medium)
- fixed: a struggle at Low did not reset the calm count, so Auto could climb back on calm sessions around it
- fixed: a failed settings save was silent; the quality verdict line now says NOT SAVED
- fixed: the panel's quality choice and the other paths now all apply the level's own frame cap (Low: 30) in one place
- found: the saved quality presets are still written key by key (to the analytics PR, 3 of 8)

## Roadmap
- ticks part of: "Per-phone quality: classes, frame target, live Auto rescue, new OBRAZ tab (plan of 2026-12-04)"
