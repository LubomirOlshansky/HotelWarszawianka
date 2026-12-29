## Backlog
- fixed: Android device tests can use a release-template DEV APK with the same launch arguments across builds.
- fixed: stationary rider meshes no longer reupload unchanged poses between simulation steps.

## Evidence
The store template drops test flags. `tools/export_android.sh --release-apk` uses the same release template with the DEV package id. `--apk-args` embeds the launch arguments and enables them for that APK only. Apply the exporter change to the build 24 source copy as well as the build 26 copy and use each build's matching Godot editor and template. With the debug keystore settings supplied in the environment, run the same command in both copies:

```sh
tools/export_android.sh --skip-city --release-apk --apk-args='--quit-after 6000 -- --nosave --probe --prebuilt --at=-1190,79 --heading=0 --camview=7 --quality=low --traffic=low --governor=off --time=day --weather=clear --season=summer --bench-frames=600 --bench-seconds=60'
```
