## Backlog
- found: ground covering ground-floor windows and doors, on street-front houses and landmark models (ranked by `check_entrances.gd --report`)

## Evidence

The entrance finder measures the city's drawn pavement in front of identifiable doors and shop
glass. It records samples along modelled facade runs, keeps stacked heights at crossings and
ranks deviations by metres off the opening, the fraction concealed and the distance to a
drivable lane at the entrance's level. Deviations greater than 0.23 m are ranked by ten
points per metre and up to twelve for concealment, with a boost of up to 60% for a nearby lane.
The JSON keeps the individual samples, inferred floor bands and skipped coverage. The Markdown lists the ranked places and links to the close-ups.

Run from the repository root after copying in the derived city files.

```sh
godot --headless --path game --script res://tools/check_entrances.gd --quit-after 60000 -- --nosave --report=build/entrances
godot --path game --resolution 1600x1000 --script res://tools/shot_entrances.gd --quit-after 36000 -- --nosave --report=build/entrances/entrances.json
```

There is one finding per building and class, on its worst opening; only a door counts as floating.
The shot script writes the first 30 ranks to `build/entrances/frames`. Set `--top=N` to
change the number of frames. The survey needs the terrain, split index, and prebuilt city
sectors and shared resources. With `--without=km_`, it instead uses the runtime split for
Kino Muranów and removes the authored floors from the pavement build while keeping the built
entrance at its original threshold. The capture script accepts that counterexample report too.

The `entrances` verify step runs only fixtures so existing city issues remain survey findings.
The Kino fixture draws the real door and floor on a small terrain grid with the documented
2.1 m obstruction and measures both the corrected and omitted-floor cases. Other fixtures
check stairs, a ramp, an arcade, a stacked bridge, a half-basement, a floating door, the chain
front mesh tags and ranking from indexed pavement triangles.

The survey counts ordinary mapped building records with no measurable entrance separately from
street-set houses and landmark sites without recognised openings. Shader-only trim, sign-only
props without a matched host opening, unrecognised custom or opaque geometry, and interiors
can require manual inspection. Facade runs and per-opening strips with missing ground samples
are counted. Floor heights inferred from landmark meshes and unusual level transitions need
visual confirmation.
