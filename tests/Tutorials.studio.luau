-- Installed-module contracts. Run on Studio Server during a memory-profile Play.
-- UI-controller fixtures supplement, never substitute for the native-input playthrough.
assert(game:GetService("RunService"):IsStudio())
local function fresh(module)
    local copy=module:Clone();copy.Parent=module.Parent
    local ok,value=pcall(require,copy);copy:Destroy();assert(ok,value);return value
end
local Progress=fresh(game.ServerScriptService.ParallaxProgression)
local levels=fresh(game.ReplicatedStorage.ParallaxLevelRegistry)
assert(#levels==8 and not levels[4].placeholder and levels[4].id==4)
local old={version=2,highestUnlocked=16,completed={["1"]=true,["2"]=true,["4"]=true,["16"]=true},
    tutorials={["1"]=true,["3"]=false,["5"]=true},rewards={gleams=99},custom="preserved"}
local p=Progress.read(old)
assert(Progress.resolve(p,levels)==8,"Historical highest unlock must remain compatible")
assert(p.tutorials[1] and not p.tutorials[3] and not p.tutorials[5])
p.tutorials[2]=true
local record=Progress.merge(old,p,levels)
assert(record.tutorials["1"] and record.tutorials["2"])
assert(record.completed["16"] and record.completed["4"] and not record.completed["3"])
assert(record.rewards.gleams==99 and record.custom=="preserved" and record.highestUnlocked==16)
local reconnect=Progress.read(record)
assert(reconnect.tutorials[1] and reconnect.tutorials[2],"Status lost on serialization/reconnect")
reconnect.completed[3]=true
local last,all=Progress.resolve(reconnect,levels)
assert(last==8 and not all and reconnect.completed[4],"New level must not erase saved completions")
reconnect.completed[5]=true
last,all=Progress.resolve(reconnect,levels)
assert(last==8 and not all,"New levels must remain available after Level5")
reconnect.completed[6]=true
last,all=Progress.resolve(reconnect,levels)
assert(last==8 and not all,"New levels must remain available after Level6")
reconnect.completed[7]=true
last,all=Progress.resolve(reconnect,levels)
assert(last==8 and not all,"Level8 must remain available after Level7")
reconnect.completed[8]=true
last,all=Progress.resolve(reconnect,levels)
assert(last==8 and all,"Latest completion must resolve normally")
local clean=Progress.read({version=2,highestUnlocked=3,completed={["1"]=true,["2"]=true}})
local wallet={skips=1}
local skipRecord=Progress.merge(nil,clean,levels)
assert(Progress.spendSkip(skipRecord,wallet,levels,3) and wallet.skips==0)
assert(not Progress.read(skipRecord).completed[3] and Progress.read(skipRecord).skipped[3])
local template=game.ServerStorage.ParallaxStages.Stage4
assert(not template:GetAttribute("ParallaxPlaceholder") and template:GetAttribute("BuildId")=="PP-LV04-BUILD-001")
assert(template.DestinationTerrace.CanCollide and template.GoalPad.CanTouch and not template.GoalPad.CanCollide)
assert(template.GoalPad.Position.Y > template.FallZone.Position.Y)

-- Unguided gamepad motion keeps its existing subpixel response at high frame rates.
local Navigator=fresh(game.ReplicatedStorage.Continuous.Navigator)
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local state={enabled=true,context="pad",profile=levels[1]}
local nav=setmetatable({getState=function() return state end,frame=CFrame.identity,target=CFrame.identity,
    start={context="pad",profile=levels[1],sensitivity=1},stick=Vector2.new(.2,0),freeGrab=false,
    renderer={paint=function() end},sentAt=math.huge}, {__index=Navigator})
nav:tick(1/240)
assert(O.angle(nav.target,CFrame.identity)>0,"Unguided slow gamepad motion was filtered out")
assert(O.angle(nav.target,Camera.drag(CFrame.identity,levels[1],Vector2.zero,Vector2.new(.2,0)*(2.8/240),false,1))<1e-5)

-- Guided rim input is an observer of the production mapping, including radial travel.
local path={Vector2.new(.85,0),Vector2.new(.7,.45),Vector2.new(.2,.9),Vector2.new(-.5,.7)}
local function rimTrial(guide)
    local n=setmetatable({start={profile=levels[3],sensitivity=.7},guide=guide,
        previous=path[1],target=CFrame.identity,freeGrab=true,gestureTravel=0}, {__index=Navigator})
    for i=2,#path do n:drag(path[i]) end
    return n.target,n.gestureTravel
end
local guided,travel=rimTrial("rim")
local normal=rimTrial(nil)
assert(O.angle(guided,normal)<1e-6 and travel>.16,"Tutorial distorted clockwise rim input")

local Controller=fresh(game.ReplicatedStorage.ParallaxTutorial)
local function harness(stage)
    local folder=Instance.new("Folder")
    local gui=Instance.new("ScreenGui");gui.Parent=folder
    local top=Instance.new("ScreenGui");top.Parent=folder
    local root=Instance.new("Part");root.Parent=folder
    local human=Instance.new("Humanoid");human.Parent=folder
    local c={stage=stage,character=folder,root=root,humanoid=human,epoch="a",up=Vector3.yAxis,
        blocked=false,finished=false,width=828,motion=false}
    local function object(class,parent,name,size,position)
        local o=Instance.new(class);o.Name,o.Size,o.Position=name,size,position;o.Parent=parent;return o
    end
    local ui={
        frame=function(parent,name,size,position) return object("Frame",parent,name,size,position) end,
        label=function(parent,name,text,size,position) local o=object("TextLabel",parent,name,size,position);o.Text=text;return o end,
        button=function(parent,name,text,size,position) local o=object("TextButton",parent,name,size,position);o.Text=text;return o end,
        rounded=function() end,
    }
    local done,cancels={},0
    local tour=Controller.new(gui,top,ui,{},function() return c end,
        function(id) done[id]=(done[id] or 0)+1 end,function() cancels+=1 end)
    return tour,c,done,function() gui:Destroy();folder:Destroy() end
end
local tour,c,done,cleanup=harness(1)
tour:arrive(1,{[1]=true},{})
assert(not tour:gestureMode(),"Completed level auto-replayed")
tour:start(1,true);c.finished=true;tour:tick()
assert(tour:gestureMode()=="horizontal","Manual replay on a completed attempt was rejected")
tour:finish(true);tour:finish(true)
assert(done[1]==1 and not tour:gestureMode(),"Duplicate dismissal or retained restrictions")
cleanup()

tour,c,done,cleanup=harness(2)
tour:arrive(2,{},reconnect.tutorials)
assert(not tour:gestureMode(),"Returning player's dismissed tutorial auto-replayed")
tour:start(2,true);tour:tick()
assert(tour:gestureMode()=="vertical")
for _=1,20 do c.root.Position+=Vector3.xAxis*.8;tour:tick() end
assert(tour.root:GetAttribute("Step")==1,"Passive motion advanced the walking lesson")
c.blocked=true;tour:tick();assert(not tour:gestureMode(),"Menu/Watch/Drive restriction leaked")
c.blocked=false;tour:tick();assert(tour:gestureMode()=="vertical")
tour:advance();c.epoch="respawn";tour:tick()
assert(tour.root:GetAttribute("Step")==1,"Recovery retained a stale step")
-- New exploration is a released horizontal action, distinct from upward gravity.
tour:advance();tour:advance()
assert(tour:gestureMode()=="horizontal")
tour:gesture("vertical",1,1)
assert(tour.index==3,"Vertical input bypassed horizontal exploration")
tour:gesture("horizontal",.05,-1)
assert(tour.index==4,"Leftward released exploration rejected")
tour.index=3;tour:gesture("horizontal",.05,1)
assert(tour.index==4,"Rightward released exploration rejected")
tour:finish(true);tour:arrive(2,{},{})
assert(not tour:gestureMode() and done[2]==1,"Repeated intrusively in the same visit")
cleanup()

tour,c,done,cleanup=harness(3)
tour:arrive(3,{},{});tour:tick()
assert(tour:gestureMode()=="rim" and tour.root:GetAttribute("Stage")==3)
tour:gesture("vertical",2);tour:tick()
assert(tour.root:GetAttribute("Step")==1,"Unrelated gesture advanced the roll lesson")
cleanup()

tour,c,done,cleanup=harness(4)
tour:arrive(4,{},{});tour:tick()
assert(not tour.active and not tour:gestureMode(),"Retired welcome tour appeared in Level 4")
tour:start(4,true)
assert(not tour.active and not done[4] and not tour.skip.Visible)
task.wait(.35) -- Card exit is visual only; restrictions/status clear immediately.
assert(not tour.root.Visible)
assert(c.stage==4 and not c.finished,"Tutorial changed puzzle completion")
cleanup()
return {checks={"additive status serialization and returning eligibility","reserved save preservation",
    "normal Level 3 successor and skip rules","playable Level 4 geometry",
    "completed-level manual replay","idempotent dismissal","menu/Watch/Drive suspension",
    "recovery epoch reset","Level 3 rim configuration","Level 4 has no tutorial"}}
