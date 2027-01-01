@tool
extends EditorPlugin
## The Android export's two changes to Godot's manifest: Vulkan required, and what Android may back up
## (`_backup_rules`, ADR-0052). The first (the Vulkan follow-up to the first
## Android build, 2026-10-29): Godot writes `android.hardware.vulkan.level` and
## `android.hardware.vulkan.version` as `android:required="false"`, so Google Play would offer
## the game to OpenGL-only phones, where the Mobile renderer can't start (`fallback_to_opengl3`
## is off on purpose). This makes both required. Editor-only: it runs during an export, never in
## the game (and the presets exclude it from the exported files).

var _export: AndroidVulkanRequired
var _shaders: ReadyShaders


func _enter_tree() -> void:
	_export = AndroidVulkanRequired.new()
	add_export_plugin(_export)
	_shaders = ReadyShaders.new()
	add_export_plugin(_shaders)


func _exit_tree() -> void:
	remove_export_plugin(_export)
	_export = null
	remove_export_plugin(_shaders)
	_shaders = null


## Puts the shaders tools/bake_shaders.py translated (build/shader_set/PLATFORM) where the engine looks before
## it translates one itself, so that a phone's first start doesn't (docs/changes/2026-12-31-ready-shaders.md).
## No folder, no files: the app then translates them on the phone, as it did before.
class ReadyShaders extends EditorExportPlugin:
	const FROM := "../build/shader_set"
	const TO := "res://.godot/shader_cache"

	func _get_name() -> String:
		return "NocnaWarszawaReadyShaders"

	func _export_begin(features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void:
		var platform := "Android" if features.has("android") else ("Linux" if features.has("linux") else "")
		var from := ProjectSettings.globalize_path("res://").path_join(FROM).path_join(platform)
		if platform.is_empty() or not DirAccess.dir_exists_absolute(from):
			return
		print("ready shaders: %d files" % _add(from, TO))

	func _add(from: String, to: String) -> int:
		var count := 0
		for file in DirAccess.get_files_at(from):
			if file.ends_with(".cache"):
				add_file(to.path_join(file), FileAccess.get_file_as_bytes(from.path_join(file)), false)
				count += 1
		for folder in DirAccess.get_directories_at(from):
			count += _add(from.path_join(folder), to.path_join(folder))
		return count


## Writes a variant manifest, `android/build/src/standard<Debug|Release>/AndroidManifest.xml`,
## into the Gradle project at the start of every Android export. Gradle's manifest merger ranks a
## build variant's manifest above the build type's (`src/release/`, the one Godot writes), so
## its `tools:node="replace"` elements win. Why not the other ways: Godot rewrites `src/release/`
## after `_export_begin` (an edit there is lost), and a second `uses-feature` with the same name
## from `_get_android_manifest_element_contents()` would be a duplicate element in Godot's own
## manifest. The file lives in the gitignored build template, but this plugin is tracked and
## rewrites it every export, so a fresh `--install-android-build-template` keeps the rule.
## `tools/export_android.sh` checks the merged manifest: both required, and VERSION equal to
## the Vulkan version Godot asks for (Godot 4.7: level 1, 0x401000 = Vulkan 1.1.0).
class AndroidVulkanRequired extends EditorExportPlugin:
	const LEVEL := "1"
	const VERSION := "0x401000"
	## What Android may put in the player's own Google backup (or carry to their next phone): the save, the
	## game NEW GAME replaced, and the settings (wallet.gd PATH and previous_path, settings.gd PATH;
	## check_save.gd compares them). An include list, so everything else in user:// stays out: the
	## statistics' random ID and its queue, the photos, the crash and launch files, the shader cache.
	const KEPT := ["save.cfg", "save.prev.cfg", "settings.cfg"]

	func _get_name() -> String:
		return "NocnaWarszawaAndroidVulkanRequired"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _export_begin(features: PackedStringArray, is_debug: bool, _path: String, _flags: int) -> void:
		if not features.has("android"):
			return
		if not bool(get_option("gradle_build/use_gradle_build")):
			push_error("android vulkan: the Gradle build is off, so the Vulkan features stay optional")
			return
		var dir := str(get_option("gradle_build/gradle_build_directory"))
		if dir.is_empty():
			dir = "res://android/build"
		var variant := "standardDebug" if is_debug else "standardRelease"
		var folder := "%s/src/%s" % [dir, variant]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		var f := FileAccess.open(folder + "/AndroidManifest.xml", FileAccess.WRITE)
		if f == null:
			push_error("android vulkan: can't write %s/AndroidManifest.xml (the Vulkan features stay optional)" % folder)
			return
		f.store_string("\n".join([
			'<?xml version="1.0" encoding="utf-8"?>',
			"<!-- Written by addons/nw_android_export on every Android export; don't edit. -->",
			'<manifest xmlns:android="http://schemas.android.com/apk/res/android"',
			'    xmlns:tools="http://schemas.android.com/tools">',
			'    <uses-feature tools:node="replace" android:name="android.hardware.vulkan.level" android:required="true" android:version="%s" />' % LEVEL,
			'    <uses-feature tools:node="replace" android:name="android.hardware.vulkan.version" android:required="true" android:version="%s" />' % VERSION,
			'    <application android:fullBackupContent="@xml/nw_backup_rules" android:dataExtractionRules="@xml/nw_data_extraction_rules" />',
			"</manifest>",
			"",
		]))
		f.close()
		_backup_rules(folder + "/res/xml")
		print("android vulkan: level %s and version %s required (src/%s/AndroidManifest.xml)" % [LEVEL, VERSION, variant])

	## The two rule files the manifest names: Android 11 and older read the first, 12 and newer the
	## second. `domain="file"` is the app's files folder, which is Godot's user:// on Android.
	func _backup_rules(folder: String) -> void:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		var rows := ""
		for file: String in KEPT:
			rows += '        <include domain="file" path="%s" />\n' % file
		var head := '<?xml version="1.0" encoding="utf-8"?>\n<!-- Written by addons/nw_android_export on every Android export; don\'t edit. -->\n'
		var texts := {
			"nw_backup_rules.xml": head + "<full-backup-content>\n" + rows + "</full-backup-content>\n",
			"nw_data_extraction_rules.xml": head + "<data-extraction-rules>\n    <cloud-backup>\n" + rows + "    </cloud-backup>\n    <device-transfer>\n" + rows + "    </device-transfer>\n</data-extraction-rules>\n",
		}
		for name: String in texts:
			var f := FileAccess.open(folder.path_join(name), FileAccess.WRITE)
			if f == null:
				push_error("android backup: can't write %s/%s" % [folder, name])
				continue
			f.store_string(texts[name])
			f.close()
		print("android backup: only %s" % ", ".join(KEPT))
