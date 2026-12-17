local WaveManager = {}

WaveManager.wave = 1
WaveManager.waveActive = false
WaveManager.enemiesToSpawn = 0
WaveManager.spawnTimer = 0
WaveManager.emptyObjectiveTimer = 0
WaveManager.runTimer = 0
WaveManager.corruptedWave = false

WaveManager.shopEvery = 5
WaveManager.bossEvery = 5
WaveManager.majorBossEvery = 10

--------------------------------------------------
-- START WAVE
--------------------------------------------------

function WaveManager.startWave()

    WaveManager.waveActive = true
    WaveManager.corruptedWave =
        WaveManager.wave >= 6
        and love.math.random() < math.min(0.28, 0.06 + WaveManager.wave * 0.004)

    local Events =
        require("events")
    local Objectives =
        require("objectives")
    local Hazards =
        require("hazards")

    Events.roll(WaveManager.wave)
    Objectives.start(WaveManager.wave)
    Hazards.roll(WaveManager.wave)

    local audioOk, Audio =
        pcall(require, "audio")

    if audioOk then
        Audio.play("wave", 0.75)
    end

    local uiOk, UI =
        pcall(require, "ui")

    if uiOk then
        UI.showWave(
            WaveManager.wave,
            WaveManager.isMajorBossWave(),
            WaveManager.isBossWave()
        )
        if WaveManager.corruptedWave then
            UI.showNotification("CORRUPTED WAVE", {1, 0.1, 0.55})
        end
    end

    local multiplier =
        Events.getEnemyMultiplier()

    WaveManager.enemiesToSpawn =
        math.floor(
            (
                14 +
                (WaveManager.wave * 6) +
                math.floor(WaveManager.wave ^ 1.28)
            ) *
            multiplier *
            (_G.horrorMode and 0.24 or 1)
        )

    WaveManager.spawnTimer = 0
    WaveManager.emptyObjectiveTimer = 0
end

--------------------------------------------------
-- DIFFICULTY
--------------------------------------------------

function WaveManager.getDifficulty()

    local wave =
        WaveManager.wave

    local bandBonus = 0

    if wave >= 6 then
        bandBonus = bandBonus + 0.7
    end

    if wave >= 11 then
        bandBonus = bandBonus + 1.0
    end

    if wave >= 16 then
        bandBonus = bandBonus + 1.5
    end

    if wave >= 21 then
        bandBonus = bandBonus + 2.0
    end

    if wave >= 31 then
        bandBonus = bandBonus + 3.0
    end

    if wave >= 41 then
        bandBonus = bandBonus + 5.0
    end

    return 1 +
        (wave * 0.34) +
        bandBonus +
        ((WaveManager.runTimer or 0) / 60) * 0.18
end

function WaveManager.isCorruptedWave()
    return WaveManager.corruptedWave == true
end

function WaveManager.getSpawnDelay()

    if _G.horrorMode then
        return math.max(
            1.10,
            2.25 - WaveManager.wave * 0.03
        )
    end

    return math.max(
        0.10,
        0.42 - WaveManager.wave * 0.011
    )
end

--------------------------------------------------
-- ELITE WAVES
--------------------------------------------------

function WaveManager.isEliteWave()

    return WaveManager.wave % 7 == 0
end

--------------------------------------------------
-- BOSS WAVES
--------------------------------------------------

function WaveManager.isBossWave()

    return WaveManager.wave %
        WaveManager.bossEvery == 0
end

function WaveManager.isMajorBossWave()

    return WaveManager.wave %
        WaveManager.majorBossEvery == 0
end

function WaveManager.getDifficultyBand()

    if WaveManager.wave >= 41 then
        return "Two Bosses"
    elseif WaveManager.wave >= 31 then
        return "Secondary Objective"
    elseif WaveManager.wave >= 21 then
        return "Arena Modifier"
    elseif WaveManager.wave >= 16 then
        return "Boss Mechanics"
    elseif WaveManager.wave >= 11 then
        return "Elite Enemies"
    elseif WaveManager.wave >= 6 then
        return "New Enemies"
    end

    return "HP Scaling"
end

--------------------------------------------------
-- SHOP WAVES
--------------------------------------------------

function WaveManager.shouldOpenShop()

    return WaveManager.wave %
        WaveManager.shopEvery == 0
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function WaveManager.update(
    dt,
    enemies,
    enemySpawner,
    bossSpawner,
    bossActive
)

    if not WaveManager.waveActive then
        return
    end

    WaveManager.runTimer =
        (WaveManager.runTimer or 0) + dt

    WaveManager.spawnTimer =
        WaveManager.spawnTimer + dt

    --------------------------------------------------
    -- SPAWN ENEMIES
    --------------------------------------------------

    if WaveManager.enemiesToSpawn > 0
    and WaveManager.spawnTimer >=
        WaveManager.getSpawnDelay() then

        WaveManager.spawnTimer = 0

        enemySpawner()

        WaveManager.enemiesToSpawn =
            WaveManager.enemiesToSpawn - 1
    end

    --------------------------------------------------
    -- BOSS WAVE
    --------------------------------------------------

    if WaveManager.isBossWave()
    and WaveManager.enemiesToSpawn <= 0
    and #enemies == 0
    and not bossActive then

        local Objectives =
            require("objectives")

        if not Objectives.isComplete(enemies) then
            if Objectives.needsMoreEnemies
            and Objectives.needsMoreEnemies() then
                WaveManager.enemiesToSpawn =
                    8 + math.floor(WaveManager.wave / 2)
                WaveManager.emptyObjectiveTimer = 0
            else
                WaveManager.emptyObjectiveTimer =
                    WaveManager.emptyObjectiveTimer + dt

                if WaveManager.emptyObjectiveTimer >= 6 then
                    local UI = require("ui")
                    UI.addNotification("Objective stabilized")
                else
                    return
                end
            end

        end

        WaveManager.emptyObjectiveTimer = 0
        bossSpawner(
            WaveManager.isMajorBossWave()
        )

        WaveManager.waveActive = false

        return
    end

    --------------------------------------------------
    -- WAVE COMPLETE
    --------------------------------------------------

    if WaveManager.enemiesToSpawn <= 0
    and #enemies == 0 then

        local Objectives =
            require("objectives")

        if not Objectives.isComplete(enemies) then
            if Objectives.needsMoreEnemies
            and Objectives.needsMoreEnemies() then
                WaveManager.enemiesToSpawn =
                    8 + math.floor(WaveManager.wave / 2)
                WaveManager.emptyObjectiveTimer = 0
            else
                WaveManager.emptyObjectiveTimer =
                    WaveManager.emptyObjectiveTimer + dt

                if WaveManager.emptyObjectiveTimer >= 6 then
                    local UI = require("ui")
                    UI.addNotification("Objective stabilized")
                    WaveManager.completeWave()
                end
            end

            return
        end

        WaveManager.emptyObjectiveTimer = 0
        WaveManager.completeWave()
    end
end

--------------------------------------------------
-- COMPLETE WAVE
--------------------------------------------------

function WaveManager.completeWave()

    local completedWave =
        WaveManager.wave
    local metaOk, Meta = pcall(require, "meta")
    local objOk, Objectives = pcall(require, "objectives")
    if metaOk and objOk and Objectives.current then
        Meta.recordObjective(Objectives.current.type, true)
    end

    local uiOk, UI =
        pcall(require, "ui")

    if uiOk then
        UI.objectiveCompleteTimer = 1.4
        UI.showNotification(
            "OBJECTIVE COMPLETE",
            {0.15, 1, 0.48}
        )
    end

    WaveManager.wave =
        WaveManager.wave + 1

    WaveManager.waveActive = false

    local storyOk, Story =
        pcall(require, "story")

    if storyOk
    and Story.onWaveComplete
    and Story.onWaveComplete(completedWave) then
        return
    end

    --------------------------------------------------
    -- SHOP WAVE
    --------------------------------------------------

    local Shop =
        require("shop")

    Shop.open(
        _G.currentPlayer,
        _G.currentWeapon
    )
end

function WaveManager.completeBossWave()

    local completedWave =
        WaveManager.wave
    local metaOk, Meta = pcall(require, "meta")
    local objOk, Objectives = pcall(require, "objectives")
    if metaOk and objOk and Objectives.current then
        Meta.recordObjective(Objectives.current.type, true)
    end

    local uiOk, UI =
        pcall(require, "ui")

    if uiOk then
        UI.objectiveCompleteTimer = 1.4
        UI.showNotification(
            "BOSS CLEARED",
            {1, 0.82, 0.18}
        )
    end

    WaveManager.wave =
        WaveManager.wave + 1

    WaveManager.waveActive = false

    local storyOk, Story =
        pcall(require, "story")

    if storyOk
    and Story.onWaveComplete
    and Story.onWaveComplete(completedWave) then
        return
    end

    local Shop =
        require("shop")

    Shop.open(
        _G.currentPlayer,
        _G.currentWeapon
    )
end

--------------------------------------------------
-- GETTERS
--------------------------------------------------

function WaveManager.getWave()

    return WaveManager.wave
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function WaveManager.draw()

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.printf(
        "WAVE " ..
        WaveManager.wave,
        0,
        90,
        1280,
        "center"
    )

    if WaveManager.isEliteWave() then

        love.graphics.setColor(
            1,
            0.8,
            0
        )

        love.graphics.printf(
            "ELITE WAVE",
            0,
            120,
            1280,
            "center"
        )
    end

    if WaveManager.isBossWave() then

        love.graphics.setColor(
            1,
            0,
            1
        )

        love.graphics.printf(
            WaveManager.isMajorBossWave()
            and "MAJOR BOSS"
            or "MINI-BOSS",
            0,
            120,
            1280,
            "center"
        )
    end

    love.graphics.setColor(0.85,0.85,0.85)
    love.graphics.printf(
        "Difficulty: " ..
        WaveManager.getDifficultyBand(),
        0,
        145,
        1280,
        "center"
    )
end

--------------------------------------------------
-- RESET
--------------------------------------------------

function WaveManager.reset()

    WaveManager.wave = 1
    WaveManager.waveActive = false
    WaveManager.enemiesToSpawn = 0
    WaveManager.spawnTimer = 0
    WaveManager.emptyObjectiveTimer = 0
    WaveManager.runTimer = 0
    WaveManager.corruptedWave = false
end

return WaveManager
