-- Cosmetics cannot configure hit targets, input, networking or permissions.
local Skins = {}
Skins.defaultId = "sphere.blue.v1"
Skins.definitions = table.freeze({
    [Skins.defaultId] = table.freeze({color=Color3.fromRGB(35, 125, 225),
        guides=Color3.fromRGB(122, 194, 255), material=Enum.Material.SmoothPlastic}),
})
function Skins.owns(_userId, id) return id == Skins.defaultId end
function Skins.equip(userId, id)
    return if Skins.definitions[id] and Skins.owns(userId, id) then id else Skins.defaultId
end
return Skins
