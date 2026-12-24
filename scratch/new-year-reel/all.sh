cd /tmp/ny; export W=1080 H=1920 Q=max
for q in "mirror 124" "front 124" "side 124" "party 124" "clock 124" "rocket 124" "finale 184"; do set -- $q; s=$(date +%s); ./run.sh W_$1 $1 d_$1.json $2 --life=0; echo "DONE $1 $(( $(date +%s)-s )) s"; done
