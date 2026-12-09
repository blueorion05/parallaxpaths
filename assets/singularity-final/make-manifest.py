import hashlib,json
from pathlib import Path

root=Path(__file__).parent
ids={'accretion-512.png':'134187332225528','reflections-512.png':'85622929203350',
     'accretion-384.png':'85060698528813','reflections-384.png':'111459164311066',
     'accretion-768.png':'97171989554754','reflections-768.png':'91364813856634'}
assets=[]
for name,asset in ids.items():
    p=root/name
    assets.append(dict(file=name,robloxImageId=asset,resolution=int(name.split('-')[1].split('.')[0]),
                       bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),
                       selected='512' in name))
manifest=dict(task='PP-SPHERE-010',method='Pillow alpha-preserving Lanczos resize; approved artwork unchanged',
              source='../singularity-identity-review/manifest.json',assets=assets,
              selectedResolution=512,comparisonSizesUiPixels=[84,94,168],
              originalsResolution=1254,selectedRawRgbaBytes=2*512*512*4,
              originalRawRgbaBytes=2*1254*1254*4,
              permission=dict(subjectType='Universe',subjectId='10772215833',action='Use',
                  approvedByUser=True,successAssetIds=['134187332225528','85622929203350'],errors=[]),
              readiness='Both selected Image assets Approved/Active; raw probes Success and actual mesh maps visible in development client',
              unchanged=['Official Singularity icon','PP-SPHERE-009 source PNGs','PP-SPHERE-008 golden galaxy'],
              limitations=['Processed SurfaceAppearance packs have no public loaded-state API and are not certified by raw preload.',
                           'Fresh non-owning physical-device client was not available; universe Use grant succeeded.'])
(root/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
print('Manifest written; selected bytes:',sum(a['bytes'] for a in assets if a['selected']))
