#!/bin/zsh
# The preflight before any phone run on the Mac (docs/build-train.md, week review 20 Dec 2026): which
# phones the Mac can reach now, and whether the disk has room for a build. During build 21, phone runs
# kept failing late ("A56 not visible", "iPhone 11 locked", "16PM unavailable", the disk full at 3 GB),
# each found only after a 30-minute build. Read-only: it lists, it never installs, unlocks or deletes.
#
# usage: tools/phones_status.sh [--need=ios,android] [--min-gb=20]
#   exit 0: every needed kind of phone is reachable and the disk has --min-gb free; 1: not
need=() min_gb=20
for arg in "$@"; do
	case $arg in
		--need=*) need=(${(s:,:)${arg#*=}}) ;;
		--min-gb=*) min_gb=${arg#*=} ;;
		-h|--help) sed -n '2,/^need=/p' $0 | sed '$d'; exit 0 ;;
		*) echo "unknown option: $arg" >&2; exit 2 ;;
	esac
done
bad=0
print "== iPhones (xcrun devicectl)"
ios_ok=0
if command -v xcrun > /dev/null; then
	out=$(xcrun devicectl list devices 2>/dev/null)
	print -r -- "$out" | sed -n '1,20p'
	# "available (paired)" is ready; "unavailable" is usually a locked phone or one off the cable.
	print -r -- "$out" | grep -q 'available (paired)' && ios_ok=1
	print -r -- "$out" | grep -q 'unavailable' && print "  hint: an unavailable iPhone is usually locked or unplugged: unlock it and keep it on the cable; Developer Mode must be on"
else
	print "  no xcrun (not a Mac)"
fi
print "\n== Android (adb)"
android_ok=0
if command -v adb > /dev/null; then
	out=$(adb devices -l 2>/dev/null | sed 1d | sed '/^$/d')
	print -r -- "${out:-  none}"
	print -r -- "$out" | grep -q ' device ' && android_ok=1
	print -r -- "$out" | grep -q 'unauthorized' && print "  hint: unauthorized: accept the USB debugging prompt on the phone"
else
	print "  no adb"
fi
print "\n== Disk"
free_gb=$(df -g $HOME 2>/dev/null | awk 'NR==2 {print $4}')
[[ -z $free_gb ]] && free_gb=$(( $(df -k $HOME | awk 'NR==2 {print $4}') / 1048576 ))
print "  $free_gb GB free in $HOME (need $min_gb)"
if (( free_gb < min_gb )); then
	print "  LOW: a full city build needs about 15 GB; clear old build folders through tools/safe_rm.py (never a bare recursive delete)"
	bad=1
fi
for k in $need; do
	case $k in
		ios) (( ios_ok )) || { print "MISSING: no available iPhone"; bad=1 } ;;
		android) (( android_ok )) || { print "MISSING: no Android phone on adb"; bad=1 } ;;
	esac
done
print "\nphones_status: $( (( bad )) && echo NOT READY || echo OK )"
exit $bad
