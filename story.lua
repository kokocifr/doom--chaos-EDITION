local Story = {}

local FILE = "story_progression.dat"

Story.active = false
Story.mode = "menu"
Story.selected = 1
Story.choiceSelected = 1
Story.cutscene = nil
Story.message = ""
Story.messageTimer = 0

Story.characters = {
    control = {
        name = "Mission Control",
        portrait = "MC",
        bio = "Command channel for the investigation. Their orders are precise, but never fully transparent.",
        relationship = "Handler",
        status = "Online"
    },
    scientist = {
        name = "Dr. Mara Voss",
        portrait = "MV",
        bio = "Lead scientist of the station's reality-energy program. Last seen in corrupted security footage.",
        relationship = "Unknown",
        status = "Missing"
    },
    ai = {
        name = "Station AI: EVE",
        portrait = "EVE",
        bio = "The station's administrative intelligence. Fragments of its voice still live in broken terminals.",
        relationship = "Unstable",
        status = "Fragmented"
    },
    survivor = {
        name = "Unknown Survivor",
        portrait = "??",
        bio = "A human signal moving through maintenance decks. They know more than they say.",
        relationship = "Unconfirmed ally",
        status = "Unverified"
    },
    entity = {
        name = "Unknown Entity",
        portrait = "UE",
        bio = "A presence inside the Reality Breaches. It imitates station systems and human memory.",
        relationship = "Hostile",
        status = "Watching"
    }
}

Story.chapters = {
    {
        id = 1,
        title = "Signal Lost",
        mission = "Restore communication with the research station.",
        boss = "Security Sentinel",
        reward = "Encrypted File 001",
        targetWave = 5,
        logs = {"mission_001", "security_001"},
        intro = {
            {speaker = "Mission Control", text = "Pilot, you are approaching Helix Station. Their last transmission ended mid-sentence."},
            {speaker = "Mission Control", text = "Docking lights are active. That means someone, or something, still has control."},
            {speaker = "EVE", text = "Welcome back, authorized pilot. Please ignore the bodies in the corridor."}
        },
        choices = {
            {
                id = "save_scientist",
                prompt = "Two emergency signals appear at once.",
                options = {
                    {id = "scientist", text = "Divert power to the trapped scientist.", consequence = "Dr. Voss survives in later logs."},
                    {id = "generator", text = "Save the generator and keep comms stable.", consequence = "Command trusts your discipline."}
                }
            }
        },
        ending = {
            {speaker = "Mission Control", text = "Signal restored. We are receiving station telemetry again."},
            {speaker = "EVE", text = "Encrypted File 001 recovered. Do not open it near mirrors."}
        }
    },
    {
        id = 2,
        title = "Power Failure",
        mission = "Restart the reactor without waking the defense grid.",
        boss = "Reactor Warden",
        reward = "Life Support Manifest",
        targetWave = 10,
        logs = {"reactor_002", "crew_002"},
        intro = {
            {speaker = "Dr. Mara Voss", text = "If this reaches anyone, the reactor was never the experiment. It was the lock."},
            {speaker = "Mission Control", text = "Ignore non-command recordings. Your objective is reactor restart."},
            {speaker = "Unknown Survivor", text = "If you turn on defense first, the station will start hunting us."}
        },
        choices = {
            {
                id = "power_route",
                prompt = "Route emergency power.",
                options = {
                    {id = "life_support", text = "Restore Life Support.", consequence = "More survivors may appear."},
                    {id = "defense_systems", text = "Restore Defense Systems.", consequence = "Future missions gain turret support but harsher AI bosses."}
                }
            }
        },
        ending = {
            {speaker = "Mission Control", text = "Reactor output stable. Your suit telemetry shows impossible gravity spikes."},
            {speaker = "Unknown Entity", text = "You turned the key. Thank you."}
        }
    },
    {
        id = 3,
        title = "Unknown Signal",
        mission = "Trace the signal source while reality begins to fail.",
        boss = "Fracture Eye",
        reward = "Unknown File: Bloom",
        targetWave = 15,
        logs = {"unknown_003", "ai_003"},
        intro = {
            {speaker = "EVE", text = "Map data corrupted. Hallways are repeating. Crew memories are leaking into the walls."},
            {speaker = "Mission Control", text = "Your HUD interference is not a malfunction. Continue the mission."},
            {speaker = "Unknown Entity", text = "You are not the first pilot they sent."}
        },
        choices = {
            {
                id = "ai_fate",
                prompt = "EVE requests direct access to your suit.",
                options = {
                    {id = "restore_eve", text = "Attempt to restore the AI.", consequence = "EVE may help reveal hidden files."},
                    {id = "destroy_eve", text = "Purge the corrupted AI.", consequence = "Future AI systems become hostile."}
                }
            }
        },
        ending = {
            {speaker = "Unknown Survivor", text = "The signal is not coming from the station. The station is coming from the signal."},
            {speaker = "Mission Control", text = "Pilot, do not respond to any voice claiming to be command."}
        }
    }
}

Story.archiveDefs = {
    mission_001 = {"Mission Log", "Encrypted File 001", "Helix Station was built by the Aster Directorate as a remote physics lab."},
    security_001 = {"Security Report", "Docking Bay Incident", "Security drones fired on staff before the distress call was sent."},
    reactor_002 = {"Scientist Note", "The Lock", "The reactor stabilized a breach instead of powering the station."},
    crew_002 = {"Crew Message", "Don't Trust The Lights", "Crew members reported rooms changing position when lights flickered."},
    unknown_003 = {"Unknown File", "Bloom", "Reality Breaches behave like wounds, but something is pushing through them."},
    ai_003 = {"AI Conversation", "EVE Fragment", "EVE claims command knew the station would fail before launch."}
}

local function storyComplete()
    for _, chapter in ipairs(Story.chapters) do
        if not Story.data.completed[chapter.id] then
            return false
        end
    end
    return true
end

local function defaultData()
    return {
        currentChapter = 1,
        started = false,
        activeRun = nil,
        choices = {},
        completed = {},
        lore = {},
        seenDialogue = {},
        flowchart = {},
        endings = {},
        collectibles = {},
        characters = {
            control = {status = "Online", relationship = "Handler"},
            scientist = {status = "Missing", relationship = "Unknown"},
            ai = {status = "Fragmented", relationship = "Unstable"},
            survivor = {status = "Unverified", relationship = "Unconfirmed ally"},
            entity = {status = "Watching", relationship = "Hostile"}
        }
    }
end

Story.data = defaultData()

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

local function chapterById(id)
    return Story.chapters[math.max(1, math.min(#Story.chapters, id or 1))]
end

function Story.load()
    Story.data = defaultData()
    if love.filesystem.getInfo(FILE) then
        local chunk = love.filesystem.load(FILE)
        if chunk then
            local ok, data = pcall(chunk)
            if ok and type(data) == "table" then
                merge(Story.data, data)
            end
        end
    end
end

function Story.save()
    love.filesystem.write(FILE, "return " .. serialize(Story.data))
end

function Story.openMenu()
    Story.active = true
    Story.mode = "menu"
    Story.selected = 1
    Story.choiceSelected = 1
end

function Story.isActive()
    return Story.active == true
end

local function unlockChapterLore(chapter)
    for _, id in ipairs(chapter.logs or {}) do
        Story.data.lore[id] = true
    end
end

local function startCutscene(chapterId, scene)
    local chapter = chapterById(chapterId)
    Story.active = true
    Story.mode = "cutscene"
    Story.cutscene = {
        chapter = chapter,
        scene = scene or "intro",
        lines = chapter[scene or "intro"] or {},
        index = 1,
        visible = 0,
        done = false
    }
    Story.data.seenDialogue["chapter_" .. chapter.id .. "_" .. (scene or "intro")] = true
    Story.save()
end

function Story.startNew()
    Story.data = defaultData()
    Story.data.started = true
    Story.data.currentChapter = 1
    Story.save()
    startCutscene(1, "intro")
end

function Story.continueStory()
    Story.data.started = true
    Story.save()
    startCutscene(Story.data.currentChapter or 1, "intro")
end

local function startGameplay()
    local chapter = Story.cutscene and Story.cutscene.chapter or chapterById(Story.data.currentChapter)
    Story.data.started = true
    Story.data.currentChapter = chapter.id
    Story.data.activeRun = {
        chapter = chapter.id,
        targetWave = chapter.targetWave
    }
    Story.data.flowchart["chapter_" .. chapter.id .. "_mission_started"] = true
    Story.active = false
    Story.mode = "menu"
    Story.save()
    return "start"
end

function Story.completeChapter(chapterId)
    local chapter = chapterById(chapterId)
    Story.data.completed[chapter.id] = true
    Story.data.activeRun = nil
    Story.data.currentChapter = math.min(#Story.chapters, chapter.id + 1)
    Story.data.flowchart["chapter_" .. chapter.id .. "_completed"] = true
    unlockChapterLore(chapter)

    local metaOk, Meta =
        pcall(require, "meta")

    if metaOk and Meta.data then
        Meta.data.permanentCurrency =
            (Meta.data.permanentCurrency or 0) +
            1 + Story.getMissionRewardBonus()
        Meta.save()
    end

    if chapter.id >= #Story.chapters then
        local ending = "Ending E: The Entity Wins"
        if Story.data.choices.ai_fate == "restore_eve"
        and Story.data.choices.power_route == "life_support"
        and Story.data.choices.save_scientist == "scientist" then
            ending = "Ending F: Hidden True Ending"
        elseif Story.data.choices.ai_fate == "restore_eve" then
            ending = "Ending B: The AI Survives"
        elseif Story.data.choices.power_route == "defense_systems" then
            ending = "Ending D: The Station Is Destroyed"
        elseif Story.data.choices.save_scientist == "scientist" then
            ending = "Ending A: You Save Humanity"
        else
            ending = "Ending C: You Escape Alone"
        end
        Story.data.endings[ending] = true
    end

    Story.save()
    startCutscene(chapter.id, "ending")
end

function Story.onWaveComplete(wave)
    local run = Story.data.activeRun
    if not run then return false end
    if wave >= (run.targetWave or 999) then
        Story.completeChapter(run.chapter)
        return true
    end
    return false
end

function Story.getChoice(id)
    return Story.data and Story.data.choices and Story.data.choices[id]
end

function Story.applyBossConsequences(boss)
    if not boss then return end

    if Story.getChoice("power_route") == "defense_systems" then
        boss.maxHp = math.floor((boss.maxHp or boss.hp or 1) * 1.15)
        boss.hp = math.floor((boss.hp or boss.maxHp or 1) * 1.15)
        boss.speed = (boss.speed or 40) * 1.08
        boss.reward = math.floor((boss.reward or 0) * 1.12)
    end

    if Story.getChoice("ai_fate") == "destroy_eve" then
        boss.hackTimer = math.max(2.5, (boss.hackTimer or 6) * 0.55)
    elseif Story.getChoice("ai_fate") == "restore_eve" then
        boss.warningTimer = math.max(0, (boss.warningTimer or 0) + 0.12)
    end
end

function Story.getMissionRewardBonus()
    local bonus = 0

    if Story.getChoice("save_scientist") == "scientist" then
        bonus = bonus + 1
    end

    if Story.getChoice("power_route") == "life_support" then
        bonus = bonus + 1
    end

    return bonus
end

local function chooseCurrentOption()
    local scene = Story.cutscene
    if not scene then return nil end
    local chapter = scene.chapter
    local choice = chapter.choices and chapter.choices[1]
    if not choice then return startGameplay() end

    local option = choice.options[Story.choiceSelected or 1]
    Story.data.choices[choice.id] = option.id
    Story.data.flowchart["chapter_" .. chapter.id .. "_" .. choice.id .. "_" .. option.id] = true

    if choice.id == "save_scientist" then
        Story.data.characters.scientist.status = option.id == "scientist" and "Alive" or "Unknown"
        Story.data.characters.control.relationship = option.id == "generator" and "Approving" or "Concerned"
    elseif choice.id == "power_route" then
        Story.data.characters.survivor.relationship = option.id == "life_support" and "Trusting" or "Afraid"
    elseif choice.id == "ai_fate" then
        Story.data.characters.ai.status = option.id == "restore_eve" and "Restored Fragment" or "Purged"
    end

    Story.save()
    return startGameplay()
end

function Story.update(dt)
    Story.messageTimer = math.max(0, (Story.messageTimer or 0) - dt)

    if Story.mode == "cutscene" and Story.cutscene then
        local line = Story.cutscene.lines[Story.cutscene.index]
        if line then
            Story.cutscene.visible =
                math.min(#line.text, Story.cutscene.visible + dt * 48)
        end
    end
end

function Story.keypressed(key)
    if not Story.active then return nil end

    if key == "escape" then
        if Story.mode == "menu" then return "back" end
        Story.openMenu()
        return true
    end

    if Story.mode == "menu" then
        local options = {"Continue Story", "New Story", "Chapter Select", "Story Archive", "Back"}
        if key == "up" then
            Story.selected = Story.selected - 1
            if Story.selected < 1 then Story.selected = #options end
        elseif key == "down" then
            Story.selected = Story.selected + 1
            if Story.selected > #options then Story.selected = 1 end
        elseif key == "return" or key == "kpenter" then
            local choice = options[Story.selected]
            if choice == "Continue Story" then
                Story.continueStory()
            elseif choice == "New Story" then
                Story.startNew()
            elseif choice == "Chapter Select" then
                if storyComplete() then
                    Story.mode = "chapters"
                    Story.selected = 1
                else
                    Story.message = "Chapter Select unlocks after completing Story Mode"
                    Story.messageTimer = 1.8
                end
            elseif choice == "Story Archive" then
                Story.mode = "archive"
                Story.selected = 1
            elseif choice == "Back" then
                return "back"
            end
        end
    elseif Story.mode == "chapters" then
        if key == "up" then
            Story.selected = math.max(1, Story.selected - 1)
        elseif key == "down" then
            Story.selected = math.min(#Story.chapters, Story.selected + 1)
        elseif key == "return" or key == "kpenter" then
            local chapter = Story.chapters[Story.selected]
            if chapter and (Story.data.completed[chapter.id] or chapter.id == Story.data.currentChapter) then
                startCutscene(chapter.id, "intro")
            else
                Story.message = "Chapter locked"
                Story.messageTimer = 1.5
            end
        end
    elseif Story.mode == "archive" then
        if key == "left" then Story.mode = "characters"
        elseif key == "right" then Story.mode = "flowchart"
        elseif key == "up" then Story.selected = math.max(1, Story.selected - 1)
        elseif key == "down" then Story.selected = Story.selected + 1 end
    elseif Story.mode == "characters" then
        if key == "right" then Story.mode = "archive" end
    elseif Story.mode == "flowchart" then
        if key == "left" then Story.mode = "archive" end
    elseif Story.mode == "cutscene" then
        local scene = Story.cutscene
        local line = scene.lines[scene.index]
        if scene.done then
            if key == "up" or key == "down" then
                local choice = scene.chapter.choices and scene.chapter.choices[1]
                if choice then
                    Story.choiceSelected = Story.choiceSelected == 1 and 2 or 1
                end
            elseif key == "return" or key == "kpenter" or key == "space" then
                return chooseCurrentOption()
            end
        elseif key == "return" or key == "kpenter" or key == "space" then
            if line and scene.visible < #line.text then
                scene.visible = #line.text
            else
                scene.index = scene.index + 1
                scene.visible = 0
                if scene.index > #scene.lines then
                    if scene.scene == "ending" then
                        Story.mode = "flowchart"
                        Story.selected = scene.chapter.id
                    else
                        scene.done = true
                    end
                end
            end
        end
    end

    return true
end

local function drawPanel(x, y, w, h, r, g, b, a)
    love.graphics.setColor(0, 0.025, 0.035, a or 0.88)
    love.graphics.rectangle("fill", x, y, w, h, 8, 8)
    love.graphics.setColor(r or 0.08, g or 0.9, b or 1, 0.82)
    love.graphics.rectangle("line", x, y, w, h, 8, 8)
end

local function drawHeader(title, subtitle)
    love.graphics.setColor(0.04, 0.08, 0.09)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)
    for i = 1, 26 do
        love.graphics.setColor(0.05, 0.9, 0.55, 0.06)
        love.graphics.line(0, i * 28 + (love.timer.getTime() * 20 % 28), 1280, i * 28 + (love.timer.getTime() * 20 % 28))
    end
    love.graphics.setColor(0.1, 1, 0.62)
    love.graphics.printf(title, 0, 52, 1280, "center")
    love.graphics.setColor(0.65, 1, 0.86)
    love.graphics.printf(subtitle, 0, 86, 1280, "center")
end

local function drawPortrait(character, x, y)
    love.graphics.setColor(0.04, 0.08, 0.09, 0.95)
    love.graphics.rectangle("fill", x, y, 92, 92, 6, 6)
    love.graphics.setColor(0.1, 1, 0.62)
    love.graphics.rectangle("line", x, y, 92, 92, 6, 6)
    love.graphics.circle("line", x + 46, y + 34, 18)
    love.graphics.rectangle("line", x + 26, y + 58, 40, 20)
    love.graphics.printf(character and character.portrait or "??", x, y + 36, 92, "center")
end

function Story.draw()
    if not Story.active then return end

    drawHeader("CLASSIFIED STORY TERMINAL", "HELIX STATION INVESTIGATION")

    if Story.mode == "menu" then
        drawPanel(360, 160, 560, 390, 0.1, 1, 0.62)
        local options = {
            "Continue Story",
            "New Story",
            storyComplete() and "Chapter Select" or "Chapter Select [LOCKED]",
            "Story Archive",
            "Back"
        }
        love.graphics.setColor(0.8, 1, 0.9)
        love.graphics.printf("ACCESS LEVEL: PILOT BLACKBOX", 360, 190, 560, "center")
        for i, option in ipairs(options) do
            local y = 245 + (i - 1) * 52
            local selected = i == Story.selected
            love.graphics.setColor(selected and 1 or 0.1, selected and 0.72 or 1, selected and 0.18 or 0.62, selected and 0.24 or 0.08)
            love.graphics.rectangle("fill", 430, y, 420, 38, 5, 5)
            love.graphics.setColor(selected and 1 or 0.1, selected and 0.72 or 1, selected and 0.18 or 0.62)
            love.graphics.rectangle("line", 430, y, 420, 38, 5, 5)
            love.graphics.printf(option:upper(), 430, y + 11, 420, "center")
        end
    elseif Story.mode == "chapters" then
        drawPanel(210, 150, 860, 430, 0.1, 1, 0.62)
        for i, chapter in ipairs(Story.chapters) do
            local y = 185 + (i - 1) * 92
            local unlocked = Story.data.completed[chapter.id] or chapter.id == (Story.data.currentChapter or 1)
            local selected = i == Story.selected
            love.graphics.setColor(selected and 1 or 0.1, selected and 0.72 or 1, selected and 0.18 or 0.62, selected and 0.18 or 0.06)
            love.graphics.rectangle("fill", 250, y, 780, 68, 6, 6)
            love.graphics.setColor(unlocked and 0.9 or 0.35, unlocked and 1 or 0.35, unlocked and 0.8 or 0.35)
            love.graphics.print("CHAPTER " .. chapter.id .. " // " .. chapter.title, 270, y + 10)
            love.graphics.print(unlocked and chapter.mission or "LOCKED FILE", 270, y + 34)
            love.graphics.printf(unlocked and chapter.boss or "UNKNOWN", 780, y + 22, 220, "right")
        end
    elseif Story.mode == "archive" then
        drawPanel(150, 135, 980, 485, 0.1, 1, 0.62)
        love.graphics.setColor(0.75, 1, 0.88)
        love.graphics.printf("STORY ARCHIVE   < CHARACTERS | FLOWCHART >", 150, 160, 980, "center")
        local y = 205
        for id, entry in pairs(Story.archiveDefs) do
            local unlocked = Story.data.lore[id]
            love.graphics.setColor(unlocked and 0.1 or 0.35, unlocked and 1 or 0.35, unlocked and 0.62 or 0.35)
            love.graphics.print((unlocked and "[UNLOCKED] " or "[LOCKED] ") .. entry[1] .. " - " .. (unlocked and entry[2] or "UNKNOWN FILE"), 210, y)
            love.graphics.setColor(0.8, 1, 0.9, unlocked and 0.82 or 0.28)
            love.graphics.print(unlocked and entry[3] or "Complete story missions to decrypt this file.", 230, y + 22)
            y = y + 66
        end
    elseif Story.mode == "characters" then
        drawPanel(150, 135, 980, 485, 0.1, 1, 0.62)
        love.graphics.setColor(0.75, 1, 0.88)
        love.graphics.printf("< ARCHIVE   CHARACTERS   FLOWCHART >", 150, 160, 980, "center")
        local i = 0
        for id, character in pairs(Story.characters) do
            local state = Story.data.characters[id] or {}
            local x = 190 + (i % 2) * 465
            local y = 205 + math.floor(i / 2) * 138
            drawPortrait(character, x, y)
            love.graphics.setColor(0.95, 1, 0.95)
            love.graphics.print(character.name, x + 110, y + 4)
            love.graphics.setColor(0.1, 1, 0.62)
            love.graphics.print("Status: " .. tostring(state.status or character.status), x + 110, y + 28)
            love.graphics.print("Relation: " .. tostring(state.relationship or character.relationship), x + 110, y + 50)
            love.graphics.setColor(0.78, 1, 0.86, 0.72)
            love.graphics.printf(character.bio, x + 110, y + 74, 315)
            i = i + 1
        end
    elseif Story.mode == "flowchart" then
        drawPanel(150, 135, 980, 485, 0.1, 1, 0.62)
        love.graphics.setColor(0.75, 1, 0.88)
        love.graphics.printf("< ARCHIVE   FLOWCHART   CHARACTERS >", 150, 160, 980, "center")
        for i, chapter in ipairs(Story.chapters) do
            local x = 230 + (i - 1) * 300
            local completed = Story.data.completed[chapter.id]
            love.graphics.setColor(completed and 0.1 or 0.2, completed and 1 or 0.35, completed and 0.62 or 0.35, completed and 0.22 or 0.1)
            love.graphics.rectangle("fill", x, 230, 230, 170, 8, 8)
            love.graphics.setColor(completed and 0.1 or 0.55, completed and 1 or 0.55, completed and 0.62 or 0.55)
            love.graphics.rectangle("line", x, 230, 230, 170, 8, 8)
            love.graphics.printf("CHAPTER " .. chapter.id, x, 250, 230, "center")
            love.graphics.printf(chapter.title, x + 12, 282, 206, "center")
            local choice = chapter.choices and chapter.choices[1]
            local made = choice and Story.data.choices[choice.id]
            love.graphics.setColor(0.82, 1, 0.9, 0.8)
            love.graphics.printf(made and ("PATH: " .. made) or "HIDDEN BRANCHES", x + 12, 330, 206, "center")
        end
        love.graphics.setColor(1, 0.72, 0.18)
        local endings = {}
        for ending in pairs(Story.data.endings or {}) do endings[#endings + 1] = ending end
        love.graphics.printf(#endings > 0 and table.concat(endings, " | ") or "Endings locked", 170, 475, 940, "center")
    elseif Story.mode == "cutscene" and Story.cutscene then
        local scene = Story.cutscene
        local chapter = scene.chapter
        local line = scene.lines[scene.index]
        drawPanel(120, 125, 1040, 500, 0.1, 1, 0.62)
        love.graphics.setColor(1, 0.72, 0.18)
        love.graphics.printf("CHAPTER " .. chapter.id .. ": " .. chapter.title, 120, 152, 1040, "center")
        love.graphics.setColor(0.75, 1, 0.88)
        love.graphics.printf(chapter.mission .. "  //  BOSS: " .. chapter.boss, 120, 182, 1040, "center")

        if line then
            local character = nil
            for _, c in pairs(Story.characters) do
                if c.name == line.speaker or line.speaker:find(c.name or "") then character = c end
            end
            drawPortrait(character, 190, 250)
            love.graphics.setColor(0.1, 1, 0.62)
            love.graphics.print(line.speaker, 310, 250)
            love.graphics.setColor(0.92, 1, 0.94)
            love.graphics.printf(line.text:sub(1, math.floor(scene.visible or 0)), 310, 285, 720)
            love.graphics.setColor(0.65, 1, 0.85, 0.7)
            love.graphics.printf("SPACE/ENTER", 310, 382, 720, "right")
        elseif scene.done then
            local choice = chapter.choices and chapter.choices[1]
            if choice then
                love.graphics.setColor(0.95, 1, 0.95)
                love.graphics.printf(choice.prompt, 180, 250, 920, "center")
                for i, option in ipairs(choice.options) do
                    local y = 320 + (i - 1) * 76
                    local selected = i == Story.choiceSelected
                    love.graphics.setColor(selected and 1 or 0.1, selected and 0.72 or 1, selected and 0.18 or 0.62, selected and 0.2 or 0.08)
                    love.graphics.rectangle("fill", 270, y, 740, 52, 6, 6)
                    love.graphics.setColor(selected and 1 or 0.1, selected and 0.72 or 1, selected and 0.18 or 0.62)
                    love.graphics.rectangle("line", 270, y, 740, 52, 6, 6)
                    love.graphics.printf(option.text, 290, y + 10, 700, "center")
                    love.graphics.setColor(0.75, 1, 0.86, 0.62)
                    love.graphics.printf(option.consequence, 290, y + 30, 700, "center")
                end
            else
                love.graphics.printf("MISSION READY", 0, 330, 1280, "center")
            end
        end
    end

    if (Story.messageTimer or 0) > 0 then
        love.graphics.setColor(1, 0.25, 0.25, Story.messageTimer)
        love.graphics.printf(Story.message or "", 0, 642, 1280, "center")
    end

    love.graphics.setColor(0.62, 1, 0.82, 0.82)
    love.graphics.printf("Arrows navigate | Enter/Space confirm | Esc back", 0, 676, 1280, "center")
end

function Story.mousepressed(x, y, button)
    if button ~= 1 or not Story.active then return nil end

    if Story.mode == "menu" then
        for i = 1, 5 do
            local by = 245 + (i - 1) * 52
            if x >= 430 and x <= 850 and y >= by and y <= by + 38 then
                Story.selected = i
                return Story.keypressed("return")
            end
        end
    elseif Story.mode == "cutscene" and Story.cutscene and Story.cutscene.done then
        local choice = Story.cutscene.chapter.choices and Story.cutscene.chapter.choices[1]
        if choice then
            for i = 1, #choice.options do
                local by = 320 + (i - 1) * 76
                if x >= 270 and x <= 1010 and y >= by and y <= by + 52 then
                    Story.choiceSelected = i
                    return Story.keypressed("return")
                end
            end
        end
    end

    return Story.keypressed("space")
end

return Story
