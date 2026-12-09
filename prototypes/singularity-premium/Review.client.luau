-- Read-only visual review harness; no gameplay/persistence/entitlement/remotes.
local R=game.ReplicatedStorage.SingularityReview
local Renderer=require(R.Renderer)
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local Q={environment="Bright",quality=3,reduced=false,frame=CFrame.identity,items={},status="Loading image assets"}
local bridge=Instance.new("BindableFunction");bridge.Name="ReviewControl";bridge.Parent=R
local gui=Instance.new("ScreenGui");gui.Name="SingularityPremiumReview";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=950;gui.Parent=game.Players.LocalPlayer.PlayerGui
Q.gui=gui
local bg=Instance.new("Frame");bg.Name="Backdrop";bg.Size=UDim2.fromScale(1,1);bg.BorderSizePixel=0;bg.Parent=gui
local sky=Instance.new("Frame");sky.Name="SkyBand";sky.Size=UDim2.fromScale(1,.59);sky.BorderSizePixel=0;sky.Parent=bg
local labels={}
local function label(parent,name,text,size,pos,points)
 local l=Instance.new("TextLabel");l.Name=name;l.Text=text;l.Size=size;l.Position=pos;l.TextSize=points;l.Font=Enum.Font.Gotham
 l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(23,20,55);l.Parent=parent;table.insert(labels,l);return l
end
local title=label(bg,"Title","Singularity / three rendering studies",UDim2.new(1,-32,0,36),UDim2.fromOffset(16,8),25)
title.Font=Enum.Font.FredokaOne
local status=label(bg,"Status","",UDim2.new(1,-32,0,24),UDim2.fromOffset(16,44),13)
local foot=label(bg,"Footer","No variant selected. Separate local review place; development version 555 untouched.",UDim2.new(1,-20,0,24),UDim2.new(0,10,1,-27),12)
local columns={}
local started=os.clock()
local preload={"rbxassetid://121617326343886","rbxassetid://124800984439144"}
local fetch={}
game:GetService("ContentProvider"):PreloadAsync(preload,function(uri,state)fetch[uri]=tostring(state)end)
for index,id in {"A","B","C"}do
 local col=Instance.new("Frame");col.Name=id;col.BackgroundTransparency=1;col.Size=UDim2.fromScale(1/3,1);col.Position=UDim2.fromScale((index-1)/3,0);col.Parent=bg
 local heading=label(col,"Variant",id.."  "..Renderer.specs[id].title,UDim2.new(1,-8,0,30),UDim2.fromOffset(4,76),17)
 heading.Font=Enum.Font.FredokaOne
 local hosts={}
 for _,size in {"Inspection","HUD94","Touch84"}do
  local h=Instance.new("TextButton");h.Name=size;h.Text="";h.AutoButtonColor=false;h.BackgroundTransparency=1;h.Parent=col;hosts[size]=h
  local renderer=Renderer.new(h,id)
  table.insert(Q.items,{renderer=renderer,host=h,variant=id,kind=size})
 end
 local inspect=label(col,"InspectLabel","Enlarged inspection",UDim2.new(1,0,0,20),UDim2.fromOffset(0,0),12)
 local desktop=label(col,"HUDLabel","94 px host",UDim2.fromOffset(100,20),UDim2.fromOffset(0,0),12)
 local touch=label(col,"TouchLabel","84 px host",UDim2.fromOffset(100,20),UDim2.fromOffset(0,0),12)
 columns[index]={frame=col,hosts=hosts,inspect=inspect,desktop=desktop,touch=touch}
end
Q.buildMs=(os.clock()-started)*1000
local function colors()
 local dark=Q.environment=="Dark"
 bg.BackgroundColor3=dark and Color3.fromRGB(8,9,24)or Color3.fromRGB(255,247,225)
 sky.BackgroundColor3=dark and Color3.fromRGB(16,19,48)or Color3.fromRGB(164,217,250)
 for _,l in labels do l.TextColor3=dark and Color3.fromRGB(231,230,255)or Color3.fromRGB(27,24,60)end
 status.Text=Q.environment.." backdrop  /  "..Q.status.."  /  B: backdrop   M: motion   R: Reduced Motion   L: Low Effects"
end
local function layout()
 local viewport=bg.AbsoluteSize
 local width=viewport.X/3
 local large=math.min(width-20,viewport.Y*.46,270)
 for _,c in columns do
  c.hosts.Inspection.Size=UDim2.fromOffset(large,large)
  c.hosts.Inspection.Position=UDim2.fromOffset((width-large)/2,108)
  c.inspect.Position=UDim2.fromOffset(0,108+large)
  local smallY=108+large+36
  c.hosts.HUD94.Size=UDim2.fromOffset(94,94);c.hosts.HUD94.Position=UDim2.fromOffset(width/2-106,smallY)
  c.hosts.Touch84.Size=UDim2.fromOffset(84,84);c.hosts.Touch84.Position=UDim2.fromOffset(width/2+18,smallY+5)
  c.desktop.Position=UDim2.fromOffset(width/2-109,smallY+95)
  c.touch.Position=UDim2.fromOffset(width/2+10,smallY+95)
 end
end
Q.status="Idle / natural upright"
colors();layout();bg:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
local held=CFrame.identity
function Q.trace(t)
 if t<3 then Q.status="Continuous X rotation";return CFrame.fromAxisAngle(Vector3.xAxis,t*4.18879)
 elseif t<6 then Q.status="Continuous Y rotation";return CFrame.fromAxisAngle(Vector3.yAxis,(t-3)*4.18879)
 elseif t<9 then Q.status="Continuous Z rotation";return CFrame.fromAxisAngle(Vector3.zAxis,(t-6)*4.18879)
 elseif t<13 then
  Q.status="Rapid reversals / mixed axes"
  local a=t-9
  held=CFrame.fromAxisAngle(Vector3.xAxis,math.sin(a*4)*2)*CFrame.fromAxisAngle(Vector3.yAxis,math.sin(a*3)*3)*CFrame.fromAxisAngle(Vector3.zAxis,math.sin(a*5)*2)
  return held
 else Q.status="Release / shell held rotated / upright recovery";return held end
end
local drag
for _,c in columns do
 c.hosts.Inspection.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=Vector2.new(i.Position.X,i.Position.Y);Q.motion=false;Q.status="Manual inspection drag"end
 end)
end
input.InputChanged:Connect(function(i)
 if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
  local p=Vector2.new(i.Position.X,i.Position.Y);local d=p-drag;drag=p
  Q.frame=CFrame.fromAxisAngle(Vector3.yAxis,d.X*.012)*CFrame.fromAxisAngle(Vector3.xAxis,d.Y*.012)*Q.frame
 end
end)
input.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil;Q.status="Release / upright recovery"end end)
input.InputBegan:Connect(function(i,processed)
 if processed then return end
 if i.KeyCode==Enum.KeyCode.B then Q.environment=Q.environment=="Bright"and"Dark"or"Bright"
 elseif i.KeyCode==Enum.KeyCode.M then Q.motion=not Q.motion;Q.started=os.clock()
 elseif i.KeyCode==Enum.KeyCode.R then Q.reduced=not Q.reduced
 elseif i.KeyCode==Enum.KeyCode.L then Q.quality=Q.quality==1 and 3 or 1 end
 colors()
end)
local lastStatus
run.RenderStepped:Connect(function()
 local now=os.clock()
 if Q.motion then Q.frame=Q.trace(now-Q.started)end
 for _,item in Q.items do local r=item.renderer;r.quality=Q.quality;r.reduced=Q.reduced;r:paint(Q.frame,now)end
 if Q.status~=lastStatus then colors();lastStatus=Q.status end
end)
bridge.OnInvoke=function(action,value)
 if action=="environment"then Q.environment=value;colors()
 elseif action=="motion"then Q.motion=value;Q.started=os.clock()
 elseif action=="reduced"then Q.reduced=value
 elseif action=="quality"then Q.quality=value
 elseif action=="frame"then Q.frame=value;Q.motion=false
 elseif action=="inspection"then
  local position=value=="side"and Vector3.new(6,1.5,.01)or value=="angled"and Vector3.new(4,2,5)or Vector3.new(0,0,6)
  local cameraFrame=CFrame.lookAt(position.Unit*6,Vector3.zero)
  for _,item in Q.items do if item.kind=="Inspection"then
   item.renderer.viewport.CurrentCamera.CFrame=cameraFrame
   item.renderer.layers.View:PivotTo(cameraFrame.Rotation)
  end end
  for _,c in columns do c.inspect.Text=value=="front"and"Enlarged inspection"or(value.." inspection / front HUD")end
 elseif action=="stats"then
  local out={fetch=fetch,buildMs=Q.buildMs,environment=Q.environment,quality=Q.quality,reduced=Q.reduced,variants={}}
  for _,item in Q.items do if item.kind=="HUD94"then out.variants[item.variant]=item.renderer:counts()end end
  return out
 end
 return true
end
R:SetAttribute("ReviewReady",true)
