- Circle Back on floor 38 reads better on phones: sharper text, a cleaner lobby that keeps your colleague and chair in view, and bigger buttons.
- The race screen shows one message line at a time, with hazards first, and the countdown no longer hides the HR caption.
- Spilled coffee, trays and envelopes now show on the floor, with a warning before you hit them.
- Weaker phones get a lighter office (no shadows, simpler skyline) so the race runs smoother.
- New pause menu with a Nitro guide, and clearer result cards with your time, best lap, bonus and earnings.
- Rival bots in Circle Back race smarter: they follow real racing lines, overtake and defend, recover from spins and bump into each other far less.
- Pick your rivals' level in the lobby: Stażysta (Intern), Specjalista (Specialist) or Dyrektor (Director). Pay stays the same, and each level keeps its own Promotion List.

## Backlog
- fixed: Circle Back hazards (trays, envelopes, wet floor) were in the race but never drawn
- fixed: the second nitro cell never filled; after-hours Trial and Leaderboard shared one tap area; the stunt toast showed on a crash
- fixed: menu shots fired before the art loaded (grey lobby in captures)
- found: Low/Medium floor-38 profile needs phone benches on A56 and Nothing before 3D is offered on those tiers

## Roadmap
- added: "Circle Back: phone benches of the Low/Medium floor profile and a six-person level check"

## Decisions
- ADR-0046
- none: bots v2, the levels and their saves are floor 38's own feature inside its owners (race.gd, cup_rules.gd, chair_race.gd records via wallet.record); no cross-system pattern
