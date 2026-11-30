-- Disposable physical rigs, isolated from player profiles. Run in Play Server.
assert(game:GetService("RunService"):IsStudio())
local Physics=require(game.ServerScriptService.Continuous.Physics)
local Hazard=require(game.ServerScriptService.ParallaxHazardService)
local Run=game:GetService("RunService")
local Q={results={}};_G.HazardPhysicalQA=Q
task.spawn(function()
    local ok,issue=xpcall(function()
        for i,frame in {CFrame.identity,CFrame.Angles(-math.pi/2,0,0),CFrame.Angles(0,0,math.pi),CFrame.Angles(.63,.4,.82)} do
            local folder=Instance.new("Folder");folder.Name="HazardPhysicalQA";folder.Parent=workspace
            local pose=CFrame.new(2000+i*80,200,0)*frame
            local box=Instance.new("Part");box.Name="TestHazard";box.Size=Vector3.new(20,.32,8)
            box.Anchored=true;box.CanCollide=false;box.CFrame=pose;box:SetAttribute("ParallaxHazard",true);box.Parent=folder
            local rig=Instance.new("Model");rig.Name="GravityTestRig"
            local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Size=Vector3.new(2,2,1)
            root.CFrame=pose*CFrame.new(0,12,0);root.Parent=rig
            local humanoid=Instance.new("Humanoid");humanoid.RequiresNeck=false;humanoid.HipHeight=2;humanoid.Parent=rig
            rig.PrimaryPart=root;rig.Parent=folder
            local physics=Physics.new(rig);physics.frame=frame;physics.target=frame
            local stage={hazards=Hazard.compile(folder)};local data={};local hit
            local start=root.Position
            local connection=Run.PreSimulation:Connect(function(dt)
                if humanoid.Health>0 then
                    physics:step(dt,Vector3.zero,false,os.clock(),16,1)
                    hit=Hazard.step(data,stage,physics.base) or hit
                end
            end)
            local deadline=os.clock()+3
            repeat task.wait(.03) until humanoid.Health<=0 or os.clock()>deadline
            connection:Disconnect()
            local passed=humanoid.Health==0 and hit==box
            table.insert(Q.results,{orientation=i,passed=passed,travel=(root.Position-start):Dot(-frame.UpVector),hazard=root:GetAttribute("ParallaxLastHazard")})
            physics:destroy();folder:Destroy()
            assert(passed,"Physical hazard frame "..i)
        end
    end,debug.traceback)
    Q.ok=ok;Q.error=not ok and issue or nil;Q.done=true
end)
return "Four-frame physical hazard probes started"
