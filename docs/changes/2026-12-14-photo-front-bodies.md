- Emilii Plater 18 at the corner of Hoża is a whole house again: its street front no longer stands alone over a dark gap, and about twenty other houses with photo-made fronts got their missing walls back.

## Backlog
- fixed: F's phone shot 14 Dec, "a hole in the model" at Emilii Plater 18 / Hoża. Cause: one LoD2 run holds a whole block's houses; a modelled street block (blk_118255000) that replaces the run by its centre dropped all of its walls, so the photo-front house next door (pf_b1560) lost its body and its roof floated. map_builder `_replaced_lod2_run` now keeps what stands in a skin site's house and in no model's zone; guard `check_front_bodies.gd` (verify step `frontbodies`).
- found: 22 photo fronts stand inside a model's zone (a model and a photo front on one house: Marszałkowska 140, Krakowskie Przedmieście 3, Aleje Jerozolimskie by Pankiewicza); look at them one by one.
- found: about 800 replaced LoD2 runs lose wall area outside the replacing model's zone where no skin site stands (mostly the model's own walls standing a little past its zone; not checked house by house).

## Decisions
- ADR-0040
