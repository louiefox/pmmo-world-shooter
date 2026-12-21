local pending = nil
local latest = 0
local handlers, menus = {}, nil
local function feedback(message)
    menus.pack.feedback.text = message
    menus.loot.feedback.text = message
    if menus.workshop then menus.workshop.feedback.text = message end
end
local function request(action, data)
    if pending then return end
    data.requestId = latest + 1
    handlers[action](data)
end

local function integer(n, max)
    return type(n) == "number" and n >= 0 and n <= max and n % 1 == 0
end

local function finish(id, ok, reason)
    if pending ~= id then return end
    pending = nil
    world.cancel("Gear.timeout")
    feedback(reason ~= "" and reason or ok and "Confirmed" or "Rejected")
    if ok then menus.reset() end
end

local function begin(request)
    if type(request) ~= "table" then return false end
    local id = request.requestId
    if not integer(id, 4294967295) or id <= latest or pending then return false end
    pending = id
    latest = id
    feedback("Waiting for confirmation...")
    world.every("Gear.timeout", 5, function()
        if pending == id then
            feedback("Refreshing result...")
            handlers.refresh({requestId=id})
        end
    end)
    return true
end

local function snapshot()
    menus.update()
end

local function open()
    if view.player.hp <= 0 then return end
    ui.openMenu(menus.pack.root)
    if view.menu == "inventory" then ui.storage() end
end
menus = ui.inventory({
    title="Loadout", background="#0b101ef5", accent="#7eddfc", edge="#405372", tile="#192437", paper="#f4f8ff", stash=true,
    request=request, feedback=feedback, open=open,
})
hook.Add("Input", "Gear.open", function(key, down)
    if key == "Tab" and down then open() end
    if key == "F" and down and view.menu == "loot" then request("loot",{id="all"}) end
    if key == "R" and down and view.menu == "inventory" then menus.rotate() end
end)
hook.Add("Loot", "Gear.loot", function() ui.openMenu(menus.loot.root) end)
hook.Add("MenuChanged", "Gear.reset", function()
    menus.reset()
    if not pending then feedback("") end
end)
hook.Add("Present", "Gear.state", snapshot)

local function findItem(id)
    if view.storage and view.storage.id == 0 then
        for _, item in ipairs(view.storage.entries) do
            if item.id == id then return item end
        end
    end
end

function handlers.move(m)
    if not begin(m) then return end
    local item = findItem(m.itemId)
    local slot = m.slot
    local grid = slot == "pack" or slot == "pockets" or (slot == "stash" and view.storage and view.storage.panel)
    if view.menu ~= "inventory" or not item or view.storage.locked or type(m.itemId) ~= "number"
        or type(slot) ~= "string" or not integer(m.x, 255) or not integer(m.y, 255)
        or type(m.rotated) ~= "boolean" or (not grid and (slot ~= view.attachments[item.kind].slot
        or not table.find(view.profile.layout.slots, slot) or m.x ~= 0 or m.y ~= 0)) then
        finish(m.requestId, false, "Invalid move")
        return
    end
    net.start("move")
    net.writeUInt(m.requestId, 32)
    net.writeDouble(item.id)
    net.writeString(slot)
    net.writeUInt(m.x, 8)
    net.writeUInt(m.y, 8)
    net.writeBool(m.rotated)
    net.send()
end

function handlers.loot(r)
    if not begin(r) then return end
    if view.menu ~= "loot" or not view.loot or not view.storage or view.storage.id <= 0 or type(r.id) ~= "string" then
        finish(r.requestId, false, "Container unavailable")
        return
    end
    local found = r.id == "all"
    for _, item in ipairs(view.loot.entries) do
        if item.id == r.id then found = true end
    end
    if not found then
        finish(r.requestId, false, "Container unavailable")
        return
    end
    net.start("loot")
    net.writeUInt(r.requestId, 32)
    net.writeDouble(view.storage.id)
    net.writeString(r.id)
    net.send()
end

net.receive("actionResult", function()
    local id = net.readUInt(32)
    local ok = net.readBool()
    local reason = net.readString()
    finish(id, ok, reason)
    snapshot()
end)

function handlers.refresh(r)
    if not pending or pending ~= r.requestId then
        snapshot()
        return
    end
    net.start("refreshUI")
    net.writeUInt(pending, 32)
    net.send()
end
