input.bind("H")

ecs.prefab("scope", {
    Model = {id = "scope"},
    Scope = {zoom = 2.5},
})

local function mounted(tool)
    local link = tool:get("Mounted")
    return link and ecs.find(link.entity)
end

local function fit(tool)
    if mounted(tool) then return end
    local rail = tool:get("Rail")
    local scope = ecs.spawn(rail.scope)
    scope:attach(tool, "Rail", rail)
    tool:set("Mounted", {entity = scope.id})
end

local function stow(tool)
    local scope = mounted(tool)
    if scope then scope:despawn() end
    tool:remove("Mounted")
end

-- Only the fit choice travels with the item. The scope follows the held instance.
ecs.on("Equipped", {"Rail", "Optic"}, fit)
ecs.on("Unequipped", {"Rail"}, stow)
ecs.system({"Scope", "Parent"}, function(scope)
    local parent = scope:parent()
    local link = parent and parent:get("Mounted")
    if not link or link.entity ~= scope.id then scope:despawn() end
end)

local function aim(tool)
    if tool:has("Reload") then return end
    local scope = mounted(tool)
    local zoom = scope and scope:get("Scope").zoom or tool:get("Optic").zoom
    if not zoom then return end
    tool:set("Camera", {zoom = zoom, sensitivity = 1 / zoom})
end

ecs.on("SecondaryPressed", {"Optic"}, aim)
ecs.on("ResumeAim", {"Optic"}, aim)
ecs.on("SecondaryReleased", {"Optic"}, function(tool)
    tool:remove("Camera")
end)

hook.Add("Input", "Optics.toggle", function(player, key)
    if key ~= "H" or not player.active_tool then return end
    local tool = ecs.find(player.active_tool)
    if not tool or not tool:has("Rail") then return end
    if tool:has("Optic") then
        stow(tool)
        tool:remove("Optic")
        tool:remove("Camera")
    else
        tool:add("Optic")
        fit(tool)
        local input = tool:get("ToolInput")
        if input and input.secondaryHeld then aim(tool) end
    end
end)
