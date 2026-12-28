"""PP025: deterministic stylized gemstone materials. No icon decal or photo input."""
from PIL import Image, ImageDraw
from pathlib import Path
import math
ROOT=Path(__file__).parent
palette=['#c342f1','#f13cbb','#ff65c8','#ea2397','#8740e6','#603cea','#1d79e8','#12bee8',
         '#16cfab','#70df5b','#ffdb34','#ff9a31','#aa71f0','#338ef1','#dd8cf4','#ffffff']
def mix(a,b,t):return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
im=Image.new('RGB',(1024,512));px=im.load()
for y in range(512):
 for x in range(512):
  u=x/511;v=y/511
  c=mix((39,208,80),(0,94,71),v**.82)
  edge=max(0,1-math.sqrt((u-.5)**2+(v-.5)**2)/.71)
  nz=math.sqrt(max(0,1-((u-.5)*2)**2-((v-.5)*2)**2))
  c=mix(c,(0,72,59),(1-nz)**2*.46)
  shoulder=math.exp(-((u-.29)/.25)**2-((v-.22)/.30)**2)
  c=mix(c,(101,237,116),shoulder*.22)
  bottom=math.exp(-((u-.50)/.43)**2-((v-.91)/.13)**2)
  px[x,y]=mix(c,(0,178,125),bottom*.24)
 for x in range(512,1024):
  if y<384:
   col=(x-512)//128;row=y//96;u=((x-512)%128)/127;v=(y%96)/95
   base=tuple(bytes.fromhex(palette[row*4+col][1:]))
   # Saturated face interior; bright incident edge and chromatic opposite edge.
   c=mix(base,tuple(round(z*.36) for z in base),(.30*u+.70*v)**1.5*.72)
   shoulder=max(0,1-u*.55-v*.65)**2*.70
   px[x,y]=mix(c,(255,255,255),shoulder)
  else:
   u=(x-512)/511;v=(y-384)/127
   stops=[(213,159,252),(118,226,252),(255,226,126),(255,148,221),(142,197,255)]
   z=u*4;i=min(3,int(z));c=mix(stops[i],stops[i+1],z-i)
   px[x,y]=mix(c,(255,255,255),.09+.25*math.sin(v*math.pi)**8)
for points,c,opacity in [
 ([(35,255),(57,228),(76,248),(63,293),(83,323),(57,347),(32,316)],(25,164,104),.11),
 ([(70,365),(112,337),(132,366),(116,395),(144,430),(116,455),(75,420)],(61,208,130),.12),
 ([(158,398),(184,363),(201,389),(195,434),(221,454),(194,479),(167,451)],(47,191,115),.12),
 ([(26,171),(45,147),(56,174),(47,209),(61,225),(44,244),(31,211)],(119,228,135),.09)]:
 mask=Image.new('L',im.size);ImageDraw.Draw(mask).polygon(points,fill=round(opacity*255))
 im=Image.composite(Image.new('RGB',im.size,c),im,mask)
im.save(ROOT/'icon-polished-atlas.png',optimize=True)
print('1024x512 polished atlas:',(ROOT/'icon-polished-atlas.png').stat().st_size,'bytes')
