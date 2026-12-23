local design=shared.design
local kit,c=design.kit,design.colors
local px,pct=ui.px,ui.percent
local pending = nil
local latest = 0
local handlers, menus = {}, nil
local function feedback(message)
    for _,section in ipairs({menus.pack,menus.loot}) do
        section.feedback.text=message
        section.feedback.visible=message~=""
    end
end
local function request(action, data)
    if pending then return end
    data.requestId = latest + 1
    handlers[action](data)
end

local function integer(n, max)
    return type(n) == "number" and n >= 0 and n <= max and n % 1 == 0
end

local function finish(id, ok, reason)
    if pending ~= id then return end
    pending = nil
    world.cancel("Gear.timeout")
    feedback(reason ~= "" and reason or ok and "Confirmed" or "Rejected")
    if ok then menus.reset() end
end

local function begin(request)
    if type(request) ~= "table" then return false end
    local id = request.requestId
    if not integer(id, 4294967295) or id <= latest or pending then return false end
    pending = id
    latest = id
    feedback("Waiting for confirmation...")
    world.every("Gear.timeout", 5, function()
        if pending == id then
            feedback("Refreshing result...")
            handlers.refresh({requestId=id})
        end
    end)
    return true
end

local function snapshot()
    menus.update()
end

-- The weapon thumbnails have transparent padding and a downward tilt.
-- Level long guns to fit the entire barrel and stock in a single grid row.
local function iconFrame(data,w,h)
    if data.slot=="main" then
        if w>h then return math.min(w*1.06,h*3.5),-0.25 end
        return w*1.08,0.38
    end
    if data.slot=="sidearm" and w>h then return h*1.42,-0.25 end
    return math.min(w,h)*(data.slot=="backpack" and 1.3 or 1.1),0
end
local function open()
    if view.player.hp <= 0 then return end
    ui.openMenu(menus.pack.root)
    if view.menu == "inventory" then ui.storage() end
end
menus = ui.inventory({
    title="LOADOUT", theme=kit, scroll=true, tooltips=true,
    equipment={main={0,0},sidearm={0,1.5},backpack={0,3},
        helmet={4,0},shoulders={4,1},armor={4,2},thighs={4,3}},
    slotIcons={main="slot_primary",sidearm="slot_sidearm",backpack="slot_pack",
        helmet="slot_helmet",shoulders="slot_shoulders",armor="slot_vest",thighs="slot_thighs"},
    iconFrame=iconFrame,
    accent=c.signal, edge=c.edge, tile=c.tile, paper=c.paper, stash=true,
    request=request, feedback=feedback, open=open,
})
feedback("")
local pack=menus.pack
for _,section in ipairs({pack,menus.loot}) do
    section.header.flexWrap="nowrap"
    section.tabs.minWidth=px(0)
    section.title.color=c.paper
    section.divider.backgroundGradient=design.gradient(c.signal,c.edge)
end
menus.loot.title.text="LOOT"
local status=kit.text(pack.tabs,{},"caption")
local inspector=ui.node(pack.body,{visible=false,gap=px(10),flexDirection="column"})
local name=kit.text(inspector,{color=c.signal},"title")
local preview=ui.portrait(inspector,{width=pct(100),height=ui.vh(42),maxHeight=px(320),
    label="Rotate and zoom item",borderRadius=px(4),
    backgroundGradient={kind="radial",stops={{color="#293e4b"},{color=c.ink}}}})
local function orbit(yaw,pitch,zoom)
    preview.yaw,preview.pitch,preview.zoom=yaw%math.tau,math.clamp(pitch,-1.5,1.5),math.clamp(zoom,0.25,4)
end
preview.onView=function(v) orbit(v.yaw,v.pitch,v.zoom) end
local function resetView()
    local item=menus.selected()
    local slot=item and view.attachments[item.kind].slot
    local gun=slot=="main" or slot=="sidearm"
    local yaw=gun and 1.27 or slot=="backpack" and math.pi+0.4 or 0.4
    local zoom=gun and math.clamp(view.width/630,1,1.7) or 1.25
    orbit(yaw,0.15,zoom)
end
local function inspect(item)
    inspector.visible,pack.content.visible=item~=nil,item==nil
    if item then
        local info=view.attachments[item.kind]
        name.text,preview.model=info.name or item.kind,info.model
        resetView()
    end
end
local look=menus.button(pack.actions,"Inspect",function()
    local item=menus.selected()
    if item and view.attachments[item.kind].model then inspect(item) end
end)
local tools=menus.row(inspector)
menus.button(tools,"Back",function() inspect(nil) end)
menus.button(tools,"Rotate",function() orbit(preview.yaw+math.pi/4,preview.pitch,preview.zoom) end)
menus.button(tools,"Zoom in",function() orbit(preview.yaw,preview.pitch,preview.zoom*1.25) end)
menus.button(tools,"Zoom out",function() orbit(preview.yaw,preview.pitch,preview.zoom/1.25) end)
menus.button(tools,"Reset",resetView)
pack.root.onBack=function()
    if inspector.visible then inspect(nil) else ui.closeMenu(pack.root) end
end
hook.Add("Present","Gear.inspect",function()
    if view.menu~="inventory" then return end
    local item=menus.selected()
    look.visible=item~=nil and view.attachments[item.kind].model~=nil
    if inspector.visible and not item then inspect(nil) end
    status.visible=view.width>=500
    status.text=view.data.deployed and "PINE RIDGE" or view.data.weapon and "GUNFIGHT" or "BASE CAMP"
end)
hook.Add("Input", "Gear.open", function(key, down)
    if key == "Tab" and down then open() end
    if key == "F" and down and view.menu == "loot" then request("loot",{id="all"}) end
    if key == "R" and down and view.menu == "inventory" then menus.rotate() end
end)
hook.Add("Loot", "Gear.loot", function() ui.openMenu(menus.loot.root) end)
hook.Add("MenuChanged", "Gear.reset", function()
    inspect(nil)
    menus.reset()
    if not pending then feedback("") end
end)
hook.Add("Present", "Gear.state", snapshot)

local function findItem(id)
    if view.storage and view.storage.id == 0 then
        for _, item in ipairs(view.storage.entries) do
            if item.id == id then return item end
        end
    end
end

function handlers.move(m)
    if not begin(m) then return end
    local item = findItem(m.itemId)
    local slot = m.slot
    local grid = slot == "pack" or slot == "pockets" or (slot == "stash" and view.storage and view.storage.panel)
    if view.menu ~= "inventory" or not item or view.storage.locked or type(m.itemId) ~= "number"
        or type(slot) ~= "string" or not integer(m.x, 255) or not integer(m.y, 255)
        or type(m.rotated) ~= "boolean" or (not grid and (slot ~= view.attachments[item.kind].slot
        or not table.find(view.profile.layout.slots, slot) or m.x ~= 0 or m.y ~= 0)) then
        finish(m.requestId, false, "Invalid move")
        return
    end
    net.start("move")
    net.writeUInt(m.requestId, 32)
    net.writeDouble(item.id)
    net.writeString(slot)
    net.writeUInt(m.x, 8)
    net.writeUInt(m.y, 8)
    net.writeBool(m.rotated)
    net.send()
end

function handlers.loot(r)
    if not begin(r) then return end
    if view.menu ~= "loot" or not view.loot or not view.storage or view.storage.id <= 0 or type(r.id) ~= "string" then
        finish(r.requestId, false, "Container unavailable")
        return
    end
    local found = r.id == "all"
    for _, item in ipairs(view.loot.entries) do
        if item.id == r.id then found = true end
    end
    if not found then
        finish(r.requestId, false, "Container unavailable")
        return
    end
    net.start("loot")
    net.writeUInt(r.requestId, 32)
    net.writeDouble(view.storage.id)
    net.writeString(r.id)
    net.send()
end

net.receive("actionResult", function()
    local id = net.readUInt(32)
    local ok = net.readBool()
    local reason = net.readString()
    finish(id, ok, reason)
    snapshot()
end)

function handlers.refresh(r)
    if not pending or pending ~= r.requestId then
        snapshot()
        return
    end
    net.start("refreshUI")
    net.writeUInt(pending, 32)
    net.send()
end
