- The big speed's 5 now looks like a 5 (57 km/h read as S7), and the brake's word fits its button in English while the car backs up.

## Backlog

- fixed: The title font's 5 had the S's corners, so speeds with a 5 read as letters.
- fixed: REVERSING was wider than the brake pedal; it is REVERSE now, and check_hud measures the pedal's words.
- fixed: opening-play failed now and then on CI ("Unable to create shader cache directory"): its two runs made the shader cache in one new folder at the same moment. Each run has its own user folder now.
