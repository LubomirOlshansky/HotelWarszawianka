# ŚPISZ? / MY NIE · shooting instructions
**Astra 6.3 · Around Warsaw · one locked exposure**

| id | severity | file:line | trigger | fix |
|---|---|---|---|---|
| L1 | S2 | `game/shaders/building.gdshader:1429`, `:1485–1492` | At f60 a 35% pane fails the 0.5 step. The existing draw also replaces the wall and its openings. | Read a continuous mask on the actual pane geometry, retaining the existing wall and sills. |
| L2 | S2 | `game/scripts/promo_reel_lastlight.gd:17–20`, `:184–191` | Starting default lastlight provides one unrelated front and fades the Palace to zero at nine seconds. | Select a separate spisz take with two calibrated fronts and permanent mode 0. |
| L3 | S3 | `game/scripts/dev_flags.gd:988–1008`, `game/shaders/building.gdshader:35` | Weather parsing handles clear skies, but the requested `--overcast=0` has no parser in this tree. The building material defaults to clouds 0.18. | Bind the override in the take and set clouds to zero on participating materials. |

## 1 · One clock

Use `--reel=lastlight,spisz`. The comma split already reaches `PromoMode` and the argument of `promo_reel_lastlight.gd.make`. **Implement this second argument first.** Keep the ordinary reel intact. Fail the take if the data or either mask is missing. Do not fall through to DEFAULT. The validated JSON is supplied. To regenerate in the project root run

```sh
python3 -B art/spisz/score.py > art/spisz/frames.json
```

This data is derived, local to the take. In the reel, load it once with FileAccess using the globalized project directory joined to `../art/spisz/frames.json` and simplified in memory. The root is an array, indexed 0…299. Check length, f field, mask dimensions and ranges. Level integers divide by 100 exactly once. Use data, including the founder already in A, in place of the old paint, tint and Palace calls. Allocate textures once and hold references.

Count **Movie Maker output pictures** from the first recorded PNG at n=0. For a four-second roll, n=120 is f0. Apply f=posmod(n−120,300) before that picture is drawn, including during warm-up. Use a process-frame index established at boot, independent of sector load, physics, wall time or `_started`. Align against the actual first PNG numbering. Log n/f for 119,120,195,330,345,375,419,420. Verify the jumps at those frames before trusting the offset. No accumulated dt, `LASTLIGHT_PRE` or interpolation. If streaming needs a longer roll, change the skip and frame origin by the same integer number of pictures.

Hold Warsaw on **2026-10-14 at 03:00**. Use October 13 as the input date. For NIGHT, `time_of_day.gd:269–285,297–301` advances from noon to the following 03:00. Verify the resulting local date in the log. The evening of October 13 is clear in `palace_lights.json`. Set both clock speeds to zero from initialization and pin the displayed minute. Pin dry ground, clear sky, no snow. Bind the new overcast argument in this take, including any material rebinding on sector arrival. Freeze shader time for independent effects (TV noise, advertisements, flags, leaves, blinking signals), traffic, people, trams and animated props. Keep a still inhabited city around the performance. For unscored lighting use a single stable night state. Reduce competing shop, billboard and background window emission to 25% of ordinary night, retaining sky fill. Keep the Palace out of this adjustment.

Omit the seasonal market and event strings on Plac Defilad for this take. The map calls `_find_jarmark` in `landmarks.gd:2472` and builds huts and the tree in `landmarks/jarmark.gd:371`. Check the actual geometry independently of date. Gate the seasonal build and its animated extras together. If using runtime geometry, disable stale prebuilt sectors for this variant as for the Powiśle reel in `dev_flags.gd:1445`. If using a bake, build a matching reel-only set. Preserve the square, museum, trees, dry roads and parked cars.

## 2 · Keep the actual rooms

The artist's A/B swap follows screen order. A is **32 west** and B is **30 east**. F's frame is `f-frame-light-show.png`. Match the yellow portrait rectangle without the UI, guide, rain or seasonal lights. The target is a window about halfway across and one third down. No camera adjustment to rescue the type.

The following measurements come from the long fronts in `game/data/photo_fronts.json`. Resolve the matching **front**, once per spatial pane. Several map records contain the same frontage. Data for `ticker_at` and `ticker_cell` are in metres.

| channel | matching records | origin x,z | end x,z | normalized dir x,z | cw | ch | g0 | cols |
|---|---|---|---|---|---:|---:|---:|---:|
| a | b495, b1393, b8233 | −1470.5, −24.4 | −1352.7, −63.7 | 0.948603, −0.316469 | 3.652431 | 3.2 | 4.6 | 34 |
| b | b8230, b8231 | −1308.6, −78.2 | −1204.6, −112.6 | 0.949411, −0.314036 | 3.651386 | 3.3 | 4.6 | 30 |

Use `ticker_rect_a=(-1471,-65,-1352,-23)`, `ticker_rect_b=(-1309,-114,-1204,-77)` as broad tests only. For both use `ticker_at=(origin,dir)`, `ticker_cell=(cw,ch,4.6,0)`, `ticker_txt=(cols,7,1,-1)`. Allocate a **seven-high** mask to carry the six type rows and the spare physical row. Image r=0 is the top row. Use `Image.FORMAT_RF` as linear data, `texelFetch` at mip 0, no filtering, wrapping or colour conversion. Keep `ticker_col_a/b` linear. New globals below belong in the shader globals block in `project.godot` with safe inactive defaults.

- Add `spisz_on` (bool, default false). When true, branch around the existing `ticker_window` replacement in `building.gdshader:1475–1494`. Only the real pane boxes play. `landmarks/fronts.gd:998–1048` constructs them with `_lit` / M_PANE. Use `outward=(-dir.y,dir.x)`, p=world_pos.xz−origin, u=dot(p,dir), v=dot(p,outward). Require 0≤u<cols·cw, 0.26≤v≤0.37 m, pane material and a forward normal dot outward >0.95 for the front. Keep returns dark. Exclude back walls, shops, short extensions and sills. For each participating site suppress random glow on the remaining shop, end and rear panes. Prevent the four extra bays west of B from adding accidental letters.
- Set x=floor(u/cw), i=floor((UV.y−4.6)/ch), r=6−i. Only 0≤r≤6 samples. `facade_kit.gd:219–231` uses height above the site ground. The actual pane bottom is 5.3+i·ch and height is 0.62·ch. No top clipping against a pane's own `style.y`. The front face stands about 0.34 m proud of the wall. If a build batches these differently, tag panes by the same x,i inside `_pf_front` and pass flat indices. Do not tile, redraw, expand or mirror.
- Replace random glow and TV albedo with constant dark glass plus the scored emission. Convert [score colours](score.md) from sRGB to linear once. Use `spisz_felt` and `spisz_glass` (vec3) at A(27,5) and A(26,4) respectively. Use glass only through 194. Feed `spisz_f` (float) to the founding sill, local height 8.32…8.46 m, same bay only, for 6% reflected light. Keep additional street wash off pane interiors so an off cell reads dark. The founder projects near **(537,653)** at 1080×1920, subject to site ground and pixel snap.
- Start with a common pane multiplier 1.45 and a founder multiplier 1.85, applied to linear colour × level before the engine's night multiplier. Calibrate once from the proofs. Keep F legible at 35 and warmer than the text at 100. Retain dark glass and the steel-blue night. No automatic exposure, bloom animation or added lens effects.

## 3 · The other players

**Hotel.** Choose the near white slab with vertical sign, the Novotel in `landmarks/skyline.gd:6631–6708`. Give its S_TILE skin a site test, separate from other tiled towers. Relative to (−726.0028,509.8392) project onto normalized (0.3328,0.94292) and its perpendicular. Use |along|≤31.1 and |across|≤7.9. Add a 27×1 RF global sampler `spisz_hotel` and linear vec3 `spisz_hue_h`. Pass the site test through to `skin`. In the existing punched-window branch of `building.gdshader:614–636` replace the random draw by the value at i=floor(h/2.95)−3. Play 3…29 only, excluding the incomplete bottom row and the crown band. Both windows of every existing pair follow the same floor. Keep blank core bays and end walls blank. Use 1.1 times the chosen tint × level. Reduce the tile flood to 15% of stock and the blue sign to 12%, fixed. Never let the shaft turn into a white rectangle.

**MSN.** Add vec2 `spisz_msn` for [lower,upper]. Scope it to the museum site in `landmarks/centre.gd:4095–4103,4174–4215`, including the corner. On the lobby and fins below the 3.5 m soffit use the first value. On the lit white walls, including the lower box above the soffit, and ribbons use the second. Replace only the scored emissive component, neutral tint × level × 0.70 on glazing, × 0.40 on stone. Preserve material seams, shaded recesses, wells and dark roof. Resting white concrete still catches sky light.

**Lamps.** Add three vec3 globals `spisz_l0`, `spisz_l1`, `spisz_l2` for j=0…2,3…5,6…8. Match these pole bases in `centrum.json` → lamps, in metres, at spawn in `map_builder.gd:14102`. Assign the same index to head and halo, accounting for the arm offset. Pass index+1 in a spare per-instance field, zero for outsiders, or use a reel-only duplicate material per pair. The following order is left to right.

```text
j     near the blocks       across the street
0     -1434.4 -20.2         -1425.9   1.0
1     -1406.1 -29.3         -1399.1  -5.5
2     -1378.2 -39.3         -1371.8 -17.4
3     -1348.2 -48.5         -1341.2 -25.7
4     -1318.1 -58.0         -1311.8 -38.1
5     -1292.6 -65.2         -1285.4 -43.5
6     -1263.2 -75.7         -1256.5 -52.5
7     -1234.8 -86.2         -1225.6 -63.6
8     -1206.9 -94.5         -1201.5 -75.5
```

Feed warm colour × level to heads in `fixture.gdshader` and scale existing halo brightness in `glow.gdshader` once. Leave the radius fixed. For each of these lamps use a local pool weight w=max(0,1−distance/9 m)², measured from its head on the ground. In the ground and wall lighting reads attenuate the lamp contribution by 1−w(1−level) using the nearest head. Preserve the static city light map outside the pools. Never modulate global lights_on or unrelated signal heads.

**Palace.** Keep the real `floodlit` centre and radius set by `map_builder.gd:1621`. Verify radius positive. After the normal date selection set `flood_mode=0`, `flood_gain=0.74`, `flood_cycle=0` on the active building material. Preserve the dial, stone and gilt spire. No event colours, clock advance or blackout.

## 4 · Capture and sound

Run from the tree root on the render host after implementing the hooks. Use fresh take names. For archival PNGs add a keep-frames option to the wrapper that skips its **final** cleanup at `tools/clip.sh:144` on these takes. Retain its size, governor, quit and frozen-frame checks. Run serially. The wrapper supplies engine `--fixed-fps 30 --quit-after 422 --write-movie …` before the engine separator and game `--nosave --notitle` after it. All game runs must include `--nosave` and a finite quit. The separator in these examples belongs to the wrapper. Its half-size preview switch must stay off.

```bash
game_flags=(
  --reel=lastlight,spisz --cam=-1203.54,16.10,95.76
  --yaw=48.27 --pitch=-23.38 --size=622.70
  --game-clock --date=20261013 --clock=03:00 --time=night
  --weather=clear --overcast=0 --wet-hold=0,0 --snow-road=0
  --nohud --no-touch --no-input --no-hints --no-traffic --no-police
  --people=0 --crowd=0 --quality=ultra --governor=off --gfx=msaa=4
)
tools/clip.sh spisz-proof 1080x1920 10 --fps=30 --skip=4 --retries=0 -- "${game_flags[@]}" --lines=1920
```

After proof acceptance, render native 4K portrait. Check the actual 3D viewport and PNG header dimensions, shrink 1, identical framing. If the host freezes, capture five fresh 60-picture sections with the same warm-up and an explicit integer start offset of 0,60,120,180,240 added to f. Use the wrapper with duration 2 for each and its corresponding finite quit. Assemble in order with no overlap. Check every join. No upscaling.

```bash
tools/clip.sh spisz-master 2160x3840 10 --fps=30 --skip=4 --retries=0 -- "${game_flags[@]}" --lines=3840
```

Optional gallery companion, 3840×2160, 30 fps. Repeat with the same flags and `--lines=2160`, size 622.70 and unchanged focus, using the greater width to show lateral context. Verify full sector coverage and prevent peripheral signs from becoming a third speaker. Keep portrait as the primary work.

Record no game audio. From the project root use the delivered WAV or regenerate it with `python3 -B art/spisz/music.py`. Use a single linear normalization for the full ten seconds. This tested configuration uses the native 48 kHz measurement of the delivered file. If the file changes, measure again and update the measured fields.

```sh
ffmpeg -v info -i art/spisz/music.wav \
  -af 'loudnorm=I=-13:TP=-1.5:LRA=11:measured_I=-12.81:measured_TP=-1.56:measured_LRA=8.60:measured_thresh=-23.51:offset=0:linear=true:print_format=json' \
  -ar 48000 -c:a pcm_s24le art/spisz/music-master.wav
```

Verify linear mode, around −13 LUFS integrated, true peak ≤−1.5 dBTP, 480,000 stereo sample frames. A one-pass dynamic test changed the shape and ran hot. The linear test yielded −13.00 LUFS and −1.76 dBTP. Align sample zero with picture zero. No leading edit, end fade or limiter reset. For a phone proof mux the wrapper's silent proof and normalized WAV with `-map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 256k -ar 48000 -movflags +faststart` into MP4. Check decoder priming and padding in the intended player.

Archive retained PNGs n=120…419 and the normalized WAV. For the exhibition master read those 300 PNGs at 30 fps, writing ProRes 4444 MOV with PCM. Use the actual PNG stem and number padding from the wrapper. Example with a six-digit stem, from the project root

```sh
ffmpeg -framerate 30 -start_number 120 -i build/clips/spisz-master.frames/f%06d.png \
  -i art/spisz/music-master.wav -map 0:v:0 -map 1:a:0 -t 10.000 \
  -vf 'scale=out_color_matrix=bt709:out_range=tv,format=yuv444p10le' \
  -c:v prores_ks -profile:v 4 -color_primaries bt709 -colorspace bt709 -color_trc bt709 \
  -c:a pcm_s24le -ar 48000 build/clips/spisz-gallery.mov
```

## 5 · Stills for judgment

Send full-resolution lossless pictures at **0,8,30,60,74,75,90,111,149,164,172,187,206,207,209,210,224,225,240,254,255,260,269,270,284,285,299**. Add matching 360×640 reductions, a 100% façade strip, and a silent three-loop phone proof. Keep frame numbers outside the images.

1. At 0 I should look twice at the absence on A. At 60 I should find one warm point without magnifying. The 35% pane must remain distinct from an unlit peer. At 75 its spill stops at the sill. At 90 I should count exactly two lit apartment windows, at 111 exactly six.
2. Show 210 and 225 at phone size, muted and without the title. Ask a Polish reader to transcribe each after one viewing. Require **ŚPISZ?** then **MY NIE**, a separate acute, a dark row above the dot, an open word space and no phantom dots. Inspect 254 against 225 for absolutely stationary letter cores. If needed tune static competing emission and antialiasing before touching type.
3. Compare 0,225,255. The highest picture brightness belongs to 0, the second crest to 255. Check mean linear luma of the scored regions with one exposure. At 255 every participating building moves together for the first time. Keep a dark gap between adjacent bright apertures on the native proof. Inspect individual channels for flat white clipping, smeared sills or lost roof edges. The Palace crop should be invariant throughout.
4. Difference 299 against 0. A including F stays fixed, B and the perimeter attack. Compare the extra rolling picture n=420 against n=120 for a true cycle match. No passing lights, fog change, pixel drift, particle jump or hidden crossfade. Verify f207–209 has no stray type, and f284 has no apartment except F.
5. Verify 300 decoded pictures at 30/1, 10.000 s, PCM starts at zero, and no 301st picture. Listen in stereo and mono across three joins, on a phone and full-range speakers. Confirm the glass survives, the low D1 waits for the answer, and 270 has no second kick.

### Left for Claude

Implement the scoped rig changes, use a matching city bake if needed, run the renderer and return the stills and phone proof. Check actual visibility, typography, motion, sound and seam on playback. Apply final linear loudnorm, mux, render the approved 4K master and verify the decoded files. The landscape companion is optional.
