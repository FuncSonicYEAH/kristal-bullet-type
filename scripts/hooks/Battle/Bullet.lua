-- Implements white / orange / blue / green bullet damage types on Bullet.
--
-- Public API (compatible with MagicalGlassRedux's bullet types):
--   bullet.type         "white" (default), "orange", "blue" or "green"
--   bullet.heal_amount  HP restored by a green bullet (defaults to 1)
--   bullet:getType()
--   bullet:setType(type)        also tints the bullet to the type's color
--   bullet:getHealTarget()      "ANY" (default), "ALL", "kris", index or PartyBattler
--   bullet:getHealAmount()
--   bullet:onHeal(soul)
--   bullet:getDamage()
--   bullet:canGraze()
--   bullet:onCollide(soul)
--
-- Behaviour:
--   white  - damages the soul on contact, like a normal Kristal bullet
--   orange - only damages while the soul is NOT moving
--   blue   - only damages while the soul IS moving
--   green  - heals the target, cannot be grazed, and is removed on contact

local BaseBullet = Bullet
local lib = Mod and Mod.libs and Mod.libs["bullet_damage_types"]

local Bullet, super = HookSystem.hookScript(BaseBullet)

-- Do not wrap a second collision handler around an existing typed-bullet
-- implementation (e.g. MagicalGlassRedux). Our lib.json declares
-- "magical-glass" as an optional dependency so it runs first when present.
if BaseBullet.getType and BaseBullet.setType and BaseBullet.onHeal then
    if lib then
        lib.using_external = true
    end
    return Bullet
end

local DEFAULT_TYPE = "white"

local TYPE_COLORS = (lib and lib.colors) or {
    white = { 1, 1, 1 },
    orange = { 255 / 255, 160 / 255, 64 / 255 },
    blue = { 20 / 255, 169 / 255, 255 / 255 },
    green = { 0, 1, 0 },
}

--- Resolves a heal target into a list of party battlers.
--- Supports "ANY", "ALL", a party index, a character id, or a PartyBattler.
---@param target any
---@return PartyBattler[]
local function getHealTargets(target)
    local battle = Game.battle
    if not battle then
        return {}
    end

    local party = battle.party or {}

    if type(target) == "number" then
        local battler = party[target]
        return battler and { battler } or {}
    end

    if type(target) == "table" and target.heal then
        return { target }
    end

    if type(target) == "string" then
        if target == "ALL" then
            return TableUtils.copy(party)
        elseif target == "ANY" then
            local candidates = {}
            for _, battler in ipairs(party) do
                if battler:canTarget() then
                    table.insert(candidates, battler)
                end
            end
            if #candidates == 0 then
                return TableUtils.copy(party)
            end
            return { TableUtils.pick(candidates) }
        else
            local char_id = string.lower(target)
            for _, battler in ipairs(party) do
                if battler.chara and battler.chara.id == char_id then
                    return { battler }
                end
            end
        end
    end

    return {}
end

function Bullet:init(x, y, texture)
    super.init(self, x, y, texture)

    -- Type of the bullet: "white", "orange", "blue" or "green".
    self.type = DEFAULT_TYPE
    -- Amount of HP a green bullet restores (defaults to 1 when nil).
    self.heal_amount = nil
end

--- Gets the bullet's damage type.
---@return string
function Bullet:getType()
    return self.type or DEFAULT_TYPE
end

--- Sets the bullet's damage type and tints it to the matching color.
---@param bullet_type? string
function Bullet:setType(bullet_type)
    self.type = bullet_type or DEFAULT_TYPE

    local color = TYPE_COLORS[self.type] or TYPE_COLORS.white
    self:setColor(color[1], color[2], color[3])
end

--- *(Override)* Gets who a green bullet heals.
---@return "ANY"|"ALL"|string|number|PartyBattler
function Bullet:getHealTarget()
    return "ANY"
end

--- *(Override)* Gets how much HP a green bullet restores.
---@return number
function Bullet:getHealAmount()
    return self.heal_amount or 1
end

--- *(Override)* Called when a green bullet touches the soul.
---@param soul Soul
---@return PartyBattler[] battlers_healed
function Bullet:onHeal(soul)
    local amount = self:getHealAmount()
    local target = self:getHealTarget()

    -- Use the battle's own healing helper if another library provides one.
    if Game.battle and Game.battle.heal then
        return Game.battle:heal(amount, true, target)
    end

    local battlers = getHealTargets(target)
    for _, battler in ipairs(battlers) do
        battler:heal(amount)
    end

    return battlers
end

--- *(Override)* Green bullets deal no damage.
---@return number
function Bullet:getDamage()
    if self:getType() == "green" then
        return 0
    end
    return super.getDamage(self)
end

--- *(Override)* Green bullets cannot be grazed.
---@return boolean
function Bullet:canGraze()
    if self:getType() == "green" then
        return false
    end
    return super.canGraze(self)
end

--- *(Override)* Called when the bullet collides with the player's soul.
---
--- White: always damages when not invulnerable.
--- Orange: damages only while the soul is standing still.
--- Blue: damages only while the soul is moving.
--- Green: heals instead of damaging and is always removed on contact.
---@param soul Soul
function Bullet:onCollide(soul)
    local bullet_type = self:getType()

    if bullet_type == "green" then
        self:onHeal(soul)
        self.destroy_on_hit = true
        self:remove()
        return
    end

    -- Safe contact for orange/blue attacks: let the bullet pass through.
    if bullet_type == "blue" and not soul:isMoving() then
        return
    end
    if bullet_type == "orange" and soul:isMoving() then
        return
    end

    if not Game:hasInvulnerability() then
        self:onDamage(soul)
    end

    if self.destroy_on_hit then
        self:remove()
    end
end

return Bullet
