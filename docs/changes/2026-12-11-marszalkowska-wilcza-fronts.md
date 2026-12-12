- Two big MDM blocks on Marszałkowska by Wilcza now look like themselves: stone shop floors, rows of real windows and the iron balconettes, by day and at night.

## Backlog
- fixed: the plain map boxes at Wilcza 31 (map 411) and Wilcza 35/41 (map 410) on the Marszałkowska pilot stretch (fronts study survey, 11 Dec)
- found: Wilcza 35's arched middle wing (map 8905) is block + tower in LoD2 (eave 21.3, ridge 27.5): it needs `cuts`/`rest` before it can be dressed
- found: Hoża 50 (map 1573) faces Hoża 30 m from the road, low on the needs list; left plain
- fixed: CI's map-derived cache key hashed only two of the bake's data files, so a changed street-fronts set (this PR's second push) restored sectors baked from the old set under the same key and every map job failed `--fresh`; the key now hashes every city input data file and `game/data/street_fronts/**` (verify, nightly, release-smoke), and `check_map_data.py --inputs` fails when a workflow's key misses a city input
