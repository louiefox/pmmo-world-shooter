local lastHit = -1
hook.Add("Update", "Raid.hit", function()
    local hit = view.hit
    if hit and hit.tick ~= lastHit then
        lastHit = hit.tick
        if not view.hudHidden then
            shared.hit(hit.part == "head",hit.lethal)
        end
    end
end)

ui.surface("noticeboard",function(root,entityId)
    local entity = ecs.find(entityId)
    local title = entity and entity.Sign and entity.Sign.title or "BASE CAMP"
    root.backgroundColor = title == "GUNFIGHT" and "#381b13" or "#11261e"
    root.alignItems,root.justifyContent = "center","center"
    ui.text(root,{text=title,font="display",fontSize=100,color="#fff1cf"})
end)
