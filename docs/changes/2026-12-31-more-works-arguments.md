- Road works turn up more often, including crews popping out of manholes and pulling odd finds from the pavement.
- Drivers in roadside crashes argue with their whole bodies. Some of them make up.

## Roadmap

- added: "Eventful drives: more kerbside road works and animated crash arguments"

## Evidence

- `check_crash_scenes.gd` exercises the two kerbs, work hours, weighted selection, separate rests and the find bag. It also plays both argument outcomes through the existing pedestrian pool and checks the minimap.
- `crash_scenes.gd` owns scheduling, arguments and minimap calls. `pavement_scenes.gd` uses the loose-box pool for cones, plastic barriers and the leaning board's foot. The fourth `stage_props.gd` family shares one draw across the helmets, manhole props and finds.
