-- Actual game benchmark against saved-555 rendering, with matched camera and host.
local R=game.ReplicatedStorage
local run=game:GetService("RunService")
local current,before=require(R.Continuous.Renderer),require(R.SingularityBefore.Renderer)
local P={}
local function distribution(v)table.sort(v);return {median=v[math.ceil(#v*.5)],p95=v[math.ceil(#v*.95)],n=#v}end
function P.sample(device)
 local gui=Instance.new("ScreenGui");gui.Name="SingularityFinalPerformance";gui.Parent=game.Players.LocalPlayer.PlayerGui
 local h=Instance.new("Frame");h.BackgroundTransparency=1;h.Size=UDim2.fromOffset(device=="desktop"and 94 or 84,device=="desktop"and 94 or 84);h.Position=UDim2.new(1,-110,.42,0);h.Parent=gui
 local live=game.Players.LocalPlayer.PlayerGui.ParallaxHUD.SafeArea.Gameplay:FindFirstChild("Rotation").WorldSphere
 local oldVisible,oldQuality=live.Visible,settings().Rendering.QualityLevel
 local camera=workspace.CurrentCamera;local cf,fov=camera.CFrame,camera.FieldOfView
 local active,rows=nil,{}
 run:BindToRenderStep("SingularityFinalBenchmark",999,function()live.Visible=false;camera.CFrame=cf;camera.FieldOfView=fov end)
 local ok,err=xpcall(function()
  for repetition=1,2 do
   for _,graphics in (repetition==1 and {1,21}or{21,1})do
    settings().Rendering.QualityLevel=Enum.QualityLevel[string.format("Level%02d",graphics)];task.wait(.2)
    for index=1,2 do
     local old=(repetition==1 and index==1)or(repetition==2 and index==2)
     local start=os.clock();active=(old and before or current).new(h,"sphere.singularity.v1");local build=(os.clock()-start)*1000
     assert(active.sculpted,h:GetAttribute("SphereMeshFallback"))
     active.quality=graphics==1 and 1 or 3
     local frames,paints={},{}
     for i=-14,90 do
      local dt=run.RenderStepped:Wait();local t=i/60
      start=os.clock();active:paint(CFrame.fromAxisAngle(Vector3.xAxis,math.sin(t*3)*2)*CFrame.fromAxisAngle(Vector3.yAxis,t*2),false,false,false)
      if i>0 then frames[i],paints[i]=dt*1000,(os.clock()-start)*1000 end
     end
     local c={residentParts=0,residentTriangles=0,visibleParts=0,visibleTriangles=0}
     for _,p in active.sculpted.parts do c.residentParts+=1;c.residentTriangles+=p:GetAttribute("Triangles")or 0;if p.Transparency<1 then c.visibleParts+=1;c.visibleTriangles+=p:GetAttribute("Triangles")or 0 end end
     table.insert(rows,{device=device,repetition=repetition,graphics=graphics,variant=old and"saved555"or"final",frame=distribution(frames),paint=distribution(paints),constructionMs=build,geometry=c})
     active:destroy();active=nil
    end
   end
  end
 end,debug.traceback)
 if active then active:destroy()end
 run:UnbindFromRenderStep("SingularityFinalBenchmark");live.Visible=oldVisible;settings().Rendering.QualityLevel=oldQuality;camera.CFrame,camera.FieldOfView=cf,fov;gui:Destroy()
 assert(ok,err);return rows
end
return P
