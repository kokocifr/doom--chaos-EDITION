local Meta = {}

local FILE = "meta_progression.dat"

Meta.data = {
    permanentCurrency = 0,
    upgrades = {},
    mastery = {},
    archive = {
        bestWave = 1,
        bestTime = 0,
        totalKills = 0,
        totalBosses = 0,
        totalCoins = 0,
        highestDamageDealt = 0,
        highestDamageTaken = 0,
        bestDifficulty = "Normal",
        lastRuns = {}
    },
    achievements = {},
    codex = {
        enemies = {},
        bosses = {},
        objectives = {}
    }
}

Meta.upgrades = {
    maxHp = {"Max HP", "Gain +5 max HP per level.", 10, 25},
    damage = {"Damage", "Deal +3% weapon damage per level.", 10, 30},
    fireRate = {"Fire Rate", "Shoot +2% faster per level.", 10, 30},
    moveSpeed = {"Move Speed", "Move +2% faster per level.", 10, 25},
    dashCooldown = {"Dash Cooldown", "Reduce dash cooldown by 2% per level.", 10, 25},
    pickupRange = {"Pickup Range", "Pull loot from farther away.", 10, 20},
    startingCoins = {"Starting Coins", "Start each run with +5 coins per level.", 20, 15},
    coinGain = {"Coin Gain", "Earn +3% coins per level.", 10, 25},
    xpGain = {"XP Gain", "Earn +3% XP per level.", 10, 25},
    critChance = {"Crit Chance", "Gain +1% crit chance per level.", 10, 35},
    critDamage = {"Crit Damage", "Critical hits hit harder.", 10, 35},
    bulletSpeed = {"Bullet Speed", "Bullets fly +3% faster per level.", 10, 20},
    bulletSize = {"Bullet Size", "Bullets become +3% larger per level.", 10, 20},
    luck = {"Luck", "Improves rare reward hooks.", 10, 30},
    shopDiscount = {"Shop Discount", "Shop prices are slightly cheaper.", 10, 40},
    rerollDiscount = {"Reroll Discount", "Rerolls get cheaper.", 10, 35},
    reviveChance = {"Revive Chance", "Small chance to survive lethal damage.", 5, 80}
}

Meta.weapons = {
    "Chaos Blaster",
    "Revolver",
    "Burst Rifle",
    "LMG",
    "Rocket Launcher",
    "Flamethrower",
    "Crossbow",
    "Plasma Cannon",
    "Laser Beam",
    "Minigun",
    "Black Hole Gun"
}

Meta.achievementDefs = {
    firstBlood = {"First Blood", "Kill 1 enemy.", 1},
    waveRider = {"Wave Rider", "Reach wave 5.", 5},
    survivor = {"Survivor", "Reach wave 10.", 10},
    bossBreaker = {"Boss Breaker", "Kill a boss.", 1},
    richRun = {"Rich Run", "Earn 100 coins.", 100},
    untouchable = {"Untouchable", "Clear a wave without damage.", 1},
    upgradeAddict = {"Upgrade Addict", "Buy 10 permanent upgrades.", 10},
    weaponSpecialist = {"Weapon Specialist", "Reach weapon mastery level 10.", 10},
    codexHunter = {"Codex Hunter", "Unlock 10 codex entries.", 10},
    bulletHell = {"Bullet Hell", "Survive Nightmare for 60 seconds.", 60}
}

local function serialize(value, indent)
    indent = indent or ""
    local t = type(value)

    if t == "number" or t == "boolean" then
        return tostring(value)
    elseif t == "string" then
        return string.format("%q", value)
    elseif t ~= "table" then
        return "nil"
    end

    local out = {"{"}
    local nextIndent = indent .. "  "
    for k, v in pairs(value) do
        local key
        if type(k) == "string" and k:match("^[_%a][_%w]*$") then
            key = k
        else
            key = "[" .. serialize(k, nextIndent) .. "]"
        end
        table.insert(out, "\n" .. nextIndent .. key .. " = " .. serialize(v, nextIndent) .. ",")
    end
    table.insert(out, "\n" .. indent .. "}")
    return table.concat(out)
end

local function merge(dst, src)
    if type(src) ~= "table" then return dst end
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then
            merge(dst[k], v)
        else
            dst[k] = v
        end
    end
    return dst
end

local function ensureDefaults()
    for id in pairs(Meta.upgrades) do
        Meta.data.upgrades[id] = Meta.data.upgrades[id] or 0
    end

    for _, name in ipairs(Meta.weapons) do
        Meta.data.mastery[name] = Meta.data.mastery[name] or {
            xp = 0,
            level = 1,
            kills = 0,
            damage = 0,
            perks = {}
        }
    end

    for id, def in pairs(Meta.achievementDefs) do
        Meta.data.achievements[id] = Meta.data.achievements[id] or {
            name = def[1],
            description = def[2],
            progress = 0,
            goal = def[3],
            unlocked = false
        }
    end
end

function Meta.load()
    if love.filesystem.getInfo(FILE) then
        local chunk = love.filesystem.load(FILE)
        if chunk then
            local ok, data = pcall(chunk)
            if ok and type(data) == "table" then
                merge(Meta.data, data)
            end
        end
    end
    ensureDefaults()
end

function Meta.save()
    ensureDefaults()
    love.filesystem.write(FILE, "return " .. serialize(Meta.data))
end

function Meta.getUpgradeLevel(id)
    ensureDefaults()
    return Meta.data.upgrades[id] or 0
end

function Meta.getUpgradeCost(id)
    local def = Meta.upgrades[id]
    local level = Meta.getUpgradeLevel(id)
    if not def then return 0 end
    return math.floor(def[4] * (1.35 + level * 0.85 + level * level * 0.12))
end

function Meta.getUpgradeCap(id)
    local def = Meta.upgrades[id]
    if not def then return 0 end
    local bestWave = Meta.data.archive and (Meta.data.archive.bestWave or 1) or 1
    local cap = 1

    if bestWave >= 5 then cap = 2 end
    if bestWave >= 10 then cap = 3 end
    if bestWave >= 15 then cap = 4 end
    if bestWave >= 22 then cap = 5 end
    if bestWave >= 30 then cap = 6 end
    if bestWave >= 40 then cap = 7 end
    if bestWave >= 50 then cap = 8 end
    if bestWave >= 65 then cap = 9 end
    if bestWave >= 80 then cap = def[3] end

    if id == "startingCoins" then
        cap = math.min(cap + 2, def[3])
    elseif id == "reviveChance" then
        cap = math.min(cap, 3)
        if bestWave >= 60 then cap = def[3] end
    end

    return math.max(1, math.min(def[3], cap))
end

function Meta.buyUpgrade(id)
    ensureDefaults()
    local def = Meta.upgrades[id]
    if not def then return false, "Unknown upgrade" end
    local level = Meta.getUpgradeLevel(id)
    if level >= def[3] then return false, "Max level" end
    local cap = Meta.getUpgradeCap(id)
    if level >= cap then
        return false, "Reach a higher best wave to upgrade more"
    end
    local cost = Meta.getUpgradeCost(id)
    if (Meta.data.permanentCurrency or 0) < cost then
        return false, "Need " .. cost .. " cores"
    end
    Meta.data.permanentCurrency = Meta.data.permanentCurrency - cost
    Meta.data.upgrades[id] = level + 1
    local totalLevels = 0
    for _, upgradeLevel in pairs(Meta.data.upgrades) do
        totalLevels = totalLevels + (upgradeLevel or 0)
    end
    Meta.addAchievementProgress("upgradeAddict", totalLevels)
    Meta.save()
    return true, "Upgrade purchased"
end

function Meta.applyRunBonuses(player, weapon)
    ensureDefaults()
    if player then
        player.maxHp = (player.maxHp or 100) + Meta.getUpgradeLevel("maxHp") * 3
        player.hp = player.maxHp
        player.speed = (player.speed or 250) * (1 + Meta.getUpgradeLevel("moveSpeed") * 0.012)
        player.dashCooldown = (player.dashCooldown or 1) * (1 - Meta.getUpgradeLevel("dashCooldown") * 0.012)
        player.money = (player.money or 0) + Meta.getUpgradeLevel("startingCoins") * 2
        player.pickupRange = 60 + Meta.getUpgradeLevel("pickupRange") * 6
        player.luck = Meta.getUpgradeLevel("luck")
        player.reviveChance = Meta.getUpgradeLevel("reviveChance") * 0.018
        -- Hook for shop reroll pricing when rerolls gain a real cost.
        player.rerollDiscount = Meta.getUpgradeLevel("rerollDiscount") * 0.015
    end
    if weapon then
        weapon.damage = (weapon.damage or 10) * (1 + Meta.getUpgradeLevel("damage") * 0.018)
        weapon.fireRate = (weapon.fireRate or 0.25) / (1 + Meta.getUpgradeLevel("fireRate") * 0.012)
        weapon.bulletSpeed = (weapon.bulletSpeed or 700) * (1 + Meta.getUpgradeLevel("bulletSpeed") * 0.018)
        weapon.critChance = (weapon.critChance or 0) + Meta.getUpgradeLevel("critChance") * 0.006
        weapon.critDamage = 2 + Meta.getUpgradeLevel("critDamage") * 0.045
        weapon.permanentBulletScale = 1 + Meta.getUpgradeLevel("bulletSize") * 0.018
    end
end

local function masteryPerks(level)
    local perks = {}
    if level >= 2 then table.insert(perks, "Small stat boost") end
    if level >= 5 then table.insert(perks, "Special perk") end
    if level >= 10 then table.insert(perks, "Unique perk") end
    if level >= 20 then table.insert(perks, "Mastery title") end
    return perks
end

function Meta.addWeaponXP(name, xp, kills, damage)
    ensureDefaults()
    name = name or "Revolver"
    local m = Meta.data.mastery[name]
    if not m then return end
    m.xp = (m.xp or 0) + (xp or 0)
    m.kills = (m.kills or 0) + (kills or 0)
    m.damage = (m.damage or 0) + (damage or 0)
    while m.xp >= (m.level or 1) * 100 and (m.level or 1) < 20 do
        m.xp = m.xp - (m.level or 1) * 100
        m.level = (m.level or 1) + 1
    end
    m.perks = masteryPerks(m.level or 1)
    Meta.addAchievementProgress("weaponSpecialist", m.level or 1)
end

function Meta.applyMastery(weapon)
    if not weapon then return end
    ensureDefaults()
    local m = Meta.data.mastery[weapon.name]
    if not m then return end
    local level = m.level or 1
    if level >= 2 then weapon.damage = weapon.damage * 1.04 end
    if level >= 5 then weapon.critChance = (weapon.critChance or 0) + 0.05 end
    if level >= 10 then weapon.projectiles = math.min((weapon.projectiles or 1) + 1, 5) end
    if level >= 20 then weapon.damage = weapon.damage * 1.15 end
end

function Meta.unlockEnemy(enemy)
    if not enemy then return end
    local name = enemy.typeName or enemy.name or enemy.behavior or "Unknown"
    local c = Meta.data.codex.enemies[name] or {kills = 0}
    c.discovered = true
    c.kills = (c.kills or 0) + 1
    c.hp = enemy.maxHp or enemy.hp
    c.speed = enemy.speed
    c.damage = enemy.damage
    c.behavior = enemy.behavior or "direct"
    Meta.data.codex.enemies[name] = c
    local unlocked = 0
    for _ in pairs(Meta.data.codex.enemies) do unlocked = unlocked + 1 end
    for _ in pairs(Meta.data.codex.bosses) do unlocked = unlocked + 1 end
    for _ in pairs(Meta.data.codex.objectives) do unlocked = unlocked + 1 end
    Meta.addAchievementProgress("codexHunter", unlocked)
end

function Meta.unlockBoss(boss, killed)
    if not boss then return end
    local name = boss.name or "Unknown Boss"
    local c = Meta.data.codex.bosses[name] or {timesKilled = 0}
    c.discovered = true
    c.hp = boss.maxHp
    c.phases = boss.phase or 1
    c.attacks = "Spiral, lasers, summons, arena attacks"
    c.difficulty = boss.major and "Major" or "Mini"
    if killed then c.timesKilled = (c.timesKilled or 0) + 1 end
    Meta.data.codex.bosses[name] = c
    local unlocked = 0
    for _ in pairs(Meta.data.codex.enemies) do unlocked = unlocked + 1 end
    for _ in pairs(Meta.data.codex.bosses) do unlocked = unlocked + 1 end
    for _ in pairs(Meta.data.codex.objectives) do unlocked = unlocked + 1 end
    Meta.addAchievementProgress("codexHunter", unlocked)
end

function Meta.recordObjective(name, completed)
    name = name or "Unknown Objective"
    local c = Meta.data.codex.objectives[name] or {completed = 0}
    c.discovered = true
    if completed then c.completed = (c.completed or 0) + 1 end
    c.reward = "Cash, XP, shop access"
    Meta.data.codex.objectives[name] = c
    local unlocked = 0
    for _ in pairs(Meta.data.codex.enemies) do unlocked = unlocked + 1 end
    for _ in pairs(Meta.data.codex.bosses) do unlocked = unlocked + 1 end
    for _ in pairs(Meta.data.codex.objectives) do unlocked = unlocked + 1 end
    Meta.addAchievementProgress("codexHunter", unlocked)
end

function Meta.addAchievementProgress(id, value)
    ensureDefaults()
    local a = Meta.data.achievements[id]
    if not a or a.unlocked then return end
    a.progress = math.max(a.progress or 0, value or 0)
    if a.progress >= (a.goal or 1) then
        a.unlocked = true
    end
end

function Meta.recordRun(run)
    ensureDefaults()
    run = run or {}
    local a = Meta.data.archive
    a.bestWave = math.max(a.bestWave or 1, run.wave or 1)
    a.bestTime = math.max(a.bestTime or 0, run.time or 0)
    a.totalKills = (a.totalKills or 0) + (run.kills or 0)
    a.totalBosses = (a.totalBosses or 0) + (run.bosses or 0)
    a.totalCoins = (a.totalCoins or 0) + (run.coins or 0)
    a.highestDamageDealt = math.max(a.highestDamageDealt or 0, run.damageDealt or 0)
    a.highestDamageTaken = math.max(a.highestDamageTaken or 0, run.damageTaken or 0)
    a.bestDifficulty = run.difficulty or a.bestDifficulty or "Normal"
    table.insert(a.lastRuns, 1, run)
    while #a.lastRuns > 5 do table.remove(a.lastRuns) end
    Meta.data.permanentCurrency = (Meta.data.permanentCurrency or 0) + math.max(1, math.floor((run.wave or 1) / 4))
    Meta.addAchievementProgress("firstBlood", a.totalKills or 0)
    Meta.addAchievementProgress("waveRider", a.bestWave or 1)
    Meta.addAchievementProgress("survivor", a.bestWave or 1)
    Meta.addAchievementProgress("bossBreaker", a.totalBosses or 0)
    Meta.addAchievementProgress("richRun", run.coins or 0)
    Meta.save()
end

return Meta
