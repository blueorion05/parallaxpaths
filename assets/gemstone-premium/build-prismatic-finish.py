"""PP026 dedicated stylized crystal, pastel jewelry and polished bezel atlas.
Does not read or change any approved Jade resource or use an official icon decal.
"""
from PIL import Image
from pathlib import Path
import math
ROOT=Path(__file__).parent
palette=['#c342f1','#f13cbb','#ff65c8','#ea2397','#8740e6','#603cea','#1d79e8','#12bee8',
         '#16cfab','#70df5b','#ffdb34','#ff9a31','#aa71f0','#338ef1','#dd8cf4','#ffffff']
def rgb(s):return tuple(bytes.fromhex(s[1:]))
def mix(a,b,t):return tuple(round(x+(y-x)*t)for x,y in zip(a,b))
im=Image.new('RGB',(1024,512));p=im.load()
for y in range(512):
 for x in range(1024):
  if x>=512 and y<384:
   col=(x-512)//128;row=y//96;u=((x-512)%128)/127;v=(y%96)/95
   base=rgb(palette[row*4+col])
   depth=(.32*u+.68*v)**1.7
   c=mix(base,tuple(round(a*.30)for a in base),depth*.70)
   incident=max(0,1-u*.55-v*.65)**2*.62
   # Clean colored internal shoulder plus a narrow directional softbox reflection.
   c=mix(c,(255,255,255),incident)
   stripe=math.exp(-((u*.62+v-.43)/.055)**2)*.18*(1-v)
   p[x,y]=mix(c,(241,246,255),stripe)
  elif x>=512:
   u=(x-512)/511;v=(y-384)/127
   stops=[(217,177,255),(255,174,225),(156,226,255),(255,231,156),(217,177,255)]
   z=u*4;i=min(3,int(z));c=mix(stops[i],stops[i+1],z-i)
   b=v*2*math.pi
   c=mix(c,tuple(round(a*.67)for a in c),.22*(.5-.5*math.sin(b)))
   face=math.exp(-((v-.26)/.16)**2)*.23
   edge=math.exp(-((v-.03)/.035)**2)*.40+math.exp(-((v-.51)/.035)**2)*.23
   p[x,y]=mix(c,(255,255,255),min(.65,face+edge))
  elif y<384:
   col=x//256;row=y//192;u=(x%256)/255;v=(y%192)/191
   base=[(91,221,255),(246,245,255),(240,141,241),(255,220,138)][row*2+col]
   c=mix(base,tuple(round(a*.40)for a in base),(.25*u+.75*v)**1.5*.55)
   p[x,y]=mix(c,(255,255,255),max(0,1-u*.65-v*.8)**2*.72)
  else:
   u=x/511;v=(y-384)/127
   # Neutral material chart is tinted purple on the complete closed bezel.
   value=.57+.43*(1-v)**.65
   c=(round(255*value),)*3
   glint=math.exp(-((v-.18)/.04)**2)*.42
   p[x,y]=mix(c,(255,255,255),glint)
im.save(ROOT/'prismatic-finish-atlas.png',optimize=True)
print('Prismatic-only atlas 1024x512:',(ROOT/'prismatic-finish-atlas.png').stat().st_size,'bytes')
