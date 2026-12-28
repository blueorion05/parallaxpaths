"""Author front/back crystal topology from deliberate icon landmarks, not random patches."""
from pathlib import Path
from PIL import Image
import math,json
palette=[tuple(bytes.fromhex(c[1:])) for c in json.loads((Path(__file__).parent/'icon-atlas-palette.json').read_text())]
icon=Image.open(Path('assets/sphere-collection/Prismatic.png')).convert('RGBA')
def triangulate(points):
 p=points+[(-8,-4),(8,-4),(0,8)];n=len(points);tris=[(n,n+1,n+2)]
 for k in range(n):
  bad=[]
  for t in tris:
   (ax,ay),(bx,by),(cx,cy)=[p[i]for i in t]
   d=2*(ax*(by-cy)+bx*(cy-ay)+cx*(ay-by))
   if abs(d)<1e-10:continue
   ux=((ax*ax+ay*ay)*(by-cy)+(bx*bx+by*by)*(cy-ay)+(cx*cx+cy*cy)*(ay-by))/d
   uy=((ax*ax+ay*ay)*(cx-bx)+(bx*bx+by*by)*(ax-cx)+(cx*cx+cy*cy)*(bx-ax))/d
   if (p[k][0]-ux)**2+(p[k][1]-uy)**2<=(ax-ux)**2+(ay-uy)**2+1e-9:bad.append(t)
  edges={}
  for t in bad:
   tris.remove(t)
   for a,b in [(t[0],t[1]),(t[1],t[2]),(t[2],t[0])]:
    e=tuple(sorted((a,b)));edges[e]=edges.get(e,0)+1
  for (a,b),count in edges.items():
   if count==1:tris.append((a,b,k))
 return [t for t in tris if all(i<n for i in t)]
landmarks=[(-.65,.48),(-.14,.61),(.28,.66),(.62,.39),(.75,.10),(.54,-.20),(.17,-.18),(-.24,.08),(-.65,.14),(-.77,-.26),(-.51,-.50),(-.13,-.46),(.28,-.59),(.62,-.52),(.05,-.81),(-.44,.73),(.08,.30)]
out={}
for low,count in [(False,32),(True,24)]:
 p=[(math.cos(i*2*math.pi/count),math.sin(i*2*math.pi/count))for i in range(count)]+landmarks
 triangles=triangulate(p);cells=[]
 for t in triangles:
  x=sum(p[i][0]for i in t)/3;y=sum(p[i][1]for i in t)/3
  c=icon.getpixel((round(255+x*166),round(255-y*166)))[:3]
  if min(c)>225:c=(255,225,115)if abs(x)<.4 and -.1<y<.5 else (222,150,242)
  cells.append(min(range(15),key=lambda i:sum((palette[i][j]-c[j])**2 for j in range(3))))
 out['Low'if low else'Full']={'boundary':count,'points':[[round(x,7),round(y,7)]for x,y in p],'triangles':[[i+1 for i in t]for t in triangles],'cells':cells}
def lua(v):
 if isinstance(v,dict):return '{'+','.join(k+'='+lua(a)for k,a in v.items())+'}'
 if isinstance(v,list):return '{'+','.join(lua(a)for a in v)+'}'
 return str(v)
Path('src/continuous/IconCrystalData.luau').write_text('-- Authored icon landmarks and palette indices; front/back closed crystal.\nreturn '+lua(out)+'\n')
print({k:len(v['triangles'])*2 for k,v in out.items()})
