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
    local duel=title=="GUNFIGHT"
    root.alignItems,root.justifyContent="center","center"
    local board=ui.node(root,{width=ui.px(948),height=ui.px(198),padding=ui.px(12),backgroundColor="#2c3027",
        flexDirection="column",alignItems="center"})
    local stripes=ui.node(board,{width=ui.percent(100)})
    for _,color in ipairs({"#54bbff","#ff8354"}) do
        ui.node(stripes,{width=ui.percent(50),height=ui.px(15),backgroundColor=duel and color or "#ffc451"})
    end
    ui.text(board,{text=title,font="display",fontSize=116,color="#f4e7bf"})
end)
