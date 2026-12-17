local white = "f0f5ff"

hook.Add("Draw", "Arena.scoreboard", function()
    local game = view.data
    if game.count == nil then return end
    local left = view.width / 2 - 174
    local top = 16
    if view.width <= 710 then top = 86 end
    draw.rect(left, top, 348, 70, "111b2bed")
    draw.text(left + 16, top + 24, "BLUE   " .. game.blue, 16, shared.BLUE)
    draw.text(left + 155, top + 24, game.count .. "/" .. game.capacity, 14, white)
    draw.text(left + 232, top + 24, "ORANGE   " .. game.orange, 16, shared.ORANGE)
    draw.line(left + 16, top + 34, left + 332, top + 34, "405068")

    local message = "Enter the warehouse to join"
    local color = white
    if game.winner then
        message = game.winner .. " wins!"
        color = game.winner == "Blue" and shared.BLUE or shared.ORANGE
    elseif game.team then
        color = game.team == 1 and shared.BLUE or shared.ORANGE
        message = "First to " .. shared.GOAL
        if game.countdown > 0 then
            message = "Starts in " .. game.countdown .. "s"
        elseif not game.active then
            message = "Waiting for opponent"
        elseif game.shield then
            message = "Spawn protection"
        end
        message = (game.team == 1 and "BLUE" or "ORANGE") .. "   /   " .. message
    elseif game.active then
        message = "Match in progress"
    elseif game.count >= game.capacity then
        message = "Arena full"
    elseif game.countdown > 0 then
        message ..= "   /   " .. game.countdown .. "s"
    end
    draw.text(left + 16, top + 57, message, 15, color)
end)

hook.Add("Draw", "Arena.streak", function()
    if (view.data.streak or 0) <= 1 then return end
    draw.rect(16, 86, 164, 34, "111b2bed")
    draw.text(30, 108, "Kill streak   " .. view.data.streak, 15, "ffdc76")
end)

hook.Add("Draw", "Arena.loadout", function()
    local gear = view.equipped
    if not gear or not (gear.main or gear.sidearm or gear.armor) then return end
    local x = view.width - 180
    local y = view.height - 122
    if view.width < 660 then y -= 96 end
    local mint = "55ebbd"
    local muted = "95a8bf"
    draw.rect(x, y, 164, 106, "111b2bed")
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
