-- 绿色弹幕示例：从场地四边慢慢飞向灵魂的绿色治疗弹
-- 绿色碰到灵魂不会造成伤害，而是回复 HP，并且碰到就消失。
-- 可用作敌人 waves 列表中的 wave id：bdt_green_heal
local GreenHeal, super = Class(Wave)

function GreenHeal:init()
    super.init(self)

    self.time = 6.5
end

function GreenHeal:onStart()
    local arena = Game.battle.arena
    local sides = { "left", "right", "top", "bottom" }

    -- 每 0.45 秒从随机一边生成一颗追踪当前灵魂位置的慢速绿弹
    self.timer:every(0.45, function()
        local soul = Game.battle.soul
        if not soul then
            return
        end

        local side = sides[math.random(#sides)]
        local x, y
        if side == "left" then
            x = arena.left + 4
            y = MathUtils.random(arena.top + 10, arena.bottom - 10)
        elseif side == "right" then
            x = arena.right - 4
            y = MathUtils.random(arena.top + 10, arena.bottom - 10)
        elseif side == "top" then
            x = MathUtils.random(arena.left + 10, arena.right - 10)
            y = arena.top + 4
        else
            x = MathUtils.random(arena.left + 10, arena.right - 10)
            y = arena.bottom - 4
        end

        -- 朝灵魂当前位置发射，并加一点随机偏移，让绿弹稍微散开
        local base_angle = MathUtils.angle(x, y, soul.x, soul.y)
        local angle = base_angle + MathUtils.random(-0.3, 0.3)

        -- 最后一颗参数是回血量（默认 1）
        self:spawnBullet("typed_bullet", x, y, angle, 2.2, "green", 1)
    end)
end

function GreenHeal:update()
    super.update(self)
end

return GreenHeal
