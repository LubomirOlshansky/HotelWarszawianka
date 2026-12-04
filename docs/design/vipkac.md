# Vipkac: two questlines on Bracka

F asked (2026-11-03, BACKLOG "Vitkac quests"): quests that start or end at the Vitkac block on
Bracka (the photo build, PR #385, on screen as **VIPKAC**). Ideas in the backlog: a personal-shopper
job (bags from the door to a car or a hotel on time), a "queue for the drop" gag outside the doors,
a Podwózka stop with its own result card. First built 2026-11-11 (never merged); **ported onto
today's quest system 2026-12-03** (the activity kit, the director's call order, the story rules,
the marker registry): `vipkac.gd` (data and rules), `vipkac_shop.gd` and `vipkac_drop.gd` (two
activities of the kit), check `game/tools/check_vipkac.gd` (verify step `vipkac`). The Podwózka stop
is already there: the `vipkac` ride story (PR #661, Pani Grażyna) ends at Vipkac's door.

Tone (F): funny, young, cartoon. Every brand is a parody: the bags are **PRADAWNA** ("ancient", a
pun on a fashion house), the sneakers are **BALANSIAGA**, the queue app is **KOLEJKUJ**, the hotel is
the **Szeraton** (the name already on its roof). Real places only as places: Bracka, Hotel Bristol,
Nowy Świat, Hoża, Foksal, Mokotowska. Every word on screen is a line of `dialogue.json` group
`vipkac` (tagged), in Polish and English; the bubbles are `vipkac_klaudia`, `vipkac_fabian`,
`vipkac_sitters`, and the queue's own lines are `viral` lines tagged `vipkac`.

## 1. Personal shopper (story `vipkac_shop`, orchid #c84f9e)

**Klaudia**, a personal shopper ("a therapist, courier and porter in one pair of heels"), waits at
Vipkac's door with five bags for her client **Pani Bożena** at Hotel Bristol. Her own driver is
stuck on the Rondo.

1. Start: Klaudia phones by the kit's call clock (10:00-20:00, first call 9-12 min into the drive,
   then every 30 min: `pacing.json` `vipkac_shop`), through the call gate and the director's
   `my_turn` (the opening and the story chapters' friends go first), or the player stops by the
   door ring (story_quests.gd's in-person greeting), or the QUESTS list's phone.
2. Pick up at the door; the clock starts: **SHOP_TIME 420 s** for the whole run.
3. Leg 1, to the Bristol (Karowa, ~1.3 km north). Each hit over 3 m/s crumples a bag (BAGS 5, never
   below 0; at 0: "we'll call it vintage"). Klaudia talks every 16-24 s (`vipkac_klaudia`).
4. **The call.** At 45 % of the way (and at least 25 s in) the phone view rings beside the car
   (`hud.show_call`, the #650 call screen, face fallback "B"): Pani Bożena. ODBIERZ: "Ecru?! I said
   BEIGE! And I'm at the spa in the Szeraton." ODRZUĆ or 10 s unanswered: she rings Klaudia, on
   speaker, same news. The car keeps driving under the card. This call is the quest's own beat, so
   it does not ask `call_ok` (it waits only for somebody else's card); `show_call` records it as a
   ring. It is not a card of the kit (those hold the run): the activity owns it and takes its
   buttons in `card_pressed`.
5. Leg 2, back to Vipkac: the swap card ("VIPKAC: ECRU → BEIGE": two identical bags, "This one's
   beige. I can feel it."). The clock waits while the card is up.
6. Leg 3, to the Szeraton (Bolesława Prusa): the result card. On time: Pani Bożena by the pool,
   "Beige. Perfect... though now I'm thinking ecru." Late: the front desk takes the bags.
7. Pay *guess*: 240 zł - 25 a crumpled bag + 1 zł a second left (up to 120); late halves it.
   Respect 50 - 8 a bag. Result ("done means done"): any delivery finishes the questline (SILVER),
   on time with 3 bags or more smooth is GOLD.

## 2. The drop queue (story `vipkac_drop`, violet #7a5cff)

**Fabian**, 17, forty pairs of sneakers, waits on Nowy Świat by Plac Trzech Krzyży. The BALANSIAGA
drop opens at Vipkac in **DROP_TIME 330 s** and the queue is round the corner already. His plan is
straight out of the 1980s: a **komitet kolejkowy** (the queue committee that kept the lists in
PRL shop queues).

1. Start: Fabian phones (9:00-20:00, 13-20 min into the drive: `pacing.json` `vipkac_drop`), in
   person, or the QUESTS list's phone.
2. While the run is on, twelve people queue along Vipkac's front: crowds.gd's queue site
   `vipkac_queue` (the standing figures' MultiMesh, +0 draw calls), held by `hold_queue` for the run
   and let go however it ends (the doors, the clock, the ✕).
3. Pick up Fabian, then three queue sitters **in any order**; the arrow, the beacon and the stop
   assist always point at the nearest one left:
   - **Pani Wiesia** on Hoża, a queue veteran from 1986 who writes numbers on hands;
   - **Pan Gienek** on Foksal, a fishing stool, a thermos and a carp's patience;
   - **Julka** on Mokotowska, a student who queues for money through the KOLEJKUJ app.
4. With all three in, the arrow points at the queue. Stop by the door before the clock runs out.
5. The result card by how many made it: 3: the shoes, and Pani Wiesia buys a second pair "for my
   grandson" (Fabian: "Grandma?!"; her fee is Sunday soup); 2: the last pair, size 47 ("I'll
   grow"); 1: a shoe-shaped keyring he posts like it's the shoes. Clock out: the empty box ("the
   box is a drop too").
6. Pay *guess*: 120 zł + 50 a sitter, respect 15 a sitter. Hits only make Fabian say something.
   Result: the doors opened, so it is finished (SILVER); the whole committee is GOLD.

## 3. How it plugs in (docs/architecture/extending.md)

| Need | Owner used |
| --- | --- |
| Two activities (call, offer, run, cards, target, ✕, end) | **the activity kit** (`activity.gd`): `vipkac_shop.gd`, `vipkac_drop.gd`, wired by `install` / `joined`; main.gd joins both before `_build_stories` (one line) |
| Two questlines, starts, QUESTS list, map badges | `stories.add` from each activity's `story_def` (main.gd `_build_stories` adds every activity's `story_def`, as it did the drift's); ids `vipkac_shop`, `vipkac_drop` |
| When the friends phone | the kit's call clock with `pacing.json` (TD-3), the call gate `hud.call_ok`, the director's `my_turn` (the opening, cut-short chapters and earlier chapters first) |
| Replays only by the player's choice | `story_closed` (activity.gd `_ring_turn`): finished, the friend never phones by the clock again; QUESTS and the start spot still start it |
| Results | `result` SILVER / GOLD, written by `finish` (`qdone_`, `qgold_`) |
| Words | `dialogue.json` groups `vipkac` (cards, toasts, status: tagged), `vipkac_klaudia`, `vipkac_fabian`, `vipkac_sitters`, `viral` (`vipkac`) |
| Target, arrow, pin, stop assist | the kit's `set_target` (the registry's TARGET mark through main.gd) |
| Nothing else rings or starts during a run | the director (`may_start`, `busy`); `grounded` refuses the helicopter |
| The queue's people | crowds.gd's queue site and `hold_queue` (a held queue for an activity) |
| Money | `wallet.pay` (kinds `vipkac_shop`, `vipkac_drop`) |

Add-ons check: Dialogue Manager not used (linear lines and fixed cards, like the cinema tour; no
branching scene), Beehave not used (no agent picks between behaviours).

Cost: idle, the kit's twice-a-second call clock per activity. During a run: one beacon (as every
activity), a status line, and in the drop up to 12 figures in crowds.gd's standing MultiMesh for
Bracka's cell (+0 draw calls when that cell already draws figures, else +1 while near). Nothing per
frame beyond the run's own tick.

## 4. Open (parked in docs/QUESTIONS.md)

- The names (Klaudia, Pani Bożena, Fabian, Pani Wiesia, Pan Gienek, Julka) and the parody labels
  PRADAWNA, BALANSIAGA, KOLEJKUJ: F's OK.
- The clocks (420 s and 330 s) and the pay are guesses; tune in a playtest (Autopilot rows).
- Portraits for the phone view (PixelLab on the Mac); until then the initials on a disc.
- No whole-game Autopilot row yet; `vipkac-run` (local, full set) plays the shopper with the autopilot.
- Not modelled: the shoe boxes in Fabian's hands, Pani Bożena at the pool, the bags on the seat.
- F's example from the ride stories (a couple from Wilanów to Vitkac) stays with the ride stories.
