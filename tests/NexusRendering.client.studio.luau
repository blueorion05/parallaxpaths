-- Matched spawn camera and client settings, same avatar, sequential render samples.
local Run=game:GetService("RunService")
local current=workspace.ParallaxRooms.SharedStage0
local folder=Instance.new("Folder");folder.Name="NexusRenderingBaseline";folder.Parent=workspace
local model=require(game.ReplicatedStorage.NexusRenderingBaseline).create(folder)
for _,p in model:GetDescendants()do if p:IsA("BasePart")then p.CanCollide=false;p.CanQuery=false;p.CanTouch=false end end
local settings=UserSettings():GetService("UserGameSettings")
local savedQuality=settings.SavedQualityLevel
local fixedQuality=pcall(function()settings.SavedQualityLevel=Enum.SavedQualitySetting.QualityLevel10 end)
local camera=workspace.CurrentCamera
local root=game.Players.LocalPlayer.Character.HumanoidRootPart
local pose=CFrame.new(root.Position)*require(game.ReplicatedStorage.Continuous.Camera).base(require(game.ReplicatedStorage.ParallaxCelestialNexus).profile)
Run:BindToRenderStep("NexusMatchedRenderQA",Enum.RenderPriority.Camera.Value+100,function()camera.CFrame=pose;camera.FieldOfView=75 end)
local original={}
local function visible(room,on)
    for _,p in room:GetDescendants()do
        if p:IsA("BasePart")then if original[p]==nil then original[p]=p.LocalTransparencyModifier end;p.LocalTransparencyModifier=on and original[p] or 1
        elseif p:IsA("SurfaceGui")or p:IsA("Light")then if original[p]==nil then original[p]=p.Enabled end;p.Enabled=on and original[p] or false end
    end
end
local function sample()
    for _=1,60 do Run.RenderStepped:Wait()end
    local times={};local sum=0
    for i=1,180 do local dt=Run.RenderStepped:Wait()*1000;times[i]=dt;sum+=dt end
    table.sort(times)
    local render=game:GetService("SceneAnalysisService"):GetTriangleCompositionAsync()
    local triangles,draws=0,0
    for _,pass in render.Children do if pass.Name~="Shadows"then triangles+=pass.Sizes.Triangles;draws+=pass.Sizes.Drawcalls end end
    return {meanMs=sum/180,p95Ms=times[171],frames=180,nonShadowTriangles=triangles,nonShadowDrawCalls=draws,render=render}
end
local result
local ok,err=xpcall(function()
    visible(current,false);visible(model,true);local baseline=sample()
    visible(model,false);visible(current,true);local refined=sample()
    result={baseline=baseline,refined=refined,quality=tostring(settings.SavedQualityLevel),fixedQuality=fixedQuality,camera=tostring(pose),fov=75}
end,debug.traceback)
Run:UnbindFromRenderStep("NexusMatchedRenderQA")
for p,v in original do if p.Parent and p:IsDescendantOf(current)then if p:IsA("BasePart")then p.LocalTransparencyModifier=v else p.Enabled=v end end end
folder:Destroy();pcall(function()settings.SavedQualityLevel=savedQuality end);assert(ok,err);return result
