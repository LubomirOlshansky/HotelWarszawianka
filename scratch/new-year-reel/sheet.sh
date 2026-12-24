# sheet.sh DIR STEP : tile frames after the lead
rm -f /tmp/ny/t_*.jpg; i=0; for f in $(ls /tmp/ny/$1/*.png | tail -n +${3:-62} | awk "NR%$2==1"); do ffmpeg -v error -y -i $f -vf scale=250:-1 /tmp/ny/t_$(printf %02d $i).jpg; i=$((i+1)); done
ffmpeg -v error -y -i /tmp/ny/t_%02d.jpg -vf "tile=8x$(((i+7)/8))" -frames:v 1 /tmp/ny/$1.jpg
