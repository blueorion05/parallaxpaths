"""Extract official PP-SPHERE-003 artwork without redrawing or recoloring it.

Body centres/diameters are measured in source pixels; orbit bounds do not set scale.
Small disconnected alpha debris at cell edges is excluded, keeping original alpha.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import hashlib, json
import numpy as np
def label(mask):
    labels=np.zeros(mask.shape,dtype=np.int32); count=0
    h,w=mask.shape
    for y,x in zip(*np.where(mask)):
        if labels[y,x]: continue
        count+=1; labels[y,x]=count; stack=[(int(x),int(y))]
        while stack:
            xx,yy=stack.pop()
            for nx,ny in ((xx-1,yy),(xx+1,yy),(xx,yy-1),(xx,yy+1)):
                if 0<=nx<w and 0<=ny<h and mask[ny,nx] and not labels[ny,nx]:
                    labels[ny,nx]=count;stack.append((nx,ny))
    return labels,count

def binary_dilation(mask,iterations):
    return np.array(Image.fromarray(mask.astype('uint8')*255).filter(ImageFilter.MaxFilter(iterations*2+1)))>0

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets' / 'sphere-collection'
OUT.mkdir(exist_ok=True)
SHEETS = [
    ('01_27_54 PM-1', 4, ['StarterBlue','Amber','Jade','Frostbite','Magma','TwinOrbit','Aurora','OceanHeart'],
     [(210,338,282),(552,338,284),(895,338,286),(1246,338,284),(209,731,286),(552,731,286),(895,731,286),(1246,731,286)]),
    ('01_27_55 PM-2', 2, ['RoyalAmethyst','CelestialRoyal','RoyalBlossom','ImperialPearl'],
     [(442,257,452),(1015,257,452),(442,783,466),(1015,783,466)]),
    ('01_27_57 PM-3', 3, ['CyberCore','Prismatic','Mastermind','Singularity','Sakura','CandyPop'],
     [(258,296,366),(727,296,366),(1201,296,366),(258,758,382),(727,758,382),(1201,758,382)]),
]
manifest = {}
old = json.loads((OUT/'manifest.json').read_text()) if (OUT/'manifest.json').exists() else {}
preview = Image.new('RGB', (1200, 940), '#242a43')
draw = ImageDraw.Draw(preview)
for suffix, columns, names, bodies in SHEETS:
    source = next((ROOT/'assets').glob('*'+suffix+'.png'))
    sheet = Image.open(source).convert('RGBA')
    # Source sheets use generous vertical gutters; preserve all ornaments.
    cuts = {4:[0,375,720,1064,1448], 2:[0,716,1448], 3:[0,479,950,1448]}[columns]
    for index, (name, (cx,cy,diameter)) in enumerate(zip(names,bodies)):
        row, col = divmod(index, columns)
        # Neighbouring orbits interleave in X while staying disconnected in alpha.
        # Overlap the crop windows, then select the full connected silhouette.
        cell = (max(0,cuts[col]-48), 0 if row==0 else 527, min(sheet.width,cuts[col+1]+48), 527 if row==0 else 1086)
        crop = sheet.crop(cell)
        alpha = np.array(crop.getchannel('A'))
        labels, count = label(alpha >= 8)
        sizes = np.bincount(labels.ravel()); sizes[0]=0
        seed=labels[int(cy-cell[1]),int(cx-cell[0])]
        primary = labels == (seed or sizes.argmax())
        # Keep the main artwork and its antialiasing, plus purposeful nearby accents.
        keep = binary_dilation(primary, iterations=3) & ((labels==0)|primary)
        for part in range(1,count+1):
            if sizes[part] < 12: continue
            ys,xs = np.where(labels==part)
            if (xs.min()==0 or ys.min()==0 or xs.max()==crop.width-1 or ys.max()==crop.height-1) and not np.any(primary[ys,xs]): continue
            gx,gy = xs.mean()+cell[0],ys.mean()+cell[1]
            if abs(gx-cx)<diameter*.7 and abs(gy-cy)<diameter*.62:
                keep |= binary_dilation(labels==part,iterations=2) & ((labels==0)|(labels==part))
        rgba = np.array(crop); rgba[:,:,3] = np.where(keep,alpha,0)
        clean = Image.fromarray(rgba)
        scale = 344/diameter
        # Whole-cell affine placement keeps body size and centre consistent.
        output = clean.transform((512,512),Image.Transform.AFFINE,
            (1/scale,0,cx-cell[0]-256/scale,0,1/scale,cy-cell[1]-256/scale),Image.Resampling.BICUBIC)
        # Preserve an existing upload byte-for-byte when broader segmentation only
        # changes subpixel rounding. Re-upload only materially repaired silhouettes.
        old_cell=(cuts[col],cell[1],cuts[col+1],cell[3])
        old_crop=sheet.crop(old_cell); old_alpha=np.array(old_crop.getchannel('A'))
        old_labels,old_count=label(old_alpha>=8)
        old_sizes=np.bincount(old_labels.ravel());old_sizes[0]=0
        old_keep=binary_dilation(old_labels==old_sizes.argmax(),iterations=3)
        for part in range(1,old_count+1):
            if old_sizes[part]<12:continue
            ys,xs=np.where(old_labels==part);gx,gy=xs.mean()+old_cell[0],ys.mean()+old_cell[1]
            if abs(gx-cx)<diameter*.7 and abs(gy-cy)<diameter*.62:old_keep|=binary_dilation(old_labels==part,iterations=2)
        old_rgba=np.array(old_crop);old_rgba[:,:,3]=np.where(old_keep,old_alpha,0)
        old_output=Image.fromarray(old_rgba).transform((512,512),Image.Transform.AFFINE,
            (1/scale,0,cx-old_cell[0]-256/scale,0,1/scale,cy-old_cell[1]-256/scale),Image.Resampling.BICUBIC)
        new_pixels=np.array(output).astype('float32');old_pixels=np.array(old_output).astype('float32')
        # RGB hidden beneath zero alpha is not visible artwork and must not cause
        # an otherwise unchanged asset to be uploaded again.
        new_visible=new_pixels[:,:,:3]*new_pixels[:,:,3:4]/255
        old_visible=old_pixels[:,:,:3]*old_pixels[:,:,3:4]/255
        repaired_pixels=int((np.any(np.abs(new_visible-old_visible)>8,axis=2)|(np.abs(new_pixels[:,:,3]-old_pixels[:,:,3])>8)).sum())
        reused_sampling=repaired_pixels<=16
        if reused_sampling:output=old_output
        assert output.getchannel('A').getextrema() == (0,255)
        box = output.getbbox()
        assert box[0]>0 and box[1]>0 and box[2]<512 and box[3]<512, (name,box)
        path = OUT/(name+'.png'); output.save(path)
        sha = hashlib.sha256(path.read_bytes()).hexdigest()
        item = dict(file=path.name,source=source.name,cell=cell,bodyCenter=[cx,cy],bodyDiameter=diameter,
                    canvas=512,targetBodyDiameter=344,bounds=box,sha256=sha,imageId=None,
                    repairedPixels=repaired_pixels,reusedSampling=reused_sampling)
        if old.get(name,{}).get('sha256')==sha: item.update({k:v for k,v in old[name].items() if k in ('imageId','decalId','moderation','loadVerified')})
        verified_path=OUT/'verified-assets.json'
        if verified_path.exists():
            record=json.loads(verified_path.read_text()).get(name,{})
            if record.get('sha256')==sha: item.update(record)
        manifest[name]=item
        i=len(manifest)-1; x=(i%6)*200; y=(i//6)*310
        thumb=output.resize((200,200),Image.Resampling.LANCZOS)
        preview.paste(thumb,(x,y+35),thumb);draw.text((x+10,y+240),name,fill='white')
(OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
preview.save(OUT/'contact-sheet.png')
print('Extracted and verified alpha for',len(manifest),'icons')
