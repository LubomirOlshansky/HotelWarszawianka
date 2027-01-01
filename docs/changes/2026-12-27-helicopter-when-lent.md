- Kebabulo's helicopter no longer lands beside your car on the first delivery. It comes when he lends it to you, for the flight home.
- A tap on the locked HELI button now tells you whose helicopter it is and how to earn it. It no longer makes Kebabulo ring.

## Backlog
- fixed: a helicopter stood by the first kebab's door before anybody had spoken of one (F, build 24)
- fixed: the locked HELI chip rang Kebabulo, which nobody understood (F, build 24)

## Evidence
- Owner: `tajny_klient.gd` (the flight home), `hud.gd` `explain_locked`. `heli_visitor.gd` is gone: since the first chapter goes by car (#2204) it only stood there.
- Guard: `check_tajny.gd` and `check_first_flight.gd` (no helicopter in the world before the flight home), `check_hud.gd` and `check_first10.gd` (the locked chip rings nobody and says its line once).
