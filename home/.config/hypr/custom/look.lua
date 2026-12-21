-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │   L O O K   ·   l o c a l   o v e r r i d e                              │
-- ╰──────────────────────────────────────────────────────────────────────────╯

-- Liquid glass on the shell's bar and dock layers, the same hyprglass look
-- kitty has (`terminal` preset in modules/look.lua). The bar's capsules are
-- 32 px tall, so the lens is thinner than the window's: an 8 px rim with a
-- shorter bend still reads as thick glass at that size.
if hl.plugin.hyprglass ~= nil then
    local hg = hl.plugin.hyprglass

    hg.preset("terminal-ui", {
        inherits          = "terminal",
        edge_thickness_px = 8,
        edge_height       = 18,
        lens_distortion   = 0.2,
    })

    hg.config({
        layers = {
            enabled        = true,
            mask_mode      = "contour",
            mask_threshold = 0.05,
            live_resample  = true,
        },
    })

    hg.layer("impasto-bar",  { preset = "terminal-ui", mask_mode = "contour", mask_threshold = 0.05 })
    hg.layer("impasto-dock", { preset = "terminal-ui", mask_mode = "contour", mask_threshold = 0.05 })
end
