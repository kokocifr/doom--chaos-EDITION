local Objectives = {}

Objectives.current = nil

--------------------------------------------------
-- HELPERS
--------------------------------------------------

local function randPos(margin)

    margin = margin or 100

    return
        love.math.random(margin, 1280 - margin),
        love.math.random(margin, 720 - margin)

end

local function makePointList(count)

    local list = {}

    for i = 1, count do

        local x,y = randPos()

        table.insert(list,{
            x = x,
            y = y,
            progress = 0,
            done = false
        })

    end

    return list

end

--------------------------------------------------
-- START
--------------------------------------------------

function Objectives.start(wave)
    if _G.horrorMode then
        local ok, Horror =
            pcall(require, "horror")

        if ok
        and Horror.makeObjective then
            Objectives.current =
                Horror.makeObjective(wave)
            return
        end
    end

    local pool = {

        "generator",
        "generator3",
        "capture",
        "capture3",
        "survive",
        "clear",
        "nests",

        "portals",
        "escort",
        "escorttank",
        "satellites",
        "terminals",
        "batteries",

        "cargo",
        "artifact",
        "reactor",
        "rocket",
        "beacons",

        "turrets",
        "scientists",
        "escortscientists",
        "commander",
        "elitehunt",
        "giantboss",
        "blackbox",

        "powercells",
        "radar",
        "destroyradar",
        "shieldcore",
        "intel",
        "assault",
        "escape",
        "hold",
        "uplink",
        "purge",
        "meteor"

    }

    --------------------------------------------------
    -- Later waves unlock harder objectives
    --------------------------------------------------

    if wave < 6 then

        pool = {
            "generator",
            "capture",
            "survive",
            "clear",
            "nests"
        }

    elseif wave < 15 then

        pool = {
            "generator",
            "generator3",
            "capture",
            "capture3",
            "survive",
            "clear",
            "nests",
            "escort",
            "escorttank",
            "satellites",
            "terminals",
            "cargo",
            "batteries"
        }

    end

    local choice = pool[love.math.random(#pool)]

    --------------------------------------------------
    -- GENERATOR
    --------------------------------------------------

    if choice == "generator"
    or choice == "generator3" then

        local gens = {}

        local amount =
            choice == "generator3"
            and 3
            or math.min(4,1+math.floor(wave/10))

        for i=1,amount do

            local x,y = randPos()

            table.insert(gens,{
                x=x,
                y=y,
                hp=220+wave*22,
                maxHp=220+wave*22
            })

        end

        Objectives.current = {

            type="generator",

            name=amount==1
                and "Protect Generator"
                or "Protect "..amount.." Generators",

            generators=gens,

            damageTimer=0

        }

    --------------------------------------------------
    -- SURVIVE
    --------------------------------------------------

    elseif choice=="survive" then

        Objectives.current={

            type="survive",

            name="Survive Assault",

            timer=90+wave*3,

            meteor=wave>=18

        }

    --------------------------------------------------
    -- CAPTURE
    --------------------------------------------------

    elseif choice=="capture" then

        local x,y = randPos(180)

        Objectives.current={

            type="capture",

            name="Capture Zone",

            x=x,

            y=y,

            radius=90,

            progress=0

        }

    elseif choice=="capture3" then

        Objectives.current={

            type="capture3",

            name="Capture 3 Zones",

            points=makePointList(3)

        }

    --------------------------------------------------
    -- CLEAR
    --------------------------------------------------

    elseif choice=="clear" then

        Objectives.current={

            type="clear",

            name="Eliminate Every Enemy"

        }

    --------------------------------------------------
    -- NESTS
    --------------------------------------------------

    elseif choice=="nests" then

        local nests={}

        local amount=
            math.min(7,2+math.floor(wave/6))

        for i=1,amount do

            local x,y=randPos()

            table.insert(nests,{

                x=x,

                y=y,

                hp=150+wave*18

            })

        end

        Objectives.current={

            type="nests",

            name="Destroy "..amount.." Nests",

            nests=nests

        }

    --------------------------------------------------
    -- ESCORT
    --------------------------------------------------

    elseif choice=="escort"
    or choice=="escorttank" then

        Objectives.current={

            type="escort",

            name=choice=="escorttank"
                and "Escort Tank"
                or "Escort Drone",

            x=100,

            y=720/2,

            hp=choice=="escorttank"
                and 700+wave*45
                or 350+wave*25,

            maxHp=choice=="escorttank"
                and 700+wave*45
                or 350+wave*25,

            goalX=1280-120,

            speed=choice=="escorttank"
                and 22
                or 35

        }

    --------------------------------------------------
    -- PORTALS
    --------------------------------------------------

    elseif choice=="portals" then

        local portals={}

        local amount=
            math.min(5,2+math.floor(wave/8))

        for i=1,amount do

            local x,y=randPos()

            table.insert(portals,{

                x=x,

                y=y,

                hp=320+wave*35,

                spawnTimer=4

            })

        end

        Objectives.current={

            type="portals",

            name="Destroy Portals",

            portals=portals

        }

    --------------------------------------------------
    -- SATELLITES
    --------------------------------------------------

    elseif choice=="satellites" then

        Objectives.current={

            type="satellites",

            name="Repair Satellites",

            points=makePointList(4)

        }
    --------------------------------------------------
    -- TERMINALS
    --------------------------------------------------

    elseif choice=="terminals" then

        Objectives.current={

            type="terminals",

            name="Hack Computers",

            points=makePointList(5)

        }

    --------------------------------------------------
    -- BATTERIES
    --------------------------------------------------

    elseif choice=="batteries" then

        local batteries={}

        for i=1,5 do

            local x,y=randPos()

            table.insert(batteries,{
                x=x,
                y=y,
                picked=false,
                delivered=false
            })

        end

        Objectives.current={

            type="batteries",

            name="Collect Batteries",

            batteries=batteries,

            delivered=0,

            goalX=1280/2,

            goalY=720/2

        }

    --------------------------------------------------
    -- CARGO
    --------------------------------------------------

    elseif choice=="cargo" then

        Objectives.current={

            type="cargo",

            name="Recover Cargo",

            points=makePointList(6)

        }

    --------------------------------------------------
    -- ARTIFACT
    --------------------------------------------------

    elseif choice=="artifact" then

        local x,y=randPos()

        Objectives.current={

            type="artifact",

            name="Recover Artifact",

            x=x,

            y=y,

            found=false

        }

    --------------------------------------------------
    -- REACTOR
    --------------------------------------------------

    elseif choice=="reactor" then

        Objectives.current={

            type="reactor",

            name="Repair Reactor",

            x=1280/2,

            y=720/2,

            radius=90,

            progress=0

        }

    --------------------------------------------------
    -- ROCKET
    --------------------------------------------------

    elseif choice=="rocket" then

        Objectives.current={

            type="rocket",

            name="Fuel Rocket",

            x=1280/2,

            y=90,

            fuel=0,

            needed=100

        }

    --------------------------------------------------
    -- BEACONS
    --------------------------------------------------

    elseif choice=="beacons" then

        Objectives.current={

            type="beacons",

            name="Activate Beacons",

            points=makePointList(5)

        }

    --------------------------------------------------
    -- TURRETS
    --------------------------------------------------

    elseif choice=="turrets" then

        local turrets={}

        local amount=4

        for i=1,amount do

            local x,y=randPos()

            table.insert(turrets,{

                x=x,

                y=y,

                hp=250+wave*30

            })

        end

        Objectives.current={

            type="turrets",

            name="Destroy Turrets",

            turrets=turrets

        }

    --------------------------------------------------
    -- SCIENTISTS
    --------------------------------------------------

    elseif choice=="scientists"
    or choice=="escortscientists" then

        local scientists={}

        for i=1,3 do

            local x,y=randPos()

            table.insert(scientists,{

                x=x,

                y=y,

                hp=120

            })

        end

        Objectives.current={

            type="scientists",

            name=choice=="escortscientists"
                and "Escort Scientists"
                or "Protect The Scientists",

            scientists=scientists,

            goalX=choice=="escortscientists"
                and 1160
                or nil

        }

    --------------------------------------------------
    -- COMMANDER
    --------------------------------------------------

    elseif choice=="commander" then

        Objectives.current={

            type="commander",

            name="Kill Commander",

            dead=false,

            spawned=false

        }

    elseif choice=="giantboss" then

        Objectives.current={

            type="giantboss",

            name="Kill Giant Boss",

            boss={
                x=640,
                y=180,
                hp=1100+wave*90,
                maxHp=1100+wave*90
            }

        }

    --------------------------------------------------
    -- ELITE HUNT
    --------------------------------------------------

    elseif choice=="elitehunt" then

        Objectives.current={

            type="elitehunt",

            name="Eliminate Elite Squad",

            kills=0,

            needed=math.min(8,3+math.floor(wave/8))

        }

    --------------------------------------------------
    -- BLACK BOX
    --------------------------------------------------

    elseif choice=="blackbox" then

        local x,y=randPos()

        Objectives.current={

            type="blackbox",

            name="Defend Black Box",

            x=x,

            y=y,

            radius=85,

            timer=60,

            hp=450+wave*35

        }

    --------------------------------------------------
    -- POWER CELLS
    --------------------------------------------------

    elseif choice=="powercells" then

        Objectives.current={

            type="powercells",

            name="Charge Power Cells",

            points=makePointList(6)

        }

    --------------------------------------------------
    -- RADAR
    --------------------------------------------------

    elseif choice=="radar" then

        Objectives.current={

            type="radar",

            name="Repair Satellites",

            points=makePointList(5)

        }

    elseif choice=="destroyradar"
        or choice=="shieldcore" then

        local x,y=randPos(180)

        Objectives.current={

            type=choice,

            name=choice=="shieldcore"
                and "Destroy Shield Core"
                or "Destroy Radar",

            x=x,

            y=y,

            hp=500+wave*45,

            maxHp=500+wave*45

        }

    elseif choice=="intel" then

        Objectives.current={

            type="intel",

            name="Collect Intel",

            points=makePointList(6)

        }

    elseif choice=="assault"
        or choice=="hold" then

        Objectives.current={

            type=choice,

            name=choice=="hold"
                and "Hold Position"
                or "Survive Assault",

            x=640,

            y=360,

            radius=110,

            timer=75+wave*2

        }

    elseif choice=="escape" then

        Objectives.current={

            type="escape",

            name="Escape Arena",

            x=1160,

            y=360,

            radius=70,

            progress=0

        }

    --------------------------------------------------
    -- UPLINK
    --------------------------------------------------

    elseif choice=="uplink" then

        local x,y=randPos(180)

        Objectives.current={

            type="uplink",

            name="Activate Uplink",

            x=x,

            y=y,

            radius=95,

            progress=0

        }

    --------------------------------------------------
    -- PURGE
    --------------------------------------------------

    elseif choice=="purge" then

        Objectives.current={

            type="purge",

            name="Purge 300 Enemies",

            kills=0,

            needed=300

        }

    --------------------------------------------------
    -- METEOR
    --------------------------------------------------

    elseif choice=="meteor" then

        Objectives.current={

            type="meteor",

            name="Survive Meteor Storm",

            timer=75,

            meteor=true

        }

    end

    if Objectives.current then
        Objectives.current.elapsed = 0
        Objectives.current.maxDuration =
            Objectives.current.maxDuration or
            math.max(75, math.min(180, 70 + wave * 4))
        Objectives.current.timedOut = false
    end

end
--------------------------------------------------
-- UPDATE
--------------------------------------------------

function Objectives.update(dt, player, enemies)

    local obj = Objectives.current
    if not obj then return end

    obj.elapsed = (obj.elapsed or 0) + dt

    if obj.maxDuration
    and obj.elapsed >= obj.maxDuration then
        obj.timedOut = true
    end

    --------------------------------------------------
    -- SURVIVE / METEOR
    --------------------------------------------------

    if obj.type=="horror_power" then
        local dx = player.x - obj.x
        local dy = player.y - obj.y
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < obj.radius then
            obj.progress = math.min(100, (obj.progress or 0) + dt * 14)
        else
            obj.progress = math.max(0, (obj.progress or 0) - dt * 4)
        end

    elseif obj.type=="horror_escape" then
        obj.timer = math.max(0, obj.timer - dt)

    elseif obj.type=="horror_terminals" then
        for i = #obj.terminals, 1, -1 do
            if obj.terminals[i].hp <= 0 then
                table.remove(obj.terminals, i)
            end
        end

    elseif obj.type=="horror_logs" then
        local ok, Horror = pcall(require, "horror")
        if ok and Horror.countFiles then
            obj.found = math.min(obj.needed or 1, Horror.countFiles())
        end

    elseif obj.type=="survive" or obj.type=="meteor" then

        obj.timer = math.max(0,obj.timer-dt)

    --------------------------------------------------
    -- CAPTURE / UPLINK
    --------------------------------------------------

    elseif obj.type=="capture" or obj.type=="uplink" then

        local dx = player.x-obj.x
        local dy = player.y-obj.y
        local dist = math.sqrt(dx*dx+dy*dy)

        local enemyCount = 0

        for _,enemy in ipairs(enemies) do

            local ex = enemy.x-obj.x
            local ey = enemy.y-obj.y

            if math.sqrt(ex*ex+ey*ey) < obj.radius then
                enemyCount = enemyCount + 1
            end

        end

        if dist < obj.radius then

            obj.progress =
                math.min(
                    100,
                    obj.progress +
                    dt * math.max(4,18-enemyCount*3)
                )

        else

            obj.progress =
                math.max(
                    0,
                    obj.progress-dt*5
                )

        end

    --------------------------------------------------
    -- GENERATORS
    --------------------------------------------------

    elseif obj.type=="generator" then

        obj.damageTimer =
            obj.damageTimer-dt

        if obj.damageTimer<=0 then

            obj.damageTimer=0.35

            for _,gen in ipairs(obj.generators) do

                if gen.hp>0 then

                    for _,enemy in ipairs(enemies) do

                        local dx=enemy.x-gen.x
                        local dy=enemy.y-gen.y

                        if math.sqrt(dx*dx+dy*dy)<55 then

                            gen.hp=
                                math.max(
                                    0,
                                    gen.hp-8
                                )

                        end

                    end

                end

            end

        end

    --------------------------------------------------
    -- ESCORT
    --------------------------------------------------

    elseif obj.type=="escort" then

        obj.x =
            math.min(
                obj.goalX,
                obj.x+dt*(obj.speed or 35)
            )

        for _,enemy in ipairs(enemies) do

            local dx=enemy.x-obj.x
            local dy=enemy.y-obj.y

            if math.sqrt(dx*dx+dy*dy)<45 then

                obj.hp=
                    math.max(
                        0,
                        obj.hp-12*dt
                    )

            end

        end

    --------------------------------------------------
    -- SCIENTISTS
    --------------------------------------------------

    elseif obj.type=="scientists" then

        for _,scientist in ipairs(obj.scientists) do

            if obj.goalX then
                scientist.x =
                    math.min(
                        obj.goalX,
                        scientist.x + dt * 28
                    )
            end

            for _,enemy in ipairs(enemies) do

                local dx=enemy.x-scientist.x
                local dy=enemy.y-scientist.y

                if math.sqrt(dx*dx+dy*dy)<42 then
                    scientist.hp =
                        math.max(
                            0,
                            scientist.hp - 10 * dt
                        )
                end
            end
        end

    --------------------------------------------------
    -- COMMANDER / GIANT BOSS
    --------------------------------------------------

    elseif obj.type=="commander" then

        if not obj.commander then
            obj.commander={
                x=love.math.random(160,1120),
                y=love.math.random(120,600),
                hp=650,
                maxHp=650
            }
        end

    elseif obj.type=="giantboss" then

        local b=obj.boss
        local dx=player.x-b.x
        local dy=player.y-b.y
        local dist=math.sqrt(dx*dx+dy*dy)

        if dist>0 then
            b.x=b.x+dx/dist*dt*55
            b.y=b.y+dy/dist*dt*55
        end

        if dist<70 then
            player:takeDamage(18*dt)
        end

    --------------------------------------------------
    -- ASSAULT / HOLD POSITION
    --------------------------------------------------

    elseif obj.type=="assault"
        or obj.type=="hold" then

        local dx=player.x-obj.x
        local dy=player.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<obj.radius then
            obj.timer=math.max(0,obj.timer-dt)
        end

    --------------------------------------------------
    -- ESCAPE
    --------------------------------------------------

    elseif obj.type=="escape" then

        local dx=player.x-obj.x
        local dy=player.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<obj.radius then
            obj.progress=math.min(100,obj.progress+dt*35)
        end

    --------------------------------------------------
    -- REACTOR
    --------------------------------------------------

    elseif obj.type=="reactor" then

        local dx=player.x-obj.x
        local dy=player.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<obj.radius then

            obj.progress=
                math.min(
                    100,
                    obj.progress+dt*22
                )

        end

    --------------------------------------------------
    -- ROCKET
    --------------------------------------------------

    elseif obj.type=="rocket" then

        local dx=player.x-obj.x
        local dy=player.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<70 then

            obj.fuel=
                math.min(
                    obj.needed,
                    obj.fuel+dt*15
                )

        end

    --------------------------------------------------
    -- POINT OBJECTIVES
    --------------------------------------------------

    elseif obj.points then

        for _,point in ipairs(obj.points) do

            if not point.done then

                local dx=player.x-point.x
                local dy=player.y-point.y

                if math.sqrt(dx*dx+dy*dy)<60 then

                    point.progress=
                        math.min(
                            100,
                            point.progress+dt*35
                        )

                    if point.progress>=100 then
                        point.done=true
                    end

                else

                    point.progress=
                        math.max(
                            0,
                            point.progress-dt*10
                        )

                end

            end

        end

    --------------------------------------------------
    -- ARTIFACT
    --------------------------------------------------

    elseif obj.type=="artifact" then

        local dx=player.x-obj.x
        local dy=player.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<35 then
            obj.found=true
        end

    --------------------------------------------------
    -- BATTERIES
    --------------------------------------------------

    elseif obj.type=="batteries" then

        for _,battery in ipairs(obj.batteries) do

            if not battery.delivered then

                local dx=player.x-battery.x
                local dy=player.y-battery.y

                if not battery.picked then

                    if math.sqrt(dx*dx+dy*dy)<30 then
                        battery.picked=true
                    end

                else

                    battery.x=player.x
                    battery.y=player.y

                    local gx=player.x-obj.goalX
                    local gy=player.y-obj.goalY

                    if math.sqrt(gx*gx+gy*gy)<60 then

                        battery.delivered=true
                        obj.delivered=obj.delivered+1

                    end

                end

            end

        end

    --------------------------------------------------
    -- BLACK BOX
    --------------------------------------------------

    elseif obj.type=="blackbox" then

        local dx=player.x-obj.x
        local dy=player.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<obj.radius then

            obj.timer=
                math.max(
                    0,
                    obj.timer-dt
                )

        end

        for _,enemy in ipairs(enemies) do

            local ex=enemy.x-obj.x
            local ey=enemy.y-obj.y

            if math.sqrt(ex*ex+ey*ey)<55 then

                obj.hp=
                    math.max(
                        0,
                        obj.hp-12*dt
                    )

            end

        end

    end

end
--------------------------------------------------
-- BULLET COLLISION
--------------------------------------------------

function Objectives.checkBullet(bullet)

    local obj = Objectives.current

    if not obj then
        return false
    end

    --------------------------------------------------
    -- NESTS
    --------------------------------------------------

    if obj.type=="horror_terminals" then
        for i = #obj.terminals, 1, -1 do
            local terminal = obj.terminals[i]
            local dx = bullet.x - terminal.x
            local dy = bullet.y - terminal.y

            if math.sqrt(dx * dx + dy * dy) < 34 + bullet.radius then
                terminal.hp = terminal.hp - bullet.damage
                bullet.dead = true

                if terminal.hp <= 0 then
                    table.remove(obj.terminals, i)
                end

                return true
            end
        end

    elseif obj.type=="nests" then

        for i=#obj.nests,1,-1 do

            local nest=obj.nests[i]

            local dx=bullet.x-nest.x
            local dy=bullet.y-nest.y

            if math.sqrt(dx*dx+dy*dy)<36+bullet.radius then

                nest.hp=nest.hp-bullet.damage
                bullet.dead=true

                if nest.hp<=0 then

                    table.remove(obj.nests,i)

                end

                return true

            end

        end

    --------------------------------------------------
    -- PORTALS
    --------------------------------------------------

    elseif obj.type=="portals" then

        for i=#obj.portals,1,-1 do

            local portal=obj.portals[i]

            local dx=bullet.x-portal.x
            local dy=bullet.y-portal.y

            if math.sqrt(dx*dx+dy*dy)<42+bullet.radius then

                portal.hp=portal.hp-bullet.damage
                bullet.dead=true

                if portal.hp<=0 then

                    table.remove(obj.portals,i)

                end

                return true

            end

        end

    --------------------------------------------------
    -- TURRETS
    --------------------------------------------------

    elseif obj.type=="turrets" then

        for i=#obj.turrets,1,-1 do

            local turret=obj.turrets[i]

            local dx=bullet.x-turret.x
            local dy=bullet.y-turret.y

            if math.sqrt(dx*dx+dy*dy)<30+bullet.radius then

                turret.hp=turret.hp-bullet.damage
                bullet.dead=true

                if turret.hp<=0 then

                    table.remove(obj.turrets,i)

                end

                return true

            end

        end

    --------------------------------------------------
    -- COMMANDER
    --------------------------------------------------

    elseif obj.type=="commander" and obj.commander then

        local c=obj.commander

        local dx=bullet.x-c.x
        local dy=bullet.y-c.y

        if math.sqrt(dx*dx+dy*dy)<36+bullet.radius then

            c.hp=c.hp-bullet.damage
            bullet.dead=true

            if c.hp<=0 then
                obj.dead=true
            end

            return true

        end

    --------------------------------------------------
    -- GIANT BOSS
    --------------------------------------------------

    elseif obj.type=="giantboss" and obj.boss then

        local b=obj.boss

        local dx=bullet.x-b.x
        local dy=bullet.y-b.y

        if math.sqrt(dx*dx+dy*dy)<58+bullet.radius then

            b.hp=b.hp-bullet.damage
            bullet.dead=true

            return true

        end

    --------------------------------------------------
    -- RADAR / SHIELD CORE
    --------------------------------------------------

    elseif obj.type=="destroyradar"
        or obj.type=="shieldcore" then

        local dx=bullet.x-obj.x
        local dy=bullet.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<42+bullet.radius then

            obj.hp=obj.hp-bullet.damage
            bullet.dead=true

            return true

        end

    --------------------------------------------------
    -- BLACK BOX
    --------------------------------------------------

    elseif obj.type=="blackbox" then

        local dx=bullet.x-obj.x
        local dy=bullet.y-obj.y

        if math.sqrt(dx*dx+dy*dy)<28 then

            bullet.dead=true
            return true

        end

    end

    return false

end

--------------------------------------------------
-- COMPLETE?
--------------------------------------------------

function Objectives.isComplete(enemies)

    local obj=Objectives.current

    if not obj then
        return true
    end

    if obj.timedOut then
        return true
    end

    if obj.type=="horror_power" then
        return (obj.progress or 0) >= 100

    elseif obj.type=="horror_escape" then
        return obj.timer <= 0

    elseif obj.type=="horror_terminals" then
        return #obj.terminals == 0

    elseif obj.type=="horror_logs" then
        return (obj.found or 0) >= (obj.needed or 1)

    elseif obj.type=="survive" or obj.type=="meteor" then

        return obj.timer<=0

    elseif obj.type=="capture"
        or obj.type=="uplink" then

        return obj.progress>=100

    elseif obj.type=="clear" then

        return #enemies==0

    elseif obj.type=="generator" then

        for _,g in ipairs(obj.generators) do

            if g.hp<=0 then
                return false
            end

        end

        return #enemies==0

    elseif obj.type=="escort" then

        return obj.hp>0
            and obj.x>=obj.goalX

    elseif obj.type=="artifact" then

        return obj.found

    elseif obj.type=="rocket" then

        return obj.fuel>=obj.needed

    elseif obj.type=="reactor" then

        return obj.progress>=100

    elseif obj.type=="batteries" then

        return obj.delivered>=#obj.batteries

    elseif obj.type=="nests" then

        return #obj.nests==0

    elseif obj.type=="portals" then

        return #obj.portals==0

    elseif obj.type=="turrets" then

        return #obj.turrets==0

    elseif obj.type=="commander" then

        return obj.dead

    elseif obj.type=="giantboss" then

        return obj.boss
            and obj.boss.hp<=0

    elseif obj.type=="elitehunt" then

        return obj.kills>=obj.needed

    elseif obj.type=="blackbox" then

        return obj.timer<=0
            and obj.hp>0

    elseif obj.type=="scientists" then

        for _,scientist in ipairs(obj.scientists) do
            if scientist.hp<=0 then
                return false
            end

            if obj.goalX
            and scientist.x<obj.goalX then
                return false
            end
        end

        if obj.goalX then
            return true
        end

        return #enemies==0

    elseif obj.type=="destroyradar"
        or obj.type=="shieldcore" then

        return obj.hp<=0

    elseif obj.type=="assault"
        or obj.type=="hold" then

        return obj.timer<=0

    elseif obj.type=="escape" then

        return obj.progress>=100

    elseif obj.points then

        for _,point in ipairs(obj.points) do

            if not point.done then
                return false
            end

        end

        return true

    end

    return false

end

function Objectives.needsMoreEnemies()

    local obj =
        Objectives.current

    if not obj then
        return false
    end

    return (
        obj.type=="purge"
        and obj.kills<obj.needed
    ) or (
        obj.type=="elitehunt"
        and obj.kills<obj.needed
    )
end

function Objectives.onEnemyKilled(enemy)

    local obj =
        Objectives.current

    if not obj then
        return
    end

    if obj.type=="elitehunt"
    and (enemy.elite or enemy.behavior=="shield") then
        obj.kills =
            math.min(
                obj.needed,
                obj.kills + 1
            )
    elseif obj.type=="purge" then
        obj.kills =
            math.min(
                obj.needed,
                obj.kills + 1
            )
    end
end
--------------------------------------------------
-- DRAW
--------------------------------------------------

function Objectives.draw()

    local obj = Objectives.current

    if not obj then
        return
    end

    if _G.horrorHideHud then
        return
    end

    love.graphics.setColor(1,1,1)
    love.graphics.print("Objective: "..obj.name,20,205)

    --------------------------------------------------
    -- GENERATORS
    --------------------------------------------------

    if obj.type=="horror_power" then
        love.graphics.setColor(0.15, 0.95, 0.72, 0.18)
        love.graphics.circle("fill", obj.x, obj.y, obj.radius)
        love.graphics.setColor(0.15, 0.95, 0.72, 0.82)
        love.graphics.circle("line", obj.x, obj.y, obj.radius)
        love.graphics.print("Power: " .. math.floor(obj.progress or 0) .. "%", 20, 228)

    elseif obj.type=="horror_escape" then
        love.graphics.setColor(0.9, 0.05, 0.08)
        love.graphics.print("Blackout: " .. math.ceil(obj.timer), 20, 228)

    elseif obj.type=="horror_terminals" then
        for _, terminal in ipairs(obj.terminals) do
            love.graphics.setColor(0.25, 0.02, 0.04)
            love.graphics.rectangle("fill", terminal.x - 14, terminal.y - 20, 28, 40)
            love.graphics.setColor(0.9, 0.02, 0.06)
            love.graphics.rectangle("line", terminal.x - 14, terminal.y - 20, 28, 40)
            love.graphics.print(math.floor(terminal.hp), terminal.x - 14, terminal.y - 36)
        end
        love.graphics.print("Terminals: " .. tostring(#obj.terminals), 20, 228)

    elseif obj.type=="horror_logs" then
        love.graphics.setColor(0.55, 1, 0.85)
        love.graphics.print("Crew Logs: " .. tostring(obj.found or 0) .. "/" .. tostring(obj.needed or 1), 20, 228)

    elseif obj.type=="generator" then

        for _,gen in ipairs(obj.generators) do

            love.graphics.setColor(0,0.9,1)
            love.graphics.rectangle("fill",gen.x-16,gen.y-16,32,32)

            love.graphics.setColor(1,1,1)
            love.graphics.print(
                math.floor(gen.hp).."/"..gen.maxHp,
                gen.x-28,
                gen.y-34
            )

        end

    --------------------------------------------------
    -- CAPTURE / UPLINK
    --------------------------------------------------

    elseif obj.type=="capture"
        or obj.type=="uplink" then

        love.graphics.setColor(0,0.8,1,0.25)
        love.graphics.circle(
            "fill",
            obj.x,
            obj.y,
            obj.radius
        )

        love.graphics.setColor(1,1,1)
        love.graphics.print(
            "Progress: "..math.floor(obj.progress).."%",
            20,
            228
        )

    --------------------------------------------------
    -- SURVIVE / METEOR
    --------------------------------------------------

    elseif obj.type=="survive"
        or obj.type=="meteor" then

        love.graphics.print(
            "Time Left: "..math.ceil(obj.timer),
            20,
            228
        )

    --------------------------------------------------
    -- NESTS
    --------------------------------------------------

    elseif obj.type=="nests" then

        for _,nest in ipairs(obj.nests) do

            love.graphics.setColor(0.75,0,0)

            love.graphics.circle(
                "fill",
                nest.x,
                nest.y,
                34
            )

            love.graphics.setColor(1,1,1)

            love.graphics.print(
                math.floor(nest.hp),
                nest.x-10,
                nest.y-8
            )

        end

    --------------------------------------------------
    -- PORTALS
    --------------------------------------------------

    elseif obj.type=="portals" then

        for _,portal in ipairs(obj.portals) do

            love.graphics.setColor(0.6,0,1)

            love.graphics.circle(
                "line",
                portal.x,
                portal.y,
                40
            )

            love.graphics.circle(
                "line",
                portal.x,
                portal.y,
                30
            )

            love.graphics.setColor(1,1,1)

            love.graphics.print(
                math.floor(portal.hp),
                portal.x-12,
                portal.y-8
            )

        end

    --------------------------------------------------
    -- ESCORT
    --------------------------------------------------

    elseif obj.type=="escort" then

        love.graphics.setColor(0.3,1,0.4)

        love.graphics.circle(
            "fill",
            obj.x,
            obj.y,
            18
        )

        love.graphics.setColor(1,1,1)

        love.graphics.print(
            "Drone "..math.floor(obj.hp),
            obj.x-30,
            obj.y-35
        )

    --------------------------------------------------
    -- REACTOR
    --------------------------------------------------

    elseif obj.type=="reactor" then

        love.graphics.setColor(1,0.8,0.2,0.25)

        love.graphics.circle(
            "fill",
            obj.x,
            obj.y,
            obj.radius
        )

        love.graphics.setColor(1,1,1)

        love.graphics.print(
            "Reactor "..math.floor(obj.progress).."%",
            20,
            228
        )

    --------------------------------------------------
    -- ROCKET
    --------------------------------------------------

    elseif obj.type=="rocket" then

        love.graphics.setColor(1,1,0)

        love.graphics.rectangle(
            "fill",
            obj.x-18,
            obj.y-45,
            36,
            90
        )

        love.graphics.setColor(1,1,1)

        love.graphics.print(
            "Fuel "..math.floor(obj.fuel).."/"..obj.needed,
            20,
            228
        )

    --------------------------------------------------
    -- POINT OBJECTIVES
    --------------------------------------------------

    elseif obj.points then

        for _,point in ipairs(obj.points) do

            if point.done then
                love.graphics.setColor(0,1,0)
            else
                love.graphics.setColor(1,1,0)
            end

            love.graphics.circle(
                "fill",
                point.x,
                point.y,
                12
            )

            if not point.done then

                love.graphics.setColor(1,1,1)

                love.graphics.print(
                    math.floor(point.progress).."%",
                    point.x-15,
                    point.y-28
                )

            end

        end

    --------------------------------------------------
    -- BATTERIES
    --------------------------------------------------

    elseif obj.type=="batteries" then

        for _,battery in ipairs(obj.batteries) do

            if not battery.delivered then

                love.graphics.setColor(1,1,0)

                love.graphics.rectangle(
                    "fill",
                    battery.x-8,
                    battery.y-8,
                    16,
                    16
                )

            end

        end

        love.graphics.setColor(0,1,1)

        love.graphics.circle(
            "line",
            obj.goalX,
            obj.goalY,
            35
        )

        love.graphics.setColor(1,1,1)

        love.graphics.print(
            obj.delivered.."/"..#obj.batteries,
            20,
            228
        )

    --------------------------------------------------
    -- BLACK BOX
    --------------------------------------------------

    elseif obj.type=="blackbox" then

        love.graphics.setColor(0.2,0.8,1)

        love.graphics.rectangle(
            "fill",
            obj.x-18,
            obj.y-18,
            36,
            36
        )

        love.graphics.setColor(1,1,1)

        love.graphics.print(
            "HP "..math.floor(obj.hp),
            obj.x-24,
            obj.y-36
        )

        love.graphics.print(
            "Timer "..math.ceil(obj.timer),
            20,
            228
        )

    elseif obj.type=="scientists" then

        for _,scientist in ipairs(obj.scientists) do
            love.graphics.setColor(0.9,0.9,1)
            love.graphics.circle("fill",scientist.x,scientist.y,10)
            love.graphics.setColor(1,1,1)
            love.graphics.print(
                math.floor(scientist.hp),
                scientist.x-10,
                scientist.y-28
            )
        end

    elseif obj.type=="commander" and obj.commander then

        love.graphics.setColor(1,0.8,0)
        love.graphics.circle("fill",obj.commander.x,obj.commander.y,34)
        love.graphics.setColor(1,1,1)
        love.graphics.print(
            math.floor(obj.commander.hp).."/"..obj.commander.maxHp,
            obj.commander.x-34,
            obj.commander.y-50
        )

    elseif obj.type=="giantboss" and obj.boss then

        love.graphics.setColor(0.7,0,1)
        love.graphics.circle("fill",obj.boss.x,obj.boss.y,56)
        love.graphics.setColor(1,1,1)
        love.graphics.print(
            math.floor(obj.boss.hp).."/"..obj.boss.maxHp,
            obj.boss.x-44,
            obj.boss.y-72
        )

    elseif obj.type=="destroyradar"
        or obj.type=="shieldcore" then

        love.graphics.setColor(
            obj.type=="shieldcore" and 0.1 or 1,
            obj.type=="shieldcore" and 0.7 or 0.8,
            obj.type=="shieldcore" and 1 or 0.1
        )

        love.graphics.circle("fill",obj.x,obj.y,40)
        love.graphics.setColor(1,1,1)
        love.graphics.print(
            math.floor(obj.hp).."/"..obj.maxHp,
            obj.x-36,
            obj.y-58
        )

    elseif obj.type=="assault"
        or obj.type=="hold" then

        love.graphics.setColor(1,0.85,0,0.22)
        love.graphics.circle("fill",obj.x,obj.y,obj.radius)
        love.graphics.setColor(1,1,1)
        love.graphics.print(
            "Hold: "..math.ceil(obj.timer),
            20,
            228
        )

    elseif obj.type=="escape" then

        love.graphics.setColor(0,1,0.4,0.25)
        love.graphics.circle("fill",obj.x,obj.y,obj.radius)
        love.graphics.setColor(1,1,1)
        love.graphics.print(
            "Escape: "..math.floor(obj.progress).."%",
            20,
            228
        )

    elseif obj.type=="elitehunt"
        or obj.type=="purge" then

        love.graphics.setColor(1,1,1)
        love.graphics.print(
            obj.kills.."/"..obj.needed,
            20,
            228
        )

    else

        love.graphics.print(
            obj.type,
            20,
            228
        )

    end

    love.graphics.setColor(1,1,1)

end

--------------------------------------------------
-- END
--------------------------------------------------

return Objectives
