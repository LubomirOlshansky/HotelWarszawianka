## Backlog
- fixed: the parcel avalanche's speed-test switch (`--parcels=`) let the dog and the second stall into the "off" run after #1965; it now keeps out every other scene beside the kerb, later ones too, and `check_crash_scenes` guards it
- fixed: switching a street scene off for a release (`DOG_SHARE`, `TILLS_SHARE` and the others at 0, `STALL_ON` false) turned `check_crash_scenes` and `check_road_life` red
