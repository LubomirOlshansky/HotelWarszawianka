# Loudspeakers for the rave: Mati, the helicopter and the river police

F, 2026-12-26: use the rave made for the reel for the closed rave quest; Mati calls, the loudspeakers have to get to the
rave, you fly with them with the music blasting, lower them and see the scene of the rave with the police. The plan had a
critique by Astra before the build; what it changed is marked (A).

## 1. What the player does (`game/scripts/speaker_lift.gd`, story `speakers`)

1. Mati phones once the helicopter is open (from 17:00), or the player picks "Kolumny na rave" in QUESTS under HELIKOPTER.
   A yes by day waits for 22:00.
2. The yard at Twarda (-1634, -184): hover over the stack. The rope tightens and the music starts with its first kick; the
   view comes in for a moment. Mati rides on top of his loudspeakers. A green ring leaves them on every beat.
3. 2.2 km to Praga. A wild swing takes the bass away until the rope calms down. The city guards' radio: two short exchanges.
   200 m off the straight way, Plac Teatralny: the sound check, a pass and no hover (A), for the third star.
4. The ring beside Most Śląsko-Dąbrowski (-54, -1786). The people stand there in silence; the rope lets the stack down.
5. Paid at the touchdown, before the scene (A): 220 zł, 50 more for each further star, 30 respect. Stars: delivered, a calm
   flight (Sling.CAREFUL), the sound check. No deadline (A) and nothing that fails.
6. The police scene, then the card: DALEJ, or JESZCZE RAZ, which shows the scene again and pays nothing.

## 2. The police scene (`game/scripts/rave_scene.gd`), about 20 s

| Part | What is seen |
| --- | --- |
| WIDE | the bridge, the bank with the rave, the Palace and the towers behind |
| PARTY | the stage, LEKKO TECHNO, Mati on his stack; then Pani Krysia with her trolley, an uncle, the flamingo, a boar |
| LIGHT | the police boat puts its lamp on the crowd; one big button, CISZA! (anywhere on the screen counts). Late, the music stops by itself |
| SILENCE | 12 beats: everybody still (late: Pani Krysia dances a step too many). Two officers look the wrong way, look round, stare; one starts to nod to nothing, the other looks at him and nods too; a finger goes up |
| DROP | it comes down on the beat and the bass is back; both dance; over their shoulders the whole rave |

- No word on the vests, no gun, no arrest: the joke is that they are the ones who can't stand the silence.
- The officers are one unbroken take (F of the reel: "it should be one video"): `bake_rave_party.gd` `_officer`.
- A skip is any tap after the first 0.8 s, except while CISZA! shows; Back always skips.
- It stands on its own set at (9000, 0, -9000), so it costs the same on every phone and doesn't depend on the city's
  streaming: 15 to 30 draw calls, up to 0.2 M triangles, three lights without shadows, no new shader.
- The meshes: `godot --headless --path game --script res://tools/bake_rave_party.gd` after a change of the reel's rig
  (`rave_show.gd`; it needs the rig with the officers' take, pull request 2146) or of the set in that tool.

## 3. Owners used

The activity kit, `sling.gd` for the rope, `Sfx` for the bus and the radio's hold, `PauseReasons.LIVE` through
`GameCtx.live_up` for the held game, `Beacon` for the rings, `dialogue.json` groups `speaker_lift*`.
