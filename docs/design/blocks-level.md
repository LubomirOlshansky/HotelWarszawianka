# Blocks: the level under Low

Phones with the weakest graphics chips (Adreno 505 to 619, Mali-G52 and older, some Mali-G57 MC2) ran Low at
4 to 20 frames a second. F, 2026-12-25: a mode for them that is pixelated on purpose, "like Minecraft", not Low
made uglier. This page says what the level is and which script owns what.

## What it looks like

- **Houses and landmarks** are stacks of 2 m cubes on one grid for the whole city. The grid is turned 19.3 degrees,
  to the streets of the centre: 82 % of the wall length within 900 m of the Palace lies along it and stays flat. A
  wall at another angle is a staircase, a pitched roof steps, a tower stays a tower.
- **One house, one colour**: near shades of a wall become one, greys stay grey and the rest is a little stronger. No roof is
  so dark that it reads as a hole.
- **Windows** sit in the middle of each cube, with a sill, a cornice and a plinth; shops have awnings, offices panes in
  a light frame, landmarks tall windows with a bar. Steps of a roof have none. They light up at night.
- **Small things stay as modelled**: metro entrances, kiosks, stairs, low walls. Loose shards beside a block are left out.
- **Trees** are three cubes on the same grid. **Cars, vans, buses and police** are built of small cubes from the same models, so
  the paint, the lamps, the taxi's sign and the blue lights still work.
- **The ground** keeps its roads, kerbs and markings, in flat colours with a coarse grain.
- **No long-haul lorries**: twelve pairs of cab and trailer share one mesh, which cubes can't take apart.
- **Fewer people**: half of Low's crowds; the places' dressing loses what is smaller than two pixels.
- The picture is about 480 x 216 on a 2400 x 1080 screen, in whole screen pixels.

People, trams and small street things keep their Low models: they are boxes already.

## How it is made

- `block_city.gd` turns any building mesh into blocks (`faces`), and any vehicle (`vehicle`). Nothing is
  modelled twice: a new house gets its blocks from the next bake.
- `tools/bake_city.gd` saves each house mesh's blocks beside it (`<n>b.res`, about 15 MB for the city
  with 64 KiB zstd blocks). The iOS export leaves those files out.
  `sector_streamer.gd` loads those under the detailed mesh's path, so the detailed one is never read. A runtime city
  (no bake) turns its meshes as it builds.
- `shaders/blocks/` holds the shaders: unlit, one sun and one ambient colour from `time_of_day.gd`
  (`block_sun`, `block_ambient`), no light loop, no shadows, no room behind the glass.
- `tiers.gd` owns the level. It is Low with `BLOCKS_ROW` over it (`Tiers.blocks`), so every system that asks for a
  level still gets Low and needs no new case.

## Who gets it

- **Settings, Graphics level, Klocki / Blocks**: Android and desktop.
- **Auto**: a phone whose chip is in `tiers.gd blocks_gpu`, or whose last session at Low was
  unplayable (`quality_keep.gd BLOCKS_FLOOR`, more than a quarter of three minutes under 15 fps). A phone at 15 to 30 fps
  keeps the usual city on Auto (F 2026-12-25) and can still pick blocks by hand. From the next start, never in the
  middle of a drive. Picking Low by hand brings the usual city back.
- **Back from it**: a phone that struggled gets Low again after three calm sessions on blocks. If Low struggles
  again, it keeps the blocks until the next build, where one calm session earns another try. The way up is always
  blocks, Low, then a saved step. A phone on the chip list keeps the blocks on Auto. Only cool minutes count.
- **Saved** as Low plus `world/blocks`, so an older build draws Low, not Max.
- **iOS** uses Low for a saved Blocks choice or `--quality=blocks`. Auto cannot choose or earn
  Blocks, and the settings row omits it. `tiers.gd` owns the platform check.
- Going to or from Blocks loads the city again (`block_swap.gd`): every mesh is another one. The car stays where it
  stood; with a run on, the first delivery not made or in the air the choice waits for the next start and a toast says so.

## What to keep

- A new material on the city needs a cheap version in `shaders/blocks/` or it brings the light loop back.
- A new kind of vehicle goes through `models.gd blocky`.
- `block_city.gd TURN` and `blocks.gdshaderinc GRID` are one number (`check_tiers.gd` compares them and builds a test house).
- After a change in `block_city.gd` the prebuilt city needs a new bake: the blocks are saved files.
- On Android or desktop, test with `--quality=blocks` (or `potato`) on both city paths.
