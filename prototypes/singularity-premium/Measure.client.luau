-- Separate local-place measurement. No production performance claim.
local R=game.ReplicatedStorage.SingularityReview
local Renderer=require(R.Renderer)
local run=game:GetService("RunService")
local gui=game.Players.LocalPlayer.PlayerGui.SingularityPremiumReview
local backdrop=gui.Backdrop
local host=Instance.new("Frame");host.Size=UDim2.fromOffset(84,84);host.Position=UDim2.new(.5,-42,.5,-42);host.BackgroundTransparency=1;host.Parent=gui
local savedQuality=settings().Rendering.QualityLevel
local rows={}
local function distribution(v)
 table.sort(v)
 return {median=v[math.ceil(#v*.5)],p95=v[math.ceil(#v*.95)],n=#v}
end
local active
backdrop.Visible=false
local ok,err=xpcall(function()
 for repetition=1,2 do
  for _,graphics in (repetition==1 and {1,10}or{10,1})do
   settings().Rendering.QualityLevel=Enum.QualityLevel[string.format("Level%02d",graphics)]
   for _,id in (repetition==1 and {"A","B","C"}or{"C","B","A"})do
    local start=os.clock();active=Renderer.new(host,id);local construction=(os.clock()-start)*1000
    active.quality=graphics==1 and 1 or 3
    local frames,paints={},{}
    for i=-14,90 do
     local dt=run.RenderStepped:Wait()
     local t=i/60
     local frame=CFrame.fromAxisAngle(Vector3.xAxis,math.sin(t*2)*2)*CFrame.fromAxisAngle(Vector3.yAxis,t*3)
     local before=os.clock();active:paint(frame,os.clock());local cost=(os.clock()-before)*1000
     if i>0 then frames[i],paints[i]=dt*1000,cost end
    end
    table.insert(rows,{variant=id,repetition=repetition,graphics=graphics,hostPixels=84,constructionMs=construction,
     frame=distribution(frames),paint=distribution(paints),geometry=active:counts()})
    active:destroy();active=nil
   end
  end
 end
end,debug.traceback)
if active then active:destroy()end
host:Destroy();backdrop.Visible=true;settings().Rendering.QualityLevel=savedQuality
assert(ok,err)
return rows
