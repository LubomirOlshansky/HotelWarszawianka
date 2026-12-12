# Winter palm reel (reel-only branch, never merge)

Step 1 stills of the winter version of teaser 4 (`--palm-winter`, game/scripts/promo_palm_winter.gd):
frosted palm with lights, festive Warsaw tram (fairy lights, WARSZAWA sign), snowmen with builders,
a car skidding on the ice. Flags: teaser 4 frame, `--season=winter --snow=0.8,0.7 --clock=11:30`,
`--promo-at=-214,250,4 --promo-delay=7 --promo-parts=police,tram-east --scoot-gang=-180,259,9,1`.
Not yet done: kerb bump and the scoot gang dodging the car, final 7 s clip.

Clip: `tools/clip.sh palm-winter 1080x1920 7 --fps=30 --skip=8 -- --sectors=all --palm-winter` + teaser 4 flags,
`--season=winter --snow=0.8,0.7 --clock=11:30 --date=20261212 --promo-delay=5.4 --scoot-gang=-232,214,7,1
--quality=experimental`. The car slides into the island's kerb (game time 11-14 s); the gang brakes and swerves.
