- Fly straight to DESKA after finishing the tow.
- An accepted drag rematch resumes at the starting line with its stake after reopening the game.

## Backlog

- fixed: R2 airborne tow handoff. The activity director uses the chapter's flight permission for both the result card and the PLAY press. The tow and chair checks use Main's production gate registration.
- fixed: R2 drag rematch. Accepting REMATCH saves the stake and run mark together. The countdown still resumes after a late landing, even after a first false start. Winning, quitting or reaching a void result clears the checkpoint. A void result makes any payout earned by the prior loss available once.
- fixed: R2 save recovery. Invalid job counts or a malformed rematch checkpoint trigger backup recovery before loading, including for legacy saves.
- fixed: The Tajny check keeps its analytics counter in memory and isolates and removes its receipt fixtures.

## Roadmap

- ticked: none

## Decisions
- none: the fixes reuse the activity director's flight permission and the wallet's save and backup recovery; no new owner or pattern.
