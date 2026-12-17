local UI = {}

UI.notifications = {}
UI.shakeTimer = 0
UI.shakePower = 0

--------------------------------------------------
-- NOTIFICATIONS
--------------------------------------------------

function UI.addNotification(text)

    table.insert(UI.notifications, {
        text = text,
        timer = 3
    })
end

function UI.update(dt)

    for i = #UI.notifications, 1, -1 do

        local n = UI.notifications[i]

        n.timer = n.timer - dt

        if n.timer <= 0 then
            table.remove(UI.notifications, i)
        end
    end

    if UI.shakeTimer > 0 then
        UI.shakeTimer =
            math.max(0, UI.shakeTimer - dt)

        if UI.shakeTimer == 0 then
            UI.shakePower = 0
        end
    end
end

function UI.shake(power, duration)

    local ok, Settings =
        pcall(require, "settings")

    if ok
    and Settings.data
    and Settings.data.screenShake == false then
        return
    end

    UI.shakePower =
        math.max(UI.shakePower, power or 4)

    UI.shakeTimer =
        math.max(UI.shakeTimer, duration or 0.12)
end

function UI.applyShake()

    if UI.shakeTimer <= 0 then
        return
    end

    local power =
        math.floor(UI.shakePower)

    local x =
        love.math.random(-power, power)

    local y =
        love.math.random(-power, power)

    love.graphics.translate(x, y)
end

--------------------------------------------------
-- PLAYER UI
--------------------------------------------------

function UI.drawPlayer(player)
    local hacked =
        (_G.fakeHudTimer or 0) > 0

    local shownHp =
        hacked and 9999 or math.floor(player.hp)

    local shownMax =
        hacked and 9999 or player.maxHp

    ----------------------------------
    -- HP BAR
    ----------------------------------

    love.graphics.setColor(
        0.2,0.2,0.2
    )

    love.graphics.rectangle(
        "fill",
        20,20,
        300,24
    )

    love.graphics.setColor(
        0,1,0
    )

    love.graphics.rectangle(
        "fill",
        20,20,
        300 *
        (hacked and 1 or player.hp/player.maxHp),
        24
    )

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.print(
        shownHp
        .. "/" ..
        shownMax,
        130,
        24
    )

    if hacked then
        love.graphics.setColor(1, 0, 0)
        love.graphics.print("BOSS LAUGHS", 330, 20)
    end

    ----------------------------------
    -- XP BAR
    ----------------------------------

    love.graphics.setColor(
        0.15,0.15,0.15
    )

    love.graphics.rectangle(
        "fill",
        20,50,
        300,14
    )

    love.graphics.setColor(
        0,0.8,1
    )

    love.graphics.rectangle(
        "fill",
        20,50,
        300 *
        (player.xp/player.xpNeeded),
        14
    )

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.print(
        "Level "..player.level,
        330,
        44
    )

    love.graphics.setColor(
        0.12,0.12,0.12
    )

    love.graphics.rectangle(
        "fill",
        20,68,
        300,10
    )

    love.graphics.setColor(
        1,0.9,0.1
    )

    love.graphics.rectangle(
        "fill",
        20,68,
        300 * ((player.energy or 0) / (player.maxEnergy or 100)),
        10
    )

    love.graphics.setColor(1,1,1)
    love.graphics.print(
        "Energy Z Heal | X Shield | C Slow",
        330,
        64
    )
end

--------------------------------------------------
-- GAME INFO
--------------------------------------------------

function UI.drawInfo(player, weapon, wave)

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.print(
        "Wave: "..wave,
        20,
        80
    )

    love.graphics.print(
        "$"..player.money,
        20,
        105
    )

    love.graphics.print(
        weapon:getName(),
        20,
        130
    )

    love.graphics.print(
        ((_G.fakeHudTimer or 0) > 0 and "Ammo: ???" or "Weapon Lv "..weapon.level),
        20,
        155
    )

    if _G.musicState then
        love.graphics.print(
            "Music: " .. _G.musicState,
            20,
            180
        )
    end
end

--------------------------------------------------
-- BOSS BAR
--------------------------------------------------

function UI.drawBoss(boss)

    if not boss then
        return
    end

    local width = 500

    love.graphics.setColor(
        0.2,0.2,0.2
    )

    love.graphics.rectangle(
        "fill",
        390,
        20,
        width,
        20
    )

    love.graphics.setColor(
        1,0,1
    )

    love.graphics.rectangle(
        "fill",
        390,
        20,
        width *
        (boss.hp/boss.maxHp),
        20
    )

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.printf(
        boss.name,
        0,
        45,
        1280,
        "center"
    )
end

--------------------------------------------------
-- MINIMAP
--------------------------------------------------

function UI.drawMinimap(player)

    local x = 1080
    local y = 520

    love.graphics.setColor(
        0,0,0,0.7
    )

    love.graphics.rectangle(
        "fill",
        x,
        y,
        180,
        180
    )

    love.graphics.setColor(
        0,1,0
    )

    love.graphics.circle(
        "fill",
        x + 90,
        y + 90,
        4
    )
end

--------------------------------------------------
-- FPS
--------------------------------------------------

function UI.drawFPS()

    local ok, Settings =
        pcall(require, "settings")

    if ok and Settings.data
    and not Settings.data.showFPS then
        return
    end

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.print(
        "FPS: "
        .. love.timer.getFPS(),
        1180,
        20
    )
end

--------------------------------------------------
-- NOTIFICATIONS
--------------------------------------------------

function UI.drawNotifications()

    local y = 200

    for _, n in ipairs(
        UI.notifications
    ) do

        love.graphics.setColor(
            1,1,0
        )

        love.graphics.printf(
            n.text,
            0,
            y,
            1280,
            "center"
        )

        y = y + 30
    end
end

--------------------------------------------------
-- REVAMPED NEON UI OVERRIDES
--------------------------------------------------

UI.damageNumbers = UI.damageNumbers or {}
UI.popups = UI.popups or {}
UI.waveCard = nil
UI.bossIntro = nil
UI.objectiveCompleteTimer = 0
UI.time = 0
UI.fonts = {}
UI.lastBossHp = nil
UI.bossHurtTimer = 0
UI.cursorTrail = {}

local C = {
    bg = {0.015, 0.02, 0.035},
    cyan = {0.05, 0.95, 1},
    red = {1, 0.08, 0.12},
    orange = {1, 0.55, 0.08},
    gold = {1, 0.82, 0.18},
    purple = {0.75, 0.18, 1},
    green = {0.15, 1, 0.48},
    gray = {0.55, 0.62, 0.68},
    white = {0.92, 0.98, 1}
}

local function clamp(v, a, b)
    return math.max(a, math.min(b, v or 0))
end

local function color(c, a)
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

local function reset()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setLineWidth(1)
    love.graphics.setBlendMode("alpha")
    if UI.fonts.small then
        love.graphics.setFont(UI.fonts.small)
    end
end

local function rectPanel(x, y, w, h, accent, alpha)
    accent = accent or C.cyan
    love.graphics.setColor(0.015, 0.02, 0.035, alpha or 0.72)
    love.graphics.rectangle("fill", x, y, w, h, 6, 6)
    love.graphics.setColor(accent[1], accent[2], accent[3], 0.13)
    love.graphics.rectangle("fill", x, y, w, h, 6, 6)
    love.graphics.setColor(accent[1], accent[2], accent[3], 0.75)
    love.graphics.setLineWidth(1.5)
    love.graphics.rectangle("line", x, y, w, h, 6, 6)
    love.graphics.setLineWidth(2)
    love.graphics.line(x, y + 12, x, y, x + 12, y)
    love.graphics.line(x + w - 12, y, x + w, y, x + w, y + 12)
    love.graphics.line(x, y + h - 12, x, y + h, x + 12, y + h)
    love.graphics.line(x + w - 12, y + h, x + w, y + h, x + w, y + h - 12)
    reset()
end

local function glowText(text, x, y, w, align, col, font, pulse)
    love.graphics.setFont(font or UI.fonts.medium)
    color(col, 0.22 + (pulse or 0))
    love.graphics.printf(text, x - 2, y, w, align or "left")
    love.graphics.printf(text, x + 2, y, w, align or "left")
    color(C.white, 1)
    love.graphics.printf(text, x, y, w, align or "left")
    reset()
end

local function drawMenuCat()
    local t = UI.time or 0
    local cx, cy = 640, 350
    local pulse = 0.16 + math.sin(t * 2.4) * 0.035

    love.graphics.setLineWidth(3)
    love.graphics.setColor(0.95, 0.05, 0.85, pulse)
    love.graphics.circle("fill", cx, cy, 190)
    love.graphics.setColor(0.05, 0.95, 1, 0.42)
    love.graphics.circle("line", cx, cy, 165)
    love.graphics.polygon("line", cx - 126, cy - 96, cx - 84, cy - 205, cx - 34, cy - 115)
    love.graphics.polygon("line", cx + 126, cy - 96, cx + 84, cy - 205, cx + 34, cy - 115)

    love.graphics.setColor(0.05, 0.95, 1, 0.22)
    love.graphics.polygon("fill", cx - 126, cy - 96, cx - 84, cy - 205, cx - 34, cy - 115)
    love.graphics.polygon("fill", cx + 126, cy - 96, cx + 84, cy - 205, cx + 34, cy - 115)

    love.graphics.setColor(1, 0.82, 0.18, 0.9)
    love.graphics.ellipse("fill", cx - 58, cy - 25, 27, 14)
    love.graphics.ellipse("fill", cx + 58, cy - 25, 27, 14)
    love.graphics.setColor(0.01, 0.015, 0.025, 0.95)
    love.graphics.rectangle("fill", cx - 61, cy - 40, 6, 30, 3, 3)
    love.graphics.rectangle("fill", cx + 55, cy - 40, 6, 30, 3, 3)

    love.graphics.setColor(0.95, 0.05, 0.85, 0.85)
    love.graphics.polygon("fill", cx - 10, cy + 18, cx + 10, cy + 18, cx, cy + 32)
    love.graphics.setColor(0.05, 0.95, 1, 0.45)
    love.graphics.arc("line", "open", cx - 18, cy + 36, 18, 0.05, math.pi - 0.05)
    love.graphics.arc("line", "open", cx + 18, cy + 36, 18, 0.05, math.pi - 0.05)

    for i = -1, 1 do
        love.graphics.line(cx - 26, cy + 14 + i * 12, cx - 156, cy - 14 + i * 18)
        love.graphics.line(cx + 26, cy + 14 + i * 12, cx + 156, cy - 14 + i * 18)
    end

    love.graphics.setLineWidth(1)
    reset()
end

local function segmentedBar(x, y, w, h, pct, col, segments, pulse)
    pct = clamp(pct, 0, 1)
    segments = segments or 14
    love.graphics.setColor(0.02, 0.025, 0.035, 0.9)
    love.graphics.rectangle("fill", x, y, w, h, 4, 4)

    local gap = 2
    local sw = (w - gap * (segments - 1)) / segments
    for i = 1, segments do
        local start = (i - 1) / segments
        local fill = clamp((pct - start) * segments, 0, 1)
        local sx = x + (i - 1) * (sw + gap)
        if fill > 0 then
            color(col, 0.35 + (pulse or 0))
            love.graphics.rectangle("fill", sx - 1, y - 1, sw * fill + 2, h + 2, 3, 3)
            color(col, 0.95)
            love.graphics.rectangle("fill", sx, y, sw * fill, h, 2, 2)
        end
    end

    love.graphics.setColor(1, 1, 1, 0.2)
    love.graphics.rectangle("line", x, y, w, h, 4, 4)
    reset()
end

local function drawHex(x, y, r, col, fillAlpha)
    local pts = {}
    for i = 0, 5 do
        local a = math.pi / 6 + i * math.pi / 3
        pts[#pts + 1] = x + math.cos(a) * r
        pts[#pts + 1] = y + math.sin(a) * r
    end
    color(col, fillAlpha or 0.16)
    love.graphics.polygon("fill", pts)
    color(col, 0.85)
    love.graphics.polygon("line", pts)
    reset()
end

local function weaponRarity(weapon)
    local name = weapon and weapon.name or ""
    if (weapon and weapon.corrupted) or name:find("Corrupted") then
        return "Corrupted", {1, 0.05, 0.25}
    elseif (weapon and weapon.level or 1) >= 15 then
        return "Legendary", C.gold
    elseif (weapon and weapon.level or 1) >= 10 then
        return "Epic", C.purple
    elseif (weapon and weapon.level or 1) >= 5 then
        return "Rare", {0.2, 0.55, 1}
    end
    return "Common", C.gray
end

function UI.load()
    UI.fonts.small = love.graphics.newFont(12)
    UI.fonts.medium = love.graphics.newFont(16)
    UI.fonts.large = love.graphics.newFont(28)
    UI.fonts.huge = love.graphics.newFont(56)
    love.graphics.setFont(UI.fonts.small)
end

function UI.showNotification(text, col)
    table.insert(UI.notifications, 1, {
        text = text or "",
        color = col or C.cyan,
        timer = 3,
        life = 3
    })
end

function UI.addNotification(text)
    UI.showNotification(text, C.cyan)
end

function UI.showWave(wave, isBossWave, isMiniBossWave)
    local subtitle = "THREAT LEVEL: LOW"
    if wave >= 30 then
        subtitle = "THREAT LEVEL: APOCALYPSE"
    elseif wave >= 20 then
        subtitle = "THREAT LEVEL: EXTREME"
    elseif wave >= 10 then
        subtitle = "THREAT LEVEL: HIGH"
    elseif wave >= 5 then
        subtitle = "THREAT LEVEL: ELEVATED"
    end

    UI.waveCard = {
        wave = wave or 1,
        subtitle = subtitle,
        boss = isBossWave,
        mini = isMiniBossWave,
        timer = 3.2,
        life = 3.2
    }

    if isBossWave or isMiniBossWave then
        UI.shake(isBossWave and 12 or 7, 0.28)
    end
end

function UI.showBossIntro(name, title)
    UI.bossIntro = {
        name = name or "UNKNOWN",
        title = title or "HOSTILE ENTITY",
        timer = 3,
        life = 3
    }
    UI.shake(10, 0.35)
end

function UI.addDamageNumber(x, y, amount, isCrit)
    local ok, Settings =
        pcall(require, "settings")

    if ok
    and Settings.data
    and Settings.data.damageNumbers == false then
        return
    end

    table.insert(UI.damageNumbers, {
        x = x or 0,
        y = y or 0,
        vy = isCrit and -58 or -38,
        text = tostring(math.floor(amount or 0)),
        crit = isCrit,
        timer = isCrit and 1.15 or 0.85,
        life = isCrit and 1.15 or 0.85
    })
end

function UI.addPopup(x, y, text, col)
    table.insert(UI.popups, {
        x = x or 0,
        y = y or 0,
        vy = -34,
        text = text or "",
        color = col or C.green,
        timer = 1,
        life = 1
    })
end

function UI.update(dt)
    UI.time = UI.time + dt

    for i = #UI.notifications, 1, -1 do
        local n = UI.notifications[i]
        n.timer = n.timer - dt
        if n.timer <= 0 then
            table.remove(UI.notifications, i)
        end
    end

    for i = #UI.damageNumbers, 1, -1 do
        local n = UI.damageNumbers[i]
        n.timer = n.timer - dt
        n.y = n.y + n.vy * dt
        if n.timer <= 0 then
            table.remove(UI.damageNumbers, i)
        end
    end

    for i = #UI.popups, 1, -1 do
        local n = UI.popups[i]
        n.timer = n.timer - dt
        n.y = n.y + n.vy * dt
        if n.timer <= 0 then
            table.remove(UI.popups, i)
        end
    end

    if UI.waveCard then
        UI.waveCard.timer = UI.waveCard.timer - dt
        if UI.waveCard.timer <= 0 then
            UI.waveCard = nil
        end
    end

    if UI.bossIntro then
        UI.bossIntro.timer = UI.bossIntro.timer - dt
        if UI.bossIntro.timer <= 0 then
            UI.bossIntro = nil
        end
    end

    UI.objectiveCompleteTimer = math.max(0, UI.objectiveCompleteTimer - dt)
    UI.bossHurtTimer = math.max(0, UI.bossHurtTimer - dt)

    local okVirtual, Virtual =
        pcall(require, "virtual")

    local mx, my

    if okVirtual then
        mx, my = Virtual.getMousePosition()
    else
        mx, my = love.mouse.getPosition()
    end

    local okSettings, Settings =
        pcall(require, "settings")

    local trailEnabled =
        not okSettings
        or not Settings.data
        or Settings.data.cursorTrail

    if trailEnabled then
        table.insert(UI.cursorTrail, 1, {
            x = mx,
            y = my,
            life = 0.22,
            maxLife = 0.22
        })
    end

    for i = #UI.cursorTrail, 1, -1 do
        local p = UI.cursorTrail[i]
        p.life = p.life - dt

        if p.life <= 0
        or not trailEnabled then
            table.remove(UI.cursorTrail, i)
        end
    end

    if UI.shakeTimer > 0 then
        UI.shakeTimer = math.max(0, UI.shakeTimer - dt)
        if UI.shakeTimer == 0 then
            UI.shakePower = 0
        end
    end
end

function UI.drawCursor()
    local okVirtual, Virtual =
        pcall(require, "virtual")

    local mx, my

    if okVirtual then
        mx, my = Virtual.getMousePosition()
    else
        mx, my = love.mouse.getPosition()
    end

    local okSettings, Settings =
        pcall(require, "settings")

    local colorName =
        okSettings and Settings.data and Settings.data.crosshairColor
        or "Magenta"

    local palette = {
        Magenta = {0.95, 0.05, 0.85},
        Lime = {0.25, 1, 0.2},
        Yellow = {1, 0.92, 0.12},
        Pink = {1, 0.22, 0.58}
    }

    local main =
        palette[colorName] or palette.Magenta

    local accent =
        colorName == "Lime" and palette.Magenta
        or colorName == "Yellow" and palette.Pink
        or palette.Lime

    local size =
        okSettings and Settings.data and Settings.data.crosshairSize
        or 1

    local opacity =
        okSettings and Settings.data and Settings.data.crosshairOpacity
        or 1

    size = math.max(0.45, math.min(1.8, size))
    opacity = math.max(0, math.min(1, opacity))

    for _, p in ipairs(UI.cursorTrail) do
        local a = p.life / p.maxLife
        love.graphics.setColor(main[1], main[2], main[3], 0.16 * a * opacity)
        love.graphics.circle("fill", p.x, p.y, 11 * a * size)
        love.graphics.setColor(accent[1], accent[2], accent[3], 0.18 * a * opacity)
        love.graphics.circle("line", p.x, p.y, 7 * a * size)
    end

    local t = love.timer.getTime()
    local pulse = 1 + math.sin(t * 8) * 0.08

    love.graphics.setLineWidth(2)
    love.graphics.setColor(main[1], main[2], main[3], 0.9 * opacity)
    love.graphics.circle("line", mx, my, 10 * pulse * size)
    love.graphics.line(mx - 16 * size, my, mx - 5 * size, my)
    love.graphics.line(mx + 5 * size, my, mx + 16 * size, my)
    love.graphics.line(mx, my - 16 * size, mx, my - 5 * size)
    love.graphics.line(mx, my + 5 * size, mx, my + 16 * size)

    love.graphics.setColor(accent[1], accent[2], accent[3], 0.85 * opacity)
    love.graphics.circle("fill", mx, my, 3.2 * size)
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 1, 1)
end

function UI.drawPlayerHUD(player, wave, score, money, combo)
    if not player then return end

    local x, y, w, h = 18, 16, 390, 132
    local hp = player.hp or player.health or 0
    local maxHp = math.max(1, player.maxHp or player.maxHealth or 100)
    local pct = clamp(hp / maxHp, 0, 1)
    local low = pct < 0.3
    local pulse = low and (0.15 + math.sin(UI.time * 10) * 0.12) or 0
    local shownHp = ((_G.fakeHudTimer or 0) > 0) and 9999 or hp
    local shownMax = ((_G.fakeHudTimer or 0) > 0) and 9999 or maxHp

    rectPanel(x, y, w, h, low and C.red or C.cyan)

    love.graphics.setFont(UI.fonts.medium)
    color(C.white)
    love.graphics.print("PILOT", x + 78, y + 13)
    love.graphics.setFont(UI.fonts.small)
    color(C.cyan, 0.8)
    love.graphics.print("LV " .. tostring(player.level or 1), x + 78, y + 34)

    color(C.cyan, 0.14)
    love.graphics.circle("fill", x + 42, y + 45, 30)
    color(C.cyan, 0.9)
    love.graphics.circle("line", x + 42, y + 45, 30)
    color(C.green, 0.95)
    love.graphics.circle("fill", x + 42, y + 47, 14)
    color({0.02, 0.08, 0.09}, 1)
    love.graphics.circle("fill", x + 42, y + 34, 8)
    color(C.cyan, 1)
    love.graphics.rectangle("fill", x + 35, y + 32, 14, 3)

    segmentedBar(x + 78, y + 58, 286, 18, pct, low and C.red or C.green, 18, pulse)
    color(C.white)
    love.graphics.print(math.floor(shownHp) .. "/" .. math.floor(shownMax), x + 198, y + 60)

    if player.shield or player.shieldCooldown then
        segmentedBar(x + 78, y + 82, 132, 8, player.shield and 1 or 0.25, {0.25, 0.75, 1}, 8)
        color(C.cyan, 0.75)
        love.graphics.print("SHIELD", x + 218, y + 78)
    end

    if player.xp and player.xpNeeded then
        segmentedBar(x + 78, y + 98, 286, 8, player.xp / math.max(1, player.xpNeeded), C.cyan, 18)
    end

    color(C.white, 0.92)
    love.graphics.print("$" .. tostring(money or player.money or 0), x + 16, y + 98)
    love.graphics.print("KILLS " .. tostring(player.kills or 0), x + 225, y + 34)
    love.graphics.print("SCORE " .. tostring(score or player.score or player.kills or 0), x + 225, y + 18)
    love.graphics.print("COMBO " .. tostring(combo or 0), x + 300, y + 34)
    reset()
end

function UI.drawWeaponHUD(weapon)
    if not weapon then return end

    local x, y, w, h = 884, 16, 378, 130
    local rarity, rcol = weaponRarity(weapon)
    rectPanel(x, y, w, h, rcol)

    color(rcol, 0.18)
    love.graphics.rectangle("fill", x + 18, y + 66, 105, 38, 6, 6)
    color(rcol, 0.95)
    love.graphics.rectangle("line", x + 18, y + 66, 105, 38, 6, 6)
    love.graphics.rectangle("fill", x + 36, y + 81, 58, 8, 2, 2)
    love.graphics.rectangle("fill", x + 88, y + 76, 25, 5, 2, 2)
    love.graphics.circle("fill", x + 37, y + 85, 7)

    love.graphics.setFont(UI.fonts.medium)
    color(C.white)
    love.graphics.print(weapon.name or "Unknown Weapon", x + 138, y + 16)
    love.graphics.setFont(UI.fonts.small)
    color(rcol)
    love.graphics.print(rarity, x + 138, y + 40)

    love.graphics.setFont(UI.fonts.large)
    color(((_G.fakeHudTimer or 0) > 0) and C.red or C.cyan)
    local ammoText = tostring(weapon.ammo or weapon.clip or "INF")
    if weapon.magazine and weapon.ammo then
        ammoText = tostring(weapon.ammo) .. "/" .. tostring(weapon.magazine)
    end

    love.graphics.printf(((_G.fakeHudTimer or 0) > 0) and "???" or ammoText, x + 235, y + 48, 110, "right")

    if weapon.reloading
    and weapon.reloadTimer
    and weapon.reloadTime then
        segmentedBar(x + 138, y + 72, 205, 8, 1 - weapon.reloadTimer / math.max(0.01, weapon.reloadTime), C.orange, 10)
        love.graphics.setFont(UI.fonts.small)
        color(C.orange)
        love.graphics.printf("RELOADING", x + 138, y + 74, 205, "center")
    end

    love.graphics.setFont(UI.fonts.small)
    color(C.white, 0.82)
    love.graphics.print("DMG " .. tostring(math.floor(weapon.damage or 0)), x + 138, y + 88)
    love.graphics.print("RATE " .. string.format("%.2f", weapon.fireRate or 0), x + 205, y + 88)
    love.graphics.print("CRIT " .. math.floor((weapon.critChance or 0) * 100) .. "%", x + 278, y + 88)
    love.graphics.print("HEAT " .. math.floor(weapon.heat or 0), x + 138, y + 108)
    reset()
end

local function objectiveProgress(obj)
    if not obj then return 0, "" end
    if obj.type == "capture" or obj.type == "uplink" or obj.type == "escape" then
        return (obj.progress or 0) / 100, math.floor(obj.progress or 0) .. "%"
    elseif obj.type == "survive" or obj.type == "meteor" or obj.type == "assault" or obj.type == "hold" then
        local total = obj.maxDuration or math.max(1, (obj.timer or 1) + (obj.elapsed or 0))
        return 1 - (obj.timer or 0) / total, math.ceil(obj.timer or 0) .. "s"
    elseif obj.type == "generator" and obj.generators then
        local hp, maxHp = 0, 0
        for _, g in ipairs(obj.generators) do
            hp = hp + (g.hp or 0)
            maxHp = maxHp + (g.maxHp or 1)
        end
        return hp / math.max(1, maxHp), math.floor(hp) .. " HP"
    elseif obj.type == "escort" then
        return (obj.x or 0) / math.max(1, obj.goalX or 1), math.floor(obj.hp or 0) .. " HP"
    elseif obj.type == "batteries" and obj.batteries then
        return (obj.delivered or 0) / math.max(1, #obj.batteries), (obj.delivered or 0) .. "/" .. #obj.batteries
    elseif obj.type == "nests" and obj.nests then
        return 1, tostring(#obj.nests) .. " LEFT"
    elseif obj.type == "portals" and obj.portals then
        return 1, tostring(#obj.portals) .. " LEFT"
    elseif obj.type == "turrets" and obj.turrets then
        return 1, tostring(#obj.turrets) .. " LEFT"
    elseif obj.type == "elitehunt" or obj.type == "purge" then
        return (obj.kills or 0) / math.max(1, obj.needed or 1), (obj.kills or 0) .. "/" .. (obj.needed or 0)
    elseif obj.points then
        local done = 0
        for _, p in ipairs(obj.points) do
            if p.done then done = done + 1 end
        end
        return done / math.max(1, #obj.points), done .. "/" .. #obj.points
    elseif obj.hp and obj.maxHp then
        return 1 - obj.hp / math.max(1, obj.maxHp), math.floor(obj.hp) .. " HP"
    end
    return 0, ""
end

function UI.drawObjectiveHUD()
    local ok, Objectives = pcall(require, "objectives")
    local obj = ok and Objectives.current or nil
    if not obj then return end

    local x, y, w, h = 18, 158, 390, 86
    local critical = obj.hp and obj.maxHp and obj.hp < obj.maxHp * 0.3
    local accent = critical and C.red or C.cyan
    rectPanel(x, y, w, h, accent, 0.68)

    color(accent, 0.2)
    love.graphics.circle("fill", x + 38, y + 43, 24)
    color(accent, 0.9)
    love.graphics.circle("line", x + 38, y + 43, 24)
    love.graphics.rectangle("line", x + 28, y + 33, 20, 20)

    love.graphics.setFont(UI.fonts.medium)
    color(C.white)
    love.graphics.print(obj.name or "Objective", x + 76, y + 14)

    local pct, label = objectiveProgress(obj)
    segmentedBar(x + 76, y + 48, 285, 12, pct, accent, 16)
    love.graphics.setFont(UI.fonts.small)
    color(C.white, 0.9)
    love.graphics.print(label, x + 76, y + 64)

    if UI.objectiveCompleteTimer > 0 then
        glowText("OBJECTIVE COMPLETE", 0, 255, 1280, "center", C.green, UI.fonts.large, 0.25)
    end
    reset()
end

function UI.drawBoss(boss)
    local ok, Settings =
        pcall(require, "settings")

    if ok
    and Settings.data
    and Settings.data.bossHealthBar == false then
        return
    end

    if not boss or not boss.hp or not boss.maxHp then
        UI.lastBossHp = nil
        return
    end

    if UI.lastBossHp and boss.hp < UI.lastBossHp - boss.maxHp * 0.06 then
        UI.bossHurtTimer = 0.28
    end
    UI.lastBossHp = boss.hp

    local sx = UI.bossHurtTimer > 0 and love.math.random(-3, 3) or 0
    local x, y, w, h = 340 + sx, 18, 600, 66
    local pct = clamp(boss.hp / math.max(1, boss.maxHp), 0, 1)
    local accent = pct < 0.15 and C.red or C.purple
    local phase = boss.phase or 1
    local phaseText = phase >= 4 and "FINAL STAND" or phase >= 3 and "ENRAGED" or ("PHASE " .. phase)

    rectPanel(x, y, w, h, accent, 0.66)
    love.graphics.setFont(UI.fonts.medium)
    color(C.white)
    love.graphics.printf(boss.name or "Boss", x, y + 8, w, "center")
    love.graphics.setFont(UI.fonts.small)
    color(accent)
    love.graphics.printf(phaseText, x, y + 29, w, "center")
    segmentedBar(x + 45, y + 48, w - 90, 12, pct, accent, 24, pct < 0.15 and 0.15 or 0)

    for i = 1, 5 do
        local mx = x + 45 + (w - 90) * i / 6
        love.graphics.setColor(1, 1, 1, 0.28)
        love.graphics.line(mx, y + 46, mx, y + 63)
    end
    reset()
end

function UI.drawPerks(player)
    local x, y = 20, 650
    local perks = {}
    if player then
        if (player.lifesteal or 0) > 0 then perks[#perks + 1] = {"LIFE", player.lifesteal} end
        if (player.drones or 0) > 0 then perks[#perks + 1] = {"DRONE", player.drones} end
        if player.shield or player.shieldCooldown then perks[#perks + 1] = {"SHIELD", 1} end
        if (player.energy or 0) > 0 then perks[#perks + 1] = {"ENERGY", math.floor(player.energy)} end
    end

    for i, p in ipairs(perks) do
        local ix = x + (i - 1) * 58
        drawHex(ix + 22, y, 22, C.cyan, 0.1)
        love.graphics.setFont(UI.fonts.small)
        color(C.white, 0.9)
        love.graphics.printf(p[1], ix - 8, y - 7, 60, "center")
        color(C.gold)
        love.graphics.printf("x" .. tostring(p[2]), ix - 8, y + 16, 60, "center")
    end
    reset()
end

function UI.drawAbilities(player)
    local cx, y = 640, 650
    local dashCd = player and player.dashCooldownTimer or 0
    local dashMax = player and player.dashCooldown or 1
    local ready = dashCd <= 0
    local pulse = ready and (0.12 + math.sin(UI.time * 5) * 0.08) or 0

    drawHex(cx - 126, y, 30, ready and C.cyan or C.gray, 0.12 + pulse)
    color(C.white)
    love.graphics.printf("SHIFT", cx - 156, y - 8, 60, "center")
    if not ready then
        love.graphics.setColor(0, 0, 0, 0.72)
        love.graphics.circle("fill", cx - 126, y, 28 * clamp(dashCd / math.max(0.01, dashMax), 0, 1))
        color(C.white)
        love.graphics.printf(string.format("%.1f", dashCd), cx - 156, y + 14, 60, "center")
    end

    local labels = {"Q", "E", "R"}
    for i = 1, 3 do
        drawHex(cx - 42 + (i - 1) * 84, y, 28, C.purple, 0.1)
        color(C.white, 0.82)
        love.graphics.printf(labels[i], cx - 72 + (i - 1) * 84, y - 7, 60, "center")
    end
    reset()
end

local function styleRank(combo)
    combo = combo or 0
    if combo >= 300 then return "SSS", "GODLIKE" end
    if combo >= 200 then return "SS", "BULLET STORM" end
    if combo >= 100 then return "S", "UNSTOPPABLE" end
    if combo >= 50 then return "A", "RAMPAGE" end
    if combo >= 25 then return "B", "CHAOS" end
    if combo >= 10 then return "C", "CHAIN" end
    return "D", "STYLE"
end

function UI.drawCombo(combo)
    combo = combo or 0
    local rank, label = styleRank(combo)
    local x, y, w, h = 1020, 600, 230, 82
    local accent = combo >= 100 and C.gold or combo >= 50 and C.purple or C.cyan
    rectPanel(x, y, w, h, accent, 0.62)
    love.graphics.setFont(UI.fonts.large)
    color(accent)
    love.graphics.print(rank, x + 18, y + 16)
    love.graphics.setFont(UI.fonts.medium)
    color(C.white)
    love.graphics.print("COMBO " .. combo, x + 82, y + 16)
    color(accent, 0.9)
    love.graphics.print(label, x + 82, y + 40)
    reset()
end

local function hudScale()
    local ok, Settings = pcall(require, "settings")
    if ok and Settings.data then
        return clamp(Settings.data.hudScale or 1, 0.75, 1.25)
    end
    return 1
end

local function drawScaledAt(x, y, scale, fn)
    love.graphics.push()
    love.graphics.translate(math.floor(x), math.floor(y))
    love.graphics.scale(scale, scale)
    fn()
    love.graphics.pop()
end

local function scaledMargin(scale)
    return math.floor(14 * scale)
end

function UI.drawPlayerHUD(player, wave, score, money, combo)
    if not player then return end

    local s = hudScale()
    local m = scaledMargin(s)
    local bw, bh = 300, 92
    local x, y = m, m

    drawScaledAt(x, y, s, function()
        local hp = player.hp or player.health or 0
        local maxHp = math.max(1, player.maxHp or player.maxHealth or 100)
        local pct = clamp(hp / maxHp, 0, 1)
        local low = pct < 0.3
        local pulse = low and (0.12 + math.sin(UI.time * 10) * 0.1) or 0
        local hacked = ((_G.fakeHudTimer or 0) > 0) or _G.horrorFakeHealth
        local shownHp = hacked and "???" or hp
        local shownMax = hacked and "???" or maxHp

        rectPanel(0, 0, bw, bh, low and C.red or C.cyan, 0.68)

        color(C.cyan, 0.13)
        love.graphics.circle("fill", 30, 34, 21)
        color(C.cyan, 0.88)
        love.graphics.circle("line", 30, 34, 21)
        color(C.green, 0.95)
        love.graphics.circle("fill", 30, 36, 10)
        color({0.02, 0.08, 0.09}, 1)
        love.graphics.circle("fill", 30, 27, 6)
        color(C.cyan, 1)
        love.graphics.rectangle("fill", 25, 25, 10, 2)

        love.graphics.setFont(UI.fonts.small)
        color(C.white)
        love.graphics.print("PILOT  LV " .. tostring(player.level or 1), 62, 10)
        color(C.cyan, 0.82)
        love.graphics.printf("WAVE " .. tostring(wave or 1), 205, 10, 76, "right")

        segmentedBar(62, 30, 206, 13, pct, low and C.red or C.green, 14, pulse)
        color(C.white)
        local hpText =
            hacked and "???/???"
            or (math.floor(shownHp) .. "/" .. math.floor(shownMax))
        love.graphics.printf(hpText, 172, 29, 94, "right")

        if player.shield or player.shieldCooldown then
            segmentedBar(62, 49, 96, 6, player.shield and 1 or 0.25, {0.25, 0.75, 1}, 6)
            color(C.cyan, 0.72)
            love.graphics.print("SHD", 164, 44)
        end

        if player.xp and player.xpNeeded then
            segmentedBar(62, 60, 206, 6, player.xp / math.max(1, player.xpNeeded), C.cyan, 14)
        end

        color(C.white, 0.9)
        love.graphics.print("$" .. tostring(money or player.money or 0), 12, 70)
        love.graphics.print("K " .. tostring(player.kills or 0), 100, 70)
        love.graphics.print("CMB " .. tostring(combo or 0), 168, 70)
        love.graphics.printf("SC " .. tostring(score or player.score or player.kills or 0), 220, 70, 66, "right")
    end)
    reset()
end

function UI.drawObjectiveHUD()
    local ok, Objectives = pcall(require, "objectives")
    local obj = ok and Objectives.current or nil
    if not obj then return end

    local s = hudScale()
    local m = scaledMargin(s)
    local bw, bh = 300, 58
    local x, y = m, m + 100 * s

    drawScaledAt(x, y, s, function()
        local critical = obj.hp and obj.maxHp and obj.hp < obj.maxHp * 0.3
        local accent = critical and C.red or C.cyan
        rectPanel(0, 0, bw, bh, accent, 0.64)

        color(accent, 0.18)
        love.graphics.circle("fill", 25, 29, 17)
        color(accent, 0.88)
        love.graphics.circle("line", 25, 29, 17)
        love.graphics.rectangle("line", 18, 22, 14, 14)

        love.graphics.setFont(UI.fonts.small)
        color(C.white)
        love.graphics.print(obj.name or "Objective", 52, 10)

        local pct, label = objectiveProgress(obj)
        segmentedBar(52, 32, 204, 8, pct, accent, 12)
        color(C.white, 0.88)
        love.graphics.printf(label, 214, 12, 64, "right")
    end)

    if UI.objectiveCompleteTimer > 0 then
        glowText("OBJECTIVE COMPLETE", 0, 255, 1280, "center", C.green, UI.fonts.large, 0.25)
    end
    reset()
end

function UI.drawWeaponHUD(weapon)
    if not weapon then return end

    local s = hudScale()
    local m = scaledMargin(s)
    local bw, bh = 304, 88
    local x, y = 1280 - m - bw * s, m

    drawScaledAt(x, y, s, function()
        local rarity, rcol = weaponRarity(weapon)
        rectPanel(0, 0, bw, bh, rcol, 0.68)

        color(rcol, 0.16)
        love.graphics.rectangle("fill", 14, 48, 78, 26, 5, 5)
        color(rcol, 0.92)
        love.graphics.rectangle("line", 14, 48, 78, 26, 5, 5)
        love.graphics.rectangle("fill", 27, 59, 43, 5, 2, 2)
        love.graphics.rectangle("fill", 66, 55, 17, 4, 2, 2)
        love.graphics.circle("fill", 28, 62, 5)

        love.graphics.setFont(UI.fonts.small)
        color(C.white)
        love.graphics.print(weapon.name or "Unknown Weapon", 108, 11)
        color(rcol)
        love.graphics.print(rarity, 108, 28)

        love.graphics.setFont(UI.fonts.medium)
        color(((_G.fakeHudTimer or 0) > 0) and C.red or C.cyan)
        local ammoText = tostring(weapon.ammo or weapon.clip or "INF")
        if weapon.magazine and weapon.ammo then
            ammoText = tostring(weapon.ammo) .. "/" .. tostring(weapon.magazine)
        end

        love.graphics.printf(((_G.fakeHudTimer or 0) > 0) and "???" or ammoText, 194, 28, 88, "right")

        if weapon.reloading
        and weapon.reloadTimer
        and weapon.reloadTime then
            segmentedBar(108, 48, 174, 6, 1 - weapon.reloadTimer / math.max(0.01, weapon.reloadTime), C.orange, 9)
            love.graphics.setFont(UI.fonts.small)
            color(C.orange)
            love.graphics.printf("RELOADING", 108, 50, 174, "center")
        end

        love.graphics.setFont(UI.fonts.small)
        color(C.white, 0.82)
        love.graphics.print("DMG " .. tostring(math.floor(weapon.damage or 0)), 108, 62)
        love.graphics.print("RT " .. string.format("%.2f", weapon.fireRate or 0), 166, 62)
        love.graphics.print("CR " .. math.floor((weapon.critChance or 0) * 100) .. "%", 226, 62)
    end)
    reset()
end

function UI.drawPerks(player)
    local s = hudScale()
    local m = scaledMargin(s)
    local x, y = m, 720 - m - 38 * s
    local perks = {}
    if player then
        if (player.lifesteal or 0) > 0 then perks[#perks + 1] = {"LIFE", player.lifesteal} end
        if (player.drones or 0) > 0 then perks[#perks + 1] = {"DRN", player.drones} end
        if player.shield or player.shieldCooldown then perks[#perks + 1] = {"SHD", 1} end
        if (player.energy or 0) > 0 then perks[#perks + 1] = {"ENG", math.floor(player.energy)} end
    end

    drawScaledAt(x, y, s, function()
        for i, p in ipairs(perks) do
            local ix = (i - 1) * 45
            drawHex(ix + 17, 14, 16, C.cyan, 0.1)
            love.graphics.setFont(UI.fonts.small)
            color(C.white, 0.9)
            love.graphics.printf(p[1], ix - 8, 8, 50, "center")
            color(C.gold)
            love.graphics.printf("x" .. tostring(p[2]), ix - 8, 27, 50, "center")
        end
    end)
    reset()
end

function UI.drawAbilities(player)
    local s = hudScale()
    local cx, y = 640, 720 - scaledMargin(s) - 30 * s
    drawScaledAt(cx - 140 * s, y, s, function()
        local dashCd = player and player.dashCooldownTimer or 0
        local dashMax = player and player.dashCooldown or 1
        local ready = dashCd <= 0
        local pulse = ready and (0.1 + math.sin(UI.time * 5) * 0.06) or 0

        drawHex(22, 0, 23, ready and C.cyan or C.gray, 0.1 + pulse)
        love.graphics.setFont(UI.fonts.small)
        color(C.white)
        love.graphics.printf("SHIFT", -9, -6, 62, "center")
        if not ready then
            love.graphics.setColor(0, 0, 0, 0.72)
            love.graphics.circle("fill", 22, 0, 20 * clamp(dashCd / math.max(0.01, dashMax), 0, 1))
            color(C.white)
            love.graphics.printf(string.format("%.1f", dashCd), -8, 11, 60, "center")
        end

        local labels = {"Q", "E", "R"}
        for i = 1, 3 do
            local hx = 84 + (i - 1) * 58
            drawHex(hx, 0, 21, C.purple, 0.1)
            color(C.white, 0.82)
            love.graphics.printf(labels[i], hx - 30, -6, 60, "center")
        end
    end)
    reset()
end

function UI.drawCombo(combo)
    combo = combo or 0
    local s = hudScale()
    local m = scaledMargin(s)
    local bw, bh = 162, 54
    local x, y = 1280 - m - bw * s, 720 - m - bh * s
    local rank, label = styleRank(combo)
    local accent = combo >= 100 and C.gold or combo >= 50 and C.purple or C.cyan

    drawScaledAt(x, y, s, function()
        rectPanel(0, 0, bw, bh, accent, 0.58)
        love.graphics.setFont(UI.fonts.medium)
        color(accent)
        love.graphics.print(rank, 13, 12)
        love.graphics.setFont(UI.fonts.small)
        color(C.white)
        love.graphics.print("COMBO " .. combo, 64, 12)
        color(accent, 0.9)
        love.graphics.print(label, 64, 30)
    end)
    reset()
end

function UI.drawDamageNumbers()
    for _, n in ipairs(UI.damageNumbers) do
        local a = clamp(n.timer / n.life, 0, 1)
        love.graphics.setFont(n.crit and UI.fonts.large or UI.fonts.medium)
        color(n.crit and C.gold or C.white, a)
        love.graphics.print(n.crit and ("CRIT " .. n.text) or n.text, n.x, n.y)
    end
    for _, n in ipairs(UI.popups) do
        local a = clamp(n.timer / n.life, 0, 1)
        love.graphics.setFont(UI.fonts.medium)
        color(n.color, a)
        love.graphics.print(n.text, n.x, n.y)
    end
    reset()
end

function UI.drawNotifications()
    local y = 102
    for i, n in ipairs(UI.notifications) do
        local a = clamp(n.timer / (n.life or 3), 0, 1)
        local w = 390
        local x = 640 - w / 2 + (1 - a) * 80
        rectPanel(x, y, w, 30, n.color or C.cyan, 0.55 * a)
        love.graphics.setFont(UI.fonts.medium)
        color(n.color or C.cyan, a)
        love.graphics.printf(n.text, x, y + 6, w, "center")
        y = y + 38
        if i >= 4 then break end
    end
    reset()
end

function UI.drawWaveCard()
    if not UI.waveCard then return end
    local c = UI.waveCard
    local p = 1 - c.timer / c.life
    local a = clamp(math.min(p * 2, c.timer), 0, 1)
    local x = (1 - clamp(p * 3, 0, 1)) * -260
    local title = "WAVE " .. tostring(c.wave)
    if c.boss then
        title = "BOSS WAVE"
    elseif c.mini then
        title = "MINIBOSS INCOMING"
    end

    if c.boss or c.mini then
        local flashScale = 1
        local okSettings, Settings = pcall(require, "settings")
        if okSettings and Settings.data and Settings.data.reduceFlashing then
            flashScale = 0.35
        end
        love.graphics.setColor(1, 0, 0, 0.08 * a * flashScale)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
        color(C.red, 0.42 * a)
        for i = 0, 13 do
            love.graphics.line(i * 110, 0, i * 110 - 120, 92)
        end
    end

    love.graphics.setFont(c.boss and UI.fonts.huge or UI.fonts.large)
    color(c.boss and C.red or c.mini and C.orange or C.cyan, a)
    love.graphics.printf(title, x, 270, 1280, "center")
    love.graphics.setFont(UI.fonts.medium)
    color(C.white, a)
    love.graphics.printf(c.subtitle, x, 335, 1280, "center")
    reset()
end

function UI.drawBossIntro()
    if not UI.bossIntro then return end
    local b = UI.bossIntro
    local a = clamp(math.min((1 - b.timer / b.life) * 2.4, b.timer), 0, 1)
    rectPanel(360, 240, 560, 138, C.red, 0.78 * a)
    glowText("WARNING: " .. b.name, 360, 270, 560, "center", C.red, UI.fonts.large, 0.24)
    glowText(b.title, 360, 318, 560, "center", C.white, UI.fonts.medium, 0.05)
    reset()
end

function UI.drawLowHpVignette(player)
    if not player then return end
    local pct = (player.hp or 0) / math.max(1, player.maxHp or 100)
    if pct >= 0.35 then return end
    local a = (0.35 - pct) / 0.35 * (0.28 + math.sin(UI.time * 8) * 0.06)
    color(C.red, a)
    love.graphics.rectangle("fill", 0, 0, 1280, 28)
    love.graphics.rectangle("fill", 0, 692, 1280, 28)
    love.graphics.rectangle("fill", 0, 0, 28, 720)
    love.graphics.rectangle("fill", 1252, 0, 28, 720)
    reset()
end

function UI.drawShop(shopData)
    shopData = shopData or {}
    local items = shopData.items or {}
    local player = shopData.player
    local selected = shopData.selected or 1
    local perks = shopData.perks or {}
    love.graphics.setColor(0, 0, 0, 0.82)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)
    for i = 1, 18 do
        color(C.cyan, 0.04)
        love.graphics.line(0, i * 40 + math.sin(UI.time + i) * 4, 1280, i * 40)
    end
    glowText("FIELD ARMORY", 0, 54, 1280, "center", C.cyan, UI.fonts.large, 0.18)
    color(C.white, 0.85)
    love.graphics.print("CREDITS $" .. tostring(player and player.money or 0), 88, 102)
    color(C.cyan, 0.12)
    love.graphics.circle("fill", 1088, 118, 54)
    color(C.cyan, 0.9)
    love.graphics.circle("line", 1088, 118, 54)
    love.graphics.rectangle("line", 1058, 102, 60, 32)
    love.graphics.print("ARMORY AI", 1050, 176)

    local mx, my
    local okVirtual, Virtual =
        pcall(require, "virtual")

    if okVirtual then
        mx, my = Virtual.getMousePosition()
    else
        mx, my = love.mouse.getPosition()
    end
    local cardW, cardH = 250, 92
    for i, item in ipairs(items) do
        local col = i == selected and C.gold or C.cyan
        local row = math.floor((i - 1) / 3)
        local colIndex = (i - 1) % 3
        local x = 88 + colIndex * 292
        local y = 150 + row * 112
        local hover = mx >= x and mx <= x + cardW and my >= y and my <= y + cardH
        local grow = hover and 5 or 0
        rectPanel(x - grow, y - grow, cardW + grow * 2, cardH + grow * 2, hover and C.gold or col, 0.68)
        love.graphics.setFont(UI.fonts.medium)
        color(C.white)
        love.graphics.print(tostring(i) .. ". " .. (item.name or "Item"), x + 14, y + 14)
        love.graphics.setFont(UI.fonts.small)
        color(C.gold)
        love.graphics.print("$" .. tostring(((_G.fakeHudTimer or 0) > 0) and love.math.random(1, 999) or item.cost or 0), x + 16, y + 48)
        color(C.cyan, 0.8)
        love.graphics.print("BUY", x + 160, y + 48)
        love.graphics.print("LOCK", x + 202, y + 48)
    end

    if #perks > 0 then
        color(C.gold, 0.95)
        love.graphics.setFont(UI.fonts.medium)
        love.graphics.print("CHOOSE ONE FIELD PERK", 88, 520)

        for i, perk in ipairs(perks) do
            local x = 88 + (i - 1) * 292
            local y = 548
            local hover = mx >= x and mx <= x + 250 and my >= y and my <= y + 64
            local accent = shopData.perkChosen and C.gray or hover and C.gold or C.purple
            rectPanel(x, y, 250, 64, accent, 0.6)
            love.graphics.setFont(UI.fonts.medium)
            color(C.white)
            love.graphics.print(({"Q", "W", "E"})[i] .. ". " .. (perk.name or "Perk"), x + 14, y + 14)
            love.graphics.setFont(UI.fonts.small)
            color(accent, 0.85)
            love.graphics.print(shopData.perkChosen and "LOCKED" or "LEFT CLICK TO CLAIM", x + 14, y + 40)
        end
    end

    color(C.white, 0.72)
    love.graphics.print("1-9 buy  |  Q/W/E perk  |  left click works  |  SPACE leave shop", 88, 652)

    rectPanel(1010, 620, 200, 48, C.red, 0.58)
    love.graphics.setFont(UI.fonts.medium)
    color(C.white)
    love.graphics.printf("LEAVE SHOP", 1010, 636, 200, "center")
    UI.drawCursor()
    reset()
end

function UI.drawMenu(menuState)
    menuState = menuState or {}
    local options = menuState.options or {"START RUN", "SAVE FILES", "UPGRADES", "CODEX", "STATS", "SETTINGS", "MORE", "QUIT"}
    local selected = menuState.selected or 1
    local screen = menuState.screen or "main"
    love.graphics.clear(0.01, 0.015, 0.028)
    for i = 1, 90 do
        local x = (i * 149 + UI.time * 18) % 1280
        local y = (i * 83 + UI.time * 30) % 720
        color(C.cyan, 0.16)
        love.graphics.circle("fill", x, y, (i % 3) + 1)
    end
    color(C.cyan, 0.05)
    for y = 0, 720, 26 do
        love.graphics.line(0, y + (UI.time * 20) % 26, 1280, y + (UI.time * 20) % 26)
    end

    local catMenu = false
    local okSettings, Settings = pcall(require, "settings")
    if okSettings and Settings.data then
        catMenu = Settings.data.catMenu == true
    end

    if screen == "main" and catMenu then
        drawMenuCat()
    end
    if screen == "main" then
        local horrorOk, Horror =
            pcall(require, "horror")
        if horrorOk
        and Horror.drawMenuCorruption then
            Horror.drawMenuCorruption()
        end
    end
    local title =
        screen == "main" and "DOOM CHAOS"
        or screen == "upgrades" and "UPGRADE BAY"
        or screen == "codex" and "COMBAT CODEX"
        or screen == "stats" and "RUN ARCHIVE"
        or screen == "settings" and "SYSTEM SETTINGS"
        or screen == "more" and "EXTRA SYSTEMS"
        or screen == "save_files" and "SAVE FILES"
        or "DOOM CHAOS"

    local subtitle =
        screen == "main" and "HANGAR CONTROL"
        or screen == "upgrades" and "PERMANENT POWER SYSTEMS"
        or screen == "codex" and "KNOWN HOSTILE DATABASE"
        or screen == "stats" and "PERFORMANCE TELEMETRY"
        or screen == "settings" and ("DIFFICULTY: " .. tostring(menuState.difficulty or "Normal"))
        or screen == "more" and "CHALLENGES / COLLECTION / CREDITS"
        or screen == "save_files" and "RUN STORAGE"
        or "HANGAR CONTROL"

    glowText(title, 0, 58, 1280, "center", C.purple, UI.fonts.huge, 0.18)
    glowText(subtitle, 0, 130, 1280, "center", C.cyan, UI.fonts.medium, 0.08)
    local px, py = (#options > 8 and 260 or 640), (#options > 8 and 320 or 310)
    color(C.cyan, 0.16)
    love.graphics.circle("fill", px, py, 70)
    color(C.green)
    love.graphics.circle("fill", px, py + 10, 28)
    color(C.cyan)
    love.graphics.circle("fill", px, py - 25, 16)
    color(C.white)
    love.graphics.rectangle("fill", px - 13, py - 28, 26, 5)
    color(C.gray)
    love.graphics.rectangle("fill", px + 22, py + 4, 58, 8)

    local startY =
        screen == "main" and (#options > 8 and 214 or (#options > 7 and 376 or 410)) or 455

    if screen ~= "main" then
        local cards = {}

        if screen == "upgrades" then
            cards = {
                {"ARMOR PLATING", "LOCKED", "Permanent max HP and shield recovery.", C.gold},
                {"WEAPON MASTERY", "READY", "Upgrade your favorite guns between runs.", C.green},
                {"CHAOS CORE", "LOCKED", "Rare modifiers and corruption bonuses.", C.purple}
            }
        elseif screen == "codex" then
            cards = {
                {"ENEMIES", "INDEX", "Study hostile types, elites, and counters.", C.cyan},
                {"BOSSES", "WARNING", "Phase notes and attack names appear here.", C.red},
                {"OBJECTIVES", "FIELD LOG", "Generator, escort, repair, and capture data.", C.green}
            }
        elseif screen == "stats" then
            local totalKills = tostring(menuState.totalKills or 0)
            local highWave = tostring(menuState.highWave or 0)
            cards = {
                {"HIGH WAVE", highWave, "Best recorded wave reached.", C.gold},
                {"TOTAL KILLS", totalKills, "Lifetime enemy eliminations.", C.red},
                {"BOSS TIMER", "--:--", "Best boss kill time will show here.", C.purple}
            }
        elseif screen == "settings" then
            cards = {
                {"NORMAL", "LEFT PANEL", "Common settings and sliders.", C.green},
                {"ADVANCED", "SIDE PANEL", "Click the terminal button to slide it in.", C.cyan},
                {"DIFFICULTY", tostring(menuState.difficulty or "Normal"), "Threat level applies to new combat.", C.gold}
            }
        elseif screen == "more" then
            cards = {
                {"CHALLENGES", "CONTRACTS", "Special run goals and milestone hooks.", C.gold},
                {"COLLECTION", "ARSENAL", "Weapon mastery and unlock overview.", C.green},
                {"HORROR", "ARCHIVE", "Recovered files and unknown endings.", C.red}
            }
        end

        for i, card in ipairs(cards) do
            local x = 286 + (i - 1) * 238
            local y = 222
            local accent = card[4] or C.cyan
            rectPanel(x, y, 210, 136, accent, 0.46)
            color(accent, 0.12 + math.sin(UI.time * 3 + i) * 0.03)
            love.graphics.rectangle("fill", x + 10, y + 10, 190, 22)
            love.graphics.setFont(UI.fonts.medium)
            color(accent, 0.95)
            love.graphics.printf(card[1], x + 12, y + 16, 186, "center")
            love.graphics.setFont(UI.fonts.large)
            color(C.white, 0.95)
            love.graphics.printf(card[2], x + 12, y + 50, 186, "center")
            love.graphics.setFont(UI.fonts.small)
            color(C.white, 0.68)
            love.graphics.printf(card[3], x + 16, y + 94, 178, "center")
            color(accent, 0.85)
            love.graphics.line(x + 18, y + 122, x + 192, y + 122)
        end
    end

    for i, opt in ipairs(options) do
        local x, y = 450, startY + (i - 1) * 42
        local isSel = i == selected
        rectPanel(x, y, 380, 32, isSel and C.gold or C.cyan, isSel and 0.78 or 0.42)
        color(isSel and C.gold or C.white, 1)
        love.graphics.printf(opt, x, y + 8, 380, "center")
    end
    rectPanel(34, 610, 300, 72, C.cyan, 0.44)
    color(C.white, 0.85)
    love.graphics.print("HIGH WAVE  " .. tostring(menuState.highWave or 0), 54, 628)
    love.graphics.print("TOTAL KILLS " .. tostring(menuState.totalKills or 0), 54, 650)
    UI.drawCursor()
    reset()
end

function UI.drawFPS()
    local ok, Settings = pcall(require, "settings")
    if ok and Settings.data and not Settings.data.showFPS then return end
    local s = hudScale and hudScale() or 1
    local m = scaledMargin and scaledMargin(s) or 14
    local x = 1280 - m - 64 * s
    local y = 720 - m - 76 * s
    drawScaledAt(x, y, s, function()
        love.graphics.setFont(UI.fonts.small)
        color(C.white, 0.62)
        love.graphics.printf("FPS " .. love.timer.getFPS(), 0, 0, 64, "right")
    end)
    reset()
end

function UI.draw(player, weapon, a, b, score, money, combo, boss)
    local wave
    if type(a) == "table" then
        wave = b or 1
    else
        wave = a or 1
        boss = b
    end
    if not boss and type(b) == "table" and b.hp then
        boss = b
    end
    if _G.horrorHideHud then
        UI.drawDamageNumbers()
        UI.drawNotifications()
        return
    end
    UI.drawLowHpVignette(player)
    UI.drawPlayerHUD(player, wave, score, money, combo)
    UI.drawWeaponHUD(weapon)
    UI.drawObjectiveHUD()
    UI.drawBoss(boss)
    UI.drawPerks(player)
    UI.drawAbilities(player)
    UI.drawCombo(combo or 0)
    UI.drawDamageNumbers()
    UI.drawWaveCard()
    UI.drawBossIntro()
    UI.drawNotifications()
    UI.drawFPS()
    UI.drawCursor()
    reset()
end

return UI
