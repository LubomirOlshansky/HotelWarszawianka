- The opening flight over Warsaw runs smoother: the street traffic no longer recalculates itself while the camera flies.

## Backlog
- fixed: the opening flyover's 1 % lows (iPhone 11 ~46 fps / 1 % 21 vs 60 driving): traffic recounted its spawn band (every lane cell of a 400-520 m view, ~6 ms on a cloud CPU) 25-48 times in 5 s as the camera moved, with spawn bursts after each
- found: during the flight the main pass still draws ~2x the calls and ~2.5x the triangles of driving (wide view); a lower first camera key is for F to judge from frames

## Decisions
- none: a per-frame cost fix inside traffic.gd's own spawn band (its owner), no new pattern or default
