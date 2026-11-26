-- Installed-template checks; no preset view is used by the runtime evaluator.
local shared=game.ReplicatedStorage.Continuous
local Optics=require(shared.Optics)
local Camera=require(shared.Camera)
local Catalogue=require(shared.OpticalCatalogue)
local registry=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local results={}
for _,id in {2,7,10} do
    local room=game.ServerStorage.ParallaxStages["Stage"..id]:Clone()
    local level=registry[id]
    local puzzles=Catalogue.compile(room,level)
    local puzzle=puzzles[#puzzles]
    local position=room.StartPad.Position+Vector3.yAxis*4
    local count,best,bestFrame,preview,hysteresis=0,math.huge,nil,false,false
    local function oracle(pose)
        for _,probe in puzzle.probes do for _,gate in ipairs(puzzle.gates) do
            local a=gate.part.CFrame:PointToObjectSpace(pose.Position)
            local b=gate.part.CFrame:PointToObjectSpace(probe.Position)
            local n,h,v=gate.normal,gate.horizontal,gate.vertical
            local offset=gate.offset or 0
            assert((a[n]-offset)*gate.sign>0.1 and (b[n]-offset)*gate.sign< -0.1,"Wrong side/depth accepted")
            local t=(offset-a[n])/(b[n]-a[n])
            local p=a+(b-a)*t
            assert(t>0 and t<1 and math.abs(p[h])<=gate.halfWidth+1e-4
                and p[v]>=gate.bottom-1e-4 and p[v]<=gate.top+1e-4,"Aperture bypass accepted")
        end end
    end
    local ok,err=xpcall(function()
        -- Full orbit, pitched and rolled views. The physical root may move,
        -- but cannot translate the optical ray origin around a landmark.
        for pitch=-60,60,15 do
            for yaw=0,359,2 do
                local frame=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(yaw))*CFrame.fromAxisAngle(Vector3.xAxis,math.rad(pitch))
                    *CFrame.fromAxisAngle(Vector3.zAxis,if yaw%4==0 then math.pi/4 else 0)
                local pose=Camera.pose(level,room.CameraFocus.Position,position,frame)
                local score,enter=Optics.evaluate(puzzle,pose,level.fov,false)
                local _,retain=Optics.evaluate(puzzle,pose,level.fov,true)
                if score<best then best,bestFrame=score,frame end
                if score>1.35 and score<4 then preview=true end
                if retain and not enter then hysteresis=true end
                if enter then count+=1; oracle(pose) end
            end
            task.wait()
        end
        assert(count>0 and preview,"No intended alignment or graded preview: "..id)
        if not hysteresis then
            for i=0,7199 do
                local frame=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(i*.05))
                local p=Camera.pose(level,room.CameraFocus.Position,position,frame)
                local _,enter=Optics.evaluate(puzzle,p,level.fov,false)
                local _,retain=Optics.evaluate(puzzle,p,level.fov,true)
                if retain and not enter then hysteresis=true; break end
                if i%1000==0 then task.wait() end
            end
        end
        if not hysteresis then
            local g=puzzle.gates[1]
            local normal=g.part.CFrame:VectorToWorldSpace(Vector3[g.normal:lower().."Axis"]*g.sign)
            local arm=Camera.base(level).Position
            local heading=math.atan2(arm.Z,arm.X)-math.atan2(normal.Z,normal.X)
            for i=-900,900 do
                local frame=CFrame.fromAxisAngle(Vector3.yAxis,heading)*CFrame.fromAxisAngle(Vector3.xAxis,math.rad(i*.05))
                local p=Camera.pose(level,room.CameraFocus.Position,position,frame)
                local _,enter=Optics.evaluate(puzzle,p,level.fov,false)
                local _,retain=Optics.evaluate(puzzle,p,level.fov,true)
                if retain and not enter then hysteresis=true; break end
            end
        end
        assert(hysteresis,"No safe enter/retain band: "..id)
        local pose=Camera.pose(level,room.CameraFocus.Position,position,bestFrame)
        assert(select(2,Optics.evaluate(puzzle,pose,level.fov,false)))
        for _,rootPosition in {room.StartPad.Position,room.GoalPad.Position,room.CameraFocus.Position} do
            local moved=Camera.pose(level,room.CameraFocus.Position,rootPosition,bestFrame)
            assert((moved.Position-pose.Position).Magnitude<1e-4,"Walking translated optical origin")
        end
        local gate=puzzle.gates[1]
        local axis=Vector3[gate.normal:lower().."Axis"]*gate.sign
        local center=gate.part.CFrame:PointToWorldSpace(Vector3[gate.normal:lower().."Axis"]*(gate.offset or 0))
        local normal=gate.part.CFrame:VectorToWorldSpace(axis)
        for _,eye in {center-normal*30,center+gate.part.CFrame:VectorToWorldSpace(Vector3[gate.horizontal:lower().."Axis"])*100} do
            local bad=CFrame.lookAt(eye,puzzle.probes[1].Position)
            assert(not select(2,Optics.evaluate(puzzle,bad,level.fov,true)),"Side/rear bypass retained")
        end
        if id==10 then
            puzzle.probes[1],puzzle.probes[2]=puzzle.probes[2],puzzle.probes[1]
            assert(not select(2,Optics.evaluate(puzzle,pose,level.fov,true)),"Reversed lamp depth accepted")
            puzzle.probes[1],puzzle.probes[2]=puzzle.probes[2],puzzle.probes[1]
        end
        local obstruction=Instance.new("Part")
        obstruction.Size=Vector3.one*8
        obstruction.CFrame=CFrame.new(pose.Position:Lerp(puzzle.probes[1].Position,0.5))
        table.insert(puzzle.boxes,obstruction)
        assert(not select(2,Optics.evaluate(puzzle,pose,level.fov,true)),"Solid mask ignored")
        obstruction:Destroy()
        results[tostring(id)]={accepted=count,samples=1620,best=best,hysteresis=hysteresis,preview=preview}
    end,debug.traceback)
    room:Destroy()
    if not ok then error(err) end
end
return results
