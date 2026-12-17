local rules = {
    zone = "warehouse",
    teams = {
        {name = "Blue", label = "BLUE", color = shared.BLUE},
        {name = "Orange", label = "ORANGE", color = shared.ORANGE},
    },
    slots = {
        {team = 1, spawn = "spawn1", exit = "exit1", yaw = -math.pi / 2},
        {team = 2, spawn = "spawn2", exit = "exit2", yaw = math.pi / 2},
        {team = 1, spawn = "spawn3", exit = "exit3", yaw = -math.pi / 2},
        {team = 2, spawn = "spawn4", exit = "exit4", yaw = math.pi / 2},
    },
    entrance = "entrance",
    min_players = 2,
    countdown_seconds = 10,
    start_protection = 2,
    respawn_protection = 1,
    finish_seconds = 5,
}

local capacity = #rules.slots
local members = {}
local score = {0, 0}
local startsAt, endsAt, winner
local active = false

hook.Add("Join", "Arena.welcome", function(player)
    player:notice("Warehouse arena for up to " .. capacity .. " players")
end)

hook.Add("LethalHit", "Arena.score", function(tick, owner, victim)
    for _, member in ipairs(members) do
        if member.id == victim then
            member.streak = 0
        elseif member.id == owner then
            member.streak += 1
            local team = member.team
            score[team] += 1
            if score[team] >= shared.GOAL then
                winner = rules.teams[team]
                endsAt = tick + rules.finish_seconds * HZ
            end
        end
    end
    if winner then return true end
end)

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

hook.Add("Step", "Arena.round", function(tick, players)
    update(tick, players)
    local roster = {}
    for _, member in ipairs(members) do
        roster[member.id] = member
    end
    local seconds = startsAt and math.ceil((startsAt - tick) / HZ) or 0
    for _, player in ipairs(players) do
        local member = roster[player.id]
        local protected = member and tick < member.shield
        player.occlude = true
        player.view = {
            blue = score[1], orange = score[2], count = #members, capacity = capacity,
            active = active, countdown = seconds, winner = winner and winner.name,
            team = member and member.team, shield = protected, streak = member and member.streak,
        }
        if member then
            local team = rules.teams[member.team]
            player.color = team.color
            player.prefix = team.label .. "  "
            player.suffix = protected and "  +" or ""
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
    if active then return true end
end)
