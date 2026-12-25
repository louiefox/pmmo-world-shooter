local px,pct=ui.px,ui.percent
local style=shared.design
local kit,c,row=style.kit,style.colors,style.row
local root=ui.node(ui.hud(),{width=pct(100),height=pct(100)})
local function plate(width)
    return kit.node(root,{
        positionType="absolute",bottom=px(16),width=px(width),flexDirection="column",
        paddingX=px(14),paddingY=px(10),gap=px(7),
    },"plate")
end
local vitals=plate(230)
vitals.left=px(16)
local health=row(vitals,8)
local cross=style.icon(health,"medic",19,c.signal)
local life=kit.text(health,{},"number")
local maxLife=kit.text(health,{color=c.muted})
local hp=kit.meter(vitals,{width=pct(100),height=px(8),segments=10,segmentGap=px(2),label="Health"})
local armour=row(vitals,8)
armour.flexWrap="wrap"
local pieces={}
for _,part in ipairs({{"helmet","HEAD"},{"armor","VEST"},{"shoulders","ARMS"},{"thighs","THIGHS"}}) do
    pieces[part[1]]=kit.text(armour,{text=part[2],fontSize=10,letterSpacing=px(0.4)},"caption")
end

local gun=plate(252)
gun.right=px(16)
local magazine=row(gun,7)
local rounds=style.icon(magazine,"rounds",20,c.signal)
local ammo=kit.text(magazine,{},"number")
local capacity=kit.text(magazine,{color=c.muted,flexGrow=1})
local reload=row(magazine,6)
style.key(reload,"R")
local reloadText=kit.text(reload,{text="RELOAD"},"caption")
local bar=kit.meter(gun,{width=pct(100),height=px(6),segmentGap=px(2),transition=0.06,label="Magazine"})
local loading=kit.text(gun,{text="RELOADING",color=c.amber},"caption")
local weapons={}
for i,slot in ipairs({"main","sidearm"}) do
    local box=row(gun,8)
    local number,cap=style.key(box,tostring(i))
    local name=kit.text(box,{flexGrow=1})
    local active=ui.node(box,{width=px(6),height=px(6),backgroundColor=c.signal,rotate=math.pi/4})
    weapons[slot]={box=box,number=number,cap=cap,name=name,active=active}
end
local matchWeapon=kit.text(gun,{color=c.signal})
local controls=row(gun,8)
controls.flexWrap="wrap"
local optic=row(controls,5)
style.key(optic,"H")
local scopeAction=kit.text(optic,{fontSize=12,color=c.muted})
local leave=row(controls,5)
style.key(leave,"X")
kit.text(leave,{text="Leave match",fontSize=12,color=c.muted})

local function centered(size)
    return ui.node(root,{positionType="absolute",left=pct(50),top=pct(50),translateX=pct(-50),translateY=pct(-50),
        width=px(size),height=px(size)})
end
local aim=centered(6)
aim.backgroundColor,aim.borderRadius=c.signal,px(3)
aim.borderColor,aim.borderWidth=c.ink,px(1)
local function reticle(size,arms,width)
    local box=centered(size)
    local lines={}
    for i,points in ipairs(arms) do
        lines[i]=ui.shape(box,{shape="line",positionType="absolute",width=pct(100),height=pct(100),
            points=points,strokeWidth=px(width),strokeColor=c.paper})
    end
    return box,lines
end
local scope=reticle(58,{
    {{0,0.5},{0.32,0.5}},{{0.68,0.5},{1,0.5}},{{0.5,0.68},{0.5,1}},
},2)
local hit,hitLines=reticle(32,{
    {{0,0},{0.28,0.28}},{{1,0},{0.72,0.28}},{{0,1},{0.28,0.72}},{{1,1},{0.72,0.72}},
},3)
local untilHit=0
function shared.hit(head,lethal)
    local tint=lethal and c.danger or head and c.amber or c.paper
    for _,line in ipairs(hitLines) do line.strokeColor=tint end
    untilHit=world.time()+(lethal and 0.36 or 0.22)
    ui.animate({target=hit,frames={
        {time=0,props={scale=1.35,opacity=1}},
        {time=0.09,props={scale=1,opacity=1}},
        {time=lethal and 0.36 or 0.22,props={scale=1,opacity=0}},
    }})
end

local alerts=ui.node(root,{positionType="absolute",left=pct(50),translateX=pct(-50),
    flexDirection="column",alignItems="center",gap=px(6)})
local function callout()
    return kit.node(alerts,{maxWidth=pct(100),paddingX=px(12),paddingY=px(7),gap=px(8),alignItems="center"},"plate")
end
local notice=callout()
local message=kit.text(notice,{color=c.signal,textAlign="center"})
local hint=callout()
local use=style.key(hint,"F")
local prompt=kit.text(hint,{})

hook.Add("Present","Raid.hud",function()
    root.visible=not view.hudHidden and not view.menu
    if not root.visible then return end
    local h,d,tool=view.hud,view.data,view.tool
    local narrow=view.width<600
    local inset=narrow and 9 or 16
    local available=(view.width-inset*3)/2
    local touch=view.touch
    -- Thumb controls fill the lower corners, so share the space between them or sit on top of them.
    local gap=touch and view.width-touch.bottomLeft.width-touch.bottomRight.width or 0
    local between=gap>=400
    local above=touch and not between
    local cramped=above and view.height<360
    if touch then
        narrow=true
        available=between and (gap-inset*3)/2 or math.min(available,190)
    end
    vitals.left=px(between and touch.bottomLeft.width+inset or inset)
    gun.right=px(between and touch.bottomRight.width+inset or inset)
    local floor=above and touch.bottomLeft.height
    -- On a narrow screen the panel reaches over the buttons on the right.
    if above and inset+available>view.width-touch.bottomRight.width then
        floor=math.max(floor,touch.bottomRight.height)
    end
    vitals.bottom=px(above and floor+8 or touch and inset or 16)
    gun.bottom=px(above and touch.bottomRight.height+8 or touch and inset or 16)
    gun.maxWidth,vitals.maxWidth=px(available),px(available)
    local corner=cramped and touch.bottomRight.height>200
    if corner then
        -- Extra touch buttons leave no room above them, so use the corner beside the banner.
        gun.bottom,gun.maxWidth=px(view.height-54),px(touch.topLeft.width-inset)
    end
    local both=not d.weapon and view.equipped.main and view.equipped.sidearm
    input.touch("1",both and "Main" or nil)
    input.touch("2",both and "Side" or nil)
    input.touch("H",tool.Rail and "Scope" or nil)
    input.touch("X",d.weapon and "Leave" or nil)
    gun.paddingX,vitals.paddingX=px(narrow and 9 or 14),px(narrow and 9 or 14)
    life.fontSize,ammo.fontSize=narrow and 24 or 32,narrow and 24 or 32
    life.text,maxLife.text=tostring(h.hp),"/ "..h.maxHp
    hp.value,hp.maximum=h.hp,math.max(h.maxHp,1)
    local low=h.hp<=h.maxHp*0.3
    local tint=low and c.danger or c.signal
    hp.color,cross.color,life.color=tint,tint,low and c.danger or c.paper
    local worn=false
    for slot,label in pairs(pieces) do
        label.visible=not d.weapon and view.equipped[slot]~=nil
        if label.visible then worn=true end
    end
    armour.visible=worn
    aim.visible=h.aiming==true and h.hp>0
    scope.visible=tool.Camera~=nil and h.hp>0
    hit.visible=world.time()<untilHit

    local mag=tool.Magazine
    magazine.visible,bar.visible=mag~=nil,mag~=nil and not cramped
    loading.visible=mag~=nil and tool.Reload~=nil
    if mag then
        local ammoColor=tool.Reload and c.amber or mag.rounds<=mag.capacity/4 and c.danger or c.signal
        ammo.text,capacity.text=tostring(mag.rounds),"/ "..mag.capacity
        ammo.color,rounds.color,bar.color=ammoColor,ammoColor,ammoColor
        reload.visible=not tool.Reload and not touch
        reloadText.visible=not narrow
        rounds.visible=view.width>=400 and not corner
        bar.value,bar.maximum=mag.rounds,math.max(1,mag.capacity)
        bar.segments=math.clamp(mag.capacity,1,narrow and 12 or 36)
    end
    for slot,weapon in pairs(weapons) do
        weapon.box.visible=not d.weapon and (not touch or slot==view.activeSlot and not cramped)
        if weapon.box.visible then
            local info=view.attachments[view.equipped[slot]]
            local active=slot==view.activeSlot
            weapon.active.visible=active
            weapon.cap.visible=not touch
            weapon.name.text=info and info.name or "Empty"
            weapon.name.color=active and c.signal or c.muted
            weapon.number.color=weapon.name.color
        end
    end
    matchWeapon.visible=d.weapon~=nil
    matchWeapon.text=d.weapon or ""
    controls.visible=not touch and (tool.Rail~=nil or d.weapon~=nil)
    optic.visible=tool.Rail~=nil
    scopeAction.text=tool.Optic and "Stow scope" or "Fit scope"
    leave.visible=d.weapon~=nil

    use.text=touch and "Use" or "F"
    local wide=view.width>=850
    local short=not wide and view.height<520
    alerts.left,alerts.translateX=short and px(inset) or pct(50),short and px(0) or pct(-50)
    alerts.alignItems=short and "start" or "center"
    alerts.width=px(wide and math.min(430,view.width-550) or short and available or view.width-2*inset)
    alerts.bottom=px(wide and 26 or short and 128 or 184)
    if touch then
        -- A short screen has no room above the panels, but leaves the gap between the thumbs free.
        local low=above and gap>=150
        alerts.alignItems,alerts.translateX="center",pct(-50)
        alerts.left=gap>=150 and px(touch.bottomLeft.width+gap/2) or pct(50)
        alerts.width=px(gap>=150 and gap-inset*2 or view.width-inset*2)
        local rise=touch.bottomRight.height+96
        -- Keep the middle of the screen clear for aiming.
        if rise>view.height/2-60 then rise=view.height/2+20 end
        alerts.bottom=px(low and inset or between and 92 or rise)
    end
    message.text=h.notice or h.reward or h.updated or ""
    notice.visible=message.text~=""
    hint.visible=h.interaction~=nil and h.interaction~=""
    if hint.visible then prompt.text=h.interaction end
end)
