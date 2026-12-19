-- Minimizer Module — Native KDE Plasma Window Management
-- Powered by native C++ Kyprland plugin (kyprland.so) with seamless native Hyprland fallbacks
-- Zero workspace switching, zero cursor warping, native in-process state

local M = {}

local function clean_addr(addr)
    if not addr or addr == "" or addr == "{address}" or addr == "{addr}" then
        return nil
    end
    addr = tostring(addr)
    if addr:match("^address:") then
        addr = addr:gsub("^address:", "")
    end
    return addr
end

function M.minimize(addr)
    addr = clean_addr(addr)
    if hl.plugin and hl.plugin.kyprland and hl.plugin.kyprland.minimize then
        local ok, res = pcall(hl.plugin.kyprland.minimize, addr or "")
        if ok and res ~= false then return res end
    end
    -- Fallback: native special workspace minimization
    local target = addr and ("address:" .. addr) or ""
    return hl.dispatch(hl.dsp.exec_raw("movetoworkspacesilent", "special:minimized" .. (target ~= "" and ("," .. target) or "")))
end

function M.restore(addr)
    addr = clean_addr(addr)
    if hl.plugin and hl.plugin.kyprland and hl.plugin.kyprland.restore then
        local ok, res = pcall(hl.plugin.kyprland.restore, addr or "")
        if ok and res ~= false then return res end
    end
    -- Fallback: toggle special:minimized workspace
    return hl.dispatch(hl.dsp.exec_raw("togglespecialworkspace", "minimized"))
end

function M.toggle(addr)
    addr = clean_addr(addr)
    if hl.plugin and hl.plugin.kyprland and hl.plugin.kyprland.toggle then
        local ok, res = pcall(hl.plugin.kyprland.toggle, addr or "")
        if ok and res ~= false then return res end
    end
    if M.is_minimized(addr) then
        return M.restore(addr)
    else
        return M.minimize(addr)
    end
end

function M.toggle_keep_on_top(addr)
    addr = clean_addr(addr)
    if hl.plugin and hl.plugin.kyprland and hl.plugin.kyprland.toggle_keep_on_top then
        local ok, res = pcall(hl.plugin.kyprland.toggle_keep_on_top, addr or "")
        if ok and res ~= false then return res end
    end
    -- Fallback: native Hyprland float & pin
    local target = addr and ("address:" .. addr) or "active"
    hl.dispatch(hl.dsp.exec_raw("setfloating", target))
    return hl.dispatch(hl.dsp.exec_raw("pin", target))
end

function M.is_keep_on_top(addr)
    addr = clean_addr(addr)
    if not addr then return false end
    if hl.plugin and hl.plugin.kyprland and hl.plugin.kyprland.is_keep_on_top then
        local ok, res = pcall(hl.plugin.kyprland.is_keep_on_top, addr)
        if ok then return res end
    end
    local a = addr:lower()
    if not a:match("^0x") then a = "0x" .. a end
    for _, win in ipairs(hl.get_windows()) do
        if win.address and win.address:lower() == a then
            return win.pinned == true
        end
    end
    return false
end

function M.is_minimized(addr)
    addr = clean_addr(addr)
    if not addr then return false end
    if hl.plugin and hl.plugin.kyprland and hl.plugin.kyprland.is_minimized then
        local ok, res = pcall(hl.plugin.kyprland.is_minimized, addr)
        if ok then return res end
    end
    local a = addr:lower()
    if not a:match("^0x") then a = "0x" .. a end
    for _, win in ipairs(hl.get_windows()) do
        if win.address and win.address:lower() == a then
            return win.hidden == true or (win.workspace and win.workspace.name == "special:minimized")
        end
    end
    return false
end

function M.restore_last()
    return M.restore("")
end

local desktop_hidden_addrs = {}

function M.toggle_desktop()
    local ws = hl.get_active_workspace()
    local ws_id = ws and ws.id

    -- Check if any of our previously hidden windows are still hidden
    local any_still_hidden = false
    if #desktop_hidden_addrs > 0 then
        for _, addr in ipairs(desktop_hidden_addrs) do
            if M.is_minimized(addr) then
                any_still_hidden = true
                break
            end
        end
    end

    if any_still_hidden then
        for _, addr in ipairs(desktop_hidden_addrs) do
            M.restore(addr)
        end
        desktop_hidden_addrs = {}
        return
    end

    -- Otherwise, find all visible windows on screen (including pop-outs/PiP) and minimize them
    desktop_hidden_addrs = {}
    local to_hide = {}
    for _, win in ipairs(hl.get_windows()) do
        local on_screen = (win.workspace and win.workspace.id == ws_id) or win.pinned
        if on_screen and not win.hidden then
            table.insert(to_hide, win.address)
        end
    end

    if #to_hide > 0 then
        for _, addr in ipairs(to_hide) do
            M.minimize(addr)
            table.insert(desktop_hidden_addrs, addr)
        end
        -- Reveal bar and dock when desktop is shown
        hl.exec_cmd("noctalia msg bar-show default 2>/dev/null || true")
        hl.exec_cmd("noctalia msg dock-show 2>/dev/null || true")
    end
end

local isolated_hidden_addrs = {}

function M.isolate_active()
    local ws = hl.get_active_workspace()
    local ws_id = ws and ws.id
    local active = hl.get_active_window()
    local active_addr = active and active.address and active.address:lower()

    if #isolated_hidden_addrs > 0 then
        for _, addr in ipairs(isolated_hidden_addrs) do
            M.restore(addr)
        end
        isolated_hidden_addrs = {}
        return
    end

    if not active_addr then return end

    isolated_hidden_addrs = {}
    for _, win in ipairs(hl.get_windows()) do
        local on_screen = (win.workspace and win.workspace.id == ws_id)
        local addr = win.address and win.address:lower()
        if on_screen and addr ~= active_addr and not win.hidden and not win.pinned then
            M.minimize(win.address)
            table.insert(isolated_hidden_addrs, win.address)
        end
    end
end

return M
