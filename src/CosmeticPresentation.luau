-- Server-owned cosmetic instances. References belong to this character only.
local Catalogue = require(game:GetService("ReplicatedStorage").ParallaxGleamCatalogue)
local Admin = require(script.Parent.ParallaxAdminState)
local Cosmetics = {}

function Cosmetics.apply(data, humanoid)
    local root = humanoid.RootPart
    local key = data.wallet.equippedCosmetics.Trail
    local item = Catalogue.byKey[key]
    local enabled = item and item.kind == "Trail" and data.wallet.ownedCosmetics[key] == true and humanoid.Health > 0
    local previous = data.cosmeticTrail
    if previous and (previous.root ~= root or previous.key ~= key or not enabled) then
        previous.trail:Destroy()
        previous.a:Destroy()
        previous.b:Destroy()
        data.cosmeticTrail = nil
    end
    if enabled and root and not data.cosmeticTrail then
        local a, b = Instance.new("Attachment"), Instance.new("Attachment")
        a.Name, b.Name = "ParallaxRibbonLeft", "ParallaxRibbonRight"
        a.Position, b.Position = Vector3.new(-0.5,-1,0), Vector3.new(0.5,-1,0)
        a.Parent, b.Parent = root, root
        local trail = Instance.new("Trail")
        trail.Name, trail.Attachment0, trail.Attachment1 = "ParallaxCosmeticRibbon", a, b
        trail.Color = ColorSequence.new(item.color, item.color2)
        trail.Texture = "" -- Native solid ribbon; no external texture dependency.
        trail.Lifetime, trail.MinLength, trail.LightEmission = 0.45, 0.12, 0.5
        trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0.25),NumberSequenceKeypoint.new(1,1)})
        trail.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})
        trail.Parent = root
        data.cosmeticTrail = {root=root,key=key,trail=trail,a=a,b=b}
    end
end

function Cosmetics.title(wallet)
    local key = wallet.equippedCosmetics.Title
    local item = Catalogue.byKey[key]
    return item and item.kind == "Title" and Admin.owns(wallet,"Title",key) and item.title or nil
end
return Cosmetics
