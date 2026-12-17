local Particles = {}

Particles.list = {}

--------------------------------------------------
-- CREATE
--------------------------------------------------

function Particles.spawn(x, y, color, amount)

    amount = amount or 10
    local ok, Settings = pcall(require, "settings")
    if ok and Settings.data then
        amount = math.max(0, math.floor(amount * (Settings.data.particleDensity or 1)))
    end

    for i = 1, amount do

        table.insert(
            Particles.list,
            {
                x = x,
                y = y,

                dx = love.math.random(-200,200),
                dy = love.math.random(-200,200),

                size = love.math.random(2,6),

                life = 1,

                r = color[1],
                g = color[2],
                b = color[3]
            }
        )
    end
end

--------------------------------------------------
-- HIT EFFECT
--------------------------------------------------

function Particles.hit(x, y)

    Particles.spawn(
        x,
        y,
        {1,1,0},
        8
    )
end

--------------------------------------------------
-- ENEMY DEATH
--------------------------------------------------

function Particles.enemyDeath(x, y)

    Particles.spawn(
        x,
        y,
        {1,0,0},
        20
    )
end

--------------------------------------------------
-- BURN EFFECT
--------------------------------------------------

function Particles.burn(x, y)

    Particles.spawn(
        x,
        y,
        {1,0.4,0},
        5
    )
end

--------------------------------------------------
-- POISON EFFECT
--------------------------------------------------

function Particles.poison(x, y)

    Particles.spawn(
        x,
        y,
        {0,1,0},
        5
    )
end

--------------------------------------------------
-- LEVEL UP
--------------------------------------------------

function Particles.levelUp(x, y)

    Particles.spawn(
        x,
        y,
        {0,1,1},
        40
    )
end

--------------------------------------------------
-- BOSS DEATH
--------------------------------------------------

function Particles.bossDeath(x, y)

    Particles.spawn(
        x,
        y,
        {1,0,1},
        100
    )
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Particles.update(dt)

    for i = #Particles.list,1,-1 do

        local p =
            Particles.list[i]

        p.x =
            p.x +
            p.dx * dt

        p.y =
            p.y +
            p.dy * dt

        p.life =
            p.life - dt

        p.size =
            math.max(
                0,
                p.size - dt * 4
            )

        if p.life <= 0 then

            table.remove(
                Particles.list,
                i
            )
        end
    end
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Particles.draw()

    for _, p in ipairs(
        Particles.list
    ) do

        love.graphics.setColor(
            p.r,
            p.g,
            p.b,
            p.life
        )

        love.graphics.circle(
            "fill",
            p.x,
            p.y,
            p.size
        )
    end

    love.graphics.setColor(
        1,
        1,
        1,
        1
    )
end

return Particles
