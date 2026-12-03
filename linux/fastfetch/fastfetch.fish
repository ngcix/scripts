# Đặt logo ngay cạnh modules: tính padding-right theo độ rộng terminal
# 64 = độ rộng khung section, 5 = logo padding-left, 37 = độ rộng logo Arch
function fastfetch --wraps fastfetch
    set -l pad (math "max(0, $COLUMNS - 64 - 5 - 37 - 1)")
    command fastfetch --logo-padding-right $pad $argv
end
