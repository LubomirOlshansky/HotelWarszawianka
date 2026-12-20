- Friends call you again even when you leave the 112 dispatcher's calls unanswered.

## Backlog

- fixed: release gate 19 Dec, `calls-soak` found 0 friend calls in 15 hands-off minutes on both build 21 candidates. Since the rescue line moved into the call card (#1498, 11 Dec), each unanswered dispatcher call counted as the player turning a friend down: the refusal streak grew the call gap 150 → 300 → 600 s and restarted it on every ring-out, so after the second dispatcher call (384 s) no friend could ring before 984 s. The dispatcher now rings as its own line (`CallOrigin.LINE`): it still spaces the next call, but it never adds to or clears the friends' refusal streak. Guards: check_hud `_check_call_origin` (LINE leaves the streak), check_rescue_play C (the dispatcher rings as LINE), verify `calls-soak`.
- found: the kit's call buttons now come from one constant (`Activity.CALL_BUTTONS`); the rescue check's fake HUD had a different default (ODRZUĆ) from the real one (NIE TERAZ).

## Roadmap

- added: "Calls: the 112 line never slows friends' calls"
