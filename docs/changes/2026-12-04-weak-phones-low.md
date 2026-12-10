- Budget Android phones (Mali-G52 and G57, older Adreno) now start on Low quality instead of Medium, and an Android GPU the game doesn't know starts on Medium instead of High.

## Backlog
- fixed: Auto put every Mali on Medium (Redmi 13C, realme C55, Galaxy A16 at 7-16 fps) and any unknown Android GPU on High
- fixed: a lower-case Adreno name missed the old-Adreno rule and the lite building shader
- found: Auto can't change the level during play, and its step-down waits for a cold launch (plan: https://claude.ai/artifact/KccsD3cgxQTxHWFoU3DmTb, PR 5 of 8)

## Roadmap
- added: "Per-phone quality: classes, frame target, live Auto rescue, new OBRAZ tab (plan of 2026-12-04)"
