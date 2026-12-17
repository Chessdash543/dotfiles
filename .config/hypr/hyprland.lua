-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "LVDS-1",
    disabled = true,
})

hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
hl.config({
    misc = {
        -- VSync: o Hyprland ja sincroniza com o monitor por padrao.
        -- Basta allow_tearing = false (general) para garantir que o tearing fique desligado.
        -- Obs.: a partir da 0.55 o antigo misc:vfr virou debug:vfr e deve ficar no padrao (true).
        -- 0 = off | 1 = sempre | 2 = so fullscreen (FreeSync/Adaptive Sync)
        vrr = 0,
    },
})

---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "foot"
local terminal2   = "kitty"
local fileManager = "thunar"
local menu2       = "hyprlauncher"
local menu        = "rofi -show drun" -- "hyprlauncher"
local window      = "rofi -show window"
local cmdpaper = os.getenv("HOME") .. "/.config/hypr/scripts/wallpaper.sh"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
    -- Wallpaper
    hl.exec_cmd("awww-daemon &")
    hl.exec_cmd("sleep 1 && awww img ~/.config/hypr/wallpapers/ryarch/1.png")

    -- Waybar
    hl.exec_cmd("waybar")

    -- Plugins
    hl.exec_cmd("hyprpm reload")

    -- Battery
    hl.exec_cmd("batsignal -w 50 -c")

    -- Keyring
    hl.exec_cmd("/usr/bin/gnome-keyring-daemon --start --components=secrets,ssh,pkcs11")

    -- Polkit agent (Quill com tema ryarch)
    hl.exec_cmd("~/.local/bin/quill-polkit-agent")

    -- Monitor
    hl.exec_cmd("~/.config/hypr/scripts/monitor_hotplug.sh")

    -- Cursor
    hl.exec_cmd("hyprctl setcursor aosp-cursors 24")

    -- AGS
    hl.exec_cmd("ags &")
end)
-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "aosp-cursors")
hl.env("HYPRCURSOR_THEME", "aosp-cursors")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in          = 3,
        gaps_out         = 9,

        border_size      = 2,

        col              = {
            active_border   = { colors = { "rgba(255,0,255,1.000)", "rgba(0, 175, 255, 1)" }, angle = 0 },
            inactive_border = { colors = { "rgba(12, 120, 120, 1)", "rgba(120, 120, 120, 1)" }, angle = 0 },
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing    = false,

        layout           = "dwindle",
    },

    decoration = {
        rounding         = 5,
        rounding_power   = 10,

        -- Transparência para o vidro/refração aparecer
        active_opacity   = 0.9,
        inactive_opacity = 0.82,

        shadow           = {
            enabled      = false,
            range        = 1,
            render_power = 1,
            color        = 0xaa000000,
        },

        blur = {
            enabled        = false,
            size           = 8,
            passes         = 3,
            vibrancy       = 0.2,
            ignore_opacity = false,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.config({
    plugin = {
        hyprimate = {
            window = {
                style = "liquid",
                -- Fecha normalmente, sem a animação de "bolha" do hyprimate
                close = { enabled = false },
                options = {
                    liquid = {
                        strength = 1.2,
                        viscosity = 0.2,
                        elasticity = 0.9,
                        momentum = 0.9,
                        variation = 0.7,
                        splash = false,
                    },
                },
            },
            workspace = {
                enabled = false,
                    style = "cube",
            },
        },
    },
})
if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    -- Deep Liquid Glass (estilo próximo do exemplo dark do hyprglass)
    hg.preset("deep", {
        inherits = "glass",

        -- Refração/zoom (visível)
        refraction_strength = 1.0,
        chromatic_aberration = 0.8,
        lens_distortion = 3,
        refraction_flow = 0.3,
        refraction_spread = 1.0,

        -- Lente/refração espalhada (inclui centro)
        edge_height = 0,
        edge_thickness_px = 28,
        fresnel_reflection = 0.0,

        -- Reflexos
        fresnel_strength = 1,
        specular_strength = 0.6,
        specular_angle = 315,

        -- Borda iluminada sutil (1px para dentro)
        bevel_strength = 0.35,
        bevel_size = 5,
        bevel_angle = 315,
        bevel_shadow = 0.5,

        -- Transparência
        glass_opacity = 1,
        tint_color = 0x8899aa22,

        -- Sem blur
        blur_strength = 0.5,
        blur_iterations = 1,

        -- Cor
        brightness = 0.82,
        contrast = 0.9,
        saturation = 0.85,
        vibrancy = 0.2,
        noise_strength = 0.02,
    })

    hg.preset("clear", {
        glass_opacity = 0.8,
        blur_strength = 1.5,
        dark = { brightness = 0.7 },
        light = { brightness = 1.2 },
    })

    hg.preset("contrasted", {
        inherits = "high_contrast",
        contrast = 1.2,
        adaptive_dim = 1.5,
        dark = { tint_color = 0x02142aa9 },
    })

    hg.config({
        enabled = true,
        default_theme = "dark",
        default_preset = "deep",
        tint_color = 0x8899aa22,
        brightness = 0.0,
        dark = { brightness = 0.82 },
        light = { adaptive_boost = 0.5 },
        layers = { enabled = true },
    })

    -- Layer surfaces
    hg.layer("waybar", { preset = "subtle", mask_threshold = 0.05 })
    hg.layer("swaync")
    hg.layer("quickshell:bezel", { preset = "ui", mask_threshold = 0.3 })
    hg.layer("debug-panel", { exclude = true })
end
hl.window_rule({
    name = "disable-blur-except-kitty",
    match = {
        class = "^(?!kitty$).*",
    },
    no_blur = true,
})
-- O painel do swaync abre pelo botão no waybar: anima a layer inteira.
hl.layer_rule({
    match = { namespace = "swaync-control-center" },
    animation = "slide bottom",
})

-- Rofi (launcher): entra/sai com um "pop" (escala). O tempo/curva vem de
-- layersIn/layersOut; aqui só trocamos o estilo para a layer do rofi.
hl.layer_rule({
    match = { namespace = "rofi" },
    animation = "popin 30%",
})


-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
-- Curva com "overshoot": passa do ponto e volta (easeOutBack).
-- O y > 1 no segundo ponto é o que faz a animação ultrapassar o destino.
-- 1.4646 = passa ~7% alem do destino e volta.
hl.curve("easeOutBack", { type = "bezier", points = { { 0.34, 1.4646 }, { 0.64, 1 } } })

-- Default springs
hl.curve("easy", {
    type = "spring",
    mass = 0.8,
    stiffness = 90,
    dampening = 18,
})

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "easeOutQuint" })
-- Transição de cor da borda ao trocar o foco (ex.: depois de fechar uma janela).
-- Antes durava 5.39 (539ms) e parecia que a borda ficava "sobressaindo".
hl.animation({ leaf = "border", enabled = false })
hl.animation({ leaf = "windows", enabled = true, speed = 9, bezier = "easeOutQuint", })
hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 5,
    style = "slide",
    bezier = "easeOutBack",
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 5,
    style = "slide",
    bezier = "easeOutQuint",
})
-- Movimento/reflow das outras janelas ao abrir/fechar (bordas subindo/descendo).
-- Antes herdava de "windows" (900ms) e continuava ~0,5s depois do fade terminar.
hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 8,
    bezier = "easeOutQuint",
})
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 8, bezier = "linear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 5, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide bottom" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 5,
    bezier = "easeOutQuint",
    style = "slide",
})

hl.animation({
    leaf = "workspacesIn",
    enabled = true,
    speed = 5,
    style = "slidevert",
    bezier = "easeOutBack",
})

hl.animation({
    leaf = "workspacesOut",
    enabled = true,
    speed = 5,
    style = "slide",
    bezier = "easeOutQuint",
})
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

hl.window_rule({
    match = { class = "^foot$" },
    opacity = 1,
})
-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "br",
        kb_variant   = "abnt2",
        kb_model     = "",
        kb_options   = "",
        kb_rules     = "",

        follow_mouse = 1,
        repeat_rate = 30,
        repeat_delay = 150,

        sensitivity  = 0, -- -1.0 - 1.0, 0 meaans no modification.

        touchpad     = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal2))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(window))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
local closeWindowBind = hl.bind(mainMod .. " + Q", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
hl.bind(mainMod .. " + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(menu2))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(cmdpaper))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("grimblast save area"))
hl.bind("PRINT", hl.dsp.exec_cmd("grimblast save screen"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/eww/scripts/musicctl.sh"))
-- Pausa/despausa a música (mesma função do botão play/pause do widget do eww)
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("~/.config/eww/scripts/playpause.sh"))
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("~/.config/eww/scripts/usrctl.sh"))
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd("~/.config/eww/scripts/menuctl.sh"))
-- Screen recorder
hl.bind(mainMod .. " + CTRL + R",
    hl.dsp.exec_cmd("wf-recorder -f ~/Videos/recording_$(date +%Y-%m-%d_%H-%M-%S).mp4 -r 60 -c libx264 -p preset=ultrafast & notify-send 'Recorder' 'Recording started'"))

hl.bind(mainMod .. " + CTRL + T",
    hl.dsp.exec_cmd("pkill -INT -x wf-recorder && notify-send 'Recorder' 'Recording finished :3'"))
-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name           = "suppress-maximize-events",
    match          = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    match = { class = "eww" },
    no_focus = true,
    no_blur = true,
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Quill polkit agent: flutuante, centralizado e sem a borda do Hyprland
hl.window_rule({
    name  = "quill-polkit-agent",
    match = { class = "^(quill-polkit-agent|hyprpolkitagent)$" },

    float       = true,
    center      = true,
    border_size = 0,
})

-- (hyprglass configurado acima; bloco duplicado removido)
