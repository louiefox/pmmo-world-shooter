return function(event, player, subject)
    if event == "match_start" or event == "death" then
        return {player_key = "streak", player_value = 0, hud = ""}
    end
    if event == "player_kill" then
        local streak = (player.state.streak or 0) + 1
        return {
            player_key = "streak", player_value = streak,
            hud = streak > 1 and ("Kill streak   " .. streak) or ""
        }
    end
    if event == "match_end" or (event == "tick" and not player.in_match) then
        return {hud = ""}
    end
end
