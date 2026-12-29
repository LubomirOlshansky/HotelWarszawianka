## Backlog

- fixed: viewer rebuilds preserve the last good output when dumps are missing or the pack budget is exceeded
- fixed: viewer cleanup removes only obsolete pack files from the selected directory
- fixed: the viewer privacy guard requires a readable site and redacts matching text in diagnostics
- fixed: daily review routes add-on code to platform review and keeps documentation paths quiet
- fixed: Android export reinstalls incomplete Gradle templates and stores backups where Mac cleanup can reclaim them, including support for backups from earlier exports

## Evidence

- The tracker step passed the five viewer regression checks, live coverage of 2,672 places, and the WebGL2 shader compile.
- The Android exporter passed local synthetic fixtures for fresh, interrupted, stale, corrupt-wrapper and healthy templates; the Android backup cases in the Mac cleanup selftest passed. The CI release job was not run.
