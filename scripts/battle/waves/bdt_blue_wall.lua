-- 蓝色弹幕示例：一整列蓝色弹墙缓慢横穿场地
-- 蓝色只有在灵魂移动时才会造成伤害；
-- 让灵魂保持静止，蓝墙就会安全地从身上穿过去。
-- 可用作敌人 waves 列表中的 wave id：bdt_blue_wall
local BlueWall, super = Class(Wave)

function BlueWall:init()
    super.init(self)

    self.time = 7
    self.wall_index = 0
end

function BlueWall:onStart()
    local arena = Game.battle.arena

    -- 每 1.7 秒生成一列贯穿整个场地高度的蓝墙，左右交替
    self.timer:every(1.7, function()
        local from_left = (self.wall_index % 2 == 0)
        local x = from_left and (arena.left - 12) or (arena.right + 12)
        local dir = from_left and 0 or math.pi

        -- 间距小于子弹高度，让整列看起来是一面连续的墙
        for y = arena.top - 4, arena.bottom + 4, 12 do
            local bullet = self:spawnBullet("typed_bullet", x, y, dir, 4.2, "blue")
            -- 墙会自己横穿场地，不需要因为离开屏幕而被提前移除
            bullet.remove_offscreen = false
        end

        self.wall_index = self.wall_index + 1
    end)
end

function BlueWall:update()
    super.update(self)
end

return BlueWall
