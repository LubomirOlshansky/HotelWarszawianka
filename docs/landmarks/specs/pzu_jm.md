# PZU Tower on Jana Pawła II

Site key `pzu` in `TOWERS` (`game/scripts/landmarks.gd`, `_build_tower`). The original
2026-11-01 spec used the OpenStreetMap parts in `centrum.json` at (−1790, −280).
See [JM Tower](jm.md) for Grzybowska 45.

## 1. Identity

Two stepped glass volumes (92 m and 97 m, the taller with a round-topped face) with
a slim white mast to 106 m.

## 2. Massing

The mapped lofts are 92 and 97 m volumes on 16.5 m bases, with the mast rising from 69 to 106 m.

## 3. Facade, base to top

S_RIBBON, pale green-blue glass #8fb5bd with white ribbon bands.

## 4. Roof

Flat roof #c4cccf. The mast is painted steel.

## 5. Colour and material

Existing M_SKIN styles; no new material.

## 6. Ground and night

Car stops at the outlines (`_collide`). Windows glow at night through the skin shader.

## 7. Detail level and budget

L2, triangle budget 900 (`check_mesh_quality.gd` BUDGET).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pzu_volumes | prisms of the mapped parts | 92 and 97 m | from the 16.5 m base | M_SKIN S_RIBBON #8fb5bd | 1 shaft |
| pzu_mast | prism | to 106 m | on the roof | painted steel | 2 mast |
