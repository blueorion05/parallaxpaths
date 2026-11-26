-- Cosmetics cannot configure hit targets, input, networking or permissions.
local Skins = {}
local Assets = require(script.Parent.Parent.ParallaxUIAssets)
Skins.defaultId = "sphere.blue.v1"
Skins.definitions = table.freeze({
    [Skins.defaultId] = table.freeze({color=Color3.fromRGB(12, 103, 231),
        guides=Color3.fromRGB(106, 232, 255), material=Enum.Material.SmoothPlastic,
        icon=Assets.icons.StarterSphere, ringColor=Color3.fromRGB(82, 218, 255),
        ringTilt=math.rad(-22), ringRadius=1.22}),
})
function Skins.owns(_userId, id) return id == Skins.defaultId end
function Skins.equip(userId, id)
    return if Skins.definitions[id] and Skins.owns(userId, id) then id else Skins.defaultId
end
return Skins
