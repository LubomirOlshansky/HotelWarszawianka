- Behind the scenes, the game now measures how long it takes to get you driving when anonymous stats are on.

## Backlog
- fixed: Launch stats now separate loading, the title, the opening flight and the first driving action. A later opt-in no longer counts turning stats off as a crash.
- found: Exits before analytics setup still need a comparison with observed cold starts on the phone.
- found: A held driving key or gamepad stick can move the car during the opening flight while the touch controls are hidden.

## Decisions
- none: PlayStats owns the launch counter and events. The title and HUD report timing and input through signals.
