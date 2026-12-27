- Five missions now invite you with a small moving picture, one line that says what you'll do, the pay and one button that starts them at once: the footballer on his sofa, the cow for the music video, the secret kebab customer, the club door on Smolna and the office chair race. No phone call to answer first.

## Backlog
- fixed: a quest rang as an unknown caller's phone call and asked twice (answer, then accept) before it started
- found: the other missions still ring as a plain call; their pictures are drawn (one for each mission), their short films and words are not in the game yet
- found: the small one-off jobs (a kebab order, a ride) have no card of this kind

## Evidence
`check_call_cards.gd` puts each invite on four screens in 64 HUD states, in Polish and English and at the large text size; `check_tajny.gd`, `check_chair_race.gd`, `check_rave.gd` and `check_activity.gd` start the missions with one press.
