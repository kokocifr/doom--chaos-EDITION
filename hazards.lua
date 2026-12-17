local Hazards = {}

Hazards.current = nil
Hazards.timer = 0
Hazards.objects = {}

Hazards.pool = {
    "Rotating Lasers",
    "Spike Traps",
    "Fire Walls",
    "Moving Walls",
    "Crushers",
    "Falling Rocks",
    "Minefields",
    "Electric Floor",
    "Rotating Sawblades",
    "Turrets",
    "Black Hole",
    "Ice Patches",
    "Lava Pools",
    "Poison Pools",
    "Random Explosions"
}

local function damageIfClose(player, x, y, radius, amount)

    local dx = player.x - x
    local dy = player.y - y

    if math.sqrt(dx * dx + dy * dy) < radius then
        player:takeDamage(amount)
        return true
    end

    return false
end

function Hazards.roll(wave)

    Hazards.current = nil
    Hazards.timer = 0
    Hazards.objects = {}

    if wave < 3
    or love.math.random() > 0.35 then
        return
    end

    Hazards.current =
        Hazards.pool[
            love.math.random(1, #Hazards.pool)
        ]

    Hazards.timer = 999

    for i = 1, math.min(8, 2 + math.floor(wave / 4)) do
        table.insert(
            Hazards.objects,
            {
                x = love.math.random(80, 1200),
                y = love.math.random(80, 640),
                radius = love.math.random(18, 42),
                angle = love.math.random() * math.pi * 2,
                vx = love.math.random(-90, 90),
                vy = love.math.random(-70, 70),
                pulse = love.math.random() * 6.28
            }
        )
    end

    local UI = require("ui")
    UI.addNotification("Hazard: " .. Hazards.current)
end

function Hazards.update(dt, player)

    if not Hazards.current then
        return
    end

    for _, obj in ipairs(Hazards.objects) do
        obj.angle = obj.angle + dt
        obj.pulse = obj.pulse + dt * 4

        if Hazards.current == "Moving Walls"
        or Hazards.current == "Crushers"
        or Hazards.current == "Rotating Sawblades" then
            obj.x = obj.x + obj.vx * dt
            obj.y = obj.y + obj.vy * dt

            if obj.x < 40 or obj.x > 1240 then
                obj.vx = -obj.vx
            end

            if obj.y < 40 or obj.y > 680 then
                obj.vy = -obj.vy
            end
        end

        if Hazards.current == "Black Hole" then
            local dx = obj.x - player.x
            local dy = obj.y - player.y
            local dist = math.sqrt(dx * dx + dy * dy)

            if dist < 220 and dist > 0 then
                player.x = player.x + dx / dist * dt * 90
                player.y = player.y + dy / dist * dt * 90
            end
        end

        if Hazards.current == "Electric Floor"
        or Hazards.current == "Lava Pools"
        or Hazards.current == "Poison Pools"
        or Hazards.current == "Spike Traps"
        or Hazards.current == "Minefields"
        or Hazards.current == "Rotating Sawblades"
        or Hazards.current == "Black Hole" then
            damageIfClose(player, obj.x, obj.y, obj.radius + 18, 4)
        end
    end

    if Hazards.current == "Random Explosions"
    and love.math.random() < dt * 1.4 then
        table.insert(
            Hazards.objects,
            {
                x = love.math.random(80, 1200),
                y = love.math.random(80, 640),
                radius = 48,
                angle = 0,
                vx = 0,
                vy = 0,
                pulse = 0,
                life = 0.6
            }
        )
    end

    for i = #Hazards.objects, 1, -1 do
        local obj = Hazards.objects[i]

        if obj.life then
            obj.life = obj.life - dt
            damageIfClose(player, obj.x, obj.y, obj.radius, 12)

            if obj.life <= 0 then
                table.remove(Hazards.objects, i)
            end
        end
    end
end

function Hazards.draw()

    if not Hazards.current then
        return
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Hazard: " .. Hazards.current, 20, 252)

    for _, obj in ipairs(Hazards.objects) do
        if Hazards.current == "Rotating Lasers" then
            love.graphics.setColor(1, 0, 0, 0.35)
            love.graphics.push()
            love.graphics.translate(obj.x, obj.y)
            love.graphics.rotate(obj.angle)
            love.graphics.rectangle("fill", -180, -4, 360, 8)
            love.graphics.pop()
        elseif Hazards.current == "Fire Walls" then
            love.graphics.setColor(1, 0.25, 0, 0.45)
            love.graphics.rectangle("fill", obj.x - 8, 0, 16, 720)
        elseif Hazards.current == "Moving Walls"
        or Hazards.current == "Crushers" then
            love.graphics.setColor(0.45, 0.45, 0.5)
            love.graphics.rectangle("fill", obj.x - 32, obj.y - 32, 64, 64)
        elseif Hazards.current == "Turrets" then
            love.graphics.setColor(1, 0.4, 0.1)
            love.graphics.rectangle("fill", obj.x - 14, obj.y - 14, 28, 28)
        elseif Hazards.current == "Ice Patches" then
            love.graphics.setColor(0.5, 0.9, 1, 0.3)
            love.graphics.circle("fill", obj.x, obj.y, obj.radius + 18)
        elseif Hazards.current == "Black Hole" then
            love.graphics.setColor(0.05, 0, 0.1)
            love.graphics.circle("fill", obj.x, obj.y, obj.radius + 28)
            love.graphics.setColor(0.7, 0, 1, 0.5)
            love.graphics.circle("line", obj.x, obj.y, obj.radius + 36)
        else
            love.graphics.setColor(1, 0.1, 0.1, 0.35)
            love.graphics.circle("fill", obj.x, obj.y, obj.radius)
        end
    end
end

return Hazards
