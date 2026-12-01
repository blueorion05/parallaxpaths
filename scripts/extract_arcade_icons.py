"""Extract the second official collection without redrawing or recoloring it."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
import hashlib, json

root=Path(__file__).resolve().parents[1]
source=root/'assets'/'Cute Game UI Icon Sheet.png'
dest=root/'assets'/'ui-arcade';dest.mkdir(exist_ok=True)
sheet=Image.open(source).convert('RGBA')
cells={
    'VIPCrown':(20,90,380,435),'SpeedCoil':(380,90,720,435),
    'JumpCoil':(725,95,1060,435),'DualCoil':(1060,85,1405,435),
    'HintTicket':(1405,95,1774,435),'SkipTicket':(10,470,385,815),
    'Watch':(385,475,720,815),'Drive':(725,475,1055,815),
    'CompletionTrophy':(1055,470,1405,815),'AuroraSphere':(1405,470,1774,815),
}
optical={'VIPCrown':1,'SpeedCoil':1.08,'JumpCoil':1.08,'DualCoil':1.08,
    'HintTicket':1,'SkipTicket':1,'Watch':1.06,'Drive':1.1,'CompletionTrophy':1.12,'AuroraSphere':1.2}
manifest={}
old=json.loads((dest/'manifest.json').read_text()) if (dest/'manifest.json').exists() else {}
preview=Image.new('RGB',(1000,440),'#d4bdec');draw=ImageDraw.Draw(preview)
for i,(name,cell) in enumerate(cells.items()):
    crop=sheet.crop(cell)
    if name in ('SpeedCoil','CompletionTrophy'):
        # These authored cells share an edge with a neighbouring outline. Keep
        # the icon's connected silhouette and its original antialiased fringe.
        alpha=crop.getchannel('A');pixels=alpha.load();w,h=crop.size
        seen=set();keep=Image.new('L',crop.size);kp=keep.load()
        for yy in range(h):
            for xx in range(w):
                if pixels[xx,yy]<8 or (xx,yy) in seen:continue
                component=[];queue=[(xx,yy)];seen.add((xx,yy))
                while queue:
                    x,y=queue.pop();component.append((x,y))
                    for nx,ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
                        if 0<=nx<w and 0<=ny<h and (nx,ny)not in seen and pixels[nx,ny]>=8:
                            seen.add((nx,ny));queue.append((nx,ny))
                if len(component)>=500:
                    for x,y in component:kp[x,y]=255
        keep=keep.filter(ImageFilter.MaxFilter(5))
        clean=Image.new('RGBA',crop.size);clean.paste(crop,(0,0),keep);crop=clean
    box=crop.getchannel('A').point(lambda x:255 if x>=8 else 0).getbbox()
    art=crop.crop(box)
    scale=448/max(art.size)
    size=tuple(round(v*scale) for v in art.size)
    art=art.resize(size,Image.Resampling.LANCZOS)
    output=Image.new('RGBA',(512,512));output.paste(art,((512-size[0])//2,(512-size[1])//2))
    file=dest/(name+'.png');output.save(file)
    digest=hashlib.sha256(file.read_bytes()).hexdigest()
    item={'file':name+'.png','source':source.name,'sourceCell':cell,'contentBounds':box,'size':512,'padding':32,
        'sha256':digest,'opticalScale':optical[name],'assetId':None,'decalId':None}
    if old.get(name,{}).get('sha256')==digest:
        for key in ('assetId','decalId','moderation'):item[key]=old[name].get(key)
    manifest[name]=item
    thumb=output.resize((180,180),Image.Resampling.LANCZOS)
    x=(i%5)*200+10;y=(i//5)*220+5
    preview.paste(thumb,(x,y),thumb);draw.text((x,y+185),name,fill='#41253d')
(dest/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
preview.save(dest/'preview.png')
print('Extracted 10 official transparent 512x512 icons; optical metadata recorded.')
