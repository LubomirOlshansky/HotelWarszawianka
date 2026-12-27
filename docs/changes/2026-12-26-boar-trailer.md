## Backlog
- found: "Boars to the zoo" tows the zoo's trailer behind the player's own car now, not a lent truck (F 2026-12-26); still closed to players until the Samsung A56 reading (`FOR_ALL` in boar_rush.gd)
- found: next, after F has driven it: the two-picture choice after the first kebab, Kebabulo or the boars (docs/plans/2026-12-26-boar-roundup.md, "The trailer and the choice")
- found: the trailer has no body of its own, so traffic and people can stand in it for a moment; it only goes round what it meets itself
- found: four jokes stand between the boar groups by the Palace (a boar dragging a dog owner, a city guard and a piglet, a bullfight, a wedding photo); their boars count but are not on the map
- found: a hard turn (12 m/s² sideways) throws up to three boars off the trailer; they run after it and jump back in when it slows down, after 9 s they give up and sit there
- found: next (F 2026-12-26), a helicopter finish for the boars: Ogród Saski is the nearest park, 790 m from the Palace, about 29 s with a load on the rope; not built
- fixed: with the trailer on, the garage's tyres and the car's own handling no longer count (`tow_top` in car.gd): every car corners like the plain hatch, so boars fall as easily for everyone and records compare
- fixed: CI step `offerpairs-runs` failed now and then with "Initializing already initialized RID": `speaker_lift.gd` loaded its meshes on a worker thread in headless runs too; it now asks `threaded_art.gd` `on_worker` first, and `check_speaker_lift` asserts it
