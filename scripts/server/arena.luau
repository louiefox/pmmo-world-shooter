local stash = "stash"

hook.Add("Storage", "Raid.access", function(id, view, action)
    if not action then return true end
    if view > 0 then return action == "take" or action == "take_all" end
    return action == "move"
end)

local entries = {"west", "east", "north", "south"}
local function supply()
    loot.spawn("Signal case", "field_case", -46, 43, {"kevlar_shoulders", "radio", "radio", "p9"}, 179)
    loot.spawn("Signal case", "field_case", 46, 43, {"kevlar_thighs", "radio", "radio", "p9"}, 179)
    loot.spawn("Weapons case", "field_case", 0, -26, {"m4", "radio", "ballistic_helmet"}, 179)
end
hook.Add("Start","Raid.supplies",supply)
world.every("supplies",180,supply)

local holding = {}
local cursor = 0

hook.Add("Death", "Raid.loss", function(p)
    if shared.inGunfight(p.id) then return end
    p:save("entry", 0)
    p:notice("Your equipment is on your body.")
end)

hook.Add("Start", "Raid.signs", function()
    for _, id in ipairs({"ex_west", "ex_east", "ex_southwest", "ex_southeast"}) do
        ecs.find(id):add("Extraction")
    end
    local gate = ecs.find("deployment") or ecs.spawn("deployment")
    gate:set("Position", {x = 0, z = 107.72, yaw = 0})
    gate:set("Sign", {title = "DEPLOY"})
    gate:set("Display", {template = "noticeboard", offset = 3.67, width = 4})
end)

local function closest(p, data)
    local exit = ecs.nearest(p, 450, {"Extraction", "Trigger"})
    if not exit then return end
    local point = exit:get("Position")
    local dx, dz = point.x - p.x, point.z - p.z
    data.distance = math.ceil(math.sqrt(dx * dx + dz * dz))
    data.dx = math.floor(dx)
    data.dz = math.floor(dz)
    return exit:contains(p)
end

hook.Add("Step", "Raid.loop", function(tick, players)
    local nextHolding = {}
    local active, queued = shared.gunfightStep(tick, players)
    for _, p in ipairs(players) do
        if p.view then continue end
        local entry = p.saved.entry or 0
        local data = {deployed = false}
        p.view = data
        p.occlude = true
        if p.hp <= 0 then
            data.lost = true
            if entry ~= 0 then p:save("entry", 0) end
        elseif entry == 0 and p:inside("hub") then
            if p:inside("gate") then
                if p.storage_open then
                    data.waiting = true
                else
                    cursor = cursor % #entries + 1
                    entry = cursor
                    p:save("entry", entry)
                end
            end
        elseif entry == 0 then
            p.reset = "return_pad"
        end

        if p.hp > 0 and entry > 0 then
            -- A saved field loadout returns through its insertion point on reconnect.
            if p:inside("hub") then
                p.reset = entries[entry]
                p.yaw = p.reset == "north" and math.pi or 0
            end
            data.deployed = true
            local extracting = closest(p, data)
            if not p.storage_open and extracting then
                local finish = holding[p.id] or tick + shared.HOLD * HZ
                nextHolding[p.id] = finish
                data.remaining = math.ceil((finish - tick) / HZ)
                data.progress = 1 - (finish - tick) / (shared.HOLD * HZ)
                if tick >= finish then
                    p.reset = "return_pad"
                    p.yaw = 0
                    p:save("entry", 0)
                    p:save("usd", math.min(2147483647, (p.saved.usd or 0) + 100))
                    p.notice = "Extracted. Loadout secured.  +$100"
                    data.deployed = false
                    data.progress = nil
                    nextHolding[p.id] = nil
                end
            elseif holding[p.id] then
                p.notice = "Extraction interrupted"
            end
        end

        local hub = p.hp > 0 and not data.deployed and (p:inside("hub") or p.reset == "return_pad")
        if hub and queued > 0 then data.queued = queued end
        p.storage_panel = hub and stash or nil
        p.can_travel = hub
        p.can_fire = data.deployed
        p.invulnerable = not data.deployed
        active = active or data.deployed
    end
    for _, p in ipairs(players) do
        if p.view.deployed then
            p:selectTargets(players, function(other) return other.view.deployed end)
        end
    end
    holding = nextHolding
    return active
end)

hook.Add("Death", "Return.start", function(player)
    if shared.inGunfight(player.id) then return end
    if not player:timer("return", 1.5) then player:respawn() end
end)

hook.Add("Timer", "Return.finish", function(player, id)
    if id == "return" then player:respawn() end
end)

ecs.on("Died", {"ReturnDelay"}, function(actor)
    local id = actor.id
    local scheduled = world.after(id, actor:get("ReturnDelay").seconds, function()
        local dead = ecs.find(id)
        if dead and dead:has("Dead") then dead:respawn() end
    end)
    if not scheduled then actor:respawn() end
end)
