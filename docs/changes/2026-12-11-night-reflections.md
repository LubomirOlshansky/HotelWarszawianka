- Streetlamp reflections appear as streets load, stay centred in the helicopter view, and shimmer smoothly as rain changes. The river mirror keeps the right reflections at the edges of foreground objects.

## Backlog

- fixed: C2, lamp streaks missing when a sector finished loading with a still camera
- fixed: C3, helicopter views spending the lamp streak budget around the aircraft's position
- fixed: C4, river reflection refinement accepting foreground outside its depth window
- fixed: C5, lamp streak dashes jumping as rain intensity changed
- fixed: C10, lamp streaks drawing and rebuilding below the start of their wetness fade
- found: the dash phase is a global shader uniform (`wet_streak_phase`) that weather.gd sets once per frame while it rains (one RenderingServer call; nothing when dry); a near-flat camera pitch keeps the streaks' ground centre within 600 m of the focus (audit #1512, guard in check_wet_streaks)
- found: phone check 21zzreview1 (Metal/Vulkan compile of the post and wet-streak shaders, pedestrians' script time at Dworzec Główny on the iPhone 11 and A56)
