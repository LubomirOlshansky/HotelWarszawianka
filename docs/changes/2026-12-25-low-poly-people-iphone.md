- On an iPhone 11 or newer the low-poly runners, cyclists, walkers and moped riders now show on High too, not only on Ultra and Max.

## Evidence
iPhone 11, Debug build of main 70cc6c79, `--at=276,-836 --time=day --clock=12:00 --packs-now --bikes=0.12`, two
60 s runs each: 60.0 fps with and without the figures, at High and at Ultra; at High 1 % low 57.1 / 55.6 with
them, 49.0 / 51.6 without; scripts 4.30 / 4.39 against 4.45 / 4.43 ms; 160 draw calls both; 0.79 against 0.58 M
triangles. The screen stops at 60 fps and gives no GPU time, so the GPU cost and the phone's warmth are not
known. Android keeps them on Ultra and Max (Galaxy A56 at High: +1.5 ms of GPU). A real cost found later:
`Tiers.draws_fine_people` is the one place to take them off High.
