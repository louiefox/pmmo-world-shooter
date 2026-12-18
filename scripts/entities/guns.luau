ecs.prefab("swift", {
    Item = {name = "Swift SMG", width = 2, height = 1, slot = "main", tint = "54bbff"},
    Model = {id = "swift"},
    Tool = {shoulder = true, compact = false},
    Automatic = {},
    Firearm = {damage = 16, interval = 4, spread = 0.031},
    Magazine = {rounds = 24, capacity = 24, reload = 72},
    Ballistics = {speed = 98, range = 48},
    Recoil = {kick = 0.48},
    Optic = {zoom = 1.3},
}, {
    animations = {swap = shared.magazineChange(-0.128, -0.15, 0.09)},
    replicate = {"Magazine", "Reload", "Camera"},
})

ecs.prefab("longshot", {
    Item = {name = "Longshot DMR", width = 4, height = 1, slot = "main", tint = "54efd1"},
    Model = {id = "longshot"},
    Tool = {shoulder = true, compact = false},
    SemiAuto = {},
    Firearm = {damage = 55, interval = 25},
    Magazine = {rounds = 8, capacity = 8, reload = 112},
    Hitscan = {range = 140},
    Recoil = {kick = 2.3},
    Rail = {scope = "scope", y = 0.204, z = -0.046},
    Optic = {},
}, {
    animations = {swap = shared.magazineChange(-0.128, -0.15, 0.09)},
    replicate = {"Magazine", "Reload", "Camera", "Rail", "Optic"},
})

ecs.prefab("hammer", {
    Item = {name = "Hammer .50", width = 2, height = 1, slot = "sidearm", tint = "ff8354"},
    Model = {id = "hammer"},
    Tool = {shoulder = true, compact = true},
    SemiAuto = {},
    Firearm = {damage = 70, interval = 34},
    Magazine = {rounds = 5, capacity = 5, reload = 90},
    Hitscan = {range = 64},
    Recoil = {kick = 3.8},
    Optic = {zoom = 1.15},
}, {
    animations = {swap = shared.magazineChange(-0.105, 0.031, -0.23)},
    replicate = {"Magazine", "Reload", "Camera"},
})
