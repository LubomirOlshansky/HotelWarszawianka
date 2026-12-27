- Automatic graphics now fit each phone better: a strong phone can move up a level by itself after three smooth sessions, and a good phone no longer drops to the plainest look for nothing.
- Galaxy S24 and S26 phones start on High again.
- More cars and people stay on the streets on fast Android phones.

## Backlog
- fixed: Auto took one level too many off when the phone's own level changed between builds (Galaxy S24+ at Low, a steady 30 fps)
- fixed: Auto went from Medium at 40-56 fps to Low, which is capped at 30 fps
- found: Adreno 650-690 phones (Galaxy S21 FE) sit at Low's 30 fps cap with time to spare; Medium there needs a picture check on an old Adreno first
- found: iPhone 12 Pro Max ran High at 44 fps on build 21 with nearly the 16 Pro Max's pixels; look again at build 23's numbers

## Evidence
Build 21 and 20 players' `fps_sample`, average fps: S24 High 55.7 (b20), Medium 56.9 (b21); S24+ High 48.1 (b20), Low 29.9 (b21);
S26+ High 56.2 (b20), Medium 57.0 (b21); Pixel 9 Medium 56.7, then Low on return (b21); S21 FE Low 30.0 (b21).
