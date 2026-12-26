#!/bin/zsh
# From a git ref to the beta testers in one command, behind a gate (F, 2026-11-24: the fast path;
# the long overnight process is in docs/BACKLOG.md).
#   tools/release.sh --notes=DIR               the gate, one build, internal TestFlight and Play
#                                              internal testing; remembered as the candidate
#   tools/release.sh --notes=DIR --open-beta --phone-ok="..."   the same, then straight on to the outside testers:
#                                              "Beta test external" and Play open testing
#   tools/release.sh --promote --phone-ok="who, which phones"
#                                              a candidate's own files, not a rebuild, to them later
# The gate, on the exact commit (docs/build-train.md): tools/release_evidence.py proves CI's newest
# `verify` and a nightly of every local step on that very commit (dispatched on the release branch).
# Those steps are not run again here; --thorough runs them on this Mac too (Metal, macOS, and
# `streaming`, which only a Mac runs). A step that fails or only warns stops the build unless
# tools/release_known_red.txt names it with a reason.
# Where the apps are built:
#   default    on this Mac, in a fresh folder outside the checkout (uncommitted work is never touched)
#   --github   by the `release` workflow on GitHub; this Mac fetches, signs and uploads. Once, before
#              the first: python3 -I tools/release_github.py setup --stats-key=game/data/stats_key.json
#              --ref must then be a branch of origin whose head is the commit (a release branch).
#
# usage: tools/release.sh [--ios] [--android] [options]     (neither flag: both)
#   --ref=REF          what to build (default origin/main, fetched first)
#   --dir=PATH         build folder (default /private/tmp/aw-release); wiped and refilled
#   --ios-build=N      force the iOS build number (default: last uploaded + 1)
#   --android-code=N   force the Android version code (default: last uploaded + 1)
#   --github           take the apps GitHub built (above); no bake and no export here
#   --run=ID           the apps of that finished `release` run (after a failed upload; implies --github)
#   --skip-bake        reuse the folder's prebuilt sectors (only with --keep; never for iOS after Android's)
#   --keep             don't wipe the build folder (a re-run after a failed upload)
#   --open-beta        go on to the outside testers once both uploads are in
#   --thorough         the gate with every local step on this Mac too, hours (overnight)
#   --promote          send the candidate, for the stores the candidate has (--ios / --android: only that one)
#   --phone-ok=TEXT    the phone check's record for --promote and --open-beta (promoted.log) (docs/store/release.md)
#   --gate-only        the gate (with --thorough: build folder and bake first), then stop
#   --no-gate          build without the gate: internal only, never becomes a candidate
#   --notes=DIR        what's new: en-GB.txt and pl-PL.txt (up to 500 characters each); step 1 needs it
#   --no-upload        build and sign only (the AAB goes to ~/Downloads, the iOS archive or .ipa stays)
#   --check-keys       only say which keys are there and whether the stores accept them
#
# Keys, none of them in git (docs/store/release.md, "Keys"), all in ~/.config/aroundwarsaw/:
#   release.env        ASC_KEY_ID=... and ASC_ISSUER_ID=...
#   AuthKey_<ID>.p8    the App Store Connect API key
#   play.json          the Google Play service account key
# The iOS archive and export always use Xcode's own sign-in (the Mac's Apple account), never the API
# key: the key (App Manager) cannot use cloud-managed certificates. Without the ASC key the iOS
# upload still works but stops at internal TestFlight;
# without play.json the AAB is left in ~/Downloads for a manual upload.
# Also copied from this checkout: game/data/stats_key.json (the PostHog token), game/icons,
# game/android (the Gradle template), game/map/lod2.* and terrain.json.
#
# The last numbers live in ~/.config/aroundwarsaw/release-numbers (ios=N, android=N); a store
# lookup wins when it is higher. Play production and the App Store are never touched.
set -e
setopt pipefail
self=${0:A}  # the only place $0 is read: after the `cd` below a relative $0 points into the game folder
export LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8  # fastlane refuses other locales
root=${AW_ROOT:-${self:h:h}}  # AW_ROOT: the checkout to copy from
safe_rm=${self:h}/safe_rm.py  # every folder clear goes through it, never `rm -rf $var` (CLAUDE.md)
do_ios=0 do_android=0 ref=origin/main dir=/private/tmp/aw-release
ios_build= android_code= skip_bake=0 keep=0 promote=0 open_beta=0 thorough=0 phone_ok= gate=1 gate_only=0 upload=1 check_keys=0 notes= github=0 run_id=
for arg in "$@"; do
	case $arg in
		--ios) do_ios=1 ;;
		--android) do_android=1 ;;
		--ref=*) ref=${arg#*=} ;;
		--dir=*) dir=${arg#*=} ;;
		--ios-build=*) ios_build=${arg#*=} ;;
		--android-code=*) android_code=${arg#*=} ;;
		--skip-bake) skip_bake=1 ;;
		--keep) keep=1 ;;
		--promote) promote=1 ;;
		--open-beta) open_beta=1 ;;
		--thorough) thorough=1 ;;
		--phone-ok=*) phone_ok=${arg#*=} ;;
		--gate-only) gate_only=1 ;;
		--no-gate) gate=0 ;;
		--notes=*) notes=${${arg#*=}:a} ;;
		--check-keys) check_keys=1 ;;
		--github) github=1 ;;
		--run=*) run_id=${arg#*=} github=1 ;;
		--no-upload) upload=0 ;;
		-h|--help) sed -n '2,/^set -e/p' $0 | sed '$d'; exit 0 ;;
		*) echo "unknown option: $arg" >&2; exit 2 ;;
	esac
done
asked_ios=$do_ios asked_android=$do_android
(( do_ios || do_android )) || { do_ios=1; do_android=1 }
if (( open_beta && ( ! gate || ! upload || gate_only ) )); then echo "--open-beta needs the gate and the upload" >&2; exit 2; fi
if (( open_beta )) && [[ -z ${phone_ok//[[:space:]]/} ]]; then
	echo "--open-beta needs --phone-ok=\"who, which phones\" (docs/store/release.md)" >&2; exit 2
fi
(( gate_only && ! gate )) && { echo "--gate-only and --no-gate contradict" >&2; exit 2 }
(( skip_bake && ! keep )) && { echo "--skip-bake needs --keep" >&2; exit 2 }
(( github && (skip_bake || keep) )) && { echo "--keep and --skip-bake are for a build on this Mac; use --run=ID" >&2; exit 2 }
[[ -z $run_id || $run_id == <-> ]] || { echo "--run takes a run's number" >&2; exit 2 }
(( github )) && [[ $ref != origin/* ]] && { echo "--github needs --ref=origin/BRANCH" >&2; exit 2 }
[[ -n $run_id && -n "$ios_build$android_code" ]] && { echo "--run brings its own build numbers" >&2; exit 2 }
# Without a folder, a bake and local steps of its own: GitHub builds, and CI's evidence is the gate.
local_folder=$(( ! github || thorough ))

team=S6PVT5UP7G
package=com.olshanskysoft.nocnawarszawa
state=$HOME/.config/aroundwarsaw/release-numbers
mkdir -p ${state:h}
[[ -f $state ]] || print -l "ios=0" "android=0" > $state
last() { sed -n "s/^$1=\([0-9]*\)/\1/p" $state }
record() { perl -pi -e "s/^$1=\\d+/$1=$2/" $state }
step() { print -P "\n%B== $*%b" }

# --- keys ----------------------------------------------------------------------------------
conf=$HOME/.config/aroundwarsaw
ios_app=com.olshanskysoft.aroundwarsaw
external_group="Beta test external"
env_value() { [[ -f $conf/release.env ]] && sed -n "s/^$1=[\"']\{0,1\}\([A-Za-z0-9-]*\).*/\1/p" $conf/release.env | tail -1 }
ASC_KEY_ID=${ASC_KEY_ID:-$(env_value ASC_KEY_ID || true)}
ASC_ISSUER_ID=${ASC_ISSUER_ID:-$(env_value ASC_ISSUER_ID || true)}
ASC_KEY_PATH=${ASC_KEY_PATH:-$conf/AuthKey_$ASC_KEY_ID.p8}
PLAY_JSON_KEY=${PLAY_JSON_KEY:-$conf/play.json}
have_fastlane=0; command -v fastlane > /dev/null && have_fastlane=1
export FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_OPT_OUT_USAGE=1
for f in $ASC_KEY_PATH $PLAY_JSON_KEY; do
	if [[ -f $f && $(stat -f %Lp $f) != 600 ]]; then echo "$f must be private: chmod 600 $f" >&2; exit 1; fi
done
asc_args=() asc_json=
if [[ -n $ASC_KEY_ID && -n $ASC_ISSUER_ID && -f $ASC_KEY_PATH ]]; then
	asc_args=(-authenticationKeyPath $ASC_KEY_PATH -authenticationKeyID $ASC_KEY_ID
		-authenticationKeyIssuerID $ASC_ISSUER_ID)
	# fastlane reads the key from a JSON file: a private temporary one, removed on exit.
	asc_json=$(mktemp -t aw-asc)
	trap 'rm -f $asc_json' EXIT
	trap 'exit 130' INT TERM
	python3 -I -c 'import json,sys
print(json.dumps({"key_id":sys.argv[1],"issuer_id":sys.argv[2],"key":open(sys.argv[3]).read()}))' \
		$ASC_KEY_ID $ASC_ISSUER_ID $ASC_KEY_PATH > $asc_json
fi
asc_ready=0; [[ -n $asc_json ]] && (( have_fastlane )) && asc_ready=1
play_ready=0; [[ -f $PLAY_JSON_KEY ]] && (( have_fastlane )) && play_ready=1

# The stores' own latest numbers; empty when there is no key or the lookup fails.
store_ios() {
	(( asc_ready )) || return 0
	fastlane run latest_testflight_build_number app_identifier:$ios_app api_key_path:$asc_json \
		2>/dev/null | sed -n 's/.*Result: \([0-9][0-9]*\).*/\1/p' | tail -1 || true
}
store_android() {
	(( play_ready )) || return 0
	local track
	for track in internal alpha beta production; do
		fastlane run google_play_track_version_codes package_name:$package track:$track \
			json_key:$PLAY_JSON_KEY 2>/dev/null | sed -n 's/.*Result: \[\([0-9, ]*\)\].*/\1/p' \
			| tr -d ' ' | tr ',' '\n' || true
	done | sort -n | tail -1
}
if (( check_keys )); then
	n=$(store_ios); print "App Store Connect key: $( (( asc_ready )) && echo present || echo missing ), last build: ${n:-no answer}"
	n=$(store_android); print "Google Play key: $( (( play_ready )) && echo present || echo missing ), last version code: ${n:-no answer}"
	exit 0
fi
# Step 2: the candidate goes out as it is.
candidate=$conf/candidate
cand() { sed -n "s/^$1=//p" $candidate }
if (( promote )); then
	[[ -f $candidate ]] || { echo "no candidate: run step 1 first" >&2; exit 1 }
	[[ -n $phone_ok ]] || { echo "--promote needs --phone-ok=\"who, which phones\" (docs/store/release.md)" >&2; exit 1 }
	cios=$(cand ios) cand_code=$(cand android) cnotes=$(cand notes) csha=$(cand sha)
	# A store asked for by name, or none at all: nothing would be sent, so it must not say "promoted".
	if (( asked_ios )) && [[ -z $cios ]]; then echo "the candidate $csha has no iOS build" >&2; exit 1; fi
	if (( asked_android )) && [[ -z $cand_code ]]; then echo "the candidate $csha has no Android build" >&2; exit 1; fi
	[[ -n $cios$cand_code ]] || { echo "the candidate $csha has no build" >&2; exit 1 }
	[[ -n $cios ]] || do_ios=0
	[[ -n $cand_code ]] || do_android=0
	if (( do_ios )) && [[ -n $cios ]] && (( ! asc_ready )); then echo "no App Store Connect key" >&2; exit 1; fi
	if (( do_android )) && [[ -n $cand_code ]] && (( ! play_ready )); then echo "no Google Play key" >&2; exit 1; fi
	[[ -s $cnotes/en-GB.txt && -s $cnotes/pl-PL.txt ]] || { echo "the candidate's notes are gone: $cnotes" >&2; exit 1 }
	print "promoting $csha  ios ${cios:--}  android ${cand_code:--}  phone check: $phone_ok"
	if (( do_ios )) && [[ -n $cios ]]; then
		step "iOS build $cios to $external_group"
		# Waits for Apple's processing, writes What to Test, adds the build to the group and sends
		# it to beta review; TestFlight tells the testers once it is approved.
		info=$(python3 -I -c 'import json,sys
d=sys.argv[1]; r=lambda f: open(d+"/"+f+".txt", encoding="utf-8").read().strip()
print(json.dumps({"default":{"whats_new":r("en-GB")},"en-US":{"whats_new":r("en-GB")},"pl":{"whats_new":r("pl-PL")}}))' $cnotes)
		# Apple lists a build only after processing, which can lag the upload: wait up to 40 min.
		waited=0
		listed=$(store_ios)
		until [[ $listed == <-> ]] && (( listed >= cios )); do
			(( waited >= 2400 )) && { echo "Apple still does not list build $cios after 40 min: run --promote again later" >&2; exit 1 }
			print "  waiting for Apple to list build $cios (${waited}s)"
			sleep 60; waited=$(( waited + 60 )); listed=$(store_ios)
		done
		fastlane pilot distribute --api_key_path $asc_json --app_identifier $ios_app \
			--app_platform ios --app_version $(cand version) --build_number $cios \
			--distribute_external true --groups "$external_group" --submit_beta_review true \
			--localized_build_info "$info"
	fi
	if (( do_android )) && [[ -n $cand_code ]]; then
		step "Android $cand_code from internal to open testing"
		empty=$(mktemp -d -t aw-play)
		fastlane supply --package_name $package --json_key $PLAY_JSON_KEY --track internal \
			--track_promote_to beta --track_promote_release_status completed \
			--version_code $cand_code --metadata_path $empty --skip_upload_apk true \
			--skip_upload_aab true --skip_upload_metadata true --skip_upload_images true \
			--skip_upload_screenshots true --skip_upload_changelogs true
	fi
	print "$(date '+%F %T')  $csha  ios=${cios:--} android=${cand_code:--}  ios_sent=$do_ios android_sent=$do_android  phone: $phone_ok" >> $conf/promoted.log
	print "\npromoted: $csha"
	exit 0
fi
if (( open_beta && do_ios && ! asc_ready )) || (( open_beta && do_android && ! play_ready )); then
	echo "--open-beta: a store key or fastlane is missing (--check-keys)" >&2; exit 1
fi
if (( gate && upload && ! gate_only )) && [[ -z $notes ]]; then echo "step 1 needs --notes=DIR (or --no-gate / --no-upload)" >&2; exit 1; fi
if [[ -n $notes ]]; then
	for l in en-GB pl-PL; do
		[[ -s $notes/$l.txt ]] || { echo "missing $notes/$l.txt" >&2; exit 1 }
		(( $(wc -m < $notes/$l.txt) <= 500 )) || { echo "$notes/$l.txt is over 500 characters" >&2; exit 1 }
	done
fi

# --- numbers -------------------------------------------------------------------------------
next_number() {  # next_number <last recorded> <store's latest or empty>
	local n=$1
	if [[ -n $2 ]] && (( $2 > n )); then n=$2; fi
	print $(( n + 1 ))
}
if [[ -n $run_id ]]; then :
else
if (( do_ios )) && [[ -z $ios_build ]]; then ios_build=$(next_number $(last ios) "$(store_ios)"); fi
if (( do_android )) && [[ -z $android_code ]]; then android_code=$(next_number $(last android) "$(store_android)"); fi
fi

# --- build folder --------------------------------------------------------------------------
step "$ref"
if [[ $ref == origin/* ]]; then git -C $root fetch -q origin ${ref#origin/}; fi
full=$(git -C $root rev-parse $ref) sha=${$(git -C $root rev-parse --short $ref)}
if (( keep )) && [[ "$(cat $dir/RELEASE_SHA 2>/dev/null)" != $sha ]]; then
	echo "--keep: $dir holds $(cat $dir/RELEASE_SHA 2>/dev/null || echo nothing), not $sha" >&2; exit 1
fi
# The gate's first half costs nothing, so it comes before the folder: CI evidence for this exact
# commit (tools/release_evidence.py, week review 20 Dec 2026): the newest completed verify run (main's
# push or a workflow_dispatch; a newer red beats an older green, a cancelled one doesn't count) and a
# nightly run of every local step on the same commit, dispatched on the release branch. Never an
# ancestor's results: a later merge or a cherry-pick can break what an older commit passed.
if (( gate )); then
	step "gate: CI evidence on $sha"
	branch=${ref#origin/}  # where release_evidence.py says to dispatch a missing run
	python3 -I ${self:h}/release_evidence.py --sha=$full --branch=$branch \
		--known=${self:h}/release_known_red.txt || { echo "refused: no CI evidence for $sha (above)" >&2; exit 1 }
	# No local step is run again here, so every one must be in the nightly. `streaming` is Mac only and
	# was never part of the fast gate; another step the nightly leaves out needs --thorough.
	if (( ! thorough )); then
		unproven=$(cd ${self:h} && python3 -c 'from ci_tier import NIGHTLY_SKIP
print(*sorted(set(NIGHTLY_SKIP) - {"streaming"}))')
		[[ -z $unproven ]] || { echo "refused: the nightly does not run: $unproven (use --thorough)" >&2; exit 1 }
	fi
fi
if (( ! keep )); then
	step "build folder $dir"
	# --dir must be a folder of its own under a temp root or build/ (it is wiped).
	python3 -I $safe_rm --root /private/tmp --root /tmp --root ${TMPDIR:-/tmp} --root $root/build --mkdir $dir
	# The commit resolved once above, never $ref again: a merge landing meanwhile must not be packaged.
	git -C $root archive $full | tar -x -C $dir
fi
if (( ! keep && local_folder )); then
	for p in game/.godot game/icons game/android game/data/stats_key.json game/map/terrain.json; do
		[[ -e $root/$p ]] || { echo "missing $root/$p (see the header)" >&2; exit 1 }
		rsync -a $root/$p ${dir}/${p:h}/
	done
	cp $root/game/map/lod2.* $dir/game/map/
	[[ -d $root/data ]] && ln -s $root/data $dir/data
fi
(( local_folder )) && { [[ -s $dir/game/data/stats_key.json ]] || { echo "no PostHog token in the build" >&2; exit 1 } }
print "$sha" > $dir/RELEASE_SHA

cd $dir/game
if grep -q '^AutopilotPlaytest=' project.godot; then
	echo "Autopilot is on in project.godot" >&2; exit 1
fi

# --- bake once for both --------------------------------------------------------------------
if (( local_folder && ! skip_bake )); then
	step "import and bake the prebuilt city"
	godot --headless --path . --import > $dir/import.log 2>&1 || true
	python3 -I ../tools/bake_sectors.py map > /dev/null
	# Not --headless: the headless renderer drops MultiMesh and texture data.
	# Android alone bakes its typed walls look here (tools/export_android.sh); with iOS in the
	# same run the iOS panels look is baked first and Android re-bakes before its export.
	look=(); (( do_ios )) || look=(-- --barriers=typed)
	godot --path . --resolution 320x180 --script res://tools/bake_city.gd $look > $dir/bake.log 2>&1
	python3 -I ../tools/check_map_data.py
fi

# --- the gate's second half ----------------------------------------------------------------
# One verify.sh run per step, so a red step is named and none hides another.
if (( gate && thorough )); then
	step "gate: the local steps on this Mac"
	glog=$conf/gate/$sha
	python3 -I $safe_rm --root $conf/gate --mkdir $glog
	red=()
	for s in $(awk '!/^#/ && $2 == "local" { print $1 }' ../tools/ci_steps.txt); do
		code=0
		../tools/verify.sh --only=$s --logs=$glog/$s > $glog/$s.txt 2>&1 || code=$?
		warned=$(grep -cE '^RESULT: PASS .* [1-9][0-9]* warned' $glog/$s.txt || true)
		if (( code == 0 && warned == 0 )) && grep -q '^RESULT: PASS ([1-9]' $glog/$s.txt; then
			print "  pass  $s"
		else
			why=$(sed -n "s/^${s}[[:space:]]*|[[:space:]]*//p" ../tools/release_known_red.txt 2>/dev/null || true)
			if [[ -n $why ]]; then print -r -- "  known ${s}: $why"; else print "  RED   $s ($glog/$s.txt)"; red+=$s; fi
		fi
	done
	(( ${#red} == 0 )) || { echo "refused: red on $sha: $red" >&2; exit 1 }
	print "gate passed on $sha, logs in $glog"
fi
(( gate_only )) && exit 0

# --- GitHub's apps -------------------------------------------------------------------------
if (( github )); then
	step "the apps GitHub built from $sha"
	fetch=(--sha=$full --branch=${ref#origin/} --dir=$dir)
	if [[ -n $run_id ]]; then
		which=(); (( do_ios )) && which+=ios; (( do_android )) && which+=android
		fetch+=(--run=$run_id --platforms=${(j:,:)which})
	else
		(( do_ios )) && fetch+=(--ios-build=$ios_build)
		(( do_android )) && fetch+=(--android-code=$android_code)
	fi
	fetched=$dir/build/github.txt
	mkdir -p $dir/build
	python3 -I ${self:h}/release_github.py fetch $fetch > $fetched || { echo "refused: no apps from GitHub (above)" >&2; exit 1 }
	github_said() { sed -n "s/^$1=//p" $fetched }
	(( do_ios )) && ios_build=$(github_said ios_build) ios_tar=$(github_said ios_file)
	(( do_android )) && android_code=$(github_said android_code) android_built=$(github_said android_file)
	print "release run $(github_said run)"
	if (( upload )); then
		(( do_ios )) && (( ios_build <= $(last ios) )) && { echo "iOS build $ios_build was uploaded already" >&2; exit 1 }
		(( do_android )) && (( android_code <= $(last android) )) && { echo "Android code $android_code was uploaded already" >&2; exit 1 }
	fi
fi

# --- signing and upload, the same for both ways of building --------------------------------
# $1: the .xcarchive of build $ios_build.
upload_ios() {
	local archive=$1 got destination=upload log=$dir/ios-upload.log
	got=$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleVersion' $archive/Info.plist)
	[[ $got == $ios_build ]] || { echo "archive has build $got, expected $ios_build" >&2; exit 1 }
	# A build on this Mac is signed already (the archive); GitHub's is not, so without an upload it
	# is still exported once, to a signed .ipa.
	(( upload || github )) || return 0
	(( upload )) || destination=export log=$dir/ios-sign.log
	# No $asc_args here: the API key (App Manager) cannot use the cloud-managed distribution
	# certificate ("Cloud signing permission error", build 16); the Xcode account sign-in can.
	cat > $dir/build/ExportOptions.plist <<-EOF
	<?xml version="1.0" encoding="UTF-8"?>
	<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
	<plist version="1.0"><dict>
		<key>method</key><string>app-store-connect</string>
		<key>destination</key><string>$destination</string>
		<key>signingStyle</key><string>automatic</string>
		<key>teamID</key><string>$team</string>
		<key>uploadSymbols</key><true/>
		<key>manageAppVersionAndBuildNumber</key><false/>
	</dict></plist>
	EOF
	xcodebuild -exportArchive -archivePath $archive -exportOptionsPlist $dir/build/ExportOptions.plist \
		-exportPath $dir/build/ios-$destination -allowProvisioningUpdates \
		> $log 2>&1 || { tail -30 $log; exit 1 }
	grep -qE 'Upload succeeded|EXPORT SUCCEEDED' $log || { tail -30 $log; exit 1 }
	if (( ! upload )); then
		print "iOS build $ios_build signed, not uploaded: $dir/build/ios-export"
		return 0
	fi
	record ios $ios_build
	print "iOS build $ios_build uploaded to App Store Connect (internal TestFlight after processing)"
	short=$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleShortVersionString' $archive/Info.plist)
	sent_ios=$ios_build
}
# $1: the signed AAB of $android_code.
upload_android() {
	local aab=$1
	cp $aab ~/Downloads/
	print "AAB: ~/Downloads/${aab:t}"
	(( upload )) || return 0
	if (( play_ready )); then
		local meta=$dir/build/play-metadata skip_notes=true l
		python3 -I $safe_rm --root $dir/build --mkdir $meta
		if [[ -n $notes ]]; then
			skip_notes=false
			for l in en-GB pl-PL; do
				mkdir -p $meta/$l/changelogs
				cp $notes/$l.txt $meta/$l/changelogs/$android_code.txt
			done
		fi
		fastlane supply --package_name $package --aab $aab --track internal \
			--release_status completed --json_key $PLAY_JSON_KEY --metadata_path $meta \
			--skip_upload_metadata true --skip_upload_images true --timeout 900 \
			--skip_upload_screenshots true --skip_upload_changelogs $skip_notes
		record android $android_code
		sent_android=$android_code
		print "Play internal testing: version code $android_code"
	else
		record android $android_code
		print "No Google Play key (or no fastlane): upload ~/Downloads/${aab:t} in Play Console,"
		print "Testing > Open testing > Create new release."
	fi
}

if (( github )); then
	if (( do_ios )); then
		step "iOS build $ios_build: sign"
		tar -xzf $ios_tar -C $dir/build
		archive=$dir/build/AroundWarsaw-$ios_build.xcarchive
		mv $dir/build/AroundWarsaw.xcarchive $archive
		upload_ios $archive
	fi
	if (( do_android )); then
		step "Android version code $android_code: sign with the upload key"
		# jarsigner and keytool of the same Java Godot builds with.
		if [[ -z $JAVA_HOME ]]; then
			JAVA_HOME=$(sed -n 's|^export/android/java_sdk_path = "\(.*\)"|\1|p' \
				$HOME/Library/Application\ Support/Godot/editor_settings-4*.tres(N) /dev/null | tail -1)
			[[ -n $JAVA_HOME ]] && export JAVA_HOME || unset JAVA_HOME
		fi
		key=$HOME/.android-keys/nocnawarszawa-upload.jks
		[[ -f $key ]] || { echo "no upload key at $key" >&2; exit 1 }
		aab=$dir/build/${${android_built:t}%-TESTKEY.aab}.aab
		cp $android_built $aab
		# The password only in this one command's environment, never an argument or a file.
		password=$(security find-generic-password -a upload -s nocnawarszawa-android-upload -w) \
			|| { echo "the upload key's password is not in the login keychain" >&2; exit 1 }
		AW_KEYSTORE_PASSWORD=$password python3 -I ${self:h}/release_github.py sign-aab $aab --keystore=$key
		unset password
		upload_android $aab
	fi
else

# --- numbers into the build folder ---------------------------------------------------------
# The numbers and icon lines live only in the build folder's preset (main's preset never
# carries them: tools/store_presets.py).
python3 -I ${self:h}/store_presets.py $dir/game/export_presets.cfg \
	--ios-build=${ios_build:-} --android-code=${android_code:-}
print "commit $sha  ios build ${ios_build:--}  android code ${android_code:--}"

# --- iOS -----------------------------------------------------------------------------------
if (( do_ios )); then
	step "iOS build $ios_build"
	# Android's bake leaves typed fences in the folder: an iPhone app must not be made from it.
	python3 -I ../tools/check_map_data.py --fresh --barriers=panels \
		|| { echo "refused: the folder's city is not the iPhone's (run without --skip-bake)" >&2; exit 1 }
	mkdir -p ../build/ios
	# Fix 3a (2026-12-10): the play stats' and the feedback card's build name (play_stats.gd
	# BUILD_STAMP). export_ios.sh and export_android.sh write it, but this folder is a git archive
	# (the stamp is gitignored) and the iOS build exports here directly: without it a store build said
	# "(dev)", or the Android number of a --keep folder. Same format as export_ios.sh; the Android
	# export below writes its own.
	print -r -- "{\"build\": \"$ios_build\", \"commit\": \"$sha\"}" > data/build_stamp.json
	grep -q "\"build\": \"$ios_build\"" data/build_stamp.json || { echo "data/build_stamp.json lacks iOS build $ios_build" >&2; exit 1 }
	# Godot exports the Xcode project only (export_project_only): its closing "export failed"
	# about the .ipa is expected, so the project itself is checked instead.
	godot --headless --path . --export-release "iOS" ../build/ios/NocnaWarszawa.ipa > $dir/ios-export.log 2>&1 || true
	if grep -q 'ERROR.*[Ii]con' $dir/ios-export.log; then echo "icon error, see $dir/ios-export.log" >&2; exit 1; fi
	[[ -d ../build/ios/NocnaWarszawa.xcodeproj ]] || { echo "no Xcode project, see $dir/ios-export.log" >&2; exit 1 }
	for plist in ../build/ios/NocnaWarszawa/*-Info.plist; do
		plutil -replace CFBundleDisplayName -string "Around Warsaw" $plist
		plutil -replace CFBundleName -string "Around Warsaw" $plist
	done
	archive=$dir/build/AroundWarsaw-$ios_build.xcarchive
	xcodebuild -project ../build/ios/NocnaWarszawa.xcodeproj -scheme NocnaWarszawa \
		-configuration Release -destination generic/platform=iOS -archivePath $archive \
		-allowProvisioningUpdates $asc_args CODE_SIGN_IDENTITY="Apple Development" archive \
		> $dir/ios-archive.log 2>&1 || { tail -30 $dir/ios-archive.log; exit 1 }
	upload_ios $archive
fi

# --- Android -------------------------------------------------------------------------------
if (( do_android )); then
	step "Android version code $android_code"
	# Walls look (2026-12-05, #1368): Android ships the prebuilt city with typed fences, not the
	# palette's panels, which old Adreno GPUs can't draw in a prebuilt city. --skip-city below
	# would package whatever the folder holds, so a run that baked panels for iOS, or that kept
	# an earlier folder's bake (--skip-bake), re-bakes here.
	if (( do_ios || skip_bake )); then
		godot --path . --resolution 320x180 --script res://tools/bake_city.gd -- --barriers=typed > $dir/bake-android.log 2>&1
	fi
	../tools/export_android.sh --skip-city
	aab=$(ls ../build/android/nocnawarszawa-*-$android_code.aab)
	upload_android $aab
fi
fi  # built on this Mac
if (( gate && upload )); then
	# The candidate keeps its own copy of the notes: step 2 must not pick up later ones.
	python3 -I $safe_rm --root $conf $conf/candidate-notes; cp -R $notes $conf/candidate-notes
	print -l "sha=$sha" "ios=${sent_ios:-}" "android=${sent_android:-}" "version=${short:-}" \
		"notes=$conf/candidate-notes" > $candidate
	if (( open_beta )); then
		(( do_ios && do_android )) && which=() || { (( do_ios )) && which=(--ios) || which=(--android) }
		AW_ROOT=$root zsh $self --promote $which --phone-ok="$phone_ok"
		print "\ndone: $sha"; exit 0
	fi
	print "\ncandidate: $sha. After the phone check: tools/release.sh --promote --phone-ok=\"...\""
fi
print "\ndone: $sha"
