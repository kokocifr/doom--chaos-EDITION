local Shop = {}
local Perks = require("perks")

Shop.isOpen = false
Shop.items = {}
Shop.weaponOffer = nil
Shop.perkChosen = false
Shop.selected = 1

--------------------------------------------------
-- LIMITS
--------------------------------------------------

local LIMITS = {
    damage = 10,
    fireRate = 8,
    projectiles = 5,
    maxHp = 8,
    speed = 6
}

local function runCap(limit)
    local wave = 1
    local ok, WaveManager = pcall(require, "wave_manager")

    if ok and WaveManager.getWave then
        wave = WaveManager.getWave()
    end

    local cap = 1 + math.floor(wave / 3)

    if wave >= 10 then cap = cap + 1 end
    if wave >= 20 then cap = cap + 1 end
    if wave >= 35 then cap = limit end

    return math.max(1, math.min(limit, cap))
end

--------------------------------------------------
-- OPEN SHOP
--------------------------------------------------

function Shop.open(player, weapon)

    local wasOpen =
        Shop.isOpen

    Shop.isOpen = true
    Shop.weaponOffer = weapon.randomName()
    Shop.selected = 1

    local audioOk, Audio =
        pcall(require, "audio")

    if audioOk
    and not wasOpen then
        Audio.play("shop", 0.8)
    end

    --------------------------------------------------
    -- Upgrade Levels
    --------------------------------------------------

    weapon.damageLevel = weapon.damageLevel or 0
    weapon.fireRateLevel = weapon.fireRateLevel or 0
    weapon.projectileLevel = weapon.projectileLevel or 0

    player.hpLevel = player.hpLevel or 0
    player.speedLevel = player.speedLevel or 0

    local damageCap = runCap(LIMITS.damage)
    local fireRateCap = runCap(LIMITS.fireRate)
    local projectileCap = runCap(LIMITS.projectiles)

    if not wasOpen then
        Shop.perkChosen = false
        Perks.rollChoices()
    end

    Shop.items = {

        --------------------------------------------------
        -- DAMAGE
        --------------------------------------------------

        {
            name = string.format(
                "Damage (%d/%d)",
                weapon.damageLevel,
                damageCap
            ),

            cost = 35,

            buy = function()

                if weapon.damageLevel >= damageCap then
                    return false
                end

                weapon.damage = weapon.damage + 3
                weapon.damageLevel =
                    weapon.damageLevel + 1

                return true

            end
        },

        --------------------------------------------------
        -- FIRE RATE
        --------------------------------------------------

        {
            name = string.format(
                "Fire Rate (%d/%d)",
                weapon.fireRateLevel,
                fireRateCap
            ),

            cost = 50,

            buy = function()

                if weapon.fireRateLevel >= fireRateCap then
                    return false
                end

                weapon.fireRate =
                    math.max(
                        0.08,
                        weapon.fireRate - 0.012
                    )

                weapon.fireRateLevel =
                    weapon.fireRateLevel + 1

                return true

            end
        },

        --------------------------------------------------
        -- PROJECTILES
        --------------------------------------------------

        {
            name = string.format(
                "Projectiles (%d/%d)",
                weapon.projectileLevel,
                projectileCap
            ),

            cost = 90,

            buy = function()

                if weapon.projectileLevel >= projectileCap then
                    return false
                end

                weapon.projectiles =
                    (weapon.projectiles or 1) + 1

                weapon.projectileLevel =
                    weapon.projectileLevel + 1

                return true

            end
        },

        --------------------------------------------------
        -- HEAL
        --------------------------------------------------

        {
            name = "Heal",

            cost = 20,

            buy = function()

                player.hp =
                    math.min(
                        player.maxHp,
                        player.hp + 25
                    )

                return true

            end
        },

        --------------------------------------------------
        -- MAX HP
        --------------------------------------------------

        {
            name = string.format(
                "Max HP (%d/%d)",
                player.hpLevel,
                LIMITS.maxHp
            ),

            cost = 60,

            buy = function()

                if player.hpLevel >= LIMITS.maxHp then
                    return false
                end

                player.maxHp =
                    player.maxHp + 20

                player.hp =
                    player.maxHp

                player.hpLevel =
                    player.hpLevel + 1

                return true

            end
        },

        --------------------------------------------------
        -- SPEED
        --------------------------------------------------

        {
            name = string.format(
                "Speed (%d/%d)",
                player.speedLevel,
                LIMITS.speed
            ),

            cost = 40,

            buy = function()

                if player.speedLevel >= LIMITS.speed then
                    return false
                end

                player.speed =
                    player.speed + 25

                player.speedLevel =
                    player.speedLevel + 1

                return true

            end
        },

        --------------------------------------------------
        -- RANDOM WEAPON
        --------------------------------------------------

        {
            name = "Random Weapon: " .. Shop.weaponOffer,

            cost = 80,

            buy = function()

                weapon:setType(
                    Shop.weaponOffer
                )

                return true

            end
        },

        --------------------------------------------------
        -- UPGRADE STATION
        --------------------------------------------------

        {
            name = "Upgrade Station",

            cost = 100,

            buy = function()

                weapon:upgrade()

                return true

            end
        },

        --------------------------------------------------
        -- GAMBLE
        --------------------------------------------------

        {
            name = "Gamble Machine",

            cost = 60,

            buy = function()

                local roll =
                    love.math.random(1,100)

                if roll <= 35 then

                    player.hp = 1

                    weapon.damage =
                        math.max(
                            1,
                            weapon.damage - 8
                        )

                elseif roll <= 70 then

                    player.money =
                        player.money + 65

                else

                    weapon.damage =
                        weapon.damage + 20

                    weapon.projectiles =
                        (weapon.projectiles or 1) + 1

                end

                return true

            end
        }

    }

end
--------------------------------------------------
-- CLOSE
--------------------------------------------------

function Shop.close()

    Shop.isOpen = false
    Shop.weaponOffer = nil
    Shop.perkChosen = false

end

--------------------------------------------------
-- BUY
--------------------------------------------------

function Shop.buy(player, item)

    local cost = item.cost
    local metaOk, Meta = pcall(require, "meta")
    if metaOk then
        cost = math.max(1, math.floor(cost * (1 - Meta.getUpgradeLevel("shopDiscount") * 0.03)))
    end

    if player.money < cost then

        local UI = require("ui")
        UI.addNotification("Not enough money")
        return

    end

    local success = item.buy()

    if not success then

        local UI = require("ui")
        UI.addNotification("MAX LEVEL!")
        return

    end

    player.money = player.money - cost

    local UI = require("ui")
    UI.addNotification(item.name .. " bought")

    local ok, Audio =
        pcall(require, "audio")

    if ok then
        Audio.play("shop", 0.75)
    end

    Shop.refreshNames(player, _G.currentWeapon)

end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Shop.draw(player)

    if not Shop.isOpen then
        return
    end

    Shop.updateMouseSelection()

    local UI = require("ui")

    UI.drawShop({
        items = Shop.items,
        player = player,
        selected = Shop.selected or 1,
        perks = Perks.choices,
        perkChosen = Shop.perkChosen
    })

end

local function getMousePosition()
    local ok, Virtual =
        pcall(require, "virtual")

    if ok then
        return Virtual.getMousePosition()
    end

    return love.mouse.getPosition()
end

local function cardAt(x, y)
    local cardW, cardH = 250, 92

    for i = 1, #Shop.items do
        local row = math.floor((i - 1) / 3)
        local col = (i - 1) % 3
        local cx = 88 + col * 292
        local cy = 150 + row * 112

        if x >= cx
        and x <= cx + cardW
        and y >= cy
        and y <= cy + cardH then
            return i
        end
    end

    return nil
end

function Shop.updateMouseSelection()
    if not Shop.isOpen then
        return
    end

    local x, y =
        getMousePosition()

    local index =
        cardAt(x, y)

    if index then
        Shop.selected = index
    end
end

function Shop.mousepressed(x, y, button, player, onClose)
    if not Shop.isOpen
    or button ~= 1 then
        return false
    end

    local vx, vy =
        getMousePosition()

    local index =
        cardAt(vx, vy)

    if Perks.hasChoices()
    and not Shop.perkChosen then
        for i = 1, 3 do
            local px = 88 + (i - 1) * 292
            local py = 548

            if vx >= px
            and vx <= px + 250
            and vy >= py
            and vy <= py + 64 then
                Perks.applyChoice(
                    i,
                    player,
                    _G.currentWeapon
                )

                Shop.perkChosen = true

                local ok, Audio =
                    pcall(require, "audio")

                if ok then
                    Audio.play("ui", 0.85)
                end

                return true
            end
        end
    end

    if index
    and Shop.items[index] then
        Shop.selected = index
        Shop.buy(player, Shop.items[index])
        return true
    end

    if vx >= 1010
    and vx <= 1210
    and vy >= 620
    and vy <= 680
    and not Perks.hasChoices() then
        Shop.close()

        if onClose then
            onClose()
        end

        return true
    end

    return true
end

--------------------------------------------------
-- INPUT
--------------------------------------------------

function Shop.keypressed(

    key,
    player,
    onClose

)

    if not Shop.isOpen then
        return
    end

    --------------------------------------------------
    -- PERKS
    --------------------------------------------------

    local perkKeys = {

        q = 1,
        w = 2,
        e = 3

    }

    if perkKeys[key]
    and Perks.hasChoices()
    and not Shop.perkChosen then

        Perks.applyChoice(

            perkKeys[key],
            player,
            _G.currentWeapon

        )

        Shop.perkChosen = true

        local ok, Audio =
            pcall(require, "audio")

        if ok then
            Audio.play("ui", 0.85)
        end

        return

    end

    --------------------------------------------------
    -- BUY
    --------------------------------------------------

    local n = tonumber(key)

    if n
    and Shop.items[n] then

        Shop.buy(

            player,
            Shop.items[n]

        )

    end

    --------------------------------------------------
    -- CLOSE
    --------------------------------------------------

    if key == "space"
    and not Perks.hasChoices() then

        Shop.close()

        if onClose then
            onClose()
        end

    end

end

--------------------------------------------------
-- HELPERS
--------------------------------------------------

function Shop.isOpened()

    return Shop.isOpen

end

function Shop.refreshNames(player, weapon)

    if not player
    or not weapon
    or #Shop.items == 0 then
        return
    end

    Shop.items[1].name =
        string.format(
            "Damage (%d/%d)",
            weapon.damageLevel or 0,
            LIMITS.damage
        )

    Shop.items[2].name =
        string.format(
            "Fire Rate (%d/%d)",
            weapon.fireRateLevel or 0,
            LIMITS.fireRate
        )

    Shop.items[3].name =
        string.format(
            "Projectiles (%d/%d)",
            weapon.projectileLevel or 0,
            LIMITS.projectiles
        )

    Shop.items[5].name =
        string.format(
            "Max HP (%d/%d)",
            player.hpLevel or 0,
            LIMITS.maxHp
        )

    Shop.items[6].name =
        string.format(
            "Speed (%d/%d)",
            player.speedLevel or 0,
            LIMITS.speed
        )
end

--------------------------------------------------
-- RETURN
--------------------------------------------------

return Shop
