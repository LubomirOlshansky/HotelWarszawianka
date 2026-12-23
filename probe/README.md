# Shader probe (test only, never merge)
Draws the city's ground and lite building shader alone on a sheet, one at a time, and says DRAWN or BLANK.
Variants: `7c` = 7c27f613, `99` = 99de000a, `fx` = PR 1984. No city, no bake.

    godot --headless --path probe --import
    godot --headless --path probe --export-debug Android "$PWD/probe/probe.apk"
    adb uninstall com.olshanskysoft.shaderprobe; adb install probe/probe.apk; adb logcat -c
    adb shell monkey -p com.olshanskysoft.shaderprobe 1
    adb logcat -v time | grep -E "PROBE|link|VkResult|pipeline"     # until "PROBE DONE", 1 to 4 minutes

The same lines stand on the phone's screen. Magenta behind the text is right; it is the background.
