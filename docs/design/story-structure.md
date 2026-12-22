# The story: Doba w Warszawie · 24 hours in Warsaw

F's ask (2026-11-26): make the story from the five quests (six since 2026-11-27, with Smoła); keep the garage and the bar as visits,
the side jobs as the grind and the rivals as their own track; First Steps becomes bonuses. This
page is the design summary in the repo. The long working papers (research, the plans, Fable's
two critiques, the plane document) are in the project files under `story-structure/`.

Code: `game/scripts/story_arc.gd` (chapters, pure), `game/scripts/napkin.gd` (the list),
`game/scripts/time_of_day.gd` `held` + `game_time.gd` `held_for` (the clock). Checks:
`check_story_arc`, `check_napkin`, `check_game_time`.

## The layers

| Layer | What | Rule |
| --- | --- | --- |
| **Story** | seven chapters, one game day, one friend and one vehicle each | one friend rings at a time; the gold star points at the next chapter |
| **Side questlines** | Kawowy rajd, the cinema tour, Dekalog na kółkach, the secret rave, the shisha night (hidden) | "!" badges; calls only after chapter 2 or 15 min of play |
| **Hubs** | Mirek's garage, THE TAPCZAN, the Smoła room, the lounge | always open, never a chapter |
| **Jobs** | deliveries, słoiki, rides, rescues, round-ups, trend orders | the grind; request cards after chapter 2 or 15 min |
| **Rivals** | The Six and Trzy mosty | their own track and end card, unchanged |
| **The napkin (LISTA)** | 14 places where Warsaw lives | the one to-do list, first page of MOJA WARSZAWA |
| **Collections** | notebook places, eggs, then cards, Kadr spots, Syrenki, cassettes | unchanged, pages after the napkin |
| **Bonusy** | First Steps | kept; its list stops showing after chapter 1 |

Kebabulo's first invitation waits for ten eligible seconds after the first receipt closes or the
lesson is skipped. The first 20 playable seconds, driving decisions and live turn cues can hold the
ring. It can come at road speed. The [opening contract](../architecture/first-ten-minutes.md) gives
the full admission rules.

The first visible automatic ring leaves Kebabulo’s SMS at the top of STORY. If the player declines,
misses or leaves an invitation unresolved, Kebabulo re-rings after 90 eligible seconds, up to twice.
Then the SMS and CALL BACK remain available. A visible automatic re-ring uses the chapter’s STORY
priority and waits for the slot, grounded free play and the opening holds.

QUESTS CALL and STORY CALL BACK both show the ringing phone. The player can answer or decline after
the ringtone stops at six seconds. ANSWER opens the offer and accepting it applies the chapter’s
authored time. Chapter 1 keeps the current time. PLAY and handoffs can start a chapter directly
through their existing gates.

## The seven chapters (data/story_arc.json)

F 2026-11-26 named five; on 2026-11-27 F added Smoła ("a strong quest"), so it leaves the side questlines and comes between the night meet and dawn.

| # | Chapter | Friend | Story hour | Vehicle |
| --- | --- | --- | --- | --- |
| 1 | Tajny klient | Kebabulo | 12:00 | car |
| 2 | Stanęło TESŁO | Bartek | 14:00 | helicopter (F 2026-12-10: car on Plac Konstytucji by MDM, charger by Stadion Leguminy next to DESKA) |
| 3 | Padel na Desce | Kuba | 16:00 | on foot |
| 4 | Wyścig krzeseł | Aga z IT | 18:00 | office chair (F 2026-12-10: the chair race joins the story; Aga phones, the Spire's staff door off Łucka, a finished race completes it, a win is gold; THE TAPCZAN stays a side quest) |
| 5 | Smoła | Mati | 22:00 | the club (Za deckami inside) |
| 6 | Nocny spot | Darek | 23:30 | race |
| 7 | Wiślana Szprotka | Szymek | 06:30 | boat |

- **First clears follow chapter order.** QUESTS, STORY, calls, and greetings offer the next eligible
  chapter. Cleared chapters can be replayed by choice.
- **Chapter clearance.** An earned finish awards silver or gold. An eligible confirmed skip
  advances the story and leaves that chapter’s medal available through replay.
- **Done** comes from the save: `qdone_<id>` (activity.gd `finish`). An old save counts the night
  meet and the boat by their job counts, never TESŁO (strangers' tows count there too) or padel
  (paid as "trend") or Smoła (paid as "rave" with the secret rave). Chapter 1 is done at the Tajny klient's stage 3, or, on a save that never saw
  it, at the old guide's end or any job. `qseen_<id>` makes an old save's chapters count once,
  quietly, with no rewards.

## The first stand

GO shows the stand objective and minimap route right away. The short delivery is optional.
Leaving the stand area before pickup, timing out while driving with the controls lesson
inactive, or cancelling or stalling the order retires it for this career. SKIP LESSON (ZNAM GRĘ)
on the first card skips only the controls lesson and still leads to the short delivery (F 21 Dec).
The stand then takes regular orders, and Kebabulo remains the first story invitation. The
opening rules and thresholds are in [The first ten minutes](../architecture/first-ten-minutes.md).

## The clock

The game day runs at 30x. Inside a story chapter or a side questline the clock runs at real time
(`pacing.json` `time.hold_speed`, 1; 3 if real time feels frozen on the phone), so a night quest
stays night. It is a flag (`time_of_day.gd` `held`), not a write to `speed`, so Promo mode's
speeds come back untouched, and Promo mode turns the hold off. Jobs, rides, rival races and
rescues keep 30x: an active player's day must not stop.

Phase 3 adds: no chapter starts close to its closing hour (one shared rule), and DALEJ on the
CO DALEJ card jumps to the next chapter's story hour ("Kilka godzin później…"). Chapter 1 never
jumps the clock.

## The napkin (data/napkin.json)

Kebabulo hands over a napkin after chapter 1: "zanim powiesz, że jesteś stąd" (before you say
you're from here). F (2026-11-26): places where Warsaw lives, not tourist sights: bars, cinemas,
the steps, a coffee rave, matcha, vinyl, a 3 a.m. kebab. On screen only the parody names from
places.json; no song lyrics.

Each line is ticked once by being there at its hour (stop 3 s, or a slow pass), through egg_book.gd's
own trigger code. A tick: +5 respect, a "LISTA n/14" note with a friend's joke, the save keeps the
real date. Phase 1 ticks the nine wide-hour lines; the five narrow ones (the dawn bar, the empty
square at 2:00, the 3 a.m. kebab, the club street at night, the cinema) wait for Phase 2's
off-hours card, which offers the jump to the line's hour.

## Phases

1. **Foundations (this PR):** story_arc, the napkin's nine lines, the clock hold.
2. **On screen** (after the phone hub and QUESTS PRs merge): the LISTA page, the buy and
   off-hours cards, the QUESTS story section, the phone slot.
3. **The flow:** the CO DALEJ card, the call queue (one friend per 5 min, 90 s quiet after a
   chapter), the near-closing rule, the gold star.
4. **The city answers:** radio and passer-by lines after chapter 1, the 7/7 end card "EKIPA W
   KOMPLECIE", the napkin's 14/14 ("No. Jesteś stąd" and a paint), the napkin hand-over at the
   kebab buy (a hook asked of the Tajny klient thread).
