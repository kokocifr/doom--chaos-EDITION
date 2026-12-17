local Settings = {}

Settings.data = {

    fullscreen = false,
    vsync = true,

    showFPS = true,

    masterVolume = 1.0,
    musicVolume = 0.8,
    sfxVolume = 1.0,
    difficulty = "Normal",
    screenShake = true,
    colorblindMode = "Off",
    language = "English",
    crosshairColor = "Magenta",
    crosshairSize = 1.0,
    crosshairOpacity = 1.0,
    uiScale = 1.0,
    hudScale = 1.0,
    particleDensity = 1.0,
    bulletGlow = true,
    damageNumbers = true,
    enemyHealthBars = true,
    bossHealthBar = true,
    reduceFlashing = false,
    highContrastMode = false,
    cursorTrail = true,
    cameraSmoothing = 0.5,
    cameraZoom = 1.0,
    autoPauseUnfocused = true,
    catMenu = false
}

Settings.selected = 1
Settings.advancedSelected = 1
Settings.advancedOpen = false
Settings.advancedSlide = 0
Settings.draggingSlider = nil

local FILE = "settings.dat"

--------------------------------------------------
-- SAVE
--------------------------------------------------

function Settings.save()

    local text = "return {\n"

    for k,v in pairs(Settings.data) do

        if type(v) == "boolean" then

            text = text ..
                k .. "=" ..
                tostring(v) ..
                ",\n"

        elseif type(v) == "string" then

            text = text ..
                k .. "=" ..
                string.format("%q", v) ..
                ",\n"

        else

            text = text ..
                k .. "=" ..
                tostring(v) ..
                ",\n"
        end
    end

    text = text .. "}"

    love.filesystem.write(
        FILE,
        text
    )
end

--------------------------------------------------
-- LOAD
--------------------------------------------------

function Settings.load()

    if not love.filesystem.getInfo(FILE) then
        return
    end

    local chunk =
        love.filesystem.load(FILE)

    if not chunk then
        return
    end

    local ok, data =
        pcall(chunk)

    if not ok then
        return
    end

    for k,v in pairs(data) do
        Settings.data[k] = v
    end

    Settings.apply()
end

--------------------------------------------------
-- APPLY
--------------------------------------------------

function Settings.apply()

    love.window.setFullscreen(
        Settings.data.fullscreen
    )

    love.window.setVSync(
        Settings.data.vsync and 1 or 0
    )

    love.audio.setVolume(
        Settings.data.masterVolume
    )
end

--------------------------------------------------
-- TOGGLES
--------------------------------------------------

function Settings.toggleFullscreen()

    Settings.data.fullscreen =
        not Settings.data.fullscreen

    Settings.apply()
end

function Settings.toggleVSync()

    Settings.data.vsync =
        not Settings.data.vsync

    Settings.apply()
end

function Settings.toggleFPS()

    Settings.data.showFPS =
        not Settings.data.showFPS
end

--------------------------------------------------
-- VOLUME
--------------------------------------------------

function Settings.changeMaster(amount)

    Settings.data.masterVolume =
        math.max(
            0,
            math.min(
                1,
                Settings.data.masterVolume
                + amount
            )
        )

    Settings.apply()
end

function Settings.changeMusic(amount)

    Settings.data.musicVolume =
        math.max(
            0,
            math.min(
                1,
                Settings.data.musicVolume
                + amount
            )
        )
end

function Settings.changeSFX(amount)

    Settings.data.sfxVolume =
        math.max(
            0,
            math.min(
                1,
                Settings.data.sfxVolume
                + amount
            )
        )
end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function Settings.draw()

    local y = 140

    love.graphics.setColor(
        1,1,1
    )

    love.graphics.printf(
        "SETTINGS",
        0,
        60,
        1280,
        "center"
    )

    local lines = {

        "F - Fullscreen: " ..
        tostring(
            Settings.data.fullscreen
        ),

        "V - VSync: " ..
        tostring(
            Settings.data.vsync
        ),

        "P - Show FPS: " ..
        tostring(
            Settings.data.showFPS
        ),

        "Master Volume: " ..
        math.floor(
            Settings.data.masterVolume
            * 100
        ) .. "%",

        "Music Volume: " ..
        math.floor(
            Settings.data.musicVolume
            * 100
        ) .. "%",

        "SFX Volume: " ..
        math.floor(
            Settings.data.sfxVolume
            * 100
        ) .. "%"
    }

    for _, text in ipairs(lines) do

        love.graphics.print(
            text,
            180,
            y
        )

        y = y + 45
    end

    love.graphics.print(
        "Arrow Keys = Change Volumes",
        180,
        y + 30
    )

    love.graphics.print(
        "ESC = Back",
        180,
        y + 60
    )
end

--------------------------------------------------
-- INPUT
--------------------------------------------------

function Settings.keypressedOld(key)

    if key == "f" then
        Settings.toggleFullscreen()
    end

    if key == "v" then
        Settings.toggleVSync()
    end

    if key == "p" then
        Settings.toggleFPS()
    end

    if key == "left" then
        Settings.changeMaster(-0.05)
    end

    if key == "right" then
        Settings.changeMaster(0.05)
    end
end

--------------------------------------------------
-- REVAMPED SETTINGS TERMINAL
--------------------------------------------------

local normalItems = {
    "difficulty",
    "fullscreen",
    "vsync",
    "masterVolume",
    "musicVolume",
    "sfxVolume",
    "showFPS",
    "screenShake",
    "back"
}

local advancedItems = {
    "colorblindMode",
    "language",
    "crosshairColor",
    "crosshairSize",
    "crosshairOpacity",
    "uiScale",
    "hudScale",
    "particleDensity",
    "bulletGlow",
    "damageNumbers",
    "enemyHealthBars",
    "bossHealthBar",
    "reduceFlashing",
    "highContrastMode",
    "cursorTrail",
    "cameraSmoothing",
    "cameraZoom",
    "autoPauseUnfocused",
    "reset"
}

local labels = {
    difficulty = "Difficulty",
    fullscreen = "Fullscreen",
    vsync = "V-Sync",
    masterVolume = "Master Volume",
    musicVolume = "Music Volume",
    sfxVolume = "SFX Volume",
    showFPS = "Show FPS",
    screenShake = "Screen Shake",
    back = "Back",
    colorblindMode = "Colorblind Mode",
    language = "Language",
    crosshairColor = "Crosshair Color",
    crosshairSize = "Crosshair Size",
    crosshairOpacity = "Crosshair Opacity",
    uiScale = "UI Scale",
    hudScale = "HUD Scale",
    particleDensity = "Particle Density",
    bulletGlow = "Bullet Glow",
    damageNumbers = "Damage Numbers",
    enemyHealthBars = "Enemy Health Bars",
    bossHealthBar = "Boss Health Bar",
    reduceFlashing = "Reduce Flashing",
    highContrastMode = "High Contrast Mode",
    cursorTrail = "Cursor Trail",
    cameraSmoothing = "Camera Smoothing",
    cameraZoom = "Camera Zoom",
    autoPauseUnfocused = "Auto Pause Unfocused",
    catMenu = "Cat Menu Background",
    reset = "Reset Settings"
}

local choices = {
    difficulty = {"Easy", "Normal", "Hard", "Nightmare"},
    colorblindMode = {"Off", "Deuteranopia", "Protanopia", "Tritanopia"},
    language = {"English", "Spanish", "Portuguese"},
    crosshairColor = {"Magenta", "Lime", "Yellow", "Pink"},
    hudScale = {0.75, 0.9, 1.0, 1.1, 1.25}
}

local sliderRanges = {
    masterVolume = {0, 1},
    musicVolume = {0, 1},
    sfxVolume = {0, 1},
    crosshairSize = {0.5, 1.5},
    crosshairOpacity = {0, 1},
    uiScale = {0.5, 1.5},
    particleDensity = {0, 1},
    cameraSmoothing = {0, 1},
    cameraZoom = {0.5, 1.5}
}

local function clamp(v, a, b)
    return math.max(a, math.min(b, v))
end

local function cycleChoice(key, dir)
    local list = choices[key]
    if not list then return end

    local index = 1
    for i, value in ipairs(list) do
        if value == Settings.data[key] then
            index = i
            break
        end
    end

    index = index + dir
    if index < 1 then index = #list end
    if index > #list then index = 1 end
    Settings.data[key] = list[index]
end

local function formatValue(key)
    local value = Settings.data[key]

    if key == "back" or key == "reset" then
        return ""
    elseif type(value) == "boolean" then
        return value and "ON" or "OFF"
    elseif type(value) == "number" then
        return math.floor(value * 100) .. "%"
    end

    return tostring(value)
end

local function sliderRange(key)
    local range = sliderRanges[key]
    if not range then return nil end
    return range[1], range[2]
end

local function setSliderValue(key, mx, rowX, rowW)
    local minValue, maxValue = sliderRange(key)
    if not minValue then return false end

    local trackX = rowX + rowW - 178
    local trackW = 148
    local pct = clamp((mx - trackX) / trackW, 0, 1)
    local value = minValue + (maxValue - minValue) * pct

    Settings.data[key] = math.floor(value * 100 + 0.5) / 100
    Settings.apply()
    Settings.save()
    return true
end

local function sliderHit(mx, rowX, rowW)
    local trackX = rowX + rowW - 178
    local trackW = 148
    return mx >= trackX - 14 and mx <= trackX + trackW + 14
end

local mouseToVirtual

function Settings.apply()
    love.window.setFullscreen(Settings.data.fullscreen, "desktop")
    love.window.setVSync(Settings.data.vsync and 1 or 0)
    love.audio.setVolume(Settings.data.masterVolume)

    local ok, Audio = pcall(require, "audio")
    if ok then
        Audio.musicVolume = Settings.data.musicVolume or Audio.musicVolume
        Audio.sfxVolume = Settings.data.sfxVolume or Audio.sfxVolume

        if Audio.currentMusic then
            Audio.currentMusic:setVolume(Audio.musicVolume)
        end
    end
end

function Settings.reset()
    Settings.data.fullscreen = false
    Settings.data.vsync = true
    Settings.data.showFPS = true
    Settings.data.masterVolume = 1.0
    Settings.data.musicVolume = 0.8
    Settings.data.sfxVolume = 1.0
    Settings.data.difficulty = "Normal"
    Settings.data.screenShake = true
    Settings.data.colorblindMode = "Off"
    Settings.data.language = "English"
    Settings.data.crosshairColor = "Magenta"
    Settings.data.crosshairSize = 1.0
    Settings.data.crosshairOpacity = 1.0
    Settings.data.uiScale = 1.0
    Settings.data.hudScale = 1.0
    Settings.data.particleDensity = 1.0
    Settings.data.bulletGlow = true
    Settings.data.damageNumbers = true
    Settings.data.enemyHealthBars = true
    Settings.data.bossHealthBar = true
    Settings.data.reduceFlashing = false
    Settings.data.highContrastMode = false
    Settings.data.cursorTrail = true
    Settings.data.cameraSmoothing = 0.5
    Settings.data.cameraZoom = 1.0
    Settings.data.autoPauseUnfocused = true
    Settings.data.catMenu = false
    Settings.apply()
    Settings.save()
end

function Settings.adjust(key, dir)
    if key == "back" then
        return "back"
    elseif key == "reset" then
        Settings.reset()
        return nil
    elseif choices[key] then
        cycleChoice(key, dir)
    elseif type(Settings.data[key]) == "boolean" then
        Settings.data[key] = not Settings.data[key]
    elseif type(Settings.data[key]) == "number" then
        local minValue, maxValue = sliderRange(key)
        minValue = minValue or 0
        maxValue = maxValue or 1

        Settings.data[key] =
            clamp(Settings.data[key] + dir * 0.05, minValue, maxValue)
    end

    Settings.apply()
    Settings.save()
    return nil
end

function Settings.update(dt)
    local target = Settings.advancedOpen and 1 or 0
    Settings.advancedSlide =
        Settings.advancedSlide +
        (target - Settings.advancedSlide) *
        math.min(1, dt * 10)

    if Settings.draggingSlider then
        if love.mouse.isDown(1) then
            local mx = select(1, mouseToVirtual())
            setSliderValue(
                Settings.draggingSlider.key,
                mx,
                Settings.draggingSlider.x,
                Settings.draggingSlider.w
            )
        else
            Settings.draggingSlider = nil
        end
    end
end

function Settings.toggleAdvanced()
    Settings.advancedOpen = not Settings.advancedOpen
end

local function copyTable(src)
    local dst = {}
    for k, v in pairs(src or {}) do
        if type(v) == "table" then
            dst[k] = copyTable(v)
        else
            dst[k] = v
        end
    end
    return dst
end

function Settings.beginEdit()
    Settings.editOriginal = copyTable(Settings.data)
    Settings.dirty = false
    Settings.confirmResetAll = false
end

function Settings.cancelEdit()
    if Settings.editOriginal then
        Settings.data = copyTable(Settings.editOriginal)
        Settings.apply()
    end
    Settings.dirty = false
    Settings.confirmResetAll = false
end

function Settings.applyEdit()
    Settings.apply()
    Settings.save()
    Settings.editOriginal = copyTable(Settings.data)
    Settings.dirty = false
    Settings.applyText = "Applied!"
    Settings.applyTimer = 1.4
end

local function drawPanel(x, y, w, h)
    love.graphics.setColor(0, 0.035, 0.02, 0.88)
    love.graphics.rectangle("fill", x, y, w, h, 8, 8)
    love.graphics.setColor(0.05, 1, 0.28, 0.18)
    love.graphics.rectangle("fill", x, y, w, h, 8, 8)
    love.graphics.setColor(0.05, 1, 0.28, 0.85)
    love.graphics.rectangle("line", x, y, w, h, 8, 8)
end

local function drawItem(key, x, y, w, selected, rowH)
    rowH = rowH or 30
    local textY = y + math.max(4, (rowH - 14) / 2)
    love.graphics.setColor(0.05, 1, 0.28, selected and 0.2 or 0.06)
    love.graphics.rectangle("fill", x, y, w, rowH, 5, 5)
    love.graphics.setColor(0.05, 1, 0.28, selected and 1 or 0.45)
    love.graphics.rectangle("line", x, y, w, rowH, 5, 5)
    love.graphics.setColor(0.78, 1, 0.82)
    love.graphics.print(labels[key] or key, x + 12, textY)

    local minValue, maxValue = sliderRange(key)
    if minValue then
        local trackX = x + w - 178
        local trackY = y + rowH / 2 - 2.5
        local trackW = 148
        local value = Settings.data[key] or minValue
        local pct = clamp((value - minValue) / math.max(0.01, maxValue - minValue), 0, 1)

        love.graphics.setColor(0, 0, 0, 0.45)
        love.graphics.rectangle("fill", trackX, trackY, trackW, 5, 3, 3)
        love.graphics.setColor(0.05, 1, 0.28, 0.32)
        love.graphics.rectangle("fill", trackX, trackY, trackW, 5, 3, 3)
        love.graphics.setColor(selected and 0.55 or 0.2, 1, selected and 0.45 or 0.28, 0.9)
        love.graphics.rectangle("fill", trackX, trackY, trackW * pct, 5, 3, 3)
        love.graphics.circle("fill", trackX + trackW * pct, trackY + 2.5, selected and 8 or 6)
        love.graphics.setColor(0.78, 1, 0.82, 0.78)
        love.graphics.printf(formatValue(key), x, textY, w - 190, "right")
    else
        love.graphics.setColor(selected and 0.2 or 0.05, 1, selected and 0.35 or 0.25)
        love.graphics.printf(formatValue(key), x, textY, w - 12, "right")
    end
end

function Settings.draw()
    drawPanel(310, 135, 520, 455)
    love.graphics.setColor(0.15, 1, 0.35)
    love.graphics.printf("NORMAL SETTINGS", 310, 155, 520, "center")

    for i, key in ipairs(normalItems) do
        drawItem(key, 340, 195 + (i - 1) * 38, 460, i == Settings.selected)
    end

    drawPanel(872, 170, 220, 80)
    love.graphics.setColor(0.78, 1, 0.82)
    love.graphics.printf("ADVANCED SETTINGS", 872, 192, 220, "center")
    love.graphics.setColor(0.05, 1, 0.28, 0.8)
    love.graphics.printf(Settings.advancedOpen and "CLICK TO CLOSE" or "CLICK TO OPEN", 872, 218, 220, "center")

    local slideX = 1280 - Settings.advancedSlide * 430
    drawPanel(slideX, 80, 410, 580)
    love.graphics.setColor(0.15, 1, 0.35)
    love.graphics.printf("ADVANCED TERMINAL", slideX, 104, 410, "center")

    for i, key in ipairs(advancedItems) do
        local y = 136 + (i - 1) * 24
        if y < 635 then
            drawItem(key, slideX + 24, y, 362, Settings.advancedOpen and i == Settings.advancedSelected, 22)
        end
    end

    love.graphics.setColor(0.55, 1, 0.62)
    love.graphics.print("Mouse: click item / button   Keyboard: arrows + Enter   Tab: advanced   ESC: Back", 330, 616)
end

mouseToVirtual = function()
    local ok, Virtual = pcall(require, "virtual")
    if ok then return Virtual.getMousePosition() end
    return love.mouse.getPosition()
end

function Settings.mousepressed(button)
    if button ~= 1 then return false end
    local mx, my = mouseToVirtual()
    Settings.draggingSlider = nil

    if mx >= 872 and mx <= 1092 and my >= 170 and my <= 250 then
        Settings.toggleAdvanced()
        return true
    end

    if Settings.advancedSlide > 0.5 then
        local slideX = 1280 - Settings.advancedSlide * 430

        for i, key in ipairs(advancedItems) do
            local y = 136 + (i - 1) * 24

            if mx >= slideX + 24
            and mx <= slideX + 386
            and my >= y
            and my <= y + 22 then
                Settings.advancedSelected = i
                if sliderRange(key) and sliderHit(mx, slideX + 24, 362) then
                    Settings.draggingSlider = {
                        key = key,
                        x = slideX + 24,
                        w = 362
                    }
                    setSliderValue(key, mx, slideX + 24, 362)
                else
                    Settings.adjust(key, 1)
                end
                return true
            end
        end
    end

    for i, key in ipairs(normalItems) do
        local y = 195 + (i - 1) * 38

        if mx >= 340
        and mx <= 800
        and my >= y
        and my <= y + 30 then
            Settings.selected = i
            if key == "back" then
                return "back"
            elseif sliderRange(key) and sliderHit(mx, 340, 460) then
                Settings.draggingSlider = {
                    key = key,
                    x = 340,
                    w = 460
                }
                setSliderValue(key, mx, 340, 460)
            else
                Settings.adjust(key, 1)
            end
            return true
        end
    end

    return false
end

function Settings.keypressed(key)
    local list = Settings.advancedOpen and advancedItems or normalItems
    local index = Settings.advancedOpen and "advancedSelected" or "selected"

    if key == "up" then
        Settings[index] = Settings[index] - 1
        if Settings[index] < 1 then Settings[index] = #list end
    elseif key == "down" then
        Settings[index] = Settings[index] + 1
        if Settings[index] > #list then Settings[index] = 1 end
    elseif key == "left" then
        return Settings.adjust(list[Settings[index]], -1)
    elseif key == "right"
    or key == "return"
    or key == "kpenter" then
        return Settings.adjust(list[Settings[index]], 1)
    elseif key == "tab" then
        Settings.toggleAdvanced()
    elseif key == "escape" then
        if Settings.advancedOpen then
            Settings.advancedOpen = false
        else
            return "back"
        end
    elseif key == "f" then
        Settings.toggleFullscreen()
    elseif key == "v" then
        Settings.toggleVSync()
    elseif key == "p" then
        Settings.toggleFPS()
    end

    return nil
end

Settings.tabIndex = Settings.tabIndex or 1
Settings.scroll = Settings.scroll or 0
Settings.search = Settings.search or ""
Settings.searchFocused = false
Settings.applyTimer = 0
Settings.applyText = ""
Settings.confirmResetAll = false
Settings.tabAnim = 1

local settingDescriptions = {
    difficulty = "Changes enemy pressure and boss aggression for new combat.",
    fullscreen = "Switches between desktop fullscreen and windowed mode.",
    vsync = "Locks rendering to the display refresh rate.",
    masterVolume = "Controls every sound in the game.",
    musicVolume = "Controls battle, boss, shop, and menu music.",
    sfxVolume = "Controls weapons, hits, UI, and impact sounds.",
    showFPS = "Shows a small frame-rate counter.",
    screenShake = "Controls impact and explosion camera shake.",
    colorblindMode = "Adjusts color cues for readability.",
    language = "Selects the display language hook.",
    crosshairColor = "Changes the custom cursor/crosshair color.",
    crosshairSize = "Scales the custom cursor/crosshair.",
    crosshairOpacity = "Changes cursor/crosshair transparency.",
    uiScale = "Scales menu and interface elements.",
    hudScale = "Scales gameplay HUD elements.",
    particleDensity = "Controls how many small visual particles are spawned.",
    bulletGlow = "Toggles bullet glow effects.",
    damageNumbers = "Toggles floating damage numbers.",
    enemyHealthBars = "Toggles enemy health bars.",
    bossHealthBar = "Toggles the boss health bar.",
    reduceFlashing = "Reduces intense flashes for comfort.",
    highContrastMode = "Boosts panel and text contrast.",
    cursorTrail = "Toggles the custom cursor trail.",
    cameraSmoothing = "Controls how smoothly camera systems should move.",
    cameraZoom = "Controls camera zoom scale where supported.",
    autoPauseUnfocused = "Pauses automatically when the window loses focus.",
    catMenu = "Turns the main menu background into a neon cat."
}

local settingTabs = {
    {name = "Gameplay", icon = ">", items = {"difficulty", "screenShake", "autoPauseUnfocused"}},
    {name = "Audio", icon = "~", items = {"masterVolume", "musicVolume", "sfxVolume"}},
    {name = "Video", icon = "#", items = {"fullscreen", "vsync", "particleDensity", "bulletGlow", "cameraSmoothing", "cameraZoom"}},
    {name = "Accessibility", icon = "+", items = {"colorblindMode", "language", "reduceFlashing", "highContrastMode"}},
    {name = "Controls", icon = "*", items = {"crosshairColor", "crosshairSize", "crosshairOpacity", "cursorTrail"}},
    {name = "HUD", icon = "=", items = {"showFPS", "uiScale", "hudScale", "damageNumbers", "enemyHealthBars", "bossHealthBar"}},
    {name = "Experimental", icon = "?", items = {"screenShake", "bulletGlow", "cameraZoom", "autoPauseUnfocused", "catMenu"}}
}

local presetValues = {
    Performance = {
        vsync = true,
        particleDensity = 0.35,
        bulletGlow = false,
        damageNumbers = false,
        screenShake = false,
        reduceFlashing = true
    },
    Balanced = {
        particleDensity = 0.75,
        bulletGlow = true,
        damageNumbers = true,
        screenShake = true,
        reduceFlashing = false,
        highContrastMode = false
    },
    Visuals = {
        particleDensity = 1,
        bulletGlow = true,
        damageNumbers = true,
        screenShake = true,
        cursorTrail = true
    },
    Accessibility = {
        reduceFlashing = true,
        highContrastMode = true,
        damageNumbers = true,
        enemyHealthBars = true,
        bossHealthBar = true,
        screenShake = false
    }
}

local function activeTab()
    return settingTabs[Settings.tabIndex] or settingTabs[1]
end

local function setApplyText(text)
    Settings.applyText = text or "Applied"
    Settings.applyTimer = 1.4
end

local function markDirty(text)
    Settings.dirty = true
    Settings.applyText = text or "Previewing changes"
    Settings.applyTimer = 1.0
end

local function filteredItems()
    local tab = activeTab()
    local query = string.lower(Settings.search or "")
    local items = {}

    for _, key in ipairs(tab.items) do
        local label = string.lower(labels[key] or key)
        local desc = string.lower(settingDescriptions[key] or "")

        if query == ""
        or label:find(query, 1, true)
        or desc:find(query, 1, true) then
            table.insert(items, key)
        end
    end

    return items
end

local function setTab(index)
    Settings.tabIndex = clamp(index, 1, #settingTabs)
    Settings.data.lastSettingsTab = Settings.tabIndex
    Settings.selected = 1
    Settings.scroll = 0
    Settings.tabAnim = 0
    Settings.confirmResetAll = false
end

local function applyPreset(name)
    local preset = presetValues[name]
    if not preset then return end

    for key, value in pairs(preset) do
        Settings.data[key] = value
    end

    Settings.apply()
    markDirty(name .. " preset preview")
end

local function resetKeys(keys)
    local defaults = {
        fullscreen = false,
        vsync = true,
        showFPS = true,
        masterVolume = 1,
        musicVolume = 0.8,
        sfxVolume = 1,
        difficulty = "Normal",
        screenShake = true,
        colorblindMode = "Off",
        language = "English",
        crosshairColor = "Magenta",
        crosshairSize = 1,
        crosshairOpacity = 1,
        uiScale = 1,
        hudScale = 1,
        particleDensity = 1,
        bulletGlow = true,
        damageNumbers = true,
        enemyHealthBars = true,
        bossHealthBar = true,
        reduceFlashing = false,
        highContrastMode = false,
        cursorTrail = true,
        cameraSmoothing = 0.5,
        cameraZoom = 1,
        autoPauseUnfocused = true,
        catMenu = false
    }

    for _, key in ipairs(keys) do
        if defaults[key] ~= nil then
            Settings.data[key] = defaults[key]
        end
    end

    Settings.apply()
    markDirty("Reset preview")
end

local oldSettingsLoad = Settings.load
function Settings.load()
    if oldSettingsLoad then
        oldSettingsLoad()
    end

    if Settings.data.lastSettingsTab then
        Settings.tabIndex = clamp(Settings.data.lastSettingsTab, 1, #settingTabs)
    end
end

local function changeSetting(key, dir)
    local oldSave = Settings.save
    Settings.save = function() end
    local result = Settings.adjust(key, dir)
    Settings.save = oldSave
    Settings.dirty = true
    setApplyText((labels[key] or key) .. " preview")
    return result
end

function Settings.update(dt)
    Settings.tabAnim = clamp((Settings.tabAnim or 1) + dt * 8, 0, 1)
    Settings.applyTimer = math.max(0, (Settings.applyTimer or 0) - dt)

    if Settings.draggingSlider then
        if love.mouse.isDown(1) then
            local mx = select(1, mouseToVirtual())
            local key = Settings.draggingSlider.key
            local trackX = Settings.draggingSlider.trackX
            local trackW = Settings.draggingSlider.trackW
            local low, high = sliderRange(key)
            local pct = clamp((mx - trackX) / trackW, 0, 1)
            Settings.data[key] = math.floor((low + (high - low) * pct) * 100 + 0.5) / 100
            Settings.apply()
            markDirty((labels[key] or key) .. " preview")
        else
            Settings.draggingSlider = nil
        end
    end
end

local function drawSettingsButton(text, x, y, w, h, active, accent)
    accent = accent or {0.05, 1, 0.28}
    love.graphics.setColor(accent[1], accent[2], accent[3], active and 0.26 or 0.08)
    love.graphics.rectangle("fill", x, y, w, h, 6, 6)
    love.graphics.setColor(accent[1], accent[2], accent[3], active and 1 or 0.42)
    love.graphics.rectangle("line", x, y, w, h, 6, 6)
    love.graphics.setColor(active and 0.95 or 0.7, 1, active and 0.85 or 0.78)
    love.graphics.printf(text, x, y + h / 2 - 7, w, "center")
end

function Settings.draw()
    local mx, my = mouseToVirtual()
    local x, y, w, h = 130, 92, 1020, 560
    local leftW = 178
    local tab = activeTab()
    local items = filteredItems()
    local visible = 8
    local maxScroll = math.max(0, #items - visible)
    Settings.scroll = clamp(Settings.scroll or 0, 0, maxScroll)

    drawPanel(x, y, w, h)
    love.graphics.setColor(0.14, 1, 0.36)
    love.graphics.printf("SYSTEM SETTINGS", x, y + 18, w, "center")
    love.graphics.setColor(0.72, 1, 0.76)
    love.graphics.printf("Tabbed control terminal", x, y + 42, w, "center")

    for i, itemTab in ipairs(settingTabs) do
        local ty = y + 82 + (i - 1) * 50
        local selected = i == Settings.tabIndex
        drawSettingsButton(itemTab.icon .. "  " .. itemTab.name, x + 20, ty, leftW - 28, 38, selected)
    end

    local contentX = x + leftW + 18
    local contentY = y + 84
    love.graphics.setColor(0.03, 0.08, 0.055, 0.72)
    love.graphics.rectangle("fill", contentX, contentY, 780, 420, 7, 7)
    love.graphics.setColor(0.05, 1, 0.28, 0.38 + Settings.tabAnim * 0.3)
    love.graphics.rectangle("line", contentX, contentY, 780, 420, 7, 7)

    love.graphics.setColor(0.15, 1, 0.35)
    love.graphics.printf(tab.icon .. "  " .. tab.name, contentX + 16, contentY + 16, 260, "left")
    love.graphics.setColor(0.55, 1, 0.62)
    love.graphics.print("Section", contentX + 18, contentY + 40)

    local searchX, searchY = contentX + 430, contentY + 14
    love.graphics.setColor(0, 0, 0, 0.38)
    love.graphics.rectangle("fill", searchX, searchY, 320, 34, 6, 6)
    love.graphics.setColor(0.05, 1, 0.28, Settings.searchFocused and 1 or 0.42)
    love.graphics.rectangle("line", searchX, searchY, 320, 34, 6, 6)
    love.graphics.setColor(0.75, 1, 0.78)
    love.graphics.print((Settings.searchFocused and "> " or "? ") .. ((Settings.search or "") ~= "" and Settings.search or "search settings"), searchX + 12, searchY + 10)

    local rowX = contentX + 22
    local rowY = contentY + 70
    local rowW = 708
    local rowH = 38
    local hoverKey = nil

    for slot = 1, visible do
        local index = slot + Settings.scroll
        local key = items[index]
        if key then
            local ry = rowY + (slot - 1) * 42
            local selected = index == Settings.selected
            if mx >= rowX and mx <= rowX + rowW and my >= ry and my <= ry + rowH then
                hoverKey = key
            end

            love.graphics.setColor(0.05, 1, 0.28, selected and 0.22 or hoverKey == key and 0.15 or 0.055)
            love.graphics.rectangle("fill", rowX, ry, rowW, rowH, 5, 5)
            love.graphics.setColor(selected and 0.95 or 0.05, 1, selected and 0.5 or 0.28, selected and 1 or 0.5)
            love.graphics.rectangle("line", rowX, ry, rowW, rowH, 5, 5)
            love.graphics.setColor(0.78, 1, 0.82)
            love.graphics.print(labels[key] or key, rowX + 14, ry + 7)
            love.graphics.setColor(0.44, 1, 0.58, 0.78)
            love.graphics.print(settingDescriptions[key] or "", rowX + 14, ry + 22)

            local minValue, maxValue = sliderRange(key)
            if minValue then
                local trackX = rowX + rowW - 220
                local pct = clamp(((Settings.data[key] or minValue) - minValue) / math.max(0.01, maxValue - minValue), 0, 1)
                love.graphics.setColor(0, 0, 0, 0.5)
                love.graphics.rectangle("fill", trackX, ry + 16, 142, 6, 3, 3)
                love.graphics.setColor(0.1, 1, 0.32, 0.88)
                love.graphics.rectangle("fill", trackX, ry + 16, 142 * pct, 6, 3, 3)
                love.graphics.circle("fill", trackX + 142 * pct, ry + 19, selected and 8 or 6)
                love.graphics.setColor(0.8, 1, 0.84)
                love.graphics.printf(formatValue(key), rowX + rowW - 70, ry + 11, 58, "right")
            elseif choices[key] or type(Settings.data[key]) == "boolean" then
                love.graphics.setColor(0.12, 1, 0.34)
                love.graphics.print("<", rowX + rowW - 122, ry + 11)
                love.graphics.printf(formatValue(key), rowX + rowW - 104, ry + 11, 80, "center")
                love.graphics.print(">", rowX + rowW - 18, ry + 11)
            else
                love.graphics.setColor(0.8, 1, 0.84)
                love.graphics.printf(formatValue(key), rowX, ry + 11, rowW - 16, "right")
            end
        end
    end

    if #items > visible then
        local barX = contentX + 748
        local barY = rowY
        local barH = visible * 42 - 4
        love.graphics.setColor(0, 0, 0, 0.35)
        love.graphics.rectangle("fill", barX, barY, 8, barH, 4, 4)
        love.graphics.setColor(0.08, 1, 0.28, 0.9)
        love.graphics.rectangle("fill", barX, barY + (Settings.scroll / maxScroll) * (barH - 58), 8, 58, 4, 4)
    end

    local presets = {"Performance", "Balanced", "Visuals", "Accessibility"}
    for i, preset in ipairs(presets) do
        drawSettingsButton(preset, contentX + (i - 1) * 132, contentY + 438, 122, 32, false)
    end

    drawSettingsButton("Apply", contentX + 510, contentY + 438, 76, 32, Settings.dirty, {0.1, 1, 0.28})
    drawSettingsButton("Cancel", contentX + 596, contentY + 438, 82, 32, false, {1, 0.75, 0.15})
    drawSettingsButton(Settings.confirmResetAll and "Confirm" or "Reset", contentX + 688, contentY + 438, 82, 32, Settings.confirmResetAll, {1, 0.2, 0.18})

    drawSettingsButton("BACK", x + 22, y + h - 58, 130, 38, true, {1, 0.25, 0.22})
    love.graphics.setColor(0.02, 0.02, 0.015, 0.78)
    love.graphics.circle("fill", x + w - 30, y + 28, 16)
    love.graphics.setColor(0.85, 0.12, 0.18, 0.88)
    love.graphics.circle("line", x + w - 30, y + 28, 16)
    love.graphics.printf("?", x + w - 42, y + 18, 24, "center")
    love.graphics.setColor(0.6, 1, 0.68)
    love.graphics.print("Mouse: click tabs, sliders, buttons   Keyboard: arrows/Enter   / search   ESC back", x + 182, y + h - 45)

    if Settings.applyTimer > 0 then
        love.graphics.setColor(0.2, 1, 0.42, Settings.applyTimer)
        love.graphics.printf(Settings.applyText, contentX, y + h - 75, 780, "center")
    end

    local tooltipKey = hoverKey or items[Settings.selected]
    if tooltipKey then
        local tx = math.min(mx + 18, 965)
        local ty = math.min(my + 18, 590)
        love.graphics.setColor(0, 0.035, 0.02, 0.94)
        love.graphics.rectangle("fill", tx, ty, 270, 54, 6, 6)
        love.graphics.setColor(0.05, 1, 0.28, 0.82)
        love.graphics.rectangle("line", tx, ty, 270, 54, 6, 6)
        love.graphics.setColor(0.8, 1, 0.84)
        love.graphics.printf(settingDescriptions[tooltipKey] or labels[tooltipKey] or tooltipKey, tx + 10, ty + 10, 250, "left")
    end
end

function Settings.mousepressed(button)
    if button ~= 1 then return false end
    local mx, my = mouseToVirtual()
    local x, y, w, h = 130, 92, 1020, 560
    local leftW = 178
    local contentX = x + leftW + 18
    local contentY = y + 84

    Settings.searchFocused = false

    local secretX, secretY = x + w - 30, y + 28
    if (mx - secretX) * (mx - secretX) + (my - secretY) * (my - secretY) <= 18 * 18 then
        if Settings.onSecretMode then
            Settings.onSecretMode()
        end
        return "secret"
    end

    if mx >= x + 22 and mx <= x + 152 and my >= y + h - 58 and my <= y + h - 20 then
        Settings.cancelEdit()
        return "back"
    end

    for i = 1, #settingTabs do
        local ty = y + 82 + (i - 1) * 50
        if mx >= x + 20 and mx <= x + leftW - 8 and my >= ty and my <= ty + 38 then
            setTab(i)
            return true
        end
    end

    if mx >= contentX + 430 and mx <= contentX + 750 and my >= contentY + 14 and my <= contentY + 48 then
        Settings.searchFocused = true
        return true
    end

    local presets = {"Performance", "Balanced", "Visuals", "Accessibility"}
    for i, preset in ipairs(presets) do
        local bx = contentX + (i - 1) * 132
        if mx >= bx and mx <= bx + 122 and my >= contentY + 438 and my <= contentY + 470 then
            applyPreset(preset)
            return true
        end
    end

    if mx >= contentX + 510 and mx <= contentX + 586 and my >= contentY + 438 and my <= contentY + 470 then
        Settings.applyEdit()
        return true
    end

    if mx >= contentX + 596 and mx <= contentX + 678 and my >= contentY + 438 and my <= contentY + 470 then
        Settings.cancelEdit()
        setApplyText("Canceled changes")
        return true
    end

    if mx >= contentX + 688 and mx <= contentX + 770 and my >= contentY + 438 and my <= contentY + 470 then
        if Settings.confirmResetAll then
            local allKeys = {}
            for _, group in ipairs(settingTabs) do
                for _, key in ipairs(group.items) do
                    table.insert(allKeys, key)
                end
            end
            resetKeys(allKeys)
            Settings.dirty = true
            Settings.confirmResetAll = false
            markDirty("Reset preview")
        else
            Settings.confirmResetAll = true
            setApplyText("Click again to confirm")
        end
        return true
    end

    local items = filteredItems()
    local rowX = contentX + 22
    local rowY = contentY + 70
    local rowW = 708

    for slot = 1, 8 do
        local index = slot + (Settings.scroll or 0)
        local key = items[index]
        local ry = rowY + (slot - 1) * 42

        if key and mx >= rowX and mx <= rowX + rowW and my >= ry and my <= ry + 38 then
            Settings.selected = index
            Settings.confirmResetAll = false

            local minValue = sliderRange(key)
            if minValue and mx >= rowX + rowW - 236 then
                local trackX = rowX + rowW - 220
                local trackW = 142
                local low, high = sliderRange(key)
                local pct = clamp((mx - trackX) / trackW, 0, 1)
                Settings.data[key] = math.floor((low + (high - low) * pct) * 100 + 0.5) / 100
                Settings.apply()
                Settings.draggingSlider = {key = key, trackX = trackX, trackW = trackW}
                markDirty((labels[key] or key) .. " preview")
            else
                changeSetting(key, 1)
            end
            return true
        end
    end

    return true
end

function Settings.keypressed(key)
    local items = filteredItems()

    if Settings.searchFocused then
        if key == "escape" then
            Settings.searchFocused = false
            return nil
        elseif key == "backspace" then
            Settings.search = string.sub(Settings.search or "", 1, -2)
            Settings.selected = 1
            Settings.scroll = 0
        elseif key == "space" then
            Settings.search = (Settings.search or "") .. " "
        elseif #key == 1 then
            Settings.search = (Settings.search or "") .. key
            Settings.selected = 1
            Settings.scroll = 0
        end
        return nil
    end

    if key == "escape" then
        Settings.cancelEdit()
        return "back"
    elseif key == "?" then
        if Settings.onSecretMode then
            Settings.onSecretMode()
        end
        return "secret"
    elseif key == "tab" then
        setTab(Settings.tabIndex % #settingTabs + 1)
    elseif key == "/" then
        Settings.searchFocused = true
    elseif key == "up" then
        Settings.selected = math.max(1, (Settings.selected or 1) - 1)
    elseif key == "down" then
        Settings.selected = math.min(#items, (Settings.selected or 1) + 1)
    elseif key == "left" then
        if items[Settings.selected] then changeSetting(items[Settings.selected], -1) end
    elseif key == "right" or key == "return" or key == "kpenter" then
        if items[Settings.selected] then changeSetting(items[Settings.selected], 1) end
    elseif key == "a" then
        Settings.applyEdit()
    elseif key == "c" then
        Settings.cancelEdit()
        setApplyText("Canceled changes")
    end

    local visible = 8
    if Settings.selected <= (Settings.scroll or 0) then
        Settings.scroll = math.max(0, Settings.selected - 1)
    elseif Settings.selected > (Settings.scroll or 0) + visible then
        Settings.scroll = Settings.selected - visible
    end

    return nil
end

if Settings.data.lastSettingsTab then
    Settings.tabIndex = clamp(Settings.data.lastSettingsTab, 1, #settingTabs)
end

return Settings
