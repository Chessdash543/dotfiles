local gears = require("gears")
local wibox = require("wibox")
local beautiful = require("beautiful")
local xresources = require("beautiful.xresources")
local dpi = xresources.apply_dpi

local helpers = {}

-- Create rounded rectangle shape (in one line)
helpers.rrect = function(radius)
    return function(cr, width, height)
        gears.shape.rounded_rect(cr, width, height, radius)
    end
end

-- Markup helper
helpers.colorize_text = function(txt, fg)
    return "<span foreground='" .. fg .. "'>" .. txt .. "</span>"
end

-- Wrap a widget in a translucent rounded "pill", like a Waybar module.
-- opts: bg, fg, hover_bg, radius, left, right, top, bottom, hover
helpers.pill = function(widget, opts)
    opts = opts or {}

    local bg = opts.bg or beautiful.bar_module_bg or "#00000033"
    local hover_bg = opts.hover_bg or beautiful.bar_module_bg_hover or "#00000073"

    local background = wibox.container.background(
        widget,
        bg,
        helpers.rrect(opts.radius or beautiful.border_radius or 6)
    )

    if opts.fg then
        background:set_fg(opts.fg)
    end

    if opts.hover ~= false then
        background:connect_signal("mouse::enter", function()
            background:set_bg(hover_bg)
        end)
        background:connect_signal("mouse::leave", function()
            background:set_bg(bg)
        end)
    end

    return wibox.container.margin(
        background,
        opts.left or dpi(8),
        opts.right or dpi(8),
        opts.top or dpi(5),
        opts.bottom or dpi(5)
    )
end

helpers.add_hover_cursor = function(w, hover_cursor)
    local original_cursor = "left_ptr"

    w:connect_signal("mouse::enter", function()
        local w = _G.mouse.current_wibox
        if w then
            w.cursor = hover_cursor
        end
    end)

    w:connect_signal("mouse::leave", function()
        local w = _G.mouse.current_wibox
        if w then
            w.cursor = original_cursor
        end
    end)
end

return helpers
