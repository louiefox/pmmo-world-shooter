local function guard(kind, title, hp, weapon, range, attack, route)
    ecs.prefab(kind, {
        Rig = {id = "human"},
        Appearance = {outfit = "fatigues", color = "bd8868", hair = "382620"},
        RigStyle = {labelHeight = 2.09},
        Guard = {},
        Nameplate = {text = title},
        Health = {max = hp},
        Movement = {speed = 3.4, leash = 24},
        Patrol = route.patrol,
        Wander = route.wander,
        Faction = {id = "guards", hostile = "players"},
        Vision = {range = range},
        Targeting = {mode = "hostile"},
        Inventory = {loadout = kind, weapon = weapon},
        RangedAttack = attack,
        Lootable = {seconds = 180},
        Respawn = {seconds = 90},
    })
end

guard("guard", "Airfield Guard", 100, "main", 32, {
    preferredRange = 16, reaction = 0.85, spread = 0.055, burst = 3, pause = 1.4,
}, {patrol = {radius = 3}})
guard("scout", "Scavenger", 75, "sidearm", 24, {
    preferredRange = 10, reaction = 1.15, spread = 0.085, burst = 2, pause = 1.7,
}, {wander = {radius = 3, pause = 2}})

ecs.on("Spawned", {"Patrol"}, function(e)
    local home, r = e:get("Home"), e:get("Patrol").radius
    e:patrol({{x = home.x - r, z = home.z}, {x = home.x + r, z = home.z}})
end)

hook.Add("PartHit", "Guard.wounds", function(hit)
    if hit.components.Guard then return {mark = true} end
end)
