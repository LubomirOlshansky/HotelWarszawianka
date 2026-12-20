## Circle Back floor 38 graphics profiles and scene cost

- Floor 38 reads the host's effective quality before creating the lobby or stage, on rematch, and on return from promotion. Bilinear 3D scaling follows the floor viewport size and pixel budget. The menu and HUD stay at screen resolution. Max uses Ultra's floor profile. The public floor selection still uses the existing gate.
- Force a floor tier with `--chairs=gp:floor:38:bot:seed:2008:tier:low`. The independent phase benchmark takes `--tier=low|medium|high|ultra`. Its existing feature switches still apply, and `--off=scale` holds the 3D viewport at scale 1.
- Low and Medium group office furniture and close details by distance while keeping the shell, printed signs and track boundary. Detail cuts off at 24 m on Low and 36 m on Medium. Furniture cuts off at 48 m and 72 m respectively. High and Ultra keep the original full-detail grouping. Low retains fog and uses baked seat and furniture contact shading and the opaque skyline.
- The Godot packer repacked the supplied prop scene without a source art re-export. It merges materials per body, atlases the contact prints, decals and tinted glass, and simplifies dense opaque meshes while retaining their original extremes. All 24 body frames are unchanged. The office and Low skyline are prepared at load time.
- Rematches reuse baked meshes and decoded textures during a visit. Leaving releases the assembled nodes and their visit cache. Packed scenes stay held by the worker loader. Missing critical art blocks the lobby and racing and shows a Polish or English Retry/Leave sheet. Retry requeues only the failed entries. A cold start through the menu displays the loading card before it builds the course.

| Headless geometry | Before | After |
| --- | ---: | ---: |
| Props, stored surfaces / triangles | 69 / 112,118 | 48 / 60,523 |
| Skyline, Low surfaces / triangles | 6 / 19,546 | 6 / 7,182 |
| Skyline, full surfaces / triangles | 6 / 19,546 | 6 / 19,546 |
| Office, High and Ultra surfaces / triangles | 75 / 626,596 | 75 / 626,596 |
| Office, Low and Medium before distance culling | 75 / 626,596 | 109 / 626,596 |
| Office, Low distance candidates at the seed 2008 starting camera | 75 / 626,596 | 83 / 219,500 |
| Office, Medium distance candidates at the same camera | 75 / 626,596 | 85 / 248,728 |

The distance counts include every shell chunk and ignore frustum culling and render passes. The packed scenes total 8.38 MiB against the 10 MiB ceiling. Headless flow checks cover each forced tier, resize, profile reapplication, cache reuse and release, all 60 rider and chair combinations, missing-resource recovery and zero main-thread art loads. A ten-visit Low probe measured 435–651 ms cold and 31–55 ms warm on the headless host. Godot static memory grew 2.7 KiB from the second completed visit to the tenth.

### Left for Claude

- Run the renderer phase bench with the same seed and camera. Compare the separate shadow, MSAA, scale, office, city, props and cloth cases, then the combined Low profile.
- Measure Galaxy A56 Low and Medium and Nothing Low, with iPhone 11 High and iPhone 16 Pro Ultra as comparison rows. Check cold build, warm rematch and memory across ten visits on hardware.
- Capture the Low office and skyline, moving furniture, hazard cues, and both language versions of the failure sheet.
