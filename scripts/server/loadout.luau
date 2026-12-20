input.bind("1")
input.bind("2")

local function issueSidearm(player)
    if shared.inGunfight(player.id) then return end
    if shared.count(player, "p9") == 0 and shared.count(player, "m4") == 0 and shared.grant(player, "p9", true) then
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
    end
end)

local protection = {
    head = "helmet", chest = "armor", abdomen = "armor",
    left_arm = "shoulders", right_arm = "shoulders",
    left_thigh = "thighs", right_thigh = "thighs",
}

hook.Add("ProjectileHit", "Loadout.damage", function(_, _, victim, part, damage)
    local slot = protection[part]
    local piece = slot and victim.equipped[slot]
    if slot == "helmet" then
        if not piece then return damage * 2 end
    elseif slot ~= "armor" then
        damage = math.round(damage * 0.75)
    end
    return math.max(0, damage - (piece and piece.properties.armor or 0))
end)

local stance = {left_thigh = 0, left_shin = 0, left_foot = 0, right_thigh = 1, right_shin = 1, right_foot = 1}
hook.Add("PartHit", "Loadout.wounds", function(hit)
    if hit.components.Player then
        return {mark = true, limp = stance[hit.part], flinch = hit.part == "head" and 0.22 or 0.12}
    end
end)
