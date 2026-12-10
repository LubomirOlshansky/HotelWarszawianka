- New players start on the rising camera, zoomed in close: it climbs and widens as you speed up, so the road ahead still shows at full speed.
- The helicopter flies faster, its camera turns with you when you fly ahead, and it keeps its own wide view however close you zoom the car.
- The engine eases off on a long straight instead of droning at full throttle, and the tyre hiss is gone.

## Backlog
- fixed (B20-12, B20-13): a fresh install starts on Wznosząca at 40 m (was Klasyczna at 65 m); zoom steps 35-80 m (100 and 125 m gone, a save there loads at 80); saves keep their view and zoom.
- fixed (Astra B-03): the sight rule may widen a close zoom up to 104 m (65 m's old widest), so 40 m keeps ~2.7 s of road at 108 km/h instead of 1.7 s; it never draws more than the old default.
- fixed (B20-12): the rise is whole from 30 to 80 km/h (was 40 to 90) and climbs 9°/s (was 7).
- fixed (plan, Astra warning): the helicopter view no longer scales with the car's zoom (a 40 m car zoom would have flown a 71 m view); it starts at 116 m and pinch or − + steps 90/116/150 m while flying (not saved).
- fixed (Astra B-11): the rising chase flies at its own 40° instead of keeping the car's angle from take-off.
- fixed (Astra B-12, B20-14): a thumb resting in the stick's dead zone held the heli camera still for the whole flight; the camera now also comes round behind a turn while the stick points ahead (ADR-0026 History).
- fixed (B20-22): heli top speed 35 → 50 m/s, wider at speed (+30 %) and a longer look-ahead; loaded tow top ~27.5 m/s as before.
- fixed (Astra B-10): the roof-rescue hint said "Land by the person" and lit CAR, which a roof refuses; it now says to hover low and lights ▲ ▼.
- fixed (B20-16): a steady cruise eases the held throttle's load to 0.3 after 1.5 s (~3.5 dB quieter); the gearbox fits each car's top speed so faster cars and the nitro stay off the high loop.
- fixed (B20-15): tyre roll capped at 0.45 of its level and its pitch at 1.0 (was 1.0 and 1.25).
- found: at the new 40-50 m/s a heli flying 6 m low steps up over low edges (Wisełka, the port halls) instead of stopping; check_landmarks flies its fly-in at the old 28 m/s, since it proves the roof grid, not the speed.
- found: F's own save keeps Klasyczna at 65 m; pick Obraz → Kamera → Wznosząca and zoom in to try the new default.
- phone check: 21zzfeel1

## Roadmap
- v1.0 checklist: "Beta feedback build 20 fixes" (step 2, thread 3: camera, heli, driving sound)

## Decisions
- ADR-0026 (History: heli camera follows a turn ahead, 50 m/s)
