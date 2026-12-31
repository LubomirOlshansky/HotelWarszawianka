- Northern Nowy Świat has real shops now: 18 houses from Świętokrzyska's side to Ordynacka get their own doors, windows with goods, awnings and signs you can read from the car, by day and at night. Kamienica Mikulskiego gets its columns.

## Backlog
- fixed: every shop on northern Nowy Świat was the same blue glass with an empty sign and no door
- found: the KEBAB board on Nowy Świat 54/56 crosses the first-floor windows (kebab_stands.json)
- found: an unreadable pink glow hangs under the awning of Nowy Świat 53 at night; it isn't in the house's row or the shop kit
- found: Nowy Świat 58's empty awning frames should run the whole width of the house, the balcony part only takes one width for both

## Evidence
Spec measured from panoramas; `check_fronts.gd` (nswiat_north 17 houses, centrum_blocks 31), `check_site_ground.gd`, `check_sites.gd` and `check_colliders.gd --through --sectors=-1,-1` are green. Budgets are the finished build + 20 %, set once:

BUDGETS

One view behind the car at (-389, -203): 157 draw calls against 154, with one more sector in full detail in the new run; the sector file holds 96 resources before and after. Not measured on a phone.
