return modules.arena({
    zone = "warehouse",
    teams = {
        {name = "Blue", label = "BLUE", color = "5ac6ff"},
        {name = "Orange", label = "ORANGE", color = "ff9360"},
    },
    slots = {
        {team = 1, spawn = "spawn1", exit = "exit1", yaw = -math.pi / 2},
        {team = 2, spawn = "spawn2", exit = "exit2", yaw = math.pi / 2},
        {team = 1, spawn = "spawn3", exit = "exit3", yaw = -math.pi / 2},
        {team = 2, spawn = "spawn4", exit = "exit4", yaw = math.pi / 2},
    },
    entrance = "entrance",
    min_players = 2,
    countdown_seconds = 10,
    start_protection = 2,
    respawn_protection = 1,
    finish_seconds = 5,
    kill_points = 1,
    goal = 10,
})
