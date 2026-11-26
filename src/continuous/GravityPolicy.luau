-- Sphere-driven physical gravity is the engine default, including empty content.
-- Content IDs and authored legacy metadata never select a controller.
local Policy={}
function Policy.usesPhysics(_level)
    return true
end
function Policy.usesSphere(_level)
    return true
end
return Policy
