-- PP-SPHERE-009 local review only. No production game scripts, remotes or profiles.
local root=game.ReplicatedStorage.SingularityIdentityReview
local Renderer=require(root.Renderer)
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local content=game:GetService("ContentProvider")
local Q={frame=CFrame.identity,environment="Bright",view="front",quality=3,reduced=false,status="Preparing authored textures",items={},readiness={}}
local gui=Instance.new("ScreenGui");gui.Name="SingularityIdentityReview";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=950;gui.Parent=game.Players.LocalPlayer.PlayerGui
local bg=Instance.new("Frame");bg.Name="Backdrop";bg.BorderSizePixel=0;bg.Size=UDim2.fromScale(1,1);bg.Parent=gui
local band=Instance.new("Frame");band.Name="SkyBand";band.BorderSizePixel=0;band.Size=UDim2.fromScale(1,.64);band.Parent=bg
local labels={}
local function text(name,value,size,position,points)
 local l=Instance.new("TextLabel");l.Name=name;l.Text=value;l.Size=size;l.Position=position;l.TextSize=points;l.BackgroundTransparency=1;l.Font=Enum.Font.Gotham;l.Parent=bg
 table.insert(labels,l);return l
end
local title=text("Title","Singularity / identity restoration prototype",UDim2.new(1,-24,0,38),UDim2.fromOffset(12,6),24);title.Font=Enum.Font.FredokaOne
local status=text("Status","",UDim2.new(1,-24,0,28),UDim2.fromOffset(12,42),12)
local officialTitle=text("OfficialTitle","Official icon",UDim2.fromOffset(350,26),UDim2.fromOffset(0,76),18)
local prototypeTitle=text("PrototypeTitle","3D prototype / front",UDim2.fromOffset(350,26),UDim2.fromOffset(0,76),18)
local foot=text("Footer","Unapproved local prototype / development version 555 remains unchanged",UDim2.new(1,-20,0,24),UDim2.new(0,10,1,-25),12)
local art=Instance.new("ImageLabel");art.Name="OfficialIcon";art.Image=Renderer.assets.official;art.BackgroundTransparency=1;art.ScaleType=Enum.ScaleType.Fit;art.Parent=bg
local hosts={}
for _,kind in {"Inspection","Desktop94","Mobile84"}do
 local h=Instance.new("TextButton");h.Name=kind;h.Text="";h.AutoButtonColor=false;h.BackgroundTransparency=1;h.Parent=bg;hosts[kind]=h
end
local icon94=Instance.new("ImageLabel");icon94.Name="Official94";icon94.Size=UDim2.fromOffset(94,94);icon94.Image=Renderer.assets.official;icon94.BackgroundTransparency=1;icon94.Parent=bg
local icon84=icon94:Clone();icon84.Name="Official84";icon84.Size=UDim2.fromOffset(84,84);icon84.Parent=bg
local smallLabels={}
for i,value in {"Official / 94 px","Prototype / 94 px","Official / 84 px","Prototype / 84 px"}do smallLabels[i]=text("Size"..i,value,UDim2.fromOffset(140,22),UDim2.fromOffset(0,0),12)end
local function palette()
 local dark=Q.environment=="Dark"
 bg.BackgroundColor3=dark and Color3.fromRGB(7,7,20)or Color3.fromRGB(255,247,228)
 band.BackgroundColor3=dark and Color3.fromRGB(15,13,38)or Color3.fromRGB(166,216,248)
 for _,l in labels do l.TextColor3=dark and Color3.fromRGB(239,230,255)or Color3.fromRGB(29,19,59)end
 status.Text=Q.environment.." / "..Q.status.." / Reduced Motion: "..tostring(Q.reduced).." / Effects: "..(Q.quality==1 and"Low"or"Full")
 prototypeTitle.Text="3D prototype / "..Q.view
end
local function layout()
 local size=bg.AbsoluteSize
 local large=math.min(310,size.Y*.48,size.X*.38)
 local cy=96
 art.Size=UDim2.fromOffset(large,large);art.Position=UDim2.fromOffset(size.X*.27-large/2,cy)
 hosts.Inspection.Size=UDim2.fromOffset(large,large);hosts.Inspection.Position=UDim2.fromOffset(size.X*.73-large/2,cy)
 officialTitle.Position=UDim2.fromOffset(size.X*.27-175,72);prototypeTitle.Position=UDim2.fromOffset(size.X*.73-175,72)
 local y=cy+large+25
 local step=138;local start=size.X/2-step*1.5
 icon94.Position=UDim2.fromOffset(start-47,y)
 hosts.Desktop94.Size=UDim2.fromOffset(94,94);hosts.Desktop94.Position=UDim2.fromOffset(start+step-47,y)
 icon84.Position=UDim2.fromOffset(start+step*2-42,y+5)
 hosts.Mobile84.Size=UDim2.fromOffset(84,84);hosts.Mobile84.Position=UDim2.fromOffset(start+step*3-42,y+5)
 for i,l in smallLabels do l.Position=UDim2.fromOffset(start+(i-1)*step-70,y+97)end
end
palette();layout();bg:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

local probes={}
for index,key in {"accretion","reflections","official"}do
 local p=Instance.new("ImageLabel");p.Name="Readiness_"..key;p.Image=Renderer.assets[key];p.Size=UDim2.fromOffset(12,12);p.Position=UDim2.new(0,4+(index-1)*15,1,-16);p.BackgroundTransparency=1;p.Parent=bg
 probes[index]=p
 p:GetPropertyChangedSignal("IsLoaded"):Connect(function()Q.readiness[key]={loaded=p.IsLoaded,status=tostring(content:GetAssetFetchStatus(p.Image))}end)
end
local started=os.clock()
local callbacks={}
content:PreloadAsync(probes,function(uri,state)callbacks[uri]=tostring(state)end)
for _,kind in {"Inspection","Desktop94","Mobile84"}do
 local r=Renderer.new(hosts[kind]);table.insert(Q.items,{kind=kind,renderer=r,host=hosts[kind]})
end
Q.buildMs=(os.clock()-started)*1000
run.RenderStepped:Wait()
for index,key in {"accretion","reflections","official"}do Q.readiness[key]={loaded=probes[index].IsLoaded,status=tostring(content:GetAssetFetchStatus(probes[index].Image))}end
Q.fetchCallbacks=callbacks
for _,p in probes do p.Visible=false end
Q.status="Idle / independent energy and orbit"
palette()
local held=CFrame.identity
function Q.trace(t)
 if t<3 then Q.status="Continuous X rotation";return CFrame.fromAxisAngle(Vector3.xAxis,t*4.18879)
 elseif t<6 then Q.status="Continuous Y rotation";return CFrame.fromAxisAngle(Vector3.yAxis,(t-3)*4.18879)
 elseif t<9 then Q.status="Continuous Z rotation";return CFrame.fromAxisAngle(Vector3.zAxis,(t-6)*4.18879)
 elseif t<13 then local a=t-9;Q.status="Rapid reversals / three independent layers";held=CFrame.fromAxisAngle(Vector3.xAxis,math.sin(a*4)*2)*CFrame.fromAxisAngle(Vector3.yAxis,math.sin(a*3)*3)*CFrame.fromAxisAngle(Vector3.zAxis,math.sin(a*5)*2);return held
 else Q.status="Release / shell held rotated / interior recovers";return held end
end
local dragging
hosts.Inspection.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=Vector2.new(i.Position.X,i.Position.Y);Q.motion=false;Q.status="Manual inspection"end end)
input.InputChanged:Connect(function(i)if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then local p=Vector2.new(i.Position.X,i.Position.Y);local d=p-dragging;dragging=p;Q.frame=CFrame.fromAxisAngle(Vector3.yAxis,d.X*.012)*CFrame.fromAxisAngle(Vector3.xAxis,d.Y*.012)*Q.frame end end)
input.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=nil;Q.status="Release / upright recovery"end end)
input.InputBegan:Connect(function(i,processed)
 if processed then return end
 if i.KeyCode==Enum.KeyCode.B then Q.environment=Q.environment=="Bright"and"Dark"or"Bright"
 elseif i.KeyCode==Enum.KeyCode.M then Q.motion=not Q.motion;Q.started=os.clock()
 elseif i.KeyCode==Enum.KeyCode.I then Q.motion=false;Q.frame=CFrame.identity;Q.status="Idle / independent energy and orbit"
 elseif i.KeyCode==Enum.KeyCode.R then Q.reduced=not Q.reduced
 elseif i.KeyCode==Enum.KeyCode.L then Q.quality=Q.quality==1 and 3 or 1 end
 palette()
end)
local previous
run.RenderStepped:Connect(function()
 local now=os.clock();if Q.motion then Q.frame=Q.trace(now-Q.started)end
 for _,item in Q.items do local r=item.renderer;r.quality=Q.quality;r.reduced=Q.reduced;r:paint(Q.frame,now)end
 if Q.status~=previous then palette();previous=Q.status end
end)
local bridge=Instance.new("BindableFunction");bridge.Name="ReviewControl";bridge.Parent=root
bridge.OnInvoke=function(action,value)
 if action=="environment"then Q.environment=value;palette()
 elseif action=="motion"then Q.motion=value;Q.started=os.clock()
 elseif action=="idle"then Q.motion=false;Q.frame=CFrame.identity;Q.status="Idle / independent energy and orbit";palette()
 elseif action=="reduced"then Q.reduced=value;palette()
 elseif action=="quality"then Q.quality=value;palette()
 elseif action=="frame"then Q.frame=value;Q.motion=false
 elseif action=="inspection"then
  Q.view=value
  local positions={front=Vector3.new(0,0,6),side=Vector3.new(6,0,.01),top=Vector3.new(0,6,.01),angled=Vector3.new(4,3,5)}
  local cf=CFrame.lookAt(assert(positions[value]).Unit*6,Vector3.zero)
  for _,item in Q.items do if item.kind=="Inspection"then item.renderer.viewport.CurrentCamera.CFrame=cf;item.renderer.layers.View:PivotTo(cf.Rotation)end end
  palette()
 elseif action=="stats"then
  local poses={}
  for _,item in Q.items do poses[item.kind]={tilt=item.renderer.motion.tilt.Magnitude,swirl=item.renderer.swirlPhase,orbit=item.renderer.orbitPhase}end
  return {buildMs=Q.buildMs,readiness=Q.readiness,callbacks=Q.fetchCallbacks,geometry=Q.items[1].renderer:counts(),poses=poses,quality=Q.quality,reduced=Q.reduced,environment=Q.environment}
 end
 return true
end
root:SetAttribute("ReviewReady",true)
