---@class TypedBullet : Bullet
--- A small bullet that can be spawned with any of the four damage types.
---
--- Spawn with: Wave:spawnBullet("typed_bullet", x, y, dir, speed, type, heal_amount)
local TypedBullet, super = Class(Bullet)

---@param x number
---@param y number
---@param dir number
---@param speed number
---@param bullet_type? string # "white" (default), "orange", "blue" or "green"
---@param heal_amount? number # HP restored by a green bullet (defaults to 1)
function TypedBullet:init(x, y, dir, speed, bullet_type, heal_amount)
    super.init(self, x, y, "bullets/typed_bullet")

    -- Move in dir radians (0 = right, pi = left)
    self.physics.direction = dir or 0
    self.physics.speed = speed or 6

    -- Amount of HP a green bullet restores
    self.heal_amount = heal_amount

    -- Sets self.type and tints the bullet to match the type
    self:setType(bullet_type or "white")
end

function TypedBullet:update()
    super.update(self)
end

return TypedBullet
