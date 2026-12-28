-- PP025 rendering additions, no profile or game state writes.
local R=game.ReplicatedStorage
local clone=R.Continuous.GemSphere:Clone()
clone.Source=clone.Source:gsub('return G%s*$','G.testOptics=facetOptics;G.testRim=jadeRim;G.testJewel=jewelOptics;return G')
clone.Parent=R.Continuous
local G=require(clone)
local out={checks=0,opticsTriangles=0,rim={},cached=false}
local function check(ok,msg)assert(ok,msg);out.checks+=1 end
local count=0
local function vertex(p,n,c,uv,alpha)
 check(math.abs(n.Magnitude-1)<1e-5,'Unit reflection normal')
 check(alpha and alpha>=0 and alpha<=1,'Bounded reflection opacity')
 return {p=p,n=n}
end
local function face(a,b,c,reverse)
 if reverse then b,c=c,b end
 check((b.p-a.p):Cross(c.p-a.p):Dot(a.n)>1e-10,'Outward reflection winding')
 count+=1
end
for i=0,2 do G.testOptics(vertex,face,i*math.pi*2/3)end
out.opticsTriangles=count
for _,low in {false,true}do
 count=0;G.testRim(vertex,face,low);out.rim[low and 'Low'or 'Full']=count
end
for id,s in G.styles do
 local old=require(R.BeforeSphere025.GemSphere).styles[id]
 check(s.orbit==old.orbit and s.angle==old.angle and s.gemX==old.gemX and s.gemY==old.gemY and s.gemRoll==old.gemRoll,'Preserved icon pose and jewelry dimensions')
 local center=s.orbit*Vector3.new(math.cos(s.angle)*1.12,math.sin(s.angle)*1.12,0)+Vector3.zAxis*s.forward
 count=0;G.testJewel(vertex,face,s,center);check(count==8,'Two-sided jewel optics')
end
clone:Destroy()
local h=Instance.new('Frame');h.Visible=false;h.Size=UDim2.fromOffset(94,94);h.Parent=game.Players.LocalPlayer.PlayerGui
local Renderer=require(R.Continuous.Renderer)
local a,b=Renderer.new(h,'sphere.prismatic.v1'),Renderer.new(h,'sphere.prismatic.v1')
check(a.sculpted.entry==b.sculpted.entry,'Shared cached geometry');out.cached=true
check(a.sculpted.solid.sparkle~=b.sculpted.solid.sparkle,'Independent optical state')
local g=require(R.Continuous.GemSphere)
local cf=CFrame.fromAxisAngle(Vector3.new(1,2,3).Unit,1.8)
g.animate(a.sculpted,cf,1,3,true)
local fixed={};for i=1,3 do fixed[i]=a.sculpted.parts['FacetOptics'..i].Transparency end
g.animate(a.sculpted,cf,1000,3,true)
for i=1,3 do check(a.sculpted.parts['FacetOptics'..i].Transparency==fixed[i],'Reduced Motion stable static optics')end
local changing=false
for i=1,3 do
 local p=a.sculpted.parts['FacetOptics'..i]
 g.animate(a.sculpted,cf,10,3,false);local prior=p.Transparency
 g.animate(a.sculpted,cf,10+1/30,3,false)
 check(math.abs(prior-p.Transparency)<.002,'Calm frame independent reflection change')
 g.animate(a.sculpted,cf,15,3,false);changing=changing or math.abs(prior-p.Transparency)>.01
end
check(changing,'Independent reflection travels')
g.animate(a.sculpted,cf,15,1,false)
for i=1,3 do check(a.sculpted.parts['FacetOptics'..i].Transparency==1,'Low removes optical draw work')end
a:destroy();b:destroy();h:Destroy()
return out
