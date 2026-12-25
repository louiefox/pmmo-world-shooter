-- Loadout, stash and loot menus. The gear script owns requests and their receipts.
local px,pct=ui.px,ui.percent
local positions={main={0,0},sidearm={0,1.5},backpack={0,3},
    helmet={4,0},shoulders={4,1},armor={4,2},thighs={4,3}}
local icons={main="slot_primary",sidearm="slot_sidearm",backpack="slot_pack",
    helmet="slot_helmet",shoulders="slot_shoulders",armor="slot_vest",thighs="slot_thighs"}
local packWidth=966
local rarity={common={"#233442","#9aaebb"},uncommon={"#254736","#78bf88"},
    rare={"#24496f","#6ca2f2"},epic={"#563679","#be92e7"}}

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

function shared.buildEquipment(request,open)
    local kit,c=shared.design.kit,shared.design.colors
    local accent,edge,tile,paper=c.signal,c.edge,c.tile,c.paper
    local function row(parent)
        return ui.node(parent,{gap=px(9),alignItems="center",flexWrap="wrap"})
    end
    local function text(parent,caption,color,size)
        return ui.text(parent,{text=caption or "",fontSize=size or 14,color=color or paper,flexShrink=1})
    end
    local function heading(parent,title,size)
        local t=text(parent,title,accent,size or 19)
        t.font="display"
        return t
    end
    local function button(parent,title,press)
        local b=kit.button(parent,{alignItems="center",justifyContent="center",label=title},"action")
        text(b,title)
        b.onPress=press
        return b
    end
    local function section(name,title,width)
        local root=kit.menu(name,{width=px(width),maxWidth=pct(97),maxHeight=pct(96),padding=px(20),gap=px(12),
            flexDirection="column"})
        local header=row(root)
        header.flexWrap="nowrap"
        heading(header,title,24).color=paper
        local tabs=row(header)
        tabs.flexGrow,tabs.flexShrink,tabs.minWidth=1,1,px(0)
        root.onBack=function() ui.closeMenu(root) end
        button(header,"Close",root.onBack)
        ui.node(root,{height=px(1),backgroundColor=edge,backgroundGradient=shared.design.gradient(accent,edge)})
        local body=kit.scroll(root,{flexShrink=1,minHeight=px(0),flexDirection="column"})
        local content=ui.node(body,{width=pct(100),gap=px(6),flexDirection="column"})
        return {root=root,tabs=tabs,body=body,content=content,feedback=text(root,"",accent)}
    end
    local pack=section("inventory","LOADOUT",packWidth)
    local loot=section("loot","LOOT",440)
    local picked,rotated,hover
    local grabX,grabY=0,0
    local function info(item) return view.attachments[item.kind] or {} end
    local function find(id)
        if not id then return end
        for _,item in ipairs(view.storage and view.storage.entries or {}) do
            if item.id==id then return item end
        end
    end
    local function reset()
        picked,rotated,hover=nil,false,nil
        input.touch("R")
    end
    local function select(item,x,y)
        picked,rotated=item.id,item.rotated==true
        grabX,grabY=x and x-item.x or 0,y and y-item.y or 0
        input.touch("R","Rotate")
    end
    local function dimensions(item,r)
        local size=info(item).size or {1,1}
        if r then return size[2],size[1] end
        return size[1],size[2]
    end
    local function move(where,x,y)
        local item=find(picked)
        if item then request("move",{itemId=item.id,slot=where,x=x,y=y,rotated=rotated}) end
    end
    local function rotate()
        if picked then rotated=not rotated end
    end
    local waiting=text(pack.content,"Opening pack…")
    local columns=row(pack.content)
    columns.justifyContent,columns.alignItems,columns.gap="center","start",px(18)
    local worn=ui.node(columns,{flexDirection="column",gap=px(5)})
    local title=row(worn)
    heading(title,"Equipment").flexGrow=1
    local armour=text(title,"",paper,12)
    local equipment=ui.node(worn,{})
    local preview=kit.portrait(equipment,{positionType="absolute",label="Rotate character"})
    local bags=ui.node(columns,{flexDirection="column",gap=px(9)})
    local function storagePanel(parent,name,slot,empty)
        local box=ui.node(parent,{flexDirection="column",gap=px(5)})
        heading(box,name)
        local grid=ui.node(box,{overflow="hidden"})
        local art=ui.node(box,{positionType="absolute",left=px(0),bottom=px(0)})
        return {slot=slot,grid=grid,art=art,tiles={},items={},empty=text(box,empty,paper,13)}
    end
    local pockets=storagePanel(bags,"Pockets","pockets")
    local backpack=storagePanel(bags,"Backpack","pack","Equip a backpack to add space.")
    local stash=storagePanel(columns,"Personal stash","stash","Return to camp to use the stash.")
    pack.actions=row(pack.content)
    local selected=text(pack.actions,"",accent)
    local clear=button(pack.actions,"Clear",reset)
    local turn=button(pack.actions,"Rotate [R]",rotate)
    local equip=button(pack.actions,"Equip",function()
        local item=find(picked)
        if item and info(item).slot then move(info(item).slot,0,0) end
    end)

    local function artwork(parent)
        local box=ui.node(parent,{positionType="absolute",alignItems="center",justifyContent="center",overflow="visible"})
        return {box=box,icon=ui.image(box,{flexShrink=0})}
    end
    local function draw(t,item,x,y,w,h)
        local data=info(item)
        t.box.visible=true
        t.box.left,t.box.top=px(x),px(y)
        t.box.width,t.box.height=px(w),px(h)
        if item.rotated then w,h=h,w end
        local size,angle=iconFrame(data,w,h)
        t.icon.width,t.icon.height=px(size),px(size)
        t.icon.visible=data.model~=nil
        t.icon.image="model_"..(data.model or item.kind)
        t.icon.rotate=angle+(item.rotated and math.pi/2 or 0)
    end
    local function paint(b,item,tooltip)
        local active=item and item.id==picked
        local border=active and 2 or 1
        local colors=item and rarity[info(item).rarity]
        b.backgroundColor=colors and colors[1] or tile
        b.borderColor=active and accent or colors and colors[2] or edge
        b.borderWidth=px(border)
        b.dragId=item and not view.storage.locked and tostring(item.id) or ""
        b.tooltip=tooltip or item and (info(item).name or item.kind) or ""
        b.cursor=b.dragId~="" and "grab" or "pointer"
        return border
    end
    local gears={}
    local function gear(key)
        local box=ui.node(equipment,{positionType="absolute",alignItems="center",flexDirection="column"})
        local b=kit.button(box,{alignItems="center",justifyContent="center"},"slot")
        local empty=ui.image(b,{image=icons[key],color=paper,opacity=0.45,width=pct(64),height=pct(64)})
        local art=artwork(b)
        b.onPress=function()
            for _,it in ipairs(view.storage.entries) do if it.slot==key then select(it) return end end
            move(key,0,0)
        end
        b.onDrop=function(offset)
            if offset.id==tostring(picked) then move(key,0,0) end
        end
        return {box=box,b=b,empty=empty,art=art}
    end
    local function dress(layout,bySlot,width)
        local protection=0
        equipment.width,equipment.height=px(width*5),px(width*5)
        preview.left,preview.top,preview.width,preview.height=px(width+9),px(0),px(width*3-18),px(width*5)
        for _,key in ipairs(layout.slots) do
            if not gears[key] then gears[key]=gear(key) end
            local g,item=gears[key],bySlot[key]
            local label=layout.labels and layout.labels[key] or key
            label=string.upper(string.sub(label,1,1))..string.sub(label,2)
            g.empty.visible,g.art.box.visible=not item,item~=nil
            g.b.label=label..(item and "   "..(info(item).name or item.kind) or "")
            local border=paint(g.b,item,g.b.label)
            local pos=positions[key]
            g.box.left,g.box.top=px(pos[1]*width),px(math.round(pos[2]*width*4/3))
            g.box.width,g.b.width,g.b.height=px(width),px(width),px(width)
            if item then
                draw(g.art,item,0,0,width-2*border,width-2*border)
                protection+=info(item).armor or 0
            end
        end
        armour.text="Armor   "..protection
    end
    -- Rotate the grabbed cell with the item so the preview and drop share an origin.
    local function placement(p,item,x,y)
        local dx,dy=grabX,grabY
        if rotated~=(item.rotated==true) then
            local w,h=dimensions(item,item.rotated)
            if rotated then dx,dy=h-1-dy,dx else dx,dy=dy,w-1-dx end
        end
        x,y=x-dx,y-dy
        local w,h=dimensions(item,rotated)
        local valid=x>=0 and y>=0 and x+w<=p.cols and y+h<=p.rows
        if valid then
            for row=y,y+h-1 do
                for col=x,x+w-1 do
                    local other=p.occupants[row*p.cols+col+1]
                    if other and other.id~=item.id then valid=false end
                end
            end
        end
        return x,y,w,h,valid
    end
    local function bind(t,p,x,y,id)
        local b=t.b
        if hover and hover.tile==t then hover=nil end
        t.id,t.x,t.y=id,x,y
        b.onHover=function(inside)
            if inside then hover={tile=t,panel=p,x=x,y=y}
            elseif hover and hover.tile==t then hover=nil end
        end
        b.onPress=function()
            if id then
                local current=find(id)
                if current then select(current,x,y) end
            else move(p.slot,x,y) end
        end
        b.onDrop=function(offset)
            local item=find(picked)
            if item and offset.id==tostring(picked) then
                local left,top,_,_,valid=placement(p,item,x,y)
                if valid then move(p.slot,left,top) end
            end
        end
    end
    local function grid(p,cols,rows,cell,entries)
        local size=cols*rows
        p.grid.visible,p.art.visible,p.empty.visible=size>0,size>0,size==0
        p.art.width,p.art.height=px(cols*cell),px(rows*cell)
        p.grid.width,p.grid.height=px(cols*cell),px(rows*cell)
        local occupants={}
        p.cols,p.rows,p.occupants=cols,rows,occupants
        local count=0
        for _,item in ipairs(entries) do
            if item.slot==p.slot then
                local w,h=dimensions(item,item.rotated)
                for y=item.y,item.y+h-1 do
                    for x=item.x,item.x+w-1 do occupants[y*cols+x+1]=item end
                end
                count+=1
                if not p.items[count] then p.items[count]=artwork(p.art) end
                draw(p.items[count],item,item.x*cell+1,item.y*cell+1,w*cell-2,h*cell-2)
            end
        end
        for i=count+1,#p.items do p.items[i].box.visible=false end
        local item=find(picked)
        local left,top,dw,dh,valid
        if item and hover and hover.panel==p then
            left,top,dw,dh,valid=placement(p,item,hover.x,hover.y)
        end
        for i=1,size do
            local t=p.tiles[i]
            if not t then
                t={b=kit.button(p.grid,{positionType="absolute"},"slot")}
                p.tiles[i]=t
            end
            local x,y=(i-1)%cols,math.floor((i-1)/cols)
            local owner=occupants[i]
            local id=owner and owner.id
            if t.id~=id or t.x~=x or t.y~=y then bind(t,p,x,y,id) end
            local b=t.b
            b.visible=true
            b.label=owner and (info(owner).name or owner.kind) or (p.slot.." "..(x+1)..", "..(y+1))
            b.left,b.top,b.width,b.height=px(x*cell),px(y*cell),px(cell-1),px(cell-1)
            paint(b,owner)
            if dw and x>=left and y>=top and x<left+dw and y<top+dh then
                b.backgroundColor=valid and "#276b54" or "#7d3935"
            end
        end
        for i=size+1,#p.tiles do
            local t=p.tiles[i]
            if t.x then
                if hover and hover.tile==t then hover=nil end
                t.x=nil t.b.onPress=nil t.b.onDrop=nil t.b.onHover=nil t.b.visible=false
            end
        end
    end
    local function updatePack()
        local layout=view.profile and view.profile.layout
        local store=view.storage
        waiting.visible=not layout or not store or store.id~=0
        columns.visible=not waiting.visible
        pack.actions.visible=columns.visible
        if waiting.visible then return end
        local entries=store.entries or {}
        local bySlot={}
        for _,item in ipairs(entries) do bySlot[item.slot]=item end
        local available=math.min(view.width*0.97,packWidth)-46
        local bag,panel=bySlot[layout.pack_slot],store.panel
        local width=layout.pack_width or 0
        local cols=math.max(width,layout.pockets[1],1)
        local stashCols=panel and panel.width or 0
        local cell=math.min(52,math.floor(available/math.max(cols,stashCols)))
        -- Match the portrait panel to eight grid rows. Wrap columns before cells get too small.
        local both=math.floor((available-18)/(8+cols))
        local all=math.floor((available-36)/(8+cols+stashCols))
        if stashCols>0 and all>=40 then cell=math.min(cell,all)
        elseif both>=40 then cell=math.min(cell,both) end
        dress(layout,bySlot,math.min(83,math.floor(available/5),math.floor(cell*8/5)))
        grid(pockets,layout.pockets[1],layout.pockets[2],cell,entries)
        grid(backpack,width,bag and info(bag).pack_rows or 0,cell,entries)
        grid(stash,stashCols,panel and panel.height or 0,cell,entries)
        local item=find(picked)
        if picked and not item then reset() end
        clear.visible,turn.visible=item~=nil,item~=nil and not view.touch
        equip.visible=item~=nil and info(item).slot~=nil and info(item).slot~=item.slot
        if item then
            local w,h=dimensions(item,rotated)
            selected.text="Selected   "..w.." × "..h
        else
            selected.text=store.locked and "Storage locked"
                or view.touch and "Tap or drag an item"
                or "Select or drag an item   ·   R to rotate   ·   Esc to close"
        end
    end

    local lootTitle=text(loot.tabs,"",accent)
    local lootName=""
    local lootRows={}
    button(loot.tabs,"Take all",function() request("loot",{id="all"}) end)
    button(loot.tabs,"Pack",open)
    local function openLoot(container)
        lootName=container.title or "Container"
        ui.openMenu(loot.root,{"F"})
    end
    local function updateLoot()
        local store=view.storage
        local entries=store and store.external or {}
        lootTitle.text=lootName.."  "..(store and store.seconds or 0).."s"
        for i,it in ipairs(entries) do
            local t=lootRows[i]
            if not t then
                local b=kit.button(loot.content,{height=px(48),padding=px(5),alignItems="center",gap=px(10)},"loot")
                t={b=b,icon=ui.image(b,{width=px(36),height=px(36)}),name=text(b,"")}
                t.name.flexGrow=1
                text(b,"Take",accent)
                lootRows[i]=t
            end
            t.b.visible=true
            local id=tostring(it.id)
            if id~=t.id then
                t.id=id
                t.name.text=it.name or info(it).name or it.kind or id
                t.b.label="Take "..t.name.text
                t.icon.visible=info(it).model~=nil
                t.icon.image="model_"..(info(it).model or "")
                t.b.onPress=function() request("loot",{id=id}) end
            end
        end
        for i=#entries+1,#lootRows do
            local t=lootRows[i]
            if t.id then t.b.onPress=nil t.b.visible=false t.id=nil end
        end
    end
    local function update()
        if view.menu=="inventory" and pack.content.visible then updatePack()
        elseif view.menu=="loot" then updateLoot() end
    end
    return {pack=pack,loot=loot,row=row,button=button,update=update,openLoot=openLoot,
        selected=function() return find(picked) end,reset=reset,rotate=rotate}
end
