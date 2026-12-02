-- Temporary in-memory fixture for comparative screenshots and projection checks.
local storage = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local qa = storage.SphereCollectionQA
local current = storage.Continuous
local after, before = require(current.Renderer), require(qa.V465.Renderer)
local definitions, catalogue = require(current.SphereVisuals), require(storage.ParallaxSphereCatalogue)
local collection = require(current.CollectionSphere)
local icons = require(storage.ParallaxUIAssets).spheres
local art = {renderers = {}, size = 148}
local cream, ink = Color3.fromRGB(255,248,234), Color3.fromRGB(60,36,77)

local function label(parent, title, x, y, w, h, size)
    local t = Instance.new("TextLabel")
    t.Name, t.Text, t.Size, t.Position = title, title, UDim2.fromOffset(w,h), UDim2.fromOffset(x,y)
    t.BackgroundTransparency, t.TextColor3, t.Font, t.TextSize = 1, ink, Enum.Font.FredokaOne, size
    t.Parent = parent
    return t
end

local function frame(parent, name, x, y, w, h)
    local f = Instance.new("Frame")
    f.Name, f.Size, f.Position = name, UDim2.fromOffset(w,h), UDim2.fromOffset(x,y)
    f.BackgroundTransparency, f.BorderSizePixel, f.Parent = 1, 0, parent
    return f
end

function art.clear()
    if art.connection then art.connection:Disconnect(); art.connection = nil end
    for _, renderer in art.renderers do renderer:destroy() end
    table.clear(art.renderers)
    if art.gui then art.gui:Destroy(); art.gui = nil end
end

local function mount(panel, module, key, x, y, size, cf, quality, reduced)
    local host = frame(panel,"Sphere",x,y,size,size)
    local start = os.clock()
    local renderer = module.new(host,key)
    local ms = (os.clock()-start)*1000
    assert(renderer.sculpted,host:GetAttribute("SphereMeshFallback") or key)
    renderer.quality,renderer.reduceMotion = quality,reduced
    renderer:paint(cf,false,false,false)
    table.insert(art.renderers,renderer)
    return renderer, ms
end

function art.show(index, mode)
    art.clear()
    local item = catalogue.items[index]
    assert(item.official)
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.DisplayOrder, gui.IgnoreGuiInset = "SphereRefinementGallery", 950, true
    gui.Parent = player.PlayerGui
    art.gui = gui
    local panel = frame(gui,"Gallery",0,0,840,392)
    panel.AnchorPoint, panel.Position = Vector2.new(.5,.5), UDim2.fromScale(.5,.5)
    panel.BackgroundColor3, panel.BackgroundTransparency = cream, 0
    local quality, reduced = mode == "low" and 1 or 3, mode ~= "motion" and mode ~= "low"
    label(panel,item.name,0,9,840,34,25)
    local cover = Instance.new("ImageLabel")
    cover.Image,cover.Size,cover.Position = icons[item.art],UDim2.fromOffset(148,148),UDim2.fromOffset(12,92)
    cover.BackgroundTransparency,cover.Parent = 1,panel
    local pose = CFrame.identity
    local views = {pose, CFrame.Angles(0,math.pi/2,0), CFrame.Angles(0,math.pi,0)}
    for i,title in {"Official icon","Version 465","Refined front","Refined side","Refined rear"} do
        label(panel,title,12+167*(i-1),54,148,24,16)
    end
    local old, oldMs = mount(panel,before,item.key,179,92,148,pose,3,true)
    local front, newMs = mount(panel,after,item.key,346,92,148,pose,quality,reduced)
    mount(panel,after,item.key,513,92,148,views[2],quality,reduced)
    mount(panel,after,item.key,680,92,148,views[3],quality,reduced)
    mount(panel,before,item.key,213,274,94,pose,3,true)
    local small = mount(panel,after,item.key,380,274,94,pose,quality,reduced)
    label(panel,"94 px control",179,245,315,21,15)
    if mode == "motion" then
        local t = os.clock()
        art.connection = run.RenderStepped:Connect(function()
            local a = os.clock()-t
            front:paint(CFrame.Angles(math.sin(a*.8)*.65,a*.65,math.sin(a*.66)*.48),false,false,false)
            small:paint(CFrame.Angles(math.sin(a*.8)*.65,a*.65,math.sin(a*.66)*.48),false,false,false)
        end)
    end
    local function counts(render)
        local result = {meshParts=0,triangles=0,names={}}
        for _, p in render.viewport:GetDescendants() do
            if p:IsA("BasePart") then
                assert(p.Anchored and not p.CanQuery and not p.CanTouch and not p.CanCollide and not p.CastShadow)
                result.meshParts += 1
                result.triangles += p:GetAttribute("Triangles") or 0
                table.insert(result.names,p.Name)
            end
        end
        return result
    end
    return {name=item.name,old=counts(old),new=counts(front),oldMs=oldMs,newMs=newMs,icon=cover.IsLoaded}
end

function art.validate()
    art.clear()
    local result = {skins={},checks=0,finiteVertices=0}
    local function check(ok, detail)
        assert(ok, detail)
        result.checks += 1
    end
    local root = frame(player.PlayerGui,"Check",0,0,94,94)
    root.Visible = false
    local sculpt = require(current.ToonSphere)
    for _, item in catalogue.items do
        if not item.official then continue end
        local r, initialMs = mount(root,after,item.key,0,0,94,CFrame.identity,3,true)
        local s, f = r.sculpted, r.viewport.CurrentCamera
        local shine, orbit, crown = s.parts.ViewReflection, s.parts.Orbit, s.layers.Floating
        local scale = r.viewport.Size.X.Scale
        local tangent = math.tan(math.rad(f.FieldOfView/2))
        local metrics = {scale=scale, coldMs=initialMs, maxProjection=0, warm={}}
        local opt = 94 * scale * .965 / (f.CFrame.Position.Z * tangent)
        metrics.diameter94, metrics.diameter84 = opt, opt*84/94
        check(math.abs(opt-71.126)<.01,item.art.." projection")
        check(not r.viewport.Active and not r.viewport.Selectable,item.art.." passive")
        check(shine:IsDescendantOf(r.independent) and orbit:IsDescendantOf(r.model),item.art.." layers")
        local reflectionFrame, orbitStart = shine.CFrame,orbit.CFrame
        for _, pose in {CFrame.Angles(.72,0,0),CFrame.Angles(0,1.21,0),CFrame.Angles(0,0,1.32)} do
            r:paint(pose,true,true,false)
            check((orbit.CFrame.LookVector-(pose*orbitStart).LookVector).Magnitude<.001,item.art.." attached orbit")
            check(shine.CFrame==reflectionFrame and r.stroke.Transparency < 1,item.art.." fixed gloss and feedback")
            if crown then check(crown:GetPivot()==CFrame.identity,item.art.." upright static accessory") end
        end
        for _, mode in {{3,true},{1,false}} do
            r.quality,r.reduceMotion = mode[1],mode[2]
            r:paint(CFrame.identity,false,false,false)
            for _, p in s.fx do check(p.Transparency==1,item.art.." effects suppressed") end
            for _, p in {s.parts.ToonBody,orbit,shine,s.parts.FloatingAccessories or s.parts.FloatingCrown} do
                check(p.Transparency<1,item.art.." essential geometry retained")
            end
        end
        if item.art~="RoyalAmethyst" then
            local function factory()
                local points = {}
                local function vertex(p)
                    assert(p.Magnitude==p.Magnitude,item.art.." finite vertex")
                    result.finiteVertices+=1
                    table.insert(points,p)
                end
                local function finish(name)
                    return {name=name,points=points,SetAttribute=function(self,_,policy)self.policy=policy end}
                end
                return vertex,function()end,finish
            end
            collection.build(function(p)
                for _, pos in p.points do
                    local bound
                    if p.policy=="Body" then
                        local radius=pos.Magnitude
                        bound=radius/(math.sqrt(36-radius*radius)*tangent)
                    else
                        bound=math.max(math.abs(pos.X),math.abs(pos.Y)+(p.policy=="Floating" and .024 or 0))/((6-pos.Z)*tangent)
                    end
                    metrics.maxProjection=math.max(metrics.maxProjection,bound)
                end
            end,factory,definitions[item.art],item.art)
            check(metrics.maxProjection < .993,item.art.." clipping bound "..metrics.maxProjection)
        end
        r:destroy()
        for index=1,12 do
            local start=os.clock()
            local warm=after.new(root,item.key)
            warm:paint(CFrame.identity,false,false,false)
            warm:destroy()
            metrics.warm[index]=(os.clock()-start)*1000
        end
        result.skins[item.art]=metrics
    end
    table.clear(art.renderers)
    local mountOriginal=sculpt.mount
    sculpt.mount=function() return nil,"Simulated runtime allocation failure" end
    local ok, err=pcall(function()
        for _, item in catalogue.items do
            if not item.official then continue end
            local r=after.new(root,item.key)
            r:paint(CFrame.Angles(.2,.5,.3),true,true,false)
            check(r.sculpted==nil and r.model.PrimaryPart and r.stroke.Transparency<1,item.art.." functional fallback")
            if item.art=="RoyalAmethyst" then
                check(r.independent:FindFirstChild("FloatingCrownFallback")~=nil,"static Royal crown fallback")
            end
            r:destroy()
        end
    end)
    sculpt.mount=mountOriginal
    root:Destroy()
    assert(ok,err)
    result.cache=sculpt.stats()
    return result
end

return art
