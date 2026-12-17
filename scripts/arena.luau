return function(rules)
    local capacity = #rules.slots
    local members = {}
    local score = {0, 0}
    local startsAt, endsAt, winner
    local active = false

    local function event(name)
        if name == "join" then
            return {notice = "Warehouse arena for up to " .. capacity .. " players"}
        end
    end

    local function kill(tick, owner, victim)
        for _, member in ipairs(members) do
            if member.id == victim then
                member.streak = 0
            elseif member.id == owner then
                member.streak += 1
                local team = member.team
                score[team] += rules.kill_points
                if score[team] >= rules.goal then
                    winner = rules.teams[team]
                    endsAt = tick + rules.finish_seconds * HZ
                end
            end
        end
        return winner ~= nil
    end

    local function enter(player)
        if active or #members == capacity then
            player.reset = rules.entrance
            player.notice = active and "Match in progress" or "Arena full"
            return
        end
        local slot = rules.slots[#members + 1]
        members[#members + 1] = {id = player.id, team = slot.team, streak = 0, shield = 0}
    end

    local function update(tick, players)
        local byId = {}
        for _, player in ipairs(players) do
            byId[player.id] = player
        end
        if endsAt and tick >= endsAt then
            for _, member in ipairs(members) do
                local player = byId[member.id]
                if player then
                    player.reset = member.slot.exit
                end
            end
            members, score = {}, {0, 0}
            active, winner, endsAt = false, nil, nil
            return
        end

        local present, remaining = {}, {}
        for _, member in ipairs(members) do
            local player = byId[member.id]
            if player and player.zones[rules.zone] and not player.seated then
                remaining[#remaining + 1] = member
                present[member.id] = true
            end
        end
        if #remaining < #members and not winner then
            active, score = false, {0, 0}
            for i, member in ipairs(remaining) do
                member.team = rules.slots[i].team
                member.shield, member.streak = 0, 0
            end
        end
        members = remaining
        for _, player in ipairs(players) do
            if not present[player.id] and player.hp > 0 and not player.seated and player.zones[rules.zone] then
                enter(player)
            end
        end

        local starting = false
        if not active then
            if #members < rules.min_players then
                startsAt = nil
            else
                startsAt = startsAt or tick + rules.countdown_seconds * HZ
                if tick >= startsAt then
                    active, starting, startsAt = true, true, nil
                end
            end
        end
        for i, member in ipairs(members) do
            local player = byId[member.id]
            player.hold_respawn = true
            if starting or player.can_respawn then
                member.slot = rules.slots[i]
                player.reset = member.slot.spawn
                if starting then
                    player.yaw = member.slot.yaw
                end
                local protection = starting and rules.start_protection or rules.respawn_protection
                member.shield = tick + math.ceil(protection * HZ)
                member.streak = 0
            end
        end
    end

    local function status(member, seconds, protected)
        if winner then
            return winner.name .. " wins!", winner.color
        elseif member then
            local team = rules.teams[member.team]
            local message = "First to " .. rules.goal
            if seconds > 0 then
                message = "Starts in " .. seconds .. "s"
            elseif not active then
                message = "Waiting for opponent"
            elseif protected then
                message = "Spawn protection"
            end
            return team.label .. "   /   " .. message, team.color
        elseif active then
            return "Match in progress"
        elseif #members == capacity then
            return "Arena full"
        end
        return "Enter the warehouse to join" .. (seconds > 0 and ("   /   " .. seconds .. "s") or "")
    end

    local function step(tick, players)
        update(tick, players)
        local roster = {}
        for _, member in ipairs(members) do
            roster[member.id] = member
        end
        local seconds = startsAt and math.ceil((startsAt - tick) / HZ) or 0
        local blue, orange = rules.teams[1], rules.teams[2]
        local scores = {
            {text = blue.label .. "  " .. score[1], color = blue.color},
            {text = #members .. "/" .. capacity},
            {text = orange.label .. "  " .. score[2], color = orange.color},
        }
        for _, player in ipairs(players) do
            local member = roster[player.id]
            local protected = member and tick < member.shield
            local message, color = status(member, seconds, protected)
            player.banner = {scores, {{text = message, color = color}}}
            player.occlude = true
            player.hud = ""
            if member then
                local team = rules.teams[member.team]
                player.color = team.color
                player.prefix = team.label .. "  "
                player.suffix = protected and "  +" or ""
                if member.streak > 1 then
                    player.hud = "Kill streak   " .. member.streak
                end
                if active and not winner and not protected then
                    player.fire_zone = rules.zone
                    player.targets = {}
                    for _, other in ipairs(members) do
                        if other.team ~= member.team and tick >= other.shield then
                            player.targets[#player.targets + 1] = other.id
                        end
                    end
                end
            end
        end
        return active
    end

    return event, step, kill
end
