- The first story job has a new way: drive to Kemal's, drive the kebab to the Palm, then fly back with Kebabulo in his helicopter.

## Backlog
- fixed: steering hard left on the guided flight brushed a tower by Rondo Dmowskiego
- found: Kebabulo's race home against his Porsza is now met only when the first chapter is played again

## Evidence
- Owners: `tajny_klient.gd` (the chapter, `flies_home`), `first_flight.gd` (the flight). No new system, save key or per-frame work.
- `check_first_flight`: from the Palm's kerb with five kinds of thumb, 61 to 106 s, 68 to 80 m up, 0 steps against a wall (48 before the corridor's fix).
- Played with touches from Kebabulo's call to HELICOPTER UNLOCKED: `python3 -I tools/playtest.py start --run=home -- --tajny --lang=en`; the flight took 75 s.
