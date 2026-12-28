-- Temporary main-place inspection board; no gameplay/profile changes.
local R=game.ReplicatedStorage
local Q={items={},frame=CFrame.identity}
local gui=Instance.new('ScreenGui');gui.Name='JewelryQA';gui.IgnoreGuiInset=true;gui.DisplayOrder=999;gui.Parent=game.Players.LocalPlayer.PlayerGui
local bg=Instance.new('Frame');bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(13,10,30);bg.Parent=gui
local function label(s,x,y,w)local t=Instance.new('TextLabel');t.Text=s;t.TextSize=16;t.TextColor3=Color3.fromRGB(237,224,255);t.BackgroundTransparency=1;t.Size=UDim2.fromOffset(w,28);t.Position=UDim2.fromOffset(x,y);t.Parent=bg;return t end
local title=label('Orbital jewelry / front',0,5,bg.AbsoluteSize.X)
local step=bg.AbsoluteSize.X/3
for i,name in {'Official icon','Version 560','Refined jewelry'}do
 label(name,(i-1)*step,42,step)
 for row,size in {220,94,84}do
  local h=Instance.new('Frame');h.BackgroundTransparency=1;h.Size=UDim2.fromOffset(size,size);h.Position=UDim2.fromOffset((i-.5)*step-size/2,({85,340,462})[row]);h.Parent=bg
  if i==1 then local art=Instance.new('ImageLabel');art.BackgroundTransparency=1;art.Size=UDim2.fromScale(1,1);art.Image='rbxassetid://92893595575665';art.Parent=h
  else local r=require((i==2 and R.Jewelry560 or R.Continuous).Renderer).new(h,'sphere.singularity.v1');r.reduceMotion=true;r.quality=3;table.insert(Q.items,r)end
  label(tostring(size)..' UI px',(i-1)*step,({85,340,462})[row]+size+3,step)
 end
end
Q.conn=game.RunService.RenderStepped:Connect(function()
 local t=Q.started and os.clock()-Q.started
 if t then local axis=t<4 and Vector3.xAxis or t<8 and Vector3.yAxis or Vector3.zAxis;Q.frame=CFrame.fromAxisAngle(axis,(t%4)*math.pi/2);if t>12 then Q.started=nil;Q.frame=CFrame.identity end end
 for _,r in Q.items do r:paint(Q.frame,false,false,false)end
end)
local b=Instance.new('BindableFunction');b.Name='JewelryControl';b.Parent=R
b.OnInvoke=function(action,value)
 if action=='view'then
  title.Text='Orbital jewelry / '..value
  local p=({front=Vector3.new(0,0,6),rear=Vector3.new(0,0,-6),side=Vector3.new(6,0,.01),top=Vector3.new(0,6,.01),angled=Vector3.new(4,3,5)})[value]
  local cf=CFrame.lookAt(p.Unit*6,Vector3.zero)
  for _,r in Q.items do r.viewport.CurrentCamera.CFrame=cf;for _,part in r.sculpted.parts do if part:GetAttribute('SphereFrame')=='View'then part.CFrame=cf.Rotation end end end
 elseif action=='motion'then Q.started=os.clock()
 elseif action=='low'then for _,r in Q.items do r.quality=value and 1 or 3 end
 elseif action=='close'then Q.conn:Disconnect();for _,r in Q.items do r:destroy()end;gui:Destroy();b:Destroy()
 elseif action=='stats'then
  local rows={}
  for _,r in Q.items do local row={parts=0,triangles=0,resident=0,maxRadius=0};for _,p in r.sculpted.parts do row.resident+=p:GetAttribute('Triangles')or 0;row.maxRadius=math.max(row.maxRadius,p:GetAttribute('AuthoredRadius')or 0);if p.Transparency<1 then row.parts+=1;row.triangles+=p:GetAttribute('Triangles')or 0 end end;table.insert(rows,row)end;return rows
 end
 return true
end
return Q
