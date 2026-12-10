- A new driving camera to try: Settings → Obraz → Kamera → **Wznosząca (Rising)**. It sits a little steeper than the classic view in town and rises and widens as you speed up, so you see about three seconds of road ahead even flat out. Klasyczna stays the default.

## Backlog
- fixed: at speed the 30° view showed what was ahead too late (players' main camera complaint, 5 Dec); the rising chase sizes its view by a sight rule (2.8 s of road ahead, at most +60 % of the player's zoom), rising 35° → 50° between 40 and 90 km/h at most 7°/s, settling at 4°/s, a dab of the brake doesn't drop it
- changed: Obraz's camera row is Klasyczna / Wznosząca; 40°, 50° and the north-up top are DEV's (DEV → "Kąt kamery (test)", "Widok kamery"); saves on the old 40° or 50° start on Wznosząca once
- added: DEV → Widok kamery → Top+ (a 72° view that turns with the car, to compare with the north-up top); `--camview=N` for shots and checks
- added: `settings_now` carries `camera` (classic, rising, top, aerial, top_follow); the `setting` event's `angle` values are now 0 Klasyczna, 1 Wznosząca
- found: the cinematic moments (fly-in, opening) and the venue views still use the classic angle, so the rising chase starts from a ~5° step after them; fine at a standstill, worth a look if players notice
- next: the "which camera do you keep?" card (crossover test) and the car balance pass (PR 4)

## Roadmap
- ticked: "Driving camera and controls rework: rising chase camera (PR 3)"
