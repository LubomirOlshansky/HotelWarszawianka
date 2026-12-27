- At Mirek's you can now pin one thing you can't afford yet. After every payment the money shows how close you are ("Bolonez 180/300"), and the game tells you once when you have enough.

## Backlog
- fixed: Mirek's shop had a dead button on everything too dear ("BRAKUJE 70 ZŁ"). It now pins the thing as the goal, and what is missing is its second line. On one line a 4,000 zł car's button would have pushed the panel wider on a 667 pt phone (guard: `check_hud`). Guards: `check_garage` (pin, pay, reach, buy, reload, goals that stop existing).
- found and fixed by playing it: the "saved up" message was pushed off by a First Steps reward after 1.8 s and never came back. It now counts as told only after standing 2 s (guard: `check_garage`).
- found: a three-digit respect touches the right edge of the wallet's plate.
- found: "win the drag" on the Bawarka's tile runs over its edge in English on a 667 pt phone.
- found: "BUY … · LEVEL" on dear tuning parts and cars still pushes Mirek's panel a little wider on phones up to 844 pt wide.
