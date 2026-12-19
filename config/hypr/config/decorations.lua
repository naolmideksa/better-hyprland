-- Look and feel configuration

local home = os.getenv("HOME") or "/home/" .. (os.getenv("USER") or "user")
local perf_mode = false
local f = io.open(home .. "/.config/hypr/profile.conf", "r")
if f then
    local content = f:read("*a")
    f:close()
    if content and content:match("performance") then
        perf_mode = true
    end
end

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 8,
        border_size = perf_mode and 1 or 0,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            active_border = {
                colors = { CACHYLGREEN, CACHYDGREEN },
                angle = 45,
            },
            inactive_border = CACHYGRAY,
        },
    },
    group = {
        col = {
            border_active = CACHYLBLUE,
            border_inactive = CACHYGRAY,
            border_locked_active = CACHYDBLUE,
            border_locked_inactive = CACHYGRAY,
        },
        groupbar = {
            col = {
                active = CACHYLGREEN,
                inactive = CACHYGRAY,
                locked_active = CACHYDBLUE,
                locked_inactive = CACHYGRAY,
            },
        },
    },
    decoration = {
        dim_special = 0.0,
        rounding = perf_mode and 6 or 10,
        active_opacity = perf_mode and 1.0 or 0.95,
        inactive_opacity = perf_mode and 0.96 or 0.85,
        fullscreen_opacity = 1,
        blur = {
            enabled = not perf_mode,
            size = perf_mode and 2 or 5,
            passes = perf_mode and 1 or 4,
            special = false,
        },
        shadow = {
            enabled = not perf_mode,
        },
    },
})
