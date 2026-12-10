# Beta guide: the real screenshots to take

The guide (`/beta/`, `/pl/beta/`, built by `tools/site_build.py` from `site/src/beta.html` and
`beta.json`) draws a phone mock for each step until a real screenshot sits in its slot. Drop in
a shot and that step switches by itself; steps without one keep the drawing, so shots can land
one at a time.

Take them in portrait, on a phone with a clean home screen, light or dark mode (same for all),
no notifications in the status bar, and your own name/Apple ID/email out of frame (crop it, or
hide it before the shot). Name each file as the slot below, then run
`python3 -I tools/beta_shots.py DIR` (add `--lang pl` for the Polish page from a phone set to
Polish, files `<slot>-pl.webp`).

| Slot | Phone | What is on screen |
| --- | --- | --- |
| `ios-1` | iPhone | App Store page of **TestFlight**, with the GET / Open button visible |
| `ios-2` | iPhone | The invite link open in Safari (`testflight.apple.com/join/...`): "Around Warsaw" with **View in TestFlight** |
| `ios-3` | iPhone | TestFlight's invitation screen for Around Warsaw with **Accept** |
| `ios-4` | iPhone | TestFlight's Around Warsaw page with **Install** (or Open once installed) |
| `android-1` | Android | The Play testing page (`play.google.com/apps/testing/...`) with **Become a tester** |
| `android-2` | Android | The Google Play store page of Around Warsaw with **Install** ("You're a beta tester") |
| `android-3` | Android | Same page after install, with **Open** (or the game's first screen) |

Seven shots for the English page; the Polish page falls back to the same images unless the
`-pl` ones are added (they show the UI in Polish; only worth it if the phones are in Polish).
The invite email (`/mnt/project-files/beta-guide/invite-email.md`) links to the guide, so it needs
nothing new. Google imagery and store art are not used: these are screenshots of our own steps.
