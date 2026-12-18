local ROUND_SECONDS = 60
local weapons = {
    {id = "p9", name = "P9 Pistol"},
    {id = "swift", name = "Swift SMG"},
    {id = "m4", name = "M4 Carbine"},
    {id = "longshot", name = "Longshot DMR"},
    {id = "hammer", name = "Hammer .50"},
    {id = "breach", name = "Breach 12"},
    {id = "viper", name = "Viper Auto"},
    {id = "atlas", name = "Atlas LMG"},
}
local teams = {"Blue", "Orange"}
local colors = {shared.BLUE, shared.ORANGE}
local choices = {B = 1, O = 2}
local members, requests = {}, {}
local phase, deadline, round = "lobby", 0, 0
local wins, alive = {0, 0}, {0, 0}
local readyAt = 0
local result = ""

input.bind("B")
input.bind("O")
input.bind("X")
hook.Add("Input", "Gunfight.team", function(player, key)
    if choices[key] or key == "X" then requests[player.id] = key end
end)

hook.Add("Start", "Gunfight.sign", function()
    local sign = ecs.find("gunfight") or ecs.spawn("gunfight")
    sign:set("Position", {x = -5, z = 116})
    sign:set("Sign", {title = "GUNFIGHT", height = 3.94})
end)

function shared.inGunfight(id)
    return round > 0 and members[id] ~= nil
end

local function leader(scores)
    if scores[1] == scores[2] then return 0 end
    return scores[1] > scores[2] and 1 or 2
end

local function finishMatch(tick, winner)
    phase, deadline = "result", tick + 6 * HZ
    result = winner == 0 and "Match drawn" or teams[winner] .. " wins the match"
end

local function endRound(tick, winner)
    if winner > 0 then wins[winner] += 1 end
    if round == shared.ROUNDS or math.max(wins[1], wins[2]) > shared.ROUNDS / 2 then
        finishMatch(tick, leader(wins))
    else
        phase, deadline = "break", tick + 5 * HZ
        result = winner == 0 and "Round drawn" or teams[winner] .. " wins the round"
    end
end

-- Only shots from opponents using this round's weapon can count.
hook.Add("WeaponHit", "Gunfight.valid", function(_, owner, victim, _, _, weapon)
    if not shared.inGunfight(victim.id) then return end
    local shooter = members[owner]
    if phase ~= "live" or not shooter or shooter.team == members[victim.id].team
        or weapon ~= weapons[round].id then return 0 end
end)

local function beginRound(tick)
    if round == 0 then
        -- Deal one shared weapon per round without replacement.
        for i = 1, shared.ROUNDS do
            local j = math.random(i, #weapons)
            weapons[i], weapons[j] = weapons[j], weapons[i]
        end
    end
    readyAt = tick + 1.5 * HZ
    phase, deadline, round = "live", readyAt + ROUND_SECONDS * HZ, round + 1
    alive = {0, 0}
    for _, m in pairs(members) do
        alive[m.team] += 1
        m.slot = alive[m.team]
        m.spawn = true
    end
end

local function leave(p)
    members[p.id] = nil
    p.reset, p.yaw = "return_pad", 0
    p.can_fire, p.invulnerable = false, true
    p.can_trade, p.can_travel = false, false
    p.view = {deployed = false}
end

local function atGate(p)
    return p.zones.gun_gate and p.hp > 0 and (p.saved.entry or 0) == 0
end

local function roster(players)
    local present, counts = {}, {0, 0}
    local health = {0, 0}
    alive = {0, 0}
    for _, p in ipairs(players) do
        present[p.id] = true
        local m = members[p.id]
        if requests[p.id] == "X" and m then
            leave(p)
        elseif round == 0 and (not atGate(p) or p.inventory_open) then
            members[p.id] = nil
        elseif m then
            counts[m.team] += 1
            if p.hp > 0 then
                alive[m.team] += 1
                health[m.team] += p.hp
            end
        end
    end
    for id in pairs(members) do
        if not present[id] then members[id] = nil end
    end
    if round == 0 then
        for _, p in ipairs(players) do
            local team = choices[requests[p.id]]
            if team and atGate(p) and not p.inventory_open then
                local old = members[p.id]
                if old and old.team == team then continue end
                if counts[team] >= 2 then
                    p.notice = teams[team] .. " is full"
                else
                    if old then counts[old.team] -= 1 end
                    members[p.id] = {team = team}
                    counts[team] += 1
                end
            end
        end
    end
    requests = {}
    return counts, health
end

local function advance(tick, counts, health, players)
    local ready = counts[1] == 2 and counts[2] == 2
    if round == 0 then
        if not ready then
            phase = "lobby"
        elseif phase == "lobby" then
            phase, deadline = "starting", tick + 8 * HZ
        elseif tick >= deadline then
            beginRound(tick)
        end
    elseif phase == "result" then
        if tick >= deadline or counts[1] + counts[2] == 0 then
            for _, p in ipairs(players) do
                if members[p.id] then leave(p) end
            end
            phase, round, wins = "lobby", 0, {0, 0}
        end
    elseif not ready then
        finishMatch(tick, leader(counts))
        result = result .. " by forfeit"
    elseif phase == "live" then
        if alive[1] == 0 or alive[2] == 0 or tick >= deadline then
            local winner = leader(alive)
            endRound(tick, winner == 0 and leader(health) or winner)
        end
    elseif tick >= deadline then
        beginRound(tick)
    end
end

local function arena(p, m, tick, seconds)
    local blue = m.team == 1
    if m.spawn then
        p.reset = (blue and "blue" or "orange") .. m.slot
        p.yaw = blue and -math.pi / 2 or math.pi / 2
        m.spawn = false
    end
    local live = phase == "live" and p.hp > 0 and tick >= readyAt
    p.can_fire, p.invulnerable = live, not live
    p.hold_respawn, p.fire_zone = true, "gun_arena"
    p.loan_tool = weapons[round].id
    local status = result
    if phase == "live" then
        if p.hp <= 0 and not p.reset then
            status = "Eliminated"
        elseif not live then
            status = "Get ready   " .. math.ceil((readyAt - tick) / HZ)
        else
            status = weapons[round].name
        end
    end
    p.view = {
        game = phase, team = teams[m.team], round = round, seconds = seconds,
        blue = wins[1], orange = wins[2], blueAlive = alive[1], orangeAlive = alive[2],
        weapon = weapons[round].name, status = status,
        nextWeapon = phase == "break" and weapons[round + 1].name or nil,
    }
end

function shared.gunfightStep(tick, players)
    local counts, health = roster(players)
    advance(tick, counts, health, players)
    local seconds = math.max(0, math.ceil((deadline - tick) / HZ))
    if phase == "live" and tick < readyAt then seconds = ROUND_SECONDS end
    for _, p in ipairs(players) do
        local m = members[p.id]
        if m then
            p.color, p.prefix = colors[m.team], teams[m.team] .. "  "
        end
        if m and round > 0 then
            arena(p, m, tick, seconds)
        elseif not p.reset and atGate(p) then
            p.view = {
                game = "gate", team = m and teams[m.team], blue = counts[1], orange = counts[2],
                round = round, seconds = phase == "starting" and seconds or nil, open = p.inventory_open,
            }
        else
            continue
        end
        p.can_trade, p.can_travel, p.occlude = false, false, true
        if round == 0 or not m then p.can_fire, p.invulnerable = false, true end
    end
    if phase == "live" then
        for _, p in ipairs(players) do
            local m = members[p.id]
            if m and p.can_fire then
                p.targets = {}
                for _, other in ipairs(players) do
                    local enemy = members[other.id]
                    if enemy and enemy.team ~= m.team and other.can_fire then
                        p.targets[#p.targets + 1] = other.id
                    end
                end
            end
        end
    end
    local total = counts[1] + counts[2]
    return total > 0, round == 0 and total or 0
end
