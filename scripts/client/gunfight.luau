local white = "f4f8ff"
local muted = "aabed6"
local red = "ff5269"
local edge = "465773"
local ink = "0b101eef"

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
    local w = math.min(422, view.width - 24)
    local x = (view.width - w) / 2
    local half = w / 2
    local y = 16
    if shooter then
        draw.rect(0, 0, view.width, 54, ink)
        draw.circle(x + 12, 27, 5, red)
        draw.text(x + 26, 35, "FINAL KILL", 24, white)
        draw.label(x + 144, 33, w - 152, "ROUND " .. d.round .. "   /   " .. string.upper(d.weapon), 17, muted, "right")
        local bottom = view.height - 80
        draw.rect(0, bottom, view.width, 80, ink)
        draw.progress(0, bottom, view.width, 3, progress, edge, red)
        draw.text(x + 12, bottom + 28, "SHOOTER", 12, muted)
        draw.label(x + 12, bottom + 58, half - 24, shooter.name, 22, white, "left")
        draw.icon(x + half, bottom + 42, "squad", 28, red)
        draw.label(x + half + 16, bottom + 28, half - 28, "ELIMINATED", 12, muted, "right")
        draw.label(x + half + 16, bottom + 58, half - 28, victim.name, 22, white, "right")
        return
    end
    if d.game == "gate" then
        draw.panel(x, y, w, d.round > 0 and 104 or 164, ink, edge)
        draw.icon(x + 34, y + 27, "squad", 34, red)
        draw.text(x + 62, y + 35, "GUNFIGHT", 25, white)
        draw.label(x + half, y + 32, half - 18, "BEST OF " .. shared.ROUNDS, 17, muted, "right")
        if d.round > 0 then
            draw.text(x + 18, y + 62, "Match in progress    /    Round " .. d.round, 15, shared.AMBER)
            draw.text(x + 18, y + 85, "Teams reopen after the match.", 14, muted)
            return
        end
        draw.label(x + 18, y + 59, w - 36, "One life each. New shared gun every round.", 13, muted, "left")
        draw.label(x + 18, y + 79, w - 36, "Your gear stays safe. Step off to cancel.", 13, muted, "left")
        draw.rect(x + 18, y + 94, half - 22, 31, "163551")
        draw.rect(x + half + 4, y + 94, half - 22, 31, "462836")
        draw.label(x + 18, y + 116, half - 22, "[B]   BLUE    " .. d.blue, 19, shared.BLUE, "center")
        draw.label(x + half + 4, y + 116, half - 22, "[O]   ORANGE    " .. d.orange, 19, shared.ORANGE, "center")
        local text = "Choose a team   /   Min. 1 per side"
        if d.open then
            text = "Close inventory to join"
        elseif d.team then
            text = d.team .. "   /   Waiting for an opponent"
            if d.seconds then text = d.team .. "   /   Starting in " .. d.seconds .. "s" end
        elseif d.seconds then
            text = "Choose a team   /   Starting in " .. d.seconds .. "s"
        end
        draw.label(x + 14, y + 148, w - 28, text, 14, white, "center")
        return
    end

    local tint = d.team == "Blue" and shared.BLUE or shared.ORANGE
    draw.panel(x, y, w, 110, ink, edge)
    draw.rect(x + 14, y, half - 18, 3, shared.BLUE)
    draw.rect(x + half + 4, y, half - 18, 3, shared.ORANGE)
    draw.text(x + 16, y + 25, "ROUND   " .. d.round .. " / " .. shared.ROUNDS, 13, muted)
    draw.label(x + half, y + 25, half - 16, "TEAM " .. string.upper(d.team), 13, tint, "right")
    draw.text(x + 16, y + 61, d.blue, 33, shared.BLUE)
    draw.text(x + 48, y + 56, d.blueAlive .. " ALIVE", 16, shared.BLUE)
    draw.label(x + half - 40, y + 57, 80, d.seconds .. "s", 26, white, "center")
    draw.label(x + w - 128, y + 56, 80, d.orangeAlive .. " ALIVE", 16, shared.ORANGE, "right")
    draw.label(x + w - 46, y + 61, 30, d.orange, 33, shared.ORANGE, "right")
    draw.rect(x + 16, y + 72, w - 32, 1, edge)
    local hint = "Time limit: lives, then HP"
    if d.game == "break" then
        hint = "Next   " .. d.nextWeapon
    elseif d.game == "result" then
        hint = "To camp"
    end
    draw.label(x + 16, y + 96, half - 16, d.status, 17, white, "left")
    draw.label(x + half, y + 96, half - 16, hint, 13, muted, "right")
end)
