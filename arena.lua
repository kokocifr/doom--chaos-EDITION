local Arena = {}

Arena.stars = {}
Arena.farStars = {}
Arena.dust = {}
Arena.planets = {}
Arena.nebulas = {}
Arena.asteroids = {}
Arena.shootingStars = {}
Arena.energyLines = {}

--------------------------------------------------
-- LOAD
--------------------------------------------------

function Arena.load()

    Arena.stars = {}
    Arena.farStars = {}
    Arena.dust = {}
    Arena.planets = {}
    Arena.nebulas = {}
    Arena.asteroids = {}
    Arena.shootingStars = {}
    Arena.energyLines = {}

    --------------------------------------------------
    -- FAR STARS
    --------------------------------------------------

    for i = 1, 400 do

        table.insert(Arena.farStars,{
            x = love.math.random(0,1280),
            y = love.math.random(0,720),
            size = love.math.random() * 1.4 + 0.3,
            speed = love.math.random(2,8),
            alpha = love.math.random()*0.5 + 0.2,
            pulse = love.math.random()*6.28
        })

    end

    --------------------------------------------------
    -- MAIN STARS
    --------------------------------------------------

    for i = 1,180 do

        table.insert(Arena.stars,{
            x = love.math.random(0,1280),
            y = love.math.random(0,720),
            size = love.math.random(2,4),
            speed = love.math.random(15,40),
            pulse = love.math.random()*6.28
        })

    end

    --------------------------------------------------
    -- SPACE DUST
    --------------------------------------------------

    for i = 1,250 do

        table.insert(Arena.dust,{
            x = love.math.random(0,1280),
            y = love.math.random(0,720),
            size = love.math.random()*2,
            speed = love.math.random(8,18)
        })

    end

    --------------------------------------------------
    -- PLANETS
    --------------------------------------------------

    Arena.planets = {

        {
            x = 210,
            y = 150,
            radius = 80,
            color = {0.25,0.55,1},
            ring = true
        },

        {
            x = 1060,
            y = 520,
            radius = 110,
            color = {0.85,0.25,1},
            ring = false
        }

    }

    --------------------------------------------------
    -- NEBULAS
    --------------------------------------------------

    Arena.nebulas = {

        {
            x = 350,
            y = 340,
            radius = 280,
            color = {0.3,0.15,0.8}
        },

        {
            x = 930,
            y = 240,
            radius = 320,
            color = {0.15,0.6,0.9}
        },

        {
            x = 650,
            y = 650,
            radius = 250,
            color = {0.8,0.2,0.5}
        }

    }

    --------------------------------------------------
    -- ASTEROIDS
    --------------------------------------------------

    for i = 1,18 do

        table.insert(Arena.asteroids,{
            x = love.math.random(0,1280),
            y = love.math.random(0,720),
            radius = love.math.random(10,28),
            speed = love.math.random(5,14),
            rotation = love.math.random()*6.28
        })

    end

    --------------------------------------------------
    -- ENERGY LINES
    --------------------------------------------------

    for i = 1,18 do

        table.insert(Arena.energyLines,{
            y = i * 40,
            offset = love.math.random()*100
        })

    end

end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Arena.update(dt)

    local w = 1280
    local h = 720

    --------------------------------------------------
    -- FAR STARS
    --------------------------------------------------

    for _,star in ipairs(Arena.farStars) do

        star.y = star.y + star.speed * dt
        star.pulse = star.pulse + dt

        if star.y > h then
            star.y = -5
            star.x = love.math.random(0,w)
        end

    end

    --------------------------------------------------
    -- MAIN STARS
    --------------------------------------------------

    for _,star in ipairs(Arena.stars) do

        star.y = star.y + star.speed * dt
        star.pulse = star.pulse + dt * 2

        if star.y > h then
            star.y = -5
            star.x = love.math.random(0,w)
        end

    end

    --------------------------------------------------
    -- DUST
    --------------------------------------------------

    for _,d in ipairs(Arena.dust) do

        d.y = d.y + d.speed * dt

        if d.y > h then
            d.y = -2
            d.x = love.math.random(0,w)
        end

    end

    --------------------------------------------------
    -- ASTEROIDS
    --------------------------------------------------

    for _,a in ipairs(Arena.asteroids) do

        a.y = a.y + a.speed * dt
        a.rotation = a.rotation + dt

        if a.y > h + 30 then
            a.y = -30
            a.x = love.math.random(0,w)
        end

    end

    --------------------------------------------------
    -- RANDOM SHOOTING STAR
    --------------------------------------------------

    if love.math.random() < dt * 0.25 then

        table.insert(Arena.shootingStars,{
            x = love.math.random(0,w),
            y = -20,
            vx = -600,
            vy = 500,
            life = 1
        })

    end

    for i = #Arena.shootingStars,1,-1 do

        local s = Arena.shootingStars[i]

        s.x = s.x + s.vx * dt
        s.y = s.y + s.vy * dt
        s.life = s.life - dt

        if s.life <= 0 then
            table.remove(Arena.shootingStars,i)
        end

    end

end
--------------------------------------------------
-- DRAW
--------------------------------------------------

function Arena.draw()

    local w = 1280
    local h = 720
    local t = love.timer.getTime()

    --------------------------------------------------
    -- DEEP SPACE
    --------------------------------------------------

    love.graphics.setColor(0.01,0.01,0.035)
    love.graphics.rectangle("fill",0,0,w,h)

    --------------------------------------------------
    -- EDGE GLOW
    --------------------------------------------------

    for i = 1,12 do

        local a = 0.015 * (13 - i)

        love.graphics.setColor(0,0.7,1,a)
        love.graphics.rectangle("line",i,i,w-i*2,h-i*2)

    end

    --------------------------------------------------
    -- NEBULAS
    --------------------------------------------------

    for _,n in ipairs(Arena.nebulas) do

        for i = 5,1,-1 do

            local r = n.radius * (i/5)

            love.graphics.setColor(
                n.color[1],
                n.color[2],
                n.color[3],
                0.03 * i
            )

            love.graphics.circle(
                "fill",
                n.x + math.sin(t*0.1+i)*8,
                n.y + math.cos(t*0.15+i)*8,
                r
            )

        end

    end

    --------------------------------------------------
    -- FAR STARS
    --------------------------------------------------

    for _,star in ipairs(Arena.farStars) do

        local alpha =
            star.alpha +
            math.sin(star.pulse)*0.15

        love.graphics.setColor(1,1,1,alpha)

        love.graphics.circle(
            "fill",
            star.x,
            star.y,
            star.size
        )

    end

    --------------------------------------------------
    -- PLANETS
    --------------------------------------------------

    for _,p in ipairs(Arena.planets) do

        -- glow
        for i=6,1,-1 do

            love.graphics.setColor(
                p.color[1],
                p.color[2],
                p.color[3],
                0.02*i
            )

            love.graphics.circle(
                "fill",
                p.x,
                p.y,
                p.radius+i*8
            )

        end

        -- planet

        love.graphics.setColor(
            p.color[1],
            p.color[2],
            p.color[3]
        )

        love.graphics.circle(
            "fill",
            p.x,
            p.y,
            p.radius
        )

        -- craters

        love.graphics.setColor(0,0,0,0.15)

        for i=1,8 do

            love.graphics.circle(
                "fill",
                p.x+math.cos(i*0.8)*p.radius*0.45,
                p.y+math.sin(i*1.4)*p.radius*0.45,
                love.math.random(5,11)
            )

        end

        -- highlight

        love.graphics.setColor(1,1,1,0.08)

        love.graphics.circle(
            "fill",
            p.x-p.radius*0.25,
            p.y-p.radius*0.25,
            p.radius*0.7
        )

        -- ring

        if p.ring then

            love.graphics.setColor(1,1,1,0.25)

            love.graphics.push()

            love.graphics.translate(p.x,p.y)
            love.graphics.rotate(-0.35)

            love.graphics.ellipse(
                "line",
                0,
                0,
                p.radius+22,
                p.radius*0.45
            )

            love.graphics.pop()

        end

    end

    --------------------------------------------------
    -- ASTEROIDS
    --------------------------------------------------

    for _,a in ipairs(Arena.asteroids) do

        love.graphics.push()

        love.graphics.translate(a.x,a.y)
        love.graphics.rotate(a.rotation)

        love.graphics.setColor(0.45,0.45,0.5)

        love.graphics.polygon(
            "fill",
            -a.radius,-a.radius/2,
            -a.radius/3,-a.radius,
            a.radius/2,-a.radius/2,
            a.radius,a.radius/3,
            0,a.radius,
            -a.radius,a.radius/3
        )

        love.graphics.pop()

    end

    --------------------------------------------------
    -- MAIN STARS
    --------------------------------------------------

    for _,star in ipairs(Arena.stars) do

        local glow =
            0.5 +
            math.sin(star.pulse)*0.5

        love.graphics.setColor(
            1,
            1,
            1,
            glow
        )

        love.graphics.circle(
            "fill",
            star.x,
            star.y,
            star.size
        )

    end

    --------------------------------------------------
    -- SHOOTING STARS
    --------------------------------------------------

    for _,s in ipairs(Arena.shootingStars) do

        love.graphics.setColor(1,1,1,s.life)

        love.graphics.setLineWidth(2)

        love.graphics.line(
            s.x,
            s.y,
            s.x+40,
            s.y-30
        )

    end

    --------------------------------------------------
    -- SPACE DUST
    --------------------------------------------------

    love.graphics.setColor(1,1,1,0.08)

    for _,d in ipairs(Arena.dust) do

        love.graphics.circle(
            "fill",
            d.x,
            d.y,
            d.size
        )

    end

    --------------------------------------------------
    -- FUTURISTIC GRID
    --------------------------------------------------

    love.graphics.setLineWidth(1)

    for x=0,w,64 do

        love.graphics.setColor(
            0,
            0.9,
            1,
            0.05
        )

        love.graphics.line(
            x,
            0,
            x,
            h
        )

    end

    for y=0,h,64 do

        love.graphics.setColor(
            0,
            0.9,
            1,
            0.05
        )

        love.graphics.line(
            0,
            y,
            w,
            y
        )

    end

    --------------------------------------------------
    -- GLOWING GRID NODES
    --------------------------------------------------

    for x=0,w,64 do

        for y=0,h,64 do

            local pulse =
                0.04 +
                math.sin(
                    t*2 +
                    x*0.01 +
                    y*0.01
                )*0.02

            love.graphics.setColor(
                0,
                1,
                1,
                pulse
            )

            love.graphics.circle(
                "fill",
                x,
                y,
                2
            )

        end

    end

    --------------------------------------------------
    -- ENERGY LINES
    --------------------------------------------------

    love.graphics.setLineWidth(2)

    for _,l in ipairs(Arena.energyLines) do

        love.graphics.setColor(
            0,
            0.8,
            1,
            0.06
        )

        love.graphics.line(
            0,
            l.y + math.sin(t+l.offset)*5,
            w,
            l.y + math.sin(t+l.offset)*5
        )

    end

    love.graphics.setColor(1,1,1)

end

return Arena
