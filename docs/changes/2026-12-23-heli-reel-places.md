- The riverbank by Karowa has its real steps, dancing fountain, city beach, wooden pavilion and gardens with sails.
- Elektrownia Powiśle shows its glass front and lit food hall on Leszczyńska, and the two houses across the street are modelled from the real ones.

## Backlog
- fixed: coloured playground tiles and a stone basin stood on the riverbank where the fountain and the beach are
- found: the glass front of Elektrownia Powiśle is newer than Google's 3D view, so its shape rests on street photos
- found: the car is hidden behind Elektrownia Powiśle's roofs from the lane and the food garden, with no see-through window

## Evidence

11 parked cars on Leszczyńska and by the church, all clear of the lanes. Map pass `tools/heli_reel_ground.py` (stamped, a fixed point in `check_post_passes.py`). Sites `bulwar_plac`
(new), `wk_blocks_a`, `wk_blocks_b` and `elektrownia` (rebuilt). Triangles: 8,068, 14,462, 14,536 and 9,242; no new
material. Speed test in the cloud (`--probe`, 1266x585): draw calls 137 before and after at the bank, 163 and 164 on
Leszczyńska; triangles 0.42 to 0.44 M and 0.47 to 0.52 M. Everything new is solid to the car
(`check_colliders.gd`, 40 drive-through spots closed); the garden lane was driven in the real game.
