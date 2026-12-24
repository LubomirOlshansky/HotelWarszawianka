- The streets keep a better rhythm: small things (a delivery van, a bump, a running club, a scooter rider in trouble) no longer wait for the big ones to end, and what you have just seen doesn't come back for five minutes.
- Street scenes stay away from the places you are sent to, and the ones you haven't seen yet clear off when a race, a chase or a story scene begins.

## Backlog
- fixed: an active police scene or ambulance blocked every small street moment
- fixed: a scooter rider's fall or phone stop was often staged where the driver never saw it
- found: most tries for a roadside scene find no room on the avenues (two lanes, no junction, 6-12 s ahead); steps 2-6 of docs/design/eventful-drives.md add kinds that need less

## Decisions
- ADR-0050

## Evidence
14 drives before (main d9c77f9) and after, `tools/street_sample.sh --headless --runtime --geometry-only`, High quality, Low traffic, living-town drivers off: `--routes=marszalkowska,aleje --seeds=17,43 --seconds=300 --hours=11:00,22:00` and `--routes=hoza,powisle --seeds=17,43,71`. On the side streets the three seeds give nearly the same drive.

| Route, hour | Moments per minute | Longest quiet |
| --- | --- | --- |
| Marszałkowska 11:00 | 0.80 -> 0.80 | 98 -> 168 s |
| Marszałkowska 22:00 | 0.60 -> 1.10 | 193 -> 105 s |
| Aleje 11:00 | 0.50 -> 0.80 | 170 -> 130 s |
| Aleje 22:00 | 0.70 -> 0.90 | 158 -> 134 s |
| Hoża 11:00 | 0.50 -> 0.50 | 65 -> 69 s |
| Powiśle 11:00 | 0.50 -> 1.00 | 70 -> 50 s |

Repeats of a kind within 5 minutes: none before, none after. Reproduce the table with `python3 -I tools/street_beat.py --before OLD.json ... --after NEW.json ...`.
