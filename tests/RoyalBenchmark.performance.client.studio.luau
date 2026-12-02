-- Matched one-control samples. No editable work occurs during painting.
local R=game.ReplicatedStorage
local Run=game:GetService("RunService")
local q=assert(_G.RoyalQA)
q.connection:Disconnect();q.gui.Enabled=false
local gui=Instance.new("ScreenGui");gui.Name="RoyalPerformanceQA";gui.Parent=game.Players.LocalPlayer.PlayerGui
local host=Instance.new("Frame");host.Size=UDim2.fromOffset(94,94);host.Position=UDim2.fromOffset(782,196);host.BackgroundTransparency=1;host.Parent=gui
local live=game.Players.LocalPlayer.PlayerGui.ParallaxHUD.SafeArea.Gameplay:FindFirstChild("Rotation").WorldSphere
local liveVisible=live.Visible;live.Visible=false
local camera=workspace.CurrentCamera;local savedPose,savedType,savedFov=camera.CFrame,camera.CameraType,camera.FieldOfView
local savedQuality=settings().Rendering.QualityLevel
camera.CameraType=Enum.CameraType.Scriptable
Run:BindToRenderStep("RoyalPerformanceQA",999,function()camera.CFrame=CFrame.lookAt(Vector3.new(-720,15,65),Vector3.new(-720,14,-85));camera.FieldOfView=75 end)
local result={frames=180,logicalControlSize=94,samples={},warm={}}
local active
local function percentile(a,p)table.sort(a);return a[math.ceil(#a*p)]end
local function sample(module,quality)
    local renderer=module.new(host,"sphere.royalamethyst.v1");active=renderer
    renderer.quality=quality;renderer.reduceMotion=false
    for _=1,30 do renderer:paint(CFrame.identity,false,false,false);Run.RenderStepped:Wait()end
    local frames,paint={},{}
    for i=1,180 do
        frames[i]=Run.RenderStepped:Wait()*1000
        local start=os.clock();renderer:paint(CFrame.Angles(.25,.7,.1),false,false,false);paint[i]=(os.clock()-start)*1000
    end
    local counts={parts=0,triangles=0}
    for _,p in renderer.viewport:GetDescendants()do if p:IsA("BasePart")then counts.parts+=1;counts.triangles+=p:GetAttribute("Triangles")or 0 end end
    local output={frameMedianMs=percentile(frames,.5),frameP95Ms=percentile(frames,.95),paintMedianMs=percentile(paint,.5),paintP95Ms=percentile(paint,.95),geometry=counts,render=game:GetService("SceneAnalysisService"):GetTriangleCompositionAsync()}
    renderer:destroy();active=nil;return output
end
local ok,err=xpcall(function()
    local before=require(R.RoyalBenchmarkBaseline.Renderer)
    local after=require(R.Continuous.Renderer)
    for _,quality in {10,1}do
        settings().Rendering.QualityLevel=Enum.QualityLevel["Level"..string.format("%02d",quality)]
        result.samples[tostring(quality)]={before=sample(before,quality==10 and 3 or 1),after=sample(after,quality==10 and 3 or 1)}
    end
    host.Visible=false
    for name,module in {before=before,after=after}do
        local times={}
        for i=1,30 do
            local start=os.clock();local renderer=module.new(host,"sphere.royalamethyst.v1")
            renderer:paint(CFrame.identity,false,false,false);renderer:destroy();times[i]=(os.clock()-start)*1000
        end
        result.warm[name]={iterations=30,medianMs=percentile(times,.5),p95Ms=percentile(times,.95)}
    end
end,debug.traceback)
if active then active:destroy()end
Run:UnbindFromRenderStep("RoyalPerformanceQA")
camera.CameraType,camera.CFrame,camera.FieldOfView=savedType,savedPose,savedFov
settings().Rendering.QualityLevel=savedQuality;live.Visible=liveVisible;gui:Destroy()
assert(ok,err)
return result
