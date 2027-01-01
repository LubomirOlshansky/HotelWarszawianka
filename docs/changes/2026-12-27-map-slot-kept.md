- Fixed missing ground shading, surface details and street lighting in parts of the city after a camera cut or a jump.

## Evidence

`godot --headless --path game --fixed-fps 60 --quit-after 20000 --script res://tools/check_stream_race.gd -- --nosave`

The check fills 23 of 24 map slots, stages `s_-1_2` for upload, then forces `s_0_-3` to finish. Before the fix, `s_-1_2` reached `IN` without a slot. After the fix, both finish with their maps and the check accounts for all 24 slots, including after unload and quit.
