from pathlib import Path
s=Path('prototypes/solid-gemstone/Foundations.luau').read_text()
start=s.index('local function sphere(')
end=s.index('local function build(')
out="-- Approved PP-SPHERE-013/014 material authoring, production cache owned by ToonSphere.\nlocal Sculpt=require(script.Parent.SphereSculpt)\nlocal Sparkle=require(script.Parent.OpticalSparkle)\nlocal Solid={}\nlocal rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2\nlocal tilt=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)\n"
out+=s[start:end]
body=s[s.index(' local around,across='):s.index(' return entry\nend')]
out+='''function Solid.build(add,factory,id)
 local amber=id=='Amber'
 for _,low in {false,true}do
 local function mesh(name,layer,author,transparency)
  local v,f,finish=factory();local radius=0
  author(function(p,...)radius=math.max(radius,p.Magnitude);return v(p,...)end,f)
  local baseName=name=='PolishedBody'and'ToonBody'or name
  local p,resource=finish(low and baseName..'Low'or baseName)
  p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and'Low'or'Full')
  p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius)
  p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false;add(p,resource)
 end
'''+body+''' end
end
Solid.presentation=table.freeze({distance=6,viewportScale=1.42,ambient=white,light=Color3.new(0,0,0),direction=Vector3.new(-1,-1,-2)})
function Solid.mount(parts,independent,id)
 local ok,s=pcall(Sparkle.new,independent,{color=id=='Amber'and rgb(255,242,191)or rgb(229,245,255),size=id=='Amber'and .20 or .17,frequency=1/6,intensity=.92,seed=id=='Amber'and 1413 or 1401})
 if not ok then parts.ToonBody:SetAttribute('OpticalSparkleFallback',tostring(s))end
 return {sparkle=ok and s or nil,viewport=independent.Parent}
end
function Solid.animate(sculpt,frame,now,quality,reduced)
 local state=sculpt.solid;local low=quality<=1
 if state.low~=low then
  state.low=low
  for _,p in sculpt.parts do p.Transparency=(p:GetAttribute('SolidTier')==(low and'Low'or'Full'))and p:GetAttribute('VisibleTransparency')or 1 end
 end
 if state.sparkle then Sparkle.step(state.sparkle,now,quality,reduced,state.viewport.CurrentCamera.CFrame.Rotation)end
 local core=sculpt.parts.HoneyDepth
 if core and not low then local a=not reduced and(.018+.018*math.sin(now*.31))or .018;core.Color=white:Lerp(rgb(255,196,90),a)end
end
return Solid
'''
Path('src/continuous/SolidSphere.luau').write_text(out)
Path('src/continuous/OpticalSparkle.luau').write_text(Path('prototypes/solid-gemstone/Sparkle.luau').read_text())
