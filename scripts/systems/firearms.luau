local function reset(tool)
    tool:remove("Camera")
    tool:remove("Reload")
    tool:remove("Animation")
end
ecs.on("Unequipped", {"Firearm"}, reset)
ecs.on("InputCancelled", {"Firearm"}, reset)

local function reload(tool)
    local mag = tool:get("Magazine")
    if mag.rounds < mag.capacity and not tool:has("Reload") then
        local tick = tool:get("ToolInput").tick
        tool:set("Reload", {finish = tick + mag.reload})
        tool:set("Animation", {clip = "swap", start = tick, finish = tick + mag.reload})
        tool:remove("Camera")
    end
end

ecs.on("ActionPressed", {"Magazine"}, reload)

ecs.system({"Equipped", "ToolInput", "Firearm", "Magazine"}, function(tool)
    local input = tool:get("ToolInput")
    local mag = tool:get("Magazine")
    local triggered = tool:has("Trigger")
    if triggered then tool:remove("Trigger") end
    local loading = tool:get("Reload")
    if loading then
        if input.tick < loading.finish then return end
        mag.rounds = mag.capacity
        tool:set("Magazine", mag)
        tool:remove("Reload")
        tool:remove("Animation")
        if input.secondaryHeld then tool:emit("ResumeAim") end
    end
    local gun = tool:get("Firearm")
    if not triggered or not tool:has("Aim") or input.tick < (gun.ready or 0) then return end
    if mag.rounds == 0 then
        reload(tool)
        return
    end
    gun.ready = input.tick + gun.interval
    mag.rounds -= 1
    tool:set("Firearm", gun)
    tool:set("Magazine", mag)
    tool:emit("Fired", gun)
end)

ecs.on("Fired", {"Hitscan"}, function(tool, gun)
    tool:cast({damage = gun.damage, range = tool:get("Hitscan").range, interval_ticks = gun.interval})
end)

ecs.on("Fired", {"Buckshot"}, function(tool, gun)
    local shot = tool:get("Buckshot")
    local spread = tool:has("Camera") and shot.spread * 0.7 or shot.spread
    -- One central pellet and a ring of six share the same shell and recoil.
    tool:cast({damage = gun.damage, range = shot.range, interval_ticks = gun.interval})
    for i = 1, 6 do
        local angle = i * math.pi / 3
        tool:cast({
            damage = gun.damage, range = shot.range, interval_ticks = gun.interval,
            yaw = math.cos(angle) * spread, pitch = math.sin(angle) * spread,
        })
    end
end)

ecs.on("Fired", {"Ballistics"}, function(tool, gun)
    local flight = tool:get("Ballistics")
    local spread = tool:has("Camera") and gun.spread / 6 or gun.spread
    if tool:owner().id < 0 then spread = 0 end
    tool:cast({
        damage = gun.damage, speed = flight.speed, range = flight.range, interval_ticks = gun.interval,
        yaw = (math.random() * 2 - 1) * spread,
        pitch = (math.random() * 2 - 1) * spread,
    })
end)

ecs.on("Fired", {"Recoil"}, function(tool)
    local recoil = tool:get("Recoil")
    tool:effect({recoil = tool:has("Camera") and recoil.aimed or recoil.kick})
end)
