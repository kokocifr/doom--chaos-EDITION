local Bullet = {}
Bullet.__index = Bullet

--------------------------------------------------
-- CREATE
--------------------------------------------------

function Bullet.new(x, y, angle, damage)

    local self = setmetatable({}, Bullet)

    self.x = x
    self.y = y

    self.angle = angle

    self.speed = 700

    self.vx = math.cos(angle) * self.speed
    self.vy = math.sin(angle) * self.speed

    self.damage = damage or 10

    self.radius = 4

    self.dead = false

    return self
end

function Bullet.enemyBullet(x, y, angle, damage)

    local self =
        Bullet.new(x, y, angle, damage)

    self.speed = 360
    self.vx = math.cos(angle) * self.speed
    self.vy = math.sin(angle) * self.speed
    self.radius = 7
    self.enemy = true

    return self
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Bullet:update(dt)

    self.age =
        (self.age or 0) + dt

    if self.mode == "accelerating" then
        self.speed = self.speed + 260 * dt
        self.vx = math.cos(self.angle) * self.speed
        self.vy = math.sin(self.angle) * self.speed
    elseif self.mode == "decelerating" then
        self.speed = math.max(80, self.speed - 360 * dt)
        self.vx = math.cos(self.angle) * self.speed
        self.vy = math.sin(self.angle) * self.speed
    elseif self.mode == "sine" then
        local side =
            math.sin(self.age * 8) * 90

        self.vx =
            math.cos(self.angle) * self.speed +
            math.cos(self.angle + math.pi / 2) * side

        self.vy =
            math.sin(self.angle) * self.speed +
            math.sin(self.angle + math.pi / 2) * side
    elseif self.mode == "snake" then
        self.angle =
            (self.baseAngle or self.angle) +
            math.sin(self.age * 7) * 0.9

        self.vx = math.cos(self.angle) * self.speed
        self.vy = math.sin(self.angle) * self.speed
    elseif self.mode == "boomerang" then
        if self.age > 0.65 then
            self.vx = self.vx - math.cos(self.angle) * self.speed * dt * 2.3
            self.vy = self.vy - math.sin(self.angle) * self.speed * dt * 2.3
        end
    elseif self.mode == "homing" then
        local player = _G.currentPlayer

        if player then
            local target =
                math.atan2(
                    player.y - self.y,
                    player.x - self.x
                )

            local turn = 1.8 * dt
            local diff =
                math.atan2(
                    math.sin(target - self.angle),
                    math.cos(target - self.angle)
                )

            self.angle =
                self.angle +
                math.max(-turn, math.min(turn, diff))

            self.vx = math.cos(self.angle) * self.speed
            self.vy = math.sin(self.angle) * self.speed
        end
    elseif self.mode == "orbit" then
        self.angle = self.angle + dt * 2.2
        self.vx = math.cos(self.angle) * self.speed
        self.vy = math.sin(self.angle) * self.speed
    elseif self.mode == "mine" then
        if self.age > 1.0 then
            self.vx = self.vx * 0.96
            self.vy = self.vy * 0.96
        end
    elseif self.mode == "living" then
        if self.age > 1.8 then
            self.dead = true

            if _G.currentEnemies then
                local Enemy = require("enemy")
                table.insert(
                    _G.currentEnemies,
                    Enemy.new(self.x, self.y)
                )
            end
        end
    end

    if self.magnetic then
        local list =
            self.enemy and _G.currentEnemyBullets
            or _G.currentPlayerBullets

        if list then
            local pullX = 0
            local pullY = 0

            for _, other in ipairs(list) do
                if other ~= self
                and not other.dead then
                    local dx = other.x - self.x
                    local dy = other.y - self.y
                    local dist = math.sqrt(dx * dx + dy * dy)

                    if dist > 1
                    and dist < 95 then
                        pullX = pullX + dx / dist
                        pullY = pullY + dy / dist
                    end
                end
            end

            self.vx = self.vx + pullX * dt * 120
            self.vy = self.vy + pullY * dt * 120
        end
    end

    self.x = self.x + self.vx * dt
    self.y = self.y + self.vy * dt

    local w = 1280
    local h = 720

    if self.x < -50
    or self.x > w + 50
    or self.y < -50
    or self.y > h + 50 then

        self.dead = true
    end
end

--------------------------------------------------
-- COLLISION
--------------------------------------------------

function Bullet:checkCollision(enemy)

    local dx = self.x - enemy.x
    local dy = self.y - enemy.y

    local dist = math.sqrt(
        dx * dx +
        dy * dy
    )

    local enemyRadius =
        enemy.radius or
        enemy.size or
        16

    if dist <
        self.radius +
        enemyRadius then

        if self.freezeChance
        and self.freezeChance > 0
        and love.math.random() < self.freezeChance then
            enemy.frozenTimer = 1.5
        end

        if enemy.takeDamage then
            enemy:takeDamage(self.damage)
        else
            enemy.hp =
                enemy.hp -
                self.damage
        end

        self.dead = true

        return true
    end

    return false
end

function Bullet:checkPlayerCollision(player)

    local dx = self.x - player.x
    local dy = self.y - player.y

    local dist =
        math.sqrt(dx * dx + dy * dy)

    if dist < self.radius + 14 then

        if player.takeDamage then
            player:takeDamage(self.damage)
        else
            player.hp =
                player.hp -
                self.damage
        end

        if (self.pierce or 0) > 0 then
            self.pierce = self.pierce - 1
        elseif (self.ricochet or 0) > 0 then
            self.ricochet = self.ricochet - 1
            self.vx = -self.vx
            self.vy = -self.vy
        else
            self.dead = true
        end

        return true
    elseif self.enemy
    and dist < self.radius + 32
    and player.addEnergy
    and not self.grazed then
        self.grazed = true
        player:addEnergy(2)
    end

    return false
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Bullet:draw()

    local r = self.radius
    local glow = true
    local ok, Settings =
        pcall(require, "settings")

    if ok
    and Settings.data
    and Settings.data.bulletGlow == false then
        glow = false
    end

    if self.rainbow then
        local t = love.timer.getTime() * 5 + self.x * 0.01
        local cr = 0.5 + math.sin(t) * 0.5
        local cg = 0.5 + math.sin(t + 2.1) * 0.5
        local cb = 0.5 + math.sin(t + 4.2) * 0.5
        if glow then
            love.graphics.setColor(cr, cg, cb, 0.24)
            love.graphics.circle("fill", self.x, self.y, r * 3.5)
        end
        love.graphics.setColor(cr, cg, cb)
    elseif self.enemy then
        if glow then
            love.graphics.setColor(1, 0.1, 0.7, 0.18)
            love.graphics.circle("fill", self.x, self.y, r * 3.2)
        end
        love.graphics.setColor(1, 0.25, 0.9)
    elseif self.corrupted then
        if glow then
            love.graphics.setColor(0.7, 0, 1, 0.22)
            love.graphics.circle("fill", self.x, self.y, r * 4)
        end
        love.graphics.setColor(1, 0.2, 1)
    else
        if glow then
            love.graphics.setColor(0, 0.8, 1, 0.18)
            love.graphics.circle("fill", self.x, self.y, r * 3)
        end
        love.graphics.setColor(1, 1, 0)
    end

    love.graphics.circle(
        "fill",
        self.x,
        self.y,
        r
    )

    love.graphics.setColor(1, 1, 1, 0.8)
    love.graphics.circle("fill", self.x, self.y, math.max(1, r * 0.35))

    love.graphics.setColor(
        1,
        1,
        1
    )
end

--------------------------------------------------
-- BULLET MANAGER
--------------------------------------------------

function Bullet.updateAll(bullets, dt)

    for i = #bullets, 1, -1 do

        local bullet = bullets[i]

        bullet:update(dt)

        if bullet.dead then

            table.remove(
                bullets,
                i
            )
        end
    end
end

function Bullet.drawAll(bullets)

    for _, bullet in ipairs(
        bullets
    ) do

        bullet:draw()
    end
end

function Bullet.checkAllCollisions(
    bullets,
    enemies
)

    for i = #bullets, 1, -1 do

        local bullet = bullets[i]

        for j = #enemies, 1, -1 do

            local enemy = enemies[j]

            if bullet:checkCollision(
                enemy
            ) then

                break
            end
        end
    end
end

--------------------------------------------------
-- CLEAR
--------------------------------------------------

function Bullet.clear(bullets)

    for i = #bullets,1,-1 do

        table.remove(
            bullets,
            i
        )
    end
end

return Bullet
