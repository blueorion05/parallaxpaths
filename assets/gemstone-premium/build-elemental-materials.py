"""PP027: clean authored ice / volcanic gradients, not whole-icon decals."""
from pathlib import Path
from PIL import Image
import math,runpy
ROOT=Path(__file__).parent
def mix(a,b,t):return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
im=Image.new('RGB',(1024,512));p=im.load()
ice=[(30,152,236),(55,189,249),(88,217,252),(22,126,222),(75,199,251),(112,226,253),(42,174,239),(19,111,213),
     (61,188,246),(95,225,252),(42,154,235),(139,236,255),(205,255,255),(246,255,255),(35,189,246),(113,225,255)]
for y in range(512):
 for x in range(1024):
  if x<512:
   u=x/511;v=y/511
   if y<384:
    t=y/383
    c=mix((125,59,66),(45,26,40),t**.68)
    c=mix(c,(167,69,65),.14*math.exp(-((u-.25)/.30)**2-((t-.18)/.36)**2))
    c=mix(c,(44,29,42),.24*(abs(u-.5)*2)**3)
   else:
    # Orange metal/resin ribbon face, amber edge and chromatic side shading.
    v=(y-384)/127
    stops=[(255,145,13),(255,203,66),(255,166,16),(228,83,9),(255,125,11)]
    z=v*4;i=min(3,int(z));c=mix(stops[i],stops[i+1],z-i)
    c=mix(c,(255,219,98),math.exp(-((u-.27)/.13)**2)*.22)
   p[x,y]=c
  elif y<384:
   col=(x-512)//128;row=y//96;u=((x-512)%128)/127;v=(y%96)/95;base=ice[row*4+col]
   c=mix(base,tuple(round(z*.56)for z in base),(.3*u+.7*v)**1.5*.40)
   c=mix(c,(224,255,255),max(0,1-u*.6-v*.7)**2*.42)
   glint=math.exp(-((u*.35+v-.2)/.06)**2)*.12*(1-v)
   p[x,y]=mix(c,(248,255,255),glint)
  else:
   u=(x-512)/511;v=(y-384)/127
   stops=[(115,244,255),(239,255,255),(66,208,250),(24,152,224),(97,235,255)]
   z=v*4;i=min(3,int(z));c=mix(stops[i],stops[i+1],z-i)
   p[x,y]=mix(c,(245,255,255),math.exp(-((u-.27)/.13)**2)*.17)
im.save(ROOT/'elemental-materials.png',optimize=True)
# Reuse the established deterministic triangulator without changing its output file.
source=(ROOT/'build-icon-facets.py').read_text();start=source.index('def triangulate(');end=source.index('\nlandmarks=')
ns={};exec(source[start:end],ns)
landmarks=[(-.72,.36),(-.38,.68),(.01,.70),(.45,.62),(.73,.30),(.77,-.12),(.55,-.56),(.13,-.78),(-.33,-.71),(-.68,-.44),
 (-.48,.24),(-.13,.40),(.23,.29),(.55,.12),(.37,-.14),(.05,-.21),(-.26,-.09),(-.55,-.22),(-.24,-.43),(.18,-.48),(.53,-.39),(-.64,.59),(.20,.53)]
out={}
for low,count in [(False,32),(True,24)]:
 points=[(math.cos(i*math.tau/count),math.sin(i*math.tau/count))for i in range(count)]+landmarks
 tris=ns['triangulate'](points);cells=[]
 for i,t in enumerate(tris):
  x=sum(points[j][0]for j in t)/3;y=sum(points[j][1]for j in t)/3
  # Deliberate top-left light / lower blue depth, fixed coherent neighboring hues.
  depth=max(0,min(1,.48+y*.38-x*.13))
  choices=[7,3,10,0,6,1,4,2,5,9,11]
  slot=max(0,min(len(choices)-1,round(depth*8)+(i%3-1)))
  cells.append(choices[slot])
 out['Low'if low else'Full']={'boundary':count,'points':[[round(x,7),round(y,7)]for x,y in points],'triangles':[[j+1 for j in t]for t in tris],'cells':cells}
def lua(v):
 if isinstance(v,dict):return '{'+','.join(k+'='+lua(x)for k,x in v.items())+'}'
 if isinstance(v,list):return '{'+','.join(lua(x)for x in v)+'}'
 return str(v)
Path('src/continuous/IceCrystalData.luau').write_text('-- Authored broad ice landmarks; closed front/back crystal.\nreturn '+lua(out)+'\n')
print('Atlas 1024x512:',(ROOT/'elemental-materials.png').stat().st_size,'bytes; body faces', {k:len(v['triangles'])*2 for k,v in out.items()})
