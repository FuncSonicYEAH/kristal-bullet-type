-- Demo wave that cycles through white, orange, blue and green bullets.
-- Add "bullet_damage_types_demo" to an enemy's `waves` table to try it out.
local Demo, super = Class(Wave)

local TYPES = { "white", "orange", "blue", "green" }

function Demo:init()
    super.init(self)

    self.index = 0
end

function Demo:onStart()
    -- Spawn one bullet every 0.5 seconds, cycling through the four types
    self.timer:every(1 / 2, function()
        self.index = (self.index % #TYPES) + 1
        local bullet_type = TYPES[self.index]

        local arena = Game.battle.arena
        local x, y, dir
        if self.index % 2 == 1 then
            -- From the right side, moving left
            x = SCREEN_WIDTH + 20
            y = MathUtils.random(arena.top, arena.bottom)
            dir = math.rad(180)
        else
            -- From the left side, moving right
            x = -20
            y = MathUtils.random(arena.top, arena.bottom)
            dir = 0
        end

        local bullet = self:spawnBullet("typed_bullet", x, y, dir, 6, bullet_type)
        -- Spawned offscreen, so don't let Bullet:update() remove it immediately
        bullet.remove_offscreen = false
    end)
end

function Demo:update()
    super.update(self)
end

return Demo
