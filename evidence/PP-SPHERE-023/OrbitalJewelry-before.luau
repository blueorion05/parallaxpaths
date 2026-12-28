-- Parameterized closed jewelry; per-skin proportions/palette/pose are authored.
local Sculpt=require(script.Parent.SphereSculpt)
local J={}
local tau,white=math.pi*2,Color3.new(1,1,1)
function J.gem(v,f,cfg,center)
 local frame=CFrame.new(center)*CFrame.Angles(0,0,math.rad(cfg.gemRoll or -17))
 local x,y=cfg.gemX,cfg.gemY
 local function loop(scale,z)return {Vector3.new(x*scale,0,z),Vector3.new(0,y*scale,z),Vector3.new(-x*scale,0,z),Vector3.new(0,-y*scale,z)}end
 local function tri(a,b,c,color)
  a,b,c=frame*a,frame*b,frame*c;local n=(b-a):Cross(c-a).Unit
  f(v(a,n,color),v(b,n,color),v(c,n,color))
 end
 local a,b,c,d=loop(1,0),loop(.90,.045),loop(.70,.045),loop(.64,.068)
 local rear,rb,rs=loop(1,-.09),loop(.88,-.12),loop(.68,-.12)
 local function join(p,q,reverse)
  for i=1,4 do local j=i%4+1;local color=cfg.frameColors[i]
   if reverse then tri(p[i],q[i],p[j],color);tri(q[i],q[j],p[j],color)
   else tri(p[i],p[j],q[i],color);tri(q[i],p[j],q[j],color)end
  end
 end
 join(a,b);join(b,c);join(c,d);join(a,rear,true);join(rear,rb,true);join(rb,rs,true)
 for i=1,4 do local j=i%4+1
  tri(d[i],d[j],Vector3.new(-.025,.02,.12),cfg.gemColors[i])
  tri(rs[j],rs[i],Vector3.new(0,0,-.16),cfg.gemColors[i]:Lerp(cfg.frameColors[i],.3))
 end
end
function J.build(v,f,cfg,low)
 local around,cross=low and 64 or 96,low and 16 or 24
 local radius,radialWidth,axial=1.12,.102,cfg.axial or .0879
 local function point(a,b)
  local radial=Vector3.new(math.cos(a),math.sin(a),0)
  return cfg.orbit*(radial*(radius+radialWidth*math.cos(b))+Vector3.zAxis*(axial*math.sin(b)))
 end
 Sculpt.grid(v,f,around,cross,function(u,w)
  local a=cfg.angle+.14+u*(tau-.28);local b=w*tau
  local radial=Vector3.new(math.cos(a),math.sin(a),0)
  local n=cfg.orbit:VectorToWorldSpace((radial*(math.cos(b)/radialWidth)+Vector3.zAxis*(math.sin(b)/axial)).Unit)
  local color=cfg.ring(a,b)
  local highlight=math.max(0,math.cos(a-2.1))^8*.14
  return point(a,b),n,color:Lerp(white,highlight)
 end)
 for _,side in {-1,1}do
  local a=cfg.angle+side*.14;local radial=Vector3.new(math.cos(a),math.sin(a),0)
  local normal=cfg.orbit:VectorToWorldSpace(Vector3.new(-math.sin(a),math.cos(a),0)*-side)
  local center=cfg.orbit*(radial*radius)
  for i=0,cross-1 do
   local p,q=point(a,i*tau/cross),point(a,(i+1)*tau/cross)
   if (p-center):Cross(q-center):Dot(normal)<0 then p,q=q,p end
   local color=cfg.ring(a,0);f(v(center,normal,color),v(p,normal,color),v(q,normal,color))
  end
 end
 local center=cfg.orbit*Vector3.new(math.cos(cfg.angle)*radius,math.sin(cfg.angle)*radius,0)+Vector3.zAxis*(cfg.forward or .10)
 J.gem(v,f,cfg,center)
end
return J
