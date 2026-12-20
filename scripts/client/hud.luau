local white = "f0f5ff"
local ink = "0b1624ed"
local cyan = "55ebbd"
local amber = "ffbe55"

hook.Add("Draw", "Raid.field", function()
    if view.hudHidden then return end
    local h = view.hud
    local x = view.width / 2
    local y = view.height / 2
    local base = view.height - 76
    local tint = h.hp <= h.maxHp * 0.3 and "ff5c4e" or cyan
    draw.rect(16, base, 165, 60, ink)
    draw.rect(16, base, 3, 60, tint)
    draw.text(30, base + 33, h.hp, 28, white)
    draw.text(98, base + 30, "VITALS", 13, tint)
    draw.progress(30, base + 43, 137, 6, h.hp / math.max(h.maxHp, 1), "425365", tint)
    if h.aiming and h.hp > 0 then
        draw.line(x - 12, y, x - 6, y, white)
        draw.line(x + 6, y, x + 12, y, white)
        draw.line(x, y - 12, x, y - 6, white)
        draw.line(x, y + 6, x, y + 12, white)
        draw.circle(x, y, 1.5, cyan)
    end
    if h.interaction ~= "" then
        draw.rect(x - 140, y + 48, 280, 34, ink)
        draw.rect(x - 140, y + 48, 32, 34, cyan)
        draw.text(x - 129, y + 71, "F", 16, ink)
        draw.label(x - 98, y + 71, 230, h.interaction, 15, white, "left")
    end
    local message = h.notice or h.reward or h.updated
    if message then
        draw.rect(x - 155, base - 48, 310, 32, ink)
        draw.label(x - 150, base - 27, 300, message, 14, amber, "center")
    end
    for _, tag in ipairs(view.labels) do
        if tag.text ~= "" then
            local color = tag.kind == "loot" and amber or cyan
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
    draw.rect(x, y, w, 258, ink)
    draw.rect(x, y, 4, 258, cyan)
    draw.text(x + 22, y + 29, "FIELD INTEL", 13, cyan)
    draw.text(x + 22, y + 60, npc.title, 21, white)
    draw.paragraph(x + 22, y + 90, w - 44, npc.greeting, 15, white, 6)
    draw.button("done", x + w - 148, y + 204, 126, 36, "Understood", cyan, ink, true)
end)

hook.Add("DrawCursor", "Raid.pointer", function()
    draw.line(view.mouseX - 6, view.mouseY, view.mouseX + 6, view.mouseY, white)
    draw.line(view.mouseX, view.mouseY - 6, view.mouseX, view.mouseY + 6, white)
end)

hook.Add("Click", "Raid.dismiss", function(menu, id)
    if menu == "briefing" and id == "done" then ui.close() end
end)

hook.Add("DrawTransition", "Raid.transfer", function(trip)
    draw.rect(0, 0, view.width, view.height, "0b1624")
    draw.rect(0, view.height - 8, view.width * trip.progress, 8, cyan)
    draw.text(30, view.height - 96, "TRANSFERRING", 14, cyan)
    draw.label(30, view.height - 54, view.width - 60, trip.destination, 25, white, "left")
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
    local height = rows * 38 + 136
    local x = view.width - w - 12
    local y = (view.height - height) / 2
    draw.rect(x, y, w, height, ink)
    draw.rect(x, y, 4, height, cyan)
    draw.label(x + 18, y + 33, w - 108, loot.title, 18, white, "left")
    draw.button("exit", x + w - 84, y + 10, 66, 32, "Close", "30425a", white, true)
    if loot.loading then return end
    local count = #loot.items
    if start > count then start = math.max(1, start - rows) end
    for i = start, math.min(count, start + rows - 1) do
        local item = loot.items[i]
        local top = y + 48 + (i - start) * 38
        draw.label(x + 18, top + 22, w - 115, item.name, 15, white, "left")
        draw.button(item.id, x + w - 84, top, 66, 32, "Take", "213c4c", cyan, true)
    end
    if count == 0 then draw.text(x + 18, y + 76, "Empty", 16, amber) end
    local bottom = y + height
    draw.label(x + 18, bottom - 60, w - 36, loot.seconds .. "s    " .. loot.feedback, 14, amber, "left")
    draw.text(x + 18, bottom - 24, "[Tab] Gear", 14, cyan)
    if loot.body then draw.button("all", x + 112, bottom - 46, 82, 32, "Take all", amber, ink, count > 0) end
    draw.button("prev", x + w - 102, bottom - 46, 38, 32, "<", "30425a", white, start > 1)
    draw.button("next", x + w - 58, bottom - 46, 38, 32, ">", "30425a", white, start + rows <= count)
end)

hook.Add("Click", "Raid.recover", function(menu, id)
    if menu ~= "recover" then return end
    local rows = math.clamp(math.floor((view.height - 160) / 38), 1, 10)
    if id == "exit" then ui.close()
    elseif id == "prev" then start = math.max(1, start - rows)
    elseif id == "next" then start += rows
    else ui.takeLoot(id) end
end)
