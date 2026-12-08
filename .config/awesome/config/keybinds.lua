local gears = require("gears")
local awful = require("awful")
local hotkeys_popup = require("awful.hotkeys_popup")
local menubar = require("menubar")

-- {{{ Key bindings
-- Keybinds ported from the previous config (Hyprland-style).
-- Main WM modifier: ALT (Mod1), plus Super (Mod4) for some actions.
local alt = altkey
local hyper = { "Mod1", "Mod4", "Control" } -- CapsLock-as-Hyper via keyd (Ctrl+Alt+Super)

local function swap_bydirection(dir)
    local c = client.focus
    if not c then
        return
    end
    awful.client.focus.global_bydirection(dir, c)
    local t = client.focus
    if t and t ~= c then
        t:swap(c)
        client.focus = c
        c:raise()
    end
end

globalkeys = gears.table.join(
    -- Awesome controls
    awful.key({ modkey }, "s", hotkeys_popup.show_help, { description = "show help", group = "awesome" }),
    awful.key({ modkey, "Control" }, "r", awesome.restart, { description = "reload awesome", group = "awesome" }),
    awful.key({ modkey, "Shift" }, "q", awesome.quit, { description = "quit awesome", group = "awesome" }),

    -- ========================================
    -- VIM-LIKE NAVIGATION (ALT + hjkl)
    -- ========================================

    -- Focus windows with ALT + hjkl
    awful.key({ alt }, "h", function()
        awful.client.focus.global_bydirection("left")
    end, { description = "move focus left", group = "client" }),
    awful.key({ alt }, "j", function()
        awful.client.focus.global_bydirection("down")
    end, { description = "move focus down", group = "client" }),
    awful.key({ alt }, "k", function()
        awful.client.focus.global_bydirection("up")
    end, { description = "move focus up", group = "client" }),
    awful.key({ alt }, "l", function()
        awful.client.focus.global_bydirection("right")
    end, { description = "move focus right", group = "client" }),

    -- Move windows with ALT + SHIFT + hjkl
    awful.key({ alt, "Shift" }, "h", function()
        swap_bydirection("left")
    end, { description = "move window left", group = "client" }),
    awful.key({ alt, "Shift" }, "j", function()
        swap_bydirection("down")
    end, { description = "move window down", group = "client" }),
    awful.key({ alt, "Shift" }, "k", function()
        swap_bydirection("up")
    end, { description = "move window up", group = "client" }),
    awful.key({ alt, "Shift" }, "l", function()
        swap_bydirection("right")
    end, { description = "move window right", group = "client" }),

    -- Resize windows with ALT + CTRL + hjkl (tiling-friendly analogue)
    awful.key({ alt, "Control" }, "h", function()
        awful.tag.incmwfact(-0.05)
    end, { description = "shrink width (mwfact)", group = "layout" }),
    awful.key({ alt, "Control" }, "l", function()
        awful.tag.incmwfact(0.05)
    end, { description = "grow width (mwfact)", group = "layout" }),
    awful.key({ alt, "Control" }, "k", function()
        awful.client.incwfact(-0.05)
    end, { description = "shrink height (wfact)", group = "layout" }),
    awful.key({ alt, "Control" }, "j", function()
        awful.client.incwfact(0.05)
    end, { description = "grow height (wfact)", group = "layout" }),

    -- Workspace navigation
    awful.key({ alt }, "Tab", awful.tag.viewnext, { description = "next workspace", group = "tag" }),
    awful.key({ alt, "Shift" }, "Tab", awful.tag.viewprev, { description = "previous workspace", group = "tag" }),
    awful.key(
        { alt, "Control" },
        "Tab",
        awful.tag.history.restore,
        { description = "previous active workspace", group = "tag" }
    ),

    -- Monitor focus with ALT + arrows (multi-monitor)
    awful.key({ alt }, "Left", function()
        awful.screen.focus_bydirection("left")
    end, { description = "focus monitor left", group = "screen" }),
    awful.key({ alt }, "Right", function()
        awful.screen.focus_bydirection("right")
    end, { description = "focus monitor right", group = "screen" }),
    awful.key({ alt }, "Up", function()
        awful.screen.focus_bydirection("up")
    end, { description = "focus monitor up", group = "screen" }),
    awful.key({ alt }, "Down", function()
        awful.screen.focus_bydirection("down")
    end, { description = "focus monitor down", group = "screen" }),

    -- Move focused client to monitor with ALT + CTRL + arrows
    awful.key({ alt, "Control" }, "Left", function()
        if client.focus then
            local s = client.focus.screen:get_next_in_direction("left")
            if s then
                client.focus:move_to_screen(s)
            end
        end
    end, { description = "move window to monitor left", group = "screen" }),
    awful.key({ alt, "Control" }, "Right", function()
        if client.focus then
            local s = client.focus.screen:get_next_in_direction("right")
            if s then
                client.focus:move_to_screen(s)
            end
        end
    end, { description = "move window to monitor right", group = "screen" }),
    awful.key({ alt, "Control" }, "Up", function()
        if client.focus then
            local s = client.focus.screen:get_next_in_direction("up")
            if s then
                client.focus:move_to_screen(s)
            end
        end
    end, { description = "move window to monitor up", group = "screen" }),
    awful.key({ alt, "Control" }, "Down", function()
        if client.focus then
            local s = client.focus.screen:get_next_in_direction("down")
            if s then
                client.focus:move_to_screen(s)
            end
        end
    end, { description = "move window to monitor down", group = "screen" }),

    -- ========================================
    -- LAUNCHERS (ALT + SPACE / SUPER apps)
    -- ========================================
    awful.key({ alt }, "space", function()
        awful.spawn("rofi -show drun")
    end, { description = "launch apps (rofi)", group = "launcher" }),
    awful.key({ alt, "Shift" }, "space", function()
        awful.spawn("rofi -show run")
    end, { description = "run command (rofi)", group = "launcher" }),

    -- SUPER app bindings
    awful.key({ modkey }, "Return", function()
        awful.spawn(terminal)
    end, { description = "terminal", group = "launcher" }),
    awful.key({ modkey, "Shift" }, "f", function()
        awful.spawn("nautilus --new-window")
    end, { description = "file manager", group = "launcher" }),
    awful.key({ modkey, "Shift" }, "b", function()
        awful.spawn("firefox")
    end, { description = "browser", group = "launcher" }),
    awful.key({ modkey, "Shift" }, "t", function()
        awful.spawn(terminal .. " -e btop")
    end, { description = "activity (btop)", group = "launcher" }),

    -- HYPER key bindings (Ctrl+Alt+Super)
    awful.key(hyper, "Return", function()
        awful.spawn(terminal)
    end, { description = "terminal (hyper)", group = "launcher" }),
    awful.key(hyper, "b", function()
        awful.spawn("firefox")
    end, { description = "browser (hyper)", group = "launcher" }),
    awful.key(hyper, "e", function()
        awful.spawn("nautilus --new-window")
    end, { description = "file manager (hyper)", group = "launcher" }),
    awful.key(hyper, "t", function()
        awful.spawn(terminal .. " -e btop")
    end, { description = "activity (hyper)", group = "launcher" }),
    awful.key(hyper, "d", function()
        awful.spawn("discord")
    end, { description = "discord (hyper)", group = "launcher" }),

    -- Prompt / menubar fallbacks
    awful.key({ modkey }, "r", function()
        awful.spawn("rofi -show drun")
    end, { description = "launcher (rofi)", group = "launcher" }),
    awful.key({ modkey }, "p", function()
        menubar.show()
    end, { description = "show the menubar", group = "launcher" }),

    -- Monitor presets (xrandr)
    awful.key({ modkey, "Control" }, "1", function()
        awful.spawn("xrandr --output eDP-1 --off")
        awful.spawn("xrandr --output HDMI-1 --auto")
    end, { description = "monitor: HDMI only", group = "screen" }),
    awful.key({ modkey, "Control" }, "2", function()
        awful.spawn("xrandr --output HDMI-1 --auto --same-as eDP-1")
    end, { description = "monitor: mirror HDMI+eDP", group = "screen" })
)

clientkeys = gears.table.join(
    -- Window management (ALT)
    awful.key({ alt }, "w", function(c)
        c:kill()
    end, { description = "close window", group = "client" }),
    awful.key({ modkey }, "q", function(c)
        c:kill()
    end, { description = "close window (Super+Q)", group = "client" }),
    awful.key({ alt }, "f", function(c)
        c.floating = not c.floating
        if c.floating then
            awful.placement.centered(c, { honor_workarea = true })
        end
        c:raise()
    end, { description = "toggle floating (centered)", group = "client" }),
    awful.key({ alt }, "m", function(c)
        c.maximized = not c.maximized
        c:raise()
    end, { description = "maximize", group = "client" }),
    awful.key({ alt, "Shift" }, "f", function(c)
        c.fullscreen = not c.fullscreen
        c:raise()
    end, { description = "fullscreen", group = "client" }),

    -- Handy Super client bindings
    awful.key({ modkey, "Control" }, "Return", function(c)
        c:swap(awful.client.getmaster())
    end, { description = "move to master", group = "client" }),
    awful.key({ modkey }, "o", function(c)
        c:move_to_screen()
    end, { description = "move to screen", group = "client" }),
    awful.key({ modkey }, "t", function(c)
        c.ontop = not c.ontop
    end, { description = "toggle keep on top", group = "client" }),
    awful.key({ modkey }, "n", function(c)
        c.minimized = true
    end, { description = "minimize", group = "client" })
)

-- Bind all key numbers to tags.
-- ALT+1-9 switch, ALT+SHIFT+1-9 move window to workspace (mirrors Hyprland).
-- Super (Mod4)+1-9 also switches, Super+SHIFT+1-9 moves the focused client.
for i = 1, 9 do
    globalkeys = gears.table.join(
        globalkeys,
        -- View tag only (ALT + 1-9)
        awful.key({ alt }, "#" .. i + 9, function()
            local screen = awful.screen.focused()
            local tag = screen.tags[i]
            if tag then
                tag:view_only()
            end
        end, { description = "view tag #" .. i, group = "tag" }),
        -- View tag only (Super + 1-9)
        awful.key({ modkey }, "#" .. i + 9, function()
            local screen = awful.screen.focused()
            local tag = screen.tags[i]
            if tag then
                tag:view_only()
            end
        end, { description = "view tag #" .. i .. " (Super)", group = "tag" }),
        -- Move client to tag (ALT + SHIFT + 1-9)
        awful.key({ alt, "Shift" }, "#" .. i + 9, function()
            if client.focus then
                local tag = client.focus.screen.tags[i]
                if tag then
                    client.focus:move_to_tag(tag)
                end
            end
        end, { description = "move focused client to tag #" .. i, group = "tag" }),
        -- Move client to tag (Super + SHIFT + 1-9)
        awful.key({ modkey, "Shift" }, "#" .. i + 9, function()
            if client.focus then
                local tag = client.focus.screen.tags[i]
                if tag then
                    client.focus:move_to_tag(tag)
                end
            end
        end, { description = "move focused client to tag #" .. i .. " (Super)", group = "tag" }),
        -- Toggle tag display (ALT + CTRL + 1-9)
        awful.key({ alt, "Control" }, "#" .. i + 9, function()
            local screen = awful.screen.focused()
            local tag = screen.tags[i]
            if tag then
                awful.tag.viewtoggle(tag)
            end
        end, { description = "toggle tag #" .. i, group = "tag" }),
        -- Toggle focused client on tag (ALT + CTRL + SHIFT + 1-9)
        awful.key({ alt, "Control", "Shift" }, "#" .. i + 9, function()
            if client.focus then
                local tag = client.focus.screen.tags[i]
                if tag then
                    client.focus:toggle_tag(tag)
                end
            end
        end, { description = "toggle focused client on tag #" .. i, group = "tag" })
    )
end

-- Mouse bindings: ALT/Super + drag to move/resize
clientbuttons = gears.table.join(
    awful.button({}, 1, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
    end),
    awful.button({ alt }, 1, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
        awful.mouse.client.move(c)
    end),
    awful.button({ alt }, 3, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
        awful.mouse.client.resize(c)
    end),
    awful.button({ modkey }, 1, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
        awful.mouse.client.move(c)
    end),
    awful.button({ modkey }, 3, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
        awful.mouse.client.resize(c)
    end)
)

-- Set keys
root.keys(globalkeys)
-- }}}

-- {{{ Mouse bindings
root.buttons(gears.table.join(
    awful.button({}, 3, function()
        mymainmenu:toggle()
    end),
    awful.button({}, 4, awful.tag.viewnext),
    awful.button({}, 5, awful.tag.viewprev)
))
-- }}}
