local white = "f4f8ff"
local red = "ff5269"
local ice = "7eddfc"
local steel = "293b55"
local ink = "0b101e"
local held = nil
local turned = false
local hint = ""

local function open()
    held = nil
    ui.open("gear")
    ui.storage()
end

hook.Add("Input", "Gear.open", function(key, down)
    if key == "Tab" and down and view.player.hp > 0 then open() end
end)

hook.Add("MenuKey", "Gear.keys", function(menu, key)
    if menu == "recover" then
        if key == "Tab" then open() end
    elseif menu == "gear" then
        if key == "Tab" then ui.close()
        elseif key == "R" and held then turned = not turned end
    end
end)

local function grid(slot, x, y, cols, rows, size)
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            draw.button(slot .. ":" .. col .. ":" .. row, x + col*size, y + row*size, size-3, size-3, "", "122035", ice, true)
        end
    end
    for _, item in ipairs(view.storage.entries) do
        if item.slot ~= slot then continue end
        local info = view.attachments[item.kind]
        local w = info.size[item.rotated and 2 or 1] * size - 3
        local h = info.size[item.rotated and 1 or 2] * size - 3
        local left = x + item.x * size
        local top = y + item.y * size
        if view.hovered == "i" .. item.id then
            hint = info.name .. "    /    " .. (info.rarity or "common")
            if (info.armor or 0) > 0 then hint ..= "    /    Armor +" .. info.armor end
        end
        local active = held and held.id == item.id
        draw.button("i" .. item.id, left, top, w, h, "", active and "265277" or steel, white, true)
        draw.model(left+w/2, top+h/2-4, info.model, math.min(w,h)-9, item.rotated)
        draw.rect(left+3, top+h-4, w-6, 2, active and red or info.tint)
        if w > 70 then draw.label(left+6, top+h-8, w-12, info.name, 12, white, "left") end
    end
end

local function heading(x, number, title)
    draw.rect(x, 108, 24, 19, red)
    draw.label(x, 122, 24, number, 12, ink, "center")
    draw.label(x+34, 124, 220, title, 19, white, "left")
end

hook.Add("DrawMenu", "Gear.loadout", function(menu)
    if menu ~= "gear" then return end
    draw.rect(0, 0, view.width, view.height, "030711bc")
    draw.fit(1024, 620)
    draw.panel(10, 10, 1004, 600, "0b101efa", "506582")
    draw.rect(32, 32, 5, 42, red)
    draw.text(52, 60, "INVENTORY", 34, white)
    draw.text(53, 80, view.data.deployed and "FIELD   /   DEPLOYED" or "BASE   /   ARMORY", 12, ice)
    draw.label(544, 64, 320, "$" .. (view.saved.usd or 0) .. ".00   USD", 24, ice, "right")
    draw.button("exit", 886, 35, 104, 38, "Tab   Close", steel, white, true)
    draw.line(32, 92, 992, 92, steel)
    if not view.storage then
        draw.text(32, 140, "SYNCING LOADOUT...", 17, ice)
        return
    end
    hint = ""
    local storage = view.storage
    heading(32, "01", "EQUIPMENT")
    heading(365, "02", "CARRIED")
    heading(704, "03", "PERSONAL STASH")
    local rows = 0
    local current = false
    for i, slot in ipairs(view.profile.layout.slots) do
        local top = 143 + (i-1)*56
        local item = nil
        for _, entry in ipairs(storage.entries) do
            if entry.slot == slot then item = entry break end
        end
        local active = item and held and held.id == item.id
        local label = view.profile.layout.labels[slot] or slot
        draw.button(item and "i" .. item.id or slot, 32, top, 304, 51, "", active and "265277" or "172337", white, true)
        draw.rect(32, top+4, 3, 43, active and red or steel)
        draw.label(94, top+19, 229, string.upper(label), 12, ice, "left")
        if item then
            local info = view.attachments[item.kind]
            if slot == view.profile.layout.pack_slot then rows = info.pack_rows end
            draw.model(63, top+26, info.model, 44)
            draw.label(94, top+40, 229, info.name, 18, white, "left")
        else
            draw.label(94, top+40, 220, "EMPTY", 15, "758dab", "left")
        end
    end
    draw.line(350, 108, 350, 531, steel)
    draw.line(687, 108, 687, 531, steel)
    draw.text(365, 157, "POCKETS", 13, ice)
    grid("pockets", 365, 167, 4, 2, 51)
    draw.text(365, 291, "BACKPACK", 13, ice)
    if rows > 0 then grid("pack", 365, 302, 4, rows, 46)
    else draw.label(365, 334, 295, "Equip a backpack for extra space", 15, "889cb5", "left") end
    if storage.panel then
        grid("stash", 704, 143, storage.panel.width, storage.panel.height, 46)
        draw.text(704, 530, "PROTECTED ON DEATH", 13, ice)
    else
        draw.panel(704, 143, 282, 368, "111a2b", steel)
        draw.rect(825, 288, 40, 29, steel)
        draw.rect(833, 275, 24, 14, steel)
        draw.rect(838, 280, 14, 9, ink)
        draw.label(714, 356, 262, "STASH LOCKED", 22, white, "center")
        draw.label(714, 383, 262, "Available at base", 15, ice, "center")
    end
    draw.line(32, 548, 992, 548, steel)
    if held then
        for _, item in ipairs(storage.entries) do
            if item.id == held.id and item.slot == held.slot and item.kind == held.kind then current = true break end
        end
        if not current then held = nil end
    end
    if storage.locked then
        draw.label(32, 585, 939, "MATCH LOADOUT   /   Equipment locked", 17, red, "left")
        return
    end
    if held then
        local info = view.attachments[held.kind]
        local size = info.size[turned and 2 or 1] .. " x " .. info.size[turned and 1 or 2]
        draw.label(32, 586, 324, info.name .. "    " .. size, 19, ice, "left")
        draw.label(367, 584, 390, "[R] Rotate    /    Select a destination", 15, white, "left")
        if info.slot and held.slot ~= info.slot then draw.button("equip", 777, 561, 100, 36, "Equip", red, ink, true) end
        draw.button("clear", 890, 561, 100, 36, "Clear", steel, white, true)
    else
        draw.label(32, 585, 939, view.hud.notice or hint ~= "" and hint or "Drag equipment or click an item and a destination.    [R] Rotate selected item", 15, ice, "left")
    end
end)

local function selectItem(id)
    if not view.storage or view.storage.locked then return end
    for _, item in ipairs(view.storage.entries) do
        if id == "i" .. item.id then
            held = item
            turned = item.rotated
            return true
        end
    end
    return false
end

local function place(target)
    if not held then return end
    local parts = string.split(target, ":")
    local slot = parts[1]
    if slot == "equip" then slot = view.attachments[held.kind].slot end
    if #parts == 3 or table.find(view.profile.layout.slots, slot) then
        net.start("move")
        net.writeDouble(held.id)
        net.writeString(slot)
        net.writeUInt(tonumber(parts[2]) or 0, 8)
        net.writeUInt(tonumber(parts[3]) or 0, 8)
        net.writeBool(turned)
        net.send()
        held = nil
    end
end

hook.Add("Drop", "Gear.drop", function(menu, source, target)
    if menu ~= "gear" or not selectItem(source) then return end
    for _, other in ipairs(view.storage.entries) do
        if target == "i" .. other.id then target = other.slot break end
    end
    place(target)
end)

hook.Add("Click", "Gear.move", function(menu, id)
    if menu ~= "gear" then return end
    if id == "exit" then ui.close()
    elseif id == "clear" or (held and id == "i" .. held.id) then held = nil
    elseif not selectItem(id) then place(id) end
end)
