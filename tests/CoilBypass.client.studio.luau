-- Requires the live CoilTraversal client harness. Attempts real unaligned jumps
-- and, if all gaps are crossed, the goal. No teleport or injected route evidence.
return function(h,id,key)
    h.measure={level=id,coil=key,realPhysics=true,probe="unaligned gaps",gaps={}}
    local ok,issue=xpcall(function()
        h:select(id);h:equip(key)
        assert(not h.snap.active[1])
        local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
        local origin=id==1 and h.room.AlignmentRoute.AlignmentDeck.Position or h.room.StartTerrace.Position
        local offset=id==1 and 0 or (id==4 and 48 or 76)
        local function z() return basis:VectorToObjectSpace(h.root.Position-origin).Z-offset end
        local function point(x,y,targetZ) return origin+basis:VectorToWorldSpace(Vector3.new(x,y,targetZ+offset)) end
        local centers=id==1 and {0} or (id==4 and {-32,0,32} or {-62,-34})
        local landings=id==1 and {h.room.FarFragment} or (id==4 and {h.room.FirstWalkway,h.room.SecondWalkway,h.room.DestinationTerrace} or {h.room.MiddleFragment,h.room.EntranceLanding})
        for index,center in centers do
            h:walk(point(0,3,center-15),Vector3.yAxis);h:settle()
            local jumped,peak=false,0
            local originY=h.root.Position.Y
            local deadline=os.clock()+3
            while os.clock()<deadline do
                assert(h.snap.epoch==h.epoch,"Attempt recovered")
                local position=z()
                if position>=center+9 then break end
                if not jumped and position>=center-12 then
                    game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("MoveJump")
                    jumped=true
                end
                local forward=require(game.ReplicatedStorage.Continuous.Camera).direction(h.snap.frame,require(game.ReplicatedStorage.ParallaxLevelRegistry)[id],Vector2.new(0,1),Vector3.yAxis)
                local world=basis:VectorToWorldSpace(Vector3.zAxis)
                game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("GravityMove",Vector3.new(world:Dot(forward:Cross(Vector3.yAxis)),0,world:Dot(forward)))
                peak=math.max(peak,h.root.Position.Y-originY)
                if h.root.Position.Y<originY-8 then break end
                task.wait(.045)
            end
            game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("StopMotion")
            task.wait(.7)
            local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={landings[index]}
            local hit=workspace:Raycast(h.root.Position,-Vector3.yAxis*6,params)
            local landed=hit~=nil and h.snap.epoch==h.epoch and game.Players.LocalPlayer.Character.Humanoid.Health>0
            table.insert(h.measure.gaps,{center=center,landed=landed,z=z(),peak=peak})
            if not landed then
                h:wait("fall recovery",function() return h.snap.epoch~=h.epoch or game.Players.LocalPlayer.Character.HumanoidRootPart~=h.root end,6)
                task.wait(.6)
            end
            assert(landed,"Could not land beyond unaligned gap "..index)
            assert(not h.snap.active[1],"Probe accidentally aligned bridge")
        end
        h.measure.allGaps=true
        if id==1 then h:walk(h.room.GoalPad.Position,Vector3.yAxis)
        else
            h:walk(point(0,2,id==4 and 55 or -5),Vector3.yAxis)
            h:rotate(CFrame.Angles(0,math.rad(30),0))
            local up=basis:VectorToWorldSpace(-Vector3.zAxis)
            h:rotate(CFrame.fromAxisAngle(Vector3.yAxis:Cross(up).Unit,math.pi/2)*h.snap.frame);h:settle()
            if id==4 then h:walk(h.room.GoalPad.Position,up)
            else
                h:walk(point(0,20,-5),up);task.wait(1)
                h:rotate(CFrame.Angles(0,math.rad(30),0));h:settle()
                for _,p in {Vector3.new(0,16,13),Vector3.new(23,16,14),Vector3.new(24,16,36),Vector3.new(0,16,36),Vector3.new(0,16,56)} do h:walk(point(p.X,p.Y,p.Z),Vector3.yAxis) end
            end
        end
        task.wait(.6);game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("Sync");task.wait(.2)
        h.measure.goalReached=true;h.measure.cleared=h.state.completed
    end,debug.traceback)
    game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("StopMotion")
    h.measure.finishedProbe,h.measure.issue=ok,not ok and issue or nil
    return h.measure
end
