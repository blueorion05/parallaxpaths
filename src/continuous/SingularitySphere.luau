-- PP-SPHERE-010: authored black-hole contents and three cosmetic frames.
-- Ownership, input, physics and the EncapsulatedInterior spring remain external.
local Sculpt = require(script.Parent.SphereSculpt)
local Interior = require(script.Parent.EncapsulatedInterior)
local ContentProvider = game:GetService("ContentProvider")
local Glass = {}
local tau, rgb, white = 2*math.pi, Color3.fromRGB, Color3.new(1,1,1)
Glass.natural = CFrame.Angles(0,0,math.rad(34))*CFrame.Angles(math.rad(44),0,0)
Glass.presentation = table.freeze({distance=6,viewportScale=1.42,encapsulated=true,
    ambient=white,light=Color3.new(0,0,0),direction=Vector3.new(-1,-1,-2)})
Glass.assets = table.freeze({accretion="rbxassetid://134187332225528",reflections="rbxassetid://85622929203350"})
local ringTilt=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)
local nodeCenter=ringTilt*Vector3.new(math.cos(5.34)*1.115,math.sin(5.34)*1.115,0)+Vector3.new(0,.025,0)
local ready, loading, retryAfter, lastError

-- Coalesced, bounded raw-image readiness. Processed SurfaceAppearance packs are
-- streamed by Roblox separately; never claim that PreloadAsync certifies them.
function Glass.ensureAssets()
    if ready then return true end
    if retryAfter and os.clock()<retryAfter then return false,lastError end
    if not loading then
        loading=true
        task.spawn(function()
            local probes,states={},{}
            for _,uri in Glass.assets do
                local p=Instance.new("ImageLabel");p.Image=uri;table.insert(probes,p)
            end
            local ok,err=pcall(ContentProvider.PreloadAsync,ContentProvider,probes,function(uri,status)states[uri]=status end)
            for _,p in probes do p:Destroy()end
            for _,uri in Glass.assets do ok=ok and states[uri]==Enum.AssetFetchStatus.Success end
            ready=ok
            lastError=not ok and ("Singularity image unavailable: "..tostring(err or "fetch failed"))or nil
            retryAfter=not ok and os.clock()+5 or nil
            loading=false
        end)
    end
    local deadline=os.clock()+8
    while loading and os.clock()<deadline do task.wait()end
    return ready==true,lastError or (loading and "Singularity image readiness timed out"or nil)
end

local function ellipsoid(v,f,center,scale,color,around,across)
    Sculpt.grid(v,f,around or 24,across or 10,function(u,w)
        local a,b=u*tau,w*math.pi
        local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
        return center+n*scale,(n/scale).Unit,color
    end)
end

local function star(v,f,center,size,depth)
    local function point(p,c)return v(Glass.natural:PointToObjectSpace(center+p),Glass.natural:VectorToObjectSpace(Vector3.zAxis),c)end
    local front,back=point(Vector3.zAxis*depth,white),point(-Vector3.zAxis*depth,rgb(223,154,255))
    local points={}
    for i=0,7 do local a=i*tau/8;local r=i%2==0 and size or size*.26;points[i+1]=Vector3.new(math.cos(a)*r,math.sin(a)*r,0)end
    for i,a in points do
        local b=points[i%8+1];local tint=i%2==0 and rgb(255,230,255)or rgb(224,181,255)
        f(front,point(a,tint),point(b,tint));f(back,point(b,tint),point(a,tint))
    end
end

local function orbit(v,f,segments,nodeSegments)
    -- Broad flat crystal face, narrow bevels and a thin dark lower edge.
    local ribbon={{.095,-.020},{.095,.020},{.076,.034},{.026,.034},{-.026,.034},{-.076,.034},{-.095,.020},{-.095,-.020},{-.076,-.034},{-.026,-.034},{.026,-.034},{.076,-.034},{.095,-.020}}
    local hues={rgb(83,44,171),rgb(176,148,242),rgb(225,208,255),rgb(255,247,255),rgb(255,247,255),rgb(190,157,239),rgb(115,68,200),rgb(78,40,148),rgb(181,149,236),rgb(245,230,255),rgb(245,230,255),rgb(191,157,242),rgb(83,44,171)}
    Sculpt.grid(v,f,segments,#ribbon-1,function(u,w)
        -- Ribbon ends terminate inside the bezel instead of crossing the stone.
        local a=5.34+.18+u*(tau-.36);local index=math.round(w*(#ribbon-1))+1;local p2=ribbon[index]
        local radial=Vector3.new(math.cos(a),math.sin(a),0)
        local previous=ribbon[index==1 and #ribbon-1 or index-1]
        local following=ribbon[index==#ribbon and 2 or index+1]
        local n=(radial*(following[2]-previous[2])-Vector3.zAxis*(following[1]-previous[1])).Unit
        -- Explicit vertex colors retain a crystal face even in a flat viewport.
        return ringTilt*(radial*(1.115+p2[1])+Vector3.zAxis*p2[2]),ringTilt:VectorToWorldSpace(n),hues[index]
    end)
    -- 12% smaller than PP-009, with two bright bevels and a violet inner lip.
    local profile={{.140,0},{.149,.046},{.167,.076},{.185,.079},{.202,.063},{.231,.027},{.231,-.027},{.202,-.063},{.185,-.079},{.167,-.076},{.149,-.046},{.140,0}}
    local hues2={rgb(116,39,190),rgb(191,143,241),white,rgb(203,191,240),rgb(106,74,165),rgb(204,189,237),rgb(129,104,181),rgb(106,74,165),rgb(220,206,250),white,rgb(182,133,236),rgb(116,39,190)}
    local rows={}
    for j,p in profile do
        local row={};rows[j]=row
        for i=0,nodeSegments do
            local a=i*tau/nodeSegments
            local prior=profile[j==1 and #profile-1 or j-1];local nextPoint=profile[j==#profile and 2 or j+1]
            local n=(Vector3.new(math.cos(a),math.sin(a),0)*(nextPoint[2]-prior[2])-Vector3.zAxis*(nextPoint[1]-prior[1])).Unit
            row[i]=v(nodeCenter+Vector3.new(math.cos(a)*p[1],math.sin(a)*p[1],p[2]),n,hues2[j])
            if j>1 and i>0 then f(rows[j-1][i-1],row[i-1],rows[j-1][i]);f(rows[j-1][i],row[i-1],row[i])end
        end
    end
end

function Glass.build(add,factory)
    local ok,err=Glass.ensureAssets();assert(ok,err)
    local function make(name,policy,author,transparency,texture,tier)
        local v,f,finish=factory();local radius=0
        local function vertex(p,...)radius=math.max(radius,p.Magnitude);return v(p,...)end
        author(vertex,f)
        assert(policy~="Interior"and policy~="Energy"and policy~="Stars"or radius<.945,"Contents escaped glass")
        local p,resource=finish(name)
        p:SetAttribute("SphereFrame",policy);p:SetAttribute("AuthoredRadius",radius)
        p:SetAttribute("SingularityTier",tier or "Both");p:SetAttribute("VisibleTransparency",transparency or 0)
        p.Transparency=tier=="Low"and 1 or transparency or 0;p.DoubleSided=false
        add(p,resource)
        if texture then
            local appearance=assert(script:FindFirstChild(texture),"Missing authored appearance"):Clone()
            appearance.AlphaMode=Enum.AlphaMode.Transparency;appearance.Parent=p
        end
    end
    make("ToonBody","Body",function(v,f)ellipsoid(v,f,Vector3.zero,Vector3.one*.965,rgb(59,12,135),28,14)end,.96,nil,"Full")
    make("MidnightRearGlass","View",function(v,f)
        Sculpt.grid(v,f,48,10,function(u,w)
            local a,b=u*tau,w*math.pi/2
            local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),-math.cos(b))
            return n*.955,-n,rgb(24,3,64),nil,.79+.15*math.sin(b)^6
        end,true)
    end,.055)
    make("EventHorizon","Interior",function(v,f)ellipsoid(v,f,Vector3.zero,Vector3.new(.301,.067,.301),rgb(1,0,5),24,10)end)
    local function energy(around,across)return function(v,f)
        Sculpt.grid(v,f,around,across,function(u,w)
            local a,b=u*tau,w*math.pi
            local p=Vector3.new(math.cos(a)*math.sin(b)*.81,math.cos(b)*.058,math.sin(a)*math.sin(b)*.81)
            return p,(p/Vector3.new(.81*.81,.058*.058,.81*.81)).Unit,white,Vector2.new(.5+p.X/.81*.44,.5+p.Z/.81*.44)
        end)
    end end
    make("AccretionVolume","Energy",energy(48,10),.02,"AccretionSurface","Full")
    make("AccretionLow","Energy",energy(32,6),.02,"AccretionSurface","Low")
    make("SuspendedFourPointStars","Stars",function(v,f)
        star(v,f,Vector3.new(.015,.65,.47),.120,.013);star(v,f,Vector3.new(-.64,.15,.47),.115,.014)
        star(v,f,Vector3.new(.65,.04,.43),.107,.012);star(v,f,Vector3.new(-.26,-.65,.31),.125,.014)
        for i,p in {Vector3.new(.42,.48,-.22),Vector3.new(-.43,-.40,-.34),Vector3.new(-.44,.49,.24),Vector3.new(.39,-.49,.44)}do star(v,f,p,.020+i*.002,.005)end
    end)
    make("ViewReflection","View",function(v,f)
        Sculpt.grid(v,f,48,12,function(u,w)
            local a,b=u*tau,w*math.pi/2
            local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),math.cos(b))
            return n*.973,n,white,Vector2.new(.5+n.X*.44,.5-n.Y*.44)
        end,true)
    end,.065,"ReflectionSurface")
    make("DefinedGlassHighlight","View",function(v,f)
        local h=Vector3.new(-.42,.65,.66).Unit;local right=Vector3.new(h.Z,0,-h.X).Unit;local up=h:Cross(right).Unit
        Sculpt.grid(v,f,24,4,function(u,w)
            local a=u*tau;local n=(h+right*(math.cos(a)*w*.22)+up*(math.sin(a)*w*.095)).Unit
            return n*.978,n,white:Lerp(rgb(212,190,255),w*.28),nil,.88*(1-w^6)
        end,true)
    end,.04,nil,"Full")
    make("GlassEdgeThickness","View",function(v,f)
        Sculpt.grid(v,f,64,6,function(u,w)
            local a,b=u*tau,w*tau;local radial=Vector3.new(math.cos(a),math.sin(a),0)
            local n=radial*math.cos(b)+Vector3.zAxis*math.sin(b)
            return radial*.957+n*.016,n,rgb(66,27,151):Lerp(rgb(176,136,255),.5+.5*math.sin(a-.5))
        end)
    end,.22,nil,"Full")
    make("LavenderOrbitAndBezel","Orbit",function(v,f)orbit(v,f,64,40)end,0,nil,"Full")
    make("CrystalRibbonLow","Orbit",function(v,f)orbit(v,f,40,24)end,0,nil,"Low")
    make("AttachedBlackHoleOrnament","Orbit",function(v,f)
        -- Closed dark-amethyst cabochon; both faces and the girdle are finished.
        Sculpt.grid(v,f,24,10,function(u,w)
            local a,b=u*tau,w*math.pi
            local n=Vector3.new(math.sin(b)*math.cos(a),math.sin(b)*math.sin(a),math.cos(b))
            local edge=math.sin(b)^7
            local highlight=math.max(0,n:Dot(Vector3.new(-.43,.55,.71).Unit))^36
                +math.max(0,n:Dot(Vector3.new(.35,.55,-.76).Unit))^36
            local color=rgb(8,1,25):Lerp(rgb(84,24,137),edge*.75):Lerp(rgb(218,197,249),highlight*.66)
            return nodeCenter+n*Vector3.new(.153,.153,.087),(n/Vector3.new(.153,.153,.087)).Unit,color
        end,true)
    end)
end

function Glass.mount(parts,layers)
    local state=Interior.mount(parts,layers,Glass.natural)
    state.swirlPhase,state.orbitPhase,state.starPhase=0,0,0
    return state
end

function Glass.animate(sculpt,frame,now,quality,reduced)
    local state=sculpt.interior
    local dt=state.ambientTime and math.max(0,now-state.ambientTime)or 0;state.ambientTime=now
    Interior.animate(state,frame,now,quality,reduced)
    if not reduced and quality>1 then
        local step=math.min(dt,.25)
        state.swirlPhase=(state.swirlPhase+step*.27)%tau
        state.orbitPhase=(state.orbitPhase+step*.23)%tau
        state.starPhase=(state.starPhase+step*.37)%tau
    end
    local low=quality<=1
    if state.low~=low then
        state.low=low
        for _,p in sculpt.parts do
            local tier=p:GetAttribute("SingularityTier")
            p.Transparency=(tier=="Full"and low or tier=="Low"and not low)and 1 or p:GetAttribute("VisibleTransparency")
        end
    end
    sculpt.layers.Energy:PivotTo(state.frame*CFrame.fromAxisAngle(Vector3.yAxis,state.swirlPhase))
    local base=state.frame*CFrame.fromAxisAngle(Vector3.yAxis,-state.phase)
    sculpt.layers.Stars:PivotTo(base*CFrame.new(0,math.sin(state.starPhase)*.006,0))
    local offset=CFrame.fromAxisAngle(Vector3.yAxis,math.sin(state.orbitPhase)*.035)*CFrame.fromAxisAngle(Vector3.xAxis,math.sin(state.orbitPhase*.73)*.015)
    sculpt.layers.Orbit:PivotTo(frame*offset)
end

function Glass.fallback(parent)
    -- No images or EditableMesh required: black horizon, violet annulus and stars.
    local function part(name,size,cf,color,ball)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color
        p.Material=Enum.Material.SmoothPlastic;if ball then p.Shape=Enum.PartType.Ball end
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false;p.Parent=parent;return p
    end
    part("ContainedBlackHole",Vector3.new(.48,.10,.48),Glass.natural,rgb(1,0,5),true)
    for i=1,24 do
        local a,b=(i-1)*tau/24,i*tau/24
        local from=Glass.natural*Vector3.new(math.cos(a)*.40,0,math.sin(a)*.40)
        local to=Glass.natural*Vector3.new(math.cos(b)*.40,0,math.sin(b)*.40)
        part("VioletAccretionFallback",Vector3.new(.07,.035,(to-from).Magnitude+.015),CFrame.lookAt((to+from)/2,to),rgb(210,87,255),false)
    end
    for _,p in {Vector3.new(0,.65,.44),Vector3.new(-.6,.08,.48),Vector3.new(.6,0,.45),Vector3.new(-.23,-.6,.4)}do
        part("StarFallback",Vector3.new(.025,.14,.015),CFrame.new(p),white,false)
        part("StarFallback",Vector3.new(.14,.025,.015),CFrame.new(p),white,false)
    end
end

return Glass
