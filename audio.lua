local Audio = {}

Audio.sounds = {}
Audio.music = {}
Audio.currentMusic = nil
Audio.enabled = true
Audio.sfxVolume = 0.55
Audio.musicVolume = 0.45

local function exists(path)
    return love.filesystem.getInfo(path) ~= nil
end

local function logLoadError(kind, path, detail)
    local message = "ERROR LOADING " .. kind .. ": " .. tostring(path)
    if detail then
        message = message .. " (" .. tostring(detail) .. ")"
    end
    print(message)
end

local function generatedTone(freq, duration, volume, kind)
    local rate = 44100
    local samples = math.max(1, math.floor(rate * duration))
    local data = love.sound.newSoundData(samples, rate, 16, 1)

    for i = 0, samples - 1 do
        local t = i / rate
        local fade = 1 - (i / samples)
        local wave = math.sin(t * freq * math.pi * 2)

        if kind == "noise" then
            wave = love.math.random() * 2 - 1
        elseif kind == "zap" then
            wave = math.sin(t * (freq + fade * freq * 3) * math.pi * 2)
        elseif kind == "thump" then
            wave = math.sin(t * freq * math.pi * 2) * fade
        end

        data:setSample(i, wave * fade * volume)
    end

    return love.audio.newSource(data, "static")
end

local function generatedCreak(duration, volume)
    local rate = 44100
    local samples = math.max(1, math.floor(rate * duration))
    local data = love.sound.newSoundData(samples, rate, 16, 1)

    for i = 0, samples - 1 do
        local t = i / rate
        local p = i / samples
        local scrape = (love.math.random() * 2 - 1) * 0.28
        local bend = math.sin(t * (120 - p * 74) * math.pi * 2) * 0.42
        local wobble = math.sin(t * 9) * 0.25
        local fade = math.sin(math.min(1, p) * math.pi)
        data:setSample(i, (scrape + bend + wobble) * fade * volume)
    end

    return love.audio.newSource(data, "static")
end

local function generatedBreath(duration, volume)
    local rate = 44100
    local samples = math.max(1, math.floor(rate * duration))
    local data = love.sound.newSoundData(samples, rate, 16, 1)

    for i = 0, samples - 1 do
        local p = i / samples
        local inhale = math.sin(p * math.pi)
        local air = (love.math.random() * 2 - 1) * 0.55
        local low = math.sin((i / rate) * 52 * math.pi * 2) * 0.18
        data:setSample(i, (air + low) * inhale * volume)
    end

    return love.audio.newSource(data, "static")
end

local function loadSound(name, path, fallback)
    if path and exists(path) then
        local ok, source = pcall(love.audio.newSource, path, "static")
        if ok and source then
            Audio.sounds[name] = source
        else
            logLoadError("SOUND", path, source)
            Audio.sounds[name] = fallback
        end
    else
        if path then
            logLoadError("SOUND", path, "missing file")
        end
        Audio.sounds[name] = fallback
    end
end

local function loadSoundGroup(name, paths, fallback)
    local group = {}

    for _, path in ipairs(paths) do
        if exists(path) then
            local ok, source = pcall(love.audio.newSource, path, "static")
            if ok and source then
                table.insert(group, source)
            else
                logLoadError("SOUND", path, source)
            end
        else
            logLoadError("SOUND", path, "missing file")
        end
    end

    if #group > 0 then
        Audio.sounds[name] = group
    else
        logLoadError("SOUND GROUP", name, "using fallback")
        Audio.sounds[name] = fallback
    end
end

local function loadMusic(name, path)
    if exists(path) then
        local ok, source = pcall(love.audio.newSource, path, "stream")
        if ok and source then
            source:setLooping(true)
            source:setVolume(Audio.musicVolume)
            Audio.music[name] = source
        else
            logLoadError("MUSIC", path, source)
        end
    else
        logLoadError("MUSIC", path, "missing file")
    end
end

function Audio.load()
    loadSoundGroup("ui", {
        "audio/kenney/ui/Audio/click1.ogg",
        "audio/kenney/ui/Audio/click2.ogg",
        "audio/kenney/ui/Audio/rollover1.ogg"
    }, generatedTone(740, 0.045, 0.28))

    loadSoundGroup("shop", {
        "audio/kenney/ui/Audio/switch10.ogg",
        "audio/kenney/ui/Audio/switch15.ogg",
        "audio/kenney/rpg/Audio/metalClick.ogg"
    }, generatedTone(420, 0.09, 0.32))

    loadSoundGroup("shoot", {
        "audio/kenney/digital/Audio/laser1.ogg",
        "audio/kenney/digital/Audio/laser2.ogg",
        "audio/kenney/digital/Audio/laser4.ogg",
        "audio/kenney/digital/Audio/zap1.ogg"
    }, generatedTone(520, 0.055, 0.22, "zap"))

    loadSoundGroup("rocket", {
        "audio/kenney/digital/Audio/laser7.ogg",
        "audio/kenney/impact/Audio/impactMetal_heavy_000.ogg",
        "audio/kenney/impact/Audio/impactPlate_heavy_001.ogg"
    }, generatedTone(95, 0.24, 0.42, "thump"))

    loadSoundGroup("hit", {
        "audio/kenney/impact/Audio/impactMetal_light_000.ogg",
        "audio/kenney/impact/Audio/impactMetal_light_001.ogg",
        "audio/kenney/impact/Audio/impactPlate_light_002.ogg",
        "audio/kenney/impact/Audio/impactPunch_medium_000.ogg"
    }, generatedTone(220, 0.055, 0.32, "noise"))

    loadSoundGroup("enemyDeath", {
        "audio/kenney/impact/Audio/impactMetal_heavy_002.ogg",
        "audio/kenney/impact/Audio/impactPunch_heavy_003.ogg",
        "audio/kenney/impact/Audio/impactSoft_heavy_000.ogg"
    }, generatedTone(130, 0.18, 0.38, "noise"))

    loadSoundGroup("dash", {
        "audio/kenney/digital/Audio/phaseJump1.ogg",
        "audio/kenney/digital/Audio/phaseJump3.ogg",
        "audio/kenney/digital/Audio/phaserUp2.ogg"
    }, generatedTone(880, 0.07, 0.24, "zap"))

    loadSoundGroup("boss", {
        "audio/kenney/digital/Audio/lowDown.ogg",
        "audio/kenney/digital/Audio/lowThreeTone.ogg",
        "audio/kenney/impact/Audio/impactMetal_heavy_004.ogg"
    }, generatedTone(70, 0.55, 0.5, "thump"))

    loadSoundGroup("glitch", {
        "audio/horror_sfx/radio_static.wav",
        "audio/free_audio/long_distorted_fx.wav",
        "audio/free_audio/weird_pedal_noise_002.wav",
        "audio/free_audio/crash_fx_01.wav",
        "audio/kenney/digital/Audio/spaceTrash1.ogg",
        "audio/kenney/digital/Audio/spaceTrash3.ogg",
        "audio/kenney/digital/Audio/zapTwoTone.ogg",
        "audio/kenney/digital/Audio/phaserDown2.ogg"
    }, generatedTone(1040, 0.16, 0.32, "zap"))

    loadSoundGroup("wave", {
        "audio/kenney/digital/Audio/powerUp1.ogg",
        "audio/kenney/digital/Audio/powerUp5.ogg",
        "audio/kenney/digital/Audio/threeTone1.ogg"
    }, generatedTone(330, 0.22, 0.4))

    loadSoundGroup("pickup", {
        "audio/kenney/rpg/Audio/handleCoins.ogg",
        "audio/kenney/rpg/Audio/handleCoins2.ogg",
        "audio/kenney/digital/Audio/pepSound2.ogg"
    }, generatedTone(980, 0.075, 0.24))

    loadSoundGroup("playerHit", {
        "audio/kenney/impact/Audio/impactPunch_heavy_000.ogg",
        "audio/kenney/impact/Audio/impactSoft_medium_001.ogg",
        "audio/kenney/impact/Audio/impactMetal_medium_003.ogg"
    }, generatedTone(160, 0.18, 0.42, "noise"))

    loadSoundGroup("footstep", {
        "audio/horror_sfx/footsteps_walk.wav",
        "audio/kenney/impact/Audio/footstep_concrete_000.ogg",
        "audio/kenney/impact/Audio/footstep_concrete_001.ogg",
        "audio/kenney/impact/Audio/footstep_concrete_002.ogg",
        "audio/kenney/rpg/Audio/footstep03.ogg"
    }, generatedTone(120, 0.035, 0.12, "noise"))

    loadSoundGroup("footstepRun", {
        "audio/horror_sfx/footsteps_run.wav"
    }, generatedTone(150, 0.03, 0.15, "noise"))

    loadSoundGroup("doorCreak", {
        "audio/horror_sfx/door_squeak.wav",
        "audio/horror_sfx/mechanical_creak.wav"
    }, generatedCreak(0.72, 0.22))

    loadSoundGroup("doorKnock", {
        "audio/horror_sfx/door_knock.wav",
        "audio/horror_sfx/door_handle.wav"
    }, generatedTone(80, 0.16, 0.28, "thump"))

    loadSoundGroup("breath", {
        "audio/horror_sfx/breathing_slow.wav",
        "audio/horror_sfx/breathing_fast.wav",
        "audio/horror_sfx/monster_breath.wav"
    }, generatedBreath(0.95, 0.16))

    loadSoundGroup("houseAmbient", {
        "audio/horror_sfx/old_house.wav",
        "audio/horror_sfx/drone_doom.wav",
        "audio/horror_sfx/creepy_ambience.wav",
        "audio/horror_sfx/ghost_moan.wav",
        "audio/free_audio/weird_pedal_noise_002.wav"
    }, generatedCreak(1.2, 0.14))

    loadSoundGroup("clockTick", {
        "audio/horror_sfx/clock.wav"
    }, generatedTone(260, 0.05, 0.12))

    loadSoundGroup("lightBuzz", {
        "audio/horror_sfx/light_buzz.wav"
    }, generatedTone(60, 0.4, 0.08, "noise"))

    loadSoundGroup("gaspHorror", {
        "audio/horror_sfx/gasp.wav"
    }, generatedBreath(0.32, 0.24))

    loadSoundGroup("ghost_moan", {
        "audio/horror_sfx/ghost_moan.wav",
        "audio/horror_sfx/monster_breath.wav",
        "audio/free_audio/long_distorted_fx.wav",
        "audio/free_audio/crash_fx_02.wav"
    }, generatedBreath(0.8, 0.22))

    loadSoundGroup("horrorCrash", {
        "audio/free_audio/crash_fx_01.wav",
        "audio/free_audio/crash_fx_02.wav",
        "audio/free_audio/long_crash_fx_01.wav"
    }, generatedTone(70, 0.45, 0.35, "thump"))

    loadMusic("battle", "audio/battleThemeA.mp3")
    loadMusic("menu", "audio/music.wav")
    loadMusic("memory", "audio/caretaker_memory.mp3")
    loadMusic("freeDarkAmbient", "audio/free_audio/dark_pulsating_ambient.wav")
end

function Audio.play(name, volume, pitch)
    if not Audio.enabled then
        return
    end

    local sound = Audio.sounds[name]

    if not sound then
        logLoadError("SOUND", name, "not loaded")
        return
    end

    if type(sound) == "table" then
        sound =
            sound[
                love.math.random(1, #sound)
            ]
    end

    local source = sound:clone()
    source:setVolume((volume or 1) * Audio.sfxVolume)
    source:setPitch(pitch or (0.92 + love.math.random() * 0.16))
    source:play()
end

function Audio.musicPlay(name)
    local nextMusic = Audio.music[name]

    if not nextMusic
    or Audio.currentMusic == nextMusic then
        return
    end

    if Audio.currentMusic then
        Audio.currentMusic:stop()
    end

    Audio.currentMusic = nextMusic
    Audio.currentMusic:setVolume(Audio.musicVolume)
    Audio.currentMusic:setPitch(1)
    Audio.currentMusic:play()
end

function Audio.musicStop()
    if Audio.currentMusic then
        Audio.currentMusic:stop()
        Audio.currentMusic = nil
    end
end

function Audio.setMusicMood(mood)
    if mood == "Menu" then
        Audio.musicPlay("menu")
    elseif mood == "Memory" then
        Audio.musicPlay("memory")
    else
        Audio.musicPlay("battle")
    end
end

return Audio
