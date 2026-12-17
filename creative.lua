local Creative = {}

Creative.enabled = false
Creative.panel = false
Creative.message = ""
Creative.messageTimer = 0
Creative.matrix = {}

local chars = "01ABCDEFGHIJKLMNOPQRSTUVWXYZ#$%&<>[]{}"

local function notify(text)
    Creative.message = text
    Creative.messageTimer = 2

    local ok, UI =
        pcall(require, "ui")

    if ok then
        UI.addNotification(text)
    end
end

function Creative.update(dt, player)
    if Creative.messageTimer > 0 then
        Creative.messageTimer =
            math.max(0, Creative.messageTimer - dt)
    end

    if Creative.enabled
    and player then
        player.hp = math.max(player.hp, 1)
    end

    if Creative.enabled
    and Creative.panel then
        while #Creative.matrix < 46 do
            local index = love.math.random(1, #chars)
            table.insert(Creative.matrix, {
                x = love.math.random(936, 1236),
                y = love.math.random(-260, -12),
                speed = love.math.random(42, 145),
                alpha = love.math.random() * 0.45 + 0.35,
                text = chars:sub(index, index)
            })
        end

        for i = #Creative.matrix, 1, -1 do
            local drop = Creative.matrix[i]
            drop.y = drop.y + drop.speed * dt
            drop.alpha = math.max(0, drop.alpha - dt * 0.08)

            if drop.y > 396 then
                table.remove(Creative.matrix, i)
            elseif love.math.random() < 0.08 then
                local a = love.math.random(1, #chars)
                drop.text = chars:sub(a, a)
            end
        end
    else
        Creative.matrix = {}
    end
end

function Creative.keypressed(key, player, weapon, helpers)
    if key == "f2" then
        Creative.enabled = not Creative.enabled
        Creative.panel = Creative.enabled
        notify(Creative.enabled and "Creative mode ON" or "Creative mode OFF")
        return true
    end

    if not Creative.enabled then
        return false
    end

    if key == "h" then
        Creative.panel = not Creative.panel
        return true
    elseif key == "1" then
        weapon:setType("Revolver")
        notify("Weapon: Revolver")
        return true
    elseif key == "2" then
        weapon:setType("Burst Rifle")
        notify("Weapon: Burst Rifle")
        return true
    elseif key == "3" then
        weapon:setType("LMG")
        notify("Weapon: LMG")
        return true
    elseif key == "4" then
        weapon:setType("Rocket Launcher")
        notify("Weapon: Rocket Launcher")
        return true
    elseif key == "5" then
        weapon:setType("Flamethrower")
        notify("Weapon: Flamethrower")
        return true
    elseif key == "6" then
        weapon:setType("Plasma Cannon")
        notify("Weapon: Plasma Cannon")
        return true
    elseif key == "7" then
        weapon:setType("Laser Beam")
        notify("Weapon: Laser Beam")
        return true
    elseif key == "8" then
        weapon:setType("Minigun")
        notify("Weapon: Minigun")
        return true
    elseif key == "9" then
        weapon:setType("Black Hole Gun")
        notify("Weapon: Black Hole Gun")
        return true
    elseif key == "0" then
        weapon:corrupt()
        notify("Weapon corrupted")
        return true
    elseif key == "kp+" or key == "=" then
        player.money = (player.money or 0) + 1000
        notify("+$1000")
        return true
    elseif key == "kp*" or key == "backspace" then
        player.hp = player.maxHp
        notify("Full heal")
        return true
    elseif key == "b" and helpers and helpers.spawnBoss then
        helpers.spawnBoss(true)
        notify("Boss spawned")
        return true
    elseif key == "n" and helpers and helpers.completeWave then
        helpers.completeWave()
        notify("Wave skipped")
        return true
    elseif key == "k" and helpers and helpers.killEnemies then
        helpers.killEnemies()
        notify("Enemies deleted")
        return true
    end

    return false
end

function Creative.draw(player, weapon, wave)
    if not Creative.enabled then
        return
    end

    local x, y, w, h = 930, 78, 320, 330

    love.graphics.setColor(0, 0.04, 0.015, 0.84)
    love.graphics.rectangle("fill", x, y, w, h, 6, 6)

    love.graphics.setColor(0, 1, 0.25, 0.08)
    love.graphics.rectangle("fill", x, y, w, h, 6, 6)

    for _, drop in ipairs(Creative.matrix) do
        love.graphics.setColor(0.05, 1, 0.25, drop.alpha)
        love.graphics.print(drop.text, drop.x, drop.y)
    end

    love.graphics.setColor(0.05, 1, 0.25, 0.85)
    love.graphics.rectangle("line", x, y, w, h, 6, 6)
    love.graphics.line(x, y + 18, x, y, x + 18, y)
    love.graphics.line(x + w - 18, y, x + w, y, x + w, y + 18)
    love.graphics.line(x, y + h - 18, x, y + h, x + 18, y + h)
    love.graphics.line(x + w - 18, y + h, x + w, y + h, x + w, y + h - 18)

    for i = 1, 9 do
        love.graphics.setColor(0, 1, 0.25, 0.05)
        love.graphics.line(x, y + i * 34, x + w, y + i * 34)
    end

    love.graphics.setColor(0.55, 1, 0.65)
    love.graphics.print("ROOT://CREATIVE_TERMINAL", x + 20, y + 18)
    love.graphics.setColor(0.08, 1, 0.25)
    love.graphics.print("F2 TOGGLE  |  H HIDE", x + 20, y + 44)
    love.graphics.print("> wave ........ " .. wave, x + 20, y + 78)
    love.graphics.print("> hp .......... " .. math.floor(player.hp) .. "/" .. player.maxHp, x + 20, y + 102)
    love.graphics.print("> credits ..... $" .. player.money, x + 20, y + 126)
    love.graphics.print("> weapon ...... " .. weapon.name, x + 20, y + 150)
    love.graphics.print("[1-9] inject weapon", x + 20, y + 196)
    love.graphics.print("[0] corrupt current gun", x + 20, y + 220)
    love.graphics.print("[=] add credits    [BACK] heal", x + 20, y + 244)
    love.graphics.print("[B] boss  [N] next wave  [K] purge", x + 20, y + 268)
    love.graphics.setColor(0.02, 1, 0.18, 0.35 + math.sin(love.timer.getTime() * 7) * 0.2)
    love.graphics.rectangle("fill", x + 20, y + 302, 280, 10)

    if Creative.messageTimer > 0 then
        love.graphics.setColor(0.7, 1, 0.75)
        love.graphics.print(">> " .. Creative.message, x + 20, y + 318)
    end

    love.graphics.setColor(1, 1, 1)
end

Creative.openAmount = Creative.openAmount or 0
Creative.tabIndex = Creative.tabIndex or 1
Creative.selected = Creative.selected or 1
Creative.scroll = Creative.scroll or 0
Creative.search = Creative.search or ""
Creative.searchFocused = false
Creative.draggingSlider = nil
Creative.favorites = Creative.favorites or {god = true, infiniteHealth = true, infiniteAmmo = true}
Creative.cheats = Creative.cheats or {
    god = false,
    infiniteHealth = false,
    infiniteDash = false,
    infiniteStamina = false,
    infiniteAmmo = false,
    oneShotKill = false,
    flyMode = false,
    freeCamera = false,
    unlockWeapons = false,
    maxWeaponLevel = false,
    infiniteWeaponXP = false,
    enableEveryUpgrade = false,
    freezeEnemies = false,
    slowMotion = false,
    speedEnemies = false,
    disableEnemyAI = false,
    forceNextBoss = false,
    infiniteShopRefreshes = false,
    endlessMode = false,
    showHitboxes = false,
    showEnemyPaths = false,
    showFPS = false,
    showMemory = false,
    showCollisionBoxes = false,
    showDamageCalculations = false,
    bulletTrails = true,
    bloom = true,
    screenShake = true,
    giantPlayer = false,
    tinyPlayer = false,
    giantEnemies = false,
    tinyEnemies = false,
    rainbowBullets = false,
    randomEnemyColors = false,
    matrixMode = false,
    discoMode = false,
    lowGravity = false,
    highGravity = false,
    bulletTime = false
}

Creative.values = Creative.values or {
    playerSpeed = 1,
    fireRate = 1,
    damage = 1,
    maxHp = 1,
    bulletSize = 1,
    bulletSpeed = 1,
    enemySpeed = 1,
    hpMultiplier = 1,
    coinMultiplier = 1,
    xpMultiplier = 1,
    timeScale = 1
}

local toolkitTabs = {
    {name = "PLAYER", icon = "@", color = {0.05, 1, 0.28}},
    {name = "WEAPONS", icon = "/", color = {0.25, 1, 0.55}},
    {name = "ENEMIES", icon = "!", color = {1, 0.25, 0.32}},
    {name = "WORLD", icon = "#", color = {0.2, 0.85, 1}},
    {name = "VISUALS", icon = "*", color = {0.8, 0.35, 1}},
    {name = "FUN", icon = "?", color = {1, 0.85, 0.2}}
}

local cheatDefinitions = {
    PLAYER = {
        {id = "god", name = "God Mode", type = "toggle", tip = "Prevents death and keeps HP above zero."},
        {id = "infiniteHealth", name = "Infinite Health", type = "toggle", tip = "Locks HP to max every frame."},
        {id = "infiniteDash", name = "Infinite Dash", type = "toggle", tip = "Dash cooldown is constantly cleared."},
        {id = "infiniteStamina", name = "Infinite Stamina", type = "toggle", tip = "Reserved stamina hook for future movement systems."},
        {id = "infiniteAmmo", name = "Infinite Ammo", type = "toggle", tip = "Keeps ammo-like weapon resources full when present."},
        {id = "oneShotKill", name = "One Shot Kill", type = "toggle", tip = "Boosts weapon damage extremely high."},
        {id = "flyMode", name = "Fly Mode", type = "toggle", tip = "Player ignores most gravity style modifiers."},
        {id = "freeCamera", name = "Free Camera", type = "toggle", tip = "Camera hook for testing arenas."},
        {id = "playerSpeed", name = "Adjust Player Speed", type = "slider", min = 0.25, max = 4, tip = "Instantly scales movement speed."},
        {id = "fireRate", name = "Adjust Fire Rate", type = "slider", min = 0.25, max = 4, tip = "Higher values make weapons fire faster."},
        {id = "damage", name = "Adjust Damage", type = "slider", min = 0.25, max = 8, tip = "Scales outgoing weapon damage."},
        {id = "maxHp", name = "Adjust Max HP", type = "slider", min = 0.25, max = 5, tip = "Scales max HP for testing survivability."},
        {id = "bulletSize", name = "Adjust Bullet Size", type = "slider", min = 0.5, max = 4, tip = "Hook for larger projectile visuals."},
        {id = "bulletSpeed", name = "Adjust Bullet Speed", type = "slider", min = 0.25, max = 4, tip = "Scales projectile speed on the current weapon."}
    },
    WEAPONS = {
        {id = "unlockWeapons", name = "Unlock Every Weapon", type = "toggle", tip = "Marks all weapon test options available."},
        {id = "spawnWeapon", name = "Spawn Any Weapon", type = "action", tip = "Cycles to a random weapon immediately."},
        {id = "maxWeaponLevel", name = "Max Weapon Level", type = "action", tip = "Sets current weapon to level 10."},
        {id = "infiniteWeaponXP", name = "Infinite Weapon XP", type = "toggle", tip = "Keeps weapon XP hooks filled when present."},
        {id = "changeWeapon", name = "Change Current Weapon", type = "action", tip = "Cycles to the next weapon."},
        {id = "enableEveryUpgrade", name = "Enable Every Upgrade", type = "toggle", tip = "Enables common weapon perk flags on the current gun."}
    },
    ENEMIES = {
        {id = "spawnEnemy", name = "Spawn Any Enemy", type = "action", tip = "Spawns a test enemy near the edge."},
        {id = "spawnMiniBoss", name = "Spawn Mini Boss", type = "action", tip = "Creates a miniboss encounter."},
        {id = "spawnBoss", name = "Spawn Boss", type = "action", tip = "Creates a major boss encounter."},
        {id = "killAllEnemies", name = "Kill All Enemies", type = "action", tip = "Deletes all active enemies."},
        {id = "freezeEnemies", name = "Freeze All Enemies", type = "toggle", tip = "Stops enemy updates when connected."},
        {id = "slowMotion", name = "Slow Motion", type = "toggle", tip = "Reduces combat speed for testing."},
        {id = "enemySpeed", name = "Speed Up Enemies", type = "slider", min = 0.25, max = 4, tip = "Scales enemy speed hooks."},
        {id = "disableEnemyAI", name = "Disable Enemy AI", type = "toggle", tip = "Pauses AI behavior hooks."},
        {id = "forceNextBoss", name = "Force Next Boss", type = "toggle", tip = "Marks the next wave as a boss test."}
    },
    WORLD = {
        {id = "skipWave", name = "Skip Wave", type = "action", tip = "Completes the current wave."},
        {id = "setWave", name = "Set Wave Number", type = "action", tip = "Bumps wave forward by one test step."},
        {id = "giveCoins", name = "Give Coins", type = "action", tip = "Adds 1000 coins."},
        {id = "givePermanent", name = "Give Permanent Currency", type = "action", tip = "Adds permanent-currency hooks if present."},
        {id = "completeObjective", name = "Complete Current Objective", type = "action", tip = "Calls objective completion hooks where available."},
        {id = "unlockCodex", name = "Unlock Every Codex Entry", type = "action", tip = "Marks codex hooks for unlocked testing."},
        {id = "unlockAchievements", name = "Unlock Every Achievement", type = "action", tip = "Marks achievement hooks for testing."},
        {id = "infiniteShopRefreshes", name = "Toggle Infinite Shop Refreshes", type = "toggle", tip = "Shop reroll testing flag."},
        {id = "endlessMode", name = "Toggle Endless Mode", type = "toggle", tip = "Endless wave testing flag."},
        {id = "coinMultiplier", name = "Coin Multiplier", type = "slider", min = 0.25, max = 10, tip = "Reward scaling hook."},
        {id = "xpMultiplier", name = "XP Multiplier", type = "slider", min = 0.25, max = 10, tip = "XP scaling hook."}
    },
    VISUALS = {
        {id = "showHitboxes", name = "Toggle Hitboxes", type = "toggle", tip = "Draws simple collision circles."},
        {id = "showEnemyPaths", name = "Show Enemy Paths", type = "toggle", tip = "Path-debug display hook."},
        {id = "showFPS", name = "Show FPS", type = "toggle", tip = "Forces debug FPS display flag."},
        {id = "showMemory", name = "Show Memory Usage", type = "toggle", tip = "Shows Lua memory usage in the panel."},
        {id = "showCollisionBoxes", name = "Show Collision Boxes", type = "toggle", tip = "Draws debug collision boxes."},
        {id = "showDamageCalculations", name = "Show Damage Calculations", type = "toggle", tip = "Displays current damage multipliers."},
        {id = "bulletTrails", name = "Toggle Bullet Trails", type = "toggle", tip = "Trail display hook."},
        {id = "bloom", name = "Toggle Bloom", type = "toggle", tip = "Glow display hook."},
        {id = "screenShake", name = "Toggle Screen Shake", type = "toggle", tip = "Debug screen shake toggle."}
    },
    FUN = {
        {id = "giantPlayer", name = "Giant Player", type = "toggle", tip = "Marks player scale as huge for debug draw hooks."},
        {id = "tinyPlayer", name = "Tiny Player", type = "toggle", tip = "Marks player scale as tiny for debug draw hooks."},
        {id = "giantEnemies", name = "Giant Enemies", type = "toggle", tip = "Enlarges active enemies."},
        {id = "tinyEnemies", name = "Tiny Enemies", type = "toggle", tip = "Shrinks active enemies."},
        {id = "rainbowBullets", name = "Rainbow Bullets", type = "toggle", tip = "Bullet color debug flag."},
        {id = "randomEnemyColors", name = "Random Enemy Colors", type = "toggle", tip = "Assigns random enemy colors."},
        {id = "matrixMode", name = "Matrix Mode", type = "toggle", tip = "Adds stronger matrix overlay energy."},
        {id = "discoMode", name = "Disco Mode", type = "toggle", tip = "Color cycling test mode."},
        {id = "lowGravity", name = "Low Gravity", type = "toggle", tip = "World gravity test flag."},
        {id = "highGravity", name = "High Gravity", type = "toggle", tip = "Heavy world gravity test flag."},
        {id = "bulletTime", name = "Bullet Time", type = "toggle", tip = "Slows time with a visual test flag."},
        {id = "timeScale", name = "Time Scale", type = "slider", min = 0.1, max = 2, tip = "Global test time scale hook."}
    }
}

local function vMouse()
    local ok, Virtual = pcall(require, "virtual")
    if ok then return Virtual.getMousePosition() end
    return love.mouse.getPosition()
end

local function activeToolkitTab()
    return toolkitTabs[Creative.tabIndex] or toolkitTabs[1]
end

local function definitionsForTab()
    return cheatDefinitions[activeToolkitTab().name] or {}
end

local function filteredCheats()
    local query = string.lower(Creative.search or "")
    local list = {}

    for _, cheat in ipairs(definitionsForTab()) do
        local name = string.lower(cheat.name or cheat.id)
        local tip = string.lower(cheat.tip or "")
        if query == "" or name:find(query, 1, true) or tip:find(query, 1, true) then
            table.insert(list, cheat)
        end
    end

    table.sort(list, function(a, b)
        if Creative.favorites[a.id] ~= Creative.favorites[b.id] then
            return Creative.favorites[a.id] == true
        end
        return (a.name or a.id) < (b.name or b.id)
    end)

    return list
end

local function setToolkitMessage(text)
    notify(text)
end

local function applyCheatEffects(player, weapon)
    if not player then return end

    player.creativeBaseSpeed = player.creativeBaseSpeed or player.speed or 250
    player.creativeBaseMaxHp = player.creativeBaseMaxHp or player.maxHp or 100

    player.speed = player.creativeBaseSpeed * (Creative.values.playerSpeed or 1)
    player.maxHp = math.max(1, math.floor(player.creativeBaseMaxHp * (Creative.values.maxHp or 1)))

    if Creative.cheats.god or Creative.cheats.infiniteHealth then
        player.hp = player.maxHp
    elseif Creative.cheats.god and player.hp <= 0 then
        player.hp = 1
    end

    if Creative.cheats.infiniteDash then
        player.dashCooldownTimer = 0
    end

    if weapon then
        weapon.creativeBaseDamage = weapon.creativeBaseDamage or weapon.damage or 10
        weapon.creativeBaseFireRate = weapon.creativeBaseFireRate or weapon.fireRate or 0.25
        weapon.creativeBaseBulletSpeed = weapon.creativeBaseBulletSpeed or weapon.bulletSpeed or 700

        local damageScale = Creative.cheats.oneShotKill and 999 or (Creative.values.damage or 1)
        weapon.damage = weapon.creativeBaseDamage * damageScale
        weapon.fireRate = math.max(0.015, weapon.creativeBaseFireRate / math.max(0.1, Creative.values.fireRate or 1))
        weapon.bulletSpeed = weapon.creativeBaseBulletSpeed * (Creative.values.bulletSpeed or 1)

        if Creative.cheats.infiniteAmmo then
            weapon.ammo = weapon.maxAmmo or weapon.ammo
            weapon.clip = weapon.maxClip or weapon.clip
            weapon.heat = math.min(weapon.heat or 0, 80)
        end

        if Creative.cheats.enableEveryUpgrade then
            weapon.ricochet = math.max(weapon.ricochet or 0, 2)
            weapon.pierce = math.max(weapon.pierce or 0, 2)
            weapon.critChance = math.max(weapon.critChance or 0, 0.25)
        end
    end

    local enemies = _G.currentEnemies or {}
    for _, enemy in ipairs(enemies) do
        enemy.creativeBaseRadius = enemy.creativeBaseRadius or enemy.radius or 16

        if Creative.cheats.giantEnemies then
            enemy.radius = enemy.creativeBaseRadius * 1.8
        elseif Creative.cheats.tinyEnemies then
            enemy.radius = enemy.creativeBaseRadius * 0.55
        else
            enemy.radius = enemy.creativeBaseRadius
        end

        if Creative.cheats.randomEnemyColors and not enemy.creativeColor then
            enemy.creativeColor = {love.math.random(), love.math.random(), love.math.random()}
        end
    end

    _G.creativeCheats = Creative.cheats
    _G.creativeValues = Creative.values
end

local function cycleWeapon(weapon)
    if not weapon then return end
    local Weapon = require("weapon")
    local names = Weapon.Names or {}
    local current = 1
    for i, name in ipairs(names) do
        if name == weapon.name then current = i break end
    end
    weapon:setType(names[current % #names + 1] or "Revolver")
end

local function runAction(id, player, weapon, helpers)
    helpers = helpers or Creative.helpers or {}

    if id == "spawnWeapon" and weapon then
        local Weapon = require("weapon")
        weapon:setType(Weapon.randomName())
    elseif id == "maxWeaponLevel" and weapon then
        weapon.level = 10
        weapon.damage = math.max(weapon.damage or 10, 60)
        weapon.projectiles = math.max(weapon.projectiles or 1, 3)
    elseif id == "changeWeapon" then
        cycleWeapon(weapon)
    elseif id == "spawnEnemy" then
        local Enemy = require("enemy")
        _G.currentEnemies = _G.currentEnemies or {}
        table.insert(_G.currentEnemies, Enemy.new(80, 360))
    elseif id == "spawnMiniBoss" and helpers.spawnBoss then
        helpers.spawnBoss(false)
    elseif id == "spawnBoss" and helpers.spawnBoss then
        helpers.spawnBoss(true)
    elseif id == "killAllEnemies" and helpers.killEnemies then
        helpers.killEnemies()
    elseif id == "skipWave" and helpers.completeWave then
        helpers.completeWave()
    elseif id == "setWave" then
        local ok, WaveManager = pcall(require, "wave_manager")
        if ok and WaveManager.wave then WaveManager.wave = WaveManager.wave + 1 end
    elseif id == "giveCoins" and player then
        player.money = (player.money or 0) + 1000
    elseif id == "givePermanent" and player then
        player.permanentCurrency = (player.permanentCurrency or 0) + 25
    elseif id == "completeObjective" then
        local ok, Objectives = pcall(require, "objectives")
        if ok and Objectives.complete then Objectives.complete() end
    elseif id == "unlockCodex" then
        _G.creativeCodexUnlocked = true
    elseif id == "unlockAchievements" then
        _G.creativeAchievementsUnlocked = true
    end

    setToolkitMessage((id:gsub("^%l", string.upper)) .. " applied")
end

local function toggleCheat(id)
    Creative.cheats[id] = not Creative.cheats[id]

    if id == "lowGravity" and Creative.cheats[id] then
        Creative.cheats.highGravity = false
    elseif id == "highGravity" and Creative.cheats[id] then
        Creative.cheats.lowGravity = false
    elseif id == "giantPlayer" and Creative.cheats[id] then
        Creative.cheats.tinyPlayer = false
    elseif id == "tinyPlayer" and Creative.cheats[id] then
        Creative.cheats.giantPlayer = false
    elseif id == "giantEnemies" and Creative.cheats[id] then
        Creative.cheats.tinyEnemies = false
    elseif id == "tinyEnemies" and Creative.cheats[id] then
        Creative.cheats.giantEnemies = false
    end

    setToolkitMessage((Creative.cheats[id] and "Enabled " or "Disabled ") .. id)
end

local oldCreativeUpdate = Creative.update
function Creative.update(dt, player, weapon)
    if oldCreativeUpdate then
        oldCreativeUpdate(dt, player)
    end

    local target = (Creative.panel and Creative.enabled) and 1 or 0
    Creative.openAmount = Creative.openAmount + (target - Creative.openAmount) * math.min(1, dt * 10)

    if Creative.enabled then
        applyCheatEffects(player, weapon)
    end

    if Creative.draggingSlider then
        if love.mouse.isDown(1) then
            local mx = vMouse()
            local cheat = Creative.draggingSlider.cheat
            local pct = math.max(0, math.min(1, (mx - Creative.draggingSlider.x) / Creative.draggingSlider.w))
            Creative.values[cheat.id] = math.floor((cheat.min + (cheat.max - cheat.min) * pct) * 100 + 0.5) / 100
        else
            Creative.draggingSlider = nil
        end
    end
end

function Creative.keypressed(key, player, weapon, helpers)
    Creative.helpers = helpers or Creative.helpers

    if key == "f2" then
        Creative.enabled = not Creative.enabled
        if not Creative.enabled then Creative.panel = false end
        setToolkitMessage(Creative.enabled and "Creative Mode enabled" or "Creative Mode disabled")
        return true
    end

    if key == "f3" then
        if Creative.enabled then
            Creative.panel = not Creative.panel
            setToolkitMessage(Creative.panel and "Toolkit opened" or "Toolkit closed")
        else
            setToolkitMessage("Enable Creative Mode with F2 first")
        end
        return true
    end

    if not Creative.enabled or not Creative.panel then
        return false
    end

    local list = filteredCheats()

    if Creative.searchFocused then
        if key == "escape" then
            Creative.searchFocused = false
        elseif key == "backspace" then
            Creative.search = string.sub(Creative.search or "", 1, -2)
        elseif key == "space" then
            Creative.search = (Creative.search or "") .. " "
        elseif #key == 1 then
            Creative.search = (Creative.search or "") .. key
        end
        return true
    end

    if key == "escape" then
        Creative.panel = false
    elseif key == "tab" then
        Creative.tabIndex = Creative.tabIndex % #toolkitTabs + 1
        Creative.selected = 1
        Creative.scroll = 0
    elseif key == "/" then
        Creative.searchFocused = true
    elseif key == "up" then
        Creative.selected = math.max(1, Creative.selected - 1)
    elseif key == "down" then
        Creative.selected = math.min(#list, Creative.selected + 1)
    elseif key == "return" or key == "kpenter" or key == "right" then
        local cheat = list[Creative.selected]
        if cheat then
            if cheat.type == "toggle" then
                toggleCheat(cheat.id)
            elseif cheat.type == "action" then
                runAction(cheat.id, player, weapon, helpers)
            end
        end
    elseif key == "f" then
        local cheat = list[Creative.selected]
        if cheat then
            Creative.favorites[cheat.id] = not Creative.favorites[cheat.id]
        end
    end

    if Creative.selected <= Creative.scroll then
        Creative.scroll = math.max(0, Creative.selected - 1)
    elseif Creative.selected > Creative.scroll + 9 then
        Creative.scroll = Creative.selected - 9
    end

    return true
end

function Creative.mousepressed(x, y, button, player, weapon, helpers)
    if button ~= 1 or not Creative.enabled or not Creative.panel then
        return false
    end

    Creative.helpers = helpers or Creative.helpers
    local mx, my = vMouse()
    local panelX = 130 + (1 - Creative.openAmount) * 980
    local panelY = 72
    local panelW = 1020
    local tabW = 165
    local contentX = panelX + tabW + 22
    Creative.searchFocused = false

    if mx >= panelX + panelW - 94 and mx <= panelX + panelW - 24 and my >= panelY + 18 and my <= panelY + 48 then
        Creative.panel = false
        return true
    end

    for i, tab in ipairs(toolkitTabs) do
        local ty = panelY + 92 + (i - 1) * 58
        if mx >= panelX + 18 and mx <= panelX + tabW - 12 and my >= ty and my <= ty + 42 then
            Creative.tabIndex = i
            Creative.selected = 1
            Creative.scroll = 0
            return true
        end
    end

    if mx >= contentX + 368 and mx <= contentX + 690 and my >= panelY + 82 and my <= panelY + 116 then
        Creative.searchFocused = true
        return true
    end

    local list = filteredCheats()
    local rowX = contentX + 18
    local rowY = panelY + 132

    for slot = 1, 9 do
        local index = slot + Creative.scroll
        local cheat = list[index]
        local ry = rowY + (slot - 1) * 45
        if cheat and mx >= rowX and mx <= rowX + 748 and my >= ry and my <= ry + 38 then
            Creative.selected = index

            if mx >= rowX + 12 and mx <= rowX + 34 then
                Creative.favorites[cheat.id] = not Creative.favorites[cheat.id]
            elseif cheat.type == "toggle" then
                toggleCheat(cheat.id)
            elseif cheat.type == "action" then
                runAction(cheat.id, player, weapon, helpers)
            elseif cheat.type == "slider" then
                local sx = rowX + 506
                local sw = 160
                local pct = math.max(0, math.min(1, (mx - sx) / sw))
                Creative.values[cheat.id] = math.floor((cheat.min + (cheat.max - cheat.min) * pct) * 100 + 0.5) / 100
                Creative.draggingSlider = {cheat = cheat, x = sx, w = sw}
            end
            return true
        end
    end

    return true
end

function Creative.draw(player, weapon, wave)
    if not Creative.enabled and Creative.openAmount <= 0.01 then
        return
    end

    local amount = Creative.openAmount or 0
    local x, y, w, h = 130 + (1 - amount) * 980, 72, 1020, 590
    local tab = activeToolkitTab()
    local accent = tab.color
    local list = filteredCheats()
    local mx, my = vMouse()
    local hoverTip = nil

    love.graphics.setColor(0, 0.035, 0.015, 0.9 * amount)
    love.graphics.rectangle("fill", x, y, w, h, 8, 8)
    love.graphics.setColor(accent[1], accent[2], accent[3], 0.1 * amount)
    love.graphics.rectangle("fill", x, y, w, h, 8, 8)

    for _, drop in ipairs(Creative.matrix) do
        love.graphics.setColor(0.05, 1, 0.25, drop.alpha * amount)
        love.graphics.print(drop.text, drop.x - 800 + x, drop.y)
    end

    love.graphics.setColor(accent[1], accent[2], accent[3], 0.9 * amount)
    love.graphics.rectangle("line", x, y, w, h, 8, 8)
    love.graphics.print("ROOT://CREATIVE_DEV_TOOLKIT", x + 24, y + 22)
    love.graphics.setColor(0.72, 1, 0.76, amount)
    love.graphics.print("F3 close  |  F2 disable creative  |  F favorite  |  / search", x + 24, y + 48)

    love.graphics.setColor(1, 0.25, 0.28, amount)
    love.graphics.rectangle("line", x + w - 94, y + 18, 70, 30, 5, 5)
    love.graphics.printf("CLOSE", x + w - 94, y + 27, 70, "center")

    for i, itemTab in ipairs(toolkitTabs) do
        local ty = y + 92 + (i - 1) * 58
        local selected = i == Creative.tabIndex
        love.graphics.setColor(itemTab.color[1], itemTab.color[2], itemTab.color[3], selected and 0.25 or 0.08)
        love.graphics.rectangle("fill", x + 18, ty, 145, 42, 6, 6)
        love.graphics.setColor(itemTab.color[1], itemTab.color[2], itemTab.color[3], selected and 1 or 0.45)
        love.graphics.rectangle("line", x + 18, ty, 145, 42, 6, 6)
        love.graphics.setColor(0.78, 1, 0.82, amount)
        love.graphics.printf(itemTab.icon .. "  " .. itemTab.name, x + 20, ty + 14, 141, "center")
    end

    local contentX = x + 187
    love.graphics.setColor(0.02, 0.075, 0.045, 0.72 * amount)
    love.graphics.rectangle("fill", contentX, y + 82, 798, 498, 7, 7)
    love.graphics.setColor(accent[1], accent[2], accent[3], 0.55 * amount)
    love.graphics.rectangle("line", contentX, y + 82, 798, 498, 7, 7)
    love.graphics.setColor(accent[1], accent[2], accent[3], amount)
    love.graphics.print(tab.icon .. "  " .. tab.name .. " TOOLS", contentX + 18, y + 96)

    love.graphics.setColor(0, 0, 0, 0.42 * amount)
    love.graphics.rectangle("fill", contentX + 368, y + 82, 322, 34, 6, 6)
    love.graphics.setColor(accent[1], accent[2], accent[3], Creative.searchFocused and amount or 0.45 * amount)
    love.graphics.rectangle("line", contentX + 368, y + 82, 322, 34, 6, 6)
    love.graphics.setColor(0.76, 1, 0.78, amount)
    love.graphics.print((Creative.searchFocused and "> " or "? ") .. ((Creative.search or "") ~= "" and Creative.search or "search cheats"), contentX + 380, y + 93)

    local rowX = contentX + 18
    local rowY = y + 132
    for slot = 1, 9 do
        local index = slot + Creative.scroll
        local cheat = list[index]
        local ry = rowY + (slot - 1) * 45
        if cheat then
            local selected = index == Creative.selected
            local hovering = mx >= rowX and mx <= rowX + 748 and my >= ry and my <= ry + 38
            if hovering then hoverTip = cheat.tip end

            love.graphics.setColor(accent[1], accent[2], accent[3], selected and 0.22 or hovering and 0.16 or 0.065)
            love.graphics.rectangle("fill", rowX, ry, 748, 38, 5, 5)
            love.graphics.setColor(accent[1], accent[2], accent[3], selected and 1 or 0.42)
            love.graphics.rectangle("line", rowX, ry, 748, 38, 5, 5)
            love.graphics.setColor(Creative.favorites[cheat.id] and 1 or 0.24, 1, Creative.favorites[cheat.id] and 0.2 or 0.35, amount)
            love.graphics.print(Creative.favorites[cheat.id] and "*" or "+", rowX + 16, ry + 12)
            love.graphics.setColor(0.82, 1, 0.86, amount)
            love.graphics.print(cheat.name, rowX + 44, ry + 8)

            if cheat.type == "toggle" then
                local on = Creative.cheats[cheat.id]
                love.graphics.setColor(on and 0.1 or 0.5, on and 1 or 0.2, on and 0.34 or 0.18, amount)
                love.graphics.rectangle("fill", rowX + 626, ry + 9, 86, 20, 10, 10)
                love.graphics.setColor(0, 0.04, 0.02, amount)
                love.graphics.circle("fill", rowX + 644 + (on and 48 or 0), ry + 19, 8)
                love.graphics.setColor(0.82, 1, 0.86, amount)
                love.graphics.printf(on and "ON" or "OFF", rowX + 626, ry + 12, 86, "center")
            elseif cheat.type == "action" then
                love.graphics.setColor(0.08, 1, 0.28, 0.18 * amount)
                love.graphics.rectangle("fill", rowX + 626, ry + 8, 86, 22, 4, 4)
                love.graphics.setColor(0.08, 1, 0.28, amount)
                love.graphics.rectangle("line", rowX + 626, ry + 8, 86, 22, 4, 4)
                love.graphics.printf("RUN", rowX + 626, ry + 13, 86, "center")
            elseif cheat.type == "slider" then
                local sx, sw = rowX + 506, 160
                local value = Creative.values[cheat.id] or cheat.min
                local pct = math.max(0, math.min(1, (value - cheat.min) / (cheat.max - cheat.min)))
                love.graphics.setColor(0, 0, 0, 0.48 * amount)
                love.graphics.rectangle("fill", sx, ry + 17, sw, 6, 3, 3)
                love.graphics.setColor(0.08, 1, 0.28, 0.9 * amount)
                love.graphics.rectangle("fill", sx, ry + 17, sw * pct, 6, 3, 3)
                love.graphics.circle("fill", sx + sw * pct, ry + 20, selected and 8 or 6)
                love.graphics.setColor(0.82, 1, 0.86, amount)
                love.graphics.printf(string.format("%.2fx", value), rowX + 672, ry + 10, 54, "right")
            end
        end
    end

    if #list > 9 then
        local maxScroll = math.max(1, #list - 9)
        love.graphics.setColor(0, 0, 0, 0.35 * amount)
        love.graphics.rectangle("fill", contentX + 776, rowY, 8, 396, 4, 4)
        love.graphics.setColor(accent[1], accent[2], accent[3], 0.9 * amount)
        love.graphics.rectangle("fill", contentX + 776, rowY + (Creative.scroll / maxScroll) * 330, 8, 66, 4, 4)
    end

    love.graphics.setColor(0.56, 1, 0.64, amount)
    love.graphics.print("Wave " .. tostring(wave) .. " | HP " .. tostring(player and math.floor(player.hp or 0) or "?") .. " | Weapon " .. tostring(weapon and weapon.name or "?"), contentX + 18, y + 540)
    if Creative.cheats.showMemory then
        love.graphics.print("Lua memory: " .. math.floor(collectgarbage("count")) .. " KB", contentX + 540, y + 540)
    end

    if hoverTip then
        love.graphics.setColor(0, 0.035, 0.02, 0.96 * amount)
        love.graphics.rectangle("fill", math.min(mx + 16, 900), math.min(my + 16, 600), 300, 52, 6, 6)
        love.graphics.setColor(accent[1], accent[2], accent[3], 0.9 * amount)
        love.graphics.rectangle("line", math.min(mx + 16, 900), math.min(my + 16, 600), 300, 52, 6, 6)
        love.graphics.setColor(0.8, 1, 0.84, amount)
        love.graphics.printf(hoverTip, math.min(mx + 26, 910), math.min(my + 26, 610), 280, "left")
    end

    if Creative.messageTimer > 0 then
        love.graphics.setColor(0.7, 1, 0.75, amount)
        love.graphics.print(">> " .. Creative.message, contentX + 18, y + 565)
    end

    love.graphics.setColor(1, 1, 1)
end

return Creative
