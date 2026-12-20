ecs.prefab("m4", {
    Item = {name = "M4 Carbine", width = 3, height = 1, slot = "main", tint = "55ebbd", rarity = "uncommon"},
    Model = {id = "rifle"},
    Tool = {shoulder = true, action_key = "R"},
    Automatic = {},
    Firearm = {damage = 20, interval = 6, spread = 0.012},
    Magazine = {rounds = 30, capacity = 30, reload = 105},
    Ballistics = {speed = 120, range = 120},
    Recoil = shared.recoil(0.65),
    Rail = {scope = "scope", y = 0.200, z = -0.046},
    Optic = {},
}, {
    stats = {damage = "Firearm.damage", range = "Ballistics.range", magazine = "Magazine.capacity"},
    presentation = shared.longGun,
    animations = {swap = shared.magazineChange(-0.128, -0.15, 0.09)},
    persist = {"Magazine", "Optic"},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera", "Rail", "Optic", "Ballistics"},
})

ecs.system({"Automatic", "ToolInput"}, function(rifle)
    local input = rifle:get("ToolInput")
    if input.primaryHeld or input.primaryPressed then rifle:add("Trigger") end
end)
