-- Ephemeral client visual comparison, never included in the Rojo place.
local R=game.ReplicatedStorage
local current=require(R.Continuous.Renderer)
local reference=require(R.SingularityTextureQA.Renderer)
local Q={renderers={}}
local gui=Instance.new("ScreenGui");gui.Name="SingularityFinalGallery";gui.IgnoreGuiInset=true;gui.DisplayOrder=999;gui.Parent=game.Players.LocalPlayer.PlayerGui
Q.gui=gui
local bg=Instance.new("Frame");bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(13,10,31);bg.Parent=gui
local function label(value,x,y,w,size)
 local p=Instance.new("TextLabel");p.Text=value;p.BackgroundTransparency=1;p.TextColor3=Color3.fromRGB(240,229,255);p.Size=UDim2.fromOffset(w,26);p.Position=UDim2.fromOffset(x,y);p.TextSize=size or 14;p.Parent=bg;return p
end
local function host(x,y,size)
 local h=Instance.new("Frame");h.BackgroundTransparency=1;h.Size=UDim2.fromOffset(size,size);h.Position=UDim2.fromOffset(x,y);h.Parent=bg;return h
end
local specs={{"Approved 009",nil},{"Final / original",{126458981980844,84604195115366}},{"Final / 512",{134187332225528,85622929203350}},{"Final / 768",{97171989554754,91364813856634}},{"Final / 384",{85060698528813,111459164311066}}}
local width=bg.AbsoluteSize.X;local step=width/5
label("Singularity / approved foundation and texture resolution",0,8,width,21)
for i,spec in specs do
 local x=(i-1)*step
 label(spec[1],x,41,step,17)
 for row,size in {168,94,84}do
  local y=({78,285,423})[row]
  local h=host(x+step/2-size/2,y,size)
  local r=i==1 and reference.new(h)or current.new(h,"sphere.singularity.v1")
  r.reduced,r.reduceMotion=true,true
  if i>1 then
   r.quality=3
   for _,p in r.sculpted.parts do
    local a=p:FindFirstChildWhichIsA("SurfaceAppearance")
    if a then a.ColorMap="rbxassetid://"..spec[2][p:GetAttribute("SphereFrame")=="Energy"and 1 or 2]end
   end
  end
  table.insert(Q.renderers,{r=r,reference=i==1})
  label(tostring(size).." UI px",x,y+size+6,step)
 end
end
local run=game:GetService("RunService")
Q.conn=run.RenderStepped:Connect(function()
 for _,item in Q.renderers do
  if item.reference then item.r:paint(CFrame.identity,os.clock())else item.r:paint(CFrame.identity,false,false,false)end
 end
end)
function Q.close()Q.conn:Disconnect();for _,item in Q.renderers do item.r:destroy()end;gui:Destroy()end
return Q
