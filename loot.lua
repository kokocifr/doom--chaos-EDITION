local Loot = {}

Loot.items = {}

--------------------------------------------------
-- TYPES
--------------------------------------------------

Loot.Types = {
    xp = {
        color = {0, 1, 1},
        size = 6
    },

    coin = {
        color = {1, 1, 0},
        size = 5
    },

    health = {
        color = {0, 1, 0},
        size = 8
    },

    chaoscore = {
        color = {1, 0, 1},
        size = 10
    },

    powercube = {
        color = {1, 0.5, 0},
        size = 12
    }
}

--------------------------------------------------
-- SPAWN
--------------------------------------------------

function Loot.spawn(x, y)

    local roll = love.math.random(100)

    local lootType = "xp"

    if roll <= 1 then
        lootType = "powercube"

    elseif roll <= 5 then
        lootType = "chaoscore"

    elseif roll <= 15 then
        lootType = "health"

    elseif roll <= 34 then
        lootType = "coin"
    end

    table.insert(
        Loot.items,
        {
            x = x,
            y = y,
            type = lootType,
            bob = love.math.random() * 6.28
        }
    )
end

--------------------------------------------------
-- COLLECT
--------------------------------------------------

function Loot.collect(item, player, weapon)

    local ok, Audio =
        pcall(require, "audio")

    if ok then
        Audio.play("pickup", 0.55)
    end

    if item.type == "xp" then

        if player.addXP then
            player:addXP(15)
        end

    elseif item.type == "coin" then

        if player.addMoney then
            player:addMoney(4)
        end

    elseif item.type == "health" then

        if player.heal then
            player:heal(25)
        else
            player.hp = math.min(
                player.maxHp or 100,
                player.hp + 25
            )
        end

    elseif item.type == "chaoscore" then

        weapon.damage =
            weapon.damage + 5

        weapon.fireRate =
            math.max(
                0.05,
                weapon.fireRate - 0.01
            )

    elseif item.type == "powercube" then

        weapon.level =
            weapon.level + 1

        weapon.damage =
            weapon.damage + 15

        weapon.fireRate =
            math.max(
                0.05,
                weapon.fireRate - 0.02
            )

        if weapon.projectiles then
            weapon.projectiles =
                weapon.projectiles + 1
        end
    end
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Loot.update(dt, player, weapon)

    for i = #Loot.items, 1, -1 do

        local item = Loot.items[i]

        item.bob = item.bob + dt * 3

        local dx =
            player.x - item.x

        local dy =
            player.y - item.y

        local dist =
            math.sqrt(dx * dx + dy * dy)

        --------------------------------------------------
        -- MAGNET
        --------------------------------------------------

        local pickupRange = player.pickupRange or 120

        if dist < pickupRange then

            item.x =
                item.x +
                dx * dt * 4

            item.y =
                item.y +
                dy * dt * 4
        end

        --------------------------------------------------
        -- PICKUP
        --------------------------------------------------

        if dist < math.max(20, pickupRange * 0.18) then

            Loot.collect(
                item,
                player,
                weapon
            )

            table.remove(
                Loot.items,
                i
            )
        end
    end
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Loot.draw()

    for _, item in ipairs(
        Loot.items
    ) do

        local data =
            Loot.Types[item.type]

        local offset =
            math.sin(item.bob) * 3

        love.graphics.setColor(
            data.color[1],
            data.color[2],
            data.color[3]
        )

        love.graphics.circle(
            "fill",
            item.x,
            item.y + offset,
            data.size
        )
    end

    love.graphics.setColor(
        1,
        1,
        1
    )
end

--------------------------------------------------
-- CLEAR
--------------------------------------------------

function Loot.clear()

    Loot.items = {}
end

return Loot
