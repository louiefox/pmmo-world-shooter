local function station(id)
    ecs.prefab(id, {
        Rig = {id = "human"},
        Appearance = {outfit = "fatigues"},
        Interactable = {range = 3},
        Dialogue = {id = id},
        LookAtInteractor = {},
    })
end

station("armorer")
station("outfitter")
station("broker")
station("briefing")
