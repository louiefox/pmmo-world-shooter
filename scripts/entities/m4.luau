ecs.prefab("m4", {
    Item = {name = "M4 Carbine", width = 3, height = 1, slot = "main", tint = "55ebbd", rarity = "uncommon"},
    Model = {id = "rifle"},
    Tool = {shoulder = true, action_key = "R"},
    Automatic = {},
    Firearm = {damage = 20, interval = 6, spread = 0.012},
    Magazine = {rounds = 30, capacity = 30, reload = 105},
    Ballistics = {speed = 120, range = 120},
    Recoil = {kick = 0.65},
    Rail = {scope = "scope", y = 0.204, z = -0.046},
    Optic = {},
}, {
    stats = {damage = "Firearm.damage", range = "Ballistics.range", magazine = "Magazine.capacity"},
    presentation = shared.longGun,
    animations = {swap = shared.magazineChange(-0.128, -0.15, 0.09)},
    persist = {"Magazine", "Optic"},
    replicate = {"Firearm", "Magazine", "Reload", "Camera", "Rail", "Optic"},
})

ecs.system({"Automatic", "ToolInput"}, function(rifle)
    local input = rifle:get("ToolInput")
    if input.primaryHeld or input.primaryPressed then rifle:add("Trigger") end
end)
