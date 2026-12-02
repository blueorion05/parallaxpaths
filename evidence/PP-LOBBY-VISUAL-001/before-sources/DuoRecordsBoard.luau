-- Modest, unlit stone/gold display beside the pods, outside both entrance aprons.
local Board={}
function Board.build(room)
    if room:FindFirstChild("DuoRecords")then return end
    local model=Instance.new("Model");model.Name="DuoRecords"
    local origin=require(script.Parent.ParallaxCelestialNexus).ORIGIN
    local function part(name,size,offset,color,material)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(origin+offset)*CFrame.Angles(0,math.pi,0)
        p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
        p.Color=color;p.Material=material;p.Parent=model;return p
    end
    part("StoneFrame",Vector3.new(16,13.5,1),Vector3.new(74,7.5,30),Color3.fromRGB(205,190,159),Enum.Material.Limestone)
    part("GoldBorder",Vector3.new(14.9,12.4,.15),Vector3.new(74,7.5,30.6),Color3.fromRGB(188,151,80),Enum.Material.Metal)
    part("DuoRecordsPanel",Vector3.new(14.5,12,.15),Vector3.new(74,7.5,30.7),Color3.fromRGB(19,38,51),Enum.Material.SmoothPlastic)
    part("Base",Vector3.new(17,1,2.4),Vector3.new(74,.5,30),Color3.fromRGB(174,155,124),Enum.Material.Sandstone)
    model.Parent=room
end
return Board
