#!/system/bin/sh
# Giới hạn sạc pin: ngắt sạc khi đạt STOP%, sạc lại khi tụt xuống START%.
# Dùng input_suspend (QTI charger): 1 = ngắt nguồn vào, máy chạy bằng pin
# (dòng pin âm, đã kiểm tra trên LG G8); 0 = sạc bình thường.
# Máy vẫn có USB nên vẫn chạy server bình thường.
#
# Tắt tính năng: comment dòng cuối hoặc xóa file trong /data/adb/service.d/ rồi reboot;
# nếu cần sạc ngay: echo 0 > /sys/class/power_supply/battery/input_suspend

STOP=60
START=50
NODE=/sys/class/power_supply/battery/input_suspend
CAP=/sys/class/power_supply/battery/capacity
LOG=/data/local/tmp/arch-charge.log

exec >>"$LOG" 2>&1
echo "=== $(date) === waiting for boot"
until [ "$(getprop sys.boot_completed)" = 1 ]; do
    sleep 5
done
echo "$(date): charge limit ${START}-${STOP}%"

while true; do
    cap=$(cat "$CAP" 2>/dev/null)
    sus=$(cat "$NODE" 2>/dev/null)
    if [ -n "$cap" ] && [ -n "$sus" ]; then
        if [ "$cap" -ge "$STOP" ] && [ "$sus" != 1 ]; then
            echo 1 > "$NODE" && echo "$(date '+%H:%M:%S') cap=$cap%: stop charging (input_suspend=1)"
        elif [ "$cap" -le "$START" ] && [ "$sus" != 0 ]; then
            echo 0 > "$NODE" && echo "$(date '+%H:%M:%S') cap=$cap%: resume charging (input_suspend=0)"
        fi
    fi
    sleep 30
done
