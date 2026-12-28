"""PP028: sphere UV material for molten channels and warm volcanic sections.
No icon pixels, photographs, random noise or changes to approved Frostbite assets.
"""
from pathlib import Path
import numpy as np
from PIL import Image
import math
ROOT=Path(__file__).parent
paths=[
 [[.29,.32,.026],[.20,-.02,.040],[-.10,-.08,.034],[-.21,-.31,.025],[-.35,-.57,.034],[-.49,-.69,.025],[-.33,-.87,.014]],
 [[.29,.32,.025],[.13,.42,.018],[-.03,.40,.014],[-.10,.48,.012],[-.28,.55,.011],[-.39,.61,.004]],
 [[.29,.32,.026],[.54,.40,.024],[.57,.60,.016],[.61,.74,.008]],
 [[.54,.40,.023],[.74,.28,.017],[.83,.11,.014],[.95,.08,.006]],
 [[.83,.11,.013],[.80,-.08,.010],[.85,-.24,.004]],
 [[-.49,-.69,.024],[-.66,-.68,.016],[-.79,-.54,.006]],
 [[-.35,-.57,.025],[-.13,-.60,.017],[.03,-.76,.014],[.21,-.82,.012],[.35,-.91,.004]],
 [[-.75,.48,.009],[-.70,.31,.015],[-.77,.13,.010],[-.66,-.02,.012],[-.64,-.24,.004]],
]
W,H=1024,512
u,v=np.meshgrid(np.arange(W)/(W-1),np.arange(H)/(H-1))
a=u*math.tau;b=v*math.pi
nx=np.sin(b)*np.cos(a);ny=np.cos(b);nz=np.sin(b)*np.sin(a)
x=np.where(nz>=0,nx,-nx);y=ny
distance=np.full((H,W),100.);ratio=np.full((H,W),100.)
for path in paths:
 for p,q in zip(path,path[1:]):
  dx,dy=q[0]-p[0],q[1]-p[1]
  t=np.clip(((x-p[0])*dx+(y-p[1])*dy)/(dx*dx+dy*dy),0,1)
  d=np.sqrt((x-p[0]-t*dx)**2+(y-p[1]-t*dy)**2)
  width=p[2]+t*(q[2]-p[2])
  # Restrained curvature in cross-section makes width changes feel molten.
  width*=1+.07*np.sin(t*math.pi)
  distance=np.minimum(distance,d);ratio=np.minimum(ratio,d/width)
def blend(a,c,t):return a*(1-t[...,None])+np.array(c)*t[...,None]
top=np.array([139,69,74]);bottom=np.array([64,36,48])
grade=np.clip(.5+ny*.5,0,1)**.78
rock=bottom+(top-bottom)*grade[...,None]
rock=blend(rock,[48,37,49],(1-np.abs(nz))**3*.20)
rock=blend(rock,[164,57,40],np.exp(-ratio*ratio*.17)*.22)
# Warm depth shading at the rock lip, never a black outline or exterior bloom.
lip=np.exp(-((ratio-1.22)/.25)**2)*.17
rock=blend(rock,[96,35,37],lip)
colors=[(0,[255,250,78]),(.28,[255,244,39]),(.58,[255,183,4]),(.88,[248,83,3]),(1.15,[192,48,15])]
flow=np.zeros((H,W,3))
for j in range(3):flow[:,:,j]=np.interp(ratio,[q[0]for q in colors],[q[1][j]for q in colors])
coverage=np.clip((1.25-ratio)/.22,0,1)
body=rock*(1-coverage[...,None])+flow*coverage[...,None]
atlas=np.zeros((1024,1024,3));atlas[:512]=body
for yy in range(512,640):
 t=(yy-512)/127
 stops=[(255,205,75),(255,148,9),(255,210,76),(255,147,9),(217,72,6),(255,205,75)]
 z=t*5;i=min(4,int(z));col=np.array(stops[i])*(1-(z-i))+np.array(stops[i+1])*(z-i)
 for xx in range(1024):
  shine=math.exp(-((xx/1023-.85)/.09)**2)*.32
  atlas[yy,xx]=col*(1-shine)+np.array([255,234,152])*shine
gem=[(155,80,81),(119,57,69),(61,36,54),(94,46,63)]
for yy in range(640,896):
 t=(yy-640)/255
 for xx in range(1024):
  k=xx//256;s=(xx%256)/255;base=np.array(gem[k]);lit=max(0,1-s*.6-t*.9)**2*.35
  c=base*(1-t*.2);atlas[yy,xx]=c*(1-lit)+np.array([220,151,144])*lit
for yy in range(896,1024):
 t=(yy-896)/127
 value=.70+.30*(1-t)**.5
 atlas[yy,:]=[255*value,255*value,255*value]
# A small clean molten cross-section for the two lightweight animated heat meshes.
for yy in range(896,1024):
 t=(yy-896)/127;hot=max(0,1-abs(t-.5)*2)
 for xx in range(512,1024):
  atlas[yy,xx]=[255,201+49*hot,32+50*hot]
Image.fromarray(np.clip(atlas,0,255).astype(np.uint8),'RGB').save(ROOT/'magma-flow-material.png',optimize=True)
def lua(v):
 if isinstance(v,list):return '{'+','.join(lua(x)for x in v)+'}'
 return str(v)
Path('src/continuous/MagmaFlowData.luau').write_text('-- Icon-derived branch composition and authored channel half-widths.\nreturn '+lua(paths)+'\n')
print('Magma-only atlas 1024x1024:',(ROOT/'magma-flow-material.png').stat().st_size,'bytes')
