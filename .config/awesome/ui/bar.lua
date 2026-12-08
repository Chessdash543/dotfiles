local awful = require("awful")
local gears = require("gears")
local wibox = require("wibox")
local beautiful = require("beautiful")
local xresources = require("beautiful.xresources")
local dpi = xresources.apply_dpi
local helpers = require("helpers")

local calendar_widget = require("widgets.calender")
local battary_arc = require("widgets.batteryarc")
local music_widget = require("widgets.music")

local calendar = calendar_widget()

local bar_font = beautiful.bar_font or "JetBrainsMono Nerd Font"
local bar_icon_font = beautiful.bar_icon_font or bar_font
local bar_fg = beautiful.bar_fg or "#ffffff"

-- Wallpaper
local function set_wallpaper(s)
    if beautiful.wallpaper then
        local wallpaper = beautiful.wallpaper
        -- If wallpaper is a function, call it with the screen
        if type(wallpaper) == "function" then
            wallpaper = wallpaper(s)
        end
        gears.wallpaper.maximized(wallpaper, s, true)
    end
end

-- Re-set wallpaper when a screen's geometry changes (e.g. different resolution)
screen.connect_signal("property::geometry", set_wallpaper)

-- Gradient background (135deg magenta -> blue, like the Waybar theme)
local function make_gradient(width, height)
    return gears.color.create_linear_pattern({
        type = "linear",
        from = { 0, 0 },
        to = { width, height },
        stops = {
            { 0, beautiful.bar_gradient_from or "#d400f080" },
            { 1, beautiful.bar_gradient_to or "#01a2fe80" },
        },
    })
end

local function textbox(props)
    props = props or {}
    local w = wibox.widget.textbox()
    w:set_font(props.font or (bar_font .. " 12"))
    w:set_align("center")
    w:set_valign("center")
    if props.markup then
        w:set_markup(props.markup)
    elseif props.text then
        w:set_text(props.text)
    end
    return w
end

-- Launcher (rofi)
local function create_launcher()
    local w = textbox({
        markup = "<span foreground='" .. bar_fg .. "' alpha='95%'></span>",
        font = bar_icon_font .. " 17",
    })

    w:buttons(gears.table.join(awful.button({}, 1, function()
        awful.spawn("rofi -show drun")
    end)))

    helpers.add_hover_cursor(w, "hand2")

    return helpers.pill(w, {
        bg = "#00000000",
        hover_bg = "#00000040",
        left = dpi(8),
        right = dpi(8),
    })
end

-- Clock (click to open the calendar popup)
local function create_clock()
    local clock = wibox.widget.textclock("<span foreground='" .. bar_fg .. "'>%H:%M</span>", 60)
    clock:set_font(bar_font .. " Bold 13")
    clock:set_align("center")
    clock:set_valign("center")

    clock:buttons(gears.table.join(awful.button({}, 1, function()
        calendar.toggle()
    end)))

    helpers.add_hover_cursor(clock, "hand2")

    return wibox.container.margin(clock, dpi(10), dpi(10), 0, 0)
end

-- Power button (wlogout)
local function create_power()
    local w = textbox({
        markup = "<span foreground='" .. bar_fg .. "'>" .. "" .. "</span>",
        font = bar_icon_font .. " 14",
    })

    w:buttons(gears.table.join(awful.button({}, 1, function()
        awful.spawn("wlogout")
    end)))

    helpers.add_hover_cursor(w, "hand2")

    return w
end

awful.screen.connect_for_each_screen(function(s)
    -- Wallpaper
    set_wallpaper(s)

    -- Each screen has its own tag table (workspaces shown as circles).
    awful.tag(
        { "●", "●", "●", "●", "●", "●", "●", "●", "●" },
        s,
        awful.layout.layouts[1]
    )

    -- Create a promptbox for each screen
    s.mypromptbox = awful.widget.prompt()

    -- Create an imagebox widget which will contain an icon indicating which layout we're using.
    -- We need one layoutbox per screen.
    s.mylayoutbox = awful.widget.layoutbox(s)
    s.mylayoutbox:buttons(gears.table.join(
        awful.button({}, 1, function()
            awful.layout.inc(1)
        end),
        awful.button({}, 3, function()
            awful.layout.inc(-1)
        end),
        awful.button({}, 4, function()
            awful.layout.inc(-1)
        end),
        awful.button({}, 5, function()
            awful.layout.inc(1)
        end)
    ))

    -- Create a taglist widget
    s.mytaglist = awful.widget.taglist({
        screen = s,
        filter = awful.widget.taglist.filter.all,
        buttons = gears.table.join(
            awful.button({}, 1, function(t)
                t:view_only()
            end),
            awful.button({ modkey }, 1, function(t)
                if client.focus then
                    client.focus:move_to_tag(t)
                end
            end),
            awful.button({}, 3, awful.tag.viewtoggle),
            awful.button({ modkey }, 3, function(t)
                if client.focus then
                    client.focus:toggle_tag(t)
                end
            end),
            awful.button({}, 4, function(t)
                awful.tag.viewnext(t.screen)
            end),
            awful.button({}, 5, function(t)
                awful.tag.viewprev(t.screen)
            end)
        ),
    })

    -- Create a tasklist widget
    s.mytasklist = awful.widget.tasklist({
        screen = s,
        filter = awful.widget.tasklist.filter.currenttags,
        buttons = gears.table.join(
            awful.button({}, 1, function(c)
                c:activate({ context = "tasklist", action = "toggle_minimization" })
            end),
            awful.button({}, 3, function()
                awful.menu.client_list({ theme = { width = 250 } })
            end),
            awful.button({}, 4, function()
                awful.client.focus.byidx(-1)
            end),
            awful.button({}, 5, function()
                awful.client.focus.byidx(1)
            end)
        ),
    })

    local bar_height = dpi(38)
    local bar_width = s.geometry.width - dpi(30)

    s.mywibar = awful.wibar({
        type = "dock",
        ontop = true,
        stretch = false,
        height = bar_height,
        width = bar_width,
        bg = make_gradient(bar_width, bar_height),
        shape = helpers.rrect(beautiful.border_radius),
        screen = s,
    })

    -- top margin for wibar
    awful.placement.top(s.mywibar, { margins = dpi(8) })

    --{{{ Remove wibar on full screen
    local function remove_wibar(c)
        if c.fullscreen or c.maximized then
            c.screen.mywibar.visible = false
        else
            c.screen.mywibar.visible = true
        end
    end

    local function add_wibar(c)
        if c.fullscreen or c.maximized then
            c.screen.mywibar.visible = true
        end
    end

    ---}}}

    -- Hide bar when a splash widget is visible
    awesome.connect_signal("widgets::splash::visibility", function(vis)
        screen.primary.mywibar.visible = not vis
    end)

    client.connect_signal("property::fullscreen", remove_wibar)

    client.connect_signal("request::unmanage", add_wibar)

    local systray = wibox.widget.systray()
    systray:set_base_size(dpi(16))

    local left = wibox.widget({
        create_launcher(),
        helpers.pill(s.mytaglist, {
            bg = "#00000000",
            left = dpi(6),
            right = dpi(6),
            top = dpi(4),
            bottom = dpi(4),
            hover = false,
        }),
        helpers.pill(music_widget.new(), {
            left = dpi(10),
            right = dpi(10),
        }),
        spacing = dpi(6),
        layout = wibox.layout.fixed.horizontal,
    })

    local right = wibox.widget({
        helpers.pill(systray, {
            left = dpi(8),
            right = dpi(8),
            hover = false,
        }),
        helpers.pill(battary_arc({
            show_current_level = true,
            show_notification_mode = "on_click",
            main_color = bar_fg,
            bg_color = "#ffffff1a",
        }), {
            left = dpi(6),
            right = dpi(8),
        }),
        helpers.pill(create_power(), {
            left = dpi(10),
            right = dpi(10),
            hover_bg = "#ff555566",
        }),
        spacing = dpi(6),
        layout = wibox.layout.fixed.horizontal,
    })

    -- Add widgets to the wibox
    s.mywibar:setup({
        {
            {
                layout = wibox.layout.align.horizontal,
                expand = "none",
                -- launcher / workspaces / hostname / music
                left,
                -- clock
                create_clock(),
                -- systray / volume / system info / battery / power
                right,
            },
            left = dpi(6),
            right = dpi(6),
            widget = wibox.container.margin,
        },
        shape = helpers.rrect(beautiful.border_radius),
        widget = wibox.container.background,
    })
end)
