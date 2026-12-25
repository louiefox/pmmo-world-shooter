local px,pct=ui.px,ui.percent
local c={
    ink="#0a1016",tile="#1d2832",edge="#394956",paper="#f3f8fc",muted="#b1c2cd",
    signal="#d5f566",mint="#"..shared.MINT,blue="#"..shared.BLUE,orange="#"..shared.ORANGE,
    amber="#"..shared.AMBER,danger="#ff6069",track="#35434d",
}
local function gradient(a,b,angle)
    return {kind="linear",angle=angle or math.pi/2,stops={{color=a},{color=b}}}
end

local kit=ui.theme({
    menu={
        backgroundGradient=gradient("#18242f","#0a1016",2.6),backdropColor="#03070ba6",
        borderWidth=px(1),borderColor=c.edge,borderTopColor=c.signal,borderRadius=px(6),
        boxShadow=true,boxShadowY=px(10),boxShadowBlur=px(24),boxShadowColor="#00000077",
    },
    scroll={
        smoothScroll=true,scrollbarWidth=px(4),scrollbarColor="#91a5b3",scrollbarTrackColor=c.ink,
        marginRight=px(-10),paddingRight=px(10),
    },
    button={
        cursor="pointer",backgroundColor=c.tile,hoverColor="#304351",pressedColor="#0d171f",
        borderColor=c.edge,hoverBorderColor=c.signal,borderWidth=px(1),borderRadius=px(4),
        focusColor=c.signal,disabledColor=c.ink,disabledTextColor="#8798a2",alignItems="center",
    },
    text={color=c.paper,fontSize=14,flexShrink=1},
    portrait={borderWidth=px(1),borderColor=c.edge,borderRadius=px(4)},
    meter={color=c.signal,trackColor=c.track,transition=0.16},
},{
    action={paddingX=px(12),paddingY=px(8),transition=0.1},
    slot={borderRadius=px(3),dropColor="#3e6243",dragCursor="grabbing"},
    loot={transition=0.1},
    plate={
        backgroundGradient=gradient("#19252ff5","#0b1017ed",2.4),borderRadius=px(5),
        borderWidth=px(1),borderColor="#536674a6",boxShadow=true,boxShadowY=px(3),
        boxShadowBlur=px(10),boxShadowColor="#04080c66",
    },
    caption={fontSize=11,fontWeight=700,letterSpacing=px(1.4),color=c.muted},
    number={font="display",fontSize=30,lineHeight=1},
    title={font="display",fontSize=20,letterSpacing=px(0.6)},
})
local function row(parent,gap)
    return ui.node(parent,{alignItems="center",gap=px(gap),flexShrink=1})
end
local function icon(parent,name,size,color)
    return ui.image(parent,{image=name,width=px(size),height=px(size),color=color})
end
local function key(parent,caption)
    local box=ui.node(parent,{paddingX=px(6),paddingY=px(2),backgroundColor="#344550",borderRadius=px(3)})
    return kit.text(box,{text=caption,fontSize=12}),box
end
shared.design={kit=kit,colors=c,gradient=gradient,row=row,icon=icon,key=key}
