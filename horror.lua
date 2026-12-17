local Horror = {}

local FILE = "horror_progression.dat"

Horror.enabled = false
Horror.warning = false
Horror.accepted = false
Horror.deathActive = false
Horror.deathTimer = 0
Horror.deathData = nil
Horror.time = 0
Horror.darkness = 0
Horror.glitchTimer = 0
Horror.freezeTimer = 0
Horror.fakeHudTimer = 0
Horror.silenceTimer = 0
Horror.ambientTimer = 4
Horror.entity = nil
Horror.entityTimer = 22
Horror.fakeMessage = nil
Horror.fakeMessageTimer = 0
Horror.collectibles = {}
Horror.assets = {}
Horror.assetPulse = 0

Horror.data = {
    runs = 0,
    deaths = 0,
    longestTime = 0,
    files = {},
    endings = {},
    seenEntity = 0,
    previousMessages = {}
}

Horror.fileDefs = {
    crew_01 = {"Crew Log", "The Night Shift", "The station lights turn off in patterns. Someone is answering from inside the dark."},
    voice_01 = {"Voice Log", "Breathing Channel", "A radio track contains breathing that does not match any crew member."},
    security_01 = {"Security Footage", "Frame 1187", "A tall silhouette appears behind a sealed blast door for exactly one frame."},
    ai_01 = {"Corrupted AI Message", "Apology Loop", "The AI repeats 'I let it in' for six hours before deleting the record."},
    diary_01 = {"Personal Diary", "Do Not Look Back", "A technician wrote that the thing only moves when nobody admits seeing it."},
    unknown_01 = {"Unknown Recording", "You Were Never Alone", "The recording is silent until your own player name is spoken backward."}
}

local horrorObjectives = {
    "Restore Emergency Power",
    "Escape the Blackout",
    "Destroy Corrupted Terminals",
    "Survive Until Rescue Arrives",
    "Seal the Breach",
    "Find Missing Crew Logs"
}

local function serialize(value, indent)
indent = indent or ""
local t = type(value)
if t == "number" or t == "boolean" then return tostring(value) end
    if t == "string" then return string.format("%q", value) end
        if t ~= "table" then return "nil" end

            local out = {"{"}
            local nextIndent = indent .. "  "
            for k, v in pairs(value) do
                local key = type(k) == "string" and k:match("^[_%a][_%w]*$") and k
                or "[" .. serialize(k, nextIndent) .. "]"
                out[#out + 1] = "\n" .. nextIndent .. key .. " = " .. serialize(v, nextIndent) .. ","
                end
                out[#out + 1] = "\n" .. indent .. "}"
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

                                local function addMessage(text, duration)
                                Horror.fakeMessage = text
                                Horror.fakeMessageTimer = duration or 1.7
                                end

                                function Horror.load()
                                if love.filesystem.getInfo(FILE) then
                                    local chunk = love.filesystem.load(FILE)
                                    if chunk then
                                        local ok, data = pcall(chunk)
                                        if ok and type(data) == "table" then
                                            merge(Horror.data, data)
                                            end
                                            end
                                            end

                                            local names = {"A5", "A4", "Outside", "Inside_E", "Inside_D", "Inside_C"}
                                            for _, name in ipairs(names) do
                                                local path = "assets/horror/" .. name .. ".png"
                                                if love.filesystem.getInfo(path) then
                                                    local ok, img = pcall(love.graphics.newImage, path)
                                                    if ok and img then
                                                        Horror.assets[name] = img
                                                        img:setFilter("nearest", "nearest")
                                                        end
                                                        end
                                                        end
                                                        end

                                                        function Horror.save()
                                                        love.filesystem.write(FILE, "return " .. serialize(Horror.data))
                                                        end

                                                        function Horror.openWarning()
                                                        Horror.warning = true
                                                        Horror.accepted = false
                                                        end

                                                        function Horror.isWarning()
                                                        return Horror.warning == true
                                                        end

                                                        function Horror.isActive()
                                                        return Horror.enabled == true
                                                        end

                                                        function Horror.start()
                                                        Horror.warning = false
                                                        Horror.accepted = true
                                                        Horror.enabled = true
                                                        Horror.deathActive = false
                                                        Horror.time = 0
                                                        Horror.darkness = 0
                                                        Horror.glitchTimer = 0.8
                                                        Horror.freezeTimer = 0
                                                        Horror.fakeHudTimer = 0
                                                        Horror.silenceTimer = 2
                                                        Horror.ambientTimer = 3
                                                        Horror.entityTimer = love.math.random(35, 75)
                                                        Horror.entity = nil
                                                        Horror.collectibles = {}
                                                        _G.horrorMode = true
                                                        _G.memoryMode = true
                                                        _G.horrorHideHud = false
                                                        _G.horrorFakeHealth = false
                                                        addMessage("You remember this room.", 3.2)
                                                        Horror.data.runs = (Horror.data.runs or 0) + 1
                                                        Horror.save()
                                                        end

                                                        function Horror.stop()
                                                        Horror.enabled = false
                                                        Horror.warning = false
                                                        Horror.deathActive = false
                                                        _G.horrorMode = false
                                                        _G.memoryMode = false
                                                        _G.horrorHideHud = false
                                                        _G.horrorFakeHealth = false
                                                        end

                                                        local function spawnCollectible()
                                                        local ids = {}
                                                        for id in pairs(Horror.fileDefs) do
                                                            if not Horror.data.files[id] then
                                                                ids[#ids + 1] = id
                                                                end
                                                                end
                                                                if #ids == 0 then return end
                                                                    Horror.collectibles[#Horror.collectibles + 1] = {
                                                                        id = ids[love.math.random(1, #ids)],
                                                                        x = love.math.random(120, 1160),
                                                                        y = love.math.random(110, 640),
                                                                        pulse = love.math.random() * 6.28
                                                                    }
                                                                    end

                                                                    local function triggerFakeEvent()
                                                                    local roll = love.math.random(1, 8)
                                                                    Horror.glitchTimer = love.math.random() * 0.5 + 0.25

                                                                    if roll == 1 then
                                                                        _G.horrorHideHud = true
                                                                        Horror.fakeHudTimer = 1.4
                                                                        addMessage("OBJECTIVE SIGNAL LOST")
                                                                        elseif roll == 2 then
                                                                            _G.horrorFakeHealth = true
                                                                            Horror.fakeHudTimer = 1.2
                                                                            addMessage("VITALS: ???")
                                                                            elseif roll == 3 then
                                                                                addMessage("Connection Lost...")
                                                                                elseif roll == 4 then
                                                                                    addMessage("ERROR: observer_count = 2")
                                                                                    elseif roll == 5 then
                                                                                        Horror.freezeTimer = 0.22
                                                                                        addMessage("TIME DESYNC")
                                                                                        elseif roll == 6 then
                                                                                            addMessage("DO NOT TRUST THE OBJECTIVE")
                                                                                            elseif roll == 7 then
                                                                                                addMessage("someone moved behind you")
                                                                                                else
                                                                                                    Horror.silenceTimer = 2.2
                                                                                                    addMessage("SIGNAL MUTED")
                                                                                                    end
                                                                                                    end

                                                                                                    local function spawnEntity()
                                                                                                    Horror.entity = {
                                                                                                        x = love.math.random(1, 2) == 1 and love.math.random(20, 90) or love.math.random(1190, 1260),
                                                                                                        y = love.math.random(80, 640),
                                                                                                        timer = love.math.random() * 0.8 + 0.75,
                                                                                                        still = love.math.random() < 0.6
                                                                                                    }
                                                                                                    Horror.data.seenEntity = (Horror.data.seenEntity or 0) + 1
                                                                                                    Horror.save()
                                                                                                    end

                                                                                                    function Horror.update(dt, player, enemies)
                                                                                                    if not Horror.enabled then return dt end

                                                                                                        Horror.time = Horror.time + dt
                                                                                                        Horror.darkness = math.min(0.58, Horror.darkness + dt * 0.0014)
                                                                                                        Horror.glitchTimer = math.max(0, Horror.glitchTimer - dt)
                                                                                                        Horror.fakeMessageTimer = math.max(0, Horror.fakeMessageTimer - dt)
                                                                                                        Horror.silenceTimer = math.max(0, Horror.silenceTimer - dt)
                                                                                                        Horror.fakeHudTimer = math.max(0, Horror.fakeHudTimer - dt)
                                                                                                        Horror.assetPulse = Horror.assetPulse + dt

                                                                                                        if Horror.fakeHudTimer <= 0 then
                                                                                                            _G.horrorHideHud = false
                                                                                                            _G.horrorFakeHealth = false
                                                                                                            end

                                                                                                            if Horror.freezeTimer > 0 then
                                                                                                                Horror.freezeTimer = math.max(0, Horror.freezeTimer - dt)
                                                                                                                return 0
                                                                                                                end

                                                                                                                Horror.ambientTimer = Horror.ambientTimer - dt
                                                                                                                if Horror.ambientTimer <= 0 then
                                                                                                                    Horror.ambientTimer = love.math.random(5, 16)
                                                                                                                    local ok, Audio = pcall(require, "audio")
                                                                                                                    if ok and Horror.silenceTimer <= 0 then
                                                                                                                        local sound = love.math.random() < 0.5 and "glitch" or "boss"
                                                                                                                        Audio.play(sound, love.math.random() * 0.16 + 0.06, 0.35 + love.math.random() * 0.25)
                                                                                                                        end
                                                                                                                        end

                                                                                                                        if love.math.random() < dt * math.min(0.16, 0.03 + Horror.time / 900) then
                                                                                                                            triggerFakeEvent()
                                                                                                                            end

                                                                                                                            if love.math.random() < dt * 0.025 then
                                                                                                                                spawnCollectible()
                                                                                                                                end

                                                                                                                                Horror.entityTimer = Horror.entityTimer - dt
                                                                                                                                if Horror.entityTimer <= 0 then
                                                                                                                                    Horror.entityTimer = love.math.random(50, 120)
                                                                                                                                    if love.math.random() < 0.38 then
                                                                                                                                        spawnEntity()
                                                                                                                                        end
                                                                                                                                        end

                                                                                                                                        if Horror.entity then
                                                                                                                                            Horror.entity.timer = Horror.entity.timer - dt
                                                                                                                                            if not Horror.entity.still then
                                                                                                                                                Horror.entity.y = Horror.entity.y + math.sin(Horror.time * 3) * dt * 18
                                                                                                                                                end
                                                                                                                                                if Horror.entity.timer <= 0 then
                                                                                                                                                    Horror.entity = nil
                                                                                                                                                    end
                                                                                                                                                    end

                                                                                                                                                    if enemies then
                                                                                                                                                        for _, enemy in ipairs(enemies) do
                                                                                                                                                            enemy.horrorType = enemy.horrorType or (
                                                                                                                                                                love.math.random() < 0.06 and "mimic"
                                                                                                                                                                or love.math.random() < 0.07 and "stalker"
                                                                                                                                                                or love.math.random() < 0.08 and "blink"
                                                                                                                                                                or love.math.random() < 0.06 and "unseen"
                                                                                                                                                                or nil
                                                                                                                                                            )

                                                                                                                                                            if enemy.horrorType == "blink" and love.math.random() < dt * 0.55 then
                                                                                                                                                                enemy.hiddenTimer = love.math.random() * 0.9 + 0.3
                                                                                                                                                                elseif enemy.horrorType == "unseen" and player then
                                                                                                                                                                    local dx = enemy.x - player.x
                                                                                                                                                                    local dy = enemy.y - player.y
                                                                                                                                                                    if math.sqrt(dx * dx + dy * dy) < 230 then
                                                                                                                                                                        enemy.x = enemy.x + dx * dt * 0.45
                                                                                                                                                                        enemy.y = enemy.y + dy * dt * 0.45
                                                                                                                                                                        end
                                                                                                                                                                        elseif enemy.horrorType == "stalker" and player and love.math.random() < dt * 0.2 then
                                                                                                                                                                            enemy.x = enemy.x + (player.x - enemy.x) * dt * 0.16
                                                                                                                                                                            enemy.y = enemy.y + (player.y - enemy.y) * dt * 0.16
                                                                                                                                                                            end

                                                                                                                                                                            if enemy.hiddenTimer and enemy.hiddenTimer > 0 then
                                                                                                                                                                                enemy.hiddenTimer = enemy.hiddenTimer - dt
                                                                                                                                                                                end
                                                                                                                                                                                end
                                                                                                                                                                                end

                                                                                                                                                                                if player then
                                                                                                                                                                                    for i = #Horror.collectibles, 1, -1 do
                                                                                                                                                                                        local item = Horror.collectibles[i]
                                                                                                                                                                                        local dx = player.x - item.x
                                                                                                                                                                                        local dy = player.y - item.y
                                                                                                                                                                                        if dx * dx + dy * dy < 32 * 32 then
                                                                                                                                                                                            Horror.data.files[item.id] = true
                                                                                                                                                                                            Horror.save()
                                                                                                                                                                                            addMessage("Recovered File: " .. Horror.fileDefs[item.id][2], 2.6)
                                                                                                                                                                                            table.remove(Horror.collectibles, i)
                                                                                                                                                                                            end
                                                                                                                                                                                            end
                                                                                                                                                                                            end

                                                                                                                                                                                            Horror.data.longestTime = math.max(Horror.data.longestTime or 0, Horror.time)
                                                                                                                                                                                            return dt * 0.48
                                                                                                                                                                                            end

                                                                                                                                                                                            function Horror.keypressed(key)
                                                                                                                                                                                            if Horror.warning then
                                                                                                                                                                                                if key == "escape" then
                                                                                                                                                                                                    Horror.warning = false
                                                                                                                                                                                                    return "back"
                                                                                                                                                                                                    elseif key == "return" or key == "kpenter" or key == "space" then
                                                                                                                                                                                                        Horror.start()
                                                                                                                                                                                                        return "start"
                                                                                                                                                                                                        end
                                                                                                                                                                                                        return true
                                                                                                                                                                                                        end

                                                                                                                                                                                                        if Horror.deathActive and (key == "return" or key == "space" or key == "escape") and Horror.deathTimer > 4.6 then
                                                                                                                                                                                                            Horror.deathActive = false
                                                                                                                                                                                                            Horror.stop()
                                                                                                                                                                                                            return "menu"
                                                                                                                                                                                                            end

                                                                                                                                                                                                            return nil
                                                                                                                                                                                                            end

                                                                                                                                                                                                            function Horror.mousepressed(x, y, button)
                                                                                                                                                                                                            if button ~= 1 then return nil end
                                                                                                                                                                                                                if Horror.warning then
                                                                                                                                                                                                                    if x >= 430 and x <= 850 and y >= 480 and y <= 530 then
                                                                                                                                                                                                                        Horror.start()
                                                                                                                                                                                                                        return "start"
                                                                                                                                                                                                                        elseif x >= 480 and x <= 800 and y >= 545 and y <= 588 then
                                                                                                                                                                                                                            Horror.warning = false
                                                                                                                                                                                                                            return "back"
                                                                                                                                                                                                                            end
                                                                                                                                                                                                                            return true
                                                                                                                                                                                                                            end
                                                                                                                                                                                                                            return nil
                                                                                                                                                                                                                            end

                                                                                                                                                                                                                            function Horror.drawWorld()
                                                                                                                                                                                                                            if not Horror.enabled then return end

                                                                                                                                                                                                                                for _, item in ipairs(Horror.collectibles) do
                                                                                                                                                                                                                                    item.pulse = item.pulse + 0.05
                                                                                                                                                                                                                                    love.graphics.setColor(0.55, 0.95, 0.86, 0.45 + math.sin(item.pulse) * 0.18)
                                                                                                                                                                                                                                    love.graphics.rectangle("line", item.x - 8, item.y - 11, 16, 22)
                                                                                                                                                                                                                                    love.graphics.line(item.x - 5, item.y - 5, item.x + 5, item.y - 5)
                                                                                                                                                                                                                                    love.graphics.line(item.x - 5, item.y, item.x + 5, item.y)
                                                                                                                                                                                                                                    end

                                                                                                                                                                                                                                    if Horror.entity then
                                                                                                                                                                                                                                        local a = math.min(0.45, Horror.entity.timer)
                                                                                                                                                                                                                                        love.graphics.setColor(0, 0, 0, 0.9 * a)
                                                                                                                                                                                                                                        love.graphics.rectangle("fill", Horror.entity.x - 9, Horror.entity.y - 46, 18, 64)
                                                                                                                                                                                                                                        love.graphics.setColor(0.9, 0.02, 0.05, 0.75 * a)
                                                                                                                                                                                                                                        love.graphics.circle("fill", Horror.entity.x - 4, Horror.entity.y - 31, 2)
                                                                                                                                                                                                                                        love.graphics.circle("fill", Horror.entity.x + 4, Horror.entity.y - 31, 2)
                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                        end

                                                                                                                                                                                                                                        local function drawSpriteAtmosphere()
                                                                                                                                                                                                                                        local names = {"Inside_C", "Inside_D", "Inside_E", "Outside", "A4", "A5"}
                                                                                                                                                                                                                                        local img = Horror.assets[names[(math.floor(Horror.time / 18) % #names) + 1]]
                                                                                                                                                                                                                                        if not img then return end

                                                                                                                                                                                                                                            local maxW, maxH = 980, 560
                                                                                                                                                                                                                                            local scale = math.min(maxW / img:getWidth(), maxH / img:getHeight(), 1.25)
                                                                                                                                                                                                                                            local x = 640 - img:getWidth() * scale * 0.5
                                                                                                                                                                                                                                            local y = 372 - img:getHeight() * scale * 0.5
                                                                                                                                                                                                                                            local pulse = 0.13 + math.sin(Horror.assetPulse * 0.42) * 0.035

                                                                                                                                                                                                                                            love.graphics.setColor(0.36, 0.42, 0.38, pulse)
                                                                                                                                                                                                                                            love.graphics.draw(img, x, y, 0, scale, scale)
                                                                                                                                                                                                                                            love.graphics.setColor(0.78, 0.58, 0.62, 0.035)
                                                                                                                                                                                                                                            love.graphics.draw(img, x + math.sin(Horror.assetPulse * 0.9) * 5, y + 3, 0, scale, scale)
                                                                                                                                                                                                                                            end

                                                                                                                                                                                                                                            function Horror.drawOverlay(player)
                                                                                                                                                                                                                                            if not Horror.enabled and not Horror.warning and not Horror.deathActive then return end

                                                                                                                                                                                                                                                if Horror.warning then
                                                                                                                                                                                                                                                    love.graphics.setColor(0, 0, 0, 0.94)
                                                                                                                                                                                                                                                    love.graphics.rectangle("fill", 0, 0, 1280, 720)
                                                                                                                                                                                                                                                    love.graphics.setColor(0.85, 0.04, 0.08)
                                                                                                                                                                                                                                                    love.graphics.printf("BURNING MEMORY", 0, 145, 1280, "center")
                                                                                                                                                                                                                                                    love.graphics.setColor(0.9, 0.9, 0.86)
                                                                                                                                                                                                                                                    love.graphics.printf("WARNING: This mode contains distorted audio and dreamlike visual effects.", 240, 250, 800, "center")
                                                                                                                                                                                                                                                    love.graphics.printf("Recommended with headphones. It is slower and stranger than the normal run.", 240, 292, 800, "center")
                                                                                                                                                                                                                                                    love.graphics.setColor(0.18, 0.9, 0.62, 0.16)
                                                                                                                                                                                                                                                    love.graphics.rectangle("fill", 430, 480, 420, 50, 6, 6)
                                                                                                                                                                                                                                                    love.graphics.setColor(0.18, 0.9, 0.62)
                                                                                                                                                                                                                                                    love.graphics.rectangle("line", 430, 480, 420, 50, 6, 6)
                                                                                                                                                                                                                                                    love.graphics.printf("[ENTER] Continue", 430, 497, 420, "center")
                                                                                                                                                                                                                                                    love.graphics.setColor(0.9, 0.25, 0.25)
                                                                                                                                                                                                                                                    love.graphics.printf("[ESC] Back", 480, 556, 320, "center")
                                                                                                                                                                                                                                                    return
                                                                                                                                                                                                                                                    end

                                                                                                                                                                                                                                                    if Horror.deathActive then
                                                                                                                                                                                                                                                        local t = Horror.deathTimer
                                                                                                                                                                                                                                                        love.graphics.setColor(0, 0, 0, math.min(1, t / 2.2))
                                                                                                                                                                                                                                                        love.graphics.rectangle("fill", 0, 0, 1280, 720)
                                                                                                                                                                                                                                                        if t > 2.7 then
                                                                                                                                                                                                                                                            love.graphics.setColor(0.9, 0.02, 0.05, math.min(1, (t - 2.7) / 1.2))
                                                                                                                                                                                                                                                            love.graphics.printf("You Were Never Alone.", 0, 280, 1280, "center")
                                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                                            if t > 5.2 and Horror.deathData then
                                                                                                                                                                                                                                                                love.graphics.setColor(0.75, 0.9, 0.86, math.min(1, (t - 5.2) / 1.2))
                                                                                                                                                                                                                                                                love.graphics.printf("Wave " .. tostring(Horror.deathData.wave or 1) .. "  |  Files " .. tostring(Horror.countFiles()) .. "  |  Time " .. tostring(math.floor(Horror.time)) .. "s", 0, 360, 1280, "center")
                                                                                                                                                                                                                                                                love.graphics.printf("Press Enter", 0, 420, 1280, "center")
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                return
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                drawSpriteAtmosphere()

                                                                                                                                                                                                                                                                love.graphics.setColor(0, 0, 0, Horror.darkness)
                                                                                                                                                                                                                                                                love.graphics.rectangle("fill", 0, 0, 1280, 720)

                                                                                                                                                                                                                                                                local flicker = love.math.random() < 0.12 and 0.12 or 0
                                                                                                                                                                                                                                                                love.graphics.setColor(0.02, 0.08, 0.06, 0.18 + flicker)
                                                                                                                                                                                                                                                                for y = 0, 720, 4 do
                                                                                                                                                                                                                                                                love.graphics.rectangle("fill", 0, y, 1280, 1)
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                if Horror.glitchTimer > 0 then
                                                                                                                                                                                                                                                                for i = 1, 10 do
                                                                                                                                                                                                                                                                love.graphics.setColor(0.8, 0.02, 0.05, 0.12)
                                                                                                                                                                                                                                                                love.graphics.rectangle("fill", love.math.random(-40, 80), love.math.random(0, 710), 1280, love.math.random(1, 4))
                                                                                                                                                                                                                                                                love.graphics.setColor(0.05, 0.9, 0.8, 0.08)
                                                                                                                                                                                                                                                                love.graphics.rectangle("fill", love.math.random(-80, 120), love.math.random(0, 710), 1280, 1)
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                if Horror.fakeMessageTimer > 0 and Horror.fakeMessage then
                                                                                                                                                                                                                                                                love.graphics.setColor(0.9, 0.04, 0.06, math.min(1, Horror.fakeMessageTimer))
                                                                                                                                                                                                                                                                love.graphics.printf(Horror.fakeMessage, love.math.random(-3, 3), 112 + love.math.random(-2, 2), 1280, "center")
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                function Horror.drawMenuCorruption()
                                                                                                                                                                                                                                                                if (Horror.data.runs or 0) <= 0 then return end
                                                                                                                                                                                                                                                                if love.math.random() < 0.04 then
                                                                                                                                                                                                                                                                love.graphics.setColor(0.8, 0, 0.04, 0.18)
                                                                                                                                                                                                                                                                love.graphics.rectangle("fill", 0, love.math.random(0, 700), 1280, 2)
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                if love.math.random() < 0.005 then
                                                                                                                                                                                                                                                                love.graphics.setColor(0.9, 0.02, 0.05, 0.6)
                                                                                                                                                                                                                                                                love.graphics.printf("it remembers", 0, 690, 1280, "center")
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                function Horror.countFiles()
                                                                                                                                                                                                                                                                local count = 0
                                                                                                                                                                                                                                                                for _ in pairs(Horror.data.files or {}) do count = count + 1 end
                                                                                                                                                                                                                                                                return count
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                function Horror.openDeath(data)
                                                                                                                                                                                                                                                                Horror.deathActive = true
                                                                                                                                                                                                                                                                Horror.deathTimer = 0
                                                                                                                                                                                                                                                                Horror.deathData = data or {}
                                                                                                                                                                                                                                                                Horror.data.deaths = (Horror.data.deaths or 0) + 1
                                                                                                                                                                                                                                                                if Horror.countFiles() >= 5 and (Horror.time or 0) > 420 then
                                                                                                                                                                                                                                                                Horror.data.endings.hiddenTrue = true
                                                                                                                                                                                                                                                                elseif Horror.countFiles() >= 3 then
                                                                                                                                                                                                                                                                Horror.data.endings.escape = true
                                                                                                                                                                                                                                                                elseif (Horror.time or 0) > 300 then
                                                                                                                                                                                                                                                                Horror.data.endings.corruption = true
                                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                                Horror.data.endings.lostForever = true
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                Horror.data.previousMessages[#Horror.data.previousMessages + 1] = "You Were Never Alone."
                                                                                                                                                                                                                                                                while #Horror.data.previousMessages > 8 do table.remove(Horror.data.previousMessages, 1) end
                                                                                                                                                                                                                                                                Horror.save()
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                function Horror.updateDeath(dt)
                                                                                                                                                                                                                                                                if Horror.deathActive then
                                                                                                                                                                                                                                                                Horror.deathTimer = Horror.deathTimer + dt
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                function Horror.makeObjective(wave)
                                                                                                                                                                                                                                                                local choice = horrorObjectives[love.math.random(1, #horrorObjectives)]
                                                                                                                                                                                                                                                                if choice == "Restore Emergency Power" then
                                                                                                                                                                                                                                                                return {type = "horror_power", name = choice, x = 640, y = 360, radius = 95, progress = 0}
                                                                                                                                                                                                                                                                elseif choice == "Escape the Blackout" then
                                                                                                                                                                                                                                                                return {type = "horror_escape", name = choice, timer = 55 + wave * 2}
                                                                                                                                                                                                                                                                elseif choice == "Destroy Corrupted Terminals" then
                                                                                                                                                                                                                                                                return {type = "horror_terminals", name = choice, terminals = {
                                                                                                                                                                                                                                                                {x = 260, y = 180, hp = 90 + wave * 10},
                                                                                                                                                                                                                                                                {x = 1020, y = 240, hp = 90 + wave * 10},
                                                                                                                                                                                                                                                                {x = 620, y = 610, hp = 90 + wave * 10}
                                                                                                                                                                                                                                                                }}
                                                                                                                                                                                                                                                                elseif choice == "Survive Until Rescue Arrives" then
                                                                                                                                                                                                                                                                return {type = "survive", name = choice, timer = 80 + wave * 2}
                                                                                                                                                                                                                                                                elseif choice == "Seal the Breach" then
                                                                                                                                                                                                                                                                return {type = "capture", name = choice, x = 640, y = 360, radius = 110, progress = 0}
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                return {type = "horror_logs", name = choice, needed = 1, found = 0}
                                                                                                                                                                                                                                                                end

                                                                                                                                                                                                                                                                return Horror
