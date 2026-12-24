# The UI kit: one look for every screen

F, 2026-11-19: "work on the colors of interface to be same, maybe add some design system to make
the game feel like one game, no different elements, one style." Visual sheet with the audit and
the before/after mocks: https://claude.ai/artifact/NgjMk7bJM4KyWhVkRQHWnq

The kit is `game/scripts/ui_kit.gd`. The ratchet is `tools/check_ui_kit.py` (verify step
`uikit`). The owner row is in `docs/architecture/extending.md`.

## 1. What was there (main 7b2e972, 2026-11-19)

Most screens already used one recipe: the settings card (hud.gd `_panel_box`, loop 2e). It was a
near-black violet card at 94 %, a thin light edge, cream text and a gold accent. Eight scripts
kept their own copy of those colours, though, and the edges had drifted:

- 129 different hex colours across 11 UI scripts, with two golds (`#ffd23f` and `#f0b429`) and
  three reds (`#ff4f6d`, `#ff5a5a` and `#ff3b3b`).
- Ten corner sizes, from 3 to 20 pt.
- The garage title was blue. The quests screen marked a chosen row in crimson on one tab and in
  gold on the next. "CALL MATI" was a red outline, which elsewhere means quit.
- The end card's title was in sentence case while Settings used capitals, and its only button
  was a ghost outline.
- The title screen had cyan, square-cornered buttons of its own.
- The HUD's pills, chips and call view each drew their own box.

## 2. The tokens

| Token | Value | Job |
| --- | --- | --- |
| `CARD` | `#120f1a` at 94 % | every card and panel |
| `RAISED` | `#1e1a28` | buttons, rows and tiles inside a card |
| `GLASS` | `#120f1a` at 34 %, edge white 42 % | only controls over the road (pedals, steering, map zoom) |
| `EDGE` / `EDGE_STRONG` | white 16 % / 30 % | a card's or button's border; strong on hover |
| `INK` | `#fbf7ee` | main text |
| `SUB` | `#c9c2d8` | second lines and descriptions |
| `FAINT` | `#8e879e` | keys in a key/value list, disabled |
| `GOLD` | `#ffd23f` | the one gold: main buttons, chosen tabs, toggles and rows, card titles, labels |
| `GOLD_TINT` | gold at 22 % | the fill under a gold edge (chosen) |
| `ON_GOLD` | `#1a1622` | text on a gold fill |
| `ALERT` | `#ff4f6d` | NEW, quit, wrong way, a rescue |
| `GO` | `#5fd38a` | won, delivered, safe, hidden |
| `POLICE` | `#3d7bff` | police and the chase |
| `HEAT` | `#ffb020` | timers, hot food |
| `NEON_PINK` | `#ff4fd8` | brand: KEBAB FM, stars and respect, portrait rings, the title's glow |
| `NEON_CYAN` | `#5fd4ff` | brand: the title's lines, photo mode's frame, sliders |

The type sizes, in points, are `T_BANNER` 44, `T_CLOCK` 22, `T_HINT` 18 for moving tickers,
`T_TITLE` 17, `T_BODY` 15,
`T_SUB` 13, `T_LABEL` 13 and `T_FINE` 11 (tile captions and test cards only). These are hud.gd's scale from loop 2e, now named in the kit.

There are three corner sizes: `R_SMALL` 6 for chips, tiles and rows, `R_CARD` 12 for cards and
buttons, and a pill for round things. Spacing steps are 4, 8, 12, 16 and 24 pt. A card's padding
is 12, and a touch target is at least 44 pt.

## 3. Rules

1. Gold means you can press this or this is chosen. It is never a decoration.
2. Meaning colours (`ALERT`, `GO`, `POLICE`, `HEAT`) appear only when the colour says something.
   The neon pair is the brand and is never a button.
3. Button kinds:
   - PRIMARY: a gold fill with `ON_GOLD` words. At most one per card, for the main action.
   - SECONDARY: `RAISED` with `EDGE`.
   - SELECTED: `GOLD_TINT` under a gold edge, for tabs, toggles and chosen rows.
   - DANGER: `ALERT` words and edge, for quit and give up.
4. Button words are in capitals. Card and screen titles are gold capitals at `T_TITLE`. Item names
   (a quest or a paint) are ink at `T_BODY` in normal case. Labels over a group are gold capitals
   at `T_LABEL`.
5. The game uses one UI font, today's default. The slanted heavy cut is only for the logo and big
   banners.
6. The 3D city, neon signs, map art and pin colours are not the kit's concern. It covers only the
   interface on top.

## 4. In code

- Read a token as a constant (`UiKit.GOLD`).
- Make a style with a builder: `card`, `row`, `chip`, `pill`, `glass`, `button_boxes` or
  `style_button(b, Kind.PRIMARY, pt)`.
- Dress a label with `style_label(l, "title", pt)`.
- `UiKit.theme(pt)` builds a Godot Theme from the same tokens for the root window, so a plain
  Button is already a SECONDARY kit button.
- A script may keep a local alias (`const INK := UiKit.INK`) so its code reads short.
- A new colour that is not a token means the kit is missing one. Add it to `ui_kit.gd` and to the
  table above in the same PR.

## 5. Rollout

| Step | What | State |
| --- | --- | --- |
| 1 | `ui_kit.gd`, the ratchet. hud.gd, settings, notebook, photo mode, bubbles, quests and the map alias their copies to the kit (same values, no visible change) | #952 |
| 1b | The Theme on the root window (hud.gd `_ready`); settings, notebook, photo mode and bubbles drawn with the builders: the settings card loses its gold rail, button words in capitals, the photo shutter is gold, bubbles and photo plates take the kit's corners | #952 |
| 2 | The HUD: chips and the context button in capitals with the kit's corners and strong edge, pressed in gold tint; the race call to action a card with the gold edge (the rival's colour only round the flag); the radio ticker's rail the brand pink; the wallet's money gold; one gold, one red, one green (QUESTION_GOLD, LENS_RED, HIDE_GREEN, LEAD_INK on the kit) | steps 2-4 PR |
| 3 | Map and quests: one gold and one red; QUESTS, TRACK and the tracked NEXT the gold PRIMARY; the map's plates and the legend the kit card (no gold rail); every chosen row gold on every tab, chosen tabs SELECTED; CALL MATI a SECONDARY, quit DANGER | steps 2-4 PR |
| 4 | Every HUD card: gold capital title, its first button the one gold PRIMARY (not for stacked equal answers); garage title gold, its tabs and tiles on the kit; title screen buttons kit buttons (language chosen = SELECTED, START OVER = DANGER), loading bar the brand neon; club and shisha lounge panels the kit card. Police balloon left for later (portrait art) | steps 2-4 PR |

F decided on 2026-11-19 that the plates over the full map use the dark card too, the legend
included, so there is no paper variant.

## 6. Design system v2, "Night ticket" (F 2026-12-13)

The plan, mock-ups and two Astra critique rounds are on F's plan page (the interface plan
artifact) and in the project files under `ui-redesign/`. In short: hierarchy first, then text
size, then behaviour, then identity. The November colours stay. Phase 1 adds these tokens and the
font before any screen moves onto them. Each screen's own PR then swaps its literals and sizes.

| Token | Value | Job |
| --- | --- | --- |
| `ALERT_TEXT` | `#ff8094` | alert words on a card (the saturated `ALERT` stays for fills and icons) |
| `POLICE_TEXT` | `#8fb0ff` | police words on a card |
| `ON_ALERT` | `#1a1622` | text on an `ALERT` fill: dark ink, never white |
| `RAIL` / `CUT` | 2 pt / 9 pt | the ticket: a pink to cyan rail on top and one clipped corner, only on mission, call, offer and reward cards |
| `NAV_TIP` | `#ffbf47` | the turn tip at a street entrance |
| `NAV_CAR` | `#ff4f6d` | the car's arrow on the minimap |
| `PAPER` / `PAPER_LINE` / `PAPER_INK` / `PAPER_SUB` | see `ui_kit.gd` | COLLECTION's notebook page: the paper, its ruled lines, ink and faded ink (22 Dec); no other menu is on paper |
| `STAMPS` | five inks | the rubber stamps on that page, one ink a chapter |

The route's `NAV_AMBER` `#ffb83e`, `NAV_OUTLINE` `#211b29` and `NAV_WHITE` come with the
navigation PR (#1566), which owns them.

Type in points: `T_META` 14 is the floor for any reading text. `T_LABEL` 13 is for caps
labels of one to three words; `T_FINE` 11 only for a tile's caption where 13 has no room. `T_NAME` 17 is for item and place names, `T_HINT` 18 for anything
read while driving, `T_SCREEN` 20 for screen titles and `T_SPEED` 26 for the speed.

Geometry in points: `HIT_MIN` 44 is the smallest hit area, a button is `BUTTON_H` 48 and the one
main action is `PRIMARY_H` 52.

Layout rules in v2 (F 18 Dec, after the build 21 playtest):

- A screen that is a menu of actions (the phone's home, Pause) is one page on every supported phone
  (iPhone 11 landscape, 393 pt safe height, and up): its main buttons are always in view, never
  behind a scroll. When rows crowd it, the screen gives way in a fixed order it owns (the phone:
  lower app tiles down to `HIT_MIN`, a shorter SMS, the home bar (a tap outside, the phone button
  and Back replace it), another friend's missed call folding into a CALL BACK chip in the title's
  place, a one-line SMS, and last the next suggestion; work under way never gives way). Under the
  STORY ticket there is one row: work under way, or else the next suggestion (Kebabulo plan E);
  the chapter's own missed call is a mark on the STORY kicker. Supported down to the 339 pt mini. Long reading (a call's words, How to Play) may scroll; actions may not.
  A give-way step is taken only for want of room, and a continuous step (tile height) takes back
  what a later whole-line step freed, so no room is left empty. `check_phone_hub` `_one_page`
  asserts both.
- A layout decision that reads minimum sizes (fit, give way, clamp) calls `UiKit.layout_now(top)`
  first. Godot sorts containers on a deferred call and a wrapped Label reshapes only when asked, so
  measured right after building, wrapped text reports the height of a narrower box (the phone's SMS
  read 3 lines where 2 fit).
- A button in a row (a card's TAKE and NOT NOW) keeps the share of the row the row gives it while
  its words change: relabelling one (a countdown) lays the row out again, so it never falls back to
  its minimum. `check_hud` `_check_order_take` asserts it through a countdown and a stop-start.
- The D-pad moves along a row of tiles by explicit neighbours, not the nearest edge.

Colour rules in v2:

- Solid gold is the one primary action in the current decision. A gold outline or tint marks the
  selected object, row or tab. Titles, money, prices and distances are ink.
- Amber with the dark casing is navigation only.
- A meaning colour always comes with a symbol: ! alert, ✓ done, ◆ police, ⏱ heat.
- Text never sits on glass over the city. Navigation's outlined street names are the one
  exception (F rejected a plate, 13 Dec).

The UI font is IBM Plex Sans (OFL) in `game/fonts/ui/` with its licence. It has every Polish and
Ukrainian letter. Read it with `UiKit.font_for(weight)` and measure text only with
`UiKit.measure_text`, so a layout measures what it draws. It must stay out of `addons/`, because
`addons/autopilot` is left out of every export. Pixelify Sans is planned only for short caps
titles and the big speed number, never for numbers inside text (its 5 reads as S).
`tools/check_ui_kit.py` checks the tokens, the font files, licence, import, letters and export
filter.

The ticket is drawn by `UiKit.draw_ticket_v3(ci, size, pt, rail, fill)` from the card's own draw
callback. The title screen (title.gd `_draw_card`) is the first user: the reel logo, a tip card
with the topic's picture (tips.json `kind`, `icon`), and one bar that fills while the city loads
and turns into the gold button.
