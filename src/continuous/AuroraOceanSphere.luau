-- PP-SPHERE-029: icon-authored aurora interior and sculpted ocean-wave jewelry.
-- Cosmetic frames only; shell/input/gameplay orientation remain external.
local Sculpt = require(script.Parent.SphereSculpt)
local Interior = require(script.Parent.EncapsulatedInterior)
local ContentProvider = game:GetService("ContentProvider")
local Module = {}
local tau, rgb, white = math.pi*2, Color3.fromRGB, Color3.new(1,1,1)
local asset = "rbxassetid://77641084834325"
local ready, loading, retryAt, lastError

Module.auroraPresentation = table.freeze({distance=6,viewportScale=1.28,ambient=rgb(132,126,174),
    light=rgb(244,239,255),direction=Vector3.new(-1,-1,-2)})
Module.oceanPresentation = table.freeze({distance=6,viewportScale=1.28,ambient=rgb(126,160,176),
    light=rgb(234,253,255),direction=Vector3.new(-1,-1,-2)})
Module.assetId = asset
local auroraTilt = CFrame.Angles(0,0,math.rad(-20))*CFrame.Angles(math.rad(-76),0,0)
local oceanTilt = CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)

function Module.ensureAssets()
    if ready then return true end
    if retryAt and os.clock()<retryAt then return false,lastError end
    if not loading then
        loading=true
        task.spawn(function()
            local probe=Instance.new("ImageLabel");probe.Image=asset
            local state
            local ok,err=pcall(ContentProvider.PreloadAsync,ContentProvider,{probe},function(_,status)state=status end)
            probe:Destroy()
            ready=ok and state==Enum.AssetFetchStatus.Success
            lastError=not ready and ("Aurora/Ocean material atlas unavailable: "..tostring(err or "fetch failed")) or nil
            retryAt=not ready and os.clock()+5 or nil
            loading=false
        end)
    end
    local deadline=os.clock()+8
    while loading and os.clock()<deadline do task.wait() end
    return ready==true,lastError or (loading and "Aurora/Ocean material readiness timed out" or nil)
end

local function bodyUV(u,v,aurora)
    return Vector2.new((aurora and .018 or .018)+u*.464,(aurora and .018 or .518)+v*.464)
end
local function effectUV(u,v,aurora)
    return Vector2.new(.518+u*.464,(aurora and .018 or .518)+v*.464)
end
local function sphere(u,v,r)
    local a,b=u*tau,v*math.pi
    local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
    return n*r,n
end

local function make(add,factory,name,author,policy,transparency,low,material)
    local v,f,finish=factory();author(v,f)
    local part,resource=finish(name)
    part:SetAttribute("SphereFrame",policy or "Body")
    part:SetAttribute("AuroraOceanTier",low and "Full" or "Both")
    part:SetAttribute("VisibleTransparency",transparency or 0)
    part.Transparency=transparency or 0
    if name=="OceanHeartFrame" or name=="OceanHeartDepth" or name=="OceanWaveRing" or name=="OceanWaveRingLow" or name=="OceanFoamCrest" or name=="OceanFoamCurls" or name:find("AuroraCurtain") then part.DoubleSided=true end
    if material then part.Color=material end
    local authoredColor=name:find("AuroraCurtain") or name=="AuroraOrbit" or name=="AuroraLowOrbit" or name=="AuroraDiamond"
        or name=="OceanHeartFrame" or name=="OceanHeartDepth" or name=="OceanWaveRing" or name=="OceanWaveRingLow" or name=="OceanFoamCrest" or name=="OceanFoamCurls"
    if not authoredColor then
        local appearance=script:FindFirstChild("MaterialSurface")
        if appearance then local clone=appearance:Clone();clone.AlphaMode=Enum.AlphaMode.Transparency;clone.Parent=part end
    end
    if authoredColor then part.Material=Enum.Material.SmoothPlastic end
    add(part,resource)
    return part
end

local function body(v,f,id,low)
    local aurora=id=="Aurora"
    Sculpt.grid(v,f,low and 40 or 56,low and 20 or 28,function(u,w)
        local p,n=sphere(u,w,.965)
        local base
        if aurora then
            local band=math.clamp((n.Y+.8)/1.65,0,1)
            base=rgb(25,27,111):Lerp(rgb(66,43,166),band^.7)
            base=base:Lerp(rgb(21,112,159),math.exp(-((n.Y-.06)/.33)^2)*.42)
        else
            local band=math.clamp((n.Y+.9)/1.75,0,1)
            base=rgb(0,77,139):Lerp(rgb(0,184,209),band^.78)
            base=base:Lerp(rgb(16,218,219),math.exp(-((n.Y-.47)/.40)^2)*.23)
        end
        return p,n,base,bodyUV(u,w,aurora)
    end)
end

local function reflection(v,f,color,aurora)
    local h=Vector3.new(-.47,.61,.64).Unit
    local right=Vector3.new(h.Z,0,-h.X).Unit
    local up=h:Cross(right).Unit
    Sculpt.grid(v,f,40,8,function(u,w)
        local a=u*tau
        local x,y=math.cos(a)*w*(aurora and .34 or .37),math.sin(a)*w*(aurora and .18 or .20)
        local n=(h+right*x+up*y).Unit
        local core=math.clamp(1-(x/.26)^2-(y/.14)^2,0,1)^1.4
        local glow=.28*(1-w*w)^1.5
        return n*1.006,n,color:Lerp(white,core^.45),nil,glow+core*.53
    end,true)
end

local function auroraCurtain(v,f,index,low)
    -- A closed, translucent ribbon lives well beneath the colored shell. Its
    -- meridians descend and drift sideways like folded northern-light curtains.
    local phase=({.77,1.57,2.37})[index]
    local radius=({.90,.925,.945})[index]
    local around=low and 32 or 48
    local down=low and 6 or 10
    local palette=({rgb(34,255,151),rgb(0,231,255),rgb(197,75,255)})[index]
    Sculpt.grid(v,f,around,down,function(u,w)
        -- Three separate front-facing curtain arcs keep the colored bands
        -- readable through the translucent shell instead of stacking full wraps.
        local longitude=(u-.5)*1.8+phase
        local latitude=1.38-w*1.94
        local drift=.14*math.sin(longitude*2.0+phase)+.055*math.sin(longitude*4.0-phase)
        latitude+=drift*(.25+w*.75)
        longitude+=.10*math.sin(w*math.pi*2+phase)
        local r=radius+.012*math.sin(longitude*3+phase+w*4)
        local n=Vector3.new(math.cos(latitude)*math.cos(longitude),math.sin(latitude),math.cos(latitude)*math.sin(longitude))
        local edge=math.sin(w*math.pi)^.48
        local fold=.78+.22*math.cos(longitude*3+phase+w*2)
        local color=palette:Lerp(rgb(235,255,250),math.clamp(.08+.16*fold,0,.30))
        return n*r,n,color,nil,edge*(.88+.10*fold)
    end,true)
end

local function auroraOrbit(v,f,low)
    local tilt=auroraTilt
    local major,radial,axial=1.115,.093,.032
    Sculpt.grid(v,f,low and 40 or 64,low and 8 or 12,function(u,w)
        local a,b=u*tau,w*tau
        local radialN=Vector3.new(math.cos(a),math.sin(a),0)
        local r=major+radial*math.cos(b)
        local p=radialN*r+Vector3.zAxis*(axial*math.sin(b))
        local n=radialN*math.cos(b)+Vector3.zAxis*math.sin(b)
        local face=math.max(0,math.sin(b))
        local tint=rgb(151,131,248):Lerp(rgb(244,225,255),.18+.52*face^8)
        tint=tint:Lerp(rgb(106,92,205),.20*(1-face))
        return tilt*p,tilt:VectorToWorldSpace(n),tint,effectUV(u,w,true)
    end)
end

local function diamond(v,f,center,roll,low)
    local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(roll or -2))
    local sx,sy=.148,.245
    local outline={Vector2.new(0,sy),Vector2.new(sx*.40,sy*.52),Vector2.new(sx,.02),
        Vector2.new(sx*.43,-sy*.54),Vector2.new(0,-sy),Vector2.new(-sx*.43,-sy*.54),
        Vector2.new(-sx,.02),Vector2.new(-sx*.40,sy*.52)}
    local function ring(scale,z)
        local out={};for i,q in outline do out[i]=Vector3.new(q.X*scale,q.Y*scale,z)end;return out
    end
    local outer,bevel,inner=ring(1,0),ring(.87,.034),ring(.72,.054)
    local rear,back=ring(.89,-.048),ring(.70,-.070)
    local frame={rgb(114,73,203),rgb(230,198,255),rgb(255,232,255),rgb(164,107,226)}
    local gem={rgb(255,165,234),rgb(255,227,255),rgb(216,132,255),rgb(255,193,242)}
    local function vert(q,c) return v(pose:PointToWorldSpace(q),pose:VectorToWorldSpace(Vector3.zAxis),c,effectUV(.25+q.X/(sx*2),.42-q.Y/(sy*2),true)) end
    local function join(a,b,colors)
        for i=1,#a do local j=i%#a+1
            f(vert(a[i],colors[i%#colors+1]),vert(a[j],colors[i%#colors+1]),vert(b[i],colors[i%#colors+1]))
            f(vert(b[i],colors[i%#colors+1]),vert(a[j],colors[i%#colors+1]),vert(b[j],colors[i%#colors+1]))
        end
    end
    join(outer,bevel,frame);join(bevel,inner,{rgb(222,176,255),rgb(255,236,255),rgb(186,126,245),rgb(244,197,255)})
    join(outer,rear,frame);join(rear,back,frame)
    local frontTip=Vector3.new(0,.012,.126);local rearTip=Vector3.new(0,0,-.105)
    for i=1,#inner do local j=i%#inner+1
        local color=gem[(i-1)%#gem+1]
        f(vert(inner[i],color),vert(inner[j],color:Lerp(white,.22)),vert(frontTip,color:Lerp(white,.12)))
        f(vert(back[j],color:Lerp(rgb(121,69,191),.3)),vert(back[i],color:Lerp(rgb(121,69,191),.3)),vert(rearTip,rgb(183,111,220)))
    end
    -- Sidewall closes the elongated jewel from every camera angle.
    for i=1,#outer do local j=i%#outer+1
        f(vert(outer[i],frame[i%4+1]),vert(rear[i],frame[i%4+1]),vert(outer[j],frame[i%4+1]))
        f(vert(outer[j],frame[i%4+1]),vert(rear[i],frame[i%4+1]),vert(rear[j],frame[i%4+1]))
    end
end

local function heartPoint(t,scale)
    local x=16*math.sin(t)^3/17
    local y=(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))/17
    return Vector2.new(x*.35*scale,y*.34*scale)
end
local function heartMesh(v,f,mode)
    local n=Vector3.new(.33,.14,.933).Unit
    local right=Vector3.yAxis:Cross(n).Unit
    local up=n:Cross(right).Unit
    local origin=Vector3.zero
    local pose=CFrame.fromMatrix(origin,right,up,n)
    local count=40;local outer,inner,back={},{},{}
    local function point(q,z)
        local d=right*q.X+up*q.Y
        local surface=n*math.sqrt(math.max(.01,.965^2-d:Dot(d)))
        return pose:PointToWorldSpace(surface+d+n*z)
    end
    for i=0,count-1 do
        local t=i/count*tau
        outer[i+1]=heartPoint(t,1.12);inner[i+1]=heartPoint(t,.80);back[i+1]=heartPoint(t,.98)
    end
    local function vert(q,z,c)
        local p=point(q,z)
        local normal=(p-origin).Unit
        return v(p,normal,c,effectUV(.5+q.X/.9,.5-q.Y/.85,false))
    end
    if mode=="frame" then
        -- Bright sculpted outer lip and inner white/cyan bevel.
        local lip={rgb(216,255,255),white,rgb(99,238,255),rgb(235,255,255)}
        for i=1,count do local j=i%count+1
            f(vert(outer[i],.006,lip[i%4+1]),vert(outer[j],.006,lip[i%4+1]),vert(inner[i],.025,lip[i%4+1]))
            f(vert(inner[i],.025,lip[i%4+1]),vert(outer[j],.006,lip[i%4+1]),vert(inner[j],.025,lip[i%4+1]))
            f(vert(outer[i],.006,rgb(41,171,212)),vert(back[i],-.065,rgb(41,171,212)),vert(outer[j],.006,rgb(41,171,212)))
            f(vert(outer[j],.006,rgb(41,171,212)),vert(back[i],-.065,rgb(41,171,212)),vert(back[j],-.065,rgb(41,171,212)))
            local backCenter=vert(Vector2.zero,-.065,rgb(20,105,152))
            f(backCenter,vert(back[j],-.065,rgb(20,105,152)),vert(back[i],-.065,rgb(20,105,152)))
        end
    end
    if mode=="inlay" then
        local center=vert(Vector2.zero,.050,rgb(16,174,213))
        for i=1,count do local j=i%count+1
            local c=i%5==0 and rgb(68,221,238) or rgb(0,120,177)
            f(center,vert(heartPoint((i-1)/count*tau,.79),.042,c),vert(heartPoint(i/count*tau,.79),.042,c))
        end
        -- Paired upper lobes add inner-water depth without a flat heart decal.
        for side=-1,1,2 do
            local p=Vector2.new(side*.105,.115)
            local shine=vert(p,.057,rgb(94,228,245))
            f(shine,vert(Vector2.new(side*.04,.235),.042,rgb(27,203,228)),center)
        end
    end
end

local function oceanOrbit(v,f,low)
    local major,halfWidth,depth=1.115,.104,.043
    local seg=low and 52 or 80
    local cross=low and 10 or 14
    Sculpt.grid(v,f,seg,cross,function(u,w)
        local a,b=u*tau,w*tau
        local wave=.035*math.sin(a*4+.30)+.015*math.sin(a*7+.50)
        local crestLift=.155*math.sin(a*4+.30)
        local r=major+wave+halfWidth*math.cos(b)
        local z=depth*math.sin(b)+wave*.72+crestLift
        local radial=Vector3.new(math.cos(a),math.sin(a),0)
        local n=radial*math.cos(b)+Vector3.zAxis*math.sin(b)
        local shade=math.clamp(.56+.30*n.Y+.22*n.Z,0,1)
        local tint=rgb(0,152,209):Lerp(rgb(58,221,235),shade)
        local crest=math.max(0,math.sin(b))^2.4
        tint=tint:Lerp(white,.82*crest)
        return oceanTilt*(radial*r+Vector3.zAxis*z),oceanTilt:VectorToWorldSpace(n),tint,effectUV(u,w,false)
    end)
end

local function oceanFoam(v,f,low)
    -- One continuous, shallow raised crest follows the wave profile around the
    -- ring. It reads as sculpted foam at HUD scale and costs fewer than 700 tris.
    local major,halfWidth,depth=1.115,.104,.043
    local along=low and 32 or 48
    local across=4
    Sculpt.grid(v,f,along,across,function(u,w)
        local a=u*tau
        local wave=.035*math.sin(a*4+.30)+.015*math.sin(a*7+.50)
        local ridge=.055*math.sin(a*4+.30)+.020*math.sin(a*7+.50)
        local radialOffset=(w-.5)*.028
        local axialOffset=(w-.5)*.012
        local r=major+wave+halfWidth*.33+radialOffset
        local z=depth+wave*.72+.155*math.sin(a*4+.30)+.010+axialOffset
        local radial=Vector3.new(math.cos(a),math.sin(a),0)
        local color=rgb(172,249,255):Lerp(white,math.max(0,math.sin(w*math.pi))*.50)
        return oceanTilt*(radial*r+Vector3.zAxis*z),oceanTilt:VectorToWorldSpace((radial*.26+Vector3.zAxis).Unit),color,effectUV(u,.74+w*.08,false)
    end)
end

local function oceanCurls(v,f,low)
    local major,halfWidth,depth=1.115,.104,.043
    local centers={3.55,4.42,5.30,6.16}
    local across=4
    local segments=low and 12 or 18
    for _,center in centers do
        local previous
        for i=0,segments do
            local u=i/segments
            local a=center+(u-.5)*.78
            local curl=math.sin(u*math.pi*2.0)
            local wave=.035*math.sin(a*4+.30)+.015*math.sin(a*7+.50)
            local rows={}
            for j=0,across do
                local q=j/across-.5
                local radialOffset=.063*curl+q*.044
                local r=major+wave+halfWidth*.42+radialOffset
                local z=depth+wave*.72+.155*math.sin(a*4+.30)+.050*math.cos(u*math.pi*2)+q*.018
                local radial=Vector3.new(math.cos(a),math.sin(a),0)
                rows[j+1]=v(oceanTilt*(radial*r+Vector3.zAxis*z),
                    oceanTilt:VectorToWorldSpace((radial*.24+Vector3.zAxis).Unit),
                    rgb(214,253,255):Lerp(white,math.max(0,math.sin(j/across*math.pi))*.82),
                    effectUV((center/tau+u*.124)%1,.84+q*.14,false))
            end
            if previous then for j=1,across do
                f(previous[j],rows[j],previous[j+1]);f(previous[j+1],rows[j],rows[j+1])
            end end
            previous=rows
        end
    end
end

function Module.build(add,factory,id)
    local ok,err=Module.ensureAssets();assert(ok,err)
    local aurora=id=="Aurora"
    local low=not aurora
    make(add,factory,"ToonBody",function(v,f)body(v,f,id,false)end,"Body",aurora and .28 or 0,false)
    make(add,factory,"ViewReflection",function(v,f)reflection(v,f,aurora and rgb(230,207,255) or rgb(191,255,255),aurora)end,"View",.13,false)
    if aurora then
        -- Full and lower-tier independent curtain meshes remain under the shell.
        for i=1,3 do make(add,factory,"AuroraCurtain"..i,function(v,f)auroraCurtain(v,f,i,false)end,"Interior",0,true) end
        for i=1,2 do make(add,factory,"AuroraLowCurtain"..i,function(v,f)auroraCurtain(v,f,i,true)end,"InteriorDust",0,false) end
        make(add,factory,"AuroraOrbit",function(v,f)auroraOrbit(v,f,false)end,"Orbit",0,true)
        make(add,factory,"AuroraLowOrbit",function(v,f)auroraOrbit(v,f,true)end,"Orbit",0,false)
        local t,a=auroraTilt,5.26
        local center=t*Vector3.new(math.cos(a)*1.105,math.sin(a)*1.105,0)+Vector3.zAxis*.075
        make(add,factory,"AuroraDiamond",function(v,f)diamond(v,f,center,-3,false)end,"Orbit",0,true)
    else
        make(add,factory,"OceanWaveRing",function(v,f)oceanOrbit(v,f,false)end,"Orbit",0,true)
        make(add,factory,"OceanWaveRingLow",function(v,f)oceanOrbit(v,f,true)end,"Orbit",0,false)
        make(add,factory,"OceanFoamCrest",function(v,f)oceanFoam(v,f,false)end,"Orbit",0,true)
        make(add,factory,"OceanFoamCurls",function(v,f)oceanCurls(v,f,false)end,"Orbit",0,true)
        make(add,factory,"OceanHeartFrame",function(v,f)heartMesh(v,f,"frame")end,"Body",0,false,rgb(183,249,255))
        make(add,factory,"OceanHeartDepth",function(v,f)heartMesh(v,f,"inlay")end,"Body",0,false,rgb(0,132,188))
    end
end

function Module.mount(parts,layers,id)
    for name,part in parts do
        if name:find("LowCurtain") or name=="AuroraLowOrbit" or name=="OceanWaveRingLow" then
            part.Transparency=1
        end
    end
    if id=="Aurora" then
        local state=Interior.mount(parts,layers,CFrame.Angles(0,0,math.rad(-8))*CFrame.Angles(math.rad(12),0,0))
        state.auroraPhase=0
        return state
    end
    return {layers=layers,parts=parts,phase=0}
end

function Module.animate(sculpt,frame,now,quality,reduced)
    if sculpt.id=="Aurora" then
        local state=sculpt.special
        local dt=state.time and math.max(0,now-state.time) or 0
        state.time=now
        -- Reuse Singularity's bounded axis-angle, critically damped interior spring.
        Interior.animate(state,frame,now,quality,reduced)
        local active=not reduced and quality>1
        if active then state.auroraPhase=(state.auroraPhase+math.min(dt,.25)*.085)%(math.pi*2) end
        local low=quality<=1
        if state.low~=low then
            state.low=low
            for _,part in sculpt.parts do
                if part.Name:find("Curtain") then
                    local lowTier=part.Name:find("LowCurtain")~=nil
                    part.Transparency=((low and not lowTier) or (not low and lowTier)) and 1 or part:GetAttribute("VisibleTransparency")
                elseif part.Name=="AuroraOrbit" or part.Name=="AuroraLowOrbit" then
                    local lowTier=part.Name=="AuroraLowOrbit"
                    part.Transparency=((low and not lowTier) or (not low and lowTier)) and 1 or part:GetAttribute("VisibleTransparency")
                end
            end
        end
        local drift=CFrame.fromAxisAngle(Vector3.yAxis,state.auroraPhase)
        if state.layers.Interior then state.layers.Interior:PivotTo(state.frame*drift) end
        if state.layers.InteriorDust then state.layers.InteriorDust:PivotTo(state.frame*CFrame.fromAxisAngle(Vector3.yAxis,-state.auroraPhase*.67)) end
        if state.layers.Orbit then state.layers.Orbit:PivotTo(frame) end
    else
        local active=not reduced and quality>1
        local phase=active and now*.11 or 0
        local wave=sculpt.layers.Orbit
        if sculpt.quality~=quality then
            local low=quality<=1
            for name,part in sculpt.parts do
                if name=="OceanWaveRing" or name=="OceanWaveRingLow" or name=="OceanFoamCrest" or name=="OceanFoamCurls" then
                    local lowTier=name=="OceanWaveRingLow"
                    if name=="OceanFoamCrest" then lowTier=false end
                    part.Transparency=((low and not lowTier) or (not low and lowTier)) and 1 or part:GetAttribute("VisibleTransparency")
                end
            end
            sculpt.quality=quality
        end
        if wave and active and now>=(sculpt.nextWave or 0) then
            -- The sculpted orbit remains attached to the shell. A tiny phase-like
            -- orbital nod carries its highlights without swinging the band away.
            local offset=CFrame.Angles(0,math.sin(phase)*.003,0)*CFrame.Angles(math.sin(phase*.71)*.004,0,0)
            wave:PivotTo(frame*offset)
            sculpt.nextWave=now+1/30
        elseif wave and not active and sculpt.waveActive then wave:PivotTo(frame);sculpt.waveActive=false end
        sculpt.waveActive=active
        sculpt.phase=phase
    end
end

function Module.presentation(id)
    return id=="Aurora" and Module.auroraPresentation or Module.oceanPresentation
end

function Module.fallback(parent,id)
    local function ball(name,size,color,transparency)
        local p=Instance.new("Part");p.Name=name;p.Shape=Enum.PartType.Ball;p.Size=size;p.Color=color
        p.Material=Enum.Material.SmoothPlastic;p.Transparency=transparency or 0
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false;p.Parent=parent
    end
    if id=="Aurora" then
        ball("AuroraFallbackShell",Vector3.one*1.93,rgb(45,37,145),.06)
    else
        ball("OceanHeartFallbackShell",Vector3.one*1.93,rgb(0,157,194),0)
    end
end

return Module
