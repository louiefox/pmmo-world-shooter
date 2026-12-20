ecs.prefab("swift", {
    Model = {id = "swift"},
    Tool = {shoulder = true, action_key = "R"},
    Automatic = {},
    Firearm = {damage = 16, interval = 4, spread = 0.031},
    Magazine = {rounds = 24, capacity = 24, reload = 72},
    Ballistics = {speed = 400, range = 48},
    Recoil = shared.recoil(0.48),
    Optic = {zoom = 1.3},
}, {
    stats = {damage = "Firearm.damage", range = "Ballistics.range", magazine = "Magazine.capacity"},
    presentation = shared.longGun,
    animations = {swap = shared.magazineChange(-0.128, -0.15, 0.09)},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera", "Ballistics"},
})

ecs.prefab("longshot", {
    Model = {id = "longshot"},
    Tool = {shoulder = true, action_key = "R"},
    SemiAuto = {},
    Firearm = {damage = 55, interval = 25},
    Magazine = {rounds = 8, capacity = 8, reload = 112},
    Hitscan = {range = 140},
    Recoil = shared.recoil(2.3),
    Rail = {scope = "scope", y = 0.200, z = -0.046},
    Optic = {},
}, {
    stats = {damage = "Firearm.damage", range = "Hitscan.range", magazine = "Magazine.capacity"},
    presentation = shared.longGun,
    animations = {swap = shared.magazineChange(-0.128, -0.15, 0.09)},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera", "Rail", "Optic"},
})

ecs.prefab("hammer", {
    Model = {id = "hammer"},
    Tool = {shoulder = true, action_key = "R"},
    SemiAuto = {},
    Firearm = {damage = 70, interval = 34},
    Magazine = {rounds = 5, capacity = 5, reload = 90},
    Hitscan = {range = 64},
    Recoil = shared.recoil(3.8),
    Optic = {zoom = 1.15},
}, {
    stats = {damage = "Firearm.damage", range = "Hitscan.range", magazine = "Magazine.capacity"},
    presentation = shared.handgun,
    animations = {swap = shared.magazineChange(-0.105, 0.031, -0.23)},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera"},
})

ecs.prefab("breach", {
    Model = {id = "breach"},
    Tool = {shoulder = true, action_key = "R"},
    SemiAuto = {},
    Firearm = {damage = 19, interval = 42},
    Magazine = {rounds = 6, capacity = 6, reload = 110},
    Buckshot = {range = 44, spread = 0.032},
    Recoil = shared.recoil(3.4),
    Optic = {zoom = 1.2},
}, {
    stats = {pellet_damage = "Firearm.damage", range = "Buckshot.range", magazine = "Magazine.capacity"},
    presentation = shared.longGun,
    animations = {swap = shared.magazineChange(-0.102, -0.134, 0.05)},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera"},
})

ecs.prefab("viper", {
    Model = {id = "viper"},
    Tool = {shoulder = true, action_key = "R"},
    Automatic = {},
    Firearm = {damage = 13, interval = 3, spread = 0.048},
    Magazine = {rounds = 18, capacity = 18, reload = 64},
    Ballistics = {speed = 350, range = 46},
    Recoil = shared.recoil(0.58),
    Optic = {zoom = 1.1},
}, {
    stats = {damage = "Firearm.damage", range = "Ballistics.range", magazine = "Magazine.capacity"},
    presentation = shared.handgun,
    animations = {swap = shared.magazineChange(-0.145, 0.039, -0.23)},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera", "Ballistics"},
})

ecs.prefab("atlas", {
    Model = {id = "atlas"},
    Tool = {shoulder = true, action_key = "R"},
    Automatic = {},
    Firearm = {damage = 28, interval = 8, spread = 0.026},
    Magazine = {rounds = 60, capacity = 60, reload = 180},
    Ballistics = {speed = 915, range = 120},
    Recoil = shared.recoil(1.05),
    Optic = {zoom = 1.5},
}, {
    stats = {damage = "Firearm.damage", range = "Ballistics.range", magazine = "Magazine.capacity"},
    presentation = shared.longGun,
    animations = {swap = shared.magazineChange(-0.093, -0.135, 0)},
    replicate = {"Firearm", "Recoil", "Magazine", "Reload", "Camera", "Ballistics"},
})
