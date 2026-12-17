local Player = require("player")
local Weapon = require("weapon")
local Enemy = require("enemy")
local Boss = require("boss_plus")
local Arena = require("arena")
local UI = require("ui")
local Shop = require("shop")
local Save = require("save")
local Loot = require("loot")
local Menu = require("menu")
local Stats = require("stats")
local Particles = require("particles")
local GameOver = require("gameover")
local WaveManager = require("wave_manager")
local Achievements = require("achievements")
local Events = require("events")
local Objectives = require("objectives")
local Virtual = require("virtual")
local Hazards = require("hazards")
local Creative = require("creative")
local Audio = require("audio")
local Settings = require("settings")
local Meta = require("meta")
local Story = require("story")
local Horror = require("horror")
local Caretaker = require("caretaker")

math.atan2 = math.atan2 or math.atan

local player
local weapon
local bossesKilled = 0
local combo = 0
local comboTimer = 0
local slowMoTimer = 0
local arenaEventTimer = 30
local showAchievements = false
local bossCrashTimer = 22
local realityTimer = 38
local realityBreakTimer = 0
local runRecorded = false

local enemies = {}
local bullets = {}
local enemyBullets = {}
local bossCorpses = {}

local currentBoss = nil
local secondBoss = nil

local function clearEnemyBullets()
    enemyBullets = {}
    _G.currentEnemyBullets = enemyBullets
end

local function killAllEnemies()
    for i = #enemies, 1, -1 do
        table.remove(enemies, i)
    end

    WaveManager.enemiesToSpawn = 0
end

local function forceCompleteWave()
    killAllEnemies()
    currentBoss = nil
    secondBoss = nil
    clearEnemyBullets()
    WaveManager.completeWave()
end

local function updateBulletPhysics(list)
    for i = #list, 1, -1 do
        local a = list[i]

        if a and not a.dead and a.magnetic then
            for j = i - 1, 1, -1 do
                local b = list[j]

                if b and not b.dead and b.magnetic then
                    local dx = b.x - a.x
                    local dy = b.y - a.y

                    if math.sqrt(dx * dx + dy * dy) < 13 then
                        a.radius = math.min(26, (a.radius or 4) + 2)
                        a.damage = a.damage + b.damage * 0.65
                        b.dead = true

                        if a.radius >= 22 then
                            a.explosionRadius = 120
                            a.dead = true
                            UI.shake(8, 0.18)
                            Particles.spawn(a.x, a.y, {0.5, 0, 1}, 35)
                        end
                    end
                end
            end
        end

        if a and not a.enemy and not a.dead and love.math.random() < 0.0005 then
            a.mode = "living"
        end
    end
end

local function updateEnemyFusion()
    for i = #enemies, 1, -1 do
        local a = enemies[i]

        if a then
            for j = i - 1, 1, -1 do
                local b = enemies[j]

                if b then
                    local dx = b.x - a.x
                    local dy = b.y - a.y

                    if math.sqrt(dx * dx + dy * dy) <
                    (a.radius or 16) + (b.radius or 16) - 4
                    and love.math.random() < 0.004 then
                        a.hp = a.hp + b.hp
                        a.maxHp = a.maxHp + b.maxHp
                        a.damage = math.floor(a.damage * 1.35)
                        a.radius = math.min(46, a.radius + 5)
                        a.elite = true
                        a.evolution = "Fused"
                        table.remove(enemies, j)
                        UI.addNotification("Enemy fusion")
                        return
                    end
                end
            end
        end
    end
end

--------------------------------------------------
-- SPAWN ENEMY
--------------------------------------------------

local function spawnEnemy()

    local side = love.math.random(1,4)

    local x,y

    if side == 1 then
        x = -50
        y = love.math.random(0,720)

    elseif side == 2 then
        x = 1330
        y = love.math.random(0,720)

    elseif side == 3 then
        x = love.math.random(0,1280)
        y = -50

    else
        x = love.math.random(0,1280)
        y = 770
    end

    table.insert(
        enemies,
        Enemy.new(x,y)
    )
end

--------------------------------------------------
-- SPAWN BOSS
--------------------------------------------------

local function spawnBoss(major)

    local bossId =
        math.floor(
            WaveManager.getWave() /
            WaveManager.bossEvery
        )

    currentBoss = Boss.new(bossId, major)
    secondBoss = nil
    bossCrashTimer = love.math.random(24, 36)

    if WaveManager.getWave() >= 41 then
        secondBoss = Boss.new(bossId + 1, true)
        secondBoss.x = 980
        secondBoss.y = 150
    end

    UI.addNotification(
        "Boss incoming: " ..
        currentBoss.name
    )

    UI.showBossIntro(
        currentBoss.name,
        major and "MAJOR HOSTILE" or "MINIBOSS CONTACT"
    )

    Audio.play("boss", 1)
end

local function continueAfterShop()

    if not WaveManager.waveActive
    and not currentBoss
    and not secondBoss then
        WaveManager.startWave()
    end
end

local function saveCurrentRun(options)
    if player
    and weapon then
        Save.write(player, weapon, options or {})
    end
end

--------------------------------------------------
-- RESTART
--------------------------------------------------

local function restartGame()

    player = Player.new(640,360)
    weapon = Weapon.new()
    Meta.applyRunBonuses(player, weapon)
    Meta.applyMastery(weapon)

    _G.currentPlayer = player
    _G.currentWeapon = weapon

    enemies = {}
    bullets = {}
    bossCorpses = {}
    clearEnemyBullets()

    _G.currentEnemies = enemies
    _G.currentPlayerBullets = bullets

    currentBoss = nil
    secondBoss = nil
    bossesKilled = 0
    combo = 0
    comboTimer = 0
    slowMoTimer = 0
    arenaEventTimer = 30
    showAchievements = false
    bossCrashTimer = 22
    realityTimer = 38
    realityBreakTimer = 0
    runRecorded = false
    _G.fakeHudTimer = 0

    Loot.clear()

    WaveManager.reset()
    WaveManager.startWave()
end

--------------------------------------------------
-- LOAD
--------------------------------------------------

function love.load()

    Arena.load()
    UI.load()
    Audio.load()
    Settings.load()
    Meta.load()
    Story.load()
    Horror.load()
    Caretaker.load()
    love.mouse.setVisible(false)

    restartGame()
    Audio.setMusicMood("Battle")

    Save.apply(
        Save.read(),
        player,
        weapon
    )

    Menu.onSaveSlot = function(slot)
        saveCurrentRun({slot = slot})
        saveCurrentRun()
    end

    Menu.onLoadSlot = function(slot)
        restartGame()
        Save.apply(
            Save.read(slot),
            player,
            weapon
        )
        saveCurrentRun()
        runRecorded = false
        Stats.runStarted()
    end

    Menu.onDeleteSlot = function(slot)
        Save.reset(slot)
    end

    Menu.onMainMenuSave = function()
        saveCurrentRun({
            dead = player and (player.hp or 1) <= 0
        })
    end

    Menu.onStoryStart = function()
        _G.storyMode = true
        _G.storyChapter = Story.data.currentChapter or 1
        restartGame()
        Audio.setMusicMood("Battle")
    end

    Menu.onHorrorStart = function()
        if not Horror.isActive() then
            Horror.start()
        end
        restartGame()
        Audio.setMusicMood("Memory")
    end

    Settings.onSecretMode = function()
        Caretaker.start()
        Menu.close()
        Audio.setMusicMood("Memory")
    end

    Stats.runStarted()
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function love.update(dt)

    local rawDt = dt

    if Caretaker.isActive() then
        Caretaker.update(rawDt)
        UI.update(rawDt)
        return
    end

    if player
    and player.slowTime
    and player.slowTime > 0 then
        dt = dt * 0.45
    end

    if slowMoTimer > 0 then
        slowMoTimer =
            math.max(0, slowMoTimer - rawDt)

        dt = dt * 0.35
    end

    if (_G.fakeHudTimer or 0) > 0 then
        _G.fakeHudTimer =
            math.max(0, _G.fakeHudTimer - rawDt)
    end

    Creative.update(rawDt, player, weapon)

    if Story.isActive()
    and not Menu.isActive()
    and not Menu.isPaused() then
        Story.update(rawDt)
        UI.update(rawDt)
        Audio.setMusicMood("Menu")
        return
    end

    if Horror.deathActive then
        Horror.updateDeath(rawDt)
        UI.update(rawDt)
        Audio.musicStop()
        return
    end

    if Creative.enabled then
        local cheats = _G.creativeCheats or {}
        local values = _G.creativeValues or {}

        if cheats.slowMotion or cheats.bulletTime then
            dt = dt * 0.35
        end

        dt = dt * (values.timeScale or 1)
    end

    if Menu.isActive()
    or Menu.isPaused() then
        Menu.update(dt)
        UI.update(dt)
        if Horror.isActive() then
            Audio.setMusicMood("Memory")
        else
            Audio.setMusicMood("Menu")
        end
        return
    end

    if GameOver.isActive() then
        GameOver.update(dt)
        UI.update(dt)
        return
    end

    if Shop.isOpen then
        UI.update(dt)
        Particles.update(dt)
        if Horror.isActive() then
            Audio.setMusicMood("Memory")
        else
            Audio.setMusicMood("Menu")
        end
        return
    end

    if Horror.isActive() then
        Audio.setMusicMood("Memory")
    else
        Audio.setMusicMood("Battle")
    end

    if Horror.isActive() then
        dt = Horror.update(dt, player, enemies)
    end

    if comboTimer > 0 then
        comboTimer =
            math.max(0, comboTimer - dt)

        if comboTimer == 0 then
            combo = 0
        end
    end

    arenaEventTimer =
        arenaEventTimer - dt

    realityTimer = realityTimer - rawDt

    if realityTimer <= 0 then
        realityTimer = love.math.random(35, 55)
        realityBreakTimer = 4
        _G.fakeHudTimer = 4
        UI.addNotification("REALITY BREAK")
        Audio.play("glitch", 1)
    end

    if realityBreakTimer > 0 then
        realityBreakTimer =
            math.max(0, realityBreakTimer - rawDt)

        if love.math.random() < 0.08 then
            for _, enemy in ipairs(enemies) do
                enemy.x = math.max(30, math.min(1250, enemy.x + love.math.random(-80, 80)))
                enemy.y = math.max(30, math.min(690, enemy.y + love.math.random(-80, 80)))
            end
        end
    end

    if arenaEventTimer <= 0 then
        arenaEventTimer = 30
        Events.forceRoll(WaveManager.getWave())
    end

    Arena.update(dt)

    player:update(dt)

    weapon:update(dt)

    if (player.drones or 0) > 0 then
        player.droneTimer =
            (player.droneTimer or 0) - dt

        if player.droneTimer <= 0
        and #enemies > 0 then
            player.droneTimer = 0.8

            local target = enemies[1]
            local angle =
                math.atan2(
                    target.y - player.y,
                    target.x - player.x
                )

            local Bullet = require("bullet")
            table.insert(
                bullets,
                Bullet.new(
                    player.x,
                    player.y,
                    angle,
                    math.max(6, weapon.damage * 0.5)
                )
            )
        end
    end

    --------------------------------------------------
    -- SHOOTING
    --------------------------------------------------

    if love.mouse.isDown(1)
    and not Creative.panel then

        weapon:shoot(
            player,
            bullets
        )
    end

    Loot.update(
        dt,
        player,
        weapon
    )

    Particles.update(dt)

    Stats.update(dt)
    UI.update(dt)
    Events.update(dt, player)
    Hazards.update(dt, player)
    Objectives.update(dt, player, enemies)

    WaveManager.update(
        dt,
        enemies,
        spawnEnemy,
        spawnBoss,
        currentBoss ~= nil
        or secondBoss ~= nil
    )

    if currentBoss and not secondBoss then
        bossCrashTimer = bossCrashTimer - dt

        if bossCrashTimer <= 0
        and love.math.random() < 0.35 then
            secondBoss = Boss.new(WaveManager.getWave() + 3, true)
            secondBoss.x = 980
            secondBoss.y = 140
            bossCrashTimer = love.math.random(28, 42)
            UI.addNotification("Boss interruption")
            Audio.play("boss", 1)
        end
    end

    updateEnemyFusion()
    updateBulletPhysics(bullets)
    updateBulletPhysics(enemyBullets)

    --------------------------------------------------
    -- BULLETS
    --------------------------------------------------

    for i = #bullets,1,-1 do

        local bullet =
            bullets[i]

        bullet:update(realityBreakTimer > 0 and dt * 0.08 or dt)

        Objectives.checkBullet(bullet)

        for j = #enemies,1,-1 do

            local enemy =
                enemies[j]

            if bullet:checkCollision(
                enemy
            ) then

                Stats.addDamage(bullet.damage)
                Meta.addWeaponXP(weapon.name, bullet.damage * 0.08, 0, bullet.damage)
            Stats.shotHit()
            Particles.hit(bullet.x, bullet.y)
            Audio.play("hit", 0.35)
            UI.addDamageNumber(
                bullet.x,
                bullet.y,
                bullet.damage,
                bullet.damage >= (weapon.damage or 0) * 1.8
            )

                break
            end
        end

        if currentBoss
        and not bullet.dead
        and bullet:checkCollision(currentBoss) then

            Stats.addDamage(bullet.damage)
            Meta.addWeaponXP(weapon.name, bullet.damage * 0.08, 0, bullet.damage)
            Stats.shotHit()
            Particles.hit(bullet.x, bullet.y)
            Audio.play("hit", 0.35)
            UI.addDamageNumber(
                bullet.x,
                bullet.y,
                bullet.damage,
                bullet.damage >= (weapon.damage or 0) * 1.8
            )
        end

        if secondBoss
        and not bullet.dead
        and bullet:checkCollision(secondBoss) then

            Stats.addDamage(bullet.damage)
            Meta.addWeaponXP(weapon.name, bullet.damage * 0.08, 0, bullet.damage)
            Stats.shotHit()
            Particles.hit(bullet.x, bullet.y)
            Audio.play("hit", 0.35)
            UI.addDamageNumber(
                bullet.x,
                bullet.y,
                bullet.damage,
                bullet.damage >= (weapon.damage or 0) * 1.8
            )
        end

        if bullet.dead then

            table.remove(
                bullets,
                i
            )
        end
    end

    --------------------------------------------------
    -- ENEMIES
    --------------------------------------------------

    for i = #enemies,1,-1 do

        local enemy =
            enemies[i]

        if not Events.is("timefreeze")
        and not ((_G.creativeCheats or {}).freezeEnemies)
        and not ((_G.creativeCheats or {}).disableEnemyAI) then
            enemy:update(
                dt * ((_G.creativeValues or {}).enemySpeed or 1),
                player
            )
        end

        if enemy:isDead() then

            Objectives.onEnemyKilled(enemy)
            Meta.unlockEnemy(enemy)
            Meta.addWeaponXP(weapon.name, 25, 1, 0)

            combo = combo + 1
            comboTimer = 3

            player.kills =
                (player.kills or 0)
                + 1

            Stats.addKill()
            local reward =
                math.floor(
                    5 *
                    Events.getRewardMultiplier() *
                    (1 + math.min(combo, 50) * 0.01) *
                    (1 + Meta.getUpgradeLevel("coinGain") * 0.015)
                )

            Stats.addMoney(reward)
            Stats.setHighestWave(
                WaveManager.getWave()
            )

            player.money =
                (player.money or 0)
                + reward

            UI.addPopup(
                enemy.x,
                enemy.y - 18,
                "+$" .. reward,
                {0.15, 1, 0.48}
            )

            if combo > 0
            and combo % 25 == 0 then
                player.money =
                    player.money + 25

                UI.addNotification(
                    "Kill streak +" ..
                    25 ..
                    " cash"
                )
            end

            if (player.lifesteal or 0) > 0 then
                player:heal(
                    math.max(
                        1,
                        math.floor(player.maxHp * player.lifesteal)
                    )
                )
            end

            if weapon.explosiveKills
            or Events.is("exploding") then
                for _, other in ipairs(enemies) do
                    if other ~= enemy then
                        local dx = other.x - enemy.x
                        local dy = other.y - enemy.y

                        if math.sqrt(dx * dx + dy * dy) < 75 then
                            other:takeDamage(25 + weapon.damage)
                        end
                    end
                end

                UI.shake(5, 0.15)
                Particles.spawn(enemy.x, enemy.y, {1, 0.5, 0}, 30)
            end

            if enemy.behavior == "splitter" then
                table.insert(
                    enemies,
                    Enemy.new(enemy.x - 18, enemy.y)
                )

                enemies[#enemies].hp =
                    math.max(12, math.floor(enemy.maxHp * 0.35))

                enemies[#enemies].maxHp =
                    enemies[#enemies].hp

                enemies[#enemies].radius = 10
                enemies[#enemies].behavior = nil

                table.insert(
                    enemies,
                    Enemy.new(enemy.x + 18, enemy.y)
                )

                enemies[#enemies].hp =
                    math.max(12, math.floor(enemy.maxHp * 0.35))

                enemies[#enemies].maxHp =
                    enemies[#enemies].hp

                enemies[#enemies].radius = 10
                enemies[#enemies].behavior = nil
            end

            Loot.spawn(
                enemy.x,
                enemy.y
            )

            Particles.enemyDeath(
                enemy.x,
                enemy.y
            )

            Audio.play("enemyDeath", 0.65)

            table.remove(
                enemies,
                i
            )
        end
    end

    --------------------------------------------------
    -- BOSS
    --------------------------------------------------

    if currentBoss then

        currentBoss:update(
            dt,
            player,
            enemyBullets
        )

        if currentBoss:isDead() then

            bossesKilled =
                bossesKilled + 1

            player.money =
                player.money +
                currentBoss.reward

            Stats.addBossKill()
            Stats.addMoney(currentBoss.reward)
            Stats.setHighestWave(
                WaveManager.getWave()
            )

            UI.addNotification(
                currentBoss.name ..
                " defeated! +$" ..
                currentBoss.reward
            )
            Audio.play("boss", 1)

            UI.shake(10, 0.35)
            slowMoTimer = 0.8
            Particles.bossDeath(
                currentBoss.x,
                currentBoss.y
            )

            table.insert(
                bossCorpses,
                {
                    x = currentBoss.x,
                    y = currentBoss.y,
                    size = currentBoss.size,
                    timer = 999,
                    volatile = true
                }
            )

            Meta.unlockBoss(currentBoss, true)
            currentBoss = nil
            clearEnemyBullets()

            if not secondBoss then
                _G.musicState = "Victory"
                WaveManager.completeBossWave()
            end
        end
    end

    if not currentBoss
    and not secondBoss
    and not GameOver.isActive() then
        _G.musicState = "Normal"
    end

    if secondBoss then

        secondBoss:update(
            dt,
            player,
            enemyBullets
        )

        if currentBoss then
            currentBoss:takeDamage(dt * 55)
            secondBoss:takeDamage(dt * 50)

            if love.math.random() < 0.04 then
                Particles.spawn(
                    (currentBoss.x + secondBoss.x) / 2,
                    (currentBoss.y + secondBoss.y) / 2,
                    {1, 0.2, 0.7},
                    8
                )
            end
        end

        if secondBoss:isDead() then

            bossesKilled =
                bossesKilled + 1

            player.money =
                player.money +
                secondBoss.reward

            Stats.addBossKill()
            Stats.addMoney(secondBoss.reward)

            UI.addNotification(
                secondBoss.name ..
                " defeated! +$" ..
                secondBoss.reward
            )
            Audio.play("boss", 1)

            UI.shake(10, 0.35)
            Particles.bossDeath(
                secondBoss.x,
                secondBoss.y
            )

            table.insert(
                bossCorpses,
                {
                    x = secondBoss.x,
                    y = secondBoss.y,
                    size = secondBoss.size,
                    timer = 999,
                    volatile = true
                }
            )

            Meta.unlockBoss(secondBoss, true)
            secondBoss = nil
            bossCrashTimer = love.math.random(28, 42)

            if not currentBoss then
                clearEnemyBullets()
                _G.musicState = "Victory"
                WaveManager.completeBossWave()
            end
        end
    end

    for i = #enemyBullets,1,-1 do

        local bullet =
            enemyBullets[i]

        bullet:update(realityBreakTimer > 0 and dt * 0.08 or dt)

        if bullet:checkPlayerCollision(player) then
            UI.shake(4, 0.12)
            Particles.hit(player.x, player.y)
            Audio.play("playerHit", 0.7)
        end

        if bullet.dead then
            table.remove(
                enemyBullets,
                i
            )
        end
    end

    Achievements.update(dt)
    Achievements.check({
        kills = player.kills or 0,
        money = player.money or 0,
        wave = WaveManager.getWave(),
        weaponLevel = weapon.level or 1,
        playerLevel = player.level or 1,
        bosses = bossesKilled
    })

    --------------------------------------------------
    -- GAME OVER
    --------------------------------------------------

    if player.hp <= 0 then
        if not runRecorded then
            runRecorded = true
            Meta.recordRun({
                wave = WaveManager.getWave(),
                kills = player.kills or 0,
                bosses = bossesKilled,
                coins = player.money or 0,
                time = Stats.data.totalPlayTime or 0,
                damageDealt = Stats.data.totalDamage or 0,
                damageTaken = player.damageTaken or 0,
                difficulty = Menu.getDifficultyName()
            })
            saveCurrentRun({dead = true})
        end

        if Horror.isActive() then
            Horror.openDeath({
                wave = WaveManager.getWave(),
                kills = player.kills or 0,
                money = player.money or 0,
                playTime = Stats.data.totalPlayTime or 0
            })
            return
        end

        GameOver.open({

            wave =
                WaveManager.getWave(),

            kills =
                player.kills or 0,

            money =
                player.money or 0,

            playTime =
                Stats.data.totalPlayTime or 0,

            bosses =
                bossesKilled,

            damageDealt =
                Stats.data.totalDamage or 0,

            damageTaken =
                player.damageTaken or 0,

            coinsEarned =
                Stats.data.totalMoneyEarned or player.money or 0
        })
    end
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function love.draw()

    Virtual.begin()

    if Caretaker.isActive() then
        Caretaker.draw()
        if UI.drawCursor then
            UI.drawCursor()
        end
        Virtual.finish()
        return
    end

    Arena.draw()

    if Menu.isActive()
    or Menu.isPaused() then

        Menu.draw()
        Virtual.finish()
        return
    end

    love.graphics.push()
    UI.applyShake()

    for _, enemy in ipairs(enemies) do
        enemy:draw()
    end

    for _, bullet in ipairs(bullets) do
        bullet:draw()
    end

    for _, bullet in ipairs(enemyBullets) do
        bullet:draw()
    end

    for _, corpse in ipairs(bossCorpses) do
        love.graphics.setColor(0.12, 0.08, 0.16, 0.85)
        love.graphics.circle("fill", corpse.x, corpse.y, corpse.size * 0.9)
        love.graphics.setColor(0.7, 0, 1, 0.3)
        love.graphics.circle("line", corpse.x, corpse.y, corpse.size)
    end

    if currentBoss then
        currentBoss:draw()
    end

    if secondBoss then
        secondBoss:draw()
    end

    player:draw()

    Loot.draw()

    Particles.draw()

    Events.drawWorld()
    Hazards.draw()
    Objectives.draw()
    Horror.drawWorld()

    love.graphics.pop()

    Events.drawOverlay(player)
    Horror.drawOverlay(player)

    if realityBreakTimer > 0 then
        love.graphics.setColor(0.2, 0, 0.45, 0.22)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)

        love.graphics.setColor(0, 1, 1, 0.28)
        for i = 1, 10 do
            local y =
                (love.timer.getTime() * 180 + i * 83) % 720
            love.graphics.rectangle("fill", 0, y, 1280, 2)
        end

        love.graphics.setColor(1, 0, 0, 0.35)
        love.graphics.print("REALITY BREAK", 560 + love.math.random(-8, 8), 330)
    end

    UI.draw(
        player,
        weapon,
        enemies,
        WaveManager.getWave(),
        player.kills or 0,
        player.money or 0,
        combo,
        currentBoss or secondBoss
    )

    if Creative.enabled
    and _G.creativeCheats then
        local cheats = _G.creativeCheats

        if cheats.showHitboxes
        or cheats.showCollisionBoxes then
            love.graphics.setColor(0.1, 1, 0.28, 0.55)
            love.graphics.circle("line", player.x, player.y, 16)

            for _, enemy in ipairs(enemies) do
                love.graphics.setColor(1, 0.2, 0.25, 0.5)
                love.graphics.circle("line", enemy.x, enemy.y, enemy.radius or 16)
            end

            for _, bullet in ipairs(bullets) do
                love.graphics.setColor(1, 1, 0.1, 0.45)
                love.graphics.circle("line", bullet.x, bullet.y, bullet.radius or 4)
            end
        end

        if cheats.showDamageCalculations then
            love.graphics.setColor(0.7, 1, 0.75)
            love.graphics.print(
                "DMG x" .. string.format("%.2f", (_G.creativeValues or {}).damage or 1) ..
                " | ENEMY SPEED x" .. string.format("%.2f", (_G.creativeValues or {}).enemySpeed or 1),
                24,
                86
            )
        end
    end

    if Creative.enabled
    and (Creative.panel or (Creative.openAmount or 0) > 0.01) then
        Creative.draw(player, weapon, WaveManager.getWave())

        if UI.drawCursor then
            UI.drawCursor()
        end
    end

    WaveManager.draw()

    Shop.draw(player)

    if Shop.isOpen then
        UI.drawNotifications()
    end

    if showAchievements then
        love.graphics.setColor(0,0,0,0.92)
        love.graphics.rectangle("fill",0,0,1280,720)
        Achievements.draw()
    end

    GameOver.draw()

    if Horror.deathActive then
        Horror.drawOverlay(player)
        if UI.drawCursor then
            UI.drawCursor()
        end
    end

    if Story.isActive()
    and not Menu.isActive()
    and not Menu.isPaused() then
        Story.draw()
        if UI.drawCursor then
            UI.drawCursor()
        end
    end

    if GameOver.isActive()
    and UI.drawCursor then
        UI.drawCursor()
    end

    Virtual.finish()
end

--------------------------------------------------
-- INPUT
--------------------------------------------------

function love.keypressed(key)

    if key == "f11" then
        love.window.setFullscreen(
            not love.window.getFullscreen()
        )

        return
    end

    if Caretaker.isActive() then
        Caretaker.keypressed(key)
        return
    end

    if key == "tab"
    and not (Creative.enabled and Creative.panel)
    and not Menu.isActive()
    and not Menu.isPaused() then
        showAchievements = not showAchievements
        return
    end

    if Creative.keypressed(
        key,
        player,
        weapon,
        {
            spawnBoss = spawnBoss,
            completeWave = forceCompleteWave,
            killEnemies = killAllEnemies
        }
    ) then
        return
    end

    local horrorResult =
        Horror.keypressed(key)

    if horrorResult == "start" then
        restartGame()
        Audio.setMusicMood("Memory")
        return
    elseif horrorResult == "back" then
        Menu.open()
        return
    elseif horrorResult == "menu" then
        restartGame()
        Menu.open()
        return
    elseif horrorResult == true then
        return
    end

    if Story.isActive()
    and not Menu.isActive()
    and not Menu.isPaused() then
        local result =
            Story.keypressed(key)

        if result == "start" then
            _G.storyMode = true
            _G.storyChapter = Story.data.currentChapter or 1
            restartGame()
        elseif result == "back" then
            Menu.open()
        end

        return
    end

    if Menu.isActive()
    or Menu.isPaused() then

        Menu.keypressed(key)

        return
    end

    local result =
        GameOver.keypressed(key)

    if result == "restart" then
        restartGame()
        return
    end

    if result == "menu" then
        Menu.open()
        return
    end

    if GameOver.isActive() then
        return
    end

    if Shop.isOpen then
        Shop.keypressed(
            key,
            player,
            continueAfterShop
        )
        return
    end

    if key == "escape" then
        Menu.togglePause()
        return
    end

    if key == "r"
    and weapon
    and weapon.reload
    and weapon:reload() then
        return
    end

    if player.keypressed then
        player:keypressed(key)
    end

    if key == "f5" then

        Save.write(
            player,
            weapon
        )
    end
end

function love.mousepressed(x, y, button)

    if Caretaker.isActive() then
        local mx, my = Virtual.getMousePosition()
        Caretaker.mousepressed(mx, my, button)
        return
    end

    local horrorResult =
        Horror.mousepressed(x, y, button)

    if horrorResult == "start" then
        restartGame()
        Audio.setMusicMood("Memory")
        return
    elseif horrorResult == "back" then
        Menu.open()
        return
    elseif horrorResult == true then
        return
    end

    if Story.isActive()
    and not Menu.isActive()
    and not Menu.isPaused() then
        local result =
            Story.mousepressed(x, y, button)

        if result == "start" then
            _G.storyMode = true
            _G.storyChapter = Story.data.currentChapter or 1
            restartGame()
        elseif result == "back" then
            Menu.open()
        end

        return
    end

    if GameOver.isActive() then
        if GameOver.mousepressed then
            local result =
                GameOver.mousepressed(x, y, button)

            if result == "restart" then
                restartGame()
            elseif result == "menu" then
                Menu.open()
            end
        end

        return
    end

    if Menu.isActive()
    or Menu.isPaused() then
        if Menu.mousepressed
        and Menu.mousepressed(x, y, button) then
            return
        end
    end

    if Creative.mousepressed
    and Creative.mousepressed(
        x,
        y,
        button,
        player,
        weapon,
        {
            spawnBoss = spawnBoss,
            completeWave = forceCompleteWave,
            killEnemies = killAllEnemies
        }
    ) then
        return
    end

    if Shop.isOpen then
        if Shop.mousepressed then
            Shop.mousepressed(
                x,
                y,
                button,
                player,
                continueAfterShop
            )
        end

        return
    end
end

--------------------------------------------------
-- QUIT
--------------------------------------------------

function love.quit()

    if player
    and not runRecorded
    and not Menu.isActive() then
        Meta.recordRun({
            wave = WaveManager.getWave(),
            kills = player.kills or 0,
            bosses = bossesKilled,
            coins = player.money or 0,
            time = Stats.data.totalPlayTime or 0,
            damageDealt = Stats.data.totalDamage or 0,
            damageTaken = player.damageTaken or 0,
            difficulty = Menu.getDifficultyName()
        })
    end

    Save.write(
        player,
        weapon
    )
end
