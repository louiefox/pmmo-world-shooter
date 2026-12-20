local function station(id, preset)
    ecs.prefab(id, {
        Rig = {id = "human"},
        Appearance = {outfit = "fatigues", preset = preset},
        Interactable = {range = 3},
        Dialogue = {id = id},
        LookAtInteractor = {},
    })
end

station("armorer", "Rowan")
station("outfitter", "Ember")
station("broker", "Vale")
station("briefing", "Wren")
