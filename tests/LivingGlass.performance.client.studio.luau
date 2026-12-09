-- Interleaved Studio-emulation benchmark. Does not represent physical phone GPU time.
local R=game.ReplicatedStorage
local run=game:GetService("RunService")
local current=require(R.Continuous.Renderer)
local baseline=require(R.LivingGlassBaseline.Renderer)
local P={}
local function distribution(values)
    table.sort(values)
    return {median=values[math.ceil(#values*.5)],p95=values[math.ceil(#values*.95)],n=#values}
end
function P.sample(device)
    local gui=Instance.new("ScreenGui");gui.Name="LivingGlassBenchmark";gui.Parent=game.Players.LocalPlayer.PlayerGui
    local host=Instance.new("Frame");host.BackgroundTransparency=1;host.Size=UDim2.fromOffset(device=="desktop" and 94 or 84,device=="desktop" and 94 or 84)
    host.Position=UDim2.new(1,-110,.42,0);host.Parent=gui
    local live=game.Players.LocalPlayer.PlayerGui.ParallaxHUD.SafeArea.Gameplay:FindFirstChild("Rotation").WorldSphere
    local oldVisible=live.Visible
    local oldQuality=settings().Rendering.QualityLevel
    local camera=workspace.CurrentCamera
    local oldCamera,oldFov=camera.CFrame,camera.FieldOfView
    local active
    run:BindToRenderStep("LivingGlassBenchmark",999,function()
        live.Visible=false
        camera.CFrame=CFrame.lookAt(Vector3.new(-720,15,65),Vector3.new(-720,14,-85));camera.FieldOfView=75
    end)
    local rows={}
    local ok,err=xpcall(function()
        for repetition=1,2 do
            for _,graphics in (repetition==1 and {1,10}or{10,1})do
                settings().Rendering.QualityLevel=Enum.QualityLevel[string.format("Level%02d",graphics)]
                task.wait(.25)
                for index=1,2 do
                    local old=(repetition==1 and index==1)or(repetition==2 and index==2)
                    local started=os.clock()
                    active=(old and baseline or current).new(host,"sphere.singularity.v1")
                    local construction=(os.clock()-started)*1000
                    assert(active.sculpted,host:GetAttribute("SphereMeshFallback"))
                    active.quality=graphics==1 and 1 or 3
                    local frames,paints={},{}
                    for i=-19,120 do
                        local dt=run.RenderStepped:Wait()
                        local t=i/60
                        local start=os.clock()
                        active:paint(CFrame.fromAxisAngle(Vector3.xAxis,math.sin(t*3)*2)*CFrame.fromAxisAngle(Vector3.yAxis,t*2),false,false,false)
                        local cost=(os.clock()-start)*1000
                        if i>0 then frames[i],paints[i]=dt*1000,cost end
                    end
                    local triangles,parts=0,0
                    for _,p in active.viewport:GetDescendants()do if p:IsA("BasePart")then parts+=1;triangles+=p:GetAttribute("Triangles")or 0 end end
                    table.insert(rows,{device=device,repetition=repetition,graphics=graphics,variant=old and "baseline"or"livingGlass",
                        frame=distribution(frames),paint=distribution(paints),constructionMs=construction,parts=parts,triangles=triangles})
                    active:destroy();active=nil
                end
            end
        end
    end,debug.traceback)
    if active then active:destroy()end
    run:UnbindFromRenderStep("LivingGlassBenchmark")
    live.Visible=oldVisible;settings().Rendering.QualityLevel=oldQuality
    camera.CFrame,camera.FieldOfView=oldCamera,oldFov
    gui:Destroy()
    assert(ok,err)
    return rows
end
return P
