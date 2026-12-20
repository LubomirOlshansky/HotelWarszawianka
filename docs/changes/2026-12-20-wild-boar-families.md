- Wild boars in the city: at dusk and night a sow and her striped piglets wander the park paths (Ogród Saski, Krasińskich, Park Praski, Rydza-Śmigłego, the river parks and more). The little ones trail after mum, one always lags and sprints to catch up, walkers step aside, and a honk or a car coming at them sends the whole family trotting off. Nobody gets hurt.

## Backlog
- found: no "stop and film" pose for walkers yet (people thread builds it next to startle/leap)
- found: boars don't cross streets yet; traffic stopping for a crossing family is slice 2 (after the traffic thread's current work)
- found: the boar is the squat dog shape scaled and coloured (no tusks or stripes); a real boar shape needs a fifth slot in the dog family (actor.gdshader shape 4 from CUSTOM3)

## Roadmap
- added: "City life: wild boar families in the parks (slice 1)"

## Evidence
- Plan and review: Astra 6.3 plan v1 + Opus review v1 (project files codex/2026-12-20-boars). Owner: city life domain (city-ai.md), drawn through city_life.gd `set_wild` (+0 draw items of its own), walkers through pedestrians.gd `startle`/`leap`, sounds through Sfx.SHOTS, lines through dialogue.json `dziki`, quality through tiers.gd `boars`, flags through dev_flags.gd.
- Audit items (PR #1788): boars only take Dogs rows from the last full write's dogs on, the box is the dogs' and the boars' merged (or the boars' alone), an empty list hides the node when no dogs are left; drawing reuses one list per family; an unseen family leaves while the player flies or the guide holds the city, and none starts meanwhile; nothing is saved, no reward, no physics (a hop never touches the car). check_dziki covers all of it; check_tiers pins the caps; boar_grunt.wav (31796 B) and boar_squeal.wav (22976 B) regenerate byte for byte from tools/make_sfx.py.

## Decisions
- none: the boars riding the dog MultiMesh's spare rows is this feature's choice, not a cross-system pattern.
