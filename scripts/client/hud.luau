local px,pct=ui.px,ui.percent
local ink,accent,paper,muted="#0b101ef5","#7eddfc","#f4f8ff","#b9c8de"
local root=ui.node(ui.hud(),{width=pct(100),height=pct(100)})
local function panel(parent,width,stripe)
    local p=ui.node(parent,{positionType="absolute",flexDirection="column",width=px(width),maxWidth=pct(94),
        padding=px(15),gap=px(4),backgroundColor=ink,borderWidth=px(1),borderColor="#405372"})
    ui.node(p,{positionType="absolute",top=px(0),left=px(0),width=px(3),height=pct(100),backgroundColor=stripe or "#ff5269"})
    return p
end
local function text(parent,size,color)
    return ui.text(parent,{fontSize=size,color=color or paper,font=size>=18 and "display" or nil})
end
local function bar(parent)
    return ui.meter(parent,{height=px(8),width=pct(100),color=accent,backgroundColor="#405372"})
end
local score=panel(root,440)
score.left,score.translateX,score.top=pct(50),pct(-50),px(16)
local title=text(score,22)
local teams=ui.node(score,{justifyContent="spaceBetween"})
local blue,clock,orange=text(teams,22,"#54bbff"),text(teams,22),text(teams,22,"#ff8354")
local hint=text(score,13,muted)
local extract=bar(score)
local compass=ui.node(score,{positionType="absolute",right=px(16),top=px(12),width=px(46),height=px(46),
    borderRadius=px(23),borderWidth=px(2),borderColor="#405372"})
ui.node(compass,{positionType="absolute",top=px(4),left=px(20),width=px(2),height=px(10),backgroundColor=paper})
local bearing=ui.node(compass,{positionType="absolute",width=px(8),height=px(8),borderRadius=px(4),backgroundColor="#62f8bd"})
local vitals=panel(root,220)
vitals.left,vitals.bottom,vitals.maxWidth=px(16),px(16),pct(40)
local health=text(vitals,22)
local hp=bar(vitals)
local gun=panel(root,230,accent)
gun.right,gun.bottom,gun.maxWidth=px(16),px(16),pct(48)
local ammo=text(gun,28)
local rounds=bar(gun)
local optic=text(gun,13,muted)
local weapons={main=text(gun,22),sidearm=text(gun,22)}
local armour=text(gun,13,muted)
local function center(size)
    return ui.node(root,{positionType="absolute",left=pct(50),top=pct(50),translateX=pct(-50),translateY=pct(-50),
        width=px(size),height=px(size)})
end
local aim=center(6)
aim.backgroundColor,aim.borderRadius=accent,px(3)
local function reticle(size,thickness,arms)
    local box=center(size)
    local lines={}
    for i=1,arms do
        local vertical=i>2
        local arm=ui.node(box,{positionType="absolute",backgroundColor=accent})
        local mid=px((size-thickness)/2)
        local edge=px((i==1 or i==4) and 0 or size*0.7)
        arm.width,arm.height=vertical and px(thickness) or pct(30),vertical and pct(30) or px(thickness)
        arm.left,arm.top=vertical and mid or edge,vertical and edge or mid
        table.insert(lines,arm)
    end
    return box,lines
end
local scope=reticle(58,2,3)
local hit,hitLines=reticle(36,3,4)
hit.rotate=math.pi/4
local function callout()
    return ui.text(root,{positionType="absolute",left=pct(50),translateX=pct(-50),maxWidth=pct(90),
        fontSize=14,padding=px(10),color=accent,backgroundColor=ink})
end
local message,prompt=callout(),callout()
local untilHit=0
function shared.hit(head,lethal)
    for _,line in ipairs(hitLines) do line.backgroundColor=lethal and "#ff5269" or head and "#ffcd58" or "#ffffff" end
    untilHit=world.time()+(lethal and 0.36 or 0.22)
end
local replay=panel(ui.hud(),440)
replay.left,replay.translateX,replay.bottom=pct(50),pct(-50),px(16)
text(replay,14).text="KILL CAM"
local timeline=bar(replay)
local versus=text(replay,22)
function shared.replay(killer,victim,progress)
    versus.text=killer.."   /   "..victim
    timeline.value=progress
end
hook.Add("Present","Raid.hud",function()
    local h,d,tool=view.hud,view.data,view.tool
    root.visible=not view.hudHidden and not view.menu
    replay.visible=view.hudHidden==true and not view.menu
    if not root.visible then return end
    local narrow=view.width<600
    message.bottom,prompt.bottom=narrow and pct(54) or px(154),narrow and pct(42) or px(105)
    health.text="HP   "..h.hp.." / "..h.maxHp
    hp.value,hp.maximum=h.hp,math.max(h.maxHp,1)
    hp.color=h.hp<h.maxHp*0.3 and "#ff5269" or accent
    aim.visible=h.aiming==true and h.hp>0
    scope.visible=tool.Camera~=nil
    hit.visible=world.time()<untilHit
    message.text=h.notice or h.reward or h.updated or ""
    message.visible=message.text~=""
    prompt.visible=h.interaction~=nil and h.interaction~=""
    if prompt.visible then prompt.text="[F]   "..h.interaction end
    local a=tool.Magazine
    ammo.visible,rounds.visible=a~=nil,a~=nil
    if a then
        ammo.text=tool.Reload and "RELOADING" or a.rounds.." / "..a.capacity.."   [R]"
        ammo.color=a.rounds<=a.capacity/4 and "#ff5269" or paper
        rounds.value,rounds.maximum=a.rounds,math.max(1,a.capacity)
    end
    optic.visible=tool.Rail~=nil
    optic.text=tool.Optic and "[H] Stow scope" or "[H] Fit scope"
    for slot,label in pairs(weapons) do
        local info=view.attachments[view.equipped[slot]]
        label.text=d.weapon and (slot=="main" and d.weapon or "[X] Leave match")
            or (slot=="main" and "1   " or "2   ")..(info and info.name or "Empty")
        label.color=slot==view.activeSlot and accent or paper
        label.fontSize=narrow and 16 or 22
    end
    local worn={}
    for _,pair in ipairs({{"helmet","HEAD"},{"armor","VEST"},{"shoulders","ARMS"},{"thighs","THIGHS"}}) do
        if view.equipped[pair[1]] then table.insert(worn,pair[2]) end
    end
    armour.visible,armour.text=not d.weapon and #worn>0,table.concat(worn,"   ")
    local heading,detail="BASE CAMP","Tab   Gear & stash    /    Gunfight left    /    Raid ahead"
    score.visible=d.game~=nil or d.deployed~=nil
    local gate=d.game=="gate"
    teams.visible=d.game~=nil and not (gate and d.round~=nil)
    blue.text=gate and "[B] BLUE   "..(d.blue or 0) or (d.blue or 0).."   "..(d.blueAlive or 0).." alive"
    orange.text=gate and "[O] ORANGE   "..(d.orange or 0) or (d.orangeAlive or 0).." alive   "..(d.orange or 0)
    clock.text=not gate and d.seconds and d.seconds.."s" or ""
    extract.visible=d.progress~=nil
    extract.value=d.progress or 0
    compass.visible=false
    if d.game=="gate" then
        heading="GUNFIGHT   /   BEST OF "..shared.ROUNDS
        detail=d.round and "Round "..d.round.." in progress" or d.open and "Close inventory to join"
            or (d.team or "[B] Blue    [O] Orange").."    "..(d.seconds and "Starting in "..d.seconds.." s" or "Waiting for opponent")
    elseif d.game then
        heading="ROUND "..d.round.." / "..shared.ROUNDS.."    ".."TEAM "..d.team
        detail=d.status.."   /   "..(d.game=="break" and "Next  "..d.nextWeapon or d.game=="result" and "To camp" or "Time limit counts lives, then HP")
    elseif d.lost then heading,detail="RAID LOST","Returning to base camp"
    elseif d.waiting then heading,detail="DEPLOYMENT","Close inventory to deploy"
    elseif d.deployed then
        heading,detail="PINE RIDGE   /   PvPvE","Searching for extraction"
        if d.remaining then heading,detail="EXTRACTING   "..d.remaining.." s","Stay inside the green lines with inventory closed"
        elseif d.distance then
            compass.visible=true
            local k=17/math.max(1,d.distance)
            local c,s=math.cos(view.yaw),math.sin(view.yaw)
            bearing.left,bearing.top=px(17+k*(d.dx*c-d.dz*s)),px(17+k*(d.dx*s+d.dz*c))
            detail="Extract   "..d.distance.." m    /    Hold for "..shared.HOLD.." s"
        end
    elseif d.queued then detail="Gunfight   "..d.queued.." queued" end
    hint.maxWidth=compass.visible and pct(78) or pct(100)
    title.text,hint.text=heading,detail
end)
ui.overlay({ink=ink,accent=accent,paper=paper,font="display"})
