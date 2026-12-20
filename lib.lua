-- Bullet Damage Types
--
-- Adds Undertale/Deltarune-style bullet damage types to every Bullet:
--   "white"  - normal damage
--   "orange" - damages the soul only while it is standing still
--   "blue"   - damages the soul only while it is moving
--   "green"  - heals the party on contact instead of damaging
--
-- The Bullet hooks are in scripts/hooks/Battle/Bullet.lua.
-- Example content:
--   scripts/battle/bullets/typed_bullet.lua   (spawnable bullet with a type)
--   scripts/battle/waves/bullet_damage_types_demo.lua

local lib = {
    -- Constants for the four supported damage types.
    types = {
        WHITE = "white",
        ORANGE = "orange",
        BLUE = "blue",
        GREEN = "green",
    },

    -- Tint applied by Bullet:setType(). Same palette as MagicalGlassRedux.
    colors = {
        white = { 1, 1, 1 },
        orange = { 255 / 255, 160 / 255, 64 / 255 },
        blue = { 20 / 255, 169 / 255, 255 / 255 },
        green = { 0, 1, 0 },
    },

    -- Set to true by the Bullet hook if another library (for example
    -- MagicalGlassRedux) already implements typed bullets. In that case this
    -- library reuses that implementation and does not install duplicate
    -- collision hooks.
    using_external = false,
}

function lib:init()
    -- Keep the same wording as other libraries so kristal-i18n can translate it.
    if Logging and Logging.info then
        Logging.info("Enabled library " .. self.info.id .. ".")
    end
end

return lib
