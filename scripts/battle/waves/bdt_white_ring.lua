-- 白色弹幕示例：从场地中心向外扩散的环形弹幕
-- 白色为普通伤害类型，碰到即受伤。
-- 可用作敌人 waves 列表中的 wave id：bdt_white_ring
local WhiteRing, super = Class(Wave)

function WhiteRing:init()
    super.init(self)

    -- 初始把灵魂放在场地偏下方，给第一轮弹幕留出反应空间
    self.soul_offset_y = 42
    self.time = 7
    self.ring = 0
end

function WhiteRing:onStart()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()

    -- 每 1.2 秒放出一圈 16 颗白色子弹，并让下一圈稍微旋转
    self.timer:every(1.2, function()
        local offset = self.ring * math.rad(11.25)
        local count = 16
        local radius = 8

        for i = 0, count - 1 do
            local angle = offset + (i / count) * math.pi * 2
            local x = cx + math.cos(angle) * radius
            local y = cy + math.sin(angle) * radius

            self:spawnBullet("typed_bullet", x, y, angle, 4.2, "white")
        end

        self.ring = self.ring + 1
    end)
end

function WhiteRing:update()
    super.update(self)
end

return WhiteRing
