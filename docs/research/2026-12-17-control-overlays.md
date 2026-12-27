# Research: teaching GAS, BRAKE and reverse on the first drive (2026-12-17)

## Question
- Player problem: F's first drive showed only barely visible highlights; players don't learn GAS, BRAKE, or that holding BRAKE also reverses.
- Today: `hud.coach/coach_off/gas_target` (hud.gd) with first10.gd cues; tips.json `hints`.
- Limits: phone landscape, thumbs on the pedals, dark "Night ticket" kit, one hint at a time, text <= 5 words (F 14 Dec).
- Must decide: how the overlay dims/points, when it goes away, how reverse is taught.

## What others do
Per-game overlay detail for Asphalt, Real Racing, CSR2, NFS No Limits, Chinatown Wars, Crazy Taxi was NOT found in text (only tips pages and bug threads). Do not claim any of them as proof.
- George Fan (PvZ), GDC 2012: blend teaching into play, few words, show once, adaptive messages only for players who seem stuck. [Game Developer, 2012-03-09](https://gamedeveloper.com/design/gdc-2012-10-tutorial-tips-from-i-plants-vs-zombies-i-creator-george-fan)
- NN/g mobile instructional overlays: players dismiss and don't read them; one tip per action; short text plus a visual; a polished overlay is mistaken for the live UI (they tap it). [NN/g, 2014](https://www.nngroup.com/articles/mobile-instructional-overlay/)
- Smashing 2014: upfront tours and transparency overlays were skipped; contextual tips and learning by doing worked.
- Roblox onboarding guide: spotlight = dim + outline + arrow; persistent hints stay until the step is done; a timed hint appears only after the player had time to try (their example: 11 s). [Roblox docs](https://create.roblox.com/docs/production/game-design/onboarding-techniques)
- Crazy Taxi mobile merges gas/brake and forward/reverse in one control and reviewers like it (148Apps): the closest precedent to "hold BRAKE to reverse". Mario Kart Tour teaches controls on a guided circuit; its complaints are about accounts and screens, not controls (Game Developer 2019).

## What fits us
1. **Act-to-dismiss spotlight.** Light dim (about 50 %) with a hole over the real pedal, a dashed neon ring (dashed so it does not look like a live pedal), a finger glyph, one Night ticket card (kicker STEROWANIE 1/3, 1-3 word title, <= 5 word line). Stays until the player does the thing (pass-through touches) or taps anywhere else (that moves to the next step; F 17 Dec); never times out. Cost 3-4 agent days (new `hud` drawing, kit tokens, pass-through, check_hud rows).
2. **Three steps, one at a time:** GAS; BRAKE (after the car moves); reverse (BRAKE held at a standstill: the pedal shows a fill ring and its label flips to COFA, a dotted arrow behind the car). Reverse is shown once, and also adaptively if the player stalls (existing `reverse` hint, car.gd `stalled`).
3. **Input-aware:** key caps / pad glyphs swap in by last-used input (existing `input_id`).
4. **Re-entry:** HOW TO PLAY in Pause stays; SKIP TIPS stays on the overlay.

Not doing: a blocking scrim over the pedals, a tour of everything, a timed auto-dismiss that hides the card before it is read.

## Recommendation
Option 1+2+3. Mock-ups: /mnt/project-files/first-drive-overlays/sheet.jpg. Pictograms (finger, key caps, pedal-fill) are drawn in code first; Codex image generation only if F wants painted glyphs.
