local Menu = {}

--------------------------------------------------
-- STATE
--------------------------------------------------

Menu.active = true
Menu.paused = false
Menu.selected = 1
Menu.screen = "main"
Menu.pageScroll = 0
Menu.saveSlot = 1
Menu.saveAction = 1
Menu.saveMessage = ""
Menu.saveMessageTimer = 0
Menu.onSaveSlot = nil
Menu.onLoadSlot = nil
Menu.onDeleteSlot = nil
Menu.onMainMenuSave = nil
Menu.onStoryStart = nil
Menu.onHorrorStart = nil

--------------------------------------------------
-- DIFFICULTY
--------------------------------------------------

Menu.difficulties = {
    {name = "Easy", multiplier = 0.75},
    {name = "Normal", multiplier = 1.0},
    {name = "Hard", multiplier = 1.5},
    {name = "Nightmare", multiplier = 2.2}
}

Menu.difficulty = 2

--------------------------------------------------
-- OPTIONS
--------------------------------------------------

Menu.options = {
    "START RUN",
    "STORY MODE",
    "SAVE FILES",
    "UPGRADES",
    "CODEX",
    "STATS",
    "SETTINGS",
    "MORE",
    "QUIT"
}

Menu.pauseOptions = {
    "RESUME",
    "QUIT"
}

local function displayOptions()
    if Menu.screen == "upgrades" then
        return {"PERMANENT UPGRADES", "WEAPON MASTERY", "BACK"}
    elseif Menu.screen == "upgrades_perm"
    or Menu.screen == "mastery"
    or Menu.screen == "run_records"
    or Menu.screen == "archive_achievements"
    or Menu.screen == "codex_enemies"
    or Menu.screen == "codex_bosses"
    or Menu.screen == "codex_objectives"
    or Menu.screen == "challenges"
    or Menu.screen == "collection"
    or Menu.screen == "horror_archive"
    or Menu.screen == "credits" then
        return {"BACK"}
    elseif Menu.screen == "codex" then
        return {"ENEMIES", "BOSSES", "OBJECTIVES", "BACK"}
    elseif Menu.screen == "stats" then
        return {"RUN RECORDS", "ACHIEVEMENTS", "BACK"}
    elseif Menu.screen == "more" then
        return {"CHALLENGES", "COLLECTION", "MEMORY ARCHIVE", "CREDITS", "BACK"}
    elseif Menu.screen == "save_files" then
        return {"BACK"}
    elseif Menu.screen == "settings" then
        return {
            "DIFFICULTY: " .. Menu.getDifficultyName(),
            "FULLSCREEN",
            "BACK"
        }
    end

    if Menu.active then
        return {
            "START RUN",
            "STORY MODE",
            "SAVE FILES",
            "UPGRADES",
            "CODEX",
            "STATS",
            "SETTINGS",
            "MORE",
            "QUIT"
        }
    end

    return {
        "RESUME",
        "QUIT"
    }
end

local function currentOptions()
    if Menu.screen ~= "main" then
        return displayOptions()
    end

    return Menu.active and Menu.options or Menu.pauseOptions
end

local function getMousePosition()
    local ok, Virtual =
        pcall(require, "virtual")

    if ok then
        return Virtual.getMousePosition()
    end

    return love.mouse.getPosition()
end

local function menuButtonAt(x, y)
    local options =
        displayOptions()

    local startY =
        Menu.screen == "main" and (#options > 8 and 214 or (#options > 7 and 376 or 410)) or 455

    for i = 1, #options do
        local bx = 450
        local by = startY + (i - 1) * 42

        if x >= bx
        and x <= bx + 380
        and y >= by
        and y <= by + 32 then
            return i
        end
    end

    return nil
end

local function isDataPage()
    return Menu.screen == "upgrades_perm"
        or Menu.screen == "mastery"
        or Menu.screen == "run_records"
        or Menu.screen == "archive_achievements"
        or Menu.screen == "codex_enemies"
        or Menu.screen == "codex_bosses"
        or Menu.screen == "codex_objectives"
        or Menu.screen == "challenges"
        or Menu.screen == "collection"
        or Menu.screen == "horror_archive"
        or Menu.screen == "credits"
end

local function isSavePage()
    return Menu.screen == "save_files"
end

local function dataPageParent()
    if Menu.screen == "upgrades_perm" or Menu.screen == "mastery" then
        return "upgrades"
    elseif Menu.screen == "run_records" or Menu.screen == "archive_achievements" then
        return "stats"
    elseif Menu.screen == "codex_enemies"
    or Menu.screen == "codex_bosses"
    or Menu.screen == "codex_objectives" then
        return "codex"
    elseif Menu.screen == "challenges"
    or Menu.screen == "collection"
    or Menu.screen == "horror_archive"
    or Menu.screen == "credits" then
        return "more"
    end
    return "main"
end

local function upgradeOrder()
    return {
        "maxHp", "damage", "fireRate", "moveSpeed", "dashCooldown",
        "pickupRange", "startingCoins", "coinGain", "xpGain", "critChance",
        "critDamage", "bulletSpeed", "bulletSize", "luck", "shopDiscount",
        "rerollDiscount", "reviveChance"
    }
end

local function dataPageCount()
    local ok, Meta = pcall(require, "meta")
    if not ok then return 1 end

    if Menu.screen == "upgrades_perm" then
        return #upgradeOrder()
    elseif Menu.screen == "mastery" then
        return #Meta.weapons
    elseif Menu.screen == "archive_achievements" then
        local n = 0
        for _ in pairs(Meta.data.achievements or {}) do n = n + 1 end
        return math.max(1, n)
    elseif Menu.screen == "codex_enemies" then
        local n = 0
        for _ in pairs(Meta.data.codex.enemies or {}) do n = n + 1 end
        return math.max(1, n)
    elseif Menu.screen == "codex_bosses" then
        local n = 0
        for _ in pairs(Meta.data.codex.bosses or {}) do n = n + 1 end
        return math.max(1, n)
    elseif Menu.screen == "codex_objectives" then
        local n = 0
        for _ in pairs(Meta.data.codex.objectives or {}) do n = n + 1 end
        return math.max(1, n)
    elseif Menu.screen == "challenges" then
        return 6
    elseif Menu.screen == "collection" then
        return #Meta.weapons
    elseif Menu.screen == "horror_archive" then
        return 8
    elseif Menu.screen == "credits" then
        return 5
    end

    return 1
end

local saveActions = {"LOAD", "SAVE", "DELETE"}

local function setSaveMessage(text)
    Menu.saveMessage = text or ""
    Menu.saveMessageTimer = 1.8
end

local function performSaveAction()
    local slot = Menu.saveSlot or 1
    local action = saveActions[Menu.saveAction or 1]

    if action == "LOAD" then
        local ok, Save = pcall(require, "save")
        if ok and Save.hasSlot and not Save.hasSlot(slot) then
            setSaveMessage("Slot " .. slot .. " is empty")
            return true
        end

        if Menu.onLoadSlot then
            Menu.onLoadSlot(slot)
            Menu.close()
            setSaveMessage("Loaded slot " .. slot)
        end
    elseif action == "SAVE" then
        if Menu.onSaveSlot then
            Menu.onSaveSlot(slot)
            setSaveMessage("Saved slot " .. slot)
        end
    elseif action == "DELETE" then
        if Menu.onDeleteSlot then
            Menu.onDeleteSlot(slot)
            setSaveMessage("Deleted slot " .. slot)
        else
            local ok, Save = pcall(require, "save")
            if ok then
                Save.reset(slot)
                setSaveMessage("Deleted slot " .. slot)
            end
        end
    end

    return true
end

--------------------------------------------------
-- BACKGROUND STARS
--------------------------------------------------

Menu.stars = {}

local function createStars()

    Menu.stars = {}

    local w = 1280
    local h = 720

    for i = 1,180 do

        Menu.stars[i] = {

            x = love.math.random() * w,
            y = love.math.random() * h,
            speed = love.math.random(25,150),
            size = love.math.random(1,3)

        }

    end

end

createStars()

--------------------------------------------------
-- HELPERS
--------------------------------------------------

function Menu.isActive()
    return Menu.active
end

function Menu.isPaused()
    return Menu.paused
end

function Menu.getDifficultyMultiplier()
    local ok, Settings =
        pcall(require, "settings")

    local name =
        ok and Settings.data and Settings.data.difficulty
        or Menu.difficulties[Menu.difficulty].name

    for _, difficulty in ipairs(Menu.difficulties) do
        if difficulty.name == name then
            return difficulty.multiplier
        end
    end

    return Menu.difficulties[Menu.difficulty].multiplier
end

function Menu.getDifficultyName()
    local ok, Settings =
        pcall(require, "settings")

    if ok
    and Settings.data
    and Settings.data.difficulty then
        return Settings.data.difficulty
    end

    return Menu.difficulties[Menu.difficulty].name
end

--------------------------------------------------
-- MENU CONTROL
--------------------------------------------------

function Menu.open()

    if Menu.onMainMenuSave then
        Menu.onMainMenuSave()
    end

    Menu.active = true
    Menu.paused = false
    Menu.selected = 1
    Menu.screen = "main"

end

function Menu.close()

    Menu.active = false
    Menu.paused = false
    Menu.selected = 1
    Menu.screen = "main"

end

function Menu.togglePause()

    if Menu.active then
        return
    end

    Menu.paused = not Menu.paused
    Menu.selected = 1
    Menu.screen = "main"

end

--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Menu.update(dt)

    local h = 720
    local w = 1280

    if Menu.saveMessageTimer > 0 then
        Menu.saveMessageTimer =
            math.max(0, Menu.saveMessageTimer - dt)
    end

    if Menu.screen == "settings" then
        local ok, Settings =
            pcall(require, "settings")

        if ok and Settings.update then
            Settings.update(dt)
        end
    elseif Menu.screen == "story" then
        local ok, Story =
            pcall(require, "story")

        if ok and Story.update then
            Story.update(dt)
        end
    end

    for _,star in ipairs(Menu.stars) do

        star.y = star.y + star.speed * dt

        if star.y > h then

            star.y = -5
            star.x = love.math.random() * w

        end

    end

    if (Menu.active or Menu.paused)
    and Menu.screen ~= "settings"
    and Menu.screen ~= "story"
    and not isSavePage()
    and not isDataPage() then
        local mx, my =
            getMousePosition()

        local index =
            menuButtonAt(mx, my)

        if index then
            local options =
                currentOptions()

            Menu.selected =
                math.min(index, #options)
        end
    end

end

local function activateSelected()
    local audioOk, Audio =
        pcall(require, "audio")

    if audioOk then
        Audio.play("shop", 0.8)
    end

    local options =
        currentOptions()

    local choice =
        options[Menu.selected]

    if choice == "START RUN" then
        Menu.close()
    elseif choice == "STORY MODE" then
        Menu.screen = "story"
        Menu.selected = 1
        local ok, Story = pcall(require, "story")
        if ok then
            Story.openMenu()
        end
    elseif choice == "BURNING MEMORY" then
        Menu.screen = "horror"
        Menu.selected = 1
        local ok, Horror = pcall(require, "horror")
        if ok then
            Horror.openWarning()
        end
    elseif choice == "Resume" then
        Menu.paused = false
    elseif choice == "RESUME" then
        Menu.paused = false
    elseif choice == "SETTINGS" then
        Menu.screen = "settings"
        Menu.selected = 1
        local ok, Settings = pcall(require, "settings")
        if ok and Settings.beginEdit then
            Settings.beginEdit()
        end
    elseif choice == "SAVE FILES" then
        Menu.screen = "save_files"
        Menu.selected = 1
        Menu.saveSlot = 1
        Menu.saveAction = 1
    elseif choice == "UPGRADES" then
        Menu.screen = "upgrades"
        Menu.selected = 1
    elseif choice == "CODEX" then
        Menu.screen = "codex"
        Menu.selected = 1
    elseif choice == "STATS" then
        Menu.screen = "stats"
        Menu.selected = 1
    elseif choice == "MORE" then
        Menu.screen = "more"
        Menu.selected = 1
    elseif choice == "BACK" then
        Menu.screen = "main"
        Menu.selected = 1
    elseif choice == "PERMANENT UPGRADES" then
        Menu.screen = "upgrades_perm"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "WEAPON MASTERY" then
        Menu.screen = "mastery"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "RUN RECORDS" then
        Menu.screen = "run_records"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "ACHIEVEMENTS" then
        Menu.screen = "archive_achievements"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "ENEMIES" then
        Menu.screen = "codex_enemies"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "BOSSES" then
        Menu.screen = "codex_bosses"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "OBJECTIVES" then
        Menu.screen = "codex_objectives"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "CHALLENGES" then
        Menu.screen = "challenges"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "COLLECTION" then
        Menu.screen = "collection"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "MEMORY ARCHIVE" then
        Menu.screen = "horror_archive"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice == "CREDITS" then
        Menu.screen = "credits"
        Menu.selected = 1
        Menu.pageScroll = 0
    elseif choice:find("DIFFICULTY") then
        Menu.difficulty = Menu.difficulty + 1

        if Menu.difficulty > #Menu.difficulties then
            Menu.difficulty = 1
        end
    elseif choice == "FULLSCREEN" then
        love.window.setFullscreen(
            not love.window.getFullscreen(),
            "desktop"
        )
    elseif choice == "Quit"
    or choice == "QUIT" then
        love.event.quit()
    end
end

--------------------------------------------------
-- FULLSCREEN
--------------------------------------------------

local function toggleFullscreen()

    local fullscreen = not love.window.getFullscreen()

    love.window.setFullscreen(fullscreen, "desktop")

    if love.resize then
        love.resize(love.graphics.getDimensions())
    end

    createStars()

end

--------------------------------------------------
-- INPUT
--------------------------------------------------

function Menu.keypressed(key)
    local audioOk, Audio =
        pcall(require, "audio")

    if key == "f11" then
        toggleFullscreen()
        if audioOk then Audio.play("ui", 0.7) end
        return
    end

    if key == "escape" and not Menu.active then
        Menu.togglePause()
        return
    end

    if not Menu.active and not Menu.paused then
        return
    end

    if Menu.screen == "settings" then
        local ok, Settings =
            pcall(require, "settings")

        if ok then
            local result =
                Settings.keypressed(key)

            if result == "back" then
                Menu.screen = "main"
                Menu.selected = 1
            end
        end

        return
    end

    if Menu.screen == "story" then
        local ok, Story =
            pcall(require, "story")

        if ok then
            local result =
                Story.keypressed(key)

            if result == "back" then
                Menu.screen = "main"
                Menu.selected = 1
            elseif result == "start" then
                if Menu.onStoryStart then
                    Menu.onStoryStart()
                end
                Menu.close()
            end
        end

        return
    end

    if Menu.screen == "horror" then
        local ok, Horror =
            pcall(require, "horror")

        if ok then
            local result =
                Horror.keypressed(key)

            if result == "back" then
                Menu.screen = "main"
                Menu.selected = 1
            elseif result == "start" then
                if Menu.onHorrorStart then
                    Menu.onHorrorStart()
                end
                Menu.close()
            end
        end

        return
    end

    if isSavePage() then
        local ok, Save = pcall(require, "save")
        local count = ok and Save.slotCount and Save.slotCount() or 5

        if key == "up" then
            Menu.saveSlot = math.max(1, (Menu.saveSlot or 1) - 1)
            Menu.selected = Menu.saveSlot
            if audioOk then Audio.play("ui", 0.45) end
        elseif key == "down" then
            Menu.saveSlot = math.min(count, (Menu.saveSlot or 1) + 1)
            Menu.selected = Menu.saveSlot
            if audioOk then Audio.play("ui", 0.45) end
        elseif key == "left" then
            Menu.saveAction = (Menu.saveAction or 1) - 1
            if Menu.saveAction < 1 then Menu.saveAction = #saveActions end
            if audioOk then Audio.play("ui", 0.45) end
        elseif key == "right" then
            Menu.saveAction = (Menu.saveAction or 1) + 1
            if Menu.saveAction > #saveActions then Menu.saveAction = 1 end
            if audioOk then Audio.play("ui", 0.45) end
        elseif key == "escape" then
            Menu.screen = "main"
            Menu.selected = 1
            return
        elseif key == "return" or key == "kpenter" then
            performSaveAction()
            if audioOk then Audio.play("shop", 0.65) end
        end

        return
    end

    if isDataPage() then
        local count = dataPageCount()

        if key == "up" then
            Menu.selected = math.max(1, Menu.selected - 1)
        elseif key == "down" then
            Menu.selected = math.min(count, Menu.selected + 1)
        elseif key == "escape" then
            Menu.screen = dataPageParent()
            Menu.selected = 1
            return
        elseif key == "return" or key == "kpenter" then
            if Menu.screen == "upgrades_perm" then
                local ok, Meta = pcall(require, "meta")
                local uiOk, UI = pcall(require, "ui")
                if ok then
                    local id = upgradeOrder()[Menu.selected]
                    local bought, msg = Meta.buyUpgrade(id)
                    if uiOk then UI.showNotification(msg, bought and {0.1, 1, 0.35} or {1, 0.2, 0.2}) end
                end
            end
        end

        local visible = 8
        if Menu.selected <= Menu.pageScroll then
            Menu.pageScroll = math.max(0, Menu.selected - 1)
        elseif Menu.selected > Menu.pageScroll + visible then
            Menu.pageScroll = Menu.selected - visible
        end

        return
    end

    local options = currentOptions()

    if key == "up" then
        Menu.selected = Menu.selected - 1
        if audioOk then Audio.play("ui", 0.45) end
    elseif key == "down" then
        Menu.selected = Menu.selected + 1
        if audioOk then Audio.play("ui", 0.45) end
    end

    if Menu.selected < 1 then
        Menu.selected = #options
    elseif Menu.selected > #options then
        Menu.selected = 1
    end

    --------------------------------------------------
    -- Difficulty Changes
    --------------------------------------------------

    if Menu.active
    and (options[Menu.selected] == "SETTINGS"
        or tostring(options[Menu.selected]):find("DIFFICULTY")) then

        if key == "left" then

            Menu.difficulty = Menu.difficulty - 1
            if audioOk then Audio.play("shop", 0.55) end

            if Menu.difficulty < 1 then
                Menu.difficulty = #Menu.difficulties
            end

            return

        elseif key == "right" then

            Menu.difficulty = Menu.difficulty + 1
            if audioOk then Audio.play("shop", 0.55) end

            if Menu.difficulty > #Menu.difficulties then
                Menu.difficulty = 1
            end

            return

        end

    end

    if key == "escape"
    and Menu.screen ~= "main" then
        Menu.screen = "main"
        Menu.selected = 1
        return
    end

    if key == "return" or key == "kpenter" then
        activateSelected()

    end
end

function Menu.mousepressed(x, y, button)
    if button ~= 1
    or not (Menu.active or Menu.paused) then
        return false
    end

    local mx, my =
        getMousePosition()

    if Menu.screen == "settings" then
        local ok, Settings =
            pcall(require, "settings")

        if ok then
            local result =
                Settings.mousepressed(button)

            if result == "back" then
                Menu.screen = "main"
                Menu.selected = 1
            end

            return result ~= false
        end
    end

    if Menu.screen == "story" then
        local ok, Story =
            pcall(require, "story")

        if ok then
            local result =
                Story.mousepressed(mx, my, button)

            if result == "back" then
                Menu.screen = "main"
                Menu.selected = 1
            elseif result == "start" then
                if Menu.onStoryStart then
                    Menu.onStoryStart()
                end
                Menu.close()
            end
        end

        return true
    end

    if Menu.screen == "horror" then
        local ok, Horror =
            pcall(require, "horror")

        if ok then
            local result =
                Horror.mousepressed(mx, my, button)

            if result == "back" then
                Menu.screen = "main"
                Menu.selected = 1
            elseif result == "start" then
                if Menu.onHorrorStart then
                    Menu.onHorrorStart()
                end
                Menu.close()
            end
        end

        return true
    end

    if isSavePage() then
        if mx >= 44 and mx <= 174 and my >= 610 and my <= 650 then
            Menu.screen = "main"
            Menu.selected = 1
            return true
        end

        local ok, Save = pcall(require, "save")
        local count = ok and Save.slotCount and Save.slotCount() or 5
        local rowX, rowY, rowW, rowH = 190, 170, 900, 70

        for slot = 1, count do
            local y = rowY + (slot - 1) * (rowH + 12)
            if mx >= rowX and mx <= rowX + rowW and my >= y and my <= y + rowH then
                Menu.saveSlot = slot
                Menu.selected = slot

                for actionIndex = 1, #saveActions do
                    local ax = rowX + rowW - 296 + (actionIndex - 1) * 94
                    if mx >= ax and mx <= ax + 82 and my >= y + 18 and my <= y + 52 then
                        Menu.saveAction = actionIndex
                        performSaveAction()
                        return true
                    end
                end

                return true
            end
        end

        return true
    end

    if isDataPage() then
        if mx >= 44 and mx <= 174 and my >= 610 and my <= 650 then
            Menu.screen = dataPageParent()
            Menu.selected = 1
            return true
        end

        local rowX, rowY, rowW, rowH = 230, 180, 820, 48
        for slot = 1, 8 do
            local index = slot + (Menu.pageScroll or 0)
            local ry = rowY + (slot - 1) * 54
            if mx >= rowX and mx <= rowX + rowW and my >= ry and my <= ry + rowH then
                Menu.selected = index
                if Menu.screen == "upgrades_perm" and mx >= rowX + rowW - 120 then
                    local ok, Meta = pcall(require, "meta")
                    local uiOk, UI = pcall(require, "ui")
                    if ok then
                        local id = upgradeOrder()[Menu.selected]
                        local bought, msg = Meta.buyUpgrade(id)
                        if uiOk then UI.showNotification(msg, bought and {0.1, 1, 0.35} or {1, 0.2, 0.2}) end
                    end
                end
                return true
            end
        end

        return true
    end

    local index =
        menuButtonAt(mx, my)

    if not index then
        return false
    end

    local options =
        currentOptions()

    Menu.selected =
        math.min(index, #options)

    activateSelected()
    return true
end
--------------------------------------------------
-- DRAW
--------------------------------------------------

local function drawSaveFilesPage()
    local ok, Save = pcall(require, "save")
    local slots = ok and Save.listSlots and Save.listSlots() or {}
    local count = ok and Save.slotCount and Save.slotCount() or 5

    love.graphics.setColor(0, 0.025, 0.035, 0.9)
    love.graphics.rectangle("fill", 150, 82, 980, 584, 8, 8)
    love.graphics.setColor(0.05, 0.95, 1, 0.78)
    love.graphics.rectangle("line", 150, 82, 980, 584, 8, 8)

    love.graphics.setColor(0.95, 0.98, 1)
    love.graphics.printf("SAVE FILES", 150, 112, 980, "center")
    love.graphics.setColor(0.55, 1, 1, 0.82)
    love.graphics.printf("Load, save, or delete run slots. Death saves start a fresh run to prevent cheese.", 150, 142, 980, "center")

    local rowX, rowY, rowW, rowH = 190, 170, 900, 70

    for slot = 1, count do
        local info = slots[slot] or {empty = true, label = "EMPTY SLOT"}
        local y = rowY + (slot - 1) * (rowH + 12)
        local selected = (Menu.saveSlot or 1) == slot

        love.graphics.setColor(0.05, 0.95, 1, selected and 0.16 or 0.055)
        love.graphics.rectangle("fill", rowX, y, rowW, rowH, 7, 7)
        love.graphics.setColor(selected and 1 or 0.05, selected and 0.68 or 0.95, selected and 0.18 or 1, selected and 1 or 0.42)
        love.graphics.rectangle("line", rowX, y, rowW, rowH, 7, 7)

        love.graphics.setColor(1, 0.72, 0.18)
        love.graphics.print("SLOT " .. slot, rowX + 18, y + 12)

        if info.empty then
            love.graphics.setColor(0.7, 0.86, 0.9, 0.75)
            love.graphics.print("EMPTY SLOT", rowX + 18, y + 38)
        else
            love.graphics.setColor(0.95, 0.98, 1)
            love.graphics.print("Wave " .. tostring(info.wave or 1) .. " | Level " .. tostring(info.level or 1) .. " | $" .. tostring(info.money or 0), rowX + 108, y + 12)
            love.graphics.setColor(info.dead and 1 or 0.55, info.dead and 0.2 or 1, info.dead and 0.25 or 1, 0.88)
            love.graphics.print((info.dead and "DEATH SAVE - loads fresh run | " or "") .. tostring(info.weapon or "Unknown"), rowX + 108, y + 38)
        end

        for actionIndex, action in ipairs(saveActions) do
            local ax = rowX + rowW - 296 + (actionIndex - 1) * 94
            local actionSelected = selected and (Menu.saveAction or 1) == actionIndex
            local danger = action == "DELETE"

            love.graphics.setColor(
                danger and 1 or 0.05,
                danger and 0.12 or 0.95,
                danger and 0.18 or 1,
                actionSelected and 0.22 or 0.08
            )
            love.graphics.rectangle("fill", ax, y + 18, 82, 34, 5, 5)
            love.graphics.setColor(
                actionSelected and 1 or (danger and 1 or 0.05),
                actionSelected and 0.72 or (danger and 0.18 or 0.95),
                actionSelected and 0.18 or (danger and 0.22 or 1),
                actionSelected and 1 or 0.68
            )
            love.graphics.rectangle("line", ax, y + 18, 82, 34, 5, 5)
            love.graphics.printf(action, ax, y + 28, 82, "center")
        end
    end

    if (Menu.saveMessageTimer or 0) > 0 then
        love.graphics.setColor(0.15, 1, 0.35, math.min(1, Menu.saveMessageTimer))
        love.graphics.printf(Menu.saveMessage or "", 150, 572, 980, "center")
    end

    love.graphics.setColor(1, 0.25, 0.22, 0.18)
    love.graphics.rectangle("fill", 44, 610, 130, 40, 6, 6)
    love.graphics.setColor(1, 0.25, 0.22)
    love.graphics.rectangle("line", 44, 610, 130, 40, 6, 6)
    love.graphics.printf("BACK", 44, 624, 130, "center")

    love.graphics.setColor(0.7, 1, 1)
    love.graphics.print("Mouse click actions | Arrows choose slot/action | Enter confirms | Escape backs out", 220, 620)
end

local function drawDataPage()
    local ok, Meta = pcall(require, "meta")
    if not ok then return end

    local title = {
        upgrades_perm = "PERMANENT UPGRADES",
        mastery = "WEAPON MASTERY",
        run_records = "RUN ARCHIVE",
        archive_achievements = "ACHIEVEMENTS",
        codex_enemies = "ENEMY CODEX",
        codex_bosses = "BOSS CODEX",
        codex_objectives = "OBJECTIVE CODEX",
        challenges = "CHALLENGE CONTRACTS",
        collection = "COLLECTION",
        horror_archive = "MEMORY ARCHIVE",
        credits = "CREDITS ROOM"
    }

    love.graphics.setColor(0, 0.025, 0.04, 0.86)
    love.graphics.rectangle("fill", 160, 92, 960, 560, 8, 8)
    love.graphics.setColor(0.05, 0.95, 1, 0.78)
    love.graphics.rectangle("line", 160, 92, 960, 560, 8, 8)
    love.graphics.setColor(0.95, 0.98, 1)
    love.graphics.printf(title[Menu.screen] or "TERMINAL", 160, 118, 960, "center")
    love.graphics.setColor(0.1, 1, 1)
    love.graphics.printf("Permanent cores: " .. tostring(Meta.data.permanentCurrency or 0), 180, 146, 920, "center")

    local rows = {}
    if Menu.screen == "upgrades_perm" then
        for _, id in ipairs(upgradeOrder()) do
            local def = Meta.upgrades[id]
            local level = Meta.getUpgradeLevel(id)
            local cap = Meta.getUpgradeCap and Meta.getUpgradeCap(id) or def[3]
            rows[#rows + 1] = {
                id = id,
                name = def[1],
                detail = def[2] .. "  Cap: " .. tostring(cap) .. "/" .. tostring(def[3]),
                value = "LV " .. level .. "/" .. def[3],
                cost = level >= def[3] and "MAX" or level >= cap and "WAVE LOCK" or ("BUY " .. Meta.getUpgradeCost(id))
            }
        end
    elseif Menu.screen == "mastery" then
        for _, name in ipairs(Meta.weapons) do
            local m = Meta.data.mastery[name] or {}
            rows[#rows + 1] = {
                name = name,
                detail = "Kills " .. tostring(m.kills or 0) .. " | Damage " .. math.floor(m.damage or 0),
                value = "LV " .. tostring(m.level or 1),
                cost = "XP " .. tostring(math.floor(m.xp or 0))
            }
        end
    elseif Menu.screen == "run_records" then
        local a = Meta.data.archive
        rows = {
            {name = "Best Wave", detail = tostring(a.bestWave or 1), value = "Record"},
            {name = "Best Time", detail = tostring(math.floor(a.bestTime or 0)) .. " sec", value = "Record"},
            {name = "Total Kills", detail = tostring(a.totalKills or 0), value = "Lifetime"},
            {name = "Bosses Killed", detail = tostring(a.totalBosses or 0), value = "Lifetime"},
            {name = "Coins Earned", detail = tostring(a.totalCoins or 0), value = "Lifetime"},
            {name = "Highest Damage", detail = tostring(math.floor(a.highestDamageDealt or 0)), value = "Best"},
            {name = "Damage Taken", detail = tostring(math.floor(a.highestDamageTaken or 0)), value = "Best"},
            {name = "Best Difficulty", detail = tostring(a.bestDifficulty or "Normal"), value = "Clear"}
        }
        for i, run in ipairs(a.lastRuns or {}) do
            rows[#rows + 1] = {
                name = "Last Run " .. i,
                detail = "Wave " .. tostring(run.wave or 1) .. " | Kills " .. tostring(run.kills or 0) .. " | Coins " .. tostring(run.coins or 0),
                value = tostring(run.difficulty or "Normal")
            }
        end
    elseif Menu.screen == "archive_achievements" then
        for _, a in pairs(Meta.data.achievements or {}) do
            rows[#rows + 1] = {
                name = a.unlocked and a.name or "LOCKED: " .. a.name,
                detail = a.description,
                value = tostring(a.progress or 0) .. "/" .. tostring(a.goal or 1),
                cost = a.unlocked and "DONE" or "LOCKED"
            }
        end
    elseif Menu.screen == "codex_enemies" then
        for name, c in pairs(Meta.data.codex.enemies or {}) do
            rows[#rows + 1] = {
                name = c.discovered and name or "UNKNOWN HOSTILE",
                detail = "HP " .. tostring(c.hp or "?") .. " | SPD " .. tostring(c.speed or "?") .. " | DMG " .. tostring(c.damage or "?"),
                value = "Kills " .. tostring(c.kills or 0),
                cost = c.behavior or "unknown"
            }
        end
        if #rows == 0 then rows[1] = {name = "UNKNOWN HOSTILE", detail = "Kill enemies to unlock codex data.", value = "LOCKED"} end
    elseif Menu.screen == "codex_bosses" then
        for name, c in pairs(Meta.data.codex.bosses or {}) do
            rows[#rows + 1] = {
                name = c.discovered and name or "UNKNOWN BOSS",
                detail = "HP " .. tostring(c.hp or "?") .. " | Phases " .. tostring(c.phases or "?") .. " | " .. tostring(c.attacks or ""),
                value = "Killed " .. tostring(c.timesKilled or 0),
                cost = c.difficulty or "unknown"
            }
        end
        if #rows == 0 then rows[1] = {name = "UNKNOWN BOSS", detail = "Fight bosses to unlock data.", value = "LOCKED"} end
    elseif Menu.screen == "codex_objectives" then
        for name, c in pairs(Meta.data.codex.objectives or {}) do
            rows[#rows + 1] = {
                name = name,
                detail = "Completed " .. tostring(c.completed or 0) .. " | Reward: " .. tostring(c.reward or "Cash/XP"),
                value = c.discovered and "KNOWN" or "LOCKED"
            }
        end
        if #rows == 0 then rows[1] = {name = "OBJECTIVE DATABASE", detail = "Complete objectives to fill this page.", value = "WAITING"} end
    elseif Menu.screen == "challenges" then
        local best = Meta.data.archive.bestWave or 1
        rows = {
            {name = "Daily Seed", detail = "Fixed run seed hook for future daily mode.", value = "READY", cost = "WAVE " .. best},
            {name = "Boss Rush", detail = "Fight boss chains after reaching wave 15.", value = best >= 15 and "UNLOCKED" or "LOCKED", cost = "W15"},
            {name = "Nightmare Trial", detail = "Survive 60 seconds on Nightmare.", value = best >= 10 and "OPEN" or "LOCKED", cost = "W10"},
            {name = "Pacifist Contract", detail = "Survive an objective wave with minimal kills.", value = "CONTRACT", cost = "SOON"},
            {name = "Speedrun Contract", detail = "Clear waves quickly for bonus archive marks.", value = "CONTRACT", cost = "SOON"},
            {name = "Endless Milestones", detail = "Special rewards every 10 waves after wave 50.", value = best >= 50 and "ACTIVE" or "LOCKED", cost = "W50"}
        }
    elseif Menu.screen == "collection" then
        for _, name in ipairs(Meta.weapons) do
            local m = Meta.data.mastery[name] or {}
            rows[#rows + 1] = {
                name = name,
                detail = "Mastery Lv " .. tostring(m.level or 1) .. " | Kills " .. tostring(m.kills or 0),
                value = "DMG " .. tostring(math.floor(m.damage or 0)),
                cost = ((m.level or 1) >= 5) and "PERK" or "BASIC"
            }
        end
    elseif Menu.screen == "horror_archive" then
        local horrorOk, Horror = pcall(require, "horror")
        if horrorOk then
            for id, entry in pairs(Horror.fileDefs or {}) do
                local unlocked = Horror.data.files and Horror.data.files[id]
                rows[#rows + 1] = {
                    name = unlocked and (entry[1] .. ": " .. entry[2]) or "UNKNOWN RECORD",
                    detail = unlocked and entry[3] or "Recover files during the hidden memory run to decrypt this entry.",
                    value = unlocked and "OPEN" or "LOCKED",
                    cost = "FILE"
                }
            end

            local endings = Horror.data.endings or {}
            rows[#rows + 1] = {
                name = "Endings",
                detail = "Escape " .. tostring(endings.escape and "YES" or "NO") ..
                    " | Corruption " .. tostring(endings.corruption and "YES" or "NO") ..
                    " | Lost " .. tostring(endings.lostForever and "YES" or "NO") ..
                    " | True " .. tostring(endings.hiddenTrue and "YES" or "NO"),
                value = "HISTORY",
                cost = "RUNS " .. tostring(Horror.data.runs or 0)
            }
            rows[#rows + 1] = {
                name = "Unknown Entity",
                detail = "Confirmed sightings: " .. tostring(Horror.data.seenEntity or 0) .. ". Most reports last under one second.",
                value = "WATCHING",
                cost = "???"
            }
        else
            rows[1] = {name = "MEMORY ARCHIVE OFFLINE", detail = "Could not read hidden-mode progression.", value = "ERROR"}
        end
    elseif Menu.screen == "credits" then
        rows = {
            {name = "Design", detail = "Neon wave shooter systems, bosses, HUD, and meta progression.", value = "DOOM CHAOS"},
            {name = "Audio Assets", detail = "Kenney audio packs and local battle themes integrated into the project.", value = "SFX"},
            {name = "Visual Style", detail = "Built with LOVE drawing calls, terminal panels, glow, and simple figures.", value = "LOVE2D"},
            {name = "Testing Note", detail = "Use Save Files and Creative F3 tools to test weapons, bosses, and waves.", value = "TOOLS"},
            {name = "Credits", detail = "Made by gaboy with Codex helping patch the chaos machine.", value = "THANKS"}
        }
    end

    local rowX, rowY, rowW, rowH = 230, 180, 820, 48
    local visible = 8
    Menu.pageScroll = math.max(0, math.min(Menu.pageScroll or 0, math.max(0, #rows - visible)))
    for slot = 1, visible do
        local index = slot + Menu.pageScroll
        local row = rows[index]
        if row then
            local y = rowY + (slot - 1) * 54
            local selected = index == Menu.selected
            love.graphics.setColor(0.05, 0.95, 1, selected and 0.18 or 0.06)
            love.graphics.rectangle("fill", rowX, y, rowW, rowH, 6, 6)
            love.graphics.setColor(selected and 1 or 0.05, selected and 0.65 or 0.95, selected and 0.15 or 1, selected and 1 or 0.45)
            love.graphics.rectangle("line", rowX, y, rowW, rowH, 6, 6)
            love.graphics.setColor(1, 1, 1)
            love.graphics.print(row.name, rowX + 16, y + 7)
            love.graphics.setColor(0.65, 1, 1)
            love.graphics.print(row.detail or "", rowX + 16, y + 26)
            love.graphics.setColor(1, 0.72, 0.18)
            love.graphics.printf(row.value or "", rowX + 500, y + 9, 130, "right")
            if row.cost then
                love.graphics.printf(row.cost, rowX + rowW - 122, y + 16, 106, "center")
            end
        end
    end

    if #rows > visible then
        love.graphics.setColor(0.05, 0.95, 1, 0.28)
        love.graphics.rectangle("fill", 1068, rowY, 8, visible * 54 - 6, 4, 4)
        love.graphics.setColor(1, 0.72, 0.18)
        love.graphics.rectangle("fill", 1068, rowY + (Menu.pageScroll / math.max(1, #rows - visible)) * 340, 8, 70, 4, 4)
    end

    love.graphics.setColor(1, 0.25, 0.22, 0.18)
    love.graphics.rectangle("fill", 44, 610, 130, 40, 6, 6)
    love.graphics.setColor(1, 0.25, 0.22)
    love.graphics.rectangle("line", 44, 610, 130, 40, 6, 6)
    love.graphics.printf("BACK", 44, 624, 130, "center")
    love.graphics.setColor(0.7, 1, 1)
    love.graphics.print("Mouse/Arrows navigate | Enter buys selected upgrades", 230, 620)
end

function Menu.draw()

    if not Menu.active and not Menu.paused then
        return
    end

    local ok, UI =
        pcall(require, "ui")

    if ok and UI.drawMenu then
        if Menu.screen == "horror" then
            local horrorOk, Horror =
                pcall(require, "horror")

            if horrorOk then
                Horror.drawOverlay()
            end

            if UI.drawCursor then
                UI.drawCursor()
            end

            return
        end

        if Menu.screen == "story" then
            local storyOk, Story =
                pcall(require, "story")

            if storyOk then
                Story.draw()
            end

            if UI.drawCursor then
                UI.drawCursor()
            end

            return
        end

        if isSavePage() then
            UI.drawMenu({
                options = {},
                selected = 1,
                screen = "save_files",
                difficulty = Menu.getDifficultyName(),
                highWave = 0,
                totalKills = 0
            })
            drawSaveFilesPage()
            if UI.drawCursor then UI.drawCursor() end
            return
        end

        if isDataPage() then
            UI.drawMenu({
                options = {},
                selected = 1,
                screen = Menu.screen,
                difficulty = Menu.getDifficultyName(),
                highWave = 0,
                totalKills = 0
            })
            drawDataPage()
            if UI.drawCursor then UI.drawCursor() end
            return
        end

        if Menu.screen == "settings" then
            UI.drawMenu({
                options = {},
                selected = 1,
                screen = "settings",
                difficulty = Menu.getDifficultyName(),
                highWave = 0,
                totalKills = 0
            })

            local settingsOk, Settings =
                pcall(require, "settings")

            if settingsOk then
                Settings.draw()
            end

            if UI.drawCursor then
                UI.drawCursor()
            end

            return
        end

        UI.drawMenu({
            options = displayOptions(),
            selected = Menu.selected,
            screen = Menu.screen,
            difficulty = Menu.getDifficultyName(),
            highWave = 0,
            totalKills = 0
        })
        return
    end

    local w = 1280
    local h = 720

    --------------------------------------------------
    -- Background
    --------------------------------------------------

    love.graphics.clear(0.03,0.03,0.08)

    for _,star in ipairs(Menu.stars) do

        love.graphics.setColor(1,1,1)

        love.graphics.circle(
            "fill",
            star.x,
            star.y,
            star.size
        )

    end

    --------------------------------------------------
    -- Glow
    --------------------------------------------------

    love.graphics.setColor(0,1,1,0.25)

    love.graphics.printf(
        "DOOM CHAOS",
        0,
        h*0.15-6,
        w,
        "center"
    )

    love.graphics.setColor(1,0,1)

    love.graphics.printf(
        "DOOM CHAOS",
        0,
        h*0.15,
        w,
        "center"
    )

    --------------------------------------------------
    -- Subtitle
    --------------------------------------------------

    love.graphics.setColor(0.3,1,1)

    love.graphics.printf(
        "SPACE SURVIVOR EDITION",
        0,
        h*0.23,
        w,
        "center"
    )

    --------------------------------------------------
    -- Options
    --------------------------------------------------

    local options =
        Menu.active
        and Menu.options
        or Menu.pauseOptions

    local startY = h*0.42
    local spacing = 65
    local boxW = 360

    for i,v in ipairs(options) do

        local text = v

        if v == "Difficulty" then

            text =
                "Difficulty : < "
                .. Menu.getDifficultyName()
                .. " >"

        end

        if i == Menu.selected then

            love.graphics.setColor(1,1,0)

            love.graphics.rectangle(
                "line",
                w/2-boxW/2,
                startY-8,
                boxW,
                42,
                6,
                6
            )

            love.graphics.printf(
                "> "..text.." <",
                0,
                startY,
                w,
                "center"
            )

        else

            love.graphics.setColor(1,1,1)

            love.graphics.printf(
                text,
                0,
                startY,
                w,
                "center"
            )

        end

        startY = startY + spacing

    end

    --------------------------------------------------
    -- Difficulty Info
    --------------------------------------------------

    if Menu.active then

        love.graphics.setColor(.7,.7,.7)

        love.graphics.printf(
            string.format(
                "Enemy Multiplier: %.2fx",
                Menu.getDifficultyMultiplier()
            ),
            0,
            h*0.72,
            w,
            "center"
        )

    end

    --------------------------------------------------
    -- Footer
    --------------------------------------------------

    love.graphics.setColor(.6,.6,.6)

    love.graphics.printf(
        "↑↓ Navigate   ←→ Change Difficulty   ENTER Select   ESC Pause   F11 Fullscreen",
        0,
        h-45,
        w,
        "center"
    )

end

--------------------------------------------------
-- WINDOW RESIZE
--------------------------------------------------

function Menu.resize()

    createStars()

end

--------------------------------------------------
-- RETURN
--------------------------------------------------

return Menu
