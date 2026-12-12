- Wilcza 35's middle wing on Marszałkowska is no longer a dark gap between the tall MDM blocks: it stands as the lower pale stone house it is, with its tall arched gateway into the yard and a balcony row over it.

## Backlog
- fixed: Wilcza 35's arched middle wing (map 8905) was a plain 17.5 m OSM box between two 27 m blocks, which read as a hole in the street (F's pin on the Wilcza study, 11 Dec); now a street-fronts house at LoD2's 21 m eave (`rest`) in the `marszalkowska_wilcza` set
- added: street-fronts looks take `gate` [half width, height to the springing]: an arched gateway in the middle of the street face, the shop band and ledge either side of it, no window over its head
- fixed: `check_fronts.gd` judged a house with `rest`/`cuts` against the map part's own height, so a house raised by `rest` failed OUT at its top; it now uses the heights `_mf_volumes` builds
