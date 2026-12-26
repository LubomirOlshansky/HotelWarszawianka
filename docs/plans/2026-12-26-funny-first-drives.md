# Funny first drives: what happens on the way

26 December 2026. F: "теж зрежисеруц шо би перші каести були забавні аі ля станту як їдеш по кшенжульл чи до кемала шо би шось було по дорозі забавне".
Read as: direct the first quests like a film stunt, so that something funny happens on the road, on the drive for Kebabulo and on the one to Kemal.
Later that evening, on the route: "хз я думаю д окемала має доїхати", "і поітм до кебабуля", "а назад щ кебабуложсвже на хелі". Read as: by car to Kemal,
then by car to Kebabulo, and back with him in the helicopter. F was asked to correct this if it is wrong.
Nothing of this goes into main before the cut of 27 December, 10:00.

**What F chose (26 December, evening):** "ладно пока делаєм токо то ш гя написав без фану", read as: for now only the new route (point 4 below), without the jokes.
The route is built; the boar, the sign on the roof and the stunts wait here.

**Goal:** the road itself makes a new player laugh, within the first minute and again before each stop.
**Measure:** of those who take Kebabulo's job, the share that reaches the Palm (`tk_palm`) and ends chapter 1. Build 23: 12 of 17, one build, few players, so it shows a
direction and proves nothing. The first test is simpler: people who have not seen it are watched playing, and either they laugh or they don't.

## In short

Version 2, after a critique. Told in pieces, understood from above with the sound off, without a new button.

1. **The boar who wants your kebab.** It runs behind the car on the very first delivery and brakes when you brake. After Kemal it is back with the family.
2. **The worst secret in Warsaw.** Kebabulo puts a sign on your own roof: NOT A SECRET CUSTOMER.
3. **Two small stunts ahead of the car**, at fixed places, from scenes the game already has.
4. **The new route.** Kemal by car, the Palm by car, then home in the helicopter with Kebabulo.

About 6 agent-days in four parts. Each part works alone. Rough pictures from the real game: `/mnt/project-files/funny-first-drives/rough-pictures.png`.

## What others do, and what we take

- Jazzpunk's levels are laid out so that the player meets the right joke at the right time ([Game Developer, 2015](https://www.gamedeveloper.com/design/exploring-what-it-takes-to-make-a-funny-game)). We tie each beat to a metre of the way, not to a random timer.
- "If you repeat a thing enough times, people start expecting the thing to happen. That's when you do the other thing", Tim Garbos, What the Golf ([AV Club, 2020](https://www.avclub.com/how-to-make-games-funny-three-designers-discuss-co)). One boar, then the family, then the police behind them.
- On small screens slapstick has to be clear and almost wordless (same source).
- Thank Goodness You're Here went on rails so that players "see the jokes unfold" and don't walk past them ([Game Developer, 2024](https://www.gamedeveloper.com/design/-humor-is-all-we-ve-really-got-championing-absurdity-in-thank-goodness-you-re-here-)). Our jokes travel **with** the car, so a wrong turn can't lose them.
- Earlier rules that hold: [route events](../research/2026-12-17-route-events.md), [eventful drives](../design/eventful-drives.md).

## Facts it stands on

- Drive 1 is 36 m to the stand, about 210 m up Marszałkowska, a left turn, and about 140 m to the door (lane graph). Half of the players finish it within 41 s.
- The city's street scenes are hushed on it (`first10.guided()`, `crash_scenes.hushed`), but Kebabulo's helicopter lands about 25 m before the door (`heli_visitor.gd`).
- The steering cue comes 75 to 120 m before that left turn (`first10.gd`). Nothing new may appear ahead of the car there.
- Kemal is 1.3 km from the first door by road, the Palm 1.6 km from Kemal. DŻEMINI's bribe card comes 35 s after leaving Kemal.
- Behind the car only about 21 m of road is in the picture at 50 km/h. Six boars in rows of 1.9 m fit (seen in the rough pictures at 40 km/h).
- A town car keeps 2.4 m behind the player's car (`traffic.gd` `keep_gap`) and does not see what runs behind it, so today it would drive through the boars. An occupant (`add_near_occupant`) does not change that gap.
- The receipt opens at the moment of payment (`jobs.gd` `_kebab_result`), and the tasting 0.8 s after the stop. Both would cover a joke told at the door.
- The way back is a race against Kebabulo's Porsche today. `tajny_klient.gd` can already go straight to the ending (`_payoff`), and `first_flight.gd` takes any start and landing places.
- Not checked: room at the kerb for the two placed stunts, and the flight from the Palm to Kemal's.

## Rules for all parts

1. Nothing funny can be failed, and nobody has to stop.
2. Nobody runs into the road ahead of the car. People cross only at crossings (F, 24 December). Boars run in the car's own tracks.
3. Boars can't be hit: they hop aside, also when the car reverses.
4. One joke at a time. While one is on, the street's random scenes wait, and it waits for the steering cue, the bribe card and any call.
5. Before each punchline the next screen waits about 2 seconds.
6. At most one spoken line a beat, after the picture has told the joke. Polish with English.
7. No reward, no penalty, nothing saved. A resumed run starts the joke of its drive again.
8. Two draw calls more at most. Fewer piglets on weak phones.

## What the player meets

**Drive 1, the first kebab (about 40 s)**

| Where | What happens | Why it is funny |
| --- | --- | --- |
| At the stand | One big boar sits by the kiosk and stares at the wrap | A customer like any other |
| Marszałkowska | It gallops behind the car. Brake and it brakes; stop and it sits down | The player finds out alone that it does what they do |
| At the door | The kebab is handed over. The boar looks at the kebab, looks at the car, turns round and leaves. Then the receipt opens | It was never about you |

The helicopter owns the corner: the boar leaves only after it has landed.

**Drive 2, to Kemal, always by car (about 2 minutes)**

| Where | What happens | Why it is funny |
| --- | --- | --- |
| Start | A board drops onto your roof: NIE JESTEM TAJNYM KLIENTEM / NOT A SECRET CUSTOMER. The existing line follows: "Not a word to Kemal. You're just hungry." | Kebabulo's idea of secret |
| Świętokrzyska | The courier with the tower of parcels meets you and drops them; your car sends the boxes flying | A real stunt, soft boxes, no harm |
| Kemal's hello | „Tajny klient? Nic nie widziałem.” / "Secret customer? I saw nothing." | He saw everything |

**Drive 3, Kemal to the Palm with the warm kebab (about 2 minutes)**

| Metre | What happens |
| --- | --- |
| 0 | Outside Kemal's sits the boar from the first delivery. This time it brought the family |
| 0 to 1,500 | Two big ones and four piglets gallop behind the car, the sign still on the roof |
| about 350 | The bribe card, as today. Nothing new here |
| about 700 | On the pavement a dog steals a courier's kebab bag. The boars look, and stay with yours |
| The Palm | You stop, they all stop and sit in a row. Two seconds, seen from a little further away. Then the tasting |

**The way back (about 1 minute)**

Kebabulo gets into the helicopter with you, and the same sign hangs under it, crosswise, so it reads from above. The boars watch from below. You land at Kemal's, and the sticker scene follows as today.
The race against his Porsche leaves this chapter.

**What this costs:** the player flies about four minutes later than on the build cut on 27 December, where Kebabulo lends the helicopter right after the first kebab. F chose that early flight on 24 December, and F's
new route moves it. The jokes have to carry those minutes. The numbers to compare are `tk_order`, `tk_palm` and minute 5.

## Part 1: the boar and the family (2 days)

- Player: drives 1 and 3.
- New `kebab_tail.gd`: a herd in the car's tracks (the trail as in `toilet_crew.gd` `_mark_way`), one MultiMesh of `boar_models.gd`. Calls: `begin(who)`, `sit()`, `leave(to)`. Started by `jobs.gd` for the guided first order and by `tajny_klient.gd` `_to_palm`.
- First boar 6.3 m behind the car's middle, 1.9 m a row. Over 60 km/h they fall behind; out of view they catch up. Off the road, in the air or with a trailer on the car they leave.
- Town cars: the gap behind the player grows by the herd's length. If that is not enough, an unseen car holds the lane as in `ev_tow.gd` `_hold_lane`. The occupant stays, for cars that change lanes. **First thing to test.**
- The receipt and the tasting wait 2 s for the boars, and never longer.
- Guard: `check_kebab_tail.gd`: never ahead of the car's nose, never inside a car, sits when the car stands, hops aside in reverse, gone after payment, a dropped order, a chase, a tow and take-off. `check_first10` and `opening-drive`: cues, receipt and call keep their order.
- Trap: PR #2182 puts pixel scenes round drive 1. Build on it once it is merged.

## Part 2: the new route (1.5 days)

- Player: Kebabulo's job always starts with a drive. After the tasting: one button, take-off by the Palm, landing at Kemal's, the sticker.
- `tajny_klient.gd`: the FLY / DRIVE choice goes, `lends_heli` moves behind the tasting, `_start_race` is replaced by the flight on the first run. `first_flight.gd` gets the Palm as its start.
- Guard: `check_tajny` and `check_first_flight` for the new order, a save from each old stage, and a run dropped in the air. The corridor from the Palm clears every roof.
- Trap: PR #2174 redraws the invitation with FLY and DRIVE. Its picture and button change with this part.
- Saves: a player who is in the race when they update goes on with the race or the flight, never stuck.

## Part 3: the sign and the two stunts (1.5 days)

- The board is a roof load (`roof_loads.gd`, after PR #2164), in the player's language, tilted to the camera. It must not cover the road further than one car's length ahead: smaller than in the rough picture if it does. It never replaces a load that the player bought: that one comes back after the chapter.
- `pavement_scenes.gd` `parcels` and `dog` at one fixed place each. If the kerb has no room there, that stunt goes out and is not replaced by one on the road.
- Guard: `check_tajny`: board on from the start of the job to the tasting, gone after ✕. Each stunt plays once.

## Part 4: the police in the queue (1 day, only if the family makes people laugh)

- About 1,050 m along drive 3 a patrol car pulls out from the kerb ahead, lets you pass and joins the end of the queue, **lights off**. Sierżant Bogdan: „Spokojnie. My też na kebaba.” / "Relax. We're here for the kebab too." One flash at the Palm.
- One unit of the pool in a role that sees nothing (as `pursuit` in `police.gd`), only while three stay free. If a chase is on, the family arrives without it.
- Guard: no chase starts, a bump is no offence, the unit returns.

## Checks for the whole

`play-tester` from the title: standing still, reversing into the herd, wrong turn, 100 km/h, ✕, LATER, a phone call, both languages. A56 number with the herd on against off.
Only people can show whether it is funny.

## What the critique changed

- The van with a sign that led the way is out: it could be overtaken, lost at a light, and its text was long. The sign sits on the player's own car.
- The long banner behind the helicopter is out: it runs up the screen and can't be read. A short sign hangs crosswise.
- The punchlines at the door and at the Palm get two seconds before the next screen.
- Traffic, the length of the herd and the helicopter at the first corner are solved in the plan and no longer assumed.
- "You were supposed to be secret" is out: the same joke as Kemal's.
- Something now also happens ahead of the car, since F asked for a stunt.
- The police come last and without blue lights: a new player would read them as a chase.

## Not here

- The toilet mission's jogger, boars that cross and cones (`toilet_road.gd`). They belong to that thread. The jogger can come here later, he needs another ending without a trailer.
- A humanoid robot from DŻEMINI that gets chased by the boars, after the clip of April 2026 where a robot chased boars in Warsaw. Good joke, needs a new figure, and modelling is paused.
- Things that fall or roll in front of the car. A learner would brake or crash, and would not laugh.
