- Behind the car, pale pavements and squares no longer glare almost white by day, and at night they are stone again instead of lavender, with calmer lawns.

## Backlog
- fixed: near-white pavements by day, lavender pavements and bright lawns at night behind the car (F, 2027-01-01)

## Evidence

One rule in `ground.gdshader` and its old Adreno copy. By day, stone brighter than a knee keeps less than half of what it has above it, and half of its tint; this part holds at every hour. At night stone and grass give up part of the blue sky light; warm lamps still light the stone's own colour. Yellow tactile pads, asphalt and cycle paths keep their look, and under snow the stone keeps its blue. The view from above is the same picture, pixel for pixel, with the rule on and off (two places, day).

Switch: `--gfx=street_tone=0`. No texture read, no branch, no new draw. `check_shader_ids.gd` guards that both copies carry the same rule, that it is off in the view from above, and that it neither branches nor reads a texture. Blocks' shader is left alone.

Only a phone can show that the older Adreno still links the longer shader (Nothing Phone, Low to Best).
