local stash = inventory.defineGrid("stash", {
    title = "Personal stash",
    hint = "Stored gear stays here when you die",
    width = 5,
    height = 8,
    persistent = true,
})

local entries = {"west", "east", "north", "south"}
local resupply = 0
hook.Add("Update", "Raid.supplies", function(dt)
    resupply -= dt
    if resupply > 0 then return end
    resupply = 180
    loot.spawn("Signal case", "field_case", -46, 43, {"radio", "radio", "p9"}, 179)
    loot.spawn("Signal case", "field_case", 46, 43, {"radio", "radio", "p9"}, 179)
    loot.spawn("Weapons case", "field_case", 0, -26, {"m4", "radio"}, 179)
end)

local holding = {}
local cursor = 0

hook.Add("Death", "Raid.loss", function(p)
    if shared.inGunfight(p.id) then return end
    p:save("entry", 0)
    p:notice("Your equipment is on your body.")
end)

hook.Add("Start", "Raid.signs", function()
    local gate = ecs.find("deployment") or ecs.spawn("deployment")
    gate:set("Position", {x = 0, z = 108})
    gate:set("Sign", {title = "DEPLOY", height = 3.94})
end)

local function closest(p, data)
    local x = p.x < 0 and -70 or 70
    local z = p.z < 0 and -66 or 66
    local dx, dz = x - p.x, z - p.z
    data.distance = math.ceil(math.sqrt(dx * dx + dz * dz))
    data.dx = math.floor(dx)
    data.dz = math.floor(dz)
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
            p.saved.entry = 0
        elseif entry == 0 and p.zones.hub then
            if p.zones.gate then
                if p.inventory_open then
                    data.waiting = true
                else
                    cursor = cursor % #entries + 1
                    entry = cursor
                    p.saved.entry = entry
                end
            end
        elseif entry == 0 then
            p.reset = "return_pad"
        end

        if p.hp > 0 and entry > 0 then
            -- A saved field loadout returns through its insertion point on reconnect.
            if p.zones.hub then
                p.reset = entries[entry]
                p.yaw = p.reset == "north" and math.pi or 0
            end
            data.deployed = true
            closest(p, data)
            local z = p.zones
            if not p.inventory_open and (z.ex_west or z.ex_east or z.ex_southwest or z.ex_southeast) then
                local finish = holding[p.id] or tick + shared.HOLD * HZ
                nextHolding[p.id] = finish
                data.remaining = math.ceil((finish - tick) / HZ)
                data.progress = 1 - (finish - tick) / (shared.HOLD * HZ)
                if tick >= finish then
                    p.reset = "return_pad"
                    p.yaw = 0
                    p.saved.entry = 0
                    p.notice = "Extracted. Loadout secured."
                    data.deployed = false
                    data.progress = nil
                    nextHolding[p.id] = nil
                end
            elseif holding[p.id] then
                p.notice = "Extraction interrupted"
            end
        end

        local hub = p.hp > 0 and not data.deployed and (p.zones.hub or p.reset == "return_pad")
        if hub and queued > 0 then data.queued = queued end
        p.inventory_panel = hub and stash or nil
        p.can_trade = hub
        p.can_travel = hub
        p.can_fire = data.deployed
        p.invulnerable = not data.deployed
        active = active or data.deployed
    end
    for _, p in ipairs(players) do
        if p.view.deployed then
            p.targets = {}
            for _, other in ipairs(players) do
                if other.id ~= p.id and other.view.deployed then
                    p.targets[#p.targets + 1] = other.id
                end
            end
        end
    end
    holding = nextHolding
    return active
end)
