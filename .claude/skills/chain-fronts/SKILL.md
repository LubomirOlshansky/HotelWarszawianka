---
name: chain-fronts
description: "Puts every store of one parody shop chain (BIEDRONIX, FROGS, MIDL, ROSOMAK, HEJ BEJBE...) into its real buildings: a photo card per store, the host's drawn wall and glass, a big readable sign, standalone stores built whole, day and night sheets, checks. Use when asked to place, fix or restyle a chain's stores, or to do 'the next chain' after the Biedronka pilot."
---

# Chain fronts

The workflow worked out on the BIEDRONIX pilot (F, 12-13 Dec 2026). Use it for every chain so it is
not reinvented and not done badly (F: "so we don't think it up each time and it isn't crap"). One
chain per thread. The study runs on the branch with `--front-study=<chain>`; nothing goes into the
city until F has seen the sheets and the map freeze (if any) is lifted.

## F's rules (do not relitigate)

- Fronts are built INTO the host: on the wall the game draws (not the OSM outline), the sign at the
  top of the host's own ground-floor glass, never mid-window, never on the pavement or bike path.
- The sign must be BIG enough to notice while driving: a 1.2 m sign box, letters ~0.13 m a pixel, capitals at least 0.35 m, the
  chain's mark on a round badge that stands out above and below it. From behind the car a flat board is edge-on, so each store also gets a
  lit cube or blade sign out over the pavement.
- Look at each real store first (photos), then fit it individually. Standalone stores are built
  whole and, where photos are clear, modelled to look like the real building.
- Parody only: our name, our mark. Colours may echo the real chain (F: "at our scale nobody will
  mind"), but never the real logo shape. Never an animal/mark another real chain uses (an ant is
  the DIY chain Mrówka). Name, mark and colours live in `game/data/chains.json` (warsaw-tone).
- No striped awnings ("Spanish, not Warsaw"); plain one-colour ones only. Think day AND night: at
  night the sign face, badge and cube are lit just enough to keep their colour (front_kit.gd
  SIGN_FACE; a full glow washes white, no glow goes mud brown), the word and the mark glow over them.

## Steps

1. **Catalogue.** Check the chain's row in `game/data/chains.json` (name, `fascia` = box colour,
   `tube` = word/mark colour, a note on its mark) and its aliases in `tools/chain_aliases.json`.
   A new mark is a function in `game/scripts/front_kit.gd` like `_butterfly` (boxes only, ~10
   boxes), picked by chain.
2. **Stores + photos.** `python3 -I tools/front_chain_cards.py --chain=ID --photos` (env
   MAPILLARY_TOKEN). Photos land in gitignored `refs/shops/ID/` (never in project files, PRs or
   posts if they are Street View; Mapillary may be shown to F). Street View only to fill gaps (env
   GOOGLE_STREETVIEW_KEY, metadata `source=outdoor`, copyright must say Google, cap 300/day).
3. **Cards.** Look at every store's photos and write one line each into
   `game/data/chain_cards/ID.json` (`real`: built-in or standalone, sign style, foil, what the
   building is) plus `fit` overrides (`pavilion`, `foil`, `model`). Big chains (FROGS ~180): split
   the stores into batches of ~25 and give each batch to a Sonnet worker that only reads photos
   and returns the lines; the main session merges and spot-checks 5.
4. **Place.** `python3 -I tools/front_chain_cards.py --chain=ID --merge`, then
   `python3 -I tools/front_slots.py --study-slots=game/data/front_study.json --out=DIR`,
   `godot --headless --path game --script res://tools/front_walls.gd -- --slots=DIR/slots.json --out=DIR/walls.json`,
   `python3 -I tools/front_slots.py --drawn=DIR/walls.json --study=game/data/front_study.json`.
   Read the drawn kinds: `arcade` gets the sign on the arcade's outer face, `none` needs a look.
5. **Standalone stores.** The generic pavilion (glass front, entrance canopy, parapet band, parking
   + trolleys when >= 9 m to the road). Where photos are clear, a model function like
   `_podium_canopy` (Niemcewicza 26) selected by `fit.model`; the data's "standalone" is often
   wrong (an office arcade, a block's podium): trust the photo.
6. **Shots.** From the lane first (Behind, both ways, day and night). Then, prebuilt city, a stop per store (target 4 m out from the drawn wall, yaw =
   atan2(nx, nz) + 25 deg, pitch -35, size 24, 40 for standalone), day and night. Sheets: all
   stores day, all night, close-ups day|night of the standalone ones and three built-in, and for a
   modelled store the Mapillary photo beside the game shot.
7. **Check + report.** `python3 -I tools/front_slots.py --check=game/data/front_study.json
   --variant=ID --walls=FRESH` (Q1-Q6). Post the sheets to F with counts: placed, standalone,
   skipped (and why). F's choices (colours, mark) go in `chains.json` and this skill if general.
8. **Into the city** (after F's OK, one PR, audit GO: map/bakes): the chain front rows become baked
   wall slots read by the city's storefronts, both city paths, phone bench, change note.

## Order after the pilot (F, 13 Dec 2026)

BIEDRONIX (pilot) -> FROGS (Żabka, ~180 stores, all identical today: the big one) -> MIDL (Lidl, 3)
-> ROSOMAK (Rossmann, 30) -> HEJ BEJBE (Hebe, 4). Counts: tools/front_chain_cards.py prints them.
