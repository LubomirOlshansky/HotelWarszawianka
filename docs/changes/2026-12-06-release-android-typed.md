## Backlog
- fixed: tools/release.sh baked the prebuilt city once with the palette's panels walls and packaged it for Android too (`export_android.sh --skip-city`), so store AABs missed the typed walls look #1368 gives Android for old Adreno GPUs; an Android-only run now bakes typed, a both-platform run re-bakes typed before the Android export

## Decisions
- ADR-0017
