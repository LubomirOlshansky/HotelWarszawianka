# Helicopter carries: the shared rope, and Mućka the cow

F's pick of 2026-12-23 ("Cow, then footballer"; ideas and research: the "Helicopter missions" page).
This is the plan as built: the shared kit and the cow first, then the TESŁO tow onto the kit. The footballer
and the grand piano reuse the kit in their own pull requests.

## The rule behind it

Flying stays as easy as it is. The skill is in the load: smooth, quick, well placed. Finishing always
pays, time never fails a run, and nothing changes in free flight.

## 1. The kit: `game/scripts/sling.gd`

One node (the rope's mesh) an activity adds and calls `step(dt, hook, hook velocity, ring, radius)` on.

| Part | Rule |
| --- | --- |
| Swing | ev_tow.gd's `swing_step`, `swing_angle` and `can_hook`, moved with a `tall` argument in place of the car's `SIZE.y`. No second copy stays in ev_tow.gd. |
| Walls | a surface more than 1 m over the load's foot is a wall: the load stays outside it and a taut rope pulls it up the face. It never jumps onto a roof (today's rule lets it jump up to 9 m). |
| Rope colour | green under 0.45 rad, yellow, red over 0.6; back only 0.03 under a line. At full loaded speed the air alone holds the rope at 0.4, so a steady flight is green. Three shared meshes swapped, one draw call. |
| Churn | seconds of swinging: 0 at the yellow line, 1 a second at the red one, at most 2; dragging along the ground counts 1. Not counted: the first 4 s after moving off, braking the helicopter does by itself for a tower (and 3 s after), the lowering. Under 12 is a careful flight. |
| Lowering | with the helicopter over the mission's own ring under 5 m/s, the ROPE pays out until the load stands in the ring's middle (up to 12 m/s, easing off over the ground, to 70 m). The helicopter keeps its height: F's build 21 complaint was "it keeps wanting to land", and this cannot do it. Flying off winds the rope in at 24 m/s. ▼ works as before. |
| Set-down | the load stands inside the ring on the ring's own surface (`stands_on`), so a roof inside the ring is not a delivery. |
| The pickup's word | within 40 m of the load the status line's title says the one thing still missing, first of: RELEASE TO HOVER (letting go now glides it over the ring), CENTRE, LOWER or HIGHER, and HOLD while the hook's own rule is met (`missing`, `coach`). The hook's limits did not change. The cow, the tow and the footballer use it. |
| Stars | finish (always) + careful + quick, "★★☆" on the result card. |

After the hook the helicopter goes up to its cruise height by itself, so nobody drags the load along the
ground because they forgot ▲.

## 2. The cow: `game/scripts/cow_lift.gd` (story `cow`, an activity of the kit)

The story changed on 23 Dec (F: the milk inspector was too generic; "he needs the cow for a music video"). Build 23
has the first one: Sylwia of KROWA 2.0, an inspector, milk, cream and butter, a ring on Żelazna.

1. **Start.** Młody Pyza, a rapper from Praga named after the dumplings of Bazar Różyckiego (invented, no real
   artist), phones by the pacer's clock, or the player picks it in QUESTS. Only once
   the helicopter is open (as Bartek's chapter): `shown`, `ready` and `ring()` all ask it. **Its place** (F
   2026-12-23): a friend's side mission, not a story chapter, in the HELIKOPTER group of QUESTS (`HELI_LINES`),
   between ZLECENIA and WYŚCIGI, where every mission flown with a load stands. The group comes with the first one open.
2. **The ask.** Everything for his video "Krowa na dachu" is set up on a roof except the star: Mućka is on the
   Poniatówka beach. She has the day off, and a boar with paper horns taped on
   stands in for her. Two pixel scenes tell it (`play_scenes`: `cow_roof`, `cow_beach`; a tap skips them).
3. **Pickup.** The helicopter takes off, the ring is on the open sand (1204, -322), Mućka lies on a towel with
   sunglasses. The tow's own hook rule: low and slow over her for 0.8 s.
4. **The flight**, 2.8 km over the river and the centre, about 2 minutes. She hangs in a padded harness, legs
   paddling, chewing. The status bar fills with the churn: her mood goes from chilled to dizzy (12) to wild (25).
   She says a short line at the lift, over the river, over the centre and on a wild swing; no other talk (F: too much text). She is never hurt or scared.
5. **Set-down** on the roof of Chałubińskiego 8 (-1358, 857), 140 m up: flat and bare for 28 m across, nothing taller
   within 125 m, the Palace behind it. The helicopter's own auto-lift takes it over the roof with the load. The crew
   (`clip_crew.gd`: Pyza, Vika with the camera, the set) waves; the view comes in; for 2.5 s
   they film, the finished video plays (`cow_clip`: she steals it, the comments ask who the guy beside her is, the boar
   has taken her towel), then the card.
6. **Result.** Chilled 320 zł, dizzy 270, wild 220, +60 under 140 s, 30 respect. Three stars = gold.
   Nothing new is saved (the later hard version can add it).

Drawn only on a run: six parts in the shared actor material (body with harness, head, jaw, two leg pairs,
tail), the beach towel, the rope and the ring.

## 3. Where it plugs in

- `activity.gd`: `load_words()` (why the helicopter may not land) and `needs_heli()`; `activities.gd` asks the
  running one, and main.gd's landing block and helicopter hint ask the director.
- Clock and hours in `pacing.json` "cow_lift"; words in `dialogue.json` group "cow_lift"; questline through
  `story_def`; `quest_book.gd` icon row and `HELI_LINES`; flags `--cow=call|fly|carry|roof|0`, `--cow-log`.
- Checks: `check_sling.gd` (the rules, the real helicopter's flights, winch only in the ring, helicopter
  height untouched, walls) and `check_cow_lift.gd` (the whole run on the fakes; pickup and drop on the real
  map: open sand, the whole ring on the tower's own roof). `check_ev_tow.gd` keeps its cases on the moved rules.

## 4. Order

1. `sling.gd`, its check and the cow: the first pull request. 2. ev_tow.gd onto the kit, with the stars, the
colour and the lowering, once its two open changes are in main: the second.

## The critique (a second Opus, 23 Dec)

Twelve findings, all but one taken: the roof jumps, the long rope dragging the load through houses, the
grading that failed a normal start and stop, dragging that earned milk, the winch out of reach from the
cruise height, its flicker at the ring's edge, a roof counting as delivered, traffic through the cow,
the locked-helicopter gate, swings the helicopter causes. Cut on its advice: saved stars, meeting at the bar.
Not taken: softer steering with a load (the controls stay as they are; the score was moved instead).

## Only the phone can show

How the swing feels under the thumb, and whether the rope's colour reads in sun.
