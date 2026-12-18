-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │                                                                          │
-- │   L O O K                                                                │
-- │   appearance · gaps, borders, blur, layouts                              │
-- │                                                                          │
-- │   github.com/andreumassanet/impasto                                      │
-- │                                                                          │
-- ╰──────────────────────────────────────────────────────────────────────────╯

-- ── GENERAL ─────────────────────────────────────────────────────────────────

hl.config({
    general = {
        -- gaps_out matches the bar's edge margin (Bar.edgeMargin). gaps_in
        -- applies to each side, so 7 gives 14 px between windows.
        gaps_in  = 7,
        gaps_out = 18,

        -- No borders, hence no col.*_border: the gaps and rounding separate
        -- windows.
        border_size = 0,

        -- Snap floating windows to the same gaps tiled ones get.
        snap = {
            enabled        = true,
            window_gap     = 14,
            monitor_gap    = 18,
            border_overlap = false,
        },

        resize_on_border = true,
        allow_tearing    = false,

        layout = "dwindle",
    },
})


-- ── RENDER ──────────────────────────────────────────────────────────────────

hl.config({
    render = {
        -- No switch to HDR when an application goes full-screen: a panel that
        -- reports HDR goes black for seconds on each switch, into full screen
        -- and out of it, for a video that is not HDR at all.
        cm_auto_hdr = 0,
    },
})


-- ── DECORATION ──────────────────────────────────────────────────────────────

hl.config({
    decoration = {
        -- rounding_power 2 is a circular arc, like a QML Rectangle's corner.
        rounding       = 22,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        -- Toggled from Settings → Appearance: CompositorService.applyShadow
        -- pushes it at startup and on `configreloaded`, using the values in
        -- Theme.qml (shared with the bar's capsules). Off without the shell.
        shadow = {
            enabled      = false,
            range        = 14,
            render_power = 3,
        },

        blur = {
            enabled           = true,
            size              = 6,
            passes            = 2,
            ignore_opacity    = true,
            new_optimizations = true,
            xray              = true,
        },
    },
})


-- ── GLASS ───────────────────────────────────────────────────────────────────

-- hyprglass (built by `./setup plugins`): refracted blur behind windows. The
-- guard skips the block on the first parse, before the plugin is loaded.
--
-- Off without the shell; toggled from Settings → Appearance and pushed by
-- CompositorService like the shadow.
--
-- Tuned for kitty at 0.90 opacity, where the defaults flatten the background
-- into a wash: less blur, no dimming or tone mapping, a lighter tint and a
-- stronger edge. Only values that differ from the defaults are listed. Layer
-- glass is on for the bar's island and capsules, using the same `terminal`
-- preset as kitty.
if hl.plugin.hyprglass ~= nil then
    local hg = hl.plugin.hyprglass

    -- Glisse-ish starting point: the built-in `pomme` preset (Apple look-alike),
    -- plus a lens edge the plugin leaves off by default. The lens is what reads
    -- as thick glass: a crisp bend at the rim, a flat center, mirrored there.
    -- A user preset reusing a built-in name extends it.
    hg.preset("glisse", {
        inherits            = "pomme",
        blur_strength        = 0.6,
        refraction_strength  = 2.5,
        chromatic_aberration = 0.9,
        fresnel_strength     = 1.0,
        fresnel_reflection   = 0.6,
        specular_strength    = 1.0,
        edge_height          = 40,   -- taller edge -> stronger lens
        edge_thickness_px    = 24,   -- wider lens band
        lens_distortion      = 0.45,
    })

    -- The terminal gets the lock screen's wide blur, barely dimmed, with
    -- colour kept: blur_strength is in 12 px units, so 3.4 ≈ the lock's
    -- 41 px MultiEffect radius.
    hg.preset("terminal", {
        inherits        = "glisse",
        blur_strength   = 3.4,
        blur_iterations = 3,
        saturation      = 0.7,
        vibrancy        = 0.0,
        brightness      = 0.95,
        contrast        = 1.0,
        adaptive_dim    = 0.0,
        -- The lock's blue is its blurred blue wallpaper showing through; the
        -- same accent-blue glass tint gives the terminal that cast.
        tint_color      = 0x2b77b714,
    })

    hl.window_rule({
        name  = "kitty-lock-blur",
        match = { class = "^(kitty)$" },
        tag   = "+hyprglass_preset_terminal",
    })

    -- The island and the bar's capsules share kitty's glass. The layer is a
    -- full-screen transparent surface, so contour gives each visible shape
    -- (island, capsules, panels) its own edge instead of one layer-wide box;
    -- mask_threshold sits above the faint sheen so it is not glassed.
    hg.layer("impasto-bar", {
        preset         = "terminal",
        mask_mode      = "contour",
        mask_threshold = 0.05,
    })

    hg.config({
        enabled        = false,
        default_preset = "glisse",
        layers         = { enabled = true },

        blur_strength        = 0.7,    -- default 2.0

        -- Edge effects, all raised so the pane still reads at 0.90 opacity.
        refraction_strength  = 1.0,
        chromatic_aberration = 0.6,
        fresnel_strength     = 1.0,
        specular_strength    = 1.0,
        edge_thickness       = 0.10,

        -- Less magnification; it smears at this blur level.
        lens_distortion      = 0.3,

        -- Default tint at half alpha.
        tint_color           = 0x8899aa11,

        -- Tone mapping off: the dark preset dims and flattens an already
        -- dark wallpaper.
        dark = {
            brightness   = 1.0,
            contrast     = 1.0,
            saturation   = 0.9,
            adaptive_dim = 0.0,
        },
    })
end


-- ── LAYOUTS ─────────────────────────────────────────────────────────────────

hl.config({
    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = true,
    },

    -- No update news or donation popups.
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})
