# Mirek's garage: invitation, first car, roof loads and the room: build plan

26 December 2026. F's ask (dictated, translated): "We can look at how buying and the garage are done in One State and make
something like it. How to do the upgrade, at which moment to invite the person to the garage, so that they could buy some cars,
upgrade and look at cars." After the first pictures: "The garage is great. One more round, critique by Astra 6.3. That you can
throw something on the roof, buy yourself things, is a total blast."
Reading taken: One State is the game in F's recording. Roof loads are what F likes most, so they get a part of their own.
Critique: Astra 6.3, 26 December (last section). Before this: `2026-12-22-mirek-shop.md` (steps 1, 2, 4 built; 3 and 5 not), `../research/2026-12-22-shop-economy.md`.

**Goal:** a new player meets Mirek once, leaves with something visible on the car, and comes back to buy.
**Measure** (PostHog `garage`, builds 21 and 23, test devices and the US left out, to 26 December; a small sample): 3 of 75 players
reached Mirek, 1 bought. Of 30 who finished chapter 1, wanted: 20 enter, 18 drive off with a roof load, 8 pay
for something (a free gift or a switch never counts as a purchase).

## In short

1. After the first finished mission, once you drive freely again, Mirek calls once: "Got something for your roof."
2. SHOW ME closes a workshop shutter and you are inside. One of two roof loads is free, the funnier ones cost money and can be tried on at once.
3. You come back to the same street with the load on, and every load has one trick you can set off in the city.
4. Then four new loads, a cheap Maluszek, and last the room where the things are the menu.
5. First visible change: part 1. Whole: about 14.5 agent-days. Parts 1 and 2 (5.5 days) alone are a finished thing.

## What the player meets

1. The first mission ends. Its result, pay and CO DALEJ card stay as today: FLY, PLAY 2/7, ALL QUESTS or close all work.
2. At the next free moment on the ground (closed the card, landed, or finished what they chose) Mirek's small card comes, with a picture of
   the player's car with a load on: PL "Mam coś na dach. Dowodu rejestracyjnego nie pokazuj." EN "Got something for your roof. Keep the paperwork in the
   glovebox." Buttons ZOBACZ / SHOW ME and PÓŹNIEJ / LATER. A call that already rings goes first.
3. SHOW ME: a shutter closes, a ratchet, the car stands big and lit on the turntable (0.6 s). No drive, no move in the city.
4. Four tiles: taxi sign and Christmas tree say FREE (one of them), kebab 120 zł, sofa 150 zł. The tree is on already. Any tap puts that load on the car, also one the player
   can't pay yet. Mirek: "Jedno gratis. Za kanapę ciotka chce pieniądze." / "One's free. My aunt wants cash for the sofa."
5. TAKE IT FREE. The load stays on, its trick shows in one line. DRIVE OFF is the gold button; the other tiles stay for who wants to buy now.
6. Back on the same street, a short closer look at the car. No further card.
7. The trick, when the player causes it (table below).
8. LATER: never called again. The gift waits: MY CAR on the map shows "Something for your roof, free" and opens the same screen, whatever the money.
9. App closed: mission paid = gift and invitation kept; invitation on screen = asked again at the next free moment; trying on = nothing changed; taken = one load
   owned and worn, no charge.
10. Later visits at Emilii Plater, by car: the shop as today, with the car bigger; after part 5 the room.

A typical player comes with 280 zł and gets 50 zł for the First step "visit Mirek": 330 zł. A kebab and tyres are 220 together; a Maluszek is 250 and leaves 80.

Pictures: `roof-loads.png` (the eight, and how they look while driving), `gift-2.png` (step 4), `4-room.png` (part 5), `3-buy-a-car.png` (part 4, before the critique).

## The roof loads

They change no numbers. Each has one trick the player causes on purpose, so it can be shown to a friend. One silhouette, two or three big colours.

| Load | zł | The player | Then (PL / EN) | Uses | Part |
|---|---:|---|---|---|---|
| Taxi sign | 40 / gift | stops by people at a bus stop | "Na Centralny. Ale przez Radom." / "Central Station. Via Radom." | `buses.gd _stop_bubble` | 2 |
| Christmas tree | 80 / gift | reverses | ornaments rattle, "Cofnij jeszcze. Do Wigilii." / "Keep backing up. All the way to Christmas Eve." | `sfx.gd` glass_clink | 2 |
| Giant kebab | 120 | stops by the pigeons on Plac Defilad | the 26 pigeons queue behind the car, "Mieszany. I dla kolegi." / "Mixed sauce. And one for my mate." | `eggs.gd _pigeons` | 2 |
| Auntie's sofa | 150 | stops near standing people | "Aktualne? Czwarte piętro, bez windy." / "Still available? Fourth floor. No lift." | `crowds.gd _say` | 2 |
| Mum's jars | 90 | brakes hard | clink, clink... clink. "Auto sobie zostaw. Słoiki oddaj." / "Keep the car. Bring the jars back." | `sfx.gd` jar_clink | 3 |
| Balcony dish | 180 | changes the radio station | "Tu administracja. Kto znowu wierci?" / "Building management here. Who's drilling again?" | `radio.gd` | 3 |
| Palm to go | 200 | passes the palm on Rondo de Gaulle'a | "Synku, miałeś zostać w doniczce." / "Son, you were supposed to stay in the pot." | `eggs.gd` palm anchor | 3 |
| Replacement tram | 220 | drives beside a tram | it rings, "Kolego, gdzie pan zgubił resztę?" / "Mate, where's the rest of you?" | `trams.gd _ring` | 3 |

The shelf says DACH 2/8 / ROOF 2/8. A load whose trick was seen gets a small star.

## Facts it stands on

- Median 280 zł after exactly one chapter (239 to 369), at about minute 8 (measured). About 15 zł a minute (research file).
- Of 28 players with 100 zł, 25 never visited; of 19 with 300 zł, 18 never did; Mirek's call rang for nobody (measured): `garage.gd can_buy()` needs no story
  chapter due and 300 zł. 19 of 75 opened MY CAR, where nothing is sold (measured).
- One State: the garage is a mission step at 3:40; first car, colour and parts are free; one button framed at a time (watched as stills).
- The driving camera stands 30 degrees over the ground behind the car (`follow_camera.gd DEFAULT_PITCH`), the hatch is about 24 of 1266 pixels wide
  (`driving-kebab.png`). So the BACK and top of a load are what is seen; today's kebab is a pale dot. Rendered side by side in `roof-loads.png`.
- `tajny_klient.gd` finishes the run first and then sends the player to the chosen chapter or flight, both deferred: an invitation on `run_ended` would hit them. Read.
- Races end as "won" or "lost", not "done" (`rivals.gd _finish_race`); leaving the pub is a plain `finish()` even without a match (`tapczan.gd`). Read.
- First step pays 50 zł (`first_steps.gd STEP_ZL`). A phone has no horn button (`main.gd _honk`). Street talk is silent above 15 km/h (`chatter.gd STREET_KMH`). Read.
- All cars share one collision box, 0.9 x 2.0 half (`car.gd HALF`): a Maluszek fits through no narrower gap. Read.
- Opening the garage already pauses the game wherever the car is (`main.gd garage.opened`), and `open_card(tab, how)` opens it anywhere. Read.
- `roof_loads.gd`: joined to the body's mesh, no extra draw call, 500 triangles at most, a row in `AT` per body. The mock jars have 716, so they must lose a third.
- Kebabulo's owed call: 90 s after his poster was passed over (played by the first-minutes thread). Its map with three missions goes in before this.
- Today's garage was judged from pictures, not played. Part 1 starts by playing it.

## Rules for all parts

- Owners: `mirek_call.gd` (invitation), `garage.gd`, `garage_card.gd`, `car_stage.gd` (screen), `upgrades.gd` (prices), `roof_loads.gd`, `bubbles say_reaction`, words in
  `dialogue.json` "garage". Keys in `keep`, no new save section. Cap 40 s between tricks, none in a race, chase, lent vehicle or talk.
- No extra draw call, light, particle or body while driving. Touch targets 44 pt at 667x375 points, both languages, large text.
- Kebabulo's clocks are never touched. A ringing call goes first; the paused garage holds time by itself.

## Part 1. Invitation, free load, a bigger car (3 days)

Steps 1 to 6, 8, 9. Files: `mirek_call.gd`, `garage.gd`, `garage_card.gd`, `car_stage.gd`, `wallet` keys, `activities.gd`, map MY CAR.
Earned by the first settled story chapter, friend's quest or race (a loss counts); not by a delivery, a withdrawal, a replay or the pub.
Two keys: `mirek_invite` (pending, done) and `roof_gift` (waiting, taken). Taking: ownership, `roof_on` and `roof_gift` in one settled write; a failed write gives nothing. Old saves:
who owns both starters gets no gift; who refused Mirek before is not called, the gift waits in MY CAR.
The screen: today's stage full width, tiles along the bottom, today's tabs behind it; `how` = "remote" so `turn_out` and the camera cut don't run.
Guard: `check_garage.gd`: one invitation, one gift, double tap, close at each step, old saves; `check_tajny.gd`: the four CO DALEJ outcomes unchanged.
Trap: two offers in one slot (Bartek, Kebabulo). Statistics: `garage` actions invite, invite_yes, invite_later, gift. Break-it play test.

## Part 2. Redrawn kebab and sofa, four tricks (2.5 days)

Table rows of part 2. Kebab: fat, lying across the roof at an angle, open side to the driving camera. Sofa: seat to the back, thick arms.
A load may stand out to 1.15 m each side (looks only, the collision box stays). Guard: `check_garage.gd` rows for every body, with and without the wing; each trick once per cause, and an egg or a
bus-stop line is not used up by it. Trap: pigeons must still fly off when the car comes fast. Statistics: `roof_trick` with id.

## Part 3. Four new loads, and a photo (2.5 days)

Table rows of part 3. A camera button on the stage hides the buttons and saves the picture (`fotka.gd snap`).

## Part 4. Maluszek (2.5 days)

As step 3 of the 22 December plan: 250 zł, class D, slower, turns quicker. Sold with a small drawing of both cars' U-turn: "Zawraca na raz. Rozpędza się na raty." / "One turn to get
around. Three instalments to get up to speed." The roof load stays on while cars are tried. One ordinary colour is free with it. No promise about narrow gaps. Measure the turn as in `check_car_balance.gd`.
Never the first thing Mirek pushes; it stands in the CARS tab.

## Part 5. The room (3 days and a phone test), test drive (1 day)

One still view, the car in the middle, things on the walls are the tabs, four tiles at most and the rest scroll. Room baked into one mesh, tile pictures drawn beforehand, mirror and extra
lights off on Low. Stop if a frame takes over 25 ms on the A56 with the room open. Then the 60 s test drive from the older plan.

## Order and cost

1 (3) and 2 (2.5) in one build, then look at the numbers; 3 (2.5); 4 (2.5); 5 (4). About 14.5 agent-days. F can stop after any part.

## Checks for the whole

Play-test from the title through chapter 1 to the first trick, once per CO DALEJ button. A56: opening hitch and frame time in the garage. PostHog after about 30 chapter finishers.

## Not here

Tow truck ride, loads falling off, loot boxes, timers, damage, trading, number bonuses, a roof load as a mission, sharing beyond saving a picture.

## Questions for F

- May Mirek call once before the player has 300 zł, and before the next friend rings? Default: yes.
- Only the taxi sign and the tree are free, kebab and sofa cost money? Default: yes, buying them is the fun.

## What the critique changed

Astra 6.3, read-only, 12 findings; the ones below were checked in the code.

1. The invitation no longer cuts into the CO DALEJ card (it would have collided with FLY and PLAY 2/7).
2. No tow truck and no jump across the city: a shutter, and back to the same street. Cheaper, and safe from chases and lent vehicles.
3. Two free loads, not four: kebab and sofa are the best reasons to spend.
4. No car sale on the first visit.
5. Tricks the player causes replace random shouts. Horn carol dropped (no horn on a phone), falling loads dropped (extra draw call, and it takes away what was bought).
6. Boar in sunglasses and closed fridge dropped: unreadable from the driving camera. Jars, dish, palm and tram instead.
7. Maluszek no longer claims to fit narrow gaps. The balance shows the 50 zł of the first visit.
8. Not taken as said: Astra judged the loads from above; the driving camera is behind the car at 30 degrees, so they are drawn for the back view too.
