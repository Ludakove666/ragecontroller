local wnd = gui.Window("rb_ctrl", "Ragebot Controller", 200, 200, 320, 390)

local grp_auto = gui.Groupbox(wnd, "Auto Kill Delay", 15, 15, 290, 160)
local chk_auto = gui.Checkbox(grp_auto, "auto_en", "Enable Auto Kill Delay", true)
local sld_delay = gui.Slider(grp_auto, "delay_time", "Delay Duration (Seconds)", 4.0, 0.5, 10.0, 0.1)
local chk_draw = gui.Checkbox(grp_auto, "draw_timer", "Show On-Screen Timer", true)

local grp_man = gui.Groupbox(wnd, "Manual Killswitch", 15, 190, 290, 140)
local kb_bind = gui.Keybox(grp_man, "bind", "Killswitch Bind", 0)
local cb_mode = gui.Combobox(grp_man, "mode", "Activation Mode", "Hold", "Toggle")

local a_active, m_active, o_active, was_pressed = false, false, false, false
local s_master, s_enable = nil, nil
local l_kill_time, r_time = nil, nil

local f_num = draw.CreateFont("Verdana", 20, 700)
local f_sml = draw.CreateFont("Verdana", 11, 400)
local f_rdy = draw.CreateFont("Verdana", 20, 700)
local f_alr = draw.CreateFont("Verdana", 14, 700)

client.AllowListener("player_death")

local function update_state()
    local disable = a_active or m_active

    if disable and not o_active then
        s_master = gui.GetValue("rbot.master")
        s_enable = gui.GetValue("rbot.enable")
        gui.SetValue("rbot.master", false)
        gui.SetValue("rbot.enable", false)
        o_active = true
    elseif not disable and o_active then
        if s_master ~= nil and s_enable ~= nil then
            gui.SetValue("rbot.master", s_master)
            gui.SetValue("rbot.enable", s_enable)
        end
        o_active = false
    end
end

callbacks.Register("FireGameEvent", "kd_ev", function(e)
    if not chk_auto:GetValue() or e:GetName() ~= "player_death" then return end

    local att = bit.band(e:GetInt("attacker_pawn"), 0x7FFF)
    if att == client.GetLocalPlayerIndex() then
        l_kill_time = common.Time()
        a_active = true
        r_time = nil
    end
end)

callbacks.Register("Draw", "rb_ctrl_draw", function()
    wnd:SetActive(gui.Reference("Menu"):IsActive())

    local sw, sh = draw.GetScreenSize()
    local cx, cy = math.floor(sw / 2), math.floor(sh / 2)

    local key = kb_bind:GetValue()
    if key ~= 0 then
        local pressed = input.IsButtonDown(key)
        local mode = cb_mode:GetValue()

        if mode == 0 then
            m_active = pressed
        elseif mode == 1 and pressed and not was_pressed then
            m_active = not m_active
        end
        was_pressed = pressed
    else
        m_active = false
    end

    if a_active and l_kill_time then
        local elapsed = common.Time() - l_kill_time
        local delay = sld_delay:GetValue()
        
        if elapsed >= delay then
            a_active = false
            l_kill_time = nil
            r_time = common.Time()
        elseif chk_draw:GetValue() then
            local by = cy + 60
            local prog = elapsed / delay
            local rem = delay - elapsed
            local secs = math.min(math.floor(elapsed) + 1, math.floor(delay))

            draw.SetFont(f_num)
            local ns = tostring(secs)
            local nw, nh = draw.GetTextSize(ns)
            draw.Color(0, 0, 0, 220)
            draw.Text(cx - math.floor(nw/2) + 1, by + 1, ns)
            draw.Color(255, 255, 255, 255)
            draw.Text(cx - math.floor(nw/2), by, ns)

            local bw, bh = 120, 7
            local bx = cx - math.floor(bw / 2)
            local bar_y = by + nh + 4

            draw.Color(15, 15, 15, 200)
            draw.FilledRect(bx - 1, bar_y - 1, bx + bw + 1, bar_y + bh + 1)
            
            local r = math.floor(255 * (1.0 - prog))
            local g = math.floor(255 * prog)
            draw.Color(r, g, 30, 240)
            draw.FilledRect(bx, bar_y, bx + math.floor(bw * prog), bar_y + bh)
            
            draw.Color(160, 160, 160, 120)
            draw.OutlinedRect(bx - 1, bar_y - 1, bx + bw + 1, bar_y + bh + 1)

            draw.SetFont(f_sml)
            local rs = string.format("%.1fs", rem)
            local rw = draw.GetTextSize(rs)
            draw.Color(0, 0, 0, 180)
            draw.Text(cx - math.floor(rw/2) + 1, bar_y + bh + 6, rs)
            draw.Color(180, 180, 180, 210)
            draw.Text(cx - math.floor(rw/2), bar_y + bh + 5, rs)
        end
    end

    update_state()

    if r_time and chk_draw:GetValue() and not a_active then
        local since = common.Time() - r_time
        if since < 1.5 then
            local alpha = math.floor(255 * (1.0 - since / 1.5))
            draw.SetFont(f_rdy)
            local tw = draw.GetTextSize("READY")
            local ry = cy + 60
            
            draw.Color(0, 60, 0, alpha)
            draw.Text(cx - math.floor(tw/2) + 1, ry + 1, "READY")
            draw.Color(60, 255, 60, alpha)
            draw.Text(cx - math.floor(tw/2), ry, "READY")
        else
            r_time = nil
        end
    end

    if m_active then
        draw.SetFont(f_alr)
        local txt = "MANUAL KILLSWITCH ACTIVE"
        local tw = draw.GetTextSize(txt)
        local my = cy + 125
        
        draw.Color(0, 0, 0, 200)
        draw.Text(math.floor(cx - tw / 2) + 1, my + 1, txt)
        draw.Color(255, 50, 50, 255)
        draw.Text(math.floor(cx - tw / 2), my, txt)
    end
end)
