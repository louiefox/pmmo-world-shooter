local white = "f0f5ff"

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
    if flash <= 0 then return end
    local x = view.width / 2
    local y = view.height / 2
    local color = white
    if headshot then color = shared.AMBER end
    if lethal then color = "ff524e" end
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
    draw.rect(0, 16, 320, 64, "15202afa")
    if entity.Sign.title == "GUN GAME" then
        draw.text(62, 61, "GUN", 34, shared.BLUE)
        draw.text(148, 61, "GAME", 34, shared.ORANGE)
        return
    end
    draw.text(92, 61, entity.Sign.title, 34, shared.AMBER)
end)

hook.Add("Draw", "Raid.status", function()
    local data = view.data
    if data.deployed == nil then return end
    local x = view.width / 2 - 178
    local y = 16
    if view.width < 760 then y = 84 end
    local color = shared.MINT
    local title = "TRADING HUB"
    local hint = "Tab   Stash     /    Gun Game left    /    Raid ahead"
    if data.queued then
        hint = "Gun Game   " .. data.queued .. " queued    /    Join at the left gate"
    end
    if data.lost then
        title = "RAID LOST"
        hint = "Returning to the trading hub"
        color = "ff8369"
    elseif data.waiting then
        title = "DEPLOYMENT"
        hint = "Close inventory to deploy"
        color = shared.AMBER
    elseif data.deployed then
        title = "AIRFIELD    /    PvPvE"
        color = shared.AMBER
        local east = data.dx >= 0 and " E" or " W"
        local north = data.dz >= 0 and " S" or " N"
        hint = "Extract   " .. data.distance .. " m    /   " .. math.abs(data.dx) .. east .. "   " .. math.abs(data.dz) .. north
        if data.remaining == nil then
            local r = 17 / math.max(1, data.distance)
            local right = data.dx * math.cos(view.yaw) - data.dz * math.sin(view.yaw)
            local behind = data.dx * math.sin(view.yaw) + data.dz * math.cos(view.yaw)
            draw.circle(x + 322, y + 34, 24, "344557")
            draw.circle(x + 322, y + 34, 22, "152331")
            draw.circle(x + 322, y + 34, 3, white)
            draw.line(x + 322, y + 30, x + 322, y + 22, white)
            draw.circle(x + 322 + right * r, y + 34 + behind * r, 4, shared.MINT)
        end
        if data.remaining ~= nil then
            title = "EXTRACTING     " .. data.remaining .. "s"
            color = shared.MINT
            hint = "Stay on the pad with inventory closed"
        end
    end
    draw.rect(x, y, 356, 68, "101b26ee")
    draw.rect(x, y, 4, 68, color)
    draw.text(x + 16, y + 25, title, 16, color)
    draw.text(x + 16, y + 50, hint, 13, white)
    if data.progress then
        draw.rect(x, y + 64, 356 * data.progress, 4, color)
    end
end)

hook.Add("Draw", "Raid.loadout", function()
    local gear = view.equipped
    if not gear or not (gear.main or gear.sidearm or gear.armor) then return end
    local x = view.width - 180
    local y = view.height - 122
    if view.width < 660 then y -= 96 end
    local mint = "55ebbd"
    local muted = "95a8bf"
    for _, tool in ipairs(ecs.query({"Equipped", "Magazine"})) do
        local ammo = tool.Magazine
        local label = tool.Reload and "Reloading..." or ammo.rounds .. " / " .. ammo.capacity .. "    [R]"
        draw.rect(x, y - 32, 164, 28, "111b2bed")
        draw.text(x + 12, y - 12, label, 15, mint)
        if tool.Rail then
            draw.rect(x, y - 58, 164, 26, "111b2bed")
            draw.text(x + 12, y - 40, tool.Optic and "[H]  Stow scope" or "[H]  Fit scope", 13, white)
            if tool.Camera then
                local cx = view.width / 2
                local cy = view.height / 2
                draw.line(cx - 28, cy, cx - 10, cy, mint)
                draw.line(cx + 10, cy, cx + 28, cy, mint)
                draw.line(cx, cy + 10, cx, cy + 28, mint)
            end
        end
    end
    draw.rect(x, y, 164, 106, "111b2bed")
    if view.data.stage then
        local d = view.data
        local tint = d.team == "Blue" and shared.BLUE or shared.ORANGE
        draw.text(x + 12, y + 21, "GUN   " .. d.stage .. " / " .. d.stages, 13, tint)
        draw.text(x + 12, y + 46, d.weapon, 16, white)
        draw.rect(x + 12, y + 59, 140, 4, "405068")
        draw.rect(x + 12, y + 59, 140 * d.stage / d.stages, 4, tint)
        draw.text(x + 12, y + 88, "[X]   Leave match", 13, muted)
        return
    end
    if view.weapon_slot == "main" then
        draw.rect(x, y + 5, 3, 22, mint)
    elseif view.weapon_slot == "sidearm" then
        draw.rect(x, y + 29, 3, 22, mint)
    end
    local main = view.weapon_slot == "main" and mint or muted
    local sidearm = view.weapon_slot == "sidearm" and mint or muted
    draw.text(x + 12, y + 21, "[1]   " .. (gear.main and "M4 Carbine" or "Empty"), 14, main)
    draw.text(x + 12, y + 45, "[2]   " .. (gear.sidearm and "P9 Pistol" or "Empty"), 14, sidearm)
    draw.text(x + 12, y + 67, "[Q]   Cycle weapons", 13, muted)
    draw.line(x + 12, y + 77, x + 152, y + 77, "405068")
    draw.text(x + 12, y + 96, gear.armor and "Kevlar equipped" or "No armor", 13, gear.armor and white or muted)
end)
