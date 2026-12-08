local autostart = require("awful").spawn.with_shell

autostart("picom")
-- Keyboard layout/variant migrated from Hyprland (br / abnt2)
autostart("setxkbmap -layout br -variant abnt2 -option \"\"")
-- Key repeat migrated from Hyprland: 150 ms delay, 30 keys/s.
-- Requires xorg-xset (provides `xset`).
autostart("xset r rate 150 30")
-- Mouse/touchpad migrated from Hyprland: global sensitivity 0 and
-- natural scroll off are libinput defaults, so nothing extra to apply.
autostart("clipmenud")
-- autostart("lockhook")
autostart("xset s off")
autostart("xset -dpms")
autostart("xset s noblank")
