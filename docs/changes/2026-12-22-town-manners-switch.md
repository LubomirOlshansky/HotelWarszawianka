## Backlog
- fixed: the living town's drivers cost about 0.3 ms of the traffic step on the Samsung A56, so they ship switched off (`TOWN_MANNERS` in traffic.gd; `--town-manners` turns them on)
- found: turn them back on once they cost less; `check_traffic_bodies` asserts the default

## Decisions
- ADR-0047
