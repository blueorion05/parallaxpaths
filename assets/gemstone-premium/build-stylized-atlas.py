"""Purpose-authored cartoon material swatches, not a sphere/icon decal or noise map."""
from PIL import Image, ImageDraw
from pathlib import Path
import math, json
ROOT=Path(__file__).parent
palette=['#dc91f5','#ed91d7','#fb9bd5','#ec6cbb','#b58af4','#9179f5','#5e9aef','#59cce9',
         '#75e8ca','#a5e998','#ffe382','#ffc17f','#c7abfa','#8ab5f8','#e5c1fa','#ffffff']
def rgb(s):return tuple(bytes.fromhex(s[1:]))
def mix(a,b,t):return tuple(round(x+(y-x)*t)for x,y in zip(a,b))
im=Image.new('RGB',(1024,512));px=im.load()
for y in range(512):
 for x in range(512):
  t=y/511;fill=mix((80,206,95),(0,106,79),t**.82)
  soft=max(0,1-((x/511-.32)**2+(y/511-.24)**2)*1.8)
  px[x,y]=mix(fill,(86,216,114),soft*.10)
 # Sixteen deliberate jewel palette cells, each a clean directional gradient.
 for x in range(512,1024):
  if y<384:
   col=(x-512)//128;row=y//96;u=((x-512)%128)/127;v=(y%96)/95
   base=rgb(palette[row*4+col]);highlight=max(0,1-u*.7-v*.9)*.38
   color=mix(base,(255,255,255),highlight)
   px[x,y]=mix(color,mix(base,(84,103,170),.17),v*.14)
  else:
   u=(x-512)/511;v=(y-384)/127
   stops=[(229,217,255),(170,237,253),(255,239,171),(255,189,237),(184,225,255)]
   z=u*4;i=min(3,int(z));c=mix(stops[i],stops[i+1],z-i)
   px[x,y]=mix(c,(255,255,255),.12+.32*math.sin(v*math.pi)**4)
# Fixed, sparse mineral silhouettes mostly below/left of the hero leaf.
shapes=[([(35,255),(57,228),(76,248),(63,293),(83,323),(57,347),(32,316)],(22,155,102),.18),
        ([(70,365),(112,337),(132,366),(116,395),(144,430),(116,455),(75,420)],(75,198,124),.16),
        ([(158,398),(184,363),(201,389),(195,434),(221,454),(194,479),(167,451)],(55,183,116),.19),
        ([(26,171),(45,147),(56,174),(47,209),(61,225),(44,244),(31,211)],(119,228,135),.15)]
for points,color,opacity in shapes:
 mask=Image.new('L',im.size);ImageDraw.Draw(mask).polygon(points,fill=round(opacity*255))
 im=Image.composite(Image.new('RGB',im.size,color),im,mask)
im.save(ROOT/'icon-stylized-atlas.png',optimize=True)
(ROOT/'icon-atlas-palette.json').write_text(json.dumps(palette,indent=2))
print('1024x512 stylized atlas:',(ROOT/'icon-stylized-atlas.png').stat().st_size,'bytes')
