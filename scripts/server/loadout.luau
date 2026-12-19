input.bind("1")
input.bind("2")
input.bind("Q")

local function issueSidearm(player)
    if shared.inGunfight(player.id) then return end
    if player:count("p9") == 0 and player:count("m4") == 0 and player:giveItem("p9", true) then
        player:setActiveTool("sidearm")
    end
end

hook.Add("Join", "Loadout.starter", issueSidearm)
hook.Add("ProfileReady", "Loadout.starter", issueSidearm)
hook.Add("Respawn", "Loadout.recovery", issueSidearm)
hook.Add("TriggerEnter", "Loadout.supply", function(id, other)
    if id == "raid" and other.kind == "player" then
        local player = other:player()
        if player then issueSidearm(player) end
    end
end)

local function readyWeapon(player)
    if player.active_weapon then return end
    if not player:setActiveTool("main") then
        player:setActiveTool("sidearm")
    end
end

hook.Add("Join", "Loadout.ready", readyWeapon)
hook.Add("ProfileReady", "Loadout.ready", readyWeapon)
hook.Add("EquipmentChanged", "Loadout.ready", readyWeapon)

hook.Add("Input", "Loadout.switch", function(player, key)
    if key == "1" then
        player:setActiveTool("main")
    elseif key == "2" then
        player:setActiveTool("sidearm")
    elseif key == "Q" then
        player:setActiveTool(player.active_weapon == "main" and "sidearm" or "main")
    end
end)

hook.Add("ProjectileHit", "Loadout.damage", function(tick, attacker, victim, part, damage)
    if part == "head" then return damage * 2 end
    if part ~= "chest" and part ~= "abdomen" then
        return math.round(damage * 0.75)
    end
    local vest = victim.equipped.armor
    if vest and vest.kind == "kevlar" then
        return math.max(0, damage - vest.armor)
    end
end)

local stance = {left_thigh = 0, left_shin = 0, left_foot = 0, right_thigh = 1, right_shin = 1, right_foot = 1}
hook.Add("PartHit", "Loadout.wounds", function(hit)
    if hit.components.Player then
        return {mark = true, limp = stance[hit.part], flinch = hit.part == "head" and 0.22 or 0.12}
    end
end)
