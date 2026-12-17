local Bullet = require("bullet")

local Boss = {}
Boss.__index = Boss

--------------------------------------------------
-- BOSS TYPES
--------------------------------------------------

Boss.Types = {

    {
        name = "The Giant",
        hp = 1000,
        speed = 40,
        size = 40,
        reward = 500
    },

    {
        name = "The Hive",
        hp = 1500,
        speed = 55,
        size = 35,
        reward = 800
    },

    {
        name = "War Machine",
        hp = 2200,
        speed = 60,
        size = 45,
        reward = 1200
    },

    {
        name = "Chaos Core",
        hp = 3500,
        speed = 70,
        size = 50,
        reward = 2000
    },

    {
        name = "Final Eye",
        hp = 5000,
        speed = 80,
        size = 60,
        reward = 5000
    }
}

--------------------------------------------------
-- CREATE
--------------------------------------------------

function Boss.new(id, major)

    local data =
        Boss.Types[
            math.max(
                1,
                math.min(
                    id,
                    #Boss.Types
                )
            )
        ]

    local self =
        setmetatable({}, Boss)

    self.name = data.name

    self.x = 640
    self.y = 120

    self.maxHp = data.hp
    self.hp = data.hp

    self.speed = data.speed
    self.size = data.size

    self.reward = data.reward

    self.major = major or false

    if self.major then
        self.name = "Major " .. self.name
        self.maxHp = math.floor(self.maxHp * 1.4)
        self.hp = self.maxHp
        self.speed = self.speed * 1.15
        self.size = self.size + 10
        self.reward = math.floor(self.reward * 1.6)
    else
        self.name = "Mini " .. self.name
        self.maxHp = math.floor(self.maxHp * 0.55)
        self.hp = self.maxHp
        self.size = math.max(28, self.size - 8)
        self.reward = math.floor(self.reward * 0.5)
    end

    self.phase = 1

    self.attackTimer = 0
    self.spawnTimer = 0

    return self
end

--------------------------------------------------
-- PHASES
--------------------------------------------------

function Boss:updatePhase()

    local percent =
        self.hp /
        self.maxHp

    if percent <= 0.33 then
        self.phase = 3
    elseif percent <= 0.66 then
        self.phase = 2
    else
        self.phase = 1
    end
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Boss:update(
    dt,
    player,
    enemyBullets
)

    self:updatePhase()

    local dx =
        player.x - self.x

    local dy =
        player.y - self.y

    local dist =
        math.sqrt(
            dx*dx +
            dy*dy
        )

    if dist > 0 then

        self.x =
            self.x +
            (dx/dist)
            * self.speed
            * dt

        self.y =
            self.y +
            (dy/dist)
            * self.speed
            * dt
    end

    self.attackTimer =
        self.attackTimer + dt

    local fireRate =
        1.5

    if self.phase == 2 then
        fireRate = 1.0
    elseif self.phase == 3 then
        fireRate = 0.6
    end

    if self.attackTimer >= fireRate then

        self.attackTimer = 0

        local angle =
            math.atan2(
                dy,
                dx
            )

        for i = -2, 2 do

            table.insert(
                enemyBullets,
                Bullet.enemyBullet(
                    self.x,
                    self.y,
                    angle + i * 0.2,
                    15 + self.phase * 5
                )
            )
        end
    end
end

--------------------------------------------------
-- DAMAGE
--------------------------------------------------

function Boss:takeHit(bullet)

    self.hp =
        self.hp -
        bullet.damage

    if self.hp < 0 then
        self.hp = 0
    end
end

function Boss:takeDamage(amount)

    self.hp =
        self.hp -
        amount

    if self.hp < 0 then
        self.hp = 0
    end
end

--------------------------------------------------
-- DEAD?
--------------------------------------------------

function Boss:isDead()
    return self.hp <= 0
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Boss:draw()

    love.graphics.setColor(
        0.8,
        0,
        1
    )

    love.graphics.circle(
        "fill",
        self.x,
        self.y,
        self.size
    )

    ----------------------------------
    -- BOSS HP BAR
    ----------------------------------

    local width = 500

    love.graphics.setColor(
        0.2,
        0.2,
        0.2
    )

    love.graphics.rectangle(
        "fill",
        390,
        20,
        width,
        25
    )

    love.graphics.setColor(
        1,
        0,
        1
    )

    love.graphics.rectangle(
        "fill",
        390,
        20,
        width *
        (self.hp/self.maxHp),
        25
    )

    love.graphics.setColor(
        1,
        1,
        1
    )

    love.graphics.printf(
        self.name ..
        " (Phase " ..
        self.phase ..
        ")",
        0,
        50,
        1280,
        "center"
    )
end

return Boss
