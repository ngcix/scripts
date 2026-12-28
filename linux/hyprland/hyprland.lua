-- Hyprland (0.57+, cấu hình Lua) — phiên thử song song với Wayfire.
-- Mục tiêu: điều khiển 1 ngón qua Apollo/Artemis, kiểu iOS/OneUI.
-- Cài vào ~/.config/hypr/hyprland.lua (install.sh làm việc này).
-- Tự nạp lại khi lưu file; nạp tay: hyprctl reload hoặc Super+R.

------------------
---- MONITORS ----
------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-------------------
---- CHƯƠNG TRÌNH --
-------------------
local terminal = "alacritty"
local launcher = "sh -c 'pkill -x nwg-drawer || nwg-drawer -term alacritty'"
local wallpaper = os.getenv("HOME") .. "/.local/bin/wayfire-wallpaper" -- dùng chung với Wayfire (swaybg)

-- "scrolling": cửa sổ xếp thành dải cuộn ngang (giống thẻ/niri), vuốt dọc mép dưới để lướt.
-- "dwindle": tiling cổ điển. Cửa sổ nổi: Super+V.
local layout = "scrolling"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpm reload -n") -- nạp plugin hyprgrass + Hyprspace (báo lỗi nếu cần build lại)
    hl.exec_cmd(wallpaper)
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------
---- GIAO DIỆN ----
-----------------------
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = "rgba(5294e2ee)",
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = true,
        layout = layout,
    },
    decoration = {
        rounding = 12,
        shadow = { enabled = true, range = 8, render_power = 3, color = 0xee1a1a1a },
        blur = { enabled = false }, -- nhẹ cho iGPU + encode libx264
    },
    animations = { enabled = true },
    scrolling = {
        fullscreen_on_one_column = true,
        column_width = 0.85,   -- để lộ mép cửa sổ bên cạnh như thẻ
        focus_fit_method = 0,  -- cửa sổ đang chọn luôn ở giữa
    },
    dwindle = { preserve_split = true },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
    },
    gestures = {
        workspace_swipe_cancel_ratio = 0.15,
    },
})

-- Animation nhanh (speed tính bằng 1/10 giây, nhỏ hơn = nhanh hơn).
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "easeOutQuint" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "easeOutQuint", style = "slide" })

-------------------
---- PHÍM TẮT ----
-------------------
local mod = "SUPER"

local function overview()
    if hl.plugin and hl.plugin.overview then
        hl.plugin.overview.toggle()
    end
end

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + TAB", overview)
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"))

hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))

for i = 1, 4 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-------------------------------
---- CẢM ỨNG (1 ngón) ----
-------------------------------
-- Touchscreen built-in: 3 ngón vuốt ngang = đổi workspace.
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Plugin hyprgrass: chỉ có sau khi `hyprpm reload` nạp xong (config tự nạp lại).
if hl.plugin and hl.plugin.hyprgrass then
    hl.config({
        plugin = {
            hyprgrass = {
                sensitivity = 4.0,   -- tablet nên để cao
                edge_margin = 30,    -- px tính là "mép" (Wayfire đang dùng ~3%)
                long_press_delay = 400,
                hold_touches = true,
            },
        },
    })

    local hg = hl.plugin.hyprgrass

    -- Mép trái/phải vuốt vào trong: đóng cửa sổ hiện tại
    hg.bind({ pattern = { kind = "edge", origin = "left", direction = "right" }, action = hl.dsp.window.close() })
    hg.bind({ pattern = { kind = "edge", origin = "right", direction = "left" }, action = hl.dsp.window.close() })
    -- Mép trên vuốt xuống: danh sách app (nwg-drawer)
    hg.bind({ pattern = { kind = "edge", origin = "up", direction = "down" }, action = hl.dsp.exec_cmd(launcher) })
    -- Mép dưới vuốt lên: tổng quan (Hyprspace)
    hg.bind({ pattern = { kind = "edge", origin = "down", direction = "up" }, action = overview })
    -- Mép dưới vuốt ngang: kéo dải cửa sổ theo ngón tay (như thanh home iOS), chỉ với layout scrolling
    hg.gesture({ pattern = { kind = "edge", origin = "down", direction = "horizontal" }, action = "scroll_move" })
    -- Giữ 3 ngón: kéo cửa sổ
    hg.bind({ pattern = { kind = "longpress", fingers = 3 }, action = hl.dsp.window.drag(), mouse = true })
end

-- Plugin Hyprspace (tổng quan workspace)
if hl.plugin and hl.plugin.overview then
    hl.config({
        plugin = {
            overview = {
                autoDrag = true,
                exitOnClick = true,
                exitOnSwitch = true,
                showNewWorkspace = true,
                showEmptyWorkspace = false,
                hideRealLayers = false,
            },
        },
    })
end

-------------------
---- RULES ----
-------------------
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "nwg-drawer-float",
    match = { class = "nwg-drawer" },
    float = true,
})
