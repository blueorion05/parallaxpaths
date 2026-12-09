-- Paired Studio desktop measurements, not physical-device or production benchmarks.
local root=game.ReplicatedStorage.SingularityIdentityReview
local Renderer=require(root.Renderer)
local run=game:GetService("RunService")
local gui=game.Players.LocalPlayer.PlayerGui.SingularityIdentityReview
local host=Instance.new("Frame");host.Position=UDim2.new(.5,0,.5,0);host.BackgroundTransparency=1;host.Parent=gui
local saved=settings().Rendering.QualityLevel
local rows,active={},nil
local function distribution(v)table.sort(v);return {median=v[math.ceil(#v*.5)],p95=v[math.ceil(#v*.95)],n=#v}end
gui.Backdrop.Visible=false
local ok,err=xpcall(function()
 for repetition=1,2 do
  for _,graphics in (repetition==1 and {1,21}or{21,1})do
   settings().Rendering.QualityLevel=Enum.QualityLevel[string.format("Level%02d",graphics)]
   for _,pixels in (repetition==1 and {84,94}or{94,84})do
    host.Size=UDim2.fromOffset(pixels,pixels)
    local before=os.clock();active=Renderer.new(host);local construction=(os.clock()-before)*1000
    active.quality=graphics==1 and 1 or 3
    local frames,paints={},{}
    for i=-14,90 do
     local dt=run.RenderStepped:Wait()
     local t=i/60
     local frame=CFrame.fromAxisAngle(Vector3.xAxis,math.sin(t*2)*2)*CFrame.fromAxisAngle(Vector3.yAxis,t*3)
     before=os.clock();active:paint(frame,os.clock());local cost=(os.clock()-before)*1000
     if i>0 then frames[i],paints[i]=dt*1000,cost end
    end
    table.insert(rows,{repetition=repetition,graphics=graphics,hostPixels=pixels,constructionMs=construction,frame=distribution(frames),paint=distribution(paints),geometry=active:counts()})
    active:destroy();active=nil
   end
  end
 end
end,debug.traceback)
if active then active:destroy()end
host:Destroy();gui.Backdrop.Visible=true;settings().Rendering.QualityLevel=saved
assert(ok,err)
return rows
