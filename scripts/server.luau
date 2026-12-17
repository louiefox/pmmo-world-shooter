return function(event, player, subject, world)
    if event == "join" then
        return {notice = "Enter the warehouse for 2v2 or fly outside"}
    end
end
