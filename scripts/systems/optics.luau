input.bind("H")

local function aim(tool)
    local zoom = tool:get("Optic").zoom
    tool:set("Camera", {zoom = zoom, sensitivity = 1 / zoom})
end

ecs.on("SecondaryPressed", {"Optic"}, aim)
ecs.on("SecondaryReleased", {"Optic"}, function(tool)
    tool:remove("Camera")
end)

hook.Add("Input", "Optics.toggle", function(player, key)
    if key ~= "H" or not player.active_tool then return end
    local tool = ecs.find(player.active_tool)
    if not tool or not tool:has("Rail") then return end
    if tool:has("Optic") then
        tool:remove("Optic")
        tool:remove("Camera")
    else
        tool:add("Optic", {zoom = tool:get("Rail").zoom})
        local input = tool:get("ToolInput")
        if input and input.secondaryHeld then aim(tool) end
    end
end)
