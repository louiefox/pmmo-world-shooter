local lastHit = -1
hook.Add("Update", "Raid.hit", function()
    local hit = view.hit
    if hit and hit.tick ~= lastHit then
        lastHit = hit.tick
        if not view.hudHidden then
            ui.send("hit", {head = hit.part == "head", lethal = hit.lethal})
        end
    end
end)

hook.Add("Present", "Raid.sign", function()
    for _, entity in ipairs(ecs.query({"Sign", "Display", "Position"})) do
        ui.send("sign.title", {entityId = entity.id, title = entity.Sign.title})
    end
end)
