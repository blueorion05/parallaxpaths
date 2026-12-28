local R=game.ReplicatedStorage
local copy=R.Continuous.SolidSphere:Clone();copy.Source=copy.Source:gsub('return Solid%s*$','Solid.testDiamond=diamond;return Solid');copy.Parent=R.Continuous
local author=require(copy)
local edges,triangles={},0
local function key(p)return string.format('%.5f,%.5f,%.5f',p.X,p.Y,p.Z)end
author.testDiamond(function(p)return p end,function(a,b,c)
 assert((b-a):Cross(c-a).Magnitude>1e-8,'Degenerate jewel face')
 for _,e in {{a,b},{b,c},{c,a}}do local x,y=key(e[1]),key(e[2]);local k=x<y and x..'/'..y or y..'/'..x;edges[k]=(edges[k]or 0)+1 end
 triangles+=1
end,Vector3.zero)
for _,n in edges do assert(n==2,'Open gemstone edge')end
assert(triangles==56);copy:Destroy()
local h=Instance.new('Frame');h.Visible=false;h.Parent=game.Players.LocalPlayer.PlayerGui
local Renderer=require(R.Continuous.Renderer)
local out={closedGemstoneTriangles=triangles,geometry={},allAxisFrames=0}
for _,skin in {'sphere.blue.v1','sphere.amber.v1'}do
 for _,size in {94,84}do
  h.Size=UDim2.fromOffset(size,size);local a=Renderer.new(h,skin)
  for _,q in {3,1}do
   a.quality=q;a.reduceMotion=false;a:paint(CFrame.identity,false,false,false)
   local n=0;for _,p in a.sculpted.parts do
    assert(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch)
    if p.Transparency<1 then n+=p:GetAttribute('Triangles')end
   end
   out.geometry[skin..'/'..q]=n
   for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}do for i=0,24 do
    local frame=CFrame.fromAxisAngle(axis,i*math.pi/12);a:paint(frame,false,false,false)
    assert((a.model:GetPivot().UpVector-frame.UpVector).Magnitude<1e-5,'Disconnected jewelry frame')
    for _,name in {'CrystalRibbon','CrystalRibbonLow'}do assert(a.sculpted.parts[name]:GetAttribute('Radius')<1.50,'Passive bounds exceeded')end
    local radius=a.sculpted.parts.CrystalRibbon:GetAttribute('Radius')
    local camera=a.viewport.CurrentCamera
    assert(radius<camera.CFrame.Position.Magnitude*math.sin(math.rad(camera.FieldOfView/2)), 'Orbit clips passive viewport')
    assert(a.viewport.Active==false and a.viewport.Selectable==false,'Passive viewport captured input')
    out.allAxisFrames+=1
   end end
   a.reduceMotion=true;a:paint(CFrame.identity,false,false,false)
   assert(a.sculpted.solid.sparkle.part.Transparency==1)
   assert(a.sculpted.parts[q==1 and 'CrystalRibbonLow'or 'CrystalRibbon'].Transparency==0)
  end
  a:destroy()
 end
end
h:Destroy();return out
