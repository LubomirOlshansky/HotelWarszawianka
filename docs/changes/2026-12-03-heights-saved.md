## Backlog
- fixed: TD-31 kinds D and E (docs/design/heights.md): every height store is saved in the prebuilt index and made at setup, so the phone no longer remakes the sunken floors, the cutting's decks and the deck indexes at launch, and no height read writes anything (the NaN car's cause)
- found: the drawn ground's corner cache (`_corner_cache`) is still written by its reader; safe today because only the sector builder reads it, on one thread at a time (HEIGHT_FALLBACKS)

## Roadmap
- ticked: "TD-31 phase 1 PR 2: every height store saved and frozen, restore_heights gone"
