local function state()
    local h = view.hud
    local tool = view.tool
    ui.send("hud", {hidden = view.hudHidden, hp = h.hp, maxHp = h.maxHp, aiming = h.aiming,
        message = h.notice or h.reward or h.updated, prompt = h.interaction, yaw = view.yaw,
        data = view.data, rounds = shared.ROUNDS, hold = shared.HOLD, gear = view.equipped,
        slot = view.activeSlot, ammo = tool.Magazine, reloading = tool.Reload ~= nil,
        rail = tool.Rail ~= nil, optic = tool.Optic ~= nil, scope = tool.Camera ~= nil})
end

hook.Add("Present", "Raid.hud", state)
ui.receive("screen.ready", state)
