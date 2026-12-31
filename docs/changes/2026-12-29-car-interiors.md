- All ten cars have their own view from the driver's seat, from the Bolonez cassette deck to the open sky above the Mjata.
- Put a wild boar on the dashboard for free in Style at Mirek's or in My Car. He nods when you brake and leans into turns. Calm keeps him still.

## Evidence

The garage saves one shared boolean in the wallet. An absent or invalid value leaves the boar off. A failed write restores the previous choice. Roof loads and the selected car stay independent. The turntable previews the toy in the existing garage viewport.

The raised instruments clear the wheel at 13 speeds and nine steering positions on both detail levels for all ten cars. The camera check samples five points along the needle, including the Bolonez at 60 km/h and half lock. The HUD check holds Classic and Point over or next to the boar in both hand layouts on nine screens, sweeps both ways and returns to neutral. The graphics move clear while the touch origin stays put.

Each cockpit now has a shaped fascia, a higher steering hub and a raised shelf for the boar. Across the two lens angles the shelf at the boar projects 63.6–66.0% down the screen and the steering hub 82.9–88.6% down. At 2532×1170 the bounding rectangle for the boar through its full movement and both lens angles is 205×214 pixels. The HUD places the radio between the upper controls or beside the minimap while Inside. The projection check fits each car, projects its dial, moving needle, boar base and head through both lens angles and compares them with HUD rectangles, including a long radio caption. Sightlines to the eyes and snout are also checked against the wheel and shell.

Godot 4.7.2 headless, indexed triangles with the boar fitted. The head is a fourth surface. Its plinth and body share the dashboard surface. The wheel and speed hand each have their own surface. All use the existing actor material with cabin shadow casting off. The exterior body retains its shadow.

| Car | Blocks and Low | Medium and above |
| --- | ---: | ---: |
| Bolonez | 602 | 718 |
| Mjata | 822 | 1166 |
| Hatch | 726 | 970 |
| Paszat | 736 | 932 |
| Kadilak | 564 | 680 |
| GR86 | 732 | 912 |
| TT | 934 | 1370 |
| Porsza | 978 | 1354 |
| Bawarka | 710 | 906 |
| Mruczelago | 676 | 768 |
| Limit | 1320 | 2430 |

Without the boar subtract 148 or 192 triangles respectively. The previous generic cabin had 438 triangles in two surfaces. Before the silhouette revision, a headless microbenchmark of 60,000 cached fit and movement calls per case on Bolonez, Mjata and Porsza took 0.58–0.60 µs per call before, 0.96–1.05 µs after and 1.57–2.01 µs with the boar on Low. This excludes drawing and camera work.

The headless Low route ran Inside for eight seconds on Marszałkowska by day in Bolonez (runtime graph only) and on Hoża in rain at night in Mjata (prebuilt). Both held the player camera at 600×270 for 2400×1080 output. The prebuilt cycle also switched through the garage to Bolonez. Rendered comparisons still need phone-size day and wet-night pictures, junction and delivery drives, cold and warm switch timings, pipeline counters and net draws including exterior shadows.
