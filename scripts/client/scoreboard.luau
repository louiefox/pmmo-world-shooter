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
