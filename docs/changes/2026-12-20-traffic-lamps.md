## Roadmap

- added: "Traffic lamp rendering for turn signals, hazards, brakes and headlight flashes (S5v)"

## Decisions

- ADR-0044

## Evidence

S5v adds rendering requests to traffic drivers. `indicator` requests left, right or both. Each request starts lit and runs at 1.5 Hz on its own CPU phase. `brake_lamp` and `flash` represent the current illuminated state. S5b and S5c will decide when to request the lights.

Traffic still writes 16 floats per slot. In custom alpha, bits 0–1 select the shape, bits 2–4 keep the existing mode, and bits 5–8 carry brake, left, right and flash. Bit 9 is reserved. Lamp geometry opts into those flags through its part and UV codes. The writer needs no list of lamp capabilities by traffic kind. A future bike mesh can choose which lamps to expose when its instance format lands.

Part 15 carries the four amber corners. Their absolute UV.y values are 1–4. Vans use negative values to let the same lenses retain mode 2's existing 1.4 Hz hazard beat. Brake and flash brighten the existing tail and head lenses and their new upper faces. The car carried on a tow truck keeps its original lenses. The pool shader uses the shared transform and ignores alpha. Traffic requests do not enter the driving loop.

| Traffic submissions when populated | Before | After |
| --- | ---: | ---: |
| Opaque vehicle surfaces in main pass | 5 | 5 |
| Vehicle surfaces eligible per shadow pass | 5 | 5 |
| Additive road-light pool surfaces at night | 4 | 4 |
| Additive road-light pool surfaces in daytime | 0 | 0 |

The counts describe the existing batches. Visible population and shadow settings determine which batches actually draw. Indexed triangles per instance, including collapsed morph parts, change by +40 for cars, taxis and police, +4 for vans and +52 for the day and night bus meshes. The fragment source and varying count are unchanged. The fragment budget score is 27/260. The vertex stage masks shape and mode on family meshes and tests the new flags on the lamp parts.

A headless Godot 4.7.2 microbench exercised `_write` with all 160 slots occupied, all new requests off and the night beam submissions disabled. Each of five interleaved runs per version took 1,000 samples of 16 writes. The median run mean was 0.128 → 0.135 ms (+0.007 ms) and the median run p95 was 0.133 → 0.141 ms (+0.008 ms). This measures CPU buffer work with the dummy renderer.

### Reviewer verification

Run `tools/verify.sh --only=architecture,buses,crashes,devflags,models,nightsync,shaderbudget,tailstreaks,trafficbodies`. The checks cover 512 shape/mode/flag combinations through the production writer, the bus and van mode-2 paths, Compatibility widening, recycled drivers, one morph surface per family, lamp faces on every shape and both night bus signs. The wet-night pool check guards its independence from custom alpha.

Capture a still of all five states on the runtime city by day and the prebuilt city by night. The screen order is left, right, hazards, brake and flash. The flash car faces the opposite way so the brake and flash lenses can face the camera together.

```sh
tools/shots.sh --set=spawn_day,spawn_night_prebuilt --size=896x414 \
  --out=shots/s5v-stills -- --traffic-lamps=steady --at=-756,713 \
  --fixed --yaw=45 --heading=0 --size=40 --lines=414 --quality=high \
  --weather=clear --nohud --no-police
```

For clips at iPhone 11 internal resolution, capture two seconds of frames per heading, view size and light condition. View the sequences at their captured size. Repeat on the Nothing Phone in Low at its actual internal resolution, using `--quality=low` and the phone's image size in place of the desktop resolution and lines overrides.

```sh
frames=$(seq -s, 240 359)
for view in 40 65; do
  for heading in 0 45 90 135 180 225 270 315; do
    for look in day-clear night-clear night-rain; do
      godot --path game --rendering-method mobile --resolution 896x414 \
        --fixed-fps 60 --quit-after 1400 -- --nosave --free --traffic-lamps \
        --at=-756,713 --fixed --yaw=45 --heading="$heading" --size="$view" \
        --time="${look%-*}" --weather="${look#*-}" --lines=414 --quality=high \
        --nohud --no-police --shots="$frames" --out="$PWD/shots/s5v-$view-$heading-$look"
    done
  done
done
```

Ask an observer unfamiliar with the fixture to identify the indicated direction in ten representative 40 m clips. The target is at least eight correct. Check the legacy delivery van beat, Elka, wedding car, tow truck, police bars, and the articulated and solo bus signs in the renderer. Use `--crash=delivery`, `--crash=tow` and `--wedding=now` in separate runs for the scripted scenes, with the fixture off.

Interleave five before/after Mobile renderer runs per condition and compare the medians. Run the command from a pre-change copy and the updated tree, with the same settings. Repeat with `--time=night`, then with `--time=night --weather=rain`.

```sh
godot --path game --rendering-driver vulkan --rendering-method mobile \
  --resolution 1920x1080 --disable-vsync --quit-after 3600 \
  -- --nosave --bench --bench-frames=1200 --time=day --quality=high
```

Compare main and shadow draw calls, triangles, GPU frame time and traffic script time independently. Profile per-frame traffic script time for p95. The script allowances are +0.010 ms average and +0.030 ms p95. The live renderer bench, screenshots, clips and phone acceptance remain for the reviewer.
