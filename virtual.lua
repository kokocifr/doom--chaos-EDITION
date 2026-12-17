local Virtual = {}

Virtual.width = 1280
Virtual.height = 720
Virtual.scale = 1
Virtual.offsetX = 0
Virtual.offsetY = 0

function Virtual.update()

    local windowW =
        love.graphics.getWidth()

    local windowH =
        love.graphics.getHeight()

    Virtual.scale =
        math.min(
            windowW / Virtual.width,
            windowH / Virtual.height
        )

    Virtual.offsetX =
        (windowW - Virtual.width * Virtual.scale) / 2

    Virtual.offsetY =
        (windowH - Virtual.height * Virtual.scale) / 2
end

function Virtual.begin()

    Virtual.update()

    love.graphics.clear(0, 0, 0)
    love.graphics.push()
    love.graphics.translate(Virtual.offsetX, Virtual.offsetY)
    love.graphics.scale(Virtual.scale)
end

function Virtual.finish()
    love.graphics.pop()
end

function Virtual.getMousePosition()

    Virtual.update()

    local x,y =
        love.mouse.getPosition()

    x =
        (x - Virtual.offsetX) / Virtual.scale

    y =
        (y - Virtual.offsetY) / Virtual.scale

    x =
        math.max(0, math.min(Virtual.width, x))

    y =
        math.max(0, math.min(Virtual.height, y))

    return x,y
end

return Virtual
