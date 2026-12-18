local white = "f0f5ff"
local muted = "b6c7db"

hook.Add("Draw", "Gunfight.score", function()
    local d = view.data
    if not d.game then return end
    local x = view.width / 2 - 178
    local y = 16
    if view.width < 760 then y = 84 end
    if d.game == "gate" then
        draw.rect(x, y, 356, 134, "101b26f5")
        draw.rect(x, y, 178, 3, shared.BLUE)
        draw.rect(x + 178, y, 178, 3, shared.ORANGE)
        draw.text(x + 16, y + 26, "GUNFIGHT    /    BEST OF " .. shared.ROUNDS, 16, white)
        if d.round > 0 then
            draw.text(x + 16, y + 59, "Match in progress    /    Round " .. d.round, 15, shared.AMBER)
            draw.text(x + 16, y + 88, "Teams open again after the match.", 14, muted)
            return
        end
        draw.text(x + 16, y + 49, "One life each. New shared gun every round.", 13, muted)
        draw.text(x + 16, y + 71, "Your gear stays safe. Step off to cancel.", 13, muted)
        draw.text(x + 16, y + 96, "[B]   Blue    " .. d.blue, 16, shared.BLUE)
        draw.text(x + 184, y + 96, "[O]   Orange    " .. d.orange, 16, shared.ORANGE)
        local text = "Choose a team   /   Min. 1 per side"
        if d.open then
            text = "Close inventory to join"
        elseif d.team then
            text = d.team .. "   /   Waiting for an opponent"
            if d.seconds then text = d.team .. "   /   Starting in " .. d.seconds .. "s" end
        elseif d.seconds then
            text = "Choose a team   /   Starting in " .. d.seconds .. "s"
        end
        draw.text(x + 16, y + 121, text, 14, white)
        return
    end

    local tint = d.team == "Blue" and shared.BLUE or shared.ORANGE
    draw.rect(x, y, 356, 96, "101b26f2")
    draw.rect(x, y, 4, 96, tint)
    draw.text(x + 16, y + 22, "ROUND   " .. d.round .. " / " .. shared.ROUNDS, 14, white)
    draw.text(x + 144, y + 22, "Team " .. d.team, 14, tint)
    draw.text(x + 295, y + 22, d.seconds .. "s", 14, white)
    draw.text(x + 16, y + 48, "BLUE   " .. d.blue, 17, shared.BLUE)
    draw.text(x + 136, y + 48, d.blueAlive .. "  ALIVE  " .. d.orangeAlive, 13, muted)
    draw.text(x + 241, y + 48, d.orange .. "   ORANGE", 17, shared.ORANGE)
    draw.line(x + 16, y + 60, x + 340, y + 60, "405068")
    draw.text(x + 16, y + 82, d.status, 15, white)
    if d.game == "break" then
        draw.text(x + 184, y + 82, "Next   " .. d.nextWeapon, 13, muted)
    elseif d.game == "result" then
        draw.text(x + 286, y + 82, "To hub", 13, muted)
    else
        draw.text(x + 150, y + 82, "At time limit, lives then HP", 13, muted)
    end
end)
