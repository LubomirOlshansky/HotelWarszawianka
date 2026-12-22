# People pilot: a new walker figure, shown before it spreads

**Player line:** none yet. This is a pilot. No walker in the game changes until F picks the figure.

- Adds `Models.person_v2(rich, pose)`, a second figure built from the `PERSON_V2` table. It has knees, so it can sit on a bench instead of today's squash, elbows (for a phone at the ear), a tote or backpack, and on the rich tier a coat skirt, long hair and shoes. The simple figure is 12 boxes (120 triangles) and the rich one is 16 (160); today's figure is 84. It uses one surface and the actor material, and nothing draws it yet.
- Adds `game/tools/people_sheet.gd`, which renders today's figure beside the simple and rich ones in six poses (walk, wait, phone, shopper, backpack, sit) from the front, from behind, and at the game camera by day and night.
- Found: at the game camera (zoom 40, and more so at the default 80), the standing figures read much the same as today's. What carries is silhouette: sitting on a bench, a bag, a phone arm, a backpack seen from behind. A2 should put its effort into poses, props and colour variety rather than finer detail.
- Roadmap: livelier places A1 (people pilot). A2 waits for F's choice.
