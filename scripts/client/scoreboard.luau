local white = "f4f8ff"
local red = "ff5269"
local cyan = "7eddfc"
local muted = "aabed6"
local ink = "0b101ee8"
local edge = "465773"

local lastHit = -1
local flash = 0
local headshot = false
local lethal = false
hook.Add("Update", "Raid.hit", function(dt)
    flash -= dt
    local hit = view.hit
    if hit and hit.tick ~= lastHit then
        lastHit = hit.tick
        headshot = hit.part == "head"
        lethal = hit.lethal
        flash = 0.22
        if lethal then flash = 0.36 end
    end
end)

hook.Add("Draw", "Raid.hit", function()
    if flash <= 0 or view.hudHidden then return end
    local x = view.width / 2
    local y = view.height / 2
    local color = white
    if headshot then color = shared.AMBER end
    if lethal then color = red end
    local r = 12 + flash * 16
    draw.line(x - r, y - r, x - 6, y - 6, color)
    draw.line(x + r, y - r, x + 6, y - 6, color)
    draw.line(x - r, y + r, x - 6, y + 6, color)
    draw.line(x + r, y + r, x + 6, y + 6, color)
    if headshot then
        draw.line(x - 5, y - 18, x, y - 23, shared.AMBER)
        draw.line(x + 5, y - 18, x, y - 23, shared.AMBER)
    end
end)

hook.Add("DrawWorld", "Raid.sign", function(entity)
    if not entity.Sign then return end
    draw.billboard(entity.Sign.height, 4)
    local duel = entity.Sign.title == "GUNFIGHT"
    draw.rect(2, 15, 316, 66, "2c3027")
    draw.rect(6, 19, 154, 5, duel and shared.BLUE or shared.AMBER)
    draw.rect(160, 19, 154, 5, duel and shared.ORANGE or shared.AMBER)
    draw.label(12, 63, 296, entity.Sign.title, 39, "f4e7bf", "center")
    for _, x in ipairs({14, 306}) do
        draw.circle(x, 52, 3, "b29c6f")
    end
end)

hook.Add("Draw", "Raid.status", function()
    local data = view.data
    if view.hudHidden or data.deployed == nil then return end
    local w = math.min(396, view.width - 32)
    local x = (view.width - w) / 2
    local y = 16
    local color = cyan
    local title = "BASE CAMP"
    local hint = "Tab  Gear & stash    /    Gunfight left    /    Raid ahead"
    if data.queued then
        hint = "Gunfight   " .. data.queued .. " queued    /    Join at the left gate"
    end
    if data.lost then
        title = "RAID LOST"
        hint = "Returning to base camp"
        color = red
    elseif data.waiting then
        title = "DEPLOYMENT"
        hint = "Close inventory to deploy"
        color = shared.AMBER
    elseif data.deployed then
        title = "PINE RIDGE    /    PvPvE"
        color = white
        hint = "Searching for extraction"
        if data.distance then
            local east = data.dx >= 0 and " E" or " W"
            local north = data.dz >= 0 and " S" or " N"
            hint = "Extract   " .. data.distance .. " m    /   " .. math.abs(data.dx) .. east .. "   " .. math.abs(data.dz) .. north
            if data.distance <= 20 then
                hint = "Green X   " .. data.distance .. " m    /    Hold for " .. shared.HOLD .. "s"
            end
        end
        if data.remaining ~= nil then
            title = "EXTRACTING     " .. data.remaining .. "s"
            color = cyan
            hint = "Stay inside the green lines with inventory closed"
        end
    end
    draw.panel(x, y, w, 72, ink, edge)
    draw.rect(x, y + 15, 3, 42, red)
    local compass = data.distance and data.remaining == nil
    local span = compass and w - 88 or w - 34
    draw.label(x + 18, y + 31, span, title, 23, color, "left")
    draw.label(x + 18, y + 55, span, hint, 13, muted, "left")
    if compass then
        local r = 17 / math.max(1, data.distance)
        local right = data.dx * math.cos(view.yaw) - data.dz * math.sin(view.yaw)
        local behind = data.dx * math.sin(view.yaw) + data.dz * math.cos(view.yaw)
        local cx = x + w - 41
        draw.circle(cx, y + 35, 24, edge)
        draw.circle(cx, y + 35, 23, "0b101e")
        draw.circle(cx, y + 35, 2, white)
        draw.line(cx, y + 30, cx, y + 19, white)
        draw.circle(cx + right * r, y + 35 + behind * r, 4, shared.MINT)
    elseif w > 350 then
        draw.icon(x + w - 34, y + 23, "hazard", 16, red)
    end
    if data.progress then
        draw.progress(x + 12, y + 66, w - 24, 3, data.progress, edge, color)
    end
end)

hook.Add("Draw", "Raid.loadout", function()
    if view.hudHidden then return end
    local gear = view.equipped
    local d = view.data
    if not (d.weapon or gear.main or gear.sidearm or gear.armor or gear.helmet or gear.shoulders or gear.thighs) then return end
    local x = view.width - 214
    local y = view.height - 110
    if view.width < 420 then y -= 80 end
    local main = view.weapon_slot == "main"
    local catalog = view.itemCatalog
    draw.panel(x, y, 196, 92, ink, edge)
    if d.weapon then
        local tint = d.team == "Blue" and shared.BLUE or shared.ORANGE
        local weapon = catalog and view.tool.Item and catalog[view.tool.Item.kind]
        draw.text(x + 15, y + 21, "GUNFIGHT", 13, tint)
        draw.label(x + 15, y + 49, 168, string.upper(d.weapon), 23, weapon and weapon.rarityColor or white, "left")
        draw.text(x + 15, y + 76, "[X]   Leave match", 13, muted)
    else
        if main or view.weapon_slot == "sidearm" then
            draw.rect(x, y + (main and 10 or 35), 4, 20, red)
        end
        local primary = catalog and gear.main and catalog[gear.main]
        local sidearm = catalog and gear.sidearm and catalog[gear.sidearm]
        local first = primary and primary.name or (gear.main and "M4 Carbine" or "Empty")
        local second = sidearm and sidearm.name or (gear.sidearm and "P9 Pistol" or "Empty")
        draw.label(x + 16, y + 26, 168, "1    " .. string.upper(first), 19,
            primary and primary.rarityColor or (main and white or muted), "left")
        draw.label(x + 16, y + 51, 168, "2    " .. string.upper(second), 19,
            sidearm and sidearm.rarityColor or (view.weapon_slot == "sidearm" and white or muted), "left")
        local function armorColor(kind)
            if not kind then return muted end
            local item = catalog and catalog[kind]
            return item and item.rarityColor or cyan
        end
        draw.text(x + 16, y + 78, "HEAD", 12, armorColor(gear.helmet))
        draw.text(x + 58, y + 78, "VEST", 12, armorColor(gear.armor))
        draw.text(x + 96, y + 78, "ARMS", 12, armorColor(gear.shoulders))
        draw.text(x + 139, y + 78, "THIGHS", 12, armorColor(gear.thighs))
    end
    draw.rect(x + 16, y + 59, 164, 1, edge)
    for _, tool in ipairs(ecs.query({"Equipped", "Magazine"})) do
        local ammo = tool.Magazine
        local tint = ammo.rounds <= ammo.capacity * 0.25 and red or cyan
        local top = tool.Rail and y - 90 or y - 66
        draw.panel(x, top, 196, y - top - 5, ink, edge)
        draw.icon(x + 25, top + 26, "rounds", 20, tint)
        if tool.Reload then
            draw.text(x + 48, top + 33, "RELOADING", 22, cyan)
        else
            draw.text(x + 46, top + 38, ammo.rounds, 34, white)
            draw.text(x + 96, top + 34, "/ " .. ammo.capacity, 19, muted)
            draw.text(x + 156, top + 32, "[R]", 13, tint)
        end
        draw.progress(x + 16, top + 46, 164, 3, ammo.rounds / math.max(1, ammo.capacity), edge, tint)
        if tool.Rail then
            draw.text(x + 16, top + 70, tool.Optic and "[H]  Stow scope" or "[H]  Fit scope", 13, white)
            if tool.Camera then
                local cx = view.width / 2
                local cy = view.height / 2
                draw.line(cx - 28, cy, cx - 10, cy, cyan)
                draw.line(cx + 10, cy, cx + 28, cy, cyan)
                draw.line(cx, cy + 10, cx, cy + 28, cyan)
            end
        end
        break
    end
end)
