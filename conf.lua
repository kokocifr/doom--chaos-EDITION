function love.conf(t)

    --------------------------------------------------
    -- GAME INFO
    --------------------------------------------------

    t.identity = "doom_chaos_edition"

    t.version = "11.5"

    --------------------------------------------------
    -- WINDOW
    --------------------------------------------------

    t.window.title =
        "DOOM: Chaos Edition"

    t.window.width = 1280
    t.window.height = 720

    t.window.resizable = true

    t.window.vsync = 0

    t.window.minwidth = 800
    t.window.minheight = 600

    t.window.highdpi = true

    --------------------------------------------------
    -- CONSOLE
    --------------------------------------------------

    t.console = true

end