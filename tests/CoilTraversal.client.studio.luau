-- Studio Client harness. Exercises real production remotes/physics, never sets
-- character CFrames, velocities, gravity, support evidence or completion flags.
-- Setup: memory-only Explore + ParallaxTestGleams=50000 before Play.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local H={results={},links={}}
table.insert(H.links,remotes.SphereState.OnClientEvent:Connect(function(s) H.snap=s end))
table.insert(H.links,remotes.State.OnClientEvent:Connect(function(s) H.state=s end))
table.insert(H.links,remotes.Operations.OnClientEvent:Connect(function(event,s) if event=="State" then H.ops=s end end))
function H:wait(label,fn,seconds)
    local untilTime=os.clock()+(seconds or 5)
    repeat if fn() then return end;task.wait() until os.clock()>untilTime
    error(label.." timed out")
end
function H:sync()
    remotes.Action:FireServer("Sync");remotes.Operations:FireServer("Open")
    self:wait("state",function() return self.snap and self.state and self.ops end)
end
function H:buyTrials()
    self:sync()
    for _,key in {"Speed","Jump","Dual"} do
        if (self.ops.trial[key] or 0)>workspace:GetServerTimeNow()+60 then continue end
        task.wait(.35)
        remotes.Operations:FireServer("BuyGleamsItem","trial."..key:lower())
        self:wait("trial purchase "..key,function() return (self.ops.trial[key] or 0)>workspace:GetServerTimeNow() end)
    end
    return {gleams=self.ops.gleams,trials=self.ops.trial}
end
function H:select(id)
    self:sync()
    local oldEpoch=self.snap.epoch
    task.wait(.6)
    if self.state.stage==id then remotes.Action:FireServer("ReturnToStart") else remotes.Action:FireServer("SelectLevel",id) end
    self:wait("level entry",function() return self.snap.stage==id and self.state.stage==id and self.snap.epoch~=oldEpoch and not self.state.completed end)
    self.level,self.epoch=id,self.snap.epoch
    self.room=workspace.ParallaxRooms:WaitForChild("SharedStage"..id)
    self.root=player.Character:WaitForChild("HumanoidRootPart")
    self:wait("spawn support",function() return self.root.AssemblyLinearVelocity.Magnitude<.5 end)
    task.wait(.25)
end
function H:equip(key)
    task.wait(.35)
    remotes.Operations:FireServer("EquipCoil",key)
    self:wait("equip "..key,function() return player.Character:FindFirstChild(key.." Coil")~=nil end)
    self:wait("equipped movement properties",function()
        return player.Character:FindFirstChild(key.." Coil")~=nil
            and player.Character.Humanoid.WalkSpeed==(key=="Jump" and 16 or 24)
            and player.Character.Humanoid.JumpPower==(key=="Speed" and 50 or 60)
    end,3)
end
function H:packet(action,frame,delay)
    local sequence=self.snap.sequence+1
    remotes.Action:FireServer("Sphere",{action=action,frame=frame,epoch=self.epoch,sequence=sequence})
    self:wait("sphere "..action,function() return self.snap.sequence>=sequence or self.snap.epoch~=self.epoch end,2)
    assert(self.snap.epoch==self.epoch and not self.snap.rejected,"Rejected sphere packet")
    task.wait(delay or .075)
end
function H:rotate(target,air)
    if not air then task.wait(.4) end
    local from=self.snap.frame
    local origin=self.root.Position
    self:packet("Begin",from,air and .015 or nil)
    if air then origin=self.root.Position end -- Exclude momentum before server acknowledgement.
    for i=1,(air and 3 or 6) do self:packet("Update",from:Lerp(target,i/(air and 3 or 6)):Orthonormalize(),air and .015 or nil) end
    local drift=(self.root.Position-origin).Magnitude
    if air then
        -- Measure the acknowledged suspension, not travel before Begin arrived.
        assert(drift<6,"Air hold exceeded displacement bound")
        self.measure.airHoldTravel=drift
    else assert(drift<.7,"Grounded hold drift") end
    self:packet("End",target,air and .015 or nil)
    self:wait("released gravity",function() return self.root:GetAttribute("ParallaxContinuousUp"):Dot(target.UpVector)>.999 end)
    if not air then self.measure.maxHoldDrift=math.max(self.measure.maxHoldDrift or 0,drift) end
end
function H:settle(label)
    self:wait(label or "landing",function() return self.root.AssemblyLinearVelocity.Magnitude<.7 end,5)
    assert(player.Character.Humanoid.Health>0 and self.snap.epoch==self.epoch,"Died or recovered")
    task.wait(.3)
end
function H:jump(up,label)
    remotes.Action:FireServer("StopMotion");self:settle("before jump")
    local origin=self.root.Position
    local peak,launched=0,false
    remotes.Action:FireServer("MoveJump")
    local deadline=os.clock()+2
    repeat
        assert(player.Character.Humanoid.Health>0 and self.snap.epoch==self.epoch,"Jump lost attempt")
        peak=math.max(peak,(self.root.Position-origin):Dot(up))
        if self.root.AssemblyLinearVelocity:Dot(up)>10 then launched=true end
        if launched and os.clock()>deadline-1 and self.root.AssemblyLinearVelocity.Magnitude<.7 then break end
        task.wait()
    until os.clock()>deadline
    assert(launched and peak>3,"Jump did not launch")
    self:settle("jump landing")
    self.measure[label or "floorJump"]=math.round(peak*1000)/1000
end
function H:midair(up)
    self:settle()
    local from=self.snap.frame
    remotes.Action:FireServer("MoveJump")
    self:wait("observed airborne jump",function() return self.root.AssemblyLinearVelocity:Dot(up)>5 end,0.7)
    local axis=math.abs(up:Dot(Vector3.zAxis))<.9 and Vector3.zAxis or Vector3.xAxis
    self:rotate(CFrame.fromAxisAngle(axis,.18)*from,true)
    self:settle("midair rotation landing")
    self:rotate(from);self:settle("restored gravity landing")
    self.measure.midairGravity=true
end
function H:walk(target,up)
    local deadline=os.clock()+12
    repeat
        assert(player.Character.Humanoid.Health>0 and player.Character.HumanoidRootPart==self.root and self.snap.epoch==self.epoch,"Walking lost attempt")
        if self.state.completed then break end
        local delta=target-self.root.Position;delta-=up*delta:Dot(up)
        if delta.Magnitude<.45 then break end
        local move=delta.Unit*math.min(1,delta.Magnitude/4)
        local forward=Camera.direction(self.snap.frame,levels[self.level],Vector2.new(0,1),up)
        remotes.Action:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(up)),0,move:Dot(forward)))
        local velocity=self.root.AssemblyLinearVelocity;velocity-=up*velocity:Dot(up)
        self.measure.maxPlanarSpeed=math.max(self.measure.maxPlanarSpeed or 0,velocity.Magnitude)
        task.wait(.065)
    until os.clock()>deadline
    remotes.Action:FireServer("StopMotion")
    local delta=target-self.root.Position;delta-=up*delta:Dot(up)
    assert(delta.Magnitude<1.6 or self.state.completed,"Walk missed target by "..math.round(delta.Magnitude*10)/10)
end
function H:run(id,key)
    self.measure={level=id,coil=key,realPhysics=true}
    local started=os.clock()
    local ok,issue=xpcall(function()
        self:select(id);self:equip(key)
        local room=self.room
        local poses={};for _,v in room:GetDescendants() do if v:IsA("BasePart") then poses[v]=v.CFrame end end
        self:jump(Vector3.yAxis,"floorJump")
        if id==1 then
            self:rotate(CFrame.Angles(0,math.rad(-27),0));assert(self.snap.active[1])
            self:walk(room.NearFragment.Position,Vector3.yAxis)
            self:walk(room.GoalPad.Position,Vector3.yAxis)
        elseif id==2 then
            self:walk(room.RisingWall.Position+Vector3.new(0,-18,-6),Vector3.yAxis);self:settle()
            self:rotate(CFrame.Angles(-math.pi/2,0,0));self:settle("wall landing")
            self:jump(-Vector3.zAxis,"wallJump")
            self:walk(room.GoalPad.Position,-Vector3.zAxis)
        elseif id==3 then
            self:rotate(CFrame.Angles(0,0,math.pi));self:settle("ceiling landing")
            self:jump(-Vector3.yAxis,"ceilingJump");self:midair(-Vector3.yAxis)
            self:rotate(CFrame.Angles(0,0,math.pi/2));self:settle("right wall landing")
            self:jump(-Vector3.xAxis,"wallJump")
            self:walk(room.GoalPad.Position,-Vector3.xAxis)
        else
            self:rotate(CFrame.Angles(0,-math.pi/2,0));assert(self.snap.active[1])
            local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
            local function point(x,y,z)
                return room.StartTerrace.Position+basis:VectorToWorldSpace(Vector3.new(x,y+2,z+(id==4 and 48 or 76)))
            end
            for _,z in (id==4 and {-32,-16,0,16,32,48,55} or {-62,-48,-34,-20,-5}) do
                self:walk(point(0,0,z),Vector3.yAxis)
            end
            self:rotate(CFrame.Angles(0,math.rad(30),0));assert(not self.snap.active[1])
            local up=basis:VectorToWorldSpace(-Vector3.zAxis)
            self:rotate(CFrame.fromAxisAngle(Vector3.yAxis:Cross(up).Unit,math.pi/2)*self.snap.frame)
            self:settle("exterior wall landing");self:jump(up,"wallJump")
            if id==4 then self:walk(room.GoalPad.Position,up)
            else
                self:walk(point(0,18,-5),up);task.wait(1)
                local entered=basis:PointToObjectSpace(self.root.Position-room.StartTerrace.Position)+Vector3.new(0,-2,-76)
                assert(entered.Z>2,"Did not enter elevated recess")
                self:rotate(CFrame.Angles(0,math.rad(30),0));self:settle("interior floor landing")
                for _,v in {Vector3.new(0,14,13),Vector3.new(23,14,14),Vector3.new(24,14,36),Vector3.new(0,14,36),Vector3.new(0,14,56)} do
                    self:walk(point(v.X,v.Y,v.Z),Vector3.yAxis)
                end
            end
        end
        remotes.Action:FireServer("Sync")
        self:wait("server-confirmed clear",function() return self.state.stage==id and self.state.completed end,4)
        self.measure.cleared=true
        for part,cf in poses do assert(part.CFrame==cf,"Geometry changed") end
    end,debug.traceback)
    remotes.Action:FireServer("StopMotion")
    self.measure.ok,self.measure.issue,self.measure.seconds=ok,not ok and issue or nil,math.round((os.clock()-started)*10)/10
    table.insert(self.results,self.measure)
    return self.measure
end
function H:destroy() for _,link in self.links do link:Disconnect() end end
return H
