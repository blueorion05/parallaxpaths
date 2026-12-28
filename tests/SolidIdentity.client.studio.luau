local R=game.ReplicatedStorage
local copy=R.Continuous.SolidSphere:Clone()
copy.Source=copy.Source:gsub('return Solid%s*$','Solid.testRibbon=ribbon;return Solid')
copy.Parent=R.Continuous
local S=require(copy)
local out={}
for _,amber in {false,true}do
 local vertices,faces={},{}
 S.testRibbon(function(p,n)
  assert(math.abs(n.Magnitude-1)<1e-5,'Invalid smooth normal')
  table.insert(vertices,p);return p
 end,function(a,b,c)table.insert(faces,{a,b,c})end,amber,96)
 local minRing=math.huge
 for i=1,97*25 do minRing=math.min(minRing,vertices[i].Magnitude)end
 assert(math.abs(minRing-1.018)<1e-5,'Wrong close-fit radius')
 local result={innerClearance=minRing-.965,triangles=#faces}
 if amber then
  local minJewel=math.huge
  for i=#faces-55,#faces do local t=faces[i]
   for a=0,10 do for b=0,10-a do
    local p=t[1]*(a/10)+t[2]*(b/10)+t[3]*(1-(a+b)/10)
    minJewel=math.min(minJewel,p.Magnitude)
   end end
  end
  assert(minJewel>.975,'Gemstone intersects shell')
  local c=S.defaultOrientations.Amber.orbit*Vector3.new(math.cos(4.67)*1.12,math.sin(4.67)*1.12,0)+Vector3.zAxis*.075
  assert(c.X>-.3 and c.X<-.05 and c.Y<-.25 and c.Z>1,'Default gem placement is not front-left')
  result.gemstoneClearance=minJewel-.965;result.defaultGemCenter=tostring(c)
 end
 out[amber and 'Amber'or'StarterBlue']=result
end
copy:Destroy();return out
