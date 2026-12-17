local Save = {}

local SAVE_FILE = "save.dat"
local SLOT_COUNT = 5

local function fileForSlot(slot)
    if slot and slot > 0 then
        return "save_slot_" .. tostring(slot) .. ".dat"
    end

    return SAVE_FILE
end

--------------------------------------------------
-- DEFAULT DATA
--------------------------------------------------

function Save.getDefault()

    return {

        player = {
            level = 1,
            xp = 0,
            xpNeeded = 100,

            money = 0,

            hp = 100,
            maxHp = 100,
            speed = 250,
            hpLevel = 0,
            speedLevel = 0
        },

        weapon = {
            name = "Chaos Blaster",
            level = 1,
            damage = 10,
            fireRate = 0.25,
            projectiles = 1,
            damageLevel = 0,
            fireRateLevel = 0,
            projectileLevel = 0,
            pierce = 0,
            critChance = 0,
            burn = 0,
            poison = 0,
            explosionRadius = 0,
            magazine = 18,
            maxAmmo = 18,
            ammo = 18,
            reloadTime = 1.2
        },

        stats = {
            kills = 0,
            highestWave = 0,
            totalMoney = 0
        },

        wave = {
            current = 1
        },

        run = {
            dead = false,
            savedAt = 0
        }
    }
end

--------------------------------------------------
-- SERIALIZE
--------------------------------------------------

local function serializeValue(value, indent)

    indent = indent or ""

    if type(value) == "table" then

        local nextIndent =
            indent .. "    "

        local str = "{\n"

        for k,v in pairs(value) do

            str = str ..
                nextIndent ..
                k .. " = " ..
                serializeValue(v, nextIndent) ..
                ",\n"
        end

        str = str .. indent .. "}"

        return str
    end

    if type(value) == "string" then
        return string.format("%q", value)
    end

    return tostring(value)
end

local function serialize(tbl)

    return "return " ..
        serializeValue(tbl, "")
end

local function readChunk(file)

    local ok, chunk =
        pcall(
            love.filesystem.load,
            file or SAVE_FILE
        )

    if ok then
        return chunk
    end

    return nil
end

--------------------------------------------------
-- SAVE
--------------------------------------------------

function Save.write(player, weapon, options)
    options = options or {}

    local WaveManager =
        require("wave_manager")

    local data = {

        player = {
            level = player.level,
            xp = player.xp,
            xpNeeded = player.xpNeeded,
            money = player.money,
            hp = player.hp,
            maxHp = player.maxHp,
            speed = player.speed,
            hpLevel = player.hpLevel or 0,
            speedLevel = player.speedLevel or 0
        },

        weapon = {
            name = weapon.name,
            level = weapon.level,
            damage = weapon.damage,
            fireRate = weapon.fireRate,
            projectiles = weapon.projectiles,
            damageLevel = weapon.damageLevel or 0,
            fireRateLevel = weapon.fireRateLevel or 0,
            projectileLevel = weapon.projectileLevel or 0,
            pierce = weapon.pierce,
            critChance = weapon.critChance,
            burn = weapon.burn,
            poison = weapon.poison,
            explosionRadius = weapon.explosionRadius,
            magazine = weapon.magazine,
            maxAmmo = weapon.maxAmmo,
            ammo = weapon.ammo,
            reloadTime = weapon.reloadTime
        },

        wave = {
            current = WaveManager.getWave()
        },

        run = {
            dead = options.dead or (player.hp or 1) <= 0,
            savedAt = os and os.time and os.time() or 0
        }
    }

    local text =
        serialize(data)

    love.filesystem.write(
        fileForSlot(options.slot),
        text
    )
end

--------------------------------------------------
-- LOAD
--------------------------------------------------

function Save.read(slot)
    local file = fileForSlot(slot)

    if not love.filesystem.getInfo(
        file
    ) then

        return Save.getDefault()
    end

    local chunk =
        readChunk(file)

    if not chunk then
        Save.reset(slot)
        return Save.getDefault()
    end

    local ok, data =
        pcall(chunk)

    if not ok then
        Save.reset(slot)
        return Save.getDefault()
    end

    return data
end

--------------------------------------------------
-- DELETE SAVE
--------------------------------------------------

function Save.reset(slot)
    local file = fileForSlot(slot)

    if love.filesystem.getInfo(
        file
    ) then

        love.filesystem.remove(
            file
        )
    end
end

function Save.slotCount()
    return SLOT_COUNT
end

function Save.hasSlot(slot)
    return love.filesystem.getInfo(fileForSlot(slot)) ~= nil
end

function Save.getSlotInfo(slot)
    if not Save.hasSlot(slot) then
        return {
            slot = slot,
            empty = true,
            label = "EMPTY SLOT"
        }
    end

    local data = Save.read(slot)

    return {
        slot = slot,
        empty = false,
        dead = data.run and data.run.dead,
        wave = data.wave and data.wave.current or 1,
        level = data.player and data.player.level or 1,
        money = data.player and data.player.money or 0,
        weapon = data.weapon and data.weapon.name or "Unknown",
        savedAt = data.run and data.run.savedAt or 0
    }
end

function Save.listSlots()
    local slots = {}

    for i = 1, SLOT_COUNT do
        slots[i] = Save.getSlotInfo(i)
    end

    return slots
end

--------------------------------------------------
-- APPLY DATA
--------------------------------------------------

function Save.apply(
    data,
    player,
    weapon
)

    if not data then
        return
    end

    if data.run
    and data.run.dead then
        return
    end

    if data.player then

        player.level =
            data.player.level or 1

        player.xp =
            data.player.xp or 0

        player.xpNeeded =
            data.player.xpNeeded or 100

        player.money =
            data.player.money or 0

        player.maxHp =
            data.player.maxHp or 100

        player.hp =
            math.max(
                1,
                math.min(
                    data.player.hp or player.maxHp,
                    player.maxHp
                )
            )

        player.speed =
            data.player.speed or 250

        player.hpLevel =
            data.player.hpLevel or 0

        player.speedLevel =
            data.player.speedLevel or 0
    end

    if data.weapon then

        weapon.name =
            data.weapon.name or
            weapon.name or
            "Chaos Blaster"

        weapon.level =
            data.weapon.level or 1

        weapon.damage =
            data.weapon.damage or 10

        weapon.fireRate =
            data.weapon.fireRate or 0.25

        weapon.projectiles =
            data.weapon.projectiles or 1

        weapon.damageLevel =
            data.weapon.damageLevel or 0

        weapon.fireRateLevel =
            data.weapon.fireRateLevel or 0

        weapon.projectileLevel =
            data.weapon.projectileLevel or 0

        weapon.pierce =
            data.weapon.pierce or 0

        weapon.critChance =
            data.weapon.critChance or 0

        weapon.burn =
            data.weapon.burn or 0

        weapon.poison =
            data.weapon.poison or 0

        weapon.explosionRadius =
            data.weapon.explosionRadius or 0

        weapon.magazine =
            data.weapon.magazine or data.weapon.maxAmmo or weapon.magazine or 18

        weapon.maxAmmo =
            weapon.magazine

        weapon.ammo =
            math.min(
                data.weapon.ammo or weapon.magazine,
                weapon.magazine
            )

        weapon.reloadTime =
            data.weapon.reloadTime or weapon.reloadTime or 1.2

        weapon.reloadTimer = nil
        weapon.reloading = false
    end

    if data.wave then

        local WaveManager =
            require("wave_manager")

        WaveManager.reset()

        WaveManager.wave =
            math.max(
                1,
                data.wave.current or 1
            )

        WaveManager.startWave()
    end
end

return Save
