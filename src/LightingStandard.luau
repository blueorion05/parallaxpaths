-- PP-LIGHTING-001: one world-lighting owner, shared by server and each client.
-- Ambient illuminates every face when GlobalShadows is false; OutdoorAmbient
-- is deliberately equal, even though the engine ignores it in this mode.
-- Keep direct light and image-based reflections for curved/bevelled material depth.
local Lighting = game:GetService("Lighting")
local Standard = {}
Standard.values = table.freeze({
    GlobalShadows = false,
    Ambient = Color3.fromRGB(145, 145, 151),
    OutdoorAmbient = Color3.fromRGB(145, 145, 151),
    Brightness = 1.8,
    ExposureCompensation = -.10,
    ColorShift_Top = Color3.fromRGB(8, 6, 2),
    ColorShift_Bottom = Color3.new(0, 0, 0),
    EnvironmentDiffuseScale = .35,
    EnvironmentSpecularScale = .42,
})
local started = false
function Standard.apply()
    for key, value in Standard.values do
        if Lighting[key] ~= value then Lighting[key] = value end
    end
end
function Standard.start()
    if started then return end
    started = true
    Standard.apply()
    -- No frame loop or per-part writes. Protect against legacy restoration and
    -- future environment owners, including writes after a room has unloaded.
    for key, value in Standard.values do
        Lighting:GetPropertyChangedSignal(key):Connect(function()
            if Lighting[key] ~= value then Lighting[key] = value end
        end)
    end
end
return table.freeze(Standard)
