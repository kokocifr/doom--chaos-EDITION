local Caretaker = {}

local FILE = "caretaker_save.dat"

Caretaker.active = false
Caretaker.assets = {}
Caretaker.data = {
    night = 1,
    unlockedNight = 1,
    notes = {},
    archive = {},
    endings = {},
    anomaliesFound = 0,
    tasksDone = 0
}

local W, H = 1280, 720
local TILE = 32

local anomalyTypes = {
    "Moved Object",
    "Missing Object",
    "Extra Object",
    "Changed Painting",
    "Door Problem",
    "Light Problem",
    "Strange Sound",
    "Shadow Figure",
    "Layout Change"
}

local roomsBase = {
    {name = "Library", x = 80, y = 82, w = 285, h = 205, floor = {0.19, 0.15, 0.17}, light = true},
    {name = "Office", x = 390, y = 88, w = 220, h = 175, floor = {0.19, 0.18, 0.16}, light = true},
    {name = "Grand Hall", x = 500, y = 242, w = 280, h = 170, floor = {0.23, 0.19, 0.15}, light = true},
    {name = "Bedroom", x = 865, y = 78, w = 300, h = 210, floor = {0.21, 0.16, 0.16}, light = true},
    {name = "Kitchen", x = 80, y = 340, w = 295, h = 205, floor = {0.17, 0.18, 0.16}, light = true},
    {name = "Bathroom", x = 400, y = 348, w = 200, h = 160, floor = {0.17, 0.18, 0.20}, light = true},
    {name = "Storage", x = 628, y = 350, w = 230, h = 160, floor = {0.15, 0.13, 0.12}, light = false},
    {name = "Greenhouse", x = 890, y = 338, w = 290, h = 210, floor = {0.12, 0.18, 0.13}, light = false},
    {name = "Basement", x = 350, y = 538, w = 270, h = 150, floor = {0.12, 0.11, 0.105}, light = false, lockedUntil = 7},
    {name = "Entrance Hall", x = 500, y = 505, w = 285, h = 160, floor = {0.23, 0.20, 0.17}, light = true},
    {name = "Attic", x = 665, y = 538, w = 250, h = 150, floor = {0.14, 0.12, 0.13}, light = false, lockedUntil = 4}
}

local taskPool = {
    {text = "Check the generator", room = "Basement", target = "generator"},
    {text = "Water the plants", room = "Greenhouse", target = "plants"},
    {text = "Lock the windows", room = "Bedroom", target = "window"},
    {text = "Clean a room", room = "Bathroom", target = "sink"},
    {text = "Return books to the library", room = "Library", target = "books"},
    {text = "Inspect a bedroom", room = "Bedroom", target = "bed"},
    {text = "Fix broken lights", room = "Storage", target = "light"},
    {text = "Check strange noises", room = "Attic", target = "noise"},
    {text = "Read notes", room = "Office", target = "note"}
}

local storyNotes = {
    "The house does not decay. It revises.",
    "A caretaker before you wrote the same date seven times.",
    "Blueprints show a basement that should not fit beneath the hall.",
    "The family portraits lose people when nobody is watching.",
    "Someone has been watering the plants from inside locked rooms.",
    "A report says the manor was built around a sound, not a foundation.",
    "Night seven: the house remembers who opened the first door."
}

local caretakerLogs = {
    "Log 1: The previous caretaker wrote one instruction three times: leave before 6 AM.",
    "Log 2: The youngest child heard voices in the walls. The family blamed old pipes.",
    "Log 3: One face vanished from every family photo after the locked bedroom opened.",
    "Log 4: The manor replayed an argument that nobody living could have recorded.",
    "Log 5: The basement seal was built by the family, not for the family.",
    "Log 6: Rooms began repeating because the house was practicing how to keep people.",
    "Log 7: The family became part of the manor's memory. The entity was the first caretaker.",
    "Log 8: Your choice decides what the house remembers next."
}

local objectDescriptions = {
    bed = "The sheets are tucked with military precision. The pillow has a dent shaped like someone left seconds ago.",
    books = "Most books are family ledgers. Several pages have been rewritten in the same handwriting years apart.",
    plants = "The soil is damp. You did not water these yet.",
    window = "The latch is cold and scratched. Something has been testing it from the outside.",
    cabinet = "The cabinet smells like dust and lavender. One shelf is cleaner than the rest.",
    desk = "The desk is covered in old appointment cards. Tonight's date appears on all of them.",
    sink = "Rust stains circle the drain. The water runs for one second before stopping by itself.",
    generator = "The generator coughs under the floorboards. It sounds almost like breathing.",
    light = "The bulb flickers in a slow pattern, like a signal trying to remember words.",
    noise = "The rafters tick and flex above you. The sound moves when you stop moving.",
    note = "The paper is brittle, but the ink looks fresh.",
    painting = "The eyes have been painted over more than once. The newest layer is still glossy.",
    door = "This door does not belong to this wall.",
    clock = "The hands move backward. The ticking continues even when the pendulum stops.",
    archive = "A heavy caretaker ledger chained to the table. Its pages list nights that have not happened yet."
}

local storyChapters = {
    [1] = {
        title = "Night 1: The Rule",
        entries = {
            "Previous Caretaker Note: Do not stay after 6 AM.",
            "The manor is clean, stocked, and warm, though nobody has lived here for years.",
            "A locked basement door bears fresh scratches on the inside."
        }
    },
    [2] = {
        title = "Night 2: Voices in the Walls",
        entries = {
            "Child's Diary: I heard mother speaking from inside the wall again.",
            "A chair is facing the corner. You do not remember leaving it that way.",
            "The wall beside the library ticks like a clock with no hands."
        }
    },
    [3] = {
        title = "Night 3: The Missing Face",
        entries = {
            "The locked bedroom opens by itself after the lights fail.",
            "Old Photo: four family members at dinner. One face has been rubbed away.",
            "A wardrobe contains caretaker uniforms in your size."
        }
    },
    [4] = {
        title = "Night 4: Rehearsal",
        entries = {
            "Audio Log: an argument plays through the walls, but the recording device is empty.",
            "The house repeats the same slammed door every eleven minutes.",
            "A note in the office says: The manor stores grief better than paper."
        }
    },
    [5] = {
        title = "Night 5: The Seal",
        entries = {
            "Research File: the family tried to seal something beneath the basement stairs.",
            "The entity stands clearly now. It looks less like a monster than a warning.",
            "Blueprints show a sealed room labeled MEMORY WELL."
        }
    },
    [6] = {
        title = "Night 6: Impossible Rooms",
        entries = {
            "Doors begin leading to rooms that should be across the manor.",
            "A message appears in dust: We chose you because you came back.",
            "The house speaks your title through the radio: caretaker, caretaker, caretaker."
        }
    },
    [7] = {
        title = "Night 7: The Family",
        entries = {
            "The basement unlocks. The air below is warmer than the house above.",
            "Final File: the family did not disappear. The house learned how to keep them.",
            "The entity is the first caretaker, still trying to end the replay."
        }
    },
    [8] = {
        title = "Night 8: What Remains",
        entries = {
            "The manor no longer hides the ending. Every room is showing the consequence of your choice.",
            "The ledger opens by itself to Log 8.",
            "The house waits to see whether you understand what you did."
        }
    }
}

local endingChoices = {
    {key = "burn", label = "Burn the house"},
    {key = "free", label = "Free the entity"},
    {key = "leave", label = "Leave and forget"},
    {key = "stay", label = "Stay and become the new caretaker"}
}

local state
local playHouseSound

local function copyRoom(room)
    local out = {}
    for k, v in pairs(room) do
        if type(v) == "table" then
            out[k] = {v[1], v[2], v[3], v[4]}
        else
            out[k] = v
        end
    end
    return out
end

local function serialize(value, indent)
    indent = indent or ""
    local t = type(value)
    if t == "number" or t == "boolean" then return tostring(value) end
    if t == "string" then return string.format("%q", value) end
    if t ~= "table" then return "nil" end
    local out, nextIndent = {"{"}, indent .. "  "
    for k, v in pairs(value) do
        local key = type(k) == "string" and k:match("^[_%a][_%w]*$") and k or "[" .. serialize(k, nextIndent) .. "]"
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

function Caretaker.save()
    love.filesystem.write(FILE, "return " .. serialize(Caretaker.data))
end

function Caretaker.load()
    if love.filesystem.getInfo(FILE) then
        local chunk = love.filesystem.load(FILE)
        if chunk then
            local ok, data = pcall(chunk)
            if ok and type(data) == "table" then
                merge(Caretaker.data, data)
            end
        end
    end

    local names = {"A5", "A4", "Outside", "Inside_E", "Inside_D", "Inside_C"}
    for _, name in ipairs(names) do
        local path = "assets/horror/" .. name .. ".png"
        if love.filesystem.getInfo(path) then
            local ok, img = pcall(love.graphics.newImage, path)
            if ok and img then
                img:setFilter("nearest", "nearest")
                Caretaker.assets[name] = img
            end
        end
    end
end

local function roomByName(name)
    for _, room in ipairs(state.rooms) do
        if room.name == name then return room end
    end
    return state.rooms[1]
end

local function addObject(roomName, kind, label, x, y, w, h, taskTarget)
    local room = roomByName(roomName)
    local hitboxScale = {
        painting = 0,
        window = 0,
        note = 0,
        light = 0,
        noise = 0,
        archive = 0.50,
        clock = 0.35,
        plants = 0.45,
        books = 0.62,
        cabinet = 0.68,
        bed = 0.70,
        desk = 0.72,
        sink = 0.58,
        generator = 0.78,
        door = 0.45
    }
    local scale = hitboxScale[kind] or 0.65
    local hx = w * (1 - scale) * 0.5
    local hy = h * (1 - scale) * 0.5
    state.objects[#state.objects + 1] = {
        room = roomName,
        kind = kind,
        label = label,
        x = room.x + x,
        y = room.y + y,
        w = w,
        h = h,
        taskTarget = taskTarget,
        solid = scale > 0,
        hitbox = {
            x = hx,
            y = hy,
            w = w * scale,
            h = h * scale
        }
    }
end

local function buildObjects()
    addObject("Entrance Hall", "painting", "Family Painting", 104, 18, 48, 34)
    addObject("Entrance Hall", "cabinet", "Old Cabinet", 32, 92, 58, 36)
    addObject("Grand Hall", "clock", "Backward Clock", 122, 24, 36, 62)
    addObject("Grand Hall", "painting", "Changed Portrait", 34, 36, 50, 38)
    addObject("Grand Hall", "cabinet", "Hall Cabinet", 194, 88, 58, 42)
    addObject("Grand Hall", "archive", "Caretaker Ledger", 102, 104, 78, 38, "archive")
    addObject("Library", "books", "Library Books", 26, 26, 52, 128, "books")
    addObject("Library", "books", "Tall Bookshelf", 178, 26, 52, 128)
    addObject("Office", "desk", "Writing Desk", 64, 72, 90, 44)
    addObject("Office", "note", "Old Note", 96, 62, 18, 16, "note")
    addObject("Bedroom", "bed", "Cold Bed", 34, 58, 96, 62, "bed")
    addObject("Bedroom", "window", "Bedroom Window", 188, 18, 48, 28, "window")
    addObject("Kitchen", "cabinet", "Kitchen Cabinet", 32, 28, 74, 42)
    addObject("Kitchen", "sink", "Dusty Sink", 170, 92, 52, 30)
    addObject("Bathroom", "sink", "Bathroom Sink", 50, 44, 42, 32, "sink")
    addObject("Bathroom", "cabinet", "Mirror Cabinet", 150, 42, 46, 42)
    addObject("Storage", "light", "Broken Light", 96, 44, 28, 28, "light")
    addObject("Storage", "cabinet", "Storage Cabinet", 144, 72, 48, 56)
    addObject("Greenhouse", "plants", "Dry Plants", 38, 68, 72, 46, "plants")
    addObject("Greenhouse", "plants", "Tall Plant", 176, 42, 44, 68)
    addObject("Basement", "generator", "Generator", 92, 70, 80, 48, "generator")
    addObject("Attic", "noise", "Noise in the Rafters", 130, 44, 42, 42, "noise")
end

local function createAnomalies(night)
    local list = {}
    local count = math.min(2 + math.floor(night / 2), 6)
    for i = 1, count do
        local kind = anomalyTypes[love.math.random(1, #anomalyTypes)]
        local room = state.rooms[love.math.random(1, #state.rooms)]
        list[#list + 1] = {kind = kind, room = room.name, reported = false}
    end
    return list
end

local function chooseTasks(night)
    if night >= 8 then
        return {
            {text = "Read the final ledger", room = "Grand Hall", target = "archive", done = false},
            {text = "Walk through what remains", room = "Grand Hall", target = "clock", done = false}
        }
    end

    local tasks, used = {}, {}
    local count = math.min(3 + math.floor((night - 1) / 2), 5)
    while #tasks < count do
        local pick = taskPool[love.math.random(1, #taskPool)]
        local room = roomByName(pick.room)
        if room and (not room.lockedUntil or night >= room.lockedUntil) and not used[pick.text] then
            used[pick.text] = true
            tasks[#tasks + 1] = {text = pick.text, room = pick.room, target = pick.target, done = false}
        end
    end
    return tasks
end

local function archiveKey(night, index)
    return "night_" .. tostring(night) .. "_" .. tostring(index)
end

local function countDoneTasks()
    local count = 0
    for _, task in ipairs(state.tasks or {}) do
        if task.done then count = count + 1 end
    end
    return count
end

local function unlockStoryEntry(index, announce)
    local chapter = storyChapters[state.night]
    if not chapter or not chapter.entries[index] then return end
    local key = archiveKey(state.night, index)
    Caretaker.data.archive = Caretaker.data.archive or {}
    if Caretaker.data.archive[key] then return end

    Caretaker.data.archive[key] = {
        night = state.night,
        title = chapter.title,
        text = chapter.entries[index]
    }

    state.storyPopup = chapter.entries[index]
    state.storyPopupTimer = announce and 5.5 or 3.2
    state.message = "Story Archive updated."
    state.messageTimer = 2.4
    Caretaker.save()
end

local function updateStoryProgress()
    local done = countDoneTasks()
    unlockStoryEntry(1, done == 1)
    if done >= math.max(2, math.ceil(#state.tasks * 0.5)) then
        unlockStoryEntry(2, true)
    end
    if done >= #state.tasks then
        unlockStoryEntry(3, true)
    end
end

local function resetNight(night)
    night = math.max(1, math.min(8, night or Caretaker.data.night or 1))
    state = {
        night = night,
        player = {x = 250, y = 214, r = 11, speed = 92, sprintNoise = 0, facing = 0},
        rooms = {},
        corridors = {},
        objects = {},
        tasks = {},
        anomalies = {},
        reportOpen = false,
        selectedReport = 1,
        inspect = nil,
        logMenuOpen = false,
        selectedLog = 1,
        interactText = "",
        message = night >= 8 and "Night 8. The ending is inside the house." or "Night " .. night .. ". The house is quiet.",
        messageTimer = 4,
        storyPopup = nil,
        storyPopupTimer = 0,
        endingChoiceOpen = false,
        selectedEnding = 1,
        awareness = 8 + night * 3,
        clock = 0,
        battery = 1,
        flashlight = true,
        inventory = {},
        entities = {},
        entityTimer = love.math.random(4, 10),
        soundTimer = love.math.random(2, 5),
        stepTimer = 0,
        corruptions = {},
        glitch = 0,
        complete = false,
        ending = nil
    }

    for _, room in ipairs(roomsBase) do
        local r = copyRoom(room)
        if night >= 4 and love.math.random() < 0.22 then
            r.x = r.x + love.math.random(-10, 10)
            r.y = r.y + love.math.random(-8, 8)
        end
        state.rooms[#state.rooms + 1] = r
    end

    state.corridors = {
        {x = 330, y = 206, w = 625, h = 72, name = "north gallery"},
        {x = 320, y = 386, w = 770, h = 76, name = "south gallery"},
        {x = 580, y = 178, w = 100, h = 380, name = "central spine"},
        {x = 210, y = 206, w = 160, h = 72, name = "library archway"},
        {x = 948, y = 210, w = 128, h = 70, name = "bedroom archway"},
        {x = 205, y = 386, w = 176, h = 76, name = "kitchen archway"},
        {x = 858, y = 386, w = 178, h = 76, name = "greenhouse archway"},
        {x = 442, y = 510, w = 410, h = 72, name = "lower stair landing"}
    }

    buildObjects()
    state.tasks = chooseTasks(night)
    state.anomalies = createAnomalies(night)

    if night >= 8 then
        unlockStoryEntry(1, false)
        unlockStoryEntry(2, false)
        unlockStoryEntry(3, false)
        state.awareness = 80
    end

    for i = 1, math.min(18, 4 + night * 2) do
        local room = state.rooms[love.math.random(1, #state.rooms)]
        if not room.lockedUntil or night >= room.lockedUntil then
            state.corruptions[#state.corruptions + 1] = {
                x = room.x + love.math.random(24, math.max(25, room.w - 24)),
                y = room.y + love.math.random(24, math.max(25, room.h - 24)),
                r = love.math.random(8, 24),
                pulse = love.math.random() * 6.28
            }
        end
    end

    if night >= 2 then
        local object = state.objects[love.math.random(1, #state.objects)]
        object.x = object.x + love.math.random(-28, 28)
        object.y = object.y + love.math.random(-18, 18)
        object.anomaly = "Moved Object"
    end
    if night >= 4 then
        local room = state.rooms[love.math.random(1, #state.rooms)]
        addObject(room.name, "door", "Wrong Door", math.floor(room.w * 0.55), room.h - 24, 34, 18)
        state.objects[#state.objects].anomaly = "Extra Object"
    end
end

function Caretaker.start()
    Caretaker.active = true
    _G.horrorMode = false
    _G.memoryMode = false
    resetNight(Caretaker.data.night or 1)
    local ok, Audio = pcall(require, "audio")
    if ok then
        Audio.setMusicMood("Memory")
        playHouseSound(Audio, "house", 0.34)
        playHouseSound(Audio, "clock", 0.20)
    end
end

function Caretaker.stop()
    Caretaker.active = false
    Caretaker.save()
end

function Caretaker.isActive()
    return Caretaker.active == true
end

local function insideRoom(x, y, room)
    return x >= room.x + 14 and x <= room.x + room.w - 14 and y >= room.y + 14 and y <= room.y + room.h - 14
end

local function currentRoom()
    if not state then return nil end
    for _, room in ipairs(state.rooms) do
        if (not room.lockedUntil or state.night >= room.lockedUntil) and insideRoom(state.player.x, state.player.y, room) then
            return room
        end
    end
    return nil
end

local function collides(x, y)
    local inAnyRoom = false
    for _, room in ipairs(state.rooms) do
        if not room.lockedUntil or state.night >= room.lockedUntil then
            if insideRoom(x, y, room) then
                inAnyRoom = true
                break
            end
        end
    end
    if not inAnyRoom then
        for _, hall in ipairs(state.corridors or {}) do
            if x >= hall.x and x <= hall.x + hall.w and y >= hall.y and y <= hall.y + hall.h then
                inAnyRoom = true
                break
            end
        end
    end
    if not inAnyRoom then return true end

    local radius = state.player.r or 10
    for _, object in ipairs(state.objects) do
        if object.solid and object.hitbox then
            local hb = object.hitbox
            local ox = object.x + hb.x
            local oy = object.y + hb.y
            local nearestX = math.max(ox, math.min(x, ox + hb.w))
            local nearestY = math.max(oy, math.min(y, oy + hb.h))
            local dx = x - nearestX
            local dy = y - nearestY
            if dx * dx + dy * dy < radius * radius then
                return true
            end
        elseif object.solid and x > object.x and x < object.x + object.w and y > object.y and y < object.y + object.h then
            return true
        end
    end
    return false
end

local function nearestObject(maxDist)
    local best, bestD = nil, maxDist or 42
    for _, object in ipairs(state.objects) do
        local cx, cy = object.x + object.w * 0.5, object.y + object.h * 0.5
        local dx, dy = cx - state.player.x, cy - state.player.y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < bestD then
            best, bestD = object, d
        end
    end
    return best
end

local function nearestEntity(maxDist)
    local best, bestD = nil, maxDist or 90
    for _, entity in ipairs(state.entities or {}) do
        local dx, dy = entity.x - state.player.x, entity.y - state.player.y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < bestD then
            best, bestD = entity, d
        end
    end
    return best
end

local function allTasksDone()
    for _, task in ipairs(state.tasks) do
        if not task.done then return false end
    end
    return true
end

local function unreadNote()
    return storyNotes[state.night] or storyNotes[#storyNotes]
end

local function completeTaskFor(target)
    for _, task in ipairs(state.tasks) do
        if not task.done and task.target == target then
            task.done = true
            state.message = task.text .. " complete."
            state.messageTimer = 2.5
            Caretaker.data.tasksDone = (Caretaker.data.tasksDone or 0) + 1
            updateStoryProgress()
            Caretaker.save()
            return true
        end
    end
    return false
end

local function openInspection(title, body, object)
    local room = object and object.room or (currentRoom() and currentRoom().name) or "Unknown Room"
    local actionLabels = {
        sink = "Turn faucet / clean",
        window = "Lock window",
        cabinet = "Open cabinet",
        books = "Return books",
        bed = "Inspect bedding",
        plants = "Water plants",
        generator = "Start generator",
        light = "Fix light",
        note = "Read note",
        archive = "Open ledger",
        clock = "Touch clock",
        painting = "Inspect portrait",
        door = "Try door",
        desk = "Search desk",
        noise = "Listen closely"
    }
    state.inspect = {
        title = title or "Inspection",
        room = room,
        body = body or "There is nothing useful here.",
        kind = object and object.kind or "note",
        object = object,
        action = object and (actionLabels[object.kind] or "Use object") or "Close",
        actionDone = object and object.used or false
    }
    state.message = ""
    state.messageTimer = 0

    local ok, Audio = pcall(require, "audio")
    if ok then
        if object and object.kind == "note" then
            playHouseSound(Audio, "static", 0.08)
        elseif object and object.kind == "door" then
            playHouseSound(Audio, "creak", 0.13)
        elseif object and object.kind == "clock" then
            playHouseSound(Audio, "clock", 0.10)
        else
            playHouseSound(Audio, "house", 0.06)
        end
    end
end

local function openLogMenu()
    state.logMenuOpen = true
    state.selectedLog = math.max(1, math.min(8, state.selectedLog or 1))
    local ok, Audio = pcall(require, "audio")
    if ok then
        playHouseSound(Audio, "creak", 0.20)
        playHouseSound(Audio, "static", 0.12)
    end
end

local function openSelectedLog()
    local index = math.max(1, math.min(8, state.selectedLog or 1))
    local unlocked = index <= state.night or (Caretaker.data.archive and Caretaker.data.archive[archiveKey(index, 1)])
    local body = unlocked and caretakerLogs[index] or "This page is stuck shut. The house has not remembered this night yet."
    state.logMenuOpen = false
    state.inspect = {
        title = "Log " .. tostring(index),
        room = "Caretaker Ledger",
        body = body,
        kind = "archive"
    }
    local ok, Audio = pcall(require, "audio")
    if ok then
        playHouseSound(Audio, "static", 0.18)
        playHouseSound(Audio, "clock", 0.16)
    end
end

local function performInspectionAction()
    if not state.inspect then return end
    local object = state.inspect.object
    if not object then
        state.inspect = nil
        return
    end

    local ok, Audio = pcall(require, "audio")
    local kind = object.kind
    local result = objectDescriptions[kind] or state.inspect.body

    if kind == "archive" then
        state.inspect = nil
        openLogMenu()
        completeTaskFor("archive")
        return
    elseif kind == "note" then
        local note = unreadNote()
        Caretaker.data.notes[state.night] = note
        object.used = true
        state.inventory[#state.inventory + 1] = "Note " .. state.night
        result = note .. "\n\nYou fold the note into your pocket."
        completeTaskFor(object.taskTarget or "note")
        updateStoryProgress()
        if ok then playHouseSound(Audio, "static", 0.16) end
    elseif kind == "sink" then
        object.used = true
        result = "You turn the faucet. Rust-colored water coughs out, then clears. You wipe the basin until the stain forms a name you do not recognize."
        completeTaskFor(object.taskTarget or "sink")
        if ok then playHouseSound(Audio, "house", 0.18) end
    elseif kind == "window" then
        object.used = true
        object.locked = true
        result = "You pull the latch down. Something taps once from the other side, then stops."
        completeTaskFor(object.taskTarget or "window")
        if ok then playHouseSound(Audio, "knock", 0.30) end
    elseif kind == "cabinet" then
        object.used = true
        object.open = not object.open
        result = object.open and "You open the cabinet. Inside are folded uniforms, each tagged with a different year." or "You close the cabinet. It clicks shut too loudly."
        if ok then playHouseSound(Audio, "creak", 0.22) end
    elseif kind == "books" then
        object.used = true
        result = "You place the books back in order. One spine turns warm under your hand: FAMILY LEDGER, FINAL WEEK."
        completeTaskFor(object.taskTarget or "books")
        if ok then playHouseSound(Audio, "house", 0.16) end
    elseif kind == "bed" then
        object.used = true
        result = "You smooth the sheets. The dent in the pillow slowly returns, as if an invisible head is lying down."
        completeTaskFor(object.taskTarget or "bed")
        if ok then playHouseSound(Audio, "breath", 0.20) end
    elseif kind == "plants" then
        object.used = true
        result = "You water the plant. The leaves twist toward you, then toward the basement."
        completeTaskFor(object.taskTarget or "plants")
        if ok then playHouseSound(Audio, "house", 0.16) end
    elseif kind == "generator" then
        object.used = true
        result = "You pull the starter. The generator catches, then beats like a tired heart under the floor."
        completeTaskFor(object.taskTarget or "generator")
        if ok then playHouseSound(Audio, "light", 0.24) end
    elseif kind == "light" then
        object.used = true
        result = "You tighten the bulb. The room brightens for three seconds, and the shadow in the corner loses its shape."
        completeTaskFor(object.taskTarget or "light")
        if ok then playHouseSound(Audio, "light", 0.24) end
    elseif kind == "noise" then
        object.used = true
        result = "You stand still and listen. The rafters are not creaking. Someone is walking above them."
        completeTaskFor(object.taskTarget or "noise")
        if ok then playHouseSound(Audio, "step", 0.28) end
    elseif kind == "clock" then
        object.used = true
        result = "You stop the pendulum with your fingers. The ticking continues from inside the wall."
        completeTaskFor(object.taskTarget or "clock")
        if ok then playHouseSound(Audio, "clock", 0.24) end
    elseif kind == "painting" then
        object.used = true
        result = "You lean closer. The painted eyes are not following you. They are looking behind you."
        if ok then playHouseSound(Audio, "gasp", 0.16) end
    elseif kind == "door" then
        object.used = true
        result = "You test the handle. The door breathes out cold air, but it will not open from this side."
        if ok then playHouseSound(Audio, "creak", 0.25) end
    elseif kind == "desk" then
        object.used = true
        result = "You search the drawers. Every appointment card has your handwriting on it."
        if ok then playHouseSound(Audio, "static", 0.12) end
    else
        object.used = true
        result = "You use it carefully. The manor seems to notice."
        completeTaskFor(object.taskTarget)
    end

    if object.anomaly and not object.reported then
        state.awareness = math.max(0, state.awareness - 4)
        result = result .. "\n\nSomething about this is wrong. You should report it."
    end

    state.inspect.body = result
    state.inspect.actionDone = true
    state.inspect.action = "Done"
    Caretaker.save()
end

local function interact()
    if state.complete then
        return
    end

    local room = currentRoom()
    if room and room.name == "Basement" and state.night == 7 and allTasksDone() then
        state.endingChoiceOpen = true
        state.message = "The house waits for your answer."
        state.messageTimer = 3
        return
    end

    if room and room.name == "Entrance Hall" and state.player.x < room.x + 42 and allTasksDone() then
        state.complete = true
        state.message = "Night " .. state.night .. " survived. Return tomorrow."
        state.messageTimer = 4
        Caretaker.data.unlockedNight = math.max(Caretaker.data.unlockedNight or 1, math.min(8, state.night + 1))
        Caretaker.data.night = math.min(8, state.night + 1)
        if state.night == 7 then
            Caretaker.data.endings.leave = true
            state.ending = "Leave and Forget: You survive, but the manor keeps replaying."
        end
        Caretaker.save()
        return
    end

    local object = nearestObject(48)
    if not object then
        state.message = "Nothing answers."
        state.messageTimer = 1.5
        return
    end

    local body = objectDescriptions[object.kind] or "You inspect it carefully. The house gives nothing away."

    if object.anomaly and not object.reported then
        body = body .. "\n\nSomething about this is wrong. You should report it."
    end

    openInspection(object.label, body, object)
end

local function reportAnomaly()
    local room = currentRoom()
    if not room then return end
    local choice = anomalyTypes[state.selectedReport]

    if choice == "Shadow Figure" then
        local entity = nearestEntity(96)
        if entity then
            for i = #state.entities, 1, -1 do
                if state.entities[i] == entity then
                    table.remove(state.entities, i)
                    break
                end
            end
            state.message = "Report accepted: Shadow Figure."
            state.messageTimer = 3
            state.awareness = math.max(0, state.awareness - 10)
            Caretaker.data.anomaliesFound = (Caretaker.data.anomaliesFound or 0) + 1
            local ok, Audio = pcall(require, "audio")
            if ok then
                playHouseSound(Audio, "gasp", 0.12)
                playHouseSound(Audio, "static", 0.10)
            end
            Caretaker.save()
            return
        end
    end

    for _, anomaly in ipairs(state.anomalies) do
        if not anomaly.reported and anomaly.room == room.name and anomaly.kind == choice then
            anomaly.reported = true
            state.message = "Report accepted: " .. choice .. " in " .. room.name
            state.messageTimer = 3
            state.awareness = math.max(0, state.awareness - 8)
            Caretaker.data.anomaliesFound = (Caretaker.data.anomaliesFound or 0) + 1
            local ok, Audio = pcall(require, "audio")
            if ok then
                playHouseSound(Audio, "static", 0.14)
                playHouseSound(Audio, "clock", 0.10)
            end
            Caretaker.save()
            return
        end
    end
    state.message = "Report rejected. The house noticed."
    state.messageTimer = 2.5
    state.awareness = state.awareness + 7
end

function playHouseSound(Audio, kind, volume)
    if not Audio then return end
    if kind == "step" then
        Audio.play("footstep", volume or 0.34, 0.88 + love.math.random() * 0.12)
    elseif kind == "run" then
        Audio.play("footstepRun", volume or 0.44, 0.92 + love.math.random() * 0.14)
    elseif kind == "knock" then
        Audio.play("doorKnock", volume or 0.45, 0.90 + love.math.random() * 0.1)
    elseif kind == "creak" then
        Audio.play("doorCreak", volume or 0.38, 0.70 + love.math.random() * 0.15)
    elseif kind == "breath" then
        Audio.play("breath", volume or 0.36, 0.62 + love.math.random() * 0.12)
    elseif kind == "static" then
        Audio.play("glitch", volume or 0.30, 0.56 + love.math.random() * 0.12)
    elseif kind == "house" then
        Audio.play("houseAmbient", volume or 0.32, 0.82 + love.math.random() * 0.18)
    elseif kind == "clock" then
        Audio.play("clockTick", volume or 0.26, 0.94 + love.math.random() * 0.08)
    elseif kind == "light" then
        Audio.play("lightBuzz", volume or 0.24, 0.98 + love.math.random() * 0.08)
    elseif kind == "gasp" then
        Audio.play("gaspHorror", volume or 0.42, 0.92 + love.math.random() * 0.12)
    elseif kind == "charge" then
        Audio.play("ghost_moan", volume or 0.44, 0.92 + love.math.random() * 0.10)
        Audio.play("gaspHorror", (volume or 0.44) * 0.8, 0.86 + love.math.random() * 0.12)
        Audio.play("horrorCrash", (volume or 0.44) * 0.65, 0.82 + love.math.random() * 0.08)
    elseif kind == "crash" then
        Audio.play("horrorCrash", volume or 0.38, 0.86 + love.math.random() * 0.12)
    end
end

local function spawnEntity()
    local room = state.rooms[love.math.random(1, #state.rooms)]
    state.entities[#state.entities + 1] = {
        x = room.x + love.math.random(28, math.max(29, room.w - 28)),
        y = room.y + love.math.random(28, math.max(29, room.h - 28)),
        homeX = room.x + room.w * 0.5,
        homeY = room.y + room.h * 0.5,
        timer = love.math.random() * 7 + 7,
        window = love.math.random() < 0.45,
        tall = love.math.random() < 0.35,
        drift = love.math.random() * 6.28,
        alpha = love.math.random() * 0.28 + 0.42,
        vx = love.math.random(-18, 18),
        vy = love.math.random(-12, 12),
        phase = love.math.random() * 6.28,
        reported = false,
        charge = false,
        chargeTimer = 0,
        sawPlayer = false
    }
    state.awareness = state.awareness + 2
end

local function spawnCorruptedEntities(count)
    for _ = 1, count do
        spawnEntity()
    end
end

function Caretaker.update(dt)
    if not Caretaker.active or not state then return end

    local ok, Audio = pcall(require, "audio")
    if ok then
        Audio.setMusicMood("Memory")
        if Audio.currentMusic then
            Audio.currentMusic:setPitch(math.max(0.72, 1 - state.night * 0.025 - state.awareness * 0.001))
        end
    end

    if state.complete then
        state.messageTimer = math.max(0, state.messageTimer - dt)
        state.storyPopupTimer = math.max(0, state.storyPopupTimer - dt)
        return
    end

    if state.inspect then
        state.messageTimer = math.max(0, state.messageTimer - dt)
        state.storyPopupTimer = math.max(0, state.storyPopupTimer - dt)
        return
    end

    local dx, dy = 0, 0
    if love.keyboard.isDown("w") or love.keyboard.isDown("up") then dy = dy - 1 end
    if love.keyboard.isDown("s") or love.keyboard.isDown("down") then dy = dy + 1 end
    if love.keyboard.isDown("a") or love.keyboard.isDown("left") then dx = dx - 1 end
    if love.keyboard.isDown("d") or love.keyboard.isDown("right") then dx = dx + 1 end
    local len = math.sqrt(dx * dx + dy * dy)
    if len > 0 then
        dx, dy = dx / len, dy / len
        local sprint = love.keyboard.isDown("lshift") or love.keyboard.isDown("rshift")
        local speed = state.player.speed * (sprint and 1.55 or 1)
        local nx, ny = state.player.x + dx * speed * dt, state.player.y + dy * speed * dt
        if not collides(nx, state.player.y) then state.player.x = nx end
        if not collides(state.player.x, ny) then state.player.y = ny end
        if sprint then
            state.player.sprintNoise = state.player.sprintNoise + dt
            state.awareness = state.awareness + dt * 1.4
        end

        state.stepTimer = state.stepTimer - dt
        if state.stepTimer <= 0 then
            state.stepTimer = sprint and 0.28 or 0.48
            if ok then
                playHouseSound(Audio, sprint and "run" or "step", sprint and 0.56 or 0.42)
            end
        end
    end

    local okVirtual, Virtual = pcall(require, "virtual")
    local mx, my
    if okVirtual and Virtual.getMousePosition then
        mx, my = Virtual.getMousePosition()
    else
        mx, my = love.mouse.getPosition()
    end
    state.player.facing = math.atan2 and math.atan2(my - state.player.y, mx - state.player.x) or math.atan(my - state.player.y, mx - state.player.x)

    state.clock = state.clock + dt * (0.78 + state.night * 0.04)
    state.battery = math.max(0, state.battery - (state.flashlight and dt * 0.0028 or dt * 0.0005))
    state.messageTimer = math.max(0, state.messageTimer - dt)
    state.storyPopupTimer = math.max(0, state.storyPopupTimer - dt)
    state.glitch = math.max(0, state.glitch - dt)

    state.soundTimer = state.soundTimer - dt
    if state.soundTimer <= 0 then
        state.soundTimer = love.math.random(2, 7)
        local roll = love.math.random(1, 8)
        if roll == 1 then
            state.message = "Footsteps upstairs."
            if ok then playHouseSound(Audio, "step", 0.17) end
        elseif roll == 2 then
            state.message = "A knock from somewhere behind a wall."
            if ok then playHouseSound(Audio, "knock", 0.20) end
        elseif roll == 3 then
            state.message = "Old wood bends in the dark."
            if ok then playHouseSound(Audio, "creak", 0.18) end
        elseif roll == 4 then
            state.message = "The radio whispers under the music."
            if ok then playHouseSound(Audio, "static", 0.11) end
        elseif roll == 5 then
            state.message = "Breathing, too close to be upstairs."
            if ok then playHouseSound(Audio, "breath", 0.12) end
        elseif roll == 6 then
            state.message = "The house settles like it is turning in its sleep."
            if ok then playHouseSound(Audio, "house", 0.12) end
        elseif roll == 7 then
            state.message = "A light hums in a room you already checked."
            if ok then playHouseSound(Audio, "light", 0.08) end
        else
            state.message = "A clock ticks behind a wall with no clock."
            if ok then playHouseSound(Audio, "clock", 0.10) end
        end
        state.messageTimer = 2.2
        state.awareness = state.awareness + 2
    end

    state.entityTimer = state.entityTimer - dt
    local chance = 1 + state.night * 0.22 + state.awareness * 0.012
    if state.entityTimer <= 0 then
        state.entityTimer = love.math.random(6, 18)
        if love.math.random() < math.min(0.86, chance * 0.22) then
            spawnCorruptedEntities(love.math.random(1, math.min(5, 2 + math.floor(state.night / 2))))
            if ok and love.math.random() < 0.55 then
                playHouseSound(Audio, "breath", 0.10)
            end
        end
    end

    for i = #state.entities, 1, -1 do
        local entity = state.entities[i]
        entity.timer = entity.timer - dt
        entity.drift = entity.drift + dt
        entity.phase = (entity.phase or 0) + dt * 2.5

        local ex, ey = state.player.x - entity.x, state.player.y - entity.y
        local dist = math.sqrt(ex * ex + ey * ey)
        local facingEntity = false
        if dist > 0 then
            local fx, fy = math.cos(state.player.facing or 0), math.sin(state.player.facing or 0)
            facingEntity = (ex / dist) * fx + (ey / dist) * fy > -0.25
        end

        if not entity.charge and dist < 190 and facingEntity then
            entity.charge = true
            entity.chargeTimer = 2.2
            entity.sawPlayer = true
            state.message = "It saw you."
            state.messageTimer = 1.8
            if ok then playHouseSound(Audio, "charge", 0.58) end
        end

        if entity.charge then
            entity.chargeTimer = entity.chargeTimer - dt
            if dist > 0 then
                entity.x = entity.x + (ex / dist) * dt * 132
                entity.y = entity.y + (ey / dist) * dt * 132
            end
            if entity.chargeTimer <= 0 then
                entity.charge = false
                entity.vx = love.math.random(-26, 26)
                entity.vy = love.math.random(-18, 18)
            end
        else
            entity.x = entity.x + (entity.vx or 0) * dt + math.sin(entity.phase) * dt * 9
            entity.y = entity.y + (entity.vy or 0) * dt * 0.55
        end

        if entity.homeX and not entity.charge then
            entity.x = entity.x + (entity.homeX - entity.x) * dt * 0.08
            entity.y = entity.y + (entity.homeY - entity.y) * dt * 0.08
        end
        if not entity.charge and love.math.random() < dt * 0.18 then
            entity.vx = love.math.random(-20, 20)
            entity.vy = love.math.random(-14, 14)
        end
        local hitX, hitY = entity.x - state.player.x, entity.y - state.player.y
        if hitX * hitX + hitY * hitY < 24 * 24 then
            table.remove(state.entities, i)
            state.glitch = 0.5
            state.awareness = state.awareness + 9
            state.message = "It was not there."
            state.messageTimer = 2
            if ok then
                playHouseSound(Audio, "gasp", 0.14)
                playHouseSound(Audio, "static", 0.14)
                playHouseSound(Audio, "crash", 0.26)
            end
        elseif entity.timer <= 0 then
            table.remove(state.entities, i)
        end
    end

    if state.clock >= 360 then
        state.message = "6:00 AM. Leave through the entrance."
        state.messageTimer = 3
    end
end

local function nextTask()
    for _, task in ipairs(state.tasks or {}) do
        if not task.done then return task end
    end
    return nil
end

local function taskTargetPosition(task)
    if not task then return nil end
    for _, object in ipairs(state.objects or {}) do
        if object.taskTarget == task.target then
            return object.x + object.w * 0.5, object.y + object.h * 0.5, object.label
        end
    end
    local room = roomByName(task.room)
    if room then
        return room.x + room.w * 0.5, room.y + room.h * 0.5, room.name
    end
    return nil
end

local function drawSpriteQuad(assetName, sx, sy, sw, sh, x, y, scale, alpha)
    local img = Caretaker.assets[assetName]
    if not img then return false end
    local quad = love.graphics.newQuad(sx, sy, sw, sh, img:getWidth(), img:getHeight())
    love.graphics.setColor(0.88, 0.82, 0.76, alpha or 1)
    love.graphics.draw(img, quad, x, y, 0, scale or 1, scale or 1)
    return true
end

local function drawObject(object)
    local x, y, w, h = object.x, object.y, object.w, object.h
    love.graphics.setColor(0, 0, 0, 0.22)
    love.graphics.ellipse("fill", x + w * 0.5 + 6, y + h + 6, math.max(12, w * 0.52), 7)

    if object.kind == "bed" and drawSpriteQuad("Inside_C", 212, 562, 78, 64, x - 4, y - 4, 1.05, 0.95) then return end
    if object.kind == "books" and drawSpriteQuad("Inside_C", 5, 650, 43, 70, x, y - 6, 1.35, 0.95) then return end
    if object.kind == "plants" and drawSpriteQuad("Outside", 394, 78, 34, 150, x, y - 28, 0.62, 0.9) then return end
    if object.kind == "window" and drawSpriteQuad("Inside_C", 18, 23, 62, 40, x - 5, y - 4, 0.9, 0.9) then return end
    if object.kind == "cabinet" and drawSpriteQuad("Inside_D", 496, 290, 40, 78, x, y - 10, 0.85, 0.95) then return end

    local colors = {
        desk = {0.35, 0.20, 0.16},
        sink = {0.55, 0.54, 0.52},
        generator = {0.25, 0.26, 0.25},
        light = {0.85, 0.78, 0.52},
        note = {0.75, 0.68, 0.52},
        painting = {0.20, 0.13, 0.13},
        door = {0.18, 0.10, 0.09},
        noise = {0.12, 0.10, 0.10},
        clock = {0.20, 0.12, 0.08}
    }
    local c = colors[object.kind] or {0.28, 0.23, 0.20}
    love.graphics.setColor(c[1], c[2], c[3], 0.95)
    love.graphics.rectangle("fill", x, y, w, h, 3, 3)
    love.graphics.setColor(math.min(1, c[1] + 0.08), math.min(1, c[2] + 0.08), math.min(1, c[3] + 0.08), 0.55)
    love.graphics.rectangle("fill", x + 3, y + 3, w - 6, math.max(3, h * 0.22), 2, 2)
    love.graphics.setColor(0.08, 0.06, 0.05, 0.9)
    love.graphics.rectangle("line", x, y, w, h, 3, 3)
end

local function drawInspectionPreview(kind, x, y)
    love.graphics.setColor(0.015, 0.012, 0.010, 0.98)
    love.graphics.rectangle("fill", x, y, 198, 210, 5, 5)
    love.graphics.setColor(0.34, 0.27, 0.18, 0.7)
    love.graphics.rectangle("line", x, y, 198, 210, 5, 5)

    local preview = {
        kind = kind or "note",
        x = x + 72,
        y = y + 82,
        w = 58,
        h = 48
    }

    if kind == "sink" then
        preview.x, preview.y, preview.w, preview.h = x + 62, y + 82, 76, 42
        love.graphics.setColor(0.55, 0.54, 0.52)
        love.graphics.rectangle("fill", preview.x, preview.y, preview.w, preview.h, 8, 8)
        love.graphics.setColor(0.32, 0.34, 0.35)
        love.graphics.ellipse("fill", preview.x + preview.w * 0.5, preview.y + 21, 24, 12)
        love.graphics.setColor(0.80, 0.78, 0.70)
        love.graphics.rectangle("fill", preview.x + 32, preview.y - 18, 12, 22, 4, 4)
    elseif kind == "note" then
        love.graphics.setColor(0.72, 0.66, 0.48)
        love.graphics.rectangle("fill", x + 58, y + 54, 82, 112, 2, 2)
        love.graphics.setColor(0.22, 0.16, 0.12, 0.55)
        for i = 1, 6 do
            love.graphics.line(x + 72, y + 76 + i * 12, x + 128, y + 76 + i * 12)
        end
    elseif kind == "archive" then
        love.graphics.setColor(0.18, 0.09, 0.055)
        love.graphics.rectangle("fill", x + 44, y + 68, 110, 82, 4, 4)
        love.graphics.setColor(0.66, 0.50, 0.28)
        love.graphics.rectangle("line", x + 44, y + 68, 110, 82, 4, 4)
        love.graphics.line(x + 99, y + 70, x + 99, y + 148)
        love.graphics.printf("LOG", x + 44, y + 100, 110, "center")
    elseif kind == "clock" then
        love.graphics.setColor(0.16, 0.08, 0.045)
        love.graphics.rectangle("fill", x + 82, y + 54, 38, 104, 5, 5)
        love.graphics.setColor(0.70, 0.62, 0.46)
        love.graphics.circle("line", x + 101, y + 78, 18)
        love.graphics.line(x + 101, y + 78, x + 92, y + 83)
        love.graphics.line(x + 101, y + 78, x + 108, y + 68)
        love.graphics.line(x + 101, y + 98, x + 101, y + 135)
    else
        local dims = {
            bed = {x + 44, y + 82, 112, 66},
            books = {x + 58, y + 46, 82, 130},
            plants = {x + 70, y + 58, 64, 118},
            window = {x + 50, y + 70, 100, 70},
            cabinet = {x + 66, y + 56, 68, 116},
            desk = {x + 46, y + 86, 112, 54},
            generator = {x + 48, y + 82, 106, 64},
            light = {x + 87, y + 58, 28, 72},
            painting = {x + 54, y + 62, 92, 72},
            door = {x + 72, y + 42, 60, 134},
            noise = {x + 78, y + 72, 50, 70}
        }
        local d = dims[kind] or {x + 66, y + 76, 70, 60}
        preview.x, preview.y, preview.w, preview.h = d[1], d[2], d[3], d[4]
        drawObject(preview)
    end

    love.graphics.setColor(0.62, 0.52, 0.36)
    love.graphics.printf((kind or "object"):upper(), x, y + 178, 198, "center")
end

local function drawRoom(room)
    if room.lockedUntil and state.night < room.lockedUntil then return end
    local c = room.floor
    love.graphics.setColor(0, 0, 0, 0.34)
    love.graphics.rectangle("fill", room.x + 12, room.y + 18, room.w, room.h, 4, 4)

    love.graphics.setColor(0.075, 0.055, 0.05, 1)
    love.graphics.rectangle("fill", room.x - 10, room.y - 24, room.w + 20, 28, 3, 3)
    love.graphics.setColor(0.105, 0.072, 0.06, 1)
    love.graphics.polygon("fill", room.x - 10, room.y - 24, room.x + room.w + 10, room.y - 24, room.x + room.w, room.y, room.x, room.y)
    love.graphics.setColor(0.055, 0.04, 0.038, 1)
    love.graphics.rectangle("fill", room.x - 10, room.y, 14, room.h)
    love.graphics.rectangle("fill", room.x + room.w - 4, room.y, 14, room.h)

    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.rectangle("fill", room.x, room.y, room.w, room.h)
    love.graphics.setColor(math.min(1, c[1] + 0.04), math.min(1, c[2] + 0.035), math.min(1, c[3] + 0.025), 0.6)
    love.graphics.polygon("fill", room.x, room.y, room.x + room.w, room.y, room.x + room.w - 18, room.y + 22, room.x + 18, room.y + 22)
    love.graphics.setColor(0.09, 0.065, 0.055)
    love.graphics.setLineWidth(5)
    love.graphics.rectangle("line", room.x, room.y, room.w, room.h)
    love.graphics.setLineWidth(1)
    love.graphics.setColor(0.08, 0.07, 0.06, 0.25)
    for tx = room.x + 18, room.x + room.w - 16, TILE do
        love.graphics.line(tx, room.y + 14, tx, room.y + room.h - 14)
    end
    for ty = room.y + 18, room.y + room.h - 16, TILE do
        love.graphics.line(room.x + 14, ty, room.x + room.w - 14, ty)
    end
    love.graphics.setColor(0.65, 0.56, 0.48, 0.42)
    love.graphics.print(room.name, room.x + 12, room.y + 10)

    love.graphics.setColor(0.78, 0.62, 0.34, 0.34)
    love.graphics.rectangle("fill", room.x + room.w * 0.5 - 18, room.y - 2, 36, 5)
    love.graphics.rectangle("fill", room.x + room.w * 0.5 - 18, room.y + room.h - 3, 36, 5)
    love.graphics.rectangle("fill", room.x - 2, room.y + room.h * 0.5 - 18, 5, 36)
    love.graphics.rectangle("fill", room.x + room.w - 3, room.y + room.h * 0.5 - 18, 5, 36)
end

local function drawCorridor(hall)
    love.graphics.setColor(0, 0, 0, 0.28)
    love.graphics.rectangle("fill", hall.x + 8, hall.y + 10, hall.w, hall.h, 3, 3)
    love.graphics.setColor(0.19, 0.14, 0.095, 0.98)
    love.graphics.rectangle("fill", hall.x, hall.y, hall.w, hall.h, 3, 3)
    love.graphics.setColor(0.36, 0.18, 0.13, 0.74)
    love.graphics.rectangle("fill", hall.x + 7, hall.y + 7, hall.w - 14, hall.h - 14, 3, 3)
    love.graphics.setColor(0.72, 0.52, 0.26, 0.20)
    love.graphics.rectangle("fill", hall.x + 14, hall.y + 14, hall.w - 28, hall.h - 28, 2, 2)
    love.graphics.setColor(0.08, 0.055, 0.04, 0.95)
    love.graphics.rectangle("line", hall.x, hall.y, hall.w, hall.h, 2, 2)
    love.graphics.setColor(0.95, 0.68, 0.30, 0.38)
    if hall.w >= hall.h then
        love.graphics.rectangle("fill", hall.x + 12, hall.y + hall.h * 0.5 - 2, hall.w - 24, 4)
        for x = hall.x + 36, hall.x + hall.w - 28, 54 do
            love.graphics.polygon("fill", x, hall.y + hall.h * 0.5 - 7, x + 12, hall.y + hall.h * 0.5, x, hall.y + hall.h * 0.5 + 7)
        end
    else
        love.graphics.rectangle("fill", hall.x + hall.w * 0.5 - 2, hall.y + 12, 4, hall.h - 24)
        for y = hall.y + 36, hall.y + hall.h - 28, 54 do
            love.graphics.polygon("fill", hall.x + hall.w * 0.5 - 7, y, hall.x + hall.w * 0.5, y + 12, hall.x + hall.w * 0.5 + 7, y)
        end
    end
end

local function drawObjectiveGuide()
    local task = nextTask()
    local tx, ty, label = taskTargetPosition(task)
    if not tx then
        local room = roomByName("Entrance Hall")
        tx, ty, label = room.x + 28, room.y + room.h * 0.5, "Exit before 6 AM"
    end

    local px, py = state.player.x, state.player.y
    local dx, dy = tx - px, ty - py
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist < 1 then return end
    dx, dy = dx / dist, dy / dist

    local ax, ay = px + dx * 42, py + dy * 42
    local angle = math.atan2 and math.atan2(dy, dx) or math.atan(dy, dx)
    love.graphics.setColor(0.86, 0.68, 0.35, 0.72)
    love.graphics.push()
    love.graphics.translate(ax, ay)
    love.graphics.rotate(angle)
    love.graphics.polygon("fill", 14, 0, -8, -8, -4, 0, -8, 8)
    love.graphics.pop()
    love.graphics.setColor(0.86, 0.72, 0.46, 0.62)
    love.graphics.printf(label or "Objective", px - 80, py + 28, 160, "center")
end

local function drawLighting()
    local px, py = state.player.x, state.player.y
    love.graphics.setColor(0, 0, 0, 0.72 + math.min(0.12, state.awareness / 500))
    love.graphics.rectangle("fill", 0, 0, W, H)

    if state.flashlight and state.battery > 0 then
        local angle = state.player.facing or 0
        love.graphics.setBlendMode("add")
        love.graphics.setColor(0.95, 0.82, 0.50, 0.12)
        love.graphics.circle("fill", px, py, 42)

        for i = 5, 1, -1 do
            local length = 110 + i * 38
            local spread = 0.22 + i * 0.07
            local farA = angle - spread
            local farB = angle + spread
            love.graphics.setColor(0.98, 0.84, 0.50, 0.018 * i)
            love.graphics.polygon(
                "fill",
                px, py,
                px + math.cos(farA) * length, py + math.sin(farA) * length,
                px + math.cos(angle) * (length + 44), py + math.sin(angle) * (length + 44),
                px + math.cos(farB) * length, py + math.sin(farB) * length
            )
        end
        love.graphics.setBlendMode("alpha")
    end
end

local function drawEntity()
    for _, entity in ipairs(state.entities or {}) do
        local pulse = 0.08 + math.sin((entity.phase or 0) * 2) * 0.04
        local a = math.min((entity.alpha or 0.45) + pulse, entity.timer * 0.42)
        local h = entity.tall and 72 or 48
        local w = entity.tall and 17 or 22
        love.graphics.setColor(0, 0, 0, a * 0.28)
        love.graphics.ellipse("fill", entity.x + 4, entity.y + 12, w * 1.1, 8)
        love.graphics.setColor(0.005, 0.004, 0.006, a)
        love.graphics.rectangle("fill", entity.x - w * 0.5, entity.y - h + 12, w, h, 5, 5)
        love.graphics.setColor(0, 0, 0, a * 0.65)
        love.graphics.circle("fill", entity.x, entity.y - h + 10, w * 0.72)
        love.graphics.setColor(0.42, 0.01, 0.025, a * 1.25)
        love.graphics.circle("fill", entity.x - 4, entity.y - h + 7, 1.8)
        love.graphics.circle("fill", entity.x + 4, entity.y - h + 7, 1.8)
    end
end

local function drawInspection()
    if not state.inspect then return end

    love.graphics.setColor(0, 0, 0, 0.72)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(0.035, 0.028, 0.024, 0.97)
    love.graphics.rectangle("fill", 250, 112, 780, 438, 6, 6)
    love.graphics.setColor(0.72, 0.60, 0.42, 0.96)
    love.graphics.rectangle("line", 250, 112, 780, 438, 6, 6)

    love.graphics.setColor(0.90, 0.80, 0.62)
    love.graphics.printf(state.inspect.title or "Inspection", 284, 144, 712, "center")
    love.graphics.setColor(0.56, 0.48, 0.36)
    love.graphics.printf(state.inspect.room or "Unknown Room", 284, 176, 712, "center")

    drawInspectionPreview(state.inspect.kind, 292, 228)
    love.graphics.setColor(0.08, 0.065, 0.052, 0.95)
    love.graphics.rectangle("fill", 520, 228, 438, 210, 4, 4)
    love.graphics.setColor(0.80, 0.73, 0.60)
    love.graphics.printf(state.inspect.body or "There is nothing useful here.", 546, 252, 386, "left")

    love.graphics.setColor(state.inspect.actionDone and 0.12 or 0.34, state.inspect.actionDone and 0.10 or 0.24, state.inspect.actionDone and 0.08 or 0.13, 0.96)
    love.graphics.rectangle("fill", 548, 454, 180, 34, 4, 4)
    love.graphics.setColor(0.84, 0.70, 0.46, 0.95)
    love.graphics.rectangle("line", 548, 454, 180, 34, 4, 4)
    love.graphics.printf(state.inspect.actionDone and "USED" or (state.inspect.action or "Use object"), 548, 464, 180, "center")

    love.graphics.setColor(0.66, 0.56, 0.42)
    love.graphics.printf("[E / ENTER] use   [ESC / SPACE] close", 250, 506, 780, "center")
end

local function drawLogMenu()
    if not state.logMenuOpen then return end

    love.graphics.setColor(0, 0, 0, 0.76)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(0.032, 0.025, 0.020, 0.98)
    love.graphics.rectangle("fill", 350, 82, 580, 556, 6, 6)
    love.graphics.setColor(0.74, 0.58, 0.36, 0.95)
    love.graphics.rectangle("line", 350, 82, 580, 556, 6, 6)
    love.graphics.printf("CARETAKER LEDGER", 350, 112, 580, "center")

    for i = 1, 8 do
        local y = 158 + (i - 1) * 52
        local unlocked = i <= state.night or (Caretaker.data.archive and Caretaker.data.archive[archiveKey(i, 1)])
        local selected = i == state.selectedLog
        love.graphics.setColor(selected and 0.36 or 0.10, selected and 0.25 or 0.075, selected and 0.15 or 0.055, 0.96)
        love.graphics.rectangle("fill", 410, y, 460, 36, 4, 4)
        love.graphics.setColor(selected and 0.95 or 0.48, selected and 0.74 or 0.42, selected and 0.45 or 0.30, 0.95)
        love.graphics.rectangle("line", 410, y, 460, 36, 4, 4)
        love.graphics.printf("Log " .. i .. (unlocked and "" or "  - LOCKED"), 410, y + 10, 460, "center")
    end

    love.graphics.setColor(0.66, 0.55, 0.38)
    love.graphics.printf("Enter/E: read   Esc/R: close", 350, 598, 580, "center")
end

local function drawNight8Scene()
    if state.night < 8 then return end

    local endings = Caretaker.data.endings or {}
    love.graphics.setColor(0.08, 0, 0.01, 0.18 + math.sin(love.timer.getTime() * 2) * 0.05)
    love.graphics.rectangle("fill", 0, 0, W, H)

    local hall = roomByName("Grand Hall")
    if not hall then return end

    love.graphics.setColor(0, 0, 0, 0.48)
    love.graphics.rectangle("fill", hall.x + 20, hall.y + 26, hall.w - 40, hall.h - 42, 8, 8)
    love.graphics.setColor(0.74, 0.54, 0.32, 0.72)
    love.graphics.rectangle("line", hall.x + 20, hall.y + 26, hall.w - 40, hall.h - 42, 8, 8)

    local title = "THE HOUSE REMEMBERS"
    local detail = "Read the ledger. The ending is no longer a sentence; it is the room around you."
    if endings.burn then
        title = "ASH IN THE WALLS"
        detail = "Black smoke crawls upward, but the family shapes remain where the fire cannot reach."
        love.graphics.setColor(0.72, 0.10, 0.02, 0.34)
        for i = 1, 9 do
            local x = hall.x + 35 + i * 23
            love.graphics.polygon("fill", x, hall.y + hall.h - 26, x + 10, hall.y + hall.h - 70 - love.math.random(0, 20), x + 22, hall.y + hall.h - 26)
        end
    elseif endings.free then
        title = "THE FIRST CARETAKER LEAVES"
        detail = "One shadow walks toward the front door. The house creaks like it is losing a tooth."
        love.graphics.setColor(0.78, 0.70, 0.54, 0.40)
        love.graphics.rectangle("fill", hall.x + hall.w - 72, hall.y + 36, 18, 92, 8, 8)
    elseif endings.stay then
        title = "YOUR NAME ON THE SCHEDULE"
        detail = "A fresh uniform waits on the chair. The ledger has already written tomorrow's tasks."
        love.graphics.setColor(0.52, 0.42, 0.28, 0.50)
        love.graphics.rectangle("fill", hall.x + 56, hall.y + 88, 58, 34, 4, 4)
    else
        title = "LEAVE AND FORGET"
        detail = "The front door is open. Behind you, the rooms continue without needing you."
        love.graphics.setColor(0.62, 0.58, 0.42, 0.35)
        love.graphics.rectangle("fill", hall.x + hall.w * 0.5 - 22, hall.y + hall.h - 44, 44, 38, 3, 3)
    end

    for i = 1, 4 do
        local x = hall.x + 62 + i * 34
        love.graphics.setColor(0, 0, 0, 0.58)
        love.graphics.rectangle("fill", x, hall.y + 58, 14, 58, 5, 5)
        love.graphics.circle("fill", x + 7, hall.y + 52, 9)
    end

    love.graphics.setColor(0.92, 0.80, 0.58, 0.95)
    love.graphics.printf(title, hall.x + 30, hall.y + 34, hall.w - 60, "center")
    love.graphics.setColor(0.78, 0.68, 0.52, 0.92)
    love.graphics.printf(detail, hall.x + 34, hall.y + 76, hall.w - 68, "center")
end

local function drawCorruptions()
    for _, stain in ipairs(state.corruptions or {}) do
        stain.pulse = stain.pulse + 0.006
        local a = 0.10 + math.sin(stain.pulse) * 0.035
        love.graphics.setColor(0, 0, 0, a)
        love.graphics.circle("fill", stain.x, stain.y, stain.r)
        love.graphics.setColor(0.08, 0, 0.015, a * 0.65)
        love.graphics.circle("line", stain.x, stain.y, stain.r + 3)
    end
end

local function drawHud()
    love.graphics.setColor(0, 0, 0, 0.62)
    love.graphics.rectangle("fill", 20, 18, 310, 155, 4, 4)
    love.graphics.setColor(0.72, 0.68, 0.58)
    love.graphics.rectangle("line", 20, 18, 310, 155, 4, 4)
    local hour = 12 + math.floor(state.clock / 60)
    if hour > 12 then hour = hour - 12 end
    love.graphics.print("NIGHT " .. state.night .. "  " .. string.format("%02d:%02d AM", hour, math.floor(state.clock % 60)), 34, 32)
    love.graphics.print("Flashlight", 34, 58)
    love.graphics.setColor(0.15, 0.13, 0.10)
    love.graphics.rectangle("fill", 118, 62, 156, 8)
    love.graphics.setColor(0.86, 0.77, 0.38)
    love.graphics.rectangle("fill", 118, 62, 156 * state.battery, 8)
    love.graphics.setColor(0.72, 0.68, 0.58)
    love.graphics.print("Tasks", 34, 86)
    local y = 108
    for _, task in ipairs(state.tasks) do
        love.graphics.setColor(task.done and 0.45 or 0.78, task.done and 0.75 or 0.72, task.done and 0.48 or 0.62)
        love.graphics.print((task.done and "[x] " or "[ ] ") .. task.text, 34, y)
        y = y + 18
    end

    love.graphics.setColor(0, 0, 0, 0.55)
    love.graphics.rectangle("fill", 930, 20, 320, 92, 4, 4)
    love.graphics.setColor(0.70, 0.63, 0.54)
    love.graphics.rectangle("line", 930, 20, 320, 92, 4, 4)
    love.graphics.print("Inventory: " .. (#state.inventory > 0 and table.concat(state.inventory, ", ") or "empty"), 946, 38)
    local archiveCount = 0
    for _ in pairs(Caretaker.data.archive or {}) do archiveCount = archiveCount + 1 end
    love.graphics.print("Archive entries: " .. archiveCount, 946, 62)
    love.graphics.print("[E] interact   [F] light   [R] report   [ESC] leave", 946, 80)

    if nearestEntity(96) then
        love.graphics.setColor(0.72, 0.08, 0.08, 0.86)
        love.graphics.print("Shadow nearby: report Shadow Figure", 946, 98)
    end

    if state.messageTimer > 0 then
        love.graphics.setColor(0, 0, 0, 0.68)
        love.graphics.rectangle("fill", 300, 626, 680, 54, 5, 5)
        love.graphics.setColor(0.86, 0.80, 0.68)
        love.graphics.printf(state.message, 318, 644, 644, "center")
    end

    if state.storyPopupTimer > 0 and state.storyPopup then
        love.graphics.setColor(0.02, 0.015, 0.012, 0.88)
        love.graphics.rectangle("fill", 368, 28, 544, 100, 5, 5)
        love.graphics.setColor(0.76, 0.64, 0.46, 0.9)
        love.graphics.rectangle("line", 368, 28, 544, 100, 5, 5)
        love.graphics.printf("STORY ARCHIVE", 368, 42, 544, "center")
        love.graphics.setColor(0.88, 0.80, 0.66)
        love.graphics.printf(state.storyPopup, 392, 68, 496, "center")
    end
end

local function drawReportMenu()
    if not state.reportOpen then return end
    love.graphics.setColor(0, 0, 0, 0.82)
    love.graphics.rectangle("fill", 370, 120, 540, 430, 6, 6)
    love.graphics.setColor(0.78, 0.70, 0.58)
    love.graphics.rectangle("line", 370, 120, 540, 430, 6, 6)
    love.graphics.printf("REPORT ANOMALY", 370, 146, 540, "center")
    local room = currentRoom()
    love.graphics.printf(room and ("Current room: " .. room.name) or "You are between rooms.", 370, 174, 540, "center")
    for i, name in ipairs(anomalyTypes) do
        local y = 212 + (i - 1) * 32
        love.graphics.setColor(i == state.selectedReport and 0.42 or 0.12, i == state.selectedReport and 0.36 or 0.10, i == state.selectedReport and 0.28 or 0.09, 0.95)
        love.graphics.rectangle("fill", 424, y, 432, 25, 3, 3)
        love.graphics.setColor(0.88, 0.80, 0.68)
        love.graphics.print(name, 444, y + 5)
    end
    love.graphics.printf("Enter: submit   R/Esc: close", 370, 510, 540, "center")
end

local function drawEndingChoice()
    if not state.endingChoiceOpen then return end
    love.graphics.setColor(0, 0, 0, 0.88)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(0.86, 0.78, 0.62)
    love.graphics.printf("THE CARETAKER", 0, 134, W, "center")
    love.graphics.printf("The family is not gone. The manor is replaying them forever.", 290, 182, 700, "center")
    love.graphics.printf("Choose what happens to the house.", 290, 220, 700, "center")

    for i, choice in ipairs(endingChoices) do
        local y = 282 + (i - 1) * 54
        love.graphics.setColor(i == state.selectedEnding and 0.42 or 0.10, i == state.selectedEnding and 0.32 or 0.08, i == state.selectedEnding and 0.20 or 0.07, 0.95)
        love.graphics.rectangle("fill", 420, y, 440, 38, 4, 4)
        love.graphics.setColor(0.86, 0.78, 0.62)
        love.graphics.rectangle("line", 420, y, 440, 38, 4, 4)
        love.graphics.printf(choice.label, 420, y + 11, 440, "center")
    end
end

function Caretaker.draw()
    if not Caretaker.active or not state then return end
    love.graphics.clear(0.018, 0.016, 0.014)
    love.graphics.setColor(0.05, 0.045, 0.04)
    love.graphics.rectangle("fill", 0, 0, W, H)

    for _, room in ipairs(state.rooms) do
        drawRoom(room)
    end
    drawNight8Scene()
    for _, hall in ipairs(state.corridors or {}) do
        drawCorridor(hall)
    end
    drawCorruptions()
    local drawObjects = {}
    for _, object in ipairs(state.objects) do
        drawObjects[#drawObjects + 1] = object
    end
    table.sort(drawObjects, function(a, b)
        return (a.y + a.h) < (b.y + b.h)
    end)

    for _, object in ipairs(drawObjects) do
        local room = roomByName(object.room)
        if not room.lockedUntil or state.night >= room.lockedUntil then
            drawObject(object)
        end
    end

    drawEntity()
    drawObjectiveGuide()

    love.graphics.setColor(0, 0, 0, 0.30)
    love.graphics.ellipse("fill", state.player.x + 5, state.player.y + 10, 16, 7)
    love.graphics.setColor(0.30, 0.25, 0.22)
    love.graphics.rectangle("fill", state.player.x - 8, state.player.y - 13, 16, 24, 5, 5)
    love.graphics.setColor(0.72, 0.64, 0.54)
    love.graphics.circle("fill", state.player.x, state.player.y - 17, 8)
    love.graphics.setColor(0.12, 0.10, 0.09)
    love.graphics.rectangle("line", state.player.x - 8, state.player.y - 13, 16, 24, 5, 5)
    love.graphics.circle("line", state.player.x, state.player.y - 17, 8)

    drawLighting()

    if state.glitch > 0 then
        love.graphics.setColor(0.55, 0.02, 0.04, 0.18)
        for i = 1, 8 do
            love.graphics.rectangle("fill", love.math.random(-30, 40), love.math.random(0, H), W, love.math.random(1, 3))
        end
    end

    drawHud()
    drawReportMenu()
    drawEndingChoice()
    drawInspection()
    drawLogMenu()

    if state.complete and state.ending then
        love.graphics.setColor(0, 0, 0, 0.84)
        love.graphics.rectangle("fill", 0, 0, W, H)
        love.graphics.setColor(0.86, 0.80, 0.68)
        love.graphics.printf(state.ending, 0, 320, W, "center")
        love.graphics.printf("Press ESC to return.", 0, 368, W, "center")
    end
end

function Caretaker.keypressed(key)
    if not Caretaker.active or not state then return false end
    if state.logMenuOpen then
        if key == "up" or key == "w" then
            state.selectedLog = math.max(1, (state.selectedLog or 1) - 1)
        elseif key == "down" or key == "s" then
            state.selectedLog = math.min(8, (state.selectedLog or 1) + 1)
        elseif key == "return" or key == "kpenter" or key == "e" or key == "space" then
            openSelectedLog()
        elseif key == "escape" or key == "r" then
            state.logMenuOpen = false
        end
        return true
    end

    if state.inspect then
        if key == "e" or key == "return" or key == "kpenter" then
            if not state.inspect.actionDone then
                performInspectionAction()
            else
                state.inspect = nil
            end
        elseif key == "escape" or key == "space" then
            state.inspect = nil
        end
        return true
    end

    if state.endingChoiceOpen then
        if key == "up" or key == "w" then
            state.selectedEnding = math.max(1, state.selectedEnding - 1)
        elseif key == "down" or key == "s" then
            state.selectedEnding = math.min(#endingChoices, state.selectedEnding + 1)
        elseif key == "return" or key == "kpenter" or key == "e" or key == "space" then
            local choice = endingChoices[state.selectedEnding]
            Caretaker.data.endings[choice.key] = true
            Caretaker.data.night = 8
            Caretaker.data.unlockedNight = 8
            state.endingChoiceOpen = false
            Caretaker.save()
            resetNight(8)
        elseif key == "escape" then
            state.endingChoiceOpen = false
        end
        return true
    end

    if state.reportOpen then
        if key == "up" or key == "w" then
            state.selectedReport = math.max(1, state.selectedReport - 1)
        elseif key == "down" or key == "s" then
            state.selectedReport = math.min(#anomalyTypes, state.selectedReport + 1)
        elseif key == "return" or key == "kpenter" or key == "e" then
            reportAnomaly()
            state.reportOpen = false
        elseif key == "escape" or key == "r" then
            state.reportOpen = false
        end
        return true
    end

    if key == "escape" then
        Caretaker.stop()
        local ok, Menu = pcall(require, "menu")
        if ok then Menu.open() end
        local audioOk, Audio = pcall(require, "audio")
        if audioOk then Audio.setMusicMood("Menu") end
        return true
    elseif key == "e" or key == "space" then
        interact()
    elseif key == "f" then
        state.flashlight = not state.flashlight
    elseif key == "r" then
        state.reportOpen = true
    elseif key == "n" and state.complete then
        resetNight(Caretaker.data.night or 1)
    end
    return true
end

function Caretaker.mousepressed(x, y, button)
    if not Caretaker.active or button ~= 1 then return false end
    if state.logMenuOpen then
        for i = 1, 8 do
            local by = 158 + (i - 1) * 52
            if x >= 410 and x <= 870 and y >= by and y <= by + 36 then
                state.selectedLog = i
                openSelectedLog()
                return true
            end
        end
        state.logMenuOpen = false
        return true
    elseif state.inspect then
        if x >= 548 and x <= 728 and y >= 454 and y <= 488 and not state.inspect.actionDone then
            performInspectionAction()
        else
            state.inspect = nil
        end
        return true
    elseif state.endingChoiceOpen then
        for i, choice in ipairs(endingChoices) do
            local by = 282 + (i - 1) * 54
            if x >= 420 and x <= 860 and y >= by and y <= by + 38 then
                state.selectedEnding = i
                Caretaker.keypressed("return")
                return true
            end
        end
    elseif state.reportOpen then
        for i = 1, #anomalyTypes do
            local ry = 212 + (i - 1) * 32
            if x >= 424 and x <= 856 and y >= ry and y <= ry + 25 then
                state.selectedReport = i
                reportAnomaly()
                state.reportOpen = false
                return true
            end
        end
    else
        if x >= 930 and x <= 1250 and y >= 20 and y <= 112 then
            openLogMenu()
            return true
        end
        interact()
    end
    return true
end

return Caretaker
