from PIL import Image, ImageDraw, ImageFilter
import math
from pathlib import Path

SIZE = 1024
img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 255))
px = img.load()

def smooth(a, b, x):
    t = max(0.0, min(1.0, (x-a)/(b-a)))
    return t*t*(3-2*t)

def mix(a,b,t): return tuple(round(x*(1-t)+y*t) for x,y in zip(a,b))

# Each quadrant is a purpose-authored material chart: Aurora body, interior light,
# Ocean Heart water, and sculpted wave/foam. No icon pixels or decals are used.
for y in range(SIZE):
    for x in range(SIZE):
        u,v=x/SIZE,y/SIZE
        if u < .5 and v < .5:
            # Deep blue-violet shell. A controlled cyan atmosphere sits below the
            # upper lavender region; vertex shading supplies the spherical rolloff.
            qx,qy=u*2,v*2
            upper=mix((37,31,117),(83,48,176),smooth(.18,.86,1-qy))
            center=mix(upper,(16,85,155),smooth(.40,.61,qy))
            lower=mix(center,(13,26,104),smooth(.68,.98,qy))
            px[x,y]=(*lower,255)
        elif u >= .5 and v < .5:
            # Luminous aurora curtain swatch, with a cool green-to-cyan inner glow.
            qx,qy=(u-.5)*2,v*2
            wave=.50+.19*math.sin(qx*math.tau*2.1+.35)+.07*math.sin(qx*math.tau*4.0)
            d=abs(qy-wave)
            alpha=round(218*math.exp(-((d/.165)**2)) + 65*math.exp(-((d/.33)**2)))
            tint=mix((73,54,224),(42,255,184),smooth(.08,.92,qx))
            tint=mix(tint,(87,242,255),.20*math.sin(qx*math.tau)**2)
            px[x,y]=(*tint,min(238,alpha))
        elif u < .5 and v >= .5:
            # Turquoise water body with a broad top light and quiet submerged bands.
            qx,qy=u*2,(v-.5)*2
            deep=mix((0,75,135),(0,126,174),smooth(.34,.96,qy))
            surface=mix((0,183,213),(13,214,218),smooth(.03,.46,qy))
            c=mix(surface,deep,.39 + .16*math.sin(qx*math.tau*2+qy*3))
            glint=math.exp(-(((qx-.28)/.19)**2+((qy-.20)/.12)**2))
            c=mix(c,(182,255,255),.40*glint)
            current=.5+.5*math.sin(qx*math.tau*2.0+qy*8.0)
            c=mix(c,(20,232,233),.075*current**6)
            px[x,y]=(*c,255)
        else:
            # Ocean wave and foam chart: bright turquoise body, soft white crest,
            # transparent troughs. The mesh still carries the sculpted wave profile.
            qx,qy=(u-.5)*2,(v-.5)*2
            wave=.50+.19*math.sin(qx*math.tau*2)+.06*math.sin(qx*math.tau*5+.5)
            d=abs(qy-wave)
            crest=math.exp(-((d/.045)**2))
            body=mix((0,116,196),(38,219,229),smooth(.10,.78,qy))
            c=mix(body,(239,255,255),.95*crest)
            c=mix(c,(112,239,255),.30*math.exp(-((d/.13)**2)))
            px[x,y]=(*c,255)

# Gentle authored gloss accents on both body charts (baked, fixed, not a pulse).
img=img.filter(ImageFilter.GaussianBlur(.22))
out=Path(__file__).with_name("aurora-ocean-material.png")
img.save(out,optimize=True)
print(f"{out} {out.stat().st_size} bytes {SIZE}x{SIZE}")
