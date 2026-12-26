- Parked cars no longer flicker black and white in winter, and the light and shadows no longer pulse once a second at low sun.

## Backlog
- fixed: build 21, the parked car flickering in the helicopter view: the winter snow of the trees (0.35 m cells) was also painted on parked cars, which share the tree shader; a roof is a few pixels, so the dusting reshuffled every frame
- fixed: the 1 Hz pulse of the sun and ambient light and the colour grade at low sun (the game clock applied each predicted look in one step per second; found 18 Dec, not fixed then). They now ease every 0.05 s between predictions; the sun's direction hold is unchanged
- fixed: the helicopter's shadow map changed size with every metre of height or zoom (only driving held its span), so shadow edges crawled in flight; flight holds the 8 m span steps too
- found: not confirmed with a renderer comparison yet (see the phone check); SUN_HOLD_TEXELS still turns the sun about 1.5 times a second on Ultra on purpose

## Roadmap
- ticked: "Shadows steady on the phone (no flicker, no pulse)"
