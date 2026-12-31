#!/bin/zsh
# Prebuild the city, then export the Godot project as an Xcode project in build/ios.
#   tools/export_ios.sh [--portrait] [--release] [--skip-city]
# --release: the release engine, as tools/release.sh exports it (default: the debug engine).
# --skip-city: use the prebuilt city that is there, and stop when it is missing, stale or baked
# with Android's typed fences (the `release` workflow bakes it in a job of its own).
# --portrait: a build for framing Reels (Promo Mode's VERTICAL, promo_mode.gd `set_portrait`):
# its Info.plist lists portrait too and the export carries the `promo_portrait` feature. iOS
# stops an app that turns to an orientation its Info.plist lacks, so the players' builds (no
# flag) stay landscape only, launch screen included; play stays landscape either way
# (project.godot's sensor landscape).
set -e
portrait=0 skip_city=0 export_mode=--export-debug
for arg in "$@"; do
	case $arg in
		--portrait) portrait=1 ;;
		--release) export_mode=--export-release ;;
		--skip-city) skip_city=1 ;;
		*) echo "unknown option: $arg" >&2; exit 2 ;;
	esac
done
cd "${0:A:h}/../game"
# The Autopilot playtest autoload must never ship (tools/autopilot.sh).
if grep -q '^AutopilotPlaytest=' project.godot; then
	echo "Autopilot is on in project.godot: run tools/autopilot.sh off first" >&2; exit 1
fi
# A clone Godot has never opened is imported first (tools/export_android.sh: without it the
# bake can't resolve the add-ons' class names and the export crashes in its first import).
[[ -d .godot/imported ]] || godot --headless --path . --import
# Loop 3c: the map split into 512 m sectors (index.json, sectors/<i>_<j>.json), then each
# sector's scene, the proxies and the index (sectors/s_<i>_<j>.scn, proxies.scn, index.res).
# Loop 3d-1: the GUGiK outputs (lod2.*, terrain.json) are derived too: made first when missing.
if [[ ! -f map/lod2.bin || ! -f map/lod2.json || ! -f map/terrain.json ]]; then
	../tools/setup_map.sh --full
fi
if (( skip_city )); then
	python3 -I ../tools/check_map_data.py --fresh --barriers=panels || { echo "--skip-city: no fresh iPhone city (above)" >&2; exit 1; }
else
	python3 -I ../tools/bake_sectors.py map > /dev/null
	# Not --headless: the headless renderer discards MultiMesh and texture data, which would
	# leave the prebuilt city without trees, cars or AO. This opens a window for a moment.
	godot --path . --resolution 320x180 --script res://tools/bake_city.gd
fi
mkdir -p ../build/ios
if (( portrait )); then
	cp export_presets.cfg ../build/ios/export_presets.cfg.keep
	trap 'mv ../build/ios/export_presets.cfg.keep export_presets.cfg' EXIT
	# The iOS preset is the first: its custom_features carry the feature for the export only.
	perl -0pi -e 's/(name="iOS"\n(?:.*\n)*?custom_features=)""/$1"promo_portrait"/' export_presets.cfg
	grep -q 'custom_features="promo_portrait"' export_presets.cfg || { echo "no iOS custom_features to set" >&2; exit 1; }
fi
# Perf thread (2026-11-23): the build's number and commit for the play stats (play_stats.gd
# BUILD_STAMP; PostHog's app_build said "0.1" for every build). Gitignored, made at each export.
ios_build=$(awk '/^\[preset\.0\.options\]/{f=1} f&&/^application\/version=/{gsub(/.*="|"/,""); print; exit}' export_presets.cfg)
print -r -- "{\"build\": \"${ios_build:-dev}\", \"commit\": \"$(git -C .. rev-parse --short HEAD 2>/dev/null || cat ../COMMIT 2>/dev/null)\"}" > data/build_stamp.json
godot --headless --path . $export_mode "iOS" ../build/ios/NocnaWarszawa.ipa
# Loop 2b: Xcode's Run button attaches the debugger and, by default, Metal API validation and
# GPU frame capture, which make every draw call several times slower on the phone. Switch both
# off in the scheme Godot writes (Product > Scheme > Edit Scheme > Run > Diagnostics/Options).
scheme=../build/ios/NocnaWarszawa.xcodeproj/xcshareddata/xcschemes/NocnaWarszawa.xcscheme
if [[ -f $scheme ]] && ! grep -q enableGPUValidationMode $scheme; then
	perl -0pi -e 's/(<LaunchAction\s+buildConfiguration = "Debug")/$1\n      enableGPUFrameCaptureMode = "3"\n      enableGPUValidationMode = "1"/' $scheme
fi
# The home-screen name: Godot writes the project name with its spaces stripped ("AroundWarsaw")
# into Info.plist, so set the display name ourselves after every export.
for plist in ../build/ios/NocnaWarszawa/*Info.plist(N); do
	plutil -replace CFBundleDisplayName -string "Around Warsaw" $plist
	plutil -replace CFBundleName -string "Around Warsaw" $plist
	if (( portrait )); then
		plutil -replace UISupportedInterfaceOrientations -json \
			'["UIInterfaceOrientationLandscapeRight","UIInterfaceOrientationLandscapeLeft","UIInterfaceOrientationPortrait"]' $plist
	fi
done
if (( portrait )); then
	echo "Portrait build (Promo Mode's VERTICAL): not for TestFlight or the App Store."
fi
echo "Open build/ios/NocnaWarszawa.xcodeproj in Xcode and press Run."
echo "For frame-rate numbers, start the game from the iPhone's home screen (no debugger attached)."
