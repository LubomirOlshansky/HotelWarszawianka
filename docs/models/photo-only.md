# Built from photos: no usable 3D Tiles

These sites were built from photos, and the Google 3D Tiles at their spot are older than the
building. So a 3D Tiles rebuild can't improve their shape. Do not put them in a rebuild plan or flag
them in an audit for having no `3D check` line. Refit them only from new photos, and only with F's ok.

F, 2026-12-06: "there are no tiles and it was already built from photos, it makes no sense to rebuild".
How it was found: area renders (`tools/tiles3d/render.mjs X Z --area=150..220`, kept in refs/)
of Rondo Daszyńskiego and Prosta on 6 Dec. They show the mesh from about 2019:

- Skyliner is half built, with cranes; near the camera it renders as a smeared slab.
- The Warsaw HUB is half built, with cranes.
- The Unit, Generation Park Y and Mennica Legacy plots are building pits.

`tools/model_tracker.py` reads the list below. It marks these rows "photos only, no usable 3D
Tiles" and offers no 3D Tiles rebuild for them. `--check` fails on a key that is not a site.
Add a line when another place turns out the same way.

- `skyliner`: 3D Tiles show it half built with cranes (Rondo Daszyńskiego, about 2019)
- `unit`: 3D Tiles show a building pit
- `gpy`: 3D Tiles show a building pit (Generation Park Y)
- `mennica`: 3D Tiles show a building pit (Mennica Legacy Tower, Prosta). Rebuilt from photos on 2026-12-22 at F's word (docs/landmarks/specs/mennica.md)
- `hub_b`: 3D Tiles show The Warsaw HUB half built with cranes
- `hub_c`: 3D Tiles show The Warsaw HUB half built with cranes
- `crowne`: 3D Tiles show The Warsaw HUB's hotel tower half built
- `smolna23`: The Aleje area tiles predate the finished apartment house. OSM and the older neighbours set its size and position. The finished model uses 2026 street photos.
