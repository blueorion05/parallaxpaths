local R=game.ReplicatedStorage
local F=require(R.Review.Foundations);local old=require(R.Continuous.Renderer)
local gui=game.Players.LocalPlayer.PlayerGui.SolidGemReview;gui.Enabled=false
local g=Instance.new('ScreenGui');g.Parent=gui.Parent
local h=Instance.new('Frame');h.Size=UDim2.fromOffset(94,94);h.Position=UDim2.new(.5,-47,.5,-47);h.BackgroundTransparency=1;h.Parent=g
local rows={}
for _,id in {'StarterBlue','Amber'}do
 for rep=1,2 do
  for _,kind in (rep==1 and {'current','full','low'}or{'low','full','current'})do
   local t=os.clock();local r=kind=='current'and old.new(h,id=='Amber'and'sphere.amber.v1'or'sphere.blue.v1')or F.new(h,id,kind=='low'and 1 or 3)
   local build=(os.clock()-t)*1000;local frames,paints={},{}
   for i=-10,60 do
    local dt=game.RunService.RenderStepped:Wait();local cf=CFrame.fromAxisAngle(Vector3.new(1,2,3).Unit,i*.04)
    t=os.clock();if kind=='current'then r:paint(cf,false,false,false)else r:paint(cf,os.clock(),kind=='low')end
    if i>0 then frames[i],paints[i]=dt*1000,(os.clock()-t)*1000 end
   end
   table.sort(frames);table.sort(paints);table.insert(rows,{skin=id,kind=kind,rep=rep,constructionMs=build,frameMedian=frames[30],frameP95=frames[57],paintMedian=paints[30],paintP95=paints[57]});r:destroy()
  end
 end
end
g:Destroy();gui.Enabled=true;return rows
