local Perks = {}

Perks.pool = {
    {
        name = "+20% Fire Rate",
        apply = function(player, weapon)
            weapon.fireRate =
                math.max(0.03, weapon.fireRate * 0.8)
        end
    },
    {
        name = "Ricochet Bullets",
        apply = function(player, weapon)
            weapon.ricochet =
                (weapon.ricochet or 0) + 1
        end
    },
    {
        name = "Explosive Kills",
        apply = function(player, weapon)
            weapon.explosiveKills = true
        end
    },
    {
        name = "Lifesteal",
        apply = function(player)
            player.lifesteal =
                (player.lifesteal or 0) + 0.05
        end
    },
    {
        name = "Dash Cooldown Reduced",
        apply = function(player)
            player.dashCooldown =
                math.max(0.25, player.dashCooldown * 0.75)
        end
    },
    {
        name = "More Ammo",
        apply = function(player, weapon)
            weapon.projectiles =
                (weapon.projectiles or 1) + 1
        end
    },
    {
        name = "Freeze Chance",
        apply = function(player, weapon)
            weapon.freezeChance =
                (weapon.freezeChance or 0) + 0.12
        end
    },
    {
        name = "Orbiting Drone",
        apply = function(player)
            player.drones =
                (player.drones or 0) + 1
        end
    },
    {
        name = "Shield Every 30s",
        apply = function(player)
            player.shieldCooldown = 30
            player.shieldTimer = 30
        end
    },
    {
        name = "Critical Hits",
        apply = function(player, weapon)
            weapon.critChance =
                (weapon.critChance or 0) + 0.15
        end
    }
}

Perks.choices = {}

function Perks.rollChoices()

    Perks.choices = {}

    local used = {}

    while #Perks.choices < 3
    and #Perks.choices < #Perks.pool do

        local index =
            love.math.random(1, #Perks.pool)

        if not used[index] then
            used[index] = true
            table.insert(Perks.choices, Perks.pool[index])
        end
    end
end

function Perks.applyChoice(index, player, weapon)

    local perk =
        Perks.choices[index]

    if not perk then
        return false
    end

    perk.apply(player, weapon)

    local UI = require("ui")
    UI.addNotification("Perk: " .. perk.name)

    Perks.choices = {}

    return true
end

function Perks.hasChoices()
    return #Perks.choices > 0
end

function Perks.draw(x, y)

    if #Perks.choices == 0 then
        return
    end

    love.graphics.setColor(1, 1, 0)
    love.graphics.print("Choose a perk before continuing", x, y)

    for i, perk in ipairs(Perks.choices) do
        love.graphics.setColor(1, 1, 1)
        local keys = {"Q", "W", "E"}

        love.graphics.print(
            keys[i] .. ". " .. perk.name,
            x,
            y + 28 + (i - 1) * 28
        )
    end
end

return Perks
