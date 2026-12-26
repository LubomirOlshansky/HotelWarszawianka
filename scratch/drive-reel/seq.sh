cd /home/user/hotelwarszawianka
for s in phone:36 windscreen:36 arm:30 kebab:66; do
 n=${s%:*}; rm -rf /tmp/drive/s_$n
 xvfb-run -a -s "-screen 0 1280x720x24" godot --path game --quit-after 20000 --script res://tools/film_drive_sheet.gd -- --nosave --sunglasses --seq=$n --frames=${s#*:} --out=/tmp/drive/s_$n > /tmp/drive/s_$n.log 2>&1
 echo $n $(ls /tmp/drive/s_$n | wc -l)
done
