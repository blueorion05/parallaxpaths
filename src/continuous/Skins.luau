-- Cosmetics cannot configure hit targets, input, networking or permissions.
local Skins = {}
local Assets = require(script.Parent.Parent.ParallaxUIAssets)
Skins.defaultId = "sphere.blue.v1"
Skins.auroraId = "sphere.aurora.v1"
Skins.definitions = {
    ["sphere.twinorbit.v1"]=table.freeze({color=Color3.fromRGB(24,91,152),guides=Color3.fromRGB(153,220,240),material=Enum.Material.SmoothPlastic,
        ringColor=Color3.fromRGB(225,186,101),ringTilt=math.rad(-35),ringRadius=1.13,twinOrbit=true}),
    ["sphere.mastery1.v2"] = table.freeze({color=Color3.fromRGB(153,101,38),guides=Color3.fromRGB(255,238,169),material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(255,211,90),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.mastery2.v2"] = table.freeze({color=Color3.fromRGB(28,111,142),guides=Color3.fromRGB(181,255,241),material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(98,255,223),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.mastery3.v2"] = table.freeze({color=Color3.fromRGB(113,64,148),guides=Color3.fromRGB(255,222,255),material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(255,199,111),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.premium1.v2"] = table.freeze({color=Color3.fromRGB(196,92,33),guides=Color3.fromRGB(255,240,188),material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(255,196,81),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.premium2.v2"] = table.freeze({color=Color3.fromRGB(86,112,158),guides=Color3.fromRGB(212,240,255),material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(191,220,255),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.amber.v1"] = table.freeze({color=Color3.fromRGB(179,106,32),guides=Color3.fromRGB(255,218,133),
        material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(255,190,67),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.verdant.v1"] = table.freeze({color=Color3.fromRGB(26,132,104),guides=Color3.fromRGB(170,255,215),
        material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(117,235,173),ringTilt=math.rad(-22),ringRadius=1.22}),
    ["sphere.starlight.v1"] = table.freeze({color=Color3.fromRGB(98,66,170),guides=Color3.fromRGB(231,222,255),
        material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(255,225,158),ringTilt=math.rad(-22),ringRadius=1.22}),
    [Skins.defaultId] = table.freeze({color=Color3.fromRGB(12, 103, 231),
        guides=Color3.fromRGB(106, 232, 255), material=Enum.Material.SmoothPlastic,
        icon=Assets.icons.StarterSphere, ringColor=Color3.fromRGB(82, 218, 255),
        ringTilt=math.rad(-22), ringRadius=1.22}),
    [Skins.auroraId] = table.freeze({ color = Color3.fromRGB(35, 98, 145),
        guides = Color3.fromRGB(181, 182, 255), material = Enum.Material.SmoothPlastic,
        ringColor = Color3.fromRGB(114, 255, 216), ringTilt = math.rad(-28), ringRadius = 1.22,
        bands = table.freeze({ Color3.fromRGB(99, 49, 168), Color3.fromRGB(84, 78, 189),
            Color3.fromRGB(76, 121, 195), Color3.fromRGB(45, 168, 180), Color3.fromRGB(85, 223, 194) }) }),
}
local Visuals=require(script.Parent.SphereVisuals)
for _,item in require(script.Parent.Parent.ParallaxSphereCatalogue).items do
    local visual=item.art and Visuals[item.art]
    if visual then
        Skins.definitions[item.key]=table.freeze({color=visual.base,guides=visual.orbit,material=Enum.Material.SmoothPlastic,
            ringColor=visual.orbit,ringTilt=math.rad(-22),ringRadius=1.14,visual=item.art})
    end
end
table.freeze(Skins.definitions)
function Skins.owns(owned, id)
    return id == Skins.defaultId or (Skins.definitions[id] ~= nil and type(owned) == "table" and owned[id] == true)
end
function Skins.equip(owned, id)
    return if Skins.owns(owned, id) then id else Skins.defaultId
end
return Skins
