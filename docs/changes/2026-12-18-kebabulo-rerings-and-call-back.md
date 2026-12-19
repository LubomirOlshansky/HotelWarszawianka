- Kebabulo calls again if you miss his invitation. You can call him back from the SMS at the top of STORY.

## Backlog

- fixed: Kebabulo re-rings up to twice at 90 eligible seconds and keeps one chapter badge across restarts.
- fixed: QUESTS CALL and STORY CALL BACK show the ringing phone and wait for an answer.
- fixed: a callback from the missed-call inbox to a story friend is player-placed too (no timeout, no refusal streak, no `tajny_no`); RETRY, RESUME and replay CALLs keep their quiet offer and their own refusal hooks (Opus review S2).
- found: a player-placed ring has no timeout, so an ignored one keeps the slot and HELI locked until a tap; watch on the phone, add a silent close after ~60 s if testers leave it ringing.
- found: player rings now run main's `rang` hook (first10 `friend_rang`, missions `put_off`) like automatic ones.
- fixed: check_trend_job expected a player-placed inbox callback to clear the automatic refusal streak; it now holds the plan rule (player rings neither add nor clear it), as check_hud and check_call_cards do.

## Roadmap

- added: "Opening and story: Kebabulo re-rings and STORY callback"

## Decisions

- ADR-0027
