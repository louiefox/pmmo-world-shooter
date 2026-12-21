local px,pct=ui.px,ui.percent
local root=ui.node(ui.hud(),{width=pct(100),height=pct(100)})
local function panel(width)
    return ui.node(root,{positionType="absolute",flexDirection="column",width=px(width),padding=px(12),gap=px(5),
        backgroundColor="#0c191bec",borderRadius=px(6)})
end
local function text(parent,size,color)
    return ui.text(parent,{fontSize=size,color=color or "#edf6ef",font="display"})
end
local function bar(parent)
    return ui.meter(parent,{height=px(5),width=pct(100),color="#9ce7bc",backgroundColor="#425351"})
end
local score=panel(440)
score.top=px(14)
local title=text(score,20,"#b6f3cd")
local teams=text(score,15,"#ffce83")
local hint=text(score,14)
local extract=bar(score)
local vitals=panel(222)
vitals.left,vitals.bottom=px(18),px(18)
local health=text(vitals,18)
local hp=bar(vitals)
local gun=panel(264)
gun.right,gun.bottom=px(18),px(18)
local weapon=text(gun,14)
local ammo=text(gun,24)
local rounds=bar(gun)
local optic=text(gun,13)
local point=ui.node(root,{positionType="absolute",left=pct(50),top=pct(50)})
local aim=ui.text(point,{positionType="absolute",left=px(-8),top=px(-16),fontSize=26})
local hit=ui.text(point,{positionType="absolute",left=px(-10),top=px(-20),fontSize=32,text="X",visible=false})
local compass=ui.text(score,{positionType="absolute",right=px(16),top=px(10),text="^",fontSize=25,color="#76fc9b"})
local message=ui.text(root,{positionType="absolute",bottom=px(96),fontSize=17,backgroundColor="#081012ca"})
local prompt=ui.text(root,{positionType="absolute",bottom=px(54),fontSize=16,backgroundColor="#081012ca"})
local untilHit=0
function shared.hit(head,lethal)
    hit.color=lethal and "#ff5747" or head and "#ffd57a" or "#ffffff"
    untilHit=world.time()+(lethal and 0.36 or 0.22)
end
local replay=ui.node(ui.hud(),{positionType="absolute",width=pct(100),bottom=px(30),alignItems="center",flexDirection="column",visible=false})
local versus=text(replay,22)
local timeline=bar(replay)
function shared.replay(killer,victim,progress)
    versus.text=killer.."   /   "..victim
    timeline.value=progress
end

hook.Add("Present","Raid.hud",function()
    local h,d,tool=view.hud,view.data,view.tool
    root.visible=not view.hudHidden and not view.menu
    replay.visible=view.hudHidden==true
    if not root.visible then return end
    local center=view.width/2
    score.left=px(center-220)
    message.left,prompt.left=px(center-110),px(center-110)
    health.text=h.hp<=0 and "ELIMINATED" or h.hp.." / "..h.maxHp
    hp.value,hp.maximum=h.hp,math.max(h.maxHp,1)
    hp.color=h.hp<h.maxHp*0.3 and "#ff5269" or "#9ce7bc"
    aim.text=h.aiming and h.hp>0 and (tool.Camera and "(+)" or "+") or ""
    hit.visible=world.time()<untilHit
    message.text=h.notice or h.reward or h.updated or ""
    prompt.text=h.interaction~="" and "[F]  "..h.interaction or ""
    local a=tool.Magazine
    ammo.text=tool.Reload and "RELOADING" or a and a.rounds.." / "..a.capacity.."   [R]" or ""
    ammo.color=a and a.rounds<=a.capacity/4 and "#ff5269" or "#ffffff"
    rounds.visible=a~=nil
    if a then rounds.value,rounds.maximum=a.rounds,math.max(1,a.capacity) end
    optic.text=tool.Rail and (tool.Optic and "[H] Stow scope" or "[H] Fit scope") or ""
    local kind=view.equipped[view.activeSlot]
    weapon.text=kind and (view.attachments[kind] and view.attachments[kind].name or kind) or "[Tab] Loadout"
    local heading,detail="BASE CAMP","Gunfight left   /   Raid ahead   /   Tab for stash"
    teams.visible=d.game~=nil
    teams.text="BLUE   "..(d.blue or 0).."   /   "..(d.blueAlive or 0).." alive      ORANGE   "..(d.orange or 0).."   /   "..(d.orangeAlive or 0).." alive"
    extract.visible=d.progress~=nil
    extract.value=d.progress or 0
    compass.visible=false
    if d.game=="gate" then
        heading="GUNFIGHT   /   BEST OF "..shared.ROUNDS
        detail=d.round and "Round "..d.round.." in progress" or d.open and "Close inventory to join"
            or (d.team or "[B] Blue    [O] Orange").."    "..(d.seconds and "Starting in "..d.seconds.." s" or "Waiting for opponent")
    elseif d.game then
        heading="ROUND "..d.round.." / "..shared.ROUNDS.."    "..d.team.."    "..(d.seconds or 0).."s"
        detail=d.status.."   /   "..(d.game=="break" and "Next  "..d.nextWeapon or d.game=="result" and "To camp" or "Time limit counts lives, then HP")
    elseif d.lost then heading,detail="RAID LOST","Returning to base camp"
    elseif d.waiting then heading,detail="DEPLOYMENT","Close inventory to deploy"
    elseif d.deployed then
        heading,detail="PINE RIDGE   /   PvPvE","Searching for extraction"
        if d.remaining then heading,detail="EXTRACTING   "..d.remaining.." s","Stay inside the green lines with inventory closed"
        elseif d.distance then
            compass.visible=true
            compass.rotate=math.atan2(d.dx,-d.dz)+view.yaw
            detail="Extract   "..d.distance.." m    /    Hold for "..shared.HOLD.." s"
        end
    elseif d.queued then detail="Gunfight   "..d.queued.." queued" end
    title.text,hint.text=heading,detail
end)
ui.overlay()
