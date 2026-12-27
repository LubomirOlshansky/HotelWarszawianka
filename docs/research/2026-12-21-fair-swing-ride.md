# Research: riding the Jarmark chair swing tower (2026-12-21)

For F's ask of 21 Dec: drive up to the fair's chair swing tower, sit in, see the city from a seat
that spins and rises, and get out. Plan: `docs/plans/2026-12-21-fair-swing-ride.md`.

## 1. Question

- **Player problem:** the Jarmark's 38 m swing tower spins in front of the player, but it is only
  scenery; players can't feel the ride the viral reel showed (F's phone video, Nov 2026).
- **What we have:** the tower's still parts (`landmarks/jarmark.gd` `_jm_tower`, JM_TOWER) and its
  turning carrier in one shader-driven mesh (`jarmark_rides.gd` + `shaders/jarmark_rides.gdshader`,
  150 s cycle: 20 s load, 30 s up, 70 s top, 30 s down, round at 1.05 rad/s). The game camera is
  orthographic, 500 m back; there is no first-person camera in play (only promo `--persp`).
- **Limits:** a phone at 60 fps (draw calls, not triangles), short sessions, one developer team of
  agents, Warsaw humour, a city built to be seen from above.
- **A good answer decides:** how you get on and off, what camera you see through, how long the
  ride lasts, how not to make phone players sick, and whether it pays or rewards anything.

## 2. What others do

- **GTA V, Del Perro Pier** (Ferris wheel, roller coaster): walk to the gate, one prompt, the fare
  is taken, you are boarded, the ride runs and you are put back on the boardwalk. The wheel lets
  you switch between first-person and a cinematic outside camera; the coaster locks the camera.
  No minigame; the view is the reward.
- **Planet Coaster / RollerCoaster Tycoon ride cams:** the on-ride camera is a loved feature;
  players keep asking for a guest's-eye seat view, and complain when the cam's field of view is
  narrow ("it feels like crashing into the supports").
- **Open-world viewpoints** (Spider-Man's skyline photo spots, observation decks, cable cars):
  the city itself is the payoff; a photo moment at the top is the usual small reward.
- **VR comfort guidance** (Meta's locomotion guide, VR sickness reviews): smooth and predictable
  speed changes, a level horizon (no roll), a fixed "rest frame" in view (a cockpit; here the
  chair's chains and bar), a soft vignette at peak motion, height changes gradual. Turning is the
  worst axis for sickness; faster turning is worse.

## 3. What worked and what failed

- One prompt in, automatic out (GTA) works: no fuss, no lost car. Players do want to leave early
  in any ride (inference; GTA's own rule not documented): always show a get-out button.
- A choice of seat view and outside view is part of the fun (GTA wheel, coaster sims).
- A narrow field of view on a ride feels bad (Planet Coaster forum); a wide one helps, with a
  vignette only at the fastest spin (VR reviews disagree on FOV; a phone is not VR, so keep wide).
- No source gives a safe turn speed for a flat screen; tune on the phone. The real ride turns
  about every 6 s (1.05 rad/s); a seat camera that yaws with the chair at that rate should be
  softened (look direction lags or is player-held), never rolled.

## 4. What fits us

| Option | What the player feels | Cost | Risk |
| --- | --- | --- | --- |
| A. Outside ride cam only: car parks, a perspective camera orbits the rising chair from 15 m out | the spin and the city from 20-26 m, safe on the stomach | ~1.5 agent-days | low; weaker "I'm in the chair" feeling |
| B. Seat cam + outside cam swap, get on/off from the car, one short ride (~45-60 s) | F's reel feeling: legs over Plac Defilad, the Palace turning past | ~3-4 agent-days | perspective view of a city built from above (roofs, far plane, sector streaming), sickness |
| C. B plus extras: a photo at the top, KEBAB FM line, a QUESTS collectable, ticket price | a small activity | +1.5-2 days | scope creep for a fun moment |

## 5. Recommendation

**B**, with C's photo-at-the-top only if the photo mode already exists. It is exactly F's ask,
GTA-proven in shape (one prompt, auto-board, auto-return, view swap), and the comfort rules (level
horizon, chair bar in view, eased start and stop, wide FOV, early exit) are cheap to build in.

## 6. Sources

- allthings.how, "GTA 5: how to ride the Ferris wheel and roller coaster" (guide, read Dec 2026): prompt, fare, auto-board, view switch on the wheel.
- forums.frontier.co.uk thread 491757 (Planet Coaster, undated): players ask for a guest-eye ride cam; narrow FOV complaint.
- developers.meta.com/horizon/design/locomotion-comfort-usability (Meta, undated): brief accelerations, gradual height change, vignettes, steady frame rate.
- arxiv.org/pdf/2006.15432 (VR sickness review, 2020): FOV restriction helps but costs immersion; rest frames help.
- scholarworks.sjsu.edu/faculty_rsca/1736 (AIAA 2020): rotation causes sickness at lower thresholds than translation.
- link.springer.com/article/10.1007/s10055-023-00909-6 (2023): faster motion (1 Hz vs 0.5 Hz) raised sickness scores.
- gamedeveloper.com, "Making Insomniac's Spider-Man" (2018): big arcs to show the far city; landmark photo spots.

Gaps: no primary dev talk on a fairground ride cam was found; Yakuza, Saints Row and Sleeping
Dogs rides were not researched.
