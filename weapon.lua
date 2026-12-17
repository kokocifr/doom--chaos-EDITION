local Bullet = require("bullet")

local Weapon = {}
Weapon.__index = Weapon

Weapon.Types = {
    Revolver = {
        damage = 28,
        fireRate = 0.45,
        projectiles = 1,
        spread = 0.03,
        speed = 760,
        magazine = 6,
        reloadTime = 1.05
    },
    ["Burst Rifle"] = {
        damage = 9,
        fireRate = 0.13,
        projectiles = 2,
        spread = 0.12,
        speed = 820,
        magazine = 24,
        reloadTime = 1.35
    },
    LMG = {
        damage = 7,
        fireRate = 0.07,
        projectiles = 1,
        spread = 0.2,
        speed = 760,
        magazine = 70,
        reloadTime = 2.1
    },
    ["Rocket Launcher"] = {
        damage = 55,
        fireRate = 0.85,
        projectiles = 1,
        spread = 0.04,
        speed = 480,
        explosionRadius = 70,
        magazine = 4,
        reloadTime = 2.25
    },
    Flamethrower = {
        damage = 5,
        fireRate = 0.04,
        projectiles = 2,
        spread = 0.35,
        speed = 360,
        burn = 1,
        magazine = 95,
        reloadTime = 1.75
    },
    Crossbow = {
        damage = 42,
        fireRate = 0.55,
        projectiles = 1,
        spread = 0.02,
        speed = 900,
        pierce = 1,
        magazine = 5,
        reloadTime = 1.3
    },
    ["Plasma Cannon"] = {
        damage = 18,
        fireRate = 0.18,
        projectiles = 1,
        spread = 0.08,
        speed = 650,
        freezeChance = 0.08,
        magazine = 14,
        reloadTime = 1.65
    },
    ["Laser Beam"] = {
        damage = 4,
        fireRate = 0.025,
        projectiles = 1,
        spread = 0,
        speed = 1200,
        pierce = 3,
        magazine = 120,
        reloadTime = 1.55
    },
    Minigun = {
        damage = 5,
        fireRate = 0.035,
        projectiles = 1,
        spread = 0.28,
        speed = 780,
        magazine = 140,
        reloadTime = 2.85
    },
    ["Black Hole Gun"] = {
        damage = 35,
        fireRate = 1.1,
        projectiles = 1,
        spread = 0.04,
        speed = 420,
        explosionRadius = 120,
        magazine = 3,
        reloadTime = 2.6
    }
}

Weapon.Names = {
    "Revolver",
    "Burst Rifle",
    "LMG",
    "Rocket Launcher",
    "Flamethrower",
    "Crossbow",
    "Plasma Cannon",
    "Laser Beam",
    "Minigun",
    "Black Hole Gun"
}

function Weapon.new()

    local self = setmetatable({}, Weapon)

    self.level = 1
    self.name = "Chaos Blaster"

    self.damage = 10
    self.fireRate = 0.25

    self.projectiles = 1
    self.spread = 0.15
    self.bulletSpeed = 700

    self.cooldown = 0
    self.heat = 0
    self.corrupted = false
    self.magazine = 18
    self.maxAmmo = self.magazine
    self.ammo = self.magazine
    self.reloadTime = 1.2
    self.reloadTimer = nil
    self.reloading = false

    return self
end

function Weapon:setType(name)

    local data =
        Weapon.Types[name]

    if not data then
        return false
    end

    self.name = name
    self.damage = data.damage
    self.fireRate = data.fireRate
    self.projectiles = data.projectiles
    self.spread = data.spread
    self.bulletSpeed = data.speed
    self.explosionRadius = data.explosionRadius or 0
    self.burn = data.burn or 0
    self.pierce = data.pierce or 0
    self.freezeChance = data.freezeChance or 0
    self.corrupted = false
    self.magazine = data.magazine or 18
    self.maxAmmo = self.magazine
    self.ammo = self.magazine
    self.reloadTime = data.reloadTime or 1.2
    self.reloadTimer = nil
    self.reloading = false

    local ok, Meta = pcall(require, "meta")
    if ok then
        if Meta.applyRunBonuses then
            Meta.applyRunBonuses(nil, self)
        end
        if Meta.applyMastery then
            Meta.applyMastery(self)
        end
    end

    return true
end

function Weapon.randomName()
    return Weapon.Names[
        love.math.random(1, #Weapon.Names)
    ]
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Weapon:update(dt)

    if self.cooldown > 0 then
        self.cooldown = self.cooldown - dt
    end

    self.heat =
        math.max(
            0,
            (self.heat or 0) - dt * 18
        )

    if self.reloading then
        self.reloadTimer =
            math.max(
                0,
                (self.reloadTimer or self.reloadTime or 1) - dt
            )

        if self.reloadTimer <= 0 then
            self.reloading = false
            self.reloadTimer = nil
            self.ammo = self.magazine or self.maxAmmo or self.ammo or 1
            self.maxAmmo = self.magazine or self.maxAmmo or self.ammo
        end
    end
end

function Weapon:reload()
    if self.reloading then
        return false
    end

    local maxAmmo = self.magazine or self.maxAmmo

    if not maxAmmo
    or (self.ammo or maxAmmo) >= maxAmmo then
        return false
    end

    self.reloading = true
    self.reloadTimer = self.reloadTime or 1
    self.cooldown = math.max(self.cooldown or 0, 0.08)

    local audioOk, Audio = pcall(require, "audio")
    if audioOk then
        Audio.play("click", 0.35)
    end

    return true
end

--------------------------------------------------
-- SHOOT
--------------------------------------------------

function Weapon:shoot(player, bullets)

    if self.cooldown > 0 then
        return
    end

    if self.reloading then
        return
    end

    if _G.creativeCheats
    and _G.creativeCheats.infiniteAmmo then
        self.ammo = self.magazine or self.maxAmmo or self.ammo
        self.reloadTimer = nil
        self.reloading = false
    elseif (self.ammo or self.magazine or 1) <= 0 then
        self:reload()
        return
    end

    self.cooldown = self.fireRate
    player.recoil = 7
    self.heat =
        math.min(
            140,
            (self.heat or 0) + 7
        )

    local ok, Stats =
        pcall(require, "stats")

    if ok then
        Stats.shotFired()
    end

    local audioOk, Audio =
        pcall(require, "audio")

    if audioOk then
        if self.name:find("Rocket") then
            Audio.play("rocket", 0.7, 0.9)
        else
            Audio.play("shoot", 0.32)
        end
    end

    if not (_G.creativeCheats and _G.creativeCheats.infiniteAmmo) then
        self.ammo = math.max(0, (self.ammo or self.magazine or 1) - 1)
    end

    local Virtual =
        require("virtual")

    local mx,my =
        Virtual.getMousePosition()

    local angle =
        math.atan2(
            my - player.y,
            mx - player.x
        )

    for i = 1,self.projectiles do

        local spread =
            (love.math.random() - 0.5)
            * (self.spread or 0.15)

        local damage =
            self.damage

        if (self.heat or 0) >= 90 then
            damage = damage * 2
        end

        if self.corrupted then
            damage = damage * 4
        end

        if (self.critChance or 0) > 0
        and love.math.random() < self.critChance then
            damage = damage * (self.critDamage or 2)
        end

        local bullet =
            Bullet.new(
                player.x,
                player.y,
                angle + spread,
                damage
            )

        bullet.speed =
            self.bulletSpeed or bullet.speed

        bullet.vx =
            math.cos(bullet.angle) * bullet.speed

        bullet.vy =
            math.sin(bullet.angle) * bullet.speed

        bullet.explosionRadius = self.explosionRadius or 0
        bullet.pierce = self.pierce or 0
        bullet.ricochet = self.ricochet or 0
        bullet.freezeChance = self.freezeChance or 0
        bullet.corrupted = self.corrupted
        bullet.magnetic = self.corrupted or self.name == "Black Hole Gun"

        if _G.creativeValues then
            bullet.radius =
                (bullet.radius or 4) *
                (_G.creativeValues.bulletSize or 1)
        end

        if self.permanentBulletScale then
            bullet.radius =
                (bullet.radius or 4) *
                self.permanentBulletScale
        end

        if _G.creativeCheats then
            bullet.rainbow = _G.creativeCheats.rainbowBullets
            bullet.trail = _G.creativeCheats.bulletTrails
        end

        table.insert(bullets, bullet)
    end

    if self.corrupted
    and love.math.random() < 0.08 then
        player:takeDamage(
            math.max(3, self.damage * 0.4)
        )

        local ok, UI =
            pcall(require, "ui")

        if ok then
            UI.shake(7, 0.18)
            UI.addNotification("Corruption backlash")
        end

        if audioOk then
            Audio.play("glitch", 0.9)
        end
    end

    if not (_G.creativeCheats and _G.creativeCheats.infiniteAmmo)
    and (self.ammo or 0) <= 0 then
        self:reload()
    end
end

function Weapon:corrupt()
    if self.corrupted then
        return
    end

    self.corrupted = true
    self.name = "Corrupted " .. self.name
    self.damage = self.damage * 3
    self.fireRate = math.max(0.025, self.fireRate * 0.85)
    self.projectiles = (self.projectiles or 1) + 1
    self.reloadTime = math.max(0.55, (self.reloadTime or 1) * 0.85)
end

--------------------------------------------------
-- UPGRADE
--------------------------------------------------

function Weapon:upgrade()

    self.level = self.level + 1

    self.damage =
        self.damage + 2

    self.fireRate =
        math.max(
            0.05,
            self.fireRate - 0.01
        )

    if self.level == 5 then
        self.projectiles = 2
        self.magazine = math.floor((self.magazine or self.maxAmmo or 18) * 1.2)
        self.maxAmmo = self.magazine
        self.ammo = math.min(self.ammo or self.magazine, self.magazine)
    end

    if self.level == 10 then
        self.projectiles = 3
        self.reloadTime = math.max(0.45, (self.reloadTime or 1) * 0.85)
    end
end

--------------------------------------------------
-- INFO
--------------------------------------------------

function Weapon:getName()

    local heat =
        (self.heat or 0) >= 90
        and " OVERCHARGE"
        or ""

    return self.name .. " Lv." ..
        self.level .. heat
end

return Weapon
