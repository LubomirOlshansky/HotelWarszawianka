#!/bin/zsh
# Prebuild the city, then export the signed Android App Bundle for Google Play:
# build/android/nocnawarszawa-<version name>-<version code>.aab (the "Android" preset).
#
# usage: tools/export_android.sh [--skip-city] [--apk | --release-apk [--apk-args='ARGS'] | --test-key]
#   --skip-city  don't re-split the map or rebuild the prebuilt sectors when they are already
#                there and match their inputs (loop 3d-1: they are derived, not tracked, so
#                tools/setup_map.sh --if-needed still makes them when missing or stale)
#   --apk        a debug APK instead (build/android/nocnawarszawa-debug.apk, debug keystore),
#                for `adb install` on a test phone. It carries its OWN package id (DEV_PACKAGE
#                below) and the name "Around Warsaw DEV", never the Play id: a debug-signed build
#                under the Play package makes every later Google Play update fail on that phone
#                (INSTALL_FAILED_UPDATE_INCOMPATIBLE, the signatures differ) until the app is
#                uninstalled (the Nothing phone, 2026-12-21). tools/check_architecture.py rule 6.
#   --release-apk  a release-template APK (build/android/nocnawarszawa-release-test.apk), also under
#                the DEV id. Set GODOT_ANDROID_KEYSTORE_DEBUG_PATH, _USER and _PASSWORD for its signing.
#   --apk-args   launch arguments for that release APK, for example '--quit-after 6000 -- --nosave --probe'.
#                The temporary Android preset uses the same release_smoke feature as the Linux smoke.
#   --test-key   the same release AAB signed with a key made for this run and thrown away, named
#                ...-TESTKEY.aab: proves the build where the upload key isn't (the `release`
#                workflow). Play refuses it.
#
# Needs (README, "Android (Google Play)"): Godot 4.7.2's Android export templates, the Android
# SDK and a JDK set in Godot's editor settings, and the upload key at
# ~/.android-keys/nocnawarszawa-upload.jks with its password in the login keychain
# (service nocnawarszawa-android-upload, account upload). No key, user or password is ever
# written to export_presets.cfg: Godot reads them from the environment below.
set -e
# The package id of the test APKs: a second app beside the Play one, same game, own data.
DEV_PACKAGE=com.olshanskysoft.nocnawarszawa.dev
skip_city=0
apk=0
release_apk=0
apk_args=''
test_key=0
for arg in "$@"; do
	case $arg in
		--skip-city) skip_city=1 ;;
		--apk) apk=1 ;;
		--release-apk) release_apk=1 ;;
		--apk-args=*) apk_args=${arg#--apk-args=} ;;
		--test-key) test_key=1 ;;
		*) echo "unknown option: $arg"; exit 2 ;;
	esac
done
(( apk + release_apk + test_key > 1 )) && { echo "choose one of --apk, --release-apk and --test-key" >&2; exit 2; }
[[ -z $apk_args || $release_apk == 1 ]] || { echo "--apk-args requires --release-apk" >&2; exit 2; }
if (( release_apk )); then
	: "${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:?set the debug keystore path for --release-apk}"
	: "${GODOT_ANDROID_KEYSTORE_DEBUG_USER:?set the debug keystore alias for --release-apk}"
	: "${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:?set the debug keystore password for --release-apk}"
	test_keystore=${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:A}
	[[ -f $test_keystore ]] || { echo "debug keystore file missing" >&2; exit 2; }
	apk=1
fi
cd "${0:A:h}/../game"
# The Autopilot playtest autoload must never ship (tools/autopilot.sh).
if grep -q '^AutopilotPlaytest=' project.godot; then
	echo "Autopilot is on in project.godot: run tools/autopilot.sh off first" >&2; exit 1
fi

# Both APK modes temporarily edit the preset. Serialize exports in this tree, including the AAB.
mkdir -p ../build/android
export_lock=../build/android/.export.lock
mkdir $export_lock || { echo "another Android export is running (or left $export_lock)" >&2; exit 1; }
ks_dir=''
cleanup() {
	if [[ -f $export_lock/presets.original ]]; then
		mv $export_lock/presets.original export_presets.cfg || return
	fi
	rm -f $export_lock/presets.test
	rmdir $export_lock
	if [[ -n $ks_dir ]]; then
		rm -f $ks_dir/test.jks
		rmdir $ks_dir
	fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# The version comes from the preset, so the file name and Play's version code always agree.
opts=$(awk 'f&&/^\[preset\.[0-9]+\]/{exit} /^\[preset\.[0-9]+\]/{s=0} /^name="Android"/{s=1}
	s&&/^\[preset\.[0-9]+\.options\]/{f=1} f' export_presets.cfg)
[[ -n $opts ]] || { echo "no \"Android\" preset in game/export_presets.cfg"; exit 1; }
vname=$(print -r -- $opts | sed -n 's/^version\/name="\(.*\)"/\1/p')
vcode=$(print -r -- $opts | sed -n 's/^version\/code=\([0-9]*\)/\1/p')
package=$(print -r -- $opts | sed -n 's/^package\/unique_name="\(.*\)"/\1/p')
[[ -n $package && $package != $DEV_PACKAGE ]] || { echo "restore the Play package id in export_presets.cfg" >&2; exit 1; }
# Perf thread (2026-11-23): the version code and commit for the play stats (play_stats.gd
# BUILD_STAMP; PostHog's app_build said "0.1" for every build). Gitignored, made at each export.
print -r -- "{\"build\": \"${vcode:-dev}\", \"commit\": \"$(cat ../RELEASE_SHA 2>/dev/null || git -C .. rev-parse --short HEAD 2>/dev/null || cat ../COMMIT 2>/dev/null)\"}" > data/build_stamp.json

# A clone Godot has never opened must be imported first: bake_city.gd on an unimported project
# can't resolve the add-ons' class names (PhantomCameraHost) and the export then crashes in its
# own first import (seen 2026-10-30 in a fresh clone).
[[ -d .godot/imported ]] || godot --headless --path . --import
# Loop 3d-1: the GUGiK outputs (lod2.*, terrain.json) are derived too: made first when missing.
if [[ ! -f map/lod2.bin || ! -f map/lod2.json || ! -f map/terrain.json ]]; then
	../tools/setup_map.sh --full
fi
# --skip-city reuses a city only when it is fresh AND baked with typed fences (daily review
# 2026-12-17, platform #1: an iOS city, baked with panels, was packaged as it was); any other
# state falls through to the bake below.
if (( skip_city )) && python3 -I ../tools/check_map_data.py --fresh --barriers=typed; then
	:
else
	# The same two steps as tools/export_ios.sh: the map split into 512 m sectors, then each
	# sector's scene, the proxies and the index. Not --headless: the headless renderer discards
	# MultiMesh and texture data. This opens a window for a moment.
	python3 -I ../tools/bake_sectors.py map > /dev/null
	# Walls look (2026-12-05): Android bakes its prebuilt city with typed fences, not the palette's
	# panels. GpuQuirks.panels() turns panels off on old Adreno GPUs (6xx and below), but only the
	# runtime city asks it; a prebuilt city carries the look it was baked in. Typed is the same city
	# with fences in the city mesh, so every Android phone gets a look that draws on its GPU.
	godot --path . --resolution 320x180 --script res://tools/bake_city.gd -- --barriers=typed
fi

# The launch's shaders, translated here instead of on the phone at its first start (about 2 minutes; opens a
# window for a moment). addons/nw_android_export puts them into the app.
python3 -I ../tools/bake_shaders.py --platform=Android

# Godot writes .build_version before extracting the template. A matching version can still
# lack the files Gradle needs after an interruption. Move that tree aside before reinstalling.
template=(--install-android-build-template)
if [[ -d android/build ]]; then
	engine=$(godot --version)
	engine=${engine%%.official*}
	had=''
	[[ ! -f android/.build_version ]] || had=$(cat android/.build_version)
	if [[ $had == $engine && -s android/build/build.gradle && -s android/build/settings.gradle \
		&& -s android/build/config.gradle && -s android/build/gradlew && -x android/build/gradlew \
		&& -s android/build/assetPackInstallTime/build.gradle \
		&& -s android/build/gradle/wrapper/gradle-wrapper.jar \
		&& -s android/build/gradle/wrapper/gradle-wrapper.properties ]] \
		&& unzip -tq android/build/gradle/wrapper/gradle-wrapper.jar > /dev/null 2>&1; then
		template=()
	else
		backup=$(mktemp -d ../build/android/template.XXXXXX)
		mv android/build "$backup"
		echo "android template: stale or incomplete (${had:-unversioned}), moved to $backup, installing $engine"
	fi
fi

if (( ! apk || release_apk )); then
	merged=android/build/build/intermediates/merged_manifests/standardRelease/processStandardReleaseManifest/AndroidManifest.xml
	rm -f $merged
fi

if (( apk )); then
	# Change only the Android preset, including when the iOS and Linux presets precede or follow it.
	out=../build/android/nocnawarszawa-debug.apk
	(( release_apk )) && out=../build/android/nocnawarszawa-release-test.apk
	rm -f $out
	DEV_PACKAGE=$DEV_PACKAGE APK_ARGS=$apk_args perl -0777 -ne '
		my @presets = split /(?=^\[preset\.\d+\]$)/m;
		my $changed = 0;
		for my $preset (@presets) {
			next unless $preset =~ /^name="Android"$/m;
			$preset =~ s{^gradle_build/export_format=1$}{gradle_build/export_format=0}m or die "Android preset needs AAB format\n";
			$preset =~ s{^package/unique_name="[^"]*"$}{package/unique_name="$ENV{DEV_PACKAGE}"}m or die "missing Android package id\n";
			$preset =~ s{^package/name="[^"]*"$}{package/name="Around Warsaw DEV"}m or die "missing Android app name\n";
			if (length $ENV{APK_ARGS}) {
				$preset =~ s{^custom_features=""$}{custom_features="release_smoke"}m or die "Android preset has custom features\n";
				my $args = $ENV{APK_ARGS};
				$args =~ s/(["\\])/\\$1/g;
				die "use one line of APK arguments\n" if $args =~ /[\r\n]/;
				my $line = qq(command_line/extra_args="$args");
				$preset =~ s{^command_line/extra_args=.*$}{$line}m or $preset =~ s{^(\[preset\.\d+\.options\])$}{$1\n$line}m;
			}
			$changed++;
		}
		die "expected one Android preset\n" unless $changed == 1;
		print @presets;
	' export_presets.cfg > $export_lock/presets.test
	mv export_presets.cfg $export_lock/presets.original
	mv $export_lock/presets.test export_presets.cfg
	package=$DEV_PACKAGE
	if (( release_apk )); then
		GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$test_keystore \
		GODOT_ANDROID_KEYSTORE_RELEASE_USER=$GODOT_ANDROID_KEYSTORE_DEBUG_USER \
		GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD \
			godot --headless --path . $template --export-release "Android" $out
	else
		godot --headless --path . $template --export-debug "Android" $out
	fi
else
	out=../build/android/nocnawarszawa-$vname-$vcode.aab
	export GODOT_ANDROID_KEYSTORE_RELEASE_USER=upload
	if (( test_key )); then
		out=${out%.aab}-TESTKEY.aab
		ks_dir=$(mktemp -d "${TMPDIR:-/tmp}/aw-testkey.XXXXXX")
		ks=$ks_dir/test.jks
		GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$(openssl rand -hex 16)
		export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
		keytool -genkeypair -keystore $ks -alias upload -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD \
			-keyalg RSA -keysize 2048 -validity 2 -dname "CN=throwaway test key" 2> /dev/null
	else
		ks=$HOME/.android-keys/nocnawarszawa-upload.jks
		[[ -f $ks ]] || { echo "no upload key at $ks (README, \"Android (Google Play)\")"; exit 1; }
		GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$(security find-generic-password -a upload \
			-s nocnawarszawa-android-upload -w) || { echo "the upload key's password is not in the login keychain"; exit 1; }
		export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
	fi
	export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$ks
	rm -f $out
	godot --headless --path . $template --export-release "Android" $out
	unset GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
fi

if (( ! apk || release_apk )); then
	# Play offers the game only to phones with Vulkan (addons/nw_android_export marks Godot's
	# two Vulkan uses-features required): refuse a release export whose merged manifest lost that.
	required=$(perl -0ne 'my @r = /<uses-feature[^>]*?"android\.hardware\.vulkan\.(?:level|version)"[^>]*?android:required="true"/g; print scalar @r' $merged 2>/dev/null)
	# ...and at the Vulkan version Godot itself asks for (its line in src/release/, required="false").
	vk_version() {
		perl -0ne 'print $1 if /<uses-feature[^>]*?"android\.hardware\.vulkan\.version"[^>]*?android:version="([^"]+)"/' $1 2>/dev/null
	}
	godot_vk=$(vk_version android/build/src/release/AndroidManifest.xml)
	merged_vk=$(vk_version $merged)
	if [[ $required != 2 || -z $godot_vk || $godot_vk != $merged_vk ]]; then
		rm -f $out
		echo "export failed: the Vulkan uses-features in $merged are not both required at Godot's"
		echo "version (required: ${required:-0} of 2; Godot asks for ${godot_vk:-?}, the export has ${merged_vk:-?}):"
		echo "see game/addons/nw_android_export/plugin.gd"
		exit 1
	fi
	echo "vulkan: android.hardware.vulkan.level and .version ($merged_vk) required"
	# The save backup (ADR-0052): allowed, and only by our two include lists. Backup on without them
	# would copy the statistics' random ID and the photos too, so such an export is refused.
	for want in 'android:allowBackup="true"' 'android:fullBackupContent="@xml/nw_backup_rules"' 'android:dataExtractionRules="@xml/nw_data_extraction_rules"'; do
		if ! grep -qF "$want" $merged; then
			rm -f $out
			echo "export failed: $merged lacks $want (game/addons/nw_android_export/plugin.gd)"
			exit 1
		fi
	done
	for rules in nw_backup_rules nw_data_extraction_rules; do
		if ! grep -q 'path="save.cfg"' android/build/src/standardRelease/res/xml/$rules.xml; then
			rm -f $out
			echo "export failed: no save.cfg in $rules.xml (game/addons/nw_android_export/plugin.gd)"
			exit 1
		fi
	done
	echo "backup: only the save and the settings (allowBackup with both rule files)"
fi

[[ -f $out ]] || { echo "export failed: no $out"; exit 1; }
echo "built: build/android/${out:t}"
bytes=$(( $(wc -c < $out) ))
echo "size: $(( bytes / 1048576 )) MB ($bytes bytes)"
echo "package: $package  version: $vname ($vcode)"
