# BulletDamageTypes

[English](README-en.md) | 中文

一个给 Kristal 增加**弹幕伤害类型**的库.

## 伤害类型

| 类型 | 颜色 | 效果 |
| --- | --- | --- |
| `white` | 白色（默认） | 普通伤害 |
| `orange` | 橙色 | 只有**站着不动**时才会受伤，移动时安全穿过 |
| `blue` | 蓝色 | 只有**移动**时才会受伤，站着不动时安全穿过 |
| `green` | 绿色 | 碰到时**回血**而不是受伤，碰到后消失，且不能被擦弹（graze） |

- 橙色 / 蓝色攻击在安全状态下不会触发伤害，也不会因为 `destroy_on_hit` 而消失，会直接穿过灵魂。
- 绿色攻击默认回复 1 点 HP，对随机一名可选的队友生效；可以通过 `heal_amount` 或重写方法修改。
- 绿色攻击在玩家处于无敌帧时也能回血，并且碰到即消失。
- 非绿色攻击的伤害与擦弹逻辑保持 Kristal 原版行为。

## 用法

### 1. 给任意已有弹幕设置类型

所有继承 `Bullet` 的弹幕在 `super.init()` 后都会拥有 `type`（默认 `"white"`）：

```lua
local bullet = self:spawnBullet("smallbullet", x, y, dir, speed)
bullet:setType("blue")       -- 设置类型并染成对应颜色
bullet.heal_amount = 2       -- 如果改成 green，每次回 2 HP
```

也可以直接赋值字段 `bullet.type = "orange"`，行为会生效，但不会自动染色；推荐使用 `setType()`。

### 2. 自定义子弹

```lua
local MyBullet, super = Class(Bullet)

function MyBullet:init(x, y)
    super.init(self, x, y, "bullets/my_bullet")
    self:setType("orange")
end

function MyBullet:update()
    super.update(self)
end

return MyBullet
```

如果自定义子弹重写了 `onCollide(soul)`，需要调用 `super.onCollide(self, soul)` 才能保留伤害类型逻辑。

### 3. 绿色回血目标

```lua
function MyGreenBullet:getHealTarget()
    return "ALL"      -- 全体队友；也可以是 "kris"、队友序号、某个 PartyBattler
end

function MyGreenBullet:getHealAmount()
    return 5          -- 覆盖 heal_amount
end
```

## API

`Bullet` 上新增 / 覆盖的方法和字段：

- `bullet.type`：`"white"` / `"orange"` / `"blue"` / `"green"`
- `bullet.heal_amount`：绿色弹幕回血量（`nil` 时默认 1）
- `bullet:getType()`
- `bullet:setType(type)`：设置类型并染色
- `bullet:getHealTarget()`：默认 `"ANY"`
- `bullet:getHealAmount()`：默认 `self.heal_amount or 1`
- `bullet:onHeal(soul)`：执行回血，返回被治疗的 Battler 列表
- `bullet:getDamage()`：绿色返回 0，其余走原版
- `bullet:canGraze()`：绿色返回 false，其余走原版
- `bullet:onCollide(soul)`：按类型处理碰撞

库表上的常量：

```lua
local lib = Mod.libs["bullet_damage_types"]
lib.types.WHITE -- "white"
lib.types.ORANGE -- "orange"
lib.types.BLUE -- "blue"
lib.types.GREEN -- "green"
```

## 与 MagicalGlassRedux 的兼容性

它内部也实现了相同的 `Bullet.type` 系统。
本库在 `lib.json` 中把 `magical-glass` 声明为可选依赖，并在安装 Hook 时检测 `Bullet.getType` / `setType` / `onHeal` 是否已存在：

- 如果已经存在（例如 MagicalGlassRedux 已加载），本库不会重复挂钩子，避免双重伤害或双重回血，直接复用已有实现；
- 如果没有其他库提供该功能，本库会完整安装自己的实现。

API 与 MagicalGlassRedux 保持一致，因此两种情况下弹幕类型行为相同。可通过 `Mod.libs["bullet_damage_types"].using_external` 查看当前是否复用了外部实现。
