- Police roadblocks leave a way through, street shouts show again, and a long drive can bring a hazards van sooner. Ambulance and fire engine icons are gone from the screen edge. Their sirens and warnings still tell you when they’re coming.

## Backlog
- fixed: F01, street reactions at fixed world points now show where they happened
- fixed: F02, a new long driving leg brings the hazards van forward on the scene timer
- fixed: CH-02 and CH-10, ending a race or reusing a driver clears its avoidance timers
- fixed: CH-03 and CH-12, a chase requires an eligible pursuer and cannot pay out after losing its last pursuer
- fixed: CH-04 and CH-11, a V roadblock needs 4 m of clearance and both cars, with a single blocker on narrow roads
- fixed: CH-05, a chaser needs sight to pull over a stopped player
- fixed: CH-08, two patrols seeing the player in the same tick can raise the chase by only one level
- fixed: CH-18, the search log shows the escape distance for the current chase
- fixed: F's request to remove the ambulance and fire engine edge icons
- fixed: R01-R09, R11-R13 of the gpt-6.3-astra review of this PR (a roadblock on top of a blocker, no blocker where it leaves no way through, the van on job and ride routes, short-range police sight, a far substitute patrol paying an escape, a rival's defensive move surviving the race)
- found: R10, a police raid called during a lizak stop leaves chasers engaged with no chase (next PR, 0b)
- found: N01, an empty --crash flag forces a scene at startup; F03, CH-01, CH-06, CH-09, CH-07 (plan phase 1, PR 0b)

## Roadmap
- added: "Chases and a living street: phases 1-6 (docs/design/chases-and-living-street.md)"

## Decisions
- ADR-0039
