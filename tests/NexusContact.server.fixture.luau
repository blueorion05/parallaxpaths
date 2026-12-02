-- Append only to the Studio test copy of ParallaxServer. Fixture placement
-- sets up contact cases; seating itself runs through production PreSimulation.
do
    local rpc=Instance.new("RemoteFunction");rpc.Name="NexusContactQA";rpc.Parent=ReplicatedStorage
    local ready={};rpc.OnServerInvoke=function(p)ready[p]=true;return true end
    local function anchors(face)
        local list={}
        for _,a in stages[0].room.Lounges[face.."Lounge"]:GetDescendants()do if a:GetAttribute("NexusSeat")then table.insert(list,a)end end
        table.sort(list,function(a,b)return a.Position.X<b.Position.X or(a.Position.X==b.Position.X and a.Position.Z<b.Position.Z)end)
        return list
    end
    local function setup(p,a,offset,velocity,frame)
        local d=playerStates[p];seating:clear(p);Continuous.release(d,os.clock())
        local phy=d.continuous.physics;local root=phy.base.root
        phy.frame,phy.target=frame,frame;phy.base.up,phy.base.facing=frame.UpVector,frame.LookVector
        d.continuous.protocol.frame=frame;Continuous.reticket(d)
        root.CFrame=CFrame.new(a.SeatingRegion.CFrame:PointToWorldSpace(offset))*frame
        root.AssemblyLinearVelocity=velocity;root.AssemblyAngularVelocity=Vector3.zero
        d.gravityInput,d.jumpUntil=nil,nil;MovementGuard.reset(d,root)
        seating.samples[p]=nil
        return {position=root.Position,up=phy.base.up,velocity=velocity,anchor=a:GetFullName()}
    end
    local isolated
    local probe=Instance.new("BindableFunction");probe.Name="NexusContactProbe";probe.Parent=ServerStorage
    probe.OnInvoke=function(action,args)
        args=args or {};local p=Players:FindFirstChild(args.player or "Player1")
        local d=p and playerStates[p];local c=p and p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
        if action=="ready"then
            local count=0;for player in ready do if player:GetAttribute("ParallaxJoinGateReleased")then count+=1 end end
            return count==2 and stages[0]~=nil
        elseif action=="isolated"then
            isolated=Instance.new("Model");isolated.Name="ContactDirectionFixture";isolated.Parent=stages[0].room
            local a=anchors("Floor")[1]:Clone();a.Parent=isolated
            local delta=CFrame.new(-690,50,20)*a.CFrame:Inverse()
            a.CFrame=delta*a.CFrame;a.SeatingRegion.CFrame=delta*a.SeatingRegion.CFrame
            seating:prepare(stages[0]);return true
        elseif action=="setup"then
            local a=args.face=="Isolated" and isolated.SeatAnchor or anchors(args.face)[args.index or 1]
            local axis=args.axis or Vector3.yAxis
            local half=a.SeatingRegion.Size/2
            local reach=math.abs(axis.X)*half.X+math.abs(axis.Y)*half.Y+math.abs(axis.Z)*half.Z+d.continuous.physics.base.height+.65
            return setup(p,a,axis*reach,-a.CFrame:VectorToWorldSpace(axis)*(args.speed or 40),args.frame or CFrame.identity)
        elseif action=="nearMiss"then
            local a=isolated.SeatAnchor
            return setup(p,a,Vector3.new(7,0,-9),a.CFrame.LookVector*-160,CFrame.identity)
        elseif action=="snapshot"then
            local r=seating.records[p];local count=0;for _ in seating.occupants do count+=1 end
            local continuous=d.continuous;local physical=continuous and continuous.physics
            local body=c and c:FindFirstChild("ParallaxGravityBody")
            return {seated=seating:busy(p),stage=d.stage,up=d.gravityController and d.gravityController.up or Vector3.zero,frame=continuous and continuous.protocol.frame,
                target=physical and physical.target,epoch=continuous and continuous.protocol.epoch,health=c and c.Humanoid.Health or 0,
                collision=body and body.CanCollide or false,anchored=root and root.Anchored,position=root and root.Position,
                anchor=r and r.anchor:GetFullName(),occupants=count,guard=seating.blocked[p]~=nil,
                iq=p.leaderstats.IQ.Value,progress=Progress.merge(nil,d.progress,levels)}
        elseif action=="guard"then
            local seat=d.continuous.physics.seat;seat.exit=root.Position
            local origin=root.CFrame
            local hold;hold=RunService.PostSimulation:Connect(function()if not c.Parent then hold:Disconnect();return end;root.CFrame=origin;root.AssemblyLinearVelocity=Vector3.zero end)
            task.delay(.7,function()hold:Disconnect()end);return true
        elseif action=="leaveRegion"then
            root.CFrame+=Vector3.new(15,0,0);root.AssemblyLinearVelocity=Vector3.zero
            MovementGuard.reset(d,root);seating.samples[p]=nil;return true
        elseif action=="clear"then
            seating:clear(p);return true
        elseif action=="die"then c.Humanoid.Health=0;return true
        elseif action=="pose"then
            seating:clear(p);root.CFrame=args.pose;root.AssemblyLinearVelocity=Vector3.zero
            d.gravityInput,d.jumpUntil=nil,nil;MovementGuard.reset(d,root);return true
        elseif action=="cleanup"then if isolated then isolated:Destroy();if stages[0]then seating:prepare(stages[0])end end;return true
        end
    end
end
