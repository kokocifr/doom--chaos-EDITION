local Achievements = {}

Achievements.popup = nil
Achievements.popupTimer = 0

Achievements.list = {

--------------------------------------------------
-- COMBAT
--------------------------------------------------

first_kill = {
    name = "First Blood",
    description = "Kill your first enemy.",
    rarity = "Common",
    progress = 0,
    goal = 1,
    unlocked = false
},

hunter = {
    name = "Hunter",
    description = "Kill 100 enemies.",
    rarity = "Common",
    progress = 0,
    goal = 100,
    unlocked = false
},

slayer = {
    name = "Slayer",
    description = "Kill 500 enemies.",
    rarity = "Rare",
    progress = 0,
    goal = 500,
    unlocked = false
},

exterminator = {
    name = "Exterminator",
    description = "Kill 1000 enemies.",
    rarity = "Epic",
    progress = 0,
    goal = 1000,
    unlocked = false
},

genocide = {
    name = "Genocide",
    description = "Kill 10000 enemies.",
    rarity = "Legendary",
    progress = 0,
    goal = 10000,
    unlocked = false
},

--------------------------------------------------
-- MONEY
--------------------------------------------------

rich = {
    name = "Getting Rich",
    description = "Earn $1000.",
    rarity = "Common",
    progress = 0,
    goal = 1000,
    unlocked = false
},

millionaire = {
    name = "Millionaire",
    description = "Earn $10000.",
    rarity = "Rare",
    progress = 0,
    goal = 10000,
    unlocked = false
},

tycoon = {
    name = "Tycoon",
    description = "Earn $50000.",
    rarity = "Legendary",
    progress = 0,
    goal = 50000,
    unlocked = false
},

--------------------------------------------------
-- WAVES
--------------------------------------------------

survivor = {
    name = "Survivor",
    description = "Reach Wave 10.",
    rarity = "Common",
    progress = 0,
    goal = 10,
    unlocked = false
},

veteran = {
    name = "Veteran",
    description = "Reach Wave 25.",
    rarity = "Rare",
    progress = 0,
    goal = 25,
    unlocked = false
},

chaos_master = {
    name = "Chaos Master",
    description = "Reach Wave 50.",
    rarity = "Epic",
    progress = 0,
    goal = 50,
    unlocked = false
},

nightmare = {
    name = "Nightmare",
    description = "Reach Wave 100.",
    rarity = "Legendary",
    progress = 0,
    goal = 100,
    unlocked = false
},

--------------------------------------------------
-- PLAYER
--------------------------------------------------

evolution = {
    name = "Evolution",
    description = "Reach Weapon Level 10.",
    rarity = "Rare",
    progress = 0,
    goal = 10,
    unlocked = false
},

immortal = {
    name = "Immortal",
    description = "Reach Player Level 50.",
    rarity = "Epic",
    progress = 0,
    goal = 50,
    unlocked = false
},

--------------------------------------------------
-- BOSSES
--------------------------------------------------

boss_slayer = {
    name = "Boss Slayer",
    description = "Defeat your first boss.",
    rarity = "Rare",
    progress = 0,
    goal = 1,
    unlocked = false
},

boss_hunter = {
    name = "Boss Hunter",
    description = "Defeat 10 bosses.",
    rarity = "Epic",
    progress = 0,
    goal = 10,
    unlocked = false
},

boss_destroyer = {
    name = "Boss Destroyer",
    description = "Defeat 50 bosses.",
    rarity = "Legendary",
    progress = 0,
    goal = 50,
    unlocked = false
},

--------------------------------------------------
-- OBJECTIVES
--------------------------------------------------

objective_rookie = {
    name = "Task Complete",
    description = "Complete 10 objectives.",
    rarity = "Common",
    progress = 0,
    goal = 10,
    unlocked = false
},

objective_master = {
    name = "Mission Specialist",
    description = "Complete 100 objectives.",
    rarity = "Epic",
    progress = 0,
    goal = 100,
    unlocked = false
},

--------------------------------------------------
-- SECRET
--------------------------------------------------

afk = {
    name = "Lazy...",
    description = "Stand still for 60 seconds.",
    rarity = "Secret",
    progress = 0,
    goal = 60,
    unlocked = false,
    hidden = true
},

unlucky = {
    name = "That Was Fast",
    description = "Die on Wave 1.",
    rarity = "Secret",
    progress = 0,
    goal = 1,
    unlocked = false,
    hidden = true
},

pacifist = {
    name = "Pacifist",
    description = "Reach Wave 10 with fewer than 20 kills.",
    rarity = "Secret",
    progress = 0,
    goal = 1,
    unlocked = false,
    hidden = true
}

}
--------------------------------------------------
-- RARITY COLORS
--------------------------------------------------

local rarityColors = {
    Common     = {0.85,0.85,0.85},
    Rare       = {0.2,0.7,1},
    Epic       = {0.8,0.2,1},
    Legendary  = {1,0.75,0.1},
    Secret     = {1,0.25,0.25}
}

--------------------------------------------------
-- POPUP
--------------------------------------------------

local function showPopup(achievement)

    Achievements.popup = achievement
    Achievements.popupTimer = 5

end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Achievements.update(dt)

    if Achievements.popupTimer > 0 then

        Achievements.popupTimer =
            math.max(0, Achievements.popupTimer - dt)

        if Achievements.popupTimer == 0 then
            Achievements.popup = nil
        end

    end

end

--------------------------------------------------
-- UNLOCK
--------------------------------------------------

function Achievements.unlock(id)

    local a = Achievements.list[id]

    if not a then
        return
    end

    if a.unlocked then
        return
    end

    a.unlocked = true
    a.progress = a.goal

    showPopup(a)

end

--------------------------------------------------
-- SET PROGRESS
--------------------------------------------------

function Achievements.setProgress(id,value)

    local a = Achievements.list[id]

    if not a then
        return
    end

    if a.unlocked then
        return
    end

    a.progress = math.max(a.progress,value)

    if a.progress >= a.goal then
        Achievements.unlock(id)
    end

end

--------------------------------------------------
-- ADD PROGRESS
--------------------------------------------------

function Achievements.addProgress(id,amount)

    local a = Achievements.list[id]

    if not a then
        return
    end

    if a.unlocked then
        return
    end

    a.progress = a.progress + amount

    if a.progress >= a.goal then
        Achievements.unlock(id)
    end

end

--------------------------------------------------
-- GET
--------------------------------------------------

function Achievements.get(id)

    return Achievements.list[id]

end

--------------------------------------------------
-- COUNT
--------------------------------------------------

function Achievements.getCompletion()

    local unlocked = 0
    local total = 0

    for _,a in pairs(Achievements.list) do

        total = total + 1

        if a.unlocked then
            unlocked = unlocked + 1
        end

    end

    return unlocked,total

end

--------------------------------------------------
-- RESET
--------------------------------------------------

function Achievements.reset()

    for _,a in pairs(Achievements.list) do

        a.unlocked = false
        a.progress = 0

    end

    Achievements.popup = nil
    Achievements.popupTimer = 0

end
--------------------------------------------------
-- CHECK STATS
--------------------------------------------------

function Achievements.check(stats)

    if not stats then
        return
    end

    --------------------------------------------------
    -- KILLS
    --------------------------------------------------

    Achievements.setProgress("first_kill", stats.kills or 0)
    Achievements.setProgress("hunter", stats.kills or 0)
    Achievements.setProgress("slayer", stats.kills or 0)
    Achievements.setProgress("exterminator", stats.kills or 0)
    Achievements.setProgress("genocide", stats.kills or 0)

    --------------------------------------------------
    -- MONEY
    --------------------------------------------------

    Achievements.setProgress("rich", stats.money or 0)
    Achievements.setProgress("millionaire", stats.money or 0)
    Achievements.setProgress("tycoon", stats.money or 0)

    --------------------------------------------------
    -- WAVES
    --------------------------------------------------

    Achievements.setProgress("survivor", stats.wave or 0)
    Achievements.setProgress("veteran", stats.wave or 0)
    Achievements.setProgress("chaos_master", stats.wave or 0)
    Achievements.setProgress("nightmare", stats.wave or 0)

    --------------------------------------------------
    -- PLAYER
    --------------------------------------------------

    Achievements.setProgress(
        "evolution",
        stats.weaponLevel or 0
    )

    Achievements.setProgress(
        "immortal",
        stats.playerLevel or 0
    )

    --------------------------------------------------
    -- BOSSES
    --------------------------------------------------

    Achievements.setProgress(
        "boss_slayer",
        stats.bosses or 0
    )

    Achievements.setProgress(
        "boss_hunter",
        stats.bosses or 0
    )

    Achievements.setProgress(
        "boss_destroyer",
        stats.bosses or 0
    )

    --------------------------------------------------
    -- OBJECTIVES
    --------------------------------------------------

    Achievements.setProgress(
        "objective_rookie",
        stats.objectives or 0
    )

    Achievements.setProgress(
        "objective_master",
        stats.objectives or 0
    )

    --------------------------------------------------
    -- SECRET
    --------------------------------------------------

    if (stats.afkTime or 0) >= 60 then
        Achievements.unlock("afk")
    end

    if (stats.wave or 0) == 1
    and (stats.dead == true) then
        Achievements.unlock("unlucky")
    end

    if (stats.wave or 0) >= 10
    and (stats.kills or 0) < 20 then
        Achievements.unlock("pacifist")
    end

end

--------------------------------------------------
-- EXPORT
--------------------------------------------------

function Achievements.export()

    local save = {}

    for id,a in pairs(Achievements.list) do

        save[id] = {
            unlocked = a.unlocked,
            progress = a.progress
        }

    end

    return save

end

--------------------------------------------------
-- IMPORT
--------------------------------------------------

function Achievements.import(save)

    if not save then
        return
    end

    for id,data in pairs(save) do

        local a = Achievements.list[id]

        if a then

            a.unlocked = data.unlocked or false
            a.progress = data.progress or 0

        end

    end

end
--------------------------------------------------
-- CHECK STATS
--------------------------------------------------

function Achievements.check(stats)

    if not stats then
        return
    end

    --------------------------------------------------
    -- KILLS
    --------------------------------------------------

    Achievements.setProgress("first_kill", stats.kills or 0)
    Achievements.setProgress("hunter", stats.kills or 0)
    Achievements.setProgress("slayer", stats.kills or 0)
    Achievements.setProgress("exterminator", stats.kills or 0)
    Achievements.setProgress("genocide", stats.kills or 0)

    --------------------------------------------------
    -- MONEY
    --------------------------------------------------

    Achievements.setProgress("rich", stats.money or 0)
    Achievements.setProgress("millionaire", stats.money or 0)
    Achievements.setProgress("tycoon", stats.money or 0)

    --------------------------------------------------
    -- WAVES
    --------------------------------------------------

    Achievements.setProgress("survivor", stats.wave or 0)
    Achievements.setProgress("veteran", stats.wave or 0)
    Achievements.setProgress("chaos_master", stats.wave or 0)
    Achievements.setProgress("nightmare", stats.wave or 0)

    --------------------------------------------------
    -- PLAYER
    --------------------------------------------------

    Achievements.setProgress(
        "evolution",
        stats.weaponLevel or 0
    )

    Achievements.setProgress(
        "immortal",
        stats.playerLevel or 0
    )

    --------------------------------------------------
    -- BOSSES
    --------------------------------------------------

    Achievements.setProgress(
        "boss_slayer",
        stats.bosses or 0
    )

    Achievements.setProgress(
        "boss_hunter",
        stats.bosses or 0
    )

    Achievements.setProgress(
        "boss_destroyer",
        stats.bosses or 0
    )

    --------------------------------------------------
    -- OBJECTIVES
    --------------------------------------------------

    Achievements.setProgress(
        "objective_rookie",
        stats.objectives or 0
    )

    Achievements.setProgress(
        "objective_master",
        stats.objectives or 0
    )

    --------------------------------------------------
    -- SECRET
    --------------------------------------------------

    if (stats.afkTime or 0) >= 60 then
        Achievements.unlock("afk")
    end

    if (stats.wave or 0) == 1
    and (stats.dead == true) then
        Achievements.unlock("unlucky")
    end

    if (stats.wave or 0) >= 10
    and (stats.kills or 0) < 20 then
        Achievements.unlock("pacifist")
    end

end

--------------------------------------------------
-- EXPORT
--------------------------------------------------

function Achievements.export()

    local save = {}

    for id,a in pairs(Achievements.list) do

        save[id] = {
            unlocked = a.unlocked,
            progress = a.progress
        }

    end

    return save

end

--------------------------------------------------
-- IMPORT
--------------------------------------------------

function Achievements.import(save)

    if not save then
        return
    end

    for id,data in pairs(save) do

        local a = Achievements.list[id]

        if a then

            a.unlocked = data.unlocked or false
            a.progress = data.progress or 0

        end

    end

end
--------------------------------------------------
-- DRAW
--------------------------------------------------

function Achievements.draw()

    local w = 1280
    local h = 720

    --------------------------------------------------
    -- COMPLETION
    --------------------------------------------------

    local unlocked,total = Achievements.getCompletion()

    love.graphics.setColor(1,1,1)

    love.graphics.printf(
        "ACHIEVEMENTS  "..unlocked.."/"..total,
        0,
        20,
        w,
        "center"
    )

    local percent = math.floor((unlocked / total) * 100)

    love.graphics.setColor(.8,.8,.8)

    love.graphics.printf(
        percent.."% Complete",
        0,
        48,
        w,
        "center"
    )

    --------------------------------------------------
    -- LIST
    --------------------------------------------------

    local y = 90

    for _,a in pairs(Achievements.list) do

        ----------------------------------
        -- Card
        ----------------------------------

        love.graphics.setColor(.15,.15,.15,.95)

        love.graphics.rectangle(
            "fill",
            40,
            y,
            w-80,
            72,
            8,
            8
        )

        ----------------------------------
        -- Border
        ----------------------------------

        local color =
            rarityColors[a.rarity] or {1,1,1}

        love.graphics.setColor(color)

        love.graphics.setLineWidth(2)

        love.graphics.rectangle(
            "line",
            40,
            y,
            w-80,
            72,
            8,
            8
        )

        ----------------------------------
        -- Name
        ----------------------------------

        if a.hidden and not a.unlocked then

            love.graphics.print(
                "???",
                55,
                y+10
            )

            love.graphics.setColor(.6,.6,.6)

            love.graphics.print(
                "Secret Achievement",
                55,
                y+34
            )

        else

            love.graphics.setColor(1,1,1)

            love.graphics.print(
                a.name,
                55,
                y+10
            )

            love.graphics.setColor(.8,.8,.8)

            love.graphics.print(
                a.description,
                55,
                y+34
            )

        end

        ----------------------------------
        -- Progress Bar
        ----------------------------------

        if not a.unlocked then

            local progress =
                math.min(
                    1,
                    a.progress / a.goal
                )

            love.graphics.setColor(.25,.25,.25)

            love.graphics.rectangle(
                "fill",
                w-270,
                y+42,
                180,
                12,
                6,
                6
            )

            love.graphics.setColor(color)

            love.graphics.rectangle(
                "fill",
                w-270,
                y+42,
                180*progress,
                12,
                6,
                6
            )

            love.graphics.setColor(1,1,1)

            love.graphics.printf(
                a.progress.." / "..a.goal,
                w-280,
                y+25,
                190,
                "right"
            )

        else

            love.graphics.setColor(0,1,0)

            love.graphics.printf(
                "UNLOCKED",
                w-250,
                y+22,
                170,
                "right"
            )

        end

        y = y + 82

    end

    --------------------------------------------------
    -- POPUP
    --------------------------------------------------

    if Achievements.popup then

        local popup = Achievements.popup

        local c =
            rarityColors[popup.rarity] or {1,1,1}

        local alpha =
            math.min(1,Achievements.popupTimer)

        love.graphics.setColor(
            0,
            0,
            0,
            alpha*0.9
        )

        love.graphics.rectangle(
            "fill",
            w-360,
            30,
            320,
            90,
            10,
            10
        )

        love.graphics.setColor(c)

        love.graphics.rectangle(
            "line",
            w-360,
            30,
            320,
            90,
            10,
            10
        )

        love.graphics.setColor(1,1,0)

        love.graphics.print(
            "🏆 ACHIEVEMENT UNLOCKED!",
            w-340,
            42
        )

        love.graphics.setColor(1,1,1)

        love.graphics.print(
            popup.name,
            w-340,
            68
        )

        love.graphics.setColor(.8,.8,.8)

        love.graphics.print(
            popup.rarity,
            w-340,
            92
        )

    end

end

--------------------------------------------------
-- END
--------------------------------------------------

return Achievements
