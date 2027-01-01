- After the first kebab, the choice "WHAT NEXT?" no longer picks the boars for you when your thumb is still on the gas. The buttons light up once you have let go for a moment.
- The boars’ line fits its card on small phones.

## Backlog
- fixed: the choice opens over the driving with "LET'S DRIVE" under the GAS pedal, so a tapped pedal started the boar round and the story was never seen (acceptance play, 1 January)

## Evidence
- Owner: `delivery_choice.gd`. A press counts only if it began after 1 s without one; a press that comes too soon starts the wait again, and letting it go late picks nothing. Touch, mouse, pad and keys.
- Guard: `check_tajny.gd` taps on as the choice opens, lets go late, then picks; and measures both cards' lines in both languages.
- `tools/opening_play.py` looks at the choice for a second and a half before it presses, as a player does.
