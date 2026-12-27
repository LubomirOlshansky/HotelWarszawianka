# run.sh OUT WIDTH HEIGHT QUALITY SHOTS.json LOOK...  (AW_STILL=0.5 for one picture a shot, AW_ONLY=a,b)
H=$(dirname $(readlink -f $0)); O=$1 W=$2 T=$3 Q=$4 S=$5; shift 5
cd ${G:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}; mkdir -p $O /tmp/mesa
export MESA_SHADER_CACHE_DIR=/tmp/mesa AW_OUT=$O AW_SHOTS=$S
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\nwindow/stretch/mode="viewport"\n' $W $T $W $T > game/override.cfg
xvfb-run -a -s "-screen 0 1200x2000x24" godot --path game --rendering-method forward_plus --fixed-fps 30 -s ${RIG:-$H/fly.gd} -- --nosave --notitle --nohud --no-touch --no-input --prebuilt --quality=$Q --governor=off --camview=0 --size=${SIZE:-300} --lines=$T --weather=clear --people=60 "$@" > $O.log 2>&1
grep -E "fly:|SCRIPT ERROR|Parse|at: " $O.log | head -${LINES_MAX:-25}
