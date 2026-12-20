ecs.prefab("p9", {
    Item = {name = "P9 Pistol", width = 2, height = 1, slot = "sidearm", tint = "ffdc76"},
    Model = {id = "pistol"},
    Tool = {shoulder = true, action_key = "R"},
    SemiAuto = {},
    Firearm = {damage = 25, interval = 10},
    Magazine = {rounds = 12, capacity = 12, reload = 76},
    Hitscan = {range = 96},
    Recoil = shared.recoil(1.1),
    Optic = {zoom = 1.2},
}, {
    stats = {damage = "Firearm.damage", range = "Hitscan.range", magazine = "Magazine.capacity"},
    presentation = shared.handgun,
    animations = {swap = shared.magazineChange(-0.105, 0.031, -0.23)},
    persist = {"Magazine"},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera"},
})

ecs.on("PrimaryPressed", {"SemiAuto"}, function(pistol)
    pistol:add("Trigger")
end)
