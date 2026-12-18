local function station(id, shop)
    ecs.prefab(id, {
        Rig = {id = "human"},
        Appearance = {outfit = "fatigues"},
        Interactable = {range = 3},
        Dialogue = {id = id},
        LookAtInteractor = {},
        Shop = shop and {id = id} or nil,
    })
end

station("armorer", true)
station("outfitter", true)
station("broker", true)
station("briefing", false)
