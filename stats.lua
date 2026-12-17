local Stats = {}

--------------------------------------------------
-- DEFAULT STATS
--------------------------------------------------

Stats.data = {

    totalKills = 0,
    totalBossKills = 0,

    totalDamage = 0,

    totalMoneyEarned = 0,

    highestWave = 1,

    shotsFired = 0,
    shotsHit = 0,

    totalPlayTime = 0,

    runsPlayed = 0,

    longestRunTime = 0
}

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Stats.update(dt)

    Stats.data.totalPlayTime =
        Stats.data.totalPlayTime + dt
end

--------------------------------------------------
-- KILLS
--------------------------------------------------

function Stats.addKill()

    Stats.data.totalKills =
        Stats.data.totalKills + 1
end

function Stats.addBossKill()

    Stats.data.totalBossKills =
        Stats.data.totalBossKills + 1
end

--------------------------------------------------
-- DAMAGE
--------------------------------------------------

function Stats.addDamage(amount)

    Stats.data.totalDamage =
        Stats.data.totalDamage + amount
end

--------------------------------------------------
-- MONEY
--------------------------------------------------

function Stats.addMoney(amount)

    Stats.data.totalMoneyEarned =
        Stats.data.totalMoneyEarned + amount
end

--------------------------------------------------
-- WAVE
--------------------------------------------------

function Stats.setHighestWave(wave)

    if wave >
        Stats.data.highestWave then

        Stats.data.highestWave =
            wave
    end
end

--------------------------------------------------
-- ACCURACY
--------------------------------------------------

function Stats.shotFired()

    Stats.data.shotsFired =
        Stats.data.shotsFired + 1
end

function Stats.shotHit()

    Stats.data.shotsHit =
        Stats.data.shotsHit + 1
end

function Stats.getAccuracy()

    if Stats.data.shotsFired == 0 then
        return 0
    end

    return math.floor(
        (
            Stats.data.shotsHit /
            Stats.data.shotsFired
        ) * 100
    )
end

--------------------------------------------------
-- RUNS
--------------------------------------------------

function Stats.runStarted()

    Stats.data.runsPlayed =
        Stats.data.runsPlayed + 1
end

function Stats.finishRun(time)

    if time >
        Stats.data.longestRunTime then

        Stats.data.longestRunTime =
            time
    end
end

--------------------------------------------------
-- SAVE SUPPORT
--------------------------------------------------

function Stats.export()

    return Stats.data
end

function Stats.import(data)

    if not data then
        return
    end

    Stats.data = data
end

--------------------------------------------------
-- TIME FORMAT
--------------------------------------------------

local function formatTime(seconds)

    local mins =
        math.floor(seconds / 60)

    local secs =
        math.floor(seconds % 60)

    return string.format(
        "%02d:%02d",
        mins,
        secs
    )
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Stats.draw()

    local y = 100

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.printf(
        "Statistics",
        0,
        40,
        1280,
        "center"
    )

    local lines = {

        "Total Kills: " ..
        Stats.data.totalKills,

        "Boss Kills: " ..
        Stats.data.totalBossKills,

        "Total Damage: " ..
        math.floor(
            Stats.data.totalDamage
        ),

        "Money Earned: $" ..
        Stats.data.totalMoneyEarned,

        "Highest Wave: " ..
        Stats.data.highestWave,

        "Shots Fired: " ..
        Stats.data.shotsFired,

        "Shots Hit: " ..
        Stats.data.shotsHit,

        "Accuracy: " ..
        Stats.getAccuracy() ..
        "%",

        "Runs Played: " ..
        Stats.data.runsPlayed,

        "Play Time: " ..
        formatTime(
            Stats.data.totalPlayTime
        ),

        "Longest Run: " ..
        formatTime(
            Stats.data.longestRunTime
        )
    }

    for _, text in ipairs(lines) do

        love.graphics.print(
            text,
            120,
            y
        )

        y = y + 32
    end
end

return Stats