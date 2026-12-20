local white = "f4f8ff"
local ink = "0b101ee8"
local cyan = "7eddfc"
local red = "ff5269"
local edge = "465773"
local tile = "192437"

hook.Add("Draw", "Raid.field", function()
    if view.hudHidden then return end
    local h = view.hud
    local x = view.width / 2
    local y = view.height / 2
    local base = view.height - 86
    local tint = h.hp <= h.maxHp * 0.3 and red or cyan
    draw.panel(18, base, 172, 68, ink, edge)
    draw.icon(45, base + 28, "medic", 22, tint)
    draw.text(66, base + 41, h.hp, 38, white)
    draw.label(126, base + 36, 48, "/ " .. h.maxHp, 16, tint, "right")
    draw.progress(34, base + 51, 140, 6, h.hp / math.max(h.maxHp, 1), "324058", tint)
    for i = 1, 9 do
        draw.rect(33 + i * 14, base + 51, 2, 6, ink)
    end
    if h.aiming and h.hp > 0 then
        draw.line(x - 12, y, x - 6, y, white)
        draw.line(x + 6, y, x + 12, y, white)
        draw.line(x, y - 12, x, y - 6, white)
        draw.line(x, y + 6, x, y + 12, white)
        draw.circle(x, y, 1.5, cyan)
    end
    if h.interaction ~= "" then
        draw.panel(x - 140, y + 48, 280, 40, ink, edge)
        draw.rect(x - 132, y + 54, 30, 28, red)
        draw.text(x - 122, y + 75, "F", 20, ink)
        draw.label(x - 90, y + 75, 216, h.interaction, 19, white, "left")
    end
    local message = h.notice or h.reward or h.updated
    if message then
        local offset = view.width < 700 and 210 or 48
        draw.panel(x - 155, base - offset, 310, 34, ink, edge)
        draw.label(x - 145, base - offset + 22, 290, message, 14, white, "center")
    end
    for _, tag in ipairs(view.labels) do
        if view.draw_remaining < 70 then break end
        if tag.text ~= "" then
            local color = tag.kind == "loot" and shared.AMBER or cyan
            if tag.kind == "player" then color = tag.color end
            local measured = draw.measure(tag.text, 13)
            local width = math.min(220, measured.width + 18)
            draw.rect(tag.x - width / 2, tag.y - 18, width, 22, ink)
            draw.label(tag.x - width / 2, tag.y - 2, width, tag.text, 13, color, "center")
        end
    end
end)

hook.Add("Dialogue", "Raid.brief", function()
    ui.open("briefing")
end)

hook.Add("DrawMenu", "Raid.briefing", function(menu)
    if menu ~= "briefing" then return end
    local npc = view.dialogue
    local w = math.min(520, view.width - 28)
    local x = (view.width - w) / 2
    local y = math.max(8, view.height - 292)
    draw.rect(0, 0, view.width, view.height, "07091470")
    draw.panel(x, y, w, 258, ink, edge)
    draw.rect(x, y + 19, 4, 46, red)
    draw.icon(x + w - 43, y + 42, "squad", 48, cyan)
    draw.text(x + 22, y + 27, "FIELD INTEL", 13, cyan)
    draw.label(x + 22, y + 58, w - 98, string.upper(npc.title), 27, white, "left")
    draw.paragraph(x + 22, y + 90, w - 44, npc.greeting, 15, white, 6)
    draw.button("done", x + w - 148, y + 204, 126, 36, "Understood", red, ink, true)
end)

hook.Add("DrawCursor", "Raid.pointer", function()
    local x = view.mouseX
    local y = view.mouseY
    draw.circle(x, y, 3, red)
    draw.line(x - 10, y, x - 5, y, white)
    draw.line(x + 10, y, x + 5, y, white)
    draw.line(x, y + 5, x, y + 10, white)
    draw.line(x, y - 5, x, y - 10, white)
end)

hook.Add("Click", "Raid.dismiss", function(menu, id)
    if menu == "briefing" and id == "done" then ui.close() end
end)

hook.Add("DrawTransition", "Raid.transfer", function(trip)
    draw.rect(0, 0, view.width, view.height, "0b101e")
    local y = view.height - 125
    draw.icon(60, y - 35, "squad", 68, white)
    draw.icon(view.width - 54, y + 68, "hazard", 23, red)
    draw.text(32, y + 22, "TRANSFERRING", 14, cyan)
    draw.label(30, y + 74, view.width - 116, string.upper(trip.destination), 40, white, "left")
    local span = view.width - 64
    draw.rect(32, y + 94, span, 4, edge)
    draw.rect(32 + (1 - math.cos(trip.elapsed * 3)) * span * 0.4, y + 94, span * 0.2, 4, red)
end)

local start = 1
hook.Add("Loot", "Raid.recover", function()
    start = 1
    ui.open("recover")
end)

hook.Add("DrawMenu", "Raid.recover", function(menu)
    if menu ~= "recover" then return end
    local loot = view.loot
    local rows = math.clamp(math.floor((view.height - 160) / 38), 1, 10)
    local w = math.min(418, view.width - 24)
    local count = #loot.items
    local height = math.clamp(count, 1, rows) * 38 + 136
    local x = view.width - w - 12
    local y = (view.height - rows * 38 - 136) / 2
    draw.panel(x, y, w, height, "0b101ef5", edge)
    draw.rect(x, y + 12, 4, 28, red)
    draw.label(x + 18, y + 34, w - 108, string.upper(loot.title), 24, white, "left")
    draw.button("exit", x + w - 84, y + 10, 66, 32, "Close", tile, white, true)
    if loot.loading then
        draw.text(x + 18, y + 76, "SCANNING...", 18, cyan)
        return
    end
    if count <= rows then start = 1
    elseif start > count then start = math.max(1, start - rows) end
    for i = start, math.min(count, start + rows - 1) do
        local item = loot.items[i]
        local top = y + 48 + (i - start) * 38
        draw.rect(x + 12, top, w - 104, 32, "192437ac")
        local info = view.itemCatalog and view.itemCatalog[item.kind]
        draw.label(x + 22, top + 22, w - 122, item.name, 17, info and info.rarityColor or white, "left")
        draw.button(item.id, x + w - 84, top, 66, 32, "Take", tile, cyan, true)
    end
    if count == 0 then draw.text(x + 18, y + 76, "EMPTY", 18, cyan) end
    local bottom = y + height
    draw.label(x + 18, bottom - 60, w - 36, "Expires in " .. loot.seconds .. "s    " .. loot.feedback, 14, cyan, "left")
    draw.text(x + 18, bottom - 24, "[Tab] Gear", 14, cyan)
    if loot.body then draw.button("all", x + 102, bottom - 46, 82, 32, "Take all", red, ink, count > 0) end
    if count > rows then
        draw.button("prev", x + w - 102, bottom - 46, 38, 32, "<", tile, white, start > 1)
        draw.button("next", x + w - 58, bottom - 46, 38, 32, ">", tile, white, start + rows <= count)
    end
end)

hook.Add("Click", "Raid.recover", function(menu, id)
    if menu ~= "recover" then return end
    local rows = math.clamp(math.floor((view.height - 160) / 38), 1, 10)
    if id == "exit" then ui.close()
    elseif id == "prev" then start = math.max(1, start - rows)
    elseif id == "next" then start += rows
    else ui.takeLoot(id) end
end)
