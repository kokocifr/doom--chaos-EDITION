local GameOver = {}

GameOver.active = false

GameOver.data = {
    wave = 0,
    kills = 0,
    money = 0,
    playTime = 0,
    score = 0,
    rank = "F",
    bosses = 0,
    damageDealt = 0,
    damageTaken = 0,
    coinsEarned = 0
}

GameOver.timer = 0

--------------------------------------------------
-- TIME FORMAT
--------------------------------------------------

local function formatTime(seconds)

    local mins = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)

    return string.format("%02d:%02d", mins, secs)

end

--------------------------------------------------
-- CALCULATE SCORE
--------------------------------------------------

local function calculate()

    local d = GameOver.data

    d.score =
        d.wave * 200 +
        d.kills * 10 +
        d.money +
        math.floor(d.playTime)

    if d.score >= 60000 then
        d.rank = "S"
    elseif d.score >= 40000 then
        d.rank = "A"
    elseif d.score >= 25000 then
        d.rank = "B"
    elseif d.score >= 12000 then
        d.rank = "C"
    elseif d.score >= 5000 then
        d.rank = "D"
    else
        d.rank = "F"
    end

end

--------------------------------------------------
-- OPEN
--------------------------------------------------

function GameOver.open(data)

    GameOver.active = true
    GameOver.timer = 0

    local ok, Audio =
        pcall(require, "audio")

    if ok then
        Audio.play("boss", 0.75, 0.65)
    end

    GameOver.data.wave = data.wave or 0
    GameOver.data.kills = data.kills or 0
    GameOver.data.money = data.money or 0
    GameOver.data.playTime = data.playTime or 0
    GameOver.data.bosses = data.bosses or 0
    GameOver.data.damageDealt = data.damageDealt or 0
    GameOver.data.damageTaken = data.damageTaken or 0
    GameOver.data.coinsEarned = data.coinsEarned or data.money or 0

    calculate()

end

function GameOver.update(dt)
    if GameOver.active then
        GameOver.timer = GameOver.timer + dt
    end
end

--------------------------------------------------
-- CLOSE
--------------------------------------------------

function GameOver.close()

    GameOver.active = false

end

function GameOver.mousepressed(x, y, button)
    if not GameOver.active
    or button ~= 1
    or GameOver.timer < 1.1 then
        return nil
    end

    local ok, Virtual =
        pcall(require, "virtual")

    local mx, my

    if ok then
        mx, my = Virtual.getMousePosition()
    else
        mx, my = love.mouse.getPosition()
    end

    if mx >= 438
    and mx <= 610
    and my >= 598
    and my <= 648 then
        GameOver.close()
        return "restart"
    elseif mx >= 670
    and mx <= 842
    and my >= 598
    and my <= 648 then
        GameOver.close()
        return "menu"
    end

    return nil
end

--------------------------------------------------
-- STATUS
--------------------------------------------------

function GameOver.isActive()

    return GameOver.active

end

--------------------------------------------------
-- INPUT
--------------------------------------------------

function GameOver.keypressed(key)

    if not GameOver.active then
        return nil
    end

    if key == "r" then

        GameOver.close()
        return "restart"

    elseif key == "escape" then

        GameOver.close()
        return "menu"

    end

    return nil

end

--------------------------------------------------
-- DRAW
--------------------------------------------------

function GameOver.draw()

    if not GameOver.active then
        return
    end

    local t = GameOver.timer
    love.graphics.setColor(0, 0, 0, math.min(0.95, 0.45 + t * 0.35))
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    local shake = t < 2.2 and 4 or 1
    local sx = love.math.random(-shake, shake)
    local sy = love.math.random(-shake, shake)
    local spacing = math.min(42, t * 18)
    local title = "Y O U   D I E D !"

    love.graphics.setColor(1, 0, 0.08, 0.25)
    love.graphics.printf(title, sx - spacing, 135 + sy, 1280 + spacing * 2, "center")
    love.graphics.setColor(1, 0.1, 0.14, 1)
    love.graphics.printf(title, sx, 130 + sy, 1280, "center")

    if t < 2 then
        love.graphics.setColor(0.05, 1, 0.3, 0.12)
        for i = 1, 8 do
            love.graphics.rectangle("fill", 0, love.math.random(70, 260), 1280, 2)
        end
    end

    if t < 1.1 then
        return
    end

    local bx, by, bw, bh = 330, 245, 620, 320
    love.graphics.setColor(0.03, 0, 0.015, 0.76)
    love.graphics.rectangle("fill", bx, by, bw, bh, 8, 8)
    love.graphics.setColor(1, 0.05, 0.14, 0.85)
    love.graphics.rectangle("line", bx, by, bw, bh, 8, 8)

    local stats = {
        {"Wave Reached", GameOver.data.wave},
        {"Time Survived", formatTime(GameOver.data.playTime)},
        {"Kills", GameOver.data.kills},
        {"Bosses Killed", GameOver.data.bosses},
        {"Damage Dealt", math.floor(GameOver.data.damageDealt)},
        {"Damage Taken", math.floor(GameOver.data.damageTaken)},
        {"Coins Earned", "$" .. math.floor(GameOver.data.coinsEarned)}
    }

    local y = by + 28
    for _, row in ipairs(stats) do
        love.graphics.setColor(1, 1, 1, 0.86)
        love.graphics.print(row[1], bx + 44, y)
        love.graphics.setColor(1, 0.22, 0.28, 0.95)
        love.graphics.printf(tostring(row[2]), bx, y, bw - 44, "right")
        y = y + 34
    end

    love.graphics.setColor(0.15, 1, 0.36, 0.14)
    love.graphics.rectangle("fill", 438, 598, 172, 50, 6, 6)
    love.graphics.setColor(0.15, 1, 0.36, 0.86)
    love.graphics.rectangle("line", 438, 598, 172, 50, 6, 6)
    love.graphics.printf("RETRY", 438, 614, 172, "center")

    love.graphics.setColor(1, 0.05, 0.14, 0.14)
    love.graphics.rectangle("fill", 670, 598, 172, 50, 6, 6)
    love.graphics.setColor(1, 0.05, 0.14, 0.86)
    love.graphics.rectangle("line", 670, 598, 172, 50, 6, 6)
    love.graphics.printf("MAIN MENU", 670, 614, 172, "center")

end

return GameOver
