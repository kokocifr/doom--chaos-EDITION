local Player = {}
Player.__index = Player

function Player.new(x, y)

    local self = setmetatable({}, Player)

    ----------------------------------
    -- Position
    ----------------------------------

    self.x = x
    self.y = y

    ----------------------------------
    -- Stats
    ----------------------------------

    self.hp = 100
    self.maxHp = 100

    self.speed = 250

    ----------------------------------
    -- Dash
    ----------------------------------

    self.dashSpeed = 700
    self.dashDuration = 0.15
    self.dashCooldown = 1.0

    self.dashTimer = 0
    self.dashCooldownTimer = 0

    ----------------------------------
    -- Progression
    ----------------------------------

    self.level = 1
    self.xp = 0
    self.xpNeeded = 100

    self.money = 0

    ----------------------------------
    -- Statistics
    ----------------------------------

    self.kills = 0
    self.damageDealt = 0
    self.damageTaken = 0
    self.wavesSurvived = 0
    self.hitFlash = 0
    self.lifesteal = 0
    self.drones = 0
    self.droneTimer = 0
    self.shield = false
    self.shieldTimer = 0
    self.shieldCooldown = nil
    self.energy = 0
    self.maxEnergy = 100
    self.slowTime = 0
    self.trail = {}
    self.stepTimer = 0
    self.recoil = 0
    self.footstepTimer = 0

    return self
end

--------------------------------------------------
-- XP
--------------------------------------------------

function Player:addXP(amount)
    local metaOk, Meta = pcall(require, "meta")
    if metaOk then
        amount = amount * (1 + Meta.getUpgradeLevel("xpGain") * 0.03)
    end

    self.xp = self.xp + amount

    while self.xp >= self.xpNeeded do

        self.xp = self.xp - self.xpNeeded

        self.level = self.level + 1

        self.xpNeeded =
            math.floor(self.xpNeeded * 1.20)

        -- Small level rewards
        self.maxHp = self.maxHp + 5
        self.hp = self.maxHp
        self.speed = self.speed + 2

        local ok, Particles =
            pcall(require, "particles")

        if ok then
            Particles.levelUp(self.x, self.y)
        end

        local uiOk, UI =
            pcall(require, "ui")

        if uiOk then
            UI.addNotification("Level up! Level " .. self.level)
        end
    end
end

--------------------------------------------------
-- MONEY
--------------------------------------------------

function Player:addMoney(amount)
    local metaOk, Meta = pcall(require, "meta")
    if metaOk then
        amount = amount * (1 + Meta.getUpgradeLevel("coinGain") * 0.03)
    end
    self.money = self.money + amount
end

--------------------------------------------------
-- DAMAGE
--------------------------------------------------

function Player:takeDamage(amount)

    if self.shield then
        self.shield = false
        self.shieldTimer = self.shieldCooldown or 30
        return
    end

    self.hp = self.hp - amount
    self.damageTaken =
        (self.damageTaken or 0) + amount
    local ok, Settings = pcall(require, "settings")
    self.hitFlash =
        (ok and Settings.data and Settings.data.reduceFlashing)
        and 0.06
        or 0.18

    if self.hp < 0 then
        self.hp = 0
    end

    if self.hp <= 0
    and (self.reviveChance or 0) > 0
    and not self.reviveUsed
    and love.math.random() < self.reviveChance then
        self.reviveUsed = true
        self.hp = math.max(1, math.floor(self.maxHp * 0.35))
        local uiOk, UI = pcall(require, "ui")
        if uiOk then
            UI.addNotification("Revive triggered")
        end
    end
end

function Player:heal(amount)

    local ok, Events =
        pcall(require, "events")

    if ok and Events.is("nohealing") then
        return
    end

    self.hp = math.min(
        self.maxHp,
        self.hp + amount
    )
end

function Player:addEnergy(amount)

    self.energy =
        math.min(
            self.maxEnergy,
            (self.energy or 0) + amount
        )
end

function Player:spendEnergy(amount)

    if (self.energy or 0) < amount then
        return false
    end

    self.energy = self.energy - amount
    return true
end

--------------------------------------------------
-- DASH
--------------------------------------------------

function Player:dash()

    if self.dashCooldownTimer <= 0 then

        self.dashTimer =
            self.dashDuration

        self.dashCooldownTimer =
            self.dashCooldown

        local ok, Audio =
            pcall(require, "audio")

        if ok then
            Audio.play("dash", 0.65)
        end
    end
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Player:update(dt)

    local moveSpeed =
        self.speed

    local moving = false

    local ok, Events =
        pcall(require, "events")

    if ok and Events.is("lowgravity") then
        moveSpeed = moveSpeed * 1.35
    elseif ok and Events.is("highgravity") then
        moveSpeed = moveSpeed * 0.72
    elseif ok and Events.is("reverse") then
        moveSpeed = -moveSpeed
    end

    if self.dashTimer > 0 then

        moveSpeed =
            self.dashSpeed

        self.dashTimer =
            self.dashTimer - dt

        table.insert(
            self.trail,
            1,
            {x = self.x, y = self.y, timer = 0.22}
        )
    end

    if self.dashCooldownTimer > 0 then

        self.dashCooldownTimer =
            self.dashCooldownTimer - dt
    end

    if self.slowTime > 0 then
        self.slowTime =
            math.max(0, self.slowTime - dt)
    end

    if self.hitFlash > 0 then
        self.hitFlash =
            math.max(0, self.hitFlash - dt)
    end

    if self.shieldCooldown then
        self.shieldTimer =
            (self.shieldTimer or self.shieldCooldown) - dt

        if self.shieldTimer <= 0 then
            self.shield = true
            self.shieldTimer = self.shieldCooldown
        end
    end

    if love.keyboard.isDown("w") then
        self.y = self.y - moveSpeed * dt
        moving = true
    end

    if love.keyboard.isDown("s") then
        self.y = self.y + moveSpeed * dt
        moving = true
    end

    if love.keyboard.isDown("a") then
        self.x = self.x - moveSpeed * dt
        moving = true
    end

    if love.keyboard.isDown("d") then
        self.x = self.x + moveSpeed * dt
        moving = true
    end

    self.footstepTimer =
        math.max(0, (self.footstepTimer or 0) - dt)

    if moving
    and self.dashTimer <= 0
    and self.footstepTimer <= 0 then
        self.footstepTimer = 0.22

        local ok, Audio =
            pcall(require, "audio")

        if ok then
            Audio.play("footstep", 0.18, 0.95 + love.math.random() * 0.1)
        end
    end

    for i = #self.trail, 1, -1 do
        local ghost = self.trail[i]
        ghost.timer = ghost.timer - dt

        if ghost.timer <= 0 then
            table.remove(self.trail, i)
        end
    end

    self.recoil = math.max(0, (self.recoil or 0) - dt * 18)

    ----------------------------------
    -- Keep inside screen
    ----------------------------------

    local Virtual =
        require("virtual")

    local w = Virtual.width
    local h = Virtual.height

    self.x = math.max(14,
        math.min(w - 14, self.x))

    self.y = math.max(14,
        math.min(h - 14, self.y))
end

--------------------------------------------------
-- INPUT
--------------------------------------------------

function Player:keypressed(key)

    if key == "lshift" then
        self:dash()
    elseif key == "z" then
        if self:spendEnergy(35) then
            self:heal(35)
        end
    elseif key == "x" then
        if self:spendEnergy(45) then
            self.shield = true
        end
    elseif key == "c" then
        if self:spendEnergy(60) then
            self.slowTime = 4
        end
    end
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Player:draw()

    for _, ghost in ipairs(self.trail) do
        love.graphics.setColor(0, 1, 1, ghost.timer)
        love.graphics.circle("fill", ghost.x, ghost.y, 17)
    end

    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.ellipse("fill", self.x, self.y + 16, 18, 6)

    love.graphics.setColor(0, 1, 0, 0.18)
    love.graphics.circle("fill", self.x, self.y, 28)

    if self.hitFlash > 0 then
        love.graphics.setColor(1, 1, 1)
    elseif self.dashTimer > 0 then
        love.graphics.setColor(0, 1, 1)
    else
        love.graphics.setColor(0.1, 0.9, 0.45)
    end

    love.graphics.circle(
        "fill",
        self.x,
        self.y,
        15
    )

    love.graphics.setColor(0.02, 0.08, 0.09)
    love.graphics.circle("fill", self.x, self.y - 12, 9)
    love.graphics.setColor(0, 0.95, 1)
    love.graphics.rectangle("fill", self.x - 6, self.y - 14, 12, 4)

    love.graphics.setColor(0.08, 0.15, 0.18)
    love.graphics.rectangle("fill", self.x - 19, self.y - 3, 7, 15)
    love.graphics.rectangle("fill", self.x + 12, self.y - 3, 7, 15)

    if self.shield then
        love.graphics.setColor(0.2, 0.8, 1, 0.35)
        love.graphics.circle("line", self.x, self.y, 24)
    end

    if (self.drones or 0) > 0 then
        for i = 1, self.drones do
            local angle =
                love.timer.getTime() * 2 +
                i * math.pi * 2 / self.drones

            love.graphics.setColor(0.2, 0.8, 1)
            love.graphics.circle(
                "fill",
                self.x + math.cos(angle) * 38,
                self.y + math.sin(angle) * 38,
                5
            )
        end
    end

    local Virtual =
        require("virtual")

    local mx, my =
        Virtual.getMousePosition()

    local angle =
        math.atan2(
            my - self.y,
            mx - self.x
        )

    local recoil =
        self.recoil or 0

    love.graphics.setColor(0.75, 0.85, 0.9)
    love.graphics.setLineWidth(4)

    love.graphics.line(
        self.x,
        self.y,
        self.x + math.cos(angle) * (28 - recoil),
        self.y + math.sin(angle) * (28 - recoil)
    )

    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 1)
end

return Player
