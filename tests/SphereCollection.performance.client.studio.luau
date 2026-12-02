-- Temporary client module. Interleaved samples in the same lobby and graphics mode.
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local qa = storage.SphereCollectionQA
local samples = {}
local construction = {}
local requested = qa:GetAttribute("Suite") or "Royal"

local function distribution(values)
    table.sort(values)
    return { median = values[math.ceil(#values * .5)], p95 = values[math.ceil(#values * .95)], n = #values }
end

local live = player.PlayerGui:WaitForChild("ParallaxHUD").SafeArea.Gameplay:WaitForChild("Rotation").WorldSphere
local gui = Instance.new("ScreenGui")
gui.Name = "SpherePerformanceQA"
gui.DisplayOrder = 900
gui.Parent = player.PlayerGui
local host = Instance.new("Frame")
host.BackgroundTransparency = 1
host.Size = UDim2.fromOffset(94, 94)
host.Position = UDim2.fromScale(.66, .35)
host.Parent = gui
local camera = workspace.CurrentCamera
local savedPose, savedType, savedFov = camera.CFrame, camera.CameraType, camera.FieldOfView
local savedQuality, savedVisible = settings().Rendering.QualityLevel, live.Visible
local active
live.Visible = false
camera.CameraType = Enum.CameraType.Scriptable
run:BindToRenderStep("SpherePerformanceQA", 999, function()
    camera.CFrame = CFrame.lookAt(Vector3.new(-720, 15, 65), Vector3.new(-720, 14, -85))
    camera.FieldOfView = 75
    live.Visible = false
end)

local function sample(renderer, variant, quality, repetition, id, reduced)
    local coldStart = os.clock()
    active = renderer and renderer.new(host, id)
    local construction = (os.clock() - coldStart) * 1000
    local parts, triangles = 0, 0
    if active then
        assert(active.sculpted, host:GetAttribute("SphereMeshFallback"))
        active.quality, active.reduceMotion = quality, reduced
        if variant == "465-narrow" then
            active.viewport.Size = UDim2.fromScale(1.18, 1.18)
            active.viewport.Position = UDim2.fromScale(-.09, -.09)
            active.viewport.CurrentCamera.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(12)) * 1.18))
        elseif variant == "465-trim" then
            for _, part in active.model:GetChildren() do
                if string.match(part.Name, "^RoyalSurface") then part:Destroy() end
            end
        elseif variant == "465-hidden" then
            active.viewport.Visible = false
        end
        for _, part in active.viewport:GetDescendants() do
            if part:IsA("BasePart") then
                parts += 1
                triangles += part:GetAttribute("Triangles") or 0
            end
        end
    end
    local frames, paints = {}, {}
    for i = -39, (requested == "Royal" and 240 or 180) do
        local dt = run.RenderStepped:Wait() * 1000
        local t = os.clock()
        if active then
            local angle = i % 120 < 60 and .32 or .32 + (i % 120 - 60) * .018
            active:paint(CFrame.Angles(.22, angle, .15), false, false, false)
        end
        if i > 0 then
            frames[i], paints[i] = dt, (os.clock() - t) * 1000
        end
    end
    if active then active:destroy(); active = nil end
    table.insert(samples, { variant = variant, quality = quality, repetition = repetition, id = id, reduced = reduced,
        frame = distribution(frames), paint = distribution(paints), constructionMs = construction, parts = parts, triangles = triangles })
end

local coldFolder
local ok, err = xpcall(function()
    local before = require(qa.V465.Renderer)
    if requested == "Royal" then
        local older = require(qa.V463.Renderer)
        local variants = { { before, "465" }, { older, "463" }, { before, "465-narrow" },
            { before, "465-trim" }, { before, "465-hidden" }, { before, "465-static", true }, { nil, "no-viewport" } }
        for repetition = 1, 2 do
            for _, graphics in (repetition == 1 and { 1, 10 } or { 10, 1 }) do
                settings().Rendering.QualityLevel = Enum.QualityLevel[string.format("Level%02d", graphics)]
                task.wait(.75)
                for index = 1, #variants do
                    local v = variants[repetition == 1 and index or #variants + 1 - index]
                    sample(v[1], v[2], graphics == 1 and 1 or 3, repetition, "sphere.royalamethyst.v1", v[3] or false)
                end
            end
        end
    else
        coldFolder = storage.Continuous:Clone()
        coldFolder.Name, coldFolder.Parent = "CollectionColdQA", storage
        local after = require(coldFolder.Renderer)
        host.Visible = false
        for index, item in require(storage.ParallaxSphereCatalogue).items do
            if not item.official then continue end
            local row = {}
            local first,second = before,after
            if index%2==0 then first,second=second,first end
            for _, renderer in {first,second} do
                local warm = {}
                for i = 0, 20 do
                    local t = os.clock()
                    active = renderer.new(host,item.key)
                    assert(active.sculpted,host:GetAttribute("SphereMeshFallback") or item.key)
                    active.quality, active.reduceMotion = 1,true
                    active:paint(CFrame.identity,false,false,false)
                    active:destroy(); active=nil
                    if i==0 then row[renderer==before and "cold465" or "coldRefined"]=(os.clock()-t)*1000
                    else warm[i]=(os.clock()-t)*1000 end
                end
                row[renderer==before and "warm465" or "warmRefined"]=distribution(warm)
            end
            construction[item.art]=row
            qa:SetAttribute("PerformanceProgress",item.art.." built")
        end
        host.Visible = true
        for repetition = 1, 2 do
            for _, graphics in (repetition == 1 and {1,10} or {10,1}) do
                settings().Rendering.QualityLevel = Enum.QualityLevel[string.format("Level%02d", graphics)]
                task.wait(.75)
                for index, id in { "sphere.blue.v1", "sphere.oceanheart.v1", "sphere.royalamethyst.v1", "sphere.royalblossom.v1", "sphere.singularity.v1" } do
                    local first, second = before, after
                    if (index + graphics + repetition) % 2 == 0 then first, second = second, first end
                    for _, renderer in { first, second } do
                        sample(renderer, renderer == before and "465" or "refined", graphics == 1 and 1 or 3, repetition, id, false)
                    end
                    qa:SetAttribute("PerformanceProgress",id.." graphics "..graphics.." run "..repetition)
                end
            end
        end
    end
end, debug.traceback)
if active then active:destroy() end
if coldFolder then coldFolder:Destroy() end
run:UnbindFromRenderStep("SpherePerformanceQA")
camera.CameraType, camera.CFrame, camera.FieldOfView = savedType, savedPose, savedFov
settings().Rendering.QualityLevel, live.Visible = savedQuality, savedVisible
gui:Destroy()
return { samples = samples, construction = construction, error = not ok and err or nil }
