local Events = {}

Events.current = nil
Events.timer = 0
Events.meteors = {}

Events.pool = {
    {
        id = "blackout",
        name = "Darkness",
        duration = 18
    },
    {
        id = "fog",
        name = "Dense Fog",
        duration = 22
    },
    {
        id = "toxic",
        name = "Toxic Gas",
        duration = 18
    },
    {
        id = "meteor",
        name = "Meteor Storm",
        duration = 18
    },
    {
        id = "solarflare",
        name = "Solar Flare",
        duration = 18
    },
    {
        id = "lightning",
        name = "Lightning Storm",
        duration = 18
    },
    {
        id = "acidrain",
        name = "Acid Rain",
        duration = 18
    },
    {
        id = "double",
        name = "Double Enemies, Double Rewards",
        duration = 999
    },
    {
        id = "lowgravity",
        name = "Low Gravity",
        duration = 999
    },
    {
        id = "highgravity",
        name = "High Gravity",
        duration = 999
    },
    {
        id = "slippery",
        name = "Slippery Floor",
        duration = 999
    },
    {
        id = "burning",
        name = "Burning Floor",
        duration = 18
    },
    {
        id = "exploding",
        name = "Exploding Enemies",
        duration = 999
    },
    {
        id = "fast",
        name = "Fast Enemies",
        duration = 999
    },
    {
        id = "giant",
        name = "Giant Enemies",
        duration = 999
    },
    {
        id = "tiny",
        name = "Tiny Enemies",
        duration = 999
    },
    {
        id = "invisible",
        name = "Invisible Enemies",
        duration = 999
    },
    {
        id = "armored",
        name = "Armored Enemies",
        duration = 999
    },
    {
        id = "eliteonly",
        name = "Elite Only",
        duration = 999
    },
    {
        id = "nohealing",
        name = "No Healing",
        duration = 999
    },
    {
        id = "doublehp",
        name = "Double Enemy HP",
        duration = 999
    },
    {
        id = "weapondrop",
        name = "Weapon Drop",
        duration = 999
    },
    {
        id = "supplypod",
        name = "Supply Pod",
        duration = 999
    },
    {
        id = "randomshop",
        name = "Random Shop",
        duration = 999
    },
    {
        id = "treasure",
        name = "Treasure Chest",
        duration = 999
    },
    {
        id = "bonuscash",
        name = "Bonus Cash",
        duration = 999
    },
    {
        id = "golden",
        name = "Golden Enemy",
        duration = 999
    },
    {
        id = "mimic",
        name = "Mimic Chest",
        duration = 999
    },
    {
        id = "healingstation",
        name = "Healing Station",
        duration = 999
    },
    {
        id = "mysterybox",
        name = "Mystery Box",
        duration = 999
    },
    {
        id = "luckywheel",
        name = "Lucky Wheel",
        duration = 999
    }
}

Events.rarePool = {
    {id = "alien", name = "Alien Invasion"},
    {id = "blackhole", name = "Black Hole Opens"},
    {id = "timefreeze", name = "Time Freeze"},
    {id = "fakevictory", name = "Wave Complete... SIKE"},
    {id = "spaceworm", name = "Giant Space Worm"},
    {id = "combatshop", name = "Combat Shop"},
    {id = "eyes", name = "Lights Out: Eyes Glow"},
    {id = "bloodmoon", name = "Blood Moon"},
    {id = "friendlynpc", name = "Friendly NPC Squad"},
    {id = "collapse", name = "Arena Collapsing"},
    {id = "earthboom", name = "Earth Explodes"},
    {id = "nuke", name = "Nuclear Countdown"},
    {id = "signal", name = "??? Signal Detected"},
    {id = "reverse", name = "Reverse Controls"},
    {id = "giantlaser", name = "Giant Laser Sweep"}
}

function Events.roll(wave)

    Events.current = nil
    Events.timer = 0
    Events.meteors = {}

    if wave <= 1
    or love.math.random() > 0.45 then
        return
    end

    if love.math.random() <= 0.005 then
        Events.current =
            Events.rarePool[
                love.math.random(1, #Events.rarePool)
            ]

        Events.current.duration = 20
    else
        Events.current =
            Events.pool[
                love.math.random(1, #Events.pool)
            ]
    end

    Events.timer =
        Events.current.duration or 999

    Events.current.applied = false

    local UI = require("ui")
    UI.addNotification("Event: " .. Events.current.name)
end

function Events.forceRoll(wave)

    Events.current = nil
    Events.timer = 0
    Events.meteors = {}

    Events.current =
        Events.pool[
            love.math.random(1, #Events.pool)
        ]

    Events.timer =
        Events.current.duration or 999

    Events.current.applied = false

    local UI = require("ui")
    UI.addNotification("Arena Event: " .. Events.current.name)
end

function Events.is(id)

    return Events.current
        and Events.current.id == id
end

function Events.getRewardMultiplier()

    if Events.is("double") then
        return 2
    elseif Events.is("bloodmoon") then
        return 3
    elseif Events.is("golden") then
        return 4
    end

    return 1
end

function Events.getEnemyMultiplier()

    if Events.is("double") then
        return 2
    elseif Events.is("bloodmoon") then
        return 3
    end

    return 1
end

function Events.getEnemyHpMultiplier()

    local mult = 1

    if Events.is("doublehp") then
        mult = mult * 2
    end

    if Events.is("armored") then
        mult = mult * 1.6
    end

    if Events.is("giant") then
        mult = mult * 1.8
    end

    if Events.is("tiny") then
        mult = mult * 0.55
    end

    return mult
end

function Events.getEnemySpeedMultiplier()

    local mult = 1

    if Events.is("fast") then
        mult = mult * 1.6
    end

    if Events.is("giant") then
        mult = mult * 0.75
    end

    if Events.is("tiny") then
        mult = mult * 1.35
    end

    return mult
end

function Events.getEnemySizeMultiplier()

    if Events.is("giant") then
        return 1.7
    elseif Events.is("tiny") then
        return 0.6
    end

    return 1
end

function Events.update(dt, player)

    if not Events.current then
        return
    end

    if not Events.current.applied then
        Events.current.applied = true

        if Events.is("bonuscash")
        or Events.is("treasure") then
            player.money =
                (player.money or 0) + 60
        elseif Events.is("supplypod")
        or Events.is("healingstation") then
            player:heal(50)
        elseif Events.is("weapondrop")
        or Events.is("mysterybox") then
            local weapon =
                _G.currentWeapon

            if weapon and weapon.setType then
                weapon:setType(weapon.randomName())
            end
        elseif Events.is("randomshop")
        or Events.is("combatshop") then
            local Shop =
                require("shop")

            if _G.currentPlayer
            and _G.currentWeapon then
                Shop.open(_G.currentPlayer, _G.currentWeapon)
            end
        elseif Events.is("luckywheel") then
            player.money =
                (player.money or 0) +
                love.math.random(25, 110)
        end
    end

    if Events.timer < 999 then
        Events.timer =
            Events.timer - dt

        if Events.timer <= 0 then
            Events.current = nil
            Events.meteors = {}
            return
        end
    end

    if Events.is("toxic")
    or Events.is("acidrain")
    or Events.is("burning") then
        player.toxicTimer =
            (player.toxicTimer or 0) - dt

        if player.toxicTimer <= 0 then
            player.toxicTimer = 1
            player:takeDamage(
                Events.is("burning")
                and 4
                or 2
            )
        end
    end

    if (Events.is("meteor")
    or Events.is("spaceworm"))
    and love.math.random() < dt * 1.5 then
        table.insert(
            Events.meteors,
            {
                x = love.math.random(40, 1280 - 40),
                y = -40,
                vy = love.math.random(260, 420),
                radius = love.math.random(14, 26)
            }
        )
    end

    for i = #Events.meteors, 1, -1 do
        local meteor = Events.meteors[i]
        meteor.y = meteor.y + meteor.vy * dt

        local dx = meteor.x - player.x
        local dy = meteor.y - player.y

        if math.sqrt(dx * dx + dy * dy) < meteor.radius + 14 then
            player:takeDamage(25)
            table.remove(Events.meteors, i)
        elseif meteor.y > 720 + 60 then
            table.remove(Events.meteors, i)
        end
    end

    if Events.is("lightning")
    and love.math.random() < dt * 0.8 then
        player:takeDamage(8)
    end

    if Events.is("giantlaser") then
        local y =
            360 + math.sin(love.timer.getTime() * 1.2) * 260

        if math.abs(player.y - y) < 18 then
            player:takeDamage(20 * dt)
        end
    end
end

function Events.drawWorld()

    for _, meteor in ipairs(Events.meteors) do
        love.graphics.setColor(1, 0.35, 0.1)
        love.graphics.circle("fill", meteor.x, meteor.y, meteor.radius)
    end

    if Events.is("giantlaser") then
        local y =
            360 + math.sin(love.timer.getTime() * 1.2) * 260

        love.graphics.setColor(1, 0, 0, 0.45)
        love.graphics.rectangle("fill", 0, y - 9, 1280, 18)
    end
end

function Events.drawOverlay(player)

    if not Events.current then
        return
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Event: " .. Events.current.name, 20, 180)

    if Events.is("blackout") then
        love.graphics.stencil(
            function()
                love.graphics.circle("fill", player.x, player.y, 135)
            end,
            "replace",
            1
        )

        love.graphics.setStencilTest("notequal", 1)
        love.graphics.setColor(0, 0, 0, 0.82)
        love.graphics.rectangle(
            "fill",
            0,
            0,
            1280,
            720
        )

        love.graphics.setStencilTest()
        love.graphics.setColor(1, 1, 1)
    elseif Events.is("fog") then
        love.graphics.setColor(0.8, 0.8, 0.9, 0.32)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
    elseif Events.is("toxic")
    or Events.is("acidrain") then
        love.graphics.setColor(0.1, 1, 0.2, 0.12)
        love.graphics.rectangle(
            "fill",
            0,
            0,
            1280,
            720
        )
    end
end

return Events
