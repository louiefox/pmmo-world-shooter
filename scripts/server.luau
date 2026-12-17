return function(event, player, subject, world)
    if event == "join" then
        return {notice = "Warehouse arena for up to " .. player.match_capacity .. " players"}
    end
    return modules.arena(event, player, subject)
end
