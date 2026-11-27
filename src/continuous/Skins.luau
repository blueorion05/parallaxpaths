-- Cosmetics cannot configure hit targets, input, networking or permissions.
local Skins = {}
local Assets = require(script.Parent.Parent.ParallaxUIAssets)
Skins.defaultId = "sphere.blue.v1"
Skins.auroraId = "sphere.aurora.v1"
Skins.definitions = table.freeze({
    [Skins.defaultId] = table.freeze({color=Color3.fromRGB(12, 103, 231),
        guides=Color3.fromRGB(106, 232, 255), material=Enum.Material.SmoothPlastic,
        icon=Assets.icons.StarterSphere, ringColor=Color3.fromRGB(82, 218, 255),
        ringTilt=math.rad(-22), ringRadius=1.22}),
    [Skins.auroraId] = table.freeze({ color = Color3.fromRGB(35, 98, 145),
        guides = Color3.fromRGB(181, 182, 255), material = Enum.Material.SmoothPlastic,
        ringColor = Color3.fromRGB(114, 255, 216), ringTilt = math.rad(-28), ringRadius = 1.22,
        bands = table.freeze({ Color3.fromRGB(99, 49, 168), Color3.fromRGB(84, 78, 189),
            Color3.fromRGB(76, 121, 195), Color3.fromRGB(45, 168, 180), Color3.fromRGB(85, 223, 194) }) }),
})
function Skins.owns(owned, id)
    return id == Skins.defaultId or (Skins.definitions[id] ~= nil and type(owned) == "table" and owned[id] == true)
end
function Skins.equip(owned, id)
    return if Skins.owns(owned, id) then id else Skins.defaultId
end
return Skins
