local weapons = {"p9", "swift", "m4", "longshot", "hammer"}
local names = {"P9 Pistol", "Swift SMG", "M4 Carbine", "Longshot DMR", "Hammer .50"}
local teams = {"Blue", "Orange"}
local colors = {shared.BLUE, shared.ORANGE}
local choices = {B = 1, O = 2}
local members, requests = {}, {}
local phase, deadline, round = "lobby", 0, 0
local wins, kills = {0, 0}, {0, 0}
local result = ""

input.bind("B")
input.bind("O")
input.bind("X")
hook.Add("Input", "GunGame.team", function(player, key)
    if choices[key] or key == "X" then requests[player.id] = key end
end)

hook.Add("Start", "GunGame.sign", function()
    local sign = ecs.find("gungame") or ecs.spawn("gungame")
    sign:set("Position", {x = -5, z = 116})
    sign:set("Sign", {title = "GUN GAME", height = 3.94})
end)

function shared.inGunGame(id)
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
    if round == shared.ROUNDS then
        finishMatch(tick, leader(wins))
    else
        phase, deadline = "break", tick + 5 * HZ
        result = winner == 0 and "Round drawn" or teams[winner] .. " wins the round"
    end
end

-- Ignore bullets still in flight from a previous weapon or after the winning shot.
hook.Add("WeaponHit", "GunGame.valid", function(_, owner, victim, _, _, weapon)
    if not shared.inGunGame(victim.id) then return end
    local shooter = members[owner]
    if phase ~= "live" or not shooter or shooter.team == members[victim.id].team
        or weapon ~= weapons[shooter.stage] then return 0 end
end)

hook.Add("LethalHit", "GunGame.score", function(tick, owner, victim)
    local shooter, target = members[owner], members[victim]
    if phase == "live" and shooter and target and shooter.team ~= target.team then
        kills[shooter.team] += 1
        if shooter.stage == #weapons then
            endRound(tick, shooter.team)
        else
            shooter.stage += 1
        end
    end
    -- Other fights on the airfield continue in this tick.
    return false
end)

local function beginRound(tick)
    phase, deadline, round = "live", tick + 120 * HZ, round + 1
    kills = {0, 0}
    local slots = {0, 0}
    for _, m in pairs(members) do
        slots[m.team] += 1
        m.slot = slots[m.team]
        m.stage = 1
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
    for _, p in ipairs(players) do
        present[p.id] = true
        local m = members[p.id]
        if requests[p.id] == "X" and m then
            leave(p)
        elseif round == 0 and (not atGate(p) or p.inventory_open) then
            members[p.id] = nil
        elseif m then
            counts[m.team] += 1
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
                if counts[team] >= 8 then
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
    return counts
end

local function advance(tick, counts, players)
    local ready = counts[1] > 0 and counts[2] > 0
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
    elseif tick >= deadline then
        if phase == "live" then
            endRound(tick, leader(kills))
        else
            beginRound(tick)
        end
    end
end

local function arena(p, m, tick, seconds)
    local blue = m.team == 1
    if m.spawn or (phase == "live" and p.can_respawn) then
        p.reset = (blue and "blue" or "orange") .. m.slot
        p.yaw = blue and -math.pi / 2 or math.pi / 2
        m.spawn = false
        m.ready = tick + 1.5 * HZ
    end
    local live = phase == "live" and p.hp > 0 and tick >= m.ready
    p.can_fire, p.invulnerable = live, not live
    p.hold_respawn, p.fire_zone = true, "gun_arena"
    p.loan_tool = weapons[m.stage]
    local status = result
    if phase == "live" then
        if p.hp <= 0 and not p.reset then
            status = "Respawning..."
        elseif not live then
            status = "Get ready   " .. math.ceil((m.ready - tick) / HZ)
        else
            status = m.stage == #weapons and "Final weapon" or "Next   " .. names[m.stage + 1]
        end
    end
    p.view = {
        game = phase, team = teams[m.team], round = round, seconds = seconds,
        blue = wins[1], orange = wins[2], blueKills = kills[1], orangeKills = kills[2],
        stage = m.stage, weapon = names[m.stage], status = status, stages = #weapons,
    }
end

function shared.gunStep(tick, players)
    local counts = roster(players)
    advance(tick, counts, players)
    local seconds = math.max(0, math.ceil((deadline - tick) / HZ))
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
