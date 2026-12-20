# BulletDamageTypes

English | [中文](README.md)

A library that adds **bullet hell damage types** to Kristal. 

## Types of Damage

| Type | Color | Effect | | --- | --- | --- |

| `white` | White (default) | Normal damage |

| `orange` | Orange | Injuries only occur when **standing still**; safely pass through |

| `blue` | Blue | Injuries only occur when **moving**; safely pass through while standing still |

| `green` | Green | **Regenerates health** on contact rather than damage; disappears upon contact and cannot be grazeed |

- Orange/blue attacks do not trigger damage when safe, nor do they disappear due to 'destroy_on_hit'; they pass directly through souls. 
- Green attacks default to 1 HP restore, effective on one random selectable teammate; Can be modified via 'heal_amount' or rewrite methods. 
- Green attacks can heal even when the player is in an invincibility frame and disappears upon contact. 
- Non-green attack damage and grazing logic maintain Kristal original behavior. 

## Usage

### 1. Set the type for any existing bullet comments

All bullet comments inheriting 'Bullet' will have 'type' (default '"white"') after 'super.init()': 

```lua
local bullet = self:spawnBullet("smallbullet", x, y, dir, speed)
bullet:setType("blue") -- Set the type and dye it to the corresponding color
bullet.heal_amount = 2 -- If changed to green, each regeneration is 2 HP
```

You can also directly assign the field 'bullet.type = "orange"', which will take effect but will not be automatically colored; It is recommended to use 'setType()'. 

### 2. Custom bullets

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

If a custom bullet overrides 'onCollide(soul)', you need to call 'super.onCollide(self, soul)' to preserve the damage type logic. 

### 3. Green healing target

```lua
function MyGreenBullet:getHealTarget()
return "ALL" -- All teammates; It can also be "kris", teammate numbers, or a PartyBattler
end

function MyGreenBullet:getHealAmount()
return 5 -- Overrides heal_amount
end
```

## API

Methods and fields added/overridden on 'Bullet': 

- `bullet.type`：`"white"` / `"orange"` / `"blue"` / `"green"`
- 'bullet.heal_amount': Green barrage heals (default is 1 when 'nil')
- `bullet:getType()`
- 'bullet:setType(type)': Set the type and color
- 'bullet:getHealTarget()': default '"ANY"'
- 'bullet:getHealAmount()': default 'self.heal_amount or 1'
- 'bullet:onHeal(soul)': Performs healing, returning the list of healed Battlers
- 'bullet:getDamage()': Returns 0 in green, the rest follows the original version
- 'bullet:canGraze()': Returns false in green, otherwise uses the original version
- 'bullet:onCollide(soul)': Handles collisions by type

Constants on the library table: 

```lua
local lib = Mod.libs["bullet_damage_types"]
lib.types.WHITE -- "white" 
lib.types.ORANGE -- "orange" 
lib.types.BLUE -- "blue" 
lib.types.GREEN -- "green" 
```

## Compatibility with MagicalGlassRedux

It also internally implements the same 'Bullet.type' system. 
This library declares 'magical-glass' as an optional dependency in 'lib.json' and checks whether 'Bullet.getType' / 'setType' / 'onHeal' already exists when installing the hook: 

- If already existing (e.g., MagicalGlassRedux is loaded), this library will not reapply hooks to avoid double damage or double healing, and directly reuse existing implementations; 
- If no other library provides this feature, this library will fully install its own implementation. 

The API is consistent with MagicalGlassRedux, so the barrage type behaves the same in both cases. You can check whether external implementations are currently being reused using 'Mod.libs["bullet_damage_types"].using_external'.
