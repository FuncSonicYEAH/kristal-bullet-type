-- 橙色弹幕示例：带缺口的橙色弹墙从左右两侧交替扫过场地
-- 橙色只有在灵魂静止不动时才会造成伤害；
-- 移动穿过橙色子弹，或待在缺口里，都是安全的。
-- 可用作敌人 waves 列表中的 wave id：bdt_orange_sweep
local OrangeSweep, super = Class(Wave)

function OrangeSweep:init()
    super.init(self)

    self.time = 7.5
    self.wall_index = 0
end

function OrangeSweep:onStart()
    local arena = Game.battle.arena
    local gap_row
    local rows = math.max(1, math.floor((arena.height - 16) / 18))

    -- 每 1.5 秒生成一面竖墙，左右交替
    self.timer:every(1.5, function()
        local from_left = (self.wall_index % 2 == 0)
        local x = from_left and (arena.left - 12) or (arena.right + 12)
        local dir = from_left and 0 or math.pi

        -- 随机选两行作为缺口，让玩家可以移动进去躲避
        gap_row = math.random(1, rows - 1)

        for i = 0, rows do
            if math.abs(i - gap_row) > 1 then
                local y = arena.top + 8 + i * 18
                self:spawnBullet("typed_bullet", x, y, dir, 4, "orange")
            end
        end

        self.wall_index = self.wall_index + 1
    end)
end

function OrangeSweep:update()
    super.update(self)
end

return OrangeSweep
