local Bullet = require("bullet")

local Boss = {}
Boss.__index = Boss

Boss.Types = {
    {name = "Giant Tank", hp = 3200, speed = 36, size = 58, reward = 900},
    {name = "Giant Spider", hp = 2800, speed = 70, size = 46, reward = 1100},
    {name = "Floating Eye", hp = 2400, speed = 82, size = 44, reward = 1200},
    {name = "AI Core", hp = 3600, speed = 48, size = 52, reward = 1500},
    {name = "Corrupted Reactor", hp = 4200, speed = 42, size = 60, reward = 1800},
    {name = "Space Dragon", hp = 5000, speed = 88, size = 62, reward = 2400},
    {name = "Orbital Cannon", hp = 5600, speed = 34, size = 66, reward = 2800},
    {name = "Worm", hp = 6200, speed = 95, size = 54, reward = 3200},
    {name = "Titan Mech", hp = 7200, speed = 52, size = 70, reward = 4000},
    {name = "Giant Cube", hp = 8500, speed = 44, size = 74, reward = 5200}
}

local function waveInfo()
    local ok, WaveManager = pcall(require, "wave_manager")

    if ok then
        return WaveManager.getWave(), WaveManager.getDifficulty()
    end

    return 1, 1
end

local function difficultyName()
    local ok, Settings =
        pcall(require, "settings")

    if ok
    and Settings.data
    and Settings.data.difficulty then
        return Settings.data.difficulty
    end

    return "Normal"
end

local function addBullet(list, x, y, angle, damage, speed, radius, mode)
    local bullet = Bullet.enemyBullet(x, y, angle, damage)
    bullet.speed = speed or bullet.speed
    bullet.vx = math.cos(angle) * bullet.speed
    bullet.vy = math.sin(angle) * bullet.speed
    bullet.radius = radius or bullet.radius
    bullet.mode = mode
    bullet.age = 0
    bullet.baseAngle = angle
    table.insert(list, bullet)
end

local function burst(list, x, y, count, offset, damage, speed, mode)
    for i = 1, count do
        addBullet(
            list,
            x,
            y,
            offset + (i - 1) / count * math.pi * 2,
            damage,
            speed,
            nil,
            mode
        )
    end
end

function Boss.new(id, major)
    local data = Boss.Types[((id - 1) % #Boss.Types) + 1]
    local wave, difficulty = waveInfo()
    local self = setmetatable({}, Boss)
    local waveScale =
        1 + wave * 0.95 +
        math.max(0, wave - 10) * 0.42 +
        math.max(0, wave - 30) * 0.34 +
        math.max(0, wave - 50) * 0.3
    local nightmare = difficultyName() == "Nightmare"
    local majorScale = major and 7.25 or 3.85

    self.name = (major and "Major " or "Mini ") .. data.name
    self.x = 640
    self.y = 120
    self.major = major or false
    self.phase = 1
    self.attackTimer = 0
    self.arenaTimer = 18
    self.summonTimer = 5
    self.patternIndex = 1
    self.patternSpin = 0
    self.blackHoleTimer = 0
    self.specialTimer = 8
    self.special = nil
    self.specialTime = 0
    self.absorbedBullets = 0
    self.fakeDeathTriggered = false
    self.fakeDeathTimer = 0
    self.planet = nil
    self.pillars = {}
    self.tears = {}
    self.memory = {
        farTime = 0,
        closeTime = 0,
        lastPlayerX = nil,
        lateral = 0
    }
    self.hackTimer = 6
    self.warningTimer = 0
    self.warningAttack = nil
    self.pendingPatterns = nil
    self.attackNameTimer = 0
    self.attackName = nil
    self.maxHp = math.floor(data.hp * waveScale * majorScale * (nightmare and 3.9 or 2.55))
    self.hp = self.maxHp
    self.speed = data.speed * (1 + difficulty * 0.3) * (nightmare and 2.05 or 1.62)
    self.size = data.size + (major and 22 or 8)
    self.reward = math.floor(data.reward * (major and 0.75 or 0.45) * (1 + wave * 0.04))

    local storyOk, Story =
        pcall(require, "story")

    if storyOk
    and Story.applyBossConsequences then
        Story.applyBossConsequences(self)
    end

    return self
end

function Boss:startSpecial(name)
    self.special = name
    self.specialTime = 0

    local UI = require("ui")
    UI.addNotification(name)

    if name == "Bullet Vacuum" then
        self.absorbedBullets = 0
    elseif name == "Planet Crash" then
        self.planet = {x = love.math.random(240, 1040), y = -160, radius = 95, landed = false}
        self.pillars = {
            {x = 260, y = 520, radius = 42},
            {x = 640, y = 510, radius = 42},
            {x = 1020, y = 520, radius = 42}
        }
    elseif name == "Arena Lock" then
        local Hazards = require("hazards")
        Hazards.current = "Moving Walls"
        Hazards.objects = {
            {x = 250, y = 360, radius = 36, angle = 0, vx = 0, vy = 0, pulse = 0},
            {x = 1030, y = 360, radius = 36, angle = 0, vx = 0, vy = 0, pulse = 0}
        }
    elseif name == "Burning Arena" then
        local Events = require("events")
        Events.current = {id = "burning", name = "Burning Arena", duration = 10, applied = true}
        Events.timer = 10
    elseif name == "Phase Transition" then
        self.x = 640
        self.y = -200
        local Hazards = require("hazards")
        Hazards.current = "Spike Traps"
        Hazards.objects = {}

        for i = 1, 10 do
            table.insert(
                Hazards.objects,
                {
                    x = love.math.random(100,1180),
                    y = love.math.random(100,620),
                    radius = love.math.random(20,38),
                    angle = 0,
                    vx = 0,
                    vy = 0,
                    pulse = 0
                }
            )
        end
    elseif name == "Dimensional Tears" then
        self.tears = {
            {x = 180, y = 160, timer = 0},
            {x = 1100, y = 180, timer = 0},
            {x = 260, y = 600, timer = 0},
            {x = 1020, y = 580, timer = 0}
        }
    end
end

function Boss:updateMemory(dt, player)
    local dx = player.x - self.x
    local dy = player.y - self.y
    local dist = math.sqrt(dx * dx + dy * dy)

    if dist > 360 then
        self.memory.farTime = self.memory.farTime + dt
    else
        self.memory.farTime = math.max(0, self.memory.farTime - dt)
    end

    if dist < 130 then
        self.memory.closeTime = self.memory.closeTime + dt
    else
        self.memory.closeTime = math.max(0, self.memory.closeTime - dt)
    end

    if self.memory.lastPlayerX then
        local delta = player.x - self.memory.lastPlayerX

        if math.abs(delta) > 0.2 then
            self.memory.lateral =
                self.memory.lateral * 0.98 +
                (delta > 0 and 1 or -1) * 0.02
        end
    end

    self.memory.lastPlayerX = player.x
end

function Boss:updateSpecial(dt, player, enemyBullets)
    if self.fakeDeathTimer > 0 then
        self.fakeDeathTimer = self.fakeDeathTimer - dt

        if self.fakeDeathTimer <= 0 then
            local UI = require("ui")
            UI.addNotification("FAKE DEATH")
            UI.shake(16, 0.45)

            self.hp = math.floor(self.maxHp * 0.72)
            self.phase = 5
            self.attackTimer = 0

            burst(enemyBullets, self.x, self.y, 72, 0, 52, 560)
            burst(enemyBullets, self.x, self.y, 48, math.pi / 72, 45, 360, "sine")
        end

        return
    end

    self.specialTimer = self.specialTimer - dt

    if not self.special
    and self.specialTimer <= 0 then
        local specials = {
            "Bullet Vacuum",
            "Planet Crash",
            "Arena Lock",
            "Burning Arena",
            "Phase Transition",
            "Dimensional Tears"
        }

        if self.memory.farTime > 5 then
            self:startSpecial("Arena Lock")
        elseif self.memory.closeTime > 4 then
            self:startSpecial("Burning Arena")
        else
            self:startSpecial(
                specials[
                    love.math.random(1, #specials)
                ]
            )
        end
    end

    if not self.special then
        return
    end

    self.specialTime = self.specialTime + dt

    if self.special == "Bullet Vacuum" then
        local bullets = _G.currentPlayerBullets

        if bullets then
            for i = #bullets, 1, -1 do
                local bullet = bullets[i]
                local dx = self.x - bullet.x
                local dy = self.y - bullet.y
                local dist = math.sqrt(dx * dx + dy * dy)

                if dist < 520 then
                    bullet.x = bullet.x + dx * dt * 4
                    bullet.y = bullet.y + dy * dt * 4
                end

                if dist < self.size + 24 then
                    self.absorbedBullets = self.absorbedBullets + 1
                    table.remove(bullets, i)
                end
            end
        end

        if self.specialTime >= 2 then
            local count = math.min(130, self.absorbedBullets * 3 + 28)
            burst(enemyBullets, self.x, self.y, count, self.patternSpin, 34 + self.phase * 9, 540)
            self.special = nil
            self.specialTimer = 5
        end
    elseif self.special == "Planet Crash" then
        if self.planet and not self.planet.landed then
            self.planet.y = self.planet.y + dt * 95

            if self.planet.y >= 430 then
                self.planet.landed = true

                local safe = false

                for _, pillar in ipairs(self.pillars) do
                    local dx = player.x - pillar.x
                    local dy = player.y - pillar.y

                    if math.sqrt(dx * dx + dy * dy) < pillar.radius + 28 then
                        safe = true
                    end
                end

                if not safe then
                    player:takeDamage(95)
                end

                local UI = require("ui")
                UI.shake(20, 0.55)
            end
        end

        if self.specialTime >= 7 then
            self.special = nil
            self.planet = nil
            self.pillars = {}
            self.specialTimer = 6
        end
    elseif self.special == "Phase Transition" then
        if self.specialTime >= 5 then
            self.y = 120
            self.special = nil
            self.specialTimer = 5
        end
    elseif self.special == "Dimensional Tears" then
        for _, tear in ipairs(self.tears) do
            tear.timer = tear.timer - dt

            if tear.timer <= 0 then
                tear.timer = math.max(0.22, 0.48 - self.phase * 0.04)
                local angle = math.atan2(player.y - tear.y, player.x - tear.x)
                addBullet(enemyBullets, tear.x, tear.y, angle, 30 + self.phase * 8, 470, nil, "sine")
            end
        end

        if self.specialTime >= 8 then
            self.special = nil
            self.tears = {}
            self.specialTimer = 5
        end
    else
        if self.specialTime >= 8 then
            self.special = nil
            self.specialTimer = 5
        end
    end
end

function Boss:updatePhase()
    local percent = self.hp / self.maxHp
    local newPhase = 1

    if percent <= 0.05 then
        newPhase = 5
    elseif percent <= 0.16 then
        newPhase = 4
    elseif percent <= 0.40 then
        newPhase = 3
    elseif percent <= 0.70 then
        newPhase = 2
    end

    if newPhase ~= self.phase then
        self.phase = newPhase
        self.attackTimer = 0

        local UI = require("ui")
        UI.addNotification(self.name .. " Phase " .. self.phase)
        UI.shake(6 + self.phase * 2, 0.25)
    end
end

function Boss:move(dt, player)
    local dx = player.x - self.x
    local dy = player.y - self.y
    local dist = math.sqrt(dx * dx + dy * dy)

    if dist <= 0 then
        return
    end

    local desired = self.phase >= 5 and 58
        or self.phase >= 4 and 92
        or self.phase >= 3 and 128
        or 190
    local direction = dist > desired and 1.22 or -0.04

    local strafe =
        math.sin(love.timer.getTime() * (2.7 + self.phase * 0.68)) *
        self.speed * (0.58 + self.phase * 0.045)

    self.x = self.x + (dx / dist * self.speed * direction - dy / dist * strafe) * dt
    self.y = self.y + (dy / dist * self.speed * direction + dx / dist * strafe) * dt
    self.x = math.max(80, math.min(1200, self.x))
    self.y = math.max(70, math.min(650, self.y))
end

function Boss:spawnPattern(enemyBullets, player, pattern)
    local dx = player.x - self.x
    local dy = player.y - self.y
    local aim = math.atan2(dy, dx)
    local damage = 40 + self.phase * 22 + (self.major and 18 or 0)
    local speed = 450 + self.phase * 128 + (self.major and 95 or 0)
    local spin = self.patternSpin

    if pattern == "spiral" then
        for i = 0, 8 do
            addBullet(enemyBullets, self.x, self.y, spin + i * 0.34, damage, speed)
        end
    elseif pattern == "double_spiral" then
        for i = 0, 10 do
            addBullet(enemyBullets, self.x, self.y, spin + i * 0.42, damage, speed)
            addBullet(enemyBullets, self.x, self.y, -spin + i * 0.42, damage, speed)
        end
    elseif pattern == "flower" then
        burst(enemyBullets, self.x, self.y, 22, spin, damage, speed * 0.85, "sine")
    elseif pattern == "cross" then
        for i = 0, 3 do
            addBullet(enemyBullets, self.x, self.y, spin + i * math.pi / 2, damage + 5, speed + 100)
        end
    elseif pattern == "shotgun" then
        for i = -6, 6 do
            addBullet(enemyBullets, self.x, self.y, aim + i * 0.10, damage, speed + love.math.random(-40, 90))
        end
    elseif pattern == "circle" then
        burst(enemyBullets, self.x, self.y, 28 + self.phase * 5, spin, damage, speed)
    elseif pattern == "wave" then
        for i = -8, 8 do
            addBullet(enemyBullets, self.x, self.y, aim + i * 0.085, damage, speed, nil, "sine")
        end
    elseif pattern == "snake" then
        for i = 0, 12 do
            addBullet(enemyBullets, self.x, self.y, aim + math.sin(i) * 0.35, damage, speed, nil, "snake")
        end
    elseif pattern == "boomerang" then
        burst(enemyBullets, self.x, self.y, 16, spin, damage, speed + 130, "boomerang")
    elseif pattern == "accelerating" then
        burst(enemyBullets, self.x, self.y, 20, spin, damage, 120, "accelerating")
    elseif pattern == "decelerating" then
        burst(enemyBullets, self.x, self.y, 20, spin, damage, 560, "decelerating")
    elseif pattern == "homing" then
        for i = -5, 5 do
            addBullet(enemyBullets, self.x, self.y, aim + i * 0.16, damage, speed, nil, "homing")
        end
    elseif pattern == "mines" then
        for i = 1, 9 + self.phase * 3 do
            addBullet(enemyBullets, self.x, self.y, love.math.random() * math.pi * 2, damage + 8, love.math.random(80, 190), 11, "mine")
        end
    elseif pattern == "rain" then
        for i = 1, 18 + self.phase * 5 do
            addBullet(enemyBullets, love.math.random(40, 1240), -30, math.pi / 2, damage, speed + 120)
        end
    elseif pattern == "orbit" then
        burst(enemyBullets, self.x, self.y, 12 + self.phase * 4, spin, damage, 190, "orbit")
    elseif pattern == "starburst" then
        for ring = 1, 3 do
            burst(enemyBullets, self.x, self.y, 10 + ring * 6, spin + ring * 0.22, damage + ring * 3, speed + ring * 55, ring == 2 and "sine" or nil)
        end
    elseif pattern == "rail" then
        for i = -2, 2 do
            addBullet(enemyBullets, self.x, self.y, aim + i * 0.025, damage * 1.8, speed + 360, 9)
        end
    elseif pattern == "wall" then
        for i = 1, 14 do
            addBullet(enemyBullets, 80 + i * 80, -30, math.pi / 2, damage, speed + 100, nil, i % 2 == 0 and "sine" or nil)
        end
    elseif pattern == "vortex" then
        for i = 0, 31 do
            addBullet(enemyBullets, self.x, self.y, spin + i * 0.31, damage, 160 + i * 8, nil, "orbit")
        end
    else
        burst(enemyBullets, self.x, self.y, 18, spin, damage, speed)
    end
end

local attackNames = {
    spiral = "SPIRAL BURST",
    double_spiral = "TWIN HELIX",
    flower = "BLOOM HELL",
    cross = "CROSS CUT",
    shotgun = "SHARD BLAST",
    circle = "RING DETONATION",
    wave = "SINE WAVE",
    snake = "SERPENT STREAM",
    boomerang = "RETURN FIRE",
    accelerating = "ACCELERANT",
    decelerating = "DRAG FIELD",
    homing = "SEEKER SWARM",
    mines = "MINE SPAM",
    rain = "BULLET RAIN",
    orbit = "ORBITAL PRISON",
    starburst = "STARFALL BLOOM",
    rail = "RAIL SHOT",
    wall = "CURTAIN WALL",
    vortex = "VORTEX CAGE"
}

function Boss:queueWarning(patterns)
    self.pendingPatterns = patterns
    self.warningAttack = patterns[1]
    self.warningTimer = math.max(0.2, 0.48 - self.phase * 0.04)
    self.attackName = attackNames[patterns[1]] or "BOSS ATTACK"
    self.attackNameTimer = 1.2

    local UI = require("ui")
    UI.showNotification(self.attackName, {1, 0.08, 0.12})
end

function Boss:releasePending(enemyBullets, player)
    if not self.pendingPatterns then
        return
    end

    for _, pattern in ipairs(self.pendingPatterns) do
        self:spawnPattern(enemyBullets, player, pattern)
    end

    self.pendingPatterns = nil
    self.warningAttack = nil
end

function Boss:arenaAttack(player, enemyBullets)
    if self.phase < 2 then
        return
    end

    local roll = love.math.random(1, 6)

    if roll == 1 then
        local Events = require("events")
        Events.current = {id = "meteor", name = "Boss Meteor Rain", duration = 12, applied = true}
        Events.timer = 12
    elseif roll == 2 then
        local Events = require("events")
        Events.current = {id = "blackout", name = "Boss Darkness", duration = 10, applied = true}
        Events.timer = 10
    elseif roll == 3 then
        local Hazards = require("hazards")
        Hazards.current = "Rotating Lasers"
        Hazards.objects = {
            {x = 640, y = 360, radius = 30, angle = 0, vx = 0, vy = 0, pulse = 0},
            {x = 320, y = 360, radius = 30, angle = 1.57, vx = 0, vy = 0, pulse = 0},
            {x = 960, y = 360, radius = 30, angle = 3.14, vx = 0, vy = 0, pulse = 0}
        }
    elseif roll == 4 then
        self.blackHoleTimer = 7
    elseif roll == 5 then
        self:spawnPattern(enemyBullets, player, "rain")
    else
        self:spawnPattern(enemyBullets, player, "mines")
    end
end

function Boss:summonEnemies()
    if self.phase < 2 or not _G.currentEnemies then
        return
    end

    local Enemy = require("enemy")
    local amount = self.phase * 3 + (self.major and 6 or 2)

    for i = 1, amount do
        local angle = love.math.random() * math.pi * 2
        table.insert(
            _G.currentEnemies,
            Enemy.new(
                self.x + math.cos(angle) * 90,
                self.y + math.sin(angle) * 90
            )
        )
    end
end

function Boss:update(dt, player, enemyBullets)
    self:updatePhase()
    _G.musicState =
        self.phase >= 4 and "Last Stand"
        or self.phase >= 3 and "Enraged"
        or self.phase >= 2 and "Phase 2"
        or "Boss"

    self:updateMemory(dt, player)
    self:updateSpecial(dt, player, enemyBullets)
    self.attackNameTimer =
        math.max(0, (self.attackNameTimer or 0) - dt)

    if self.warningTimer > 0 then
        self.warningTimer = self.warningTimer - dt

        if self.warningTimer <= 0 then
            self:releasePending(enemyBullets, player)
        end

        return
    end

    if self.special == "Phase Transition"
    or self.fakeDeathTimer > 0 then
        return
    end

    self:move(dt, player)

    self.patternSpin = self.patternSpin + dt * (1.4 + self.phase * 0.5)
    self.attackTimer = self.attackTimer + dt
    self.arenaTimer = self.arenaTimer - dt
    self.summonTimer = self.summonTimer - dt
    self.hackTimer = self.hackTimer - dt

    if self.hackTimer <= 0
    and self.phase >= 2 then
        self.hackTimer = love.math.random(8, 15)
        _G.fakeHudTimer = 5

        local UI = require("ui")
        UI.addNotification(self.name .. " hacked your HUD")
    end

    if self.blackHoleTimer > 0 then
        self.blackHoleTimer = self.blackHoleTimer - dt

        local dx = self.x - player.x
        local dy = self.y - player.y
        local dist = math.sqrt(dx * dx + dy * dy)

        if dist > 0 and dist < 520 then
            player.x = player.x + dx / dist * dt * 190
            player.y = player.y + dy / dist * dt * 190
        end
    end

    if self.arenaTimer <= 0 then
        self.arenaTimer = math.max(2.6, 8.5 - self.phase * 1.25)
        self:arenaAttack(player, enemyBullets)
    end

    if self.summonTimer <= 0 then
        self.summonTimer = math.max(1.15, 4.2 - self.phase * 0.48)
        self:summonEnemies()
    end

    local patterns = {
        "shotgun",
        "spiral",
        "cross",
        "circle",
        "wave",
        "double_spiral",
        "flower",
        "homing",
        "boomerang",
        "accelerating",
        "decelerating",
        "snake",
        "orbit",
        "mines",
        "rain",
        "starburst",
        "rail",
        "wall",
        "vortex"
    }

    if difficultyName() == "Nightmare" then
        patterns[#patterns + 1] = "homing"
        patterns[#patterns + 1] = "rail"
        patterns[#patterns + 1] = "starburst"
    end

    local delay =
        math.max(
            difficultyName() == "Nightmare" and 0.055 or 0.09,
            0.52 - self.phase * 0.115 -
            (self.major and 0.11 or 0) -
            (difficultyName() == "Nightmare" and 0.08 or 0)
        )

    if self.attackTimer >= delay then
        self.attackTimer = 0

        local chains =
            self.phase >= 5 and 10
            or self.phase >= 4 and 8
            or self.phase >= 3 and 5
            or self.phase >= 2 and 4
            or 1

        if self.memory.farTime > 5 then
            chains = chains + 1
            self:move(dt * 4, player)
        end

        local queued = {}

        for i = 1, chains do
            local pattern = patterns[((self.patternIndex + i - 2) % #patterns) + 1]

            if self.memory.closeTime > 4 then
                pattern = "mines"
            elseif math.abs(self.memory.lateral) > 0.35 then
                pattern = self.memory.lateral > 0
                    and "spiral"
                    or "double_spiral"
            end

            queued[#queued + 1] = pattern
        end

        self:queueWarning(queued)
        self.patternIndex = self.patternIndex + 1
    end
end

function Boss:takeHit(bullet)
    self:takeDamage(bullet.damage)
end

function Boss:takeDamage(amount)
    local reduction =
        self.phase >= 5 and 0.48
        or self.phase >= 4 and 0.6
        or self.phase >= 3 and 0.76
        or 1

    self.hp = math.max(0, self.hp - amount * reduction)

    if self.hp <= 0
    and not self.fakeDeathTriggered
    and self.major then
        self.fakeDeathTriggered = true
        self.fakeDeathTimer = 2
        self.hp = 1

        local Loot = require("loot")

        for i = 1, 8 do
            Loot.spawn(
                self.x + love.math.random(-80,80),
                self.y + love.math.random(-80,80)
            )
        end
    end
end

function Boss:isDead()
    return self.hp <= 0
end

function Boss:draw()
    local colors = {
        {0.8,0,1},
        {1,0.3,0.8},
        {1,0.1,0.2},
        {1,0.9,0}
    }

    local c = colors[self.phase] or colors[1]

    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.circle("fill", self.x, self.y, self.size)

    if self.special == "Planet Crash"
    and self.planet then
        love.graphics.setColor(0.65,0.35,0.15)
        love.graphics.circle("fill", self.planet.x, self.planet.y, self.planet.radius)

        for _, pillar in ipairs(self.pillars) do
            love.graphics.setColor(0.35,0.35,0.45)
            love.graphics.rectangle("fill", pillar.x - 28, pillar.y - 60, 56, 120)
        end
    elseif self.special == "Arena Lock" then
        love.graphics.setColor(0.6,0.1,0.1,0.65)
        love.graphics.rectangle("line", 300, 120, 680, 480)
    elseif self.special == "Dimensional Tears" then
        for _, tear in ipairs(self.tears) do
            love.graphics.setColor(0.4,0,1,0.75)
            love.graphics.circle("line", tear.x, tear.y, 28)
            love.graphics.circle("line", tear.x, tear.y, 18)
        end
    elseif self.special == "Bullet Vacuum" then
        love.graphics.setColor(0.2,0.7,1,0.25)
        love.graphics.circle("fill", self.x, self.y, 160)
    end

    if self.blackHoleTimer > 0 then
        love.graphics.setColor(0.1, 0, 0.2, 0.45)
        love.graphics.circle("fill", self.x, self.y, 180)
        love.graphics.setColor(0.8, 0, 1, 0.55)
        love.graphics.circle("line", self.x, self.y, 190)
    end

    if self.warningTimer
    and self.warningTimer > 0 then
        local pulse =
            0.45 + math.sin(love.timer.getTime() * 18) * 0.25

        love.graphics.setColor(1, 0, 0.08, pulse)
        love.graphics.setLineWidth(3)
        love.graphics.circle("line", self.x, self.y, self.size + 28)
        love.graphics.line(self.x - 70, self.y, self.x + 70, self.y)
        love.graphics.line(self.x, self.y - 70, self.x, self.y + 70)
        love.graphics.setLineWidth(1)
    end

    if self.attackNameTimer
    and self.attackNameTimer > 0
    and self.attackName then
        love.graphics.setColor(1, 0.08, 0.12, self.attackNameTimer)
        love.graphics.printf(self.attackName, 0, 92, 1280, "center")
    end

    local width = 620
    local x = 330

    love.graphics.setColor(0.12,0.12,0.12)
    love.graphics.rectangle("fill", x, 20, width, 25)
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.rectangle("fill", x, 20, width * (self.hp / self.maxHp), 25)
    love.graphics.setColor(1,1,1)
    love.graphics.printf(self.name .. "  Phase " .. self.phase, 0, 50, 1280, "center")
end

return Boss
