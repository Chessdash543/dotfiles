local awful = require("awful")
local beautiful = require("beautiful")
local gears = require("gears")
local wibox = require("wibox")
local watch = require("awful.widget.watch")

local music = {}

local status_icons = {
    Playing = "",
    Paused = "",
    Stopped = "",
}

local function truncate(text, max_length)
    local ok, length = pcall(utf8.len, text)
    if ok and length and length > max_length then
        local cut = utf8.offset(text, max_length)
        if cut then
            return text:sub(1, cut - 1) .. "…"
        end
    end
    return text
end

local function worker(args)
    args = args or {}

    local fg = args.fg or beautiful.bar_fg or "#ffffff"
    local widget = wibox.widget.textbox()
    widget:set_font(args.font or ((beautiful.bar_font or "JetBrainsMono Nerd Font") .. " 12"))
    widget:set_align("center")
    widget:set_valign("center")

    local script = args.script or (os.getenv("HOME") .. "/.config/awesome/scripts/music.sh")

    local function update(w, stdout)
        local status, track = stdout:match("^([^|]*)|(.*)$")
        track = (track or ""):gsub("%s+$", "")

        if not status or track == "" then
            w:set_markup("<span foreground='" .. fg .. "' alpha='45%'></span>")
            return
        end

        local icon = status_icons[status] or ""
        local title = truncate(gears.string.xml_escape(track), args.max_length or 32)

        w:set_markup(
            "<span foreground='" .. fg .. "' alpha='90%'>" .. icon .. "</span> "
                .. "<span foreground='" .. fg .. "'>" .. title .. "</span>"
        )
    end

    watch(script, args.interval or 2, update, widget)

    widget:buttons(gears.table.join(
        awful.button({}, 1, function()
            awful.spawn("playerctl play-pause")
        end),
        awful.button({}, 3, function()
            awful.spawn("playerctl stop")
        end),
        awful.button({}, 4, function()
            awful.spawn("playerctl previous")
        end),
        awful.button({}, 5, function()
            awful.spawn("playerctl next")
        end)
    ))

    return widget
end

function music.new(args)
    return worker(args)
end

return music
