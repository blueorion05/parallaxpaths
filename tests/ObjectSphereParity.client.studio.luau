-- Input adapters and shared rendered geometry, not physical touch/gamepad QA.
local R=game.ReplicatedStorage
local Blue=require(R.Continuous.Navigator)
local Gold=require(R.ParallaxObjectNavigator)
local Legacy=require(R.ParallaxGravityNavigator)
local O=require(R.Continuous.Orientation)
local M=require(R.ParallaxObjectMath)
local profile={radius=80,height=35,yaw=-90}
local gui=Instance.new("ScreenGui");gui.Parent=game.Players.LocalPlayer.PlayerGui
local function label(parent,name,text,size,pos)
    local p=Instance.new("TextLabel");p.Name=name;p.Text=text;p.Size=size;p.Position=pos;p.Parent=parent;return p
end
local made={}
local function new(kind,axes,angles,sensitivity)
    local holder=Instance.new("Frame");holder.Size=UDim2.fromOffset(124,124);holder.Parent=gui
    local state={enabled=true,visible=true,context="QA",profile=profile,sensitivity=sensitivity or 1}
    local messages={}
    local function send(m)table.insert(messages,m)end
    local nav=kind==Blue and Blue.new(holder,label,function()return state end,send,function()end,Legacy)
        or Gold.new(holder,label,function()return state end,send,function()end)
    local snap={epoch="QA",id="QA",sequence=0,axes=axes,angles=angles,frame=M.rotation(angles),holding=false}
    nav:sync(snap);table.insert(made,nav)
    return nav,messages
end
local ok,issue=xpcall(function()
    local axes={yaw={min=-180,max=180}}
    local blue=new(Blue,axes,{pitch=0,yaw=0,roll=0})
    local gold,sent=new(Gold,axes,{pitch=0,yaw=0,roll=0})
    assert(#blue.renderer.model:GetChildren()==#gold.renderer.model:GetChildren())
    assert(blue.renderer.model.PrimaryPart.Color~=gold.renderer.model.PrimaryPart.Color)
    assert(gold.viewport.Parent==nil and gold.grip.BackgroundTransparency==1)
    for _,point in {Vector2.zero,Vector2.new(.76,0)} do
        blue:reset()
        blue:sync({epoch=tostring(point),sequence=0,frame=CFrame.identity})
        gold:sync({epoch=tostring(point),id="QA",sequence=0,axes=axes,angles={pitch=0,yaw=0,roll=0}})
        assert(blue:begin(point) and gold:begin(point))
        blue:drag(point+Vector2.new(.25,0));gold:drag(point+Vector2.new(.25,0))
        for _=1,30 do blue:tick(1/60);gold:tick(1/60) end
        local expected=M.project(blue.frame:Inverse(),{pitch=0,yaw=0,roll=0},axes)
        assert(math.abs(gold.angles.yaw-expected.yaw)<.03,"Horizontal gain/rim projection differs")
        assert(gold.angles.pitch==0 and gold.angles.roll==0)
        assert(gold.grip:GetAttribute("SphereGripMode")== (point.Magnitude>=.7 and "Rim" or "Center"))
        blue:finish(true);gold:finish(true)
    end
    -- Blocked acknowledgement immediately restores the accepted pose and clears capture.
    gold:sync({epoch="blocked",id="QA",sequence=0,axes=axes,angles={pitch=0,yaw=90,roll=0}})
    gold:begin(Vector2.zero);gold:drag(Vector2.new(.4,0));gold:tick(.05)
    gold:sync({epoch="blocked",id="QA",sequence=gold.sequence,holding=false,notice="Blocked",
        axes=axes,angles={pitch=0,yaw=90,roll=0}})
    gold:tick(1/60)
    assert(not gold.start and math.abs(gold.angles.yaw-90)<.001)
    assert(O.angle(M.objectFrame(gold.frame,gold.mapping),M.rotation(gold.session.angles))<.001)
    -- Idle acknowledgements must not intermittently deny a new pointer grab.
    gold:sync({epoch="idle",id="QA",sequence=0,axes=axes,angles={pitch=0,yaw=0,roll=0}})
    gold:sync({epoch="idle",id="QA",sequence=0,axes=axes,angles={pitch=0,yaw=0,roll=0}})
    assert(gold:begin(Vector2.zero))
    gold:drag(Vector2.new(0,.5))
    for _=1,30 do gold:tick(1/60) end
    assert(math.abs(gold.angles.yaw)<.001 and gold.angles.pitch==0 and gold.angles.roll==0)
    gold:finish(true)
    -- Continuous angle projection across Euler singularities, configured axes/limits.
    for _,yaw in {-179,-100,-91,-90,-89,89,90,91,100,179} do
        assert(math.abs(M.project(M.rotation({pitch=0,yaw=yaw,roll=0}),{pitch=0,yaw=yaw,roll=0},axes).yaw-yaw)<.002)
    end
    local all={pitch={min=-45,max=45},yaw={min=-180,max=180},roll={min=-45,max=45}}
    local extra=new(Gold,all,{pitch=0,yaw=0,roll=0},2)
    extra:begin(Vector2.zero);extra:drag(Vector2.new(.25,.2))
    for _=1,30 do extra:tick(1/60) end
    assert(extra.angles.pitch~=0 and extra.angles.yaw~=0 and M.valid(extra.angles,all))
    local limited=new(Gold,{yaw={min=-10,max=10}},{pitch=0,yaw=0,roll=0})
    limited:begin(Vector2.zero);limited:drag(Vector2.new(-8,0))
    for _=1,60 do limited:tick(1/60) end
    assert(math.abs(limited.angles.yaw+10)<.001)
    for _,m in sent do assert(not m.frame and m.angles and M.valid(m.angles,axes)) end
end,debug.traceback)
for _,nav in made do nav.session=nil end
gui:Destroy();assert(ok,issue)
return "PASS: shared 3D geometry, center/rim gain, smoothing, horizontal projection, blocked reconciliation and future axes"
