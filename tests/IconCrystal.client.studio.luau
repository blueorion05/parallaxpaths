local R=game.ReplicatedStorage
local c=R.Continuous.GemSphere:Clone()
c.Source=c.Source:gsub('return G%s*$','G.testCrystal=crystal;G.testLines=facetBoundaries;return G')
c.Parent=R.Continuous;local g=require(c)
local function key(p)
 local function z(x)return math.abs(x)<1e-6 and 0 or x end
 return string.format('%.5f,%.5f,%.5f',z(p.X),z(p.Y),z(p.Z))
end
local result={}
for _,low in {false,true}do
 local edges,count={},0
 g.testCrystal(function(p,n,color,uv)
  assert(uv.X>.5 and uv.X<1 and uv.Y>=0 and uv.Y<.75);return p
 end,function(a,b,c)
  assert((b-a):Cross(c-a).Magnitude>1e-8);count+=1
  for _,e in {{a,b},{b,c},{c,a}}do local x,y=key(e[1]),key(e[2]);local k=x<y and x..'/'..y or y..'/'..x;edges[k]=(edges[k]or 0)+1 end
 end,low)
 for _,n in edges do assert(n==2,'Open crystal body')end
 local seams=0
 g.testLines(function(p,n)return {p=p,n=n}end,function(a,b,d)
  assert((b.p-a.p):Cross(d.p-a.p):Dot(a.n)>0,'Culled facet line');seams+=1
 end,low)
 result[low and 'Low'or 'Full']={body=count,seams=seams}
end
c:Destroy();return result
