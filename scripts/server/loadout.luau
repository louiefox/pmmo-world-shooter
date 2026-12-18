input.bind("1")
input.bind("2")
input.bind("Q")

local function issueSidearm(player)
    if player:count("p9") == 0 and player:count("m4") == 0 and player:giveItem("p9", true) then
        player:setActiveWeapon("sidearm")
    end
end

hook.Add("Join", "Loadout.starter", issueSidearm)
hook.Add("Respawn", "Loadout.recovery", issueSidearm)
hook.Add("ZoneEnter", "Loadout.supply", function(player, zone)
    if zone == "raid" then issueSidearm(player) end
end)

local function readyWeapon(player)
    if player.active_weapon then return end
    if not player:setActiveWeapon("main") then
        player:setActiveWeapon("sidearm")
    end
end

hook.Add("Join", "Loadout.ready", readyWeapon)
hook.Add("EquipmentChanged", "Loadout.ready", readyWeapon)

hook.Add("Input", "Loadout.switch", function(player, key)
    if key == "1" then
        player:setActiveWeapon("main")
    elseif key == "2" then
        player:setActiveWeapon("sidearm")
    elseif key == "Q" then
        player:setActiveWeapon(player.active_weapon == "main" and "sidearm" or "main")
    end
end)

hook.Add("ProjectileHit", "Loadout.kevlar", function(tick, attacker, victim, part, damage)
    if part ~= "chest" and part ~= "abdomen" then return end
    local vest = victim.equipped.armor
    if vest and vest.kind == "kevlar" then
        return math.max(0, damage - vest.armor)
    end
end)
