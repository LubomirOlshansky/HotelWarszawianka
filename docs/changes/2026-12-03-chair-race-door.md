- The office-chair race is in the city: park at the staff door at the back of the Spire, off Łucka, say hello to Pan Zenek at the desk and take the lift to floor 45. Three paid races a day (the first pays double), a coffee fund once a visit, a bonus for each league's first win, three leagues that open as you win, and your best lap and race kept, with the gain shown on the payslip.

## Backlog
- fixed: the office-chair race could only be started from the DEV page; the Spire's staff door (a ring on the service drive off Łucka, a dressed door with a lit sign, a map mark) now leads to a lobby, the race, a payslip and back to the car (chair-race.md 13.9)
- fixed: the office-chair race's pay was unspecified (critique-2 item 18): a slot of the day's three is used at GO, a quit pays nothing and uses it, the day's first slot doubles whatever its place, and the race counts neither as a job done nor in Wola's district count
- fixed: records would not survive a retune (critique-2 item 17): the keys carry chair_race.json's `rev`, and wallet.gd's `record` snaps to its step before it compares
- found: the Spire's service drive off Łucka is not in the lane graph (the nearest lane of any kind is Łucka, 17 m away), so the autopilot and Łuber cannot drive to the staff door; the player can (no solid on the way in)
- found: the office-chair race has no QUESTS row, icon or COTAM invite yet (chair-race.md 13.3; left for PR 3b with the ghost, the medal laps and the skins)

## Roadmap
- added: "Office-chair race PR 3b: after hours (the ghost of your best lap, medal laps), the skins, the QUESTS row and the invite after pong"
