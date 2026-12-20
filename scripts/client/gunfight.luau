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

hook.Add("Present", "Gunfight.score", function()
    if shooter then
        ui.send("replay", {killer = shooter.name, victim = victim.name, progress = progress})
    end
end)
