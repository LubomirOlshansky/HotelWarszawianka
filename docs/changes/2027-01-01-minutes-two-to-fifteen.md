- On the way to Kemal a car with somebody's dinner on its roof now always turns up, and another street scene waits on the way to the Palm. If you choose "Just drive", Kebabulo rings once instead of three times and passengers turn up sooner. After the boar round-up your car stands in Świętokrzyska, ready to go.

## Backlog
- fixed: no street scene for minutes on the two drives of Kebabulo's chapter; the first big one needs 35 to 65 seconds of driving and could miss both (acceptance play, 1 January)
- fixed: a ride request that found no passenger near the car cost the whole wait of 75 to 120 s again
- fixed: after the boar round-up the car stood among the Palace's wings, 155 m from the nearest street
- fixed: "Just drive" was followed by Kebabulo's card after 10 s and twice more
- fixed: "Tap the camera to change view" stayed up for minutes and held the other driving hints back
- fixed: Mirek's card came a second after Kebabulo's; "NEXT · Call Kebabulo" looked like a button; the bar under SECRET CUSTOMER didn't say that it is the kebab's warmth

## Evidence
- `crash_scenes.gd` `promise(kinds, on_seen)`: a mission asks the group `street_scenes` for one of some small scenes. The beat, the quiet times and the placement rules still hold; only the clock of small scenes is skipped until the player has seen one. `tajny_klient.gd` asks after the 300 m dare (or 400 m), 55 s into the way to the Palm, and on "Just drive".
- `pacing.json` `rides.try_again` 8 s is new. No other wait changed: `offer_gap` 75 to 120, `first_offer` 120, `story.rering` 90 stay. After "Just drive" `tajny_klient.gd` `drive_picked` leaves one of the two later calls and frees the orders and the rides at once.
- `boar_rush.json` `exit`, `exit_toward`: the lane where every end of the round leaves the car.
- Played from the title in the real game: the roof car stood on Emilii Plater in 4 of 4 drives to Kemal, the sofa carriers on Aleje Jerozolimskie in the one drive to the Palm with the final code; after the boars and OK the car stood in Świętokrzyska and drove straight on to Kemal; after "Just drive" one call, about 90 s later.
- Guards: `check_street_skits.gd` (a promise), `check_tajny.gd` (the dare's scene, "Just drive"), `check_rides.gd` (an empty draw), `check_target_route.gd` (the exit stands in a lane, along it), `check_boar_rush.gd`, `check_hints.gd` (the camera tip's 15 s), `check_garage.gd` (Mirek lets another card rest), `check_phone_hub.gd`.
- Crooked check of five pictures, day and night: its findings (hedges black at night, parked cars pushed into each other on Świętokrzyska, loose tram wires, the back of a bus shelter) are all on main already and went to the city's list.
