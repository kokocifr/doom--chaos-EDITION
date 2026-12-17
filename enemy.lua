local Enemy = {}
Enemy.__index = Enemy

--------------------------------------------------
-- ENEMY TYPES
--------------------------------------------------

local TYPES = {
    {
        name = "Grunt",
        shape = "circle",
        color = {1,0,0},
        hp = 30,
        speed = 100,
        damage = 10
    },
    {
        name = "Runner",
        shape = "triangle",
        color = {1,1,0},
        hp = 20,
        speed = 180,
        damage = 8
    },
    {
        name = "Tank",
        shape = "square",
        color = {0.7,0.2,0.2},
        hp = 100,
        speed = 60,
        damage = 20
    },
    {
        name = "Dasher",
        shape = "diamond",
        color = {0,1,1},
        hp = 35,
        speed = 220,
        damage = 12
    },
    {
        name = "Healer",
        shape = "pentagon",
        color = {0,1,0},
        hp = 50,
        speed = 80,
        damage = 8
    },
    {
        name = "Medic",
        shape = "pentagon",
        color = {0.2,1,0.35},
        hp = 70,
        speed = 95,
        damage = 6,
        behavior = "medic"
    },
    {
        name = "Shooter",
        shape = "hexagon",
        color = {1,0.5,0},
        hp = 60,
        speed = 70,
        damage = 15
    },
    {
        name = "Exploder",
        shape = "star",
        color = {1,0,1},
        hp = 50,
        speed = 90,
        damage = 35
    },
    {
        name = "Vampire",
        shape = "octagon",
        color = {0.6,0,1},
        hp = 80,
        speed = 120,
        damage = 18
    },
    {
        name = "Sniper",
        shape = "crystal",
        color = {0.5,0.8,1},
        hp = 70,
        speed = 65,
        damage = 30
    },
    {
        name = "Juggernaut",
        shape = "square",
        color = {0.3,0.3,0.3},
        hp = 250,
        speed = 45,
        damage = 40
    },
    {
        name = "Charger",
        shape = "triangle",
        color = {1,0.35,0.1},
        hp = 75,
        speed = 150,
        damage = 24,
        behavior = "charger"
    },
    {
        name = "Splitter",
        shape = "diamond",
        color = {0.8,0.4,1},
        hp = 70,
        speed = 95,
        damage = 14,
        behavior = "splitter"
    },
    {
        name = "Kamikaze",
        shape = "star",
        color = {1,0.15,0.05},
        hp = 35,
        speed = 190,
        damage = 45,
        behavior = "kamikaze"
    },
    {
        name = "Teleporter",
        shape = "crystal",
        color = {0.5,0.2,1},
        hp = 65,
        speed = 90,
        damage = 18,
        behavior = "teleporter"
    },
    {
        name = "Invisible",
        shape = "circle",
        color = {0.8,0.8,0.9},
        hp = 45,
        speed = 120,
        damage = 16,
        behavior = "invisible"
    },
    {
        name = "Shield Enemy",
        shape = "hexagon",
        color = {0.2,0.7,1},
        hp = 110,
        speed = 75,
        damage = 20,
        behavior = "shield"
    },
    {
        name = "Flying Drone",
        shape = "octagon",
        color = {0.3,1,0.7},
        hp = 55,
        speed = 170,
        damage = 12,
        behavior = "flanker"
    },
    {
        name = "Bomber",
        shape = "star",
        color = {1,0.45,0},
        hp = 65,
        speed = 125,
        damage = 36,
        behavior = "kamikaze"
    },
    {
        name = "Spider",
        shape = "triangle",
        color = {0.45,0.1,0.7},
        hp = 55,
        speed = 210,
        damage = 13,
        behavior = "flanker"
    },
    {
        name = "Worm",
        shape = "circle",
        color = {0.5,0.25,0.1},
        hp = 180,
        speed = 70,
        damage = 28,
        behavior = "charger"
    },
    {
        name = "Laser Bot",
        shape = "hexagon",
        color = {1,0.1,0.1},
        hp = 95,
        speed = 80,
        damage = 24,
        behavior = "sniper"
    },
    {
        name = "Flame Thrower",
        shape = "square",
        color = {1,0.35,0},
        hp = 110,
        speed = 85,
        damage = 22,
        behavior = "charger"
    },
    {
        name = "Cloaked Enemy",
        shape = "circle",
        color = {0.7,0.7,0.9},
        hp = 60,
        speed = 130,
        damage = 18,
        behavior = "invisible"
    }
}

local ELITE_MODIFIERS = {
    "Burning",
    "Frozen",
    "Radioactive",
    "Toxic",
    "Electric",
    "Shielded",
    "Reflective",
    "Regenerating",
    "Giant",
    "Tiny",
    "Fast",
    "Frenzied",
    "Explosive",
    "Splitter",
    "Invisible",
    "Teleporting",
    "Vampiric"
}

local PERSONALITIES = {
    "Coward",
    "Hunter",
    "Protector",
    "Medic",
    "Commander",
    "Sniper",
    "Tank",
    "Suicider",
    "Engineer",
    "Summoner",
    "Assassin",
    "Berserker",
    "Illusionist",
    "Necromancer",
    "Bomber"
}

--------------------------------------------------
-- CREATE
--------------------------------------------------

function Enemy.new(x, y)

    local self = setmetatable({}, Enemy)

    local wave = 1
    local difficulty = 1
    local eliteWave = false

    local managerOk, manager =
        pcall(require, "wave_manager")
    local eventOk, Events =
        pcall(require, "events")
    local objectiveOk, Objectives =
        pcall(require, "objectives")

    if managerOk then
        wave = manager.getWave()
        difficulty = manager.getDifficulty()
        eliteWave = manager.isEliteWave()
        if manager.isCorruptedWave and manager.isCorruptedWave() then
            eliteWave = true
        end
    end

    if love.math.random() < 0.05
    or wave >= 11 and love.math.random() < 0.12
    or wave >= 31 and love.math.random() < 0.22 then
        eliteWave = true
    end

    if eventOk and Events.is("eliteonly") then
        eliteWave = true
    end

    if objectiveOk
    and Objectives.current
    and Objectives.current.type == "elitehunt" then
        eliteWave = true
    end

    local maxType =
        math.min(
            #TYPES,
            math.floor(wave / 2) + 1
        )

    local enemyType =
        TYPES[
            love.math.random(
                1,
                maxType
            )
        ]

    self.type = enemyType
    self.behavior = enemyType.behavior
    self.evolution =
        wave >= 60 and "Ancient"
        or wave >= 35 and "Elite"
        or wave >= 20 and "Veteran"
        or nil
    self.eliteModifier = nil
    self.personality =
        PERSONALITIES[
            love.math.random(1, #PERSONALITIES)
        ]

    self.x = x
    self.y = y

    local hpScale =
        eliteWave and 2.25 or 1

    local speedScale =
        eliteWave and 1.28 or 1

    self.speed =
        enemyType.speed *
        (1 + (difficulty - 1) * 0.35) *
        speedScale

    if eventOk then
        self.speed =
            self.speed *
            Events.getEnemySpeedMultiplier()
    end

    self.damage =
        math.floor(
            enemyType.damage *
            (1 + (difficulty - 1) * 0.25)
        )

    self.hp =
        math.floor(
            enemyType.hp *
            difficulty *
            hpScale
        )

    if self.evolution == "Veteran" then
        self.hp = math.floor(self.hp * 1.25)
        self.speed = self.speed * 1.08
    elseif self.evolution == "Elite" then
        self.hp = math.floor(self.hp * 1.65)
        self.speed = self.speed * 1.18
        self.damage = math.floor(self.damage * 1.25)
    elseif self.evolution == "Ancient" then
        self.hp = math.floor(self.hp * 2.35)
        self.speed = self.speed * 1.28
        self.damage = math.floor(self.damage * 1.55)
        eliteWave = true
    end

    if eventOk then
        self.hp =
            math.floor(
                self.hp *
                Events.getEnemyHpMultiplier()
            )
    end

    self.maxHp = self.hp

    self.radius = 16

    if eventOk then
        self.radius =
            math.max(
                8,
                math.floor(
                    self.radius *
                    Events.getEnemySizeMultiplier()
                )
            )

        if Events.is("invisible") then
            self.behavior = "invisible"
        end
    end
    self.elite = eliteWave

    if self.elite then
        self.eliteModifier =
            ELITE_MODIFIERS[
                love.math.random(1, #ELITE_MODIFIERS)
            ]

        if self.eliteModifier == "Giant" then
            self.radius = math.floor(self.radius * 1.55)
            self.hp = math.floor(self.hp * 1.8)
            self.maxHp = self.hp
            self.speed = self.speed * 0.82
        elseif self.eliteModifier == "Tiny" then
            self.radius = math.max(7, math.floor(self.radius * 0.62))
            self.hp = math.floor(self.hp * 0.72)
            self.maxHp = self.hp
            self.speed = self.speed * 1.45
        elseif self.eliteModifier == "Fast" then
            self.speed = self.speed * 1.75
        elseif self.eliteModifier == "Frenzied" then
            self.speed = self.speed * 1.55
            self.damage = math.floor(self.damage * 1.35)
        elseif self.eliteModifier == "Splitter" then
            self.behavior = "splitter"
        elseif self.eliteModifier == "Shielded" then
            self.hp = math.floor(self.hp * 1.9)
            self.maxHp = self.hp
        elseif self.eliteModifier == "Explosive" then
            self.damage = math.floor(self.damage * 1.45)
        elseif self.eliteModifier == "Invisible" then
            self.behavior = "invisible"
        elseif self.eliteModifier == "Teleporting" then
            self.behavior = "teleporter"
        elseif self.eliteModifier == "Vampiric" then
            self.damage = math.floor(self.damage * 1.25)
        end
    end

    if managerOk
    and manager.isCorruptedWave
    and manager.isCorruptedWave() then
        self.corruptedWave = true
        self.hp = math.floor(self.hp * 1.35)
        self.maxHp = self.hp
        self.damage = math.floor(self.damage * 1.25)
        self.speed = self.speed * 1.12
    end

    self.dead = false
    self.damageTimer = 0
    self.teleportTimer =
        love.math.random() * 3 + 2
    self.chargeTimer =
        love.math.random() * 2
    self.visibleTimer = 0
    self.shootTimer =
        love.math.random() * 2 + 0.6
    self.reloadRush = false

    return self
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Enemy:update(dt, player)

    if (self.visibleTimer or 0) > 0 then
        self.visibleTimer =
            math.max(0, self.visibleTimer - dt)
    end

    if (self.frozenTimer or 0) > 0 then
        self.frozenTimer =
            self.frozenTimer - dt
        return
    end

    local dx = player.x - self.x
    local dy = player.y - self.y

    local dist =
        math.sqrt(dx*dx + dy*dy)

    if self.behavior == "teleporter" then
        self.teleportTimer =
            self.teleportTimer - dt

        if self.teleportTimer <= 0 then
            self.teleportTimer = love.math.random() * 3 + 2
            self.x = player.x + love.math.random(-260, 260)
            self.y = player.y + love.math.random(-220, 220)
            self.visibleTimer = 0.4
        end
    end

    if self.behavior == "charger" then
        self.chargeTimer =
            self.chargeTimer - dt

        if self.chargeTimer <= 0 then
            self.chargeTimer = 2.5
            self.chargeBoost = 0.45
        end
    end

    if self.chargeBoost
    and self.chargeBoost > 0 then
        self.chargeBoost =
            self.chargeBoost - dt
    end

    local currentSpeed =
        self.speed

    if self.personality == "Coward"
    and self.hp < self.maxHp * 0.45 then
        dx = -dx
        dy = -dy
    elseif self.personality == "Hunter" then
        currentSpeed = currentSpeed * 1.18
    elseif self.personality == "Assassin"
    and dist < 220 then
        currentSpeed = currentSpeed * 1.35
    elseif self.personality == "Berserker"
    and self.hp < self.maxHp * 0.5 then
        currentSpeed = currentSpeed * 1.6
    end

    if self.behavior == "sniper"
    and dist < 260 then
        dx = -dx
        dy = -dy
    end

    if self.behavior == "flanker" then
        local sideX = -dy
        local sideY = dx
        dx = dx + sideX * 0.45
        dy = dy + sideY * 0.45
        dist = math.sqrt(dx * dx + dy * dy)
    end

    if self.personality == "Protector"
    and _G.currentEnemies then
        for _, ally in ipairs(_G.currentEnemies) do
            if ally.behavior == "medic" then
                dx = ally.x - self.x
                dy = ally.y - self.y
                dist = math.sqrt(dx * dx + dy * dy)
                break
            end
        end
    end

    if self.chargeBoost
    and self.chargeBoost > 0 then
        currentSpeed = currentSpeed * 2.4
    end

    if self.hp < self.maxHp * 0.25 then
        currentSpeed = currentSpeed * 1.35
    end

    if self.behavior == "medic"
    and self.hp < self.maxHp then
        self.hp =
            math.min(
                self.maxHp,
                self.hp + dt * 8
            )
    end

    if self.behavior == "medic"
    and _G.currentEnemies then
        for _, ally in ipairs(_G.currentEnemies) do
            if ally ~= self
            and ally.hp
            and ally.maxHp
            and ally.hp < ally.maxHp then
                local ax = ally.x - self.x
                local ay = ally.y - self.y

                if math.sqrt(ax * ax + ay * ay) < 130 then
                    ally.hp =
                        math.min(
                            ally.maxHp,
                            ally.hp + dt * 14
                        )
                end
            end
        end
    end

    if self.eliteModifier == "Regenerating"
    and self.hp < self.maxHp then
        self.hp =
            math.min(
                self.maxHp,
                self.hp + dt * self.maxHp * 0.025
            )
    end

    if dist > 0 then

        dx = dx / dist
        dy = dy / dist

        self.x =
            self.x +
            dx * currentSpeed * dt

        self.y =
            self.y +
            dy * currentSpeed * dt

        self.visibleTimer = 0.18
    end

    self.shootTimer =
        self.shootTimer - dt

    if self.shootTimer <= 0
    and _G.currentEnemyBullets then
        self:shoot(player, _G.currentEnemyBullets)
    end

    self.damageTimer =
        self.damageTimer - dt

    if dist <
        self.radius + 14 then

        if self.damageTimer <= 0 then

            self.damageTimer = 0.5

            if player.takeDamage then
                local damage = self.damage

                if self.eliteModifier == "Burning"
                or self.eliteModifier == "Toxic"
                or self.eliteModifier == "Radioactive"
                or self.eliteModifier == "Electric" then
                    damage = damage * 1.35
                end

                player:takeDamage(damage)

                if self.eliteModifier == "Vampiric" then
                    self.hp =
                        math.min(
                            self.maxHp,
                            self.hp + damage * 0.6
                        )
                end
            else
                player.hp =
                    player.hp -
                    self.damage
            end

            if self.behavior == "kamikaze" then
                self.hp = 0
                self.dead = true
            end
        end
    end

    if self.hp <= 0 then
        if self.eliteModifier == "Explosive" then
            local player =
                _G.currentPlayer

            if player then
                local dx = player.x - self.x
                local dy = player.y - self.y

                if math.sqrt(dx * dx + dy * dy) < 90 then
                    player:takeDamage(self.damage * 1.6)
                end
            end
        end

        self.dead = true
    end
end

function Enemy:shoot(player, bullets)

    local Bullet = require("bullet")
    local dx = player.x - self.x
    local dy = player.y - self.y
    local angle = math.atan2(dy, dx)
    local damage = math.max(4, self.damage * 0.65)
    local speed = 280

    local function fire(a, mode)
        local bullet =
            Bullet.enemyBullet(
                self.x,
                self.y,
                a,
                damage
            )

        bullet.speed = speed
        bullet.vx = math.cos(a) * speed
        bullet.vy = math.sin(a) * speed
        bullet.mode = mode
        bullet.age = 0
        bullet.baseAngle = a

        table.insert(bullets, bullet)
    end

    if self.personality == "Sniper"
    or self.behavior == "sniper" then
        fire(angle)
        self.shootTimer = 2.2
    elseif self.personality == "Bomber"
    or self.personality == "Engineer" then
        fire(angle, "mine")
        self.shootTimer = 2.8
    elseif self.personality == "Commander" then
        for i = 0, 7 do
            fire(i / 8 * math.pi * 2)
        end
        self.shootTimer = 3.2
    elseif self.personality == "Illusionist" then
        for i = -2, 2 do
            fire(angle + i * 0.25, "sine")
        end
        self.shootTimer = 1.8
    elseif self.personality == "Summoner"
    or self.personality == "Necromancer" then
        if _G.currentEnemies then
            table.insert(
                _G.currentEnemies,
                Enemy.new(
                    self.x + love.math.random(-40, 40),
                    self.y + love.math.random(-40, 40)
                )
            )
        end
        self.shootTimer = 5
    else
        for i = -1, 1 do
            fire(angle + i * 0.14)
        end
        self.shootTimer = 1.4
    end
end

--------------------------------------------------
-- DAMAGE
--------------------------------------------------

function Enemy:takeDamage(amount)

    if self.behavior == "shield" then
        amount = amount * 0.5
    end

    if _G.currentEnemies then
        for _, ally in ipairs(_G.currentEnemies) do
            if ally ~= self
            and (ally.behavior == "shield"
                or ally.type and ally.type.name == "Tank")
            then
                local dx = ally.x - self.x
                local dy = ally.y - self.y

                if math.sqrt(dx * dx + dy * dy) < 90 then
                    amount = amount * 0.75
                    break
                end
            end
        end
    end

    if self.eliteModifier == "Shielded" then
        amount = amount * 0.55
    elseif self.eliteModifier == "Frozen" then
        amount = amount * 0.75
    elseif self.eliteModifier == "Reflective" then
        amount = amount * 0.78

        local player =
            _G.currentPlayer

        if player
        and player.takeDamage
        and love.math.random() < 0.18 then
            player:takeDamage(
                math.max(1, amount * 0.18)
            )
        end
    end

    self.hp = self.hp - amount

    if self.hp <= 0 then
        self.hp = 0
        self.dead = true
    end
end

--------------------------------------------------
-- DRAW SHAPES
--------------------------------------------------

local function polygon(x,y,r,sides)

    local points = {}

    for i=1,sides do

        local angle =
            ((i-1)/sides)
            * math.pi * 2

        table.insert(
            points,
            x + math.cos(angle)*r
        )

        table.insert(
            points,
            y + math.sin(angle)*r
        )
    end

    love.graphics.polygon(
        "fill",
        points
    )
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Enemy:draw()

    if _G.horrorMode
    and self.hiddenTimer
    and self.hiddenTimer > 0 then
        if love.math.random() < 0.85 then
            return
        end
    end

    local c = self.type.color
    local pulse =
        1 + math.sin(love.timer.getTime() * 5 + self.x * 0.01) * 0.04

    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.scale(pulse, pulse)
    love.graphics.translate(-self.x, -self.y)

    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.ellipse(
        "fill",
        self.x,
        self.y + self.radius * 0.75,
        self.radius * 1.05,
        self.radius * 0.35
    )

    if self.elite or self.evolution then
        love.graphics.setColor(c[1], c[2], c[3], 0.18)
        love.graphics.circle("fill", self.x, self.y, self.radius * 2.1)
    end

    if _G.horrorMode
    and self.horrorType == "mimic" then
        love.graphics.setColor(0.18, 0.04, 0.06, 0.9)
        love.graphics.rectangle("fill", self.x - self.radius, self.y - self.radius * 1.25, self.radius * 2, self.radius * 2.5, 3, 3)
        love.graphics.setColor(0.9, 0.04, 0.08, 0.45)
        love.graphics.rectangle("line", self.x - self.radius, self.y - self.radius * 1.25, self.radius * 2, self.radius * 2.5, 3, 3)
        love.graphics.pop()
        return
    elseif self.behavior == "invisible"
    and (self.visibleTimer or 0) <= 0 then
        love.graphics.setColor(c[1], c[2], c[3], 0.18)
    elseif (self.frozenTimer or 0) > 0 then
        love.graphics.setColor(0.5, 0.9, 1)
    elseif self.elite then

        love.graphics.setColor(
            math.min(1, c[1] + 0.25),
            math.min(1, c[2] + 0.25),
            math.min(1, c[3] + 0.25)
        )
    else
        love.graphics.setColor(
            c[1],
            c[2],
            c[3]
        )
    end

    if _G.horrorMode
    and self.horrorType == "stalker" then
        love.graphics.setColor(0, 0, 0, 0.45)
        love.graphics.circle("line", self.x, self.y, self.radius + 5)
        love.graphics.setColor(c[1], c[2], c[3])
    end

    local shape =
        self.type.shape

    if shape == "circle" then

        love.graphics.circle(
            "fill",
            self.x,
            self.y,
            self.radius
        )

    elseif shape == "triangle" then

        polygon(
            self.x,
            self.y,
            self.radius,
            3
        )

    elseif shape == "square" then

        polygon(
            self.x,
            self.y,
            self.radius,
            4
        )

    elseif shape == "diamond" then

        love.graphics.polygon(
            "fill",
            self.x,
            self.y-self.radius,
            self.x+self.radius,
            self.y,
            self.x,
            self.y+self.radius,
            self.x-self.radius,
            self.y
        )

    elseif shape == "pentagon" then

        polygon(
            self.x,
            self.y,
            self.radius,
            5
        )

    elseif shape == "hexagon" then

        polygon(
            self.x,
            self.y,
            self.radius,
            6
        )

    elseif shape == "octagon" then

        polygon(
            self.x,
            self.y,
            self.radius,
            8
        )

    elseif shape == "crystal" then

        polygon(
            self.x,
            self.y,
            self.radius,
            8
        )

    elseif shape == "star" then

        love.graphics.circle(
            "fill",
            self.x,
            self.y,
            self.radius
        )

        love.graphics.setColor(
            1,1,1
        )

        love.graphics.line(
            self.x-self.radius,
            self.y,
            self.x+self.radius,
            self.y
        )

        love.graphics.line(
            self.x,
            self.y-self.radius,
            self.x,
            self.y+self.radius
        )
    end

    local player =
        _G.currentPlayer

    local eyeAngle = 0

    if player then
        eyeAngle =
            math.atan2(
                player.y - self.y,
                player.x - self.x
            )
    end

    local eyeX = math.cos(eyeAngle) * self.radius * 0.45
    local eyeY = math.sin(eyeAngle) * self.radius * 0.45

    love.graphics.setColor(1, 0.1, 0.1, 0.35)
    love.graphics.circle("fill", self.x + eyeX, self.y + eyeY, 7)
    love.graphics.setColor(1, 0.95, 0.8)
    love.graphics.circle("fill", self.x + eyeX, self.y + eyeY, 2.5)

    if self.evolution then
        love.graphics.setColor(1, 0.85, 0.15)
        love.graphics.print(
            self.evolution,
            self.x - 24,
            self.y + self.radius + 10
        )
    end

    --------------------------------------------------
    -- HP BAR
    --------------------------------------------------

    local settingsOk, Settings =
        pcall(require, "settings")

    if settingsOk
    and Settings.data
    and Settings.data.enemyHealthBars == false then
        love.graphics.setColor(1,1,1)
        love.graphics.pop()
        return
    end

    local width = 34

    love.graphics.setColor(
        0.2,0.2,0.2
    )

    love.graphics.rectangle(
        "fill",
        self.x-width/2,
        self.y-28,
        width,
        4
    )

    love.graphics.setColor(
        0,1,0
    )

    love.graphics.rectangle(
        "fill",
        self.x-width/2,
        self.y-28,
        width *
        (self.hp/self.maxHp),
        4
    )

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.pop()
end

--------------------------------------------------
-- HELPERS
--------------------------------------------------

function Enemy:isDead()
    return self.dead
end

return Enemy
