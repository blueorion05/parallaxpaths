from pathlib import Path
from PIL import Image
import json

root = Path(__file__).parent
raw = json.loads((root/'telemetry.json').read_text(encoding='utf-8'))
rows = {r['label']: json.loads(r['data']['content'][0]['text']) for r in raw}
render = []
for level in (0,1,2,3,5,9):
    b = rows[f'before-{level}-normal-high']
    a = rows[f'after-{level}-normal-high']
    def passes(row):
        children = row['render']['Children']
        if isinstance(children,dict): children = children.values()
        return {p['Name']:p['Sizes'] for p in children}
    bp,ap = passes(b),passes(a)
    render.append(dict(level=level,before=bp,after=ap))
files = []
for file in root.glob('*.jpg'):
    if file.stem in ('test-save','test-patch','save-debug'):
        file.unlink()
        continue
    with Image.open(file) as im:
        im.load()
        files.append(dict(file=file.name,size=list(im.size)))
summary = dict(
    promptId='PP-LIGHTING-001', date='2026-12-08',savedDevelopmentVersion=531,
    saveLocation='Roblox TeamCreate',published=False,
    standard=dict(GlobalShadows=False,Ambient=[145,145,151],OutdoorAmbient=[145,145,151],
        Brightness=1.8,ExposureCompensation=-.1,EnvironmentDiffuseScale=.35,
        EnvironmentSpecularScale=.42,ColorShift_Top=[8,6,2],ColorShift_Bottom=[0,0,0]),
    ownership='One shared module, server/client startup, property-change guards; matching Rojo edit defaults; no per-part changes.',
    preservation=dict(originalPartsCompared=30407,partDifferences=[],mappedSources=135,sourceMismatches=[],
        expectedChangedSources=['ParallaxServer','ParallaxClient','ParallaxLevelRegistry','ParallaxPresentation','ParallaxCelestialPopEnvironment'],
        addedModule='ParallaxLightingStandard',geometryGameplayUI='preserved'),
    verification=dict(
        graphics=['Studio Level01','Studio Level21'],views=['Nexus','Level 1','Level 2','Level 3','Level 5','Level 9'],
        orientations=['normal','sideways','inverted'],
        firstAlignment=dict(horizontalWindowDegrees=24,bestScore=.7813559735522551,
            installedRegression='passed',productionPacketsRouteActive=True,normalAlignedUI=True),
        risingPathInstalledRegression='passed',celestialRingInstalledRegression='passed',
        hazardPhysical=dict(passed=True,orientations=['normal','sideways','inverted','diagonal']),
        hazardVisuals=dict(passed=True,staticDangerRetained=True,lowQuality=True,reduceMotion=True,distanceCull=True,lensZoom=True,removedRoomCleaned=True),
        lifecycle=dict(cycles=10,transitions=60,passed=True,clientShadowOverwriteCorrected=True,serverShadowOverwriteCorrected=True,ambientOverwriteCorrected=True),
        build='rojo build default.project.json -o artifacts/shadow-free-lighting.rbxlx: passed'),
    rendering=dict(matchedHigh=render,afterShadowPass='absent in all captured final samples',
        lowBeforeShadowPass='already absent',performanceClaim='No measured FPS or frame-time claim.'),
    methodology=dict(normalComparisons='Baseline values replayed in an ephemeral client with standard temporarily stubbed; final source restored and parity/fresh-start checked before save. Camera transforms/FOV matched except equivalent Nexus low spawn.',
        gravity='Production camera and acknowledged scripted sphere Begin/Update/End packets; reset entry for each orientation; no native gesture claim.',
        enclosed='Staged client inspection camera inside the Level 5 sanctuary, with camera roll. Not native passage traversal; MovementGuard remained active.',
        variation='Particle phase, avatar animation, warm mesh readiness, timers and view-dependent batching vary. Last label wins in rendering summary; raw attempts retained.'),
    restoration=dict(mode='Edit',profile='Manual',graphics='Automatic',originalEditCamera=True,fixturesRemaining=[],temporaryBaselineModuleRemoved=True),
    limitations=['Physical devices','Multiplayer','Production performance','Complete native optical/passage traversal not repeated','Native mouse/touch gravity gestures not repeated'],
    imagesVerified=files,
)
(root/'summary.json').write_text(json.dumps(summary,indent=2)+'\n',encoding='utf-8')
print(json.dumps(dict(imagesVerified=len(files),telemetrySamples=len(rows),savedDevelopmentVersion=531,rendering=render),indent=2))
