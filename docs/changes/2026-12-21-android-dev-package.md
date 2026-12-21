- Android: updates from Google Play no longer fail on phones that also have a test build.

## Backlog
- fixed: Play updates failed on the Nothing phone until reinstall (a debug APK under the Play package id, different signing key)

## Roadmap
- ticked: "Android: Google Play build and updates"

## Evidence
- The DEV build (`com.olshanskysoft.nocnawarszawa.dev`, "Around Warsaw DEV") has its own data and saves, apart from the Play app.
- Owed on the Mac: the first `--apk` build should confirm `adb install` lands beside the Play app.
