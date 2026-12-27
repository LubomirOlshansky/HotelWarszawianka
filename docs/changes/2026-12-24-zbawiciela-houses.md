- Plac Zbawiciela looks like itself: the church has its slim towers, stepped gables and both domed chapels, the round houses reach their real size, and the houses behind them have their own roofs and colours.
- The pavement by Mokotowska 19 has its round pattern of dark setts, and in summer white parasols stand by the arcade.

## Backlog
- fixed: the church on Plac Zbawiciela had fat square towers, a dome-like lantern and one chapel; the real one has slim eight-sided towers, a low pyramid and two chapels
- fixed: Mokotowska 12 was grey with a dark roof and a turret; today it is white with a green roof band and has no turret
- found: the tram tracks on Plac Zbawiciela lie on open sleepers; the real ones are paved
- fixed: the yard gate by the curved house was a plain wall; it has its brick end wall, arch and low pavilion
- found: the yard wings of Mokotowska 14 draw as an office with ribbon windows; the same tool gives them a tenement's
- found: `tools/zbawiciela_ground.py` (beds, paved tracks, pavements to the kerb, hedges, trees) is ready but not yet run on the map: the map-merge thread adds it to `bake_osm.py` and `check_post_passes.py` with its next batch

## Evidence
- Triangles, measured: church 7794 (budget 8000), round houses 10123 (12000), Mokotowska 12 5655 (6000), 19 9382 (9800), 13 1691 (2000), 15 1724 (2000), 15A 1084 (1300)
- Owner used: `landmarks.gd` sites, `Places.TABLE` for the square's small things; no new material or draw call
