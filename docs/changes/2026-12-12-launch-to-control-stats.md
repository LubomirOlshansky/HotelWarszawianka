- Behind the scenes, the game now measures how long it takes to get you driving when anonymous stats are on.

## Backlog
- fixed: Launch stats now separate loading, the title, the opening flight and the first driving action. A later opt-in no longer counts turning stats off as a crash.
- found: Exits before analytics setup still need a comparison with observed cold starts on the phone.
- found: A held driving key or gamepad stick can move the car during the opening flight while the touch controls are hidden.

- found: store privacy answers do not change: these are still anonymous app-activity analytics with the same random install ID, no personal data and no tracking. The privacy page (EN+PL) names the new measures and goes live with this merge (site.yml deploys on push to main when docs/privacy.md changes), before any store build sends them.

## Decisions
- none: PlayStats already owns analytics; the launch counter and events stay inside it, and the title and HUD only report timing and input through signals (no new cross-system pattern).
