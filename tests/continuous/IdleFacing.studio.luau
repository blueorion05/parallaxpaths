-- Studio Server physics fixture using the production controller and an avatar clone.
assert(game:GetService("RunService"):IsStudio())
local Run=game:GetService("RunService")
local Physics=require(game.ServerScriptService.Continuous.Physics)
local source=game.Players:GetPlayers()[1].Character
local archivable=source.Archivable;source.Archivable=true
local rig=source:Clone();source.Archivable=archivable
for _,v in rig:GetDescendants() do
    if v:IsA("BaseScript") or v:IsA("Accessory") or v.Name=="ParallaxGravity" or v.Name=="ParallaxGravityBody" then v:Destroy() end
end
local fixture=Instance.new("Folder");fixture.Name="IdleFacingFixture";fixture.Parent=workspace
rig.Parent=fixture
local root=rig.HumanoidRootPart
local p,connection
local results={}
local function waitFor(name,predicate,timeout)
    local deadline=os.clock()+(timeout or 3)
    repeat if predicate() then return end;task.wait() until os.clock()>deadline
    error(name)
end
local ok,issue=xpcall(function()
    for _,case in {{"floor",CFrame.identity},{"wall",CFrame.Angles(0,0,math.pi/2)},
        {"ceiling",CFrame.Angles(0,0,math.pi)},{"diagonal",CFrame.Angles(0,0,.65)}} do
        local frame=case[2];local center=Vector3.new(0,800,0)
        local floor=Instance.new("Part");floor.Anchored=true;floor.Size=Vector3.new(70,2,70)
        floor.CFrame=CFrame.new(center)*frame*CFrame.new(0,-1,0);floor.Parent=fixture
        root.CFrame=CFrame.new(center+frame.UpVector*5)*frame
        root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
        p=Physics.new(rig);p.frame,p.target=frame,frame;p.base.up=frame.UpVector;p.base.facing=frame.LookVector
        local direction,jump=Vector3.zero,false
        connection=Run.PreSimulation:Connect(function(dt) p:step(dt,direction,jump,os.clock(),16);jump=false end)
        waitFor(case[1].." support",function() return p.support==floor end)
        assert(not rig.Humanoid.AutoRotate)
        local orientations=0
        for _,v in rig:GetDescendants() do if v:IsA("AlignOrientation") then orientations+=1 end end
        assert(orientations==1,"Competing orientation controllers")
        for _,d in {frame.RightVector,frame.LookVector,-frame.RightVector} do
            direction=d;task.wait(.25);direction=Vector3.zero;task.wait(.25)
            local heading=p.base.facing
            assert(heading:Dot(d)>.999)
            task.wait(.65)
            assert(p.base.facing:Dot(heading)>.99999 and root.CFrame.LookVector:Dot(heading)>.99,"Idle yaw drift")
        end
        local before=p.base.facing
        jump=true
        waitFor("jump",function() return not p.support and root.AssemblyLinearVelocity:Dot(p.base.up)>5 end)
        waitFor("land",function() return p.support==floor end)
        assert(p.base.facing:Dot(before)>.99999,"Jump reset heading")
        task.wait(.4);assert(p:begin(os.clock()))
        local heldUp=p.base.up
        task.wait(.15);assert(p.base.up:Dot(heldUp)>.9999)
        local target=frame*CFrame.Angles(.2,.4,.15)
        p:finish(target,os.clock());task.wait(.6)
        assert(p.base.up:Dot(target.UpVector)>.9999)
        local heading=p.base.facing;task.wait(.5)
        assert(p.base.facing:Dot(heading)>.9999,"Release left idle yaw")
        assert(math.abs(heading:Dot(p.base.up))<1e-5)
        -- Force the projection singularity with a large simulation step: new
        -- gravity up is the previous facing. The transported heading stays valid.
        p.target=CFrame.fromMatrix(Vector3.zero,p.base.up:Cross(heading).Unit,heading)
        p:step(1,Vector3.zero,false,os.clock(),16)
        assert(p.base.facing.Magnitude==p.base.facing.Magnitude and math.abs(p.base.facing.Magnitude-1)<1e-5)
        assert(math.abs(p.base.facing:Dot(p.base.up))<1e-5,"Degenerate projected heading")
        table.insert(results,case[1]..": three move/idle headings, jump/landing, hold/release, one controller")
        connection:Disconnect();connection=nil;p:destroy();p=nil;floor:Destroy()
    end
end,debug.traceback)
if connection then connection:Disconnect() end
if p then p:destroy() end
fixture:Destroy();assert(ok,issue)
return results
