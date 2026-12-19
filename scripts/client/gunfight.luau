local white = "f0f5ff"
local muted = "b6c7db"

local frames = {}
local lastTick = 0
local killTick = nil
local firstTick = 0
local cursor = 0
local shooter = nil
local victim = nil
local progress = 0
local hz = 60
local slow = hz * 0.5
local tail = hz * 0.55

hook.Add("Snapshot", "Gunfight.record", function(frame)
    local d = view.data
    if d.game ~= "live" and not d.killTick then
        table.clear(frames)
        killTick = nil
        shooter = nil
        return
    end
    if killTick and killTick == d.killTick then return end
    if killTick or frame.tick - lastTick > hz / 2 then
        table.clear(frames)
        killTick = nil
        shooter = nil
    end
    lastTick = frame.tick
    if #frames >= 64 then table.remove(frames, 1) end
    table.insert(frames, frame)
    if not d.killTick then return end
    killTick = d.killTick
    local first = frames[1]
    if first.tick >= killTick or frame.tick - killTick > hz / 2 then return end
    victim = scene.player(frame, d.victim)
    if not victim then return end
    shooter = scene.player(frame, d.killer)
    firstTick = math.max(first.tick, killTick - hz * 2.25)
    cursor = firstTick
end)

hook.Add("Render", "Gunfight.killCam", function(dt)
    if not shooter then return end
    local rate = 1
    if cursor >= killTick - slow and cursor < killTick then rate = 0.5 end
    cursor += dt * hz * rate
    if cursor >= killTick + tail then
        shooter = nil
        table.clear(frames)
        return
    end
    progress = (cursor - firstTick) / (killTick + tail - firstTick)
    local a = frames[1]
    local b = frames[#frames]
    for _, frame in ipairs(frames) do
        if frame.tick <= cursor then
            a = frame
        elseif frame.tick < b.tick then
            b = frame
        end
    end
    local t = math.clamp((cursor - a.tick) / math.max(1, b.tick - a.tick), 0, 1)
    local p = scene.player(a, shooter.id)
    local q = scene.player(b, shooter.id)
    local hit = scene.player(a, victim.id)
    local nextHit = scene.player(b, victim.id)
    if not p or not q or not hit or not nextHit then
        shooter = nil
        return
    end
    input.lock()
    ui.hideHud()
    scene.hidePlayers()
    for _, player in ipairs(a.players) do
        if player.color == shared.BLUE or player.color == shared.ORANGE then
            scene.actor(player, scene.player(b, player.id), t)
        end
    end
    scene.shots(b, cursor)
    local focus = math.smoothstep(killTick - slow, killTick, cursor)
    camera.set(math.lerp(p.x, q.x, t), math.lerp(p.y + p.cameraHeight, q.y + q.cameraHeight, t), math.lerp(p.z, q.z, t),
        math.lerpAngle(p.yaw, q.yaw, t), math.lerp(p.pitch, q.pitch, t), math.lerp(2.3, 1.65, focus),
        math.lerp(p.cameraSide, q.cameraSide, t))
    camera.lookAt(math.lerp(hit.x, nextHit.x, t), math.lerp(hit.y, nextHit.y, t) + 0.4,
        math.lerp(hit.z, nextHit.z, t), focus)
end)

hook.Add("Draw", "Gunfight.score", function()
    local d = view.data
    if not d.game then return end
    local x = view.width / 2 - 178
    local y = 16
    if shooter then
        draw.rect(0, 0, view.width, 46, "101b26ed")
        draw.circle(x + 18, 23, 5, "ff524e")
        draw.text(x + 32, 29, "FINAL KILL", 17, white)
        draw.text(x + 166, 28, "ROUND " .. d.round .. "   /   " .. d.weapon, 14, shared.AMBER)
        local bottom = view.height - 76
        draw.rect(0, bottom, view.width, 76, "101b26ed")
        draw.rect(0, bottom, view.width * progress, 3, shared.AMBER)
        draw.text(x + 12, bottom + 26, "SHOOTER", 12, muted)
        draw.text(x + 12, bottom + 53, shooter.name, 16, white)
        draw.text(x + 192, bottom + 26, "ELIMINATED", 12, muted)
        draw.text(x + 192, bottom + 53, victim.name, 16, white)
        return
    end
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
