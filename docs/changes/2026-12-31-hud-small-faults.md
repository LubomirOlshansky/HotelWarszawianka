- The big speed's 5 now looks like a 5 (57 km/h read as S7).

## Backlog

- fixed: The title font's 5 had the S's corners, so speeds with a 5 read as letters.
- fixed: check_hud now measures the brake pedal's words in both languages (REVERSING had been wider than its button; #2295 made it REVERSE).
- fixed: opening-play failed now and then on CI ("Unable to create shader cache directory"): its two runs made the shader cache in one new folder at the same moment. Each run has its own user folder now.
