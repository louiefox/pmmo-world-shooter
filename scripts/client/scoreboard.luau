local px,pct=ui.px,ui.percent
local style=shared.design
local kit,c,row=style.kit,style.colors,style.row
local lastHit=-1
hook.Add("Update","Raid.hit",function()
    local hit=view.hit
    if hit and hit.tick~=lastHit then
        lastHit=hit.tick
        if not view.hudHidden then shared.hit(hit.part=="head",hit.lethal) end
    end
end)

local function banner(width)
    return kit.node(ui.hud(),{
        positionType="absolute",top=px(16),left=pct(50),translateX=pct(-50),width=px(width),maxWidth=pct(94),
    },"plate")
end
local objective=banner(390)
objective.alignItems,objective.padding,objective.gap="center",px(12),px(14)
local emblem=style.icon(objective,"squad",38,c.signal)
local dial=ui.node(objective,{width=px(50),height=px(50),alignItems="center",justifyContent="center"})
local ring=kit.meter(dial,{positionType="absolute",width=pct(100),height=pct(100),label="Extraction",
    direction="clockwise",color=c.mint,strokeWidth=px(4),segmentGap=px(3),segments=shared.HOLD})
local arrow=ui.shape(dial,{shape="polygon",width=px(23),height=px(23),color=c.mint,
    points={{0.5,0},{1,1},{0.5,0.76},{0,1}}})
local timer=kit.text(dial,{fontSize=19,color=c.mint},"number")
local copy=ui.node(objective,{flexDirection="column",flexShrink=1,flexGrow=1,gap=px(3)})
local location=row(copy,8)
local title=kit.text(location,{},"title")
local tag=kit.text(location,{},"caption")
local description=kit.text(copy,{fontSize=13,color=c.muted})
local function mission(d)
    local raid=d.deployed and not d.lost
    local extracting=raid and d.remaining~=nil
    local tint=d.lost and c.danger or raid and c.mint or c.signal
    objective.width=px(raid and not extracting and 298 or 390)
    objective.borderLeftColor,objective.borderLeftWidth=tint,px(3)
    dial.visible=raid and (extracting or d.distance~=nil)
    emblem.visible=not dial.visible
    emblem.image,emblem.color=d.lost and "hazard" or "squad",tint
    local badge=""
    if d.lost then
        title.text,description.text="RAID LOST","Returning to base camp"
    elseif d.waiting then
        title.text,description.text="DEPLOYMENT","Close your inventory to deploy"
    elseif raid then
        timer.visible,arrow.visible=extracting,not extracting
        ring.value=extracting and (d.progress or 0) or 1
        if extracting then
            title.text="EXTRACTING"
            timer.text=d.remaining.."s"
            description.text="Stay inside the green lines with inventory closed"
        else
            title.text,badge="PINE RIDGE","PvPvE"
            if d.distance then
                arrow.rotate=math.atan2(d.dx,-d.dz)+view.yaw
                description.text="Extract  "..d.distance.." m     /     Hold for "..shared.HOLD.." s"
            else
                description.text="Searching for extraction"
            end
        end
    else
        title.text="BASE CAMP"
        badge=d.queued and d.queued.." QUEUED" or ""
        description.text=view.touch and "Gunfight left    /    Raid ahead"
            or view.width<410 and "Tab  Gear & stash\nGunfight left    /    Raid ahead"
            or "Tab  Gear & stash     /     Gunfight left     /     Raid ahead"
    end
    tag.text,tag.color,tag.visible=badge,tint,badge~=""
end

local board=banner(480)
board.flexDirection="column"
local scores=ui.node(board,{alignItems="center"})
local function side(label,color,reverse)
    local panel=ui.node(scores,{flexGrow=1,flexBasis=px(0),minWidth=px(0),gap=px(8),padding=px(10),
        alignItems="center",justifyContent="spaceBetween",flexDirection=reverse and "rowReverse" or "row",
        backgroundGradient=style.gradient(color.."40",color.."06",reverse and -math.pi/2 or math.pi/2),
        borderTopColor=color,borderTopWidth=px(2)})
    local stats=ui.node(panel,{flexDirection="column",gap=px(3),alignItems=reverse and "end" or "start"})
    local team=kit.text(stats,{text=label,color=color},"caption")
    local info=kit.text(stats,{fontSize=12})
    local points=kit.text(panel,{color=color},"number")
    return function(score,alive,gate,selected,small)
        points.text=tostring(score or 0)
        team.letterSpacing=px(small and 0 or 1.4)
        panel.padding,panel.gap=px(small and 6 or 10),px(small and 4 or 8)
        points.fontSize=small and 24 or 32
        info.text=gate and (selected and "Joined" or (view.touch and "" or "["..string.sub(label,1,1).."] ").."Join") or (alive or 0).." alive"
    end
end
local blue=side("BLUE",c.blue,false)
local middle=ui.node(scores,{width=pct(26),alignItems="center",justifyContent="center",gap=px(2),flexDirection="column"})
local round=kit.text(middle,{letterSpacing=px(0.5)},"caption")
local clock=kit.text(middle,{fontSize=24},"number")
local orange=side("ORANGE",c.orange,true)
local status=kit.text(board,{fontSize=13,marginX=px(8),marginY=px(7),textAlign="center"})
local function gunfight(d)
    local gate=d.game=="gate"
    local inProgress=gate and (d.round or 0)>0
    local short=view.touch~=nil and view.height<360
    local small=view.width<450 or short
    status.marginY=px(short and 2 or 7)
    scores.visible=not inProgress
    blue(d.blue,d.blueAlive,gate,d.team=="Blue",small)
    orange(d.orange,d.orangeAlive,gate,d.team=="Orange",small)
    round.text=gate and "BEST OF "..shared.ROUNDS or "RD "..d.round.." / "..shared.ROUNDS
    clock.text=d.seconds and string.format("%d:%02d",math.floor(d.seconds/60),d.seconds%60) or "VS"
    clock.fontSize=small and 19 or 24
    clock.color=d.game=="live" and d.seconds<=10 and c.danger or c.paper
    if gate then
        status.text="GUNFIGHT    /    "..(inProgress and "Round "..d.round.." in progress"
            or d.open and "Close inventory to join" or d.seconds and "Starting in "..d.seconds.." s"
            or d.team and "Waiting for opponent" or "Choose a team")
    else
        local detail=d.game=="break" and "Next up  "..d.nextWeapon
            or d.game=="result" and "Returning to camp" or "Tiebreak  /  Lives, then HP"
        local state=d.status==d.weapon and "" or d.status.."    ·    "
        status.text="Team "..d.team.."    ·    "..state..detail
    end
end

local top={objective,board}
local replay=banner(420)
replay.top,replay.translateY=pct(100),pct(-100)
replay.marginTop=px(-16)
replay.flexDirection,replay.padding,replay.gap="column",px(12),px(9)
local feed=row(replay,10)
ui.node(feed,{width=px(8),height=px(8),backgroundColor=c.danger,borderRadius=pct(50)})
kit.text(feed,{text="KILL CAM",color=c.danger},"caption")
local versus=kit.text(feed,{fontSize=17},"title")
local timeline=kit.meter(replay,{width=pct(100),height=px(4),color=c.danger,label="Replay"})
function shared.replay(killer,victim,progress)
    versus.text=killer.."   /   "..victim
    timeline.value=progress
end
hook.Add("Present","Raid.score",function()
    local d=view.data
    local visible=not view.hudHidden and not view.menu
    -- Fit beside the touch buttons in the top corner, or drop below them.
    local corner=view.touch and view.touch.topLeft
    local room=corner and view.width-2*(corner.width+8) or 0
    for _,frame in ipairs(top) do
        frame.top=px(corner and (room<300 and corner.height+8 or 8) or 16)
        frame.maxWidth=room>=300 and px(room) or pct(94)
    end
    replay.visible=view.hudHidden==true and not view.menu
    objective.visible=visible and not d.game and d.deployed~=nil
    board.visible=visible and d.game~=nil
    if objective.visible then mission(d) end
    if board.visible then gunfight(d) end
    local joining=d.game=="gate" and (d.round or 0)==0
    input.touch("B",joining and "Blue" or nil)
    input.touch("O",joining and "Orange" or nil)
end)
ui.overlay({ink=c.ink,accent=c.signal,paper=c.paper,emblem="squad",font="display"})

ui.surface("noticeboard",function(root,entityId)
    local entity=ecs.find(entityId)
    local title=entity and entity.Sign and entity.Sign.title or "BASE CAMP"
    local duel=title=="GUNFIGHT"
    root.alignItems,root.justifyContent="center","center"
    local sign=ui.node(root,{width=px(948),height=px(212),backgroundColor=c.ink,
        flexDirection="column",alignItems="center",justifyContent="spaceBetween"})
    local function stripe()
        local line=ui.node(sign,{width=pct(100),height=px(10)})
        for _,color in ipairs({c.blue,c.orange}) do
            ui.node(line,{width=pct(50),backgroundColor=duel and color or c.signal})
        end
    end
    stripe()
    local content=row(sign,32)
    style.icon(content,duel and "squad" or "hazard",90,duel and c.paper or c.signal)
    kit.text(content,{text=title,fontSize=114,letterSpacing=px(4)},"title")
    stripe()
end)
