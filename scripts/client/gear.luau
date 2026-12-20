local pending = nil
local latest = 0
local resultEvent = "action.result"

local function integer(n, max)
    return type(n) == "number" and n >= 0 and n <= max and n % 1 == 0
end

local function finish(id, ok, reason)
    if pending ~= id then return end
    pending = nil
    ui.send(resultEvent, {requestId = id, ok = ok, reason = reason})
end

local function begin(request, event)
    if type(request) ~= "table" then return false end
    local id = request.requestId
    if not integer(id, 4294967295) or id <= latest or pending then return false end
    pending = id
    latest = id
    resultEvent = event
    return true
end

local revision = 0
local function snapshot()
    if not view.menu then return end
    revision += 1
    ui.send("inventory", {revision = revision, storage = view.storage, loot = view.loot, profile = view.profile,
        equipped = view.equipped, pending = pending, data = {panel = view.storage.panel.id}})
end

local function open()
    if view.player.hp <= 0 then return end
    ui.send("menu", {name = "inventory"})
    ui.storage()
    snapshot()
end

hook.Add("Input", "Gear.open", function(key, down)
    if key == "Tab" and down then open() end
end)
hook.Add("Loot", "Gear.loot", function()
    ui.send("menu", {name = "loot"})
    snapshot()
end)
ui.receive("inventory.open", function()
    if view.menu == "loot" then open() end
end)
ui.receive("menu.close", function()
    ui.send("menu", {name = ""})
end)
hook.Add("Snapshot", "Gear.state", snapshot)
ui.receive("screen.ready", function()
    local catalog = {}
    for kind, item in pairs(view.attachments) do
        table.insert(catalog, {kind = kind, name = item.name or kind, model = item.model or kind,
            rarity = item.rarity or "common", width = item.size[1] or 1, height = item.size[2] or 1,
            slot = item.slot or "", armor = item.armor or 0, rows = item.pack_rows or 0})
    end
    ui.send("catalog", catalog)
    snapshot()
end)

local function findItem(id)
    if view.storage and view.storage.id == 0 then
        for _, item in ipairs(view.storage.entries) do
            if item.id == id then return item end
        end
    end
end

ui.receive("inventory.move", function(m)
    if not begin(m, "inventory.result") then return end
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
end)

ui.receive("loot.take", function(r)
    if not begin(r, "action.result") then return end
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
end)

net.receive("actionResult", function()
    local id = net.readUInt(32)
    local ok = net.readBool()
    local reason = net.readString()
    finish(id, ok, reason)
    snapshot()
end)

ui.receive("action.refresh", function(r)
    if not pending or pending ~= r.requestId then
        snapshot()
        return
    end
    net.start("refreshUI")
    net.writeUInt(pending, 32)
    net.send()
end)
