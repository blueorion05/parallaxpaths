-- Compatibility boundary, not a per-level gravity mechanic. All future content
-- uses sphere-driven physical gravity; the preserved catalogue is not migrated.
local Policy={}
function Policy.usesPhysics(level)
    return type(level.id)=="number" and level.id>16
end
function Policy.usesSphere(level)
    return (type(level.id)=="number" and level.id<=12) or Policy.usesPhysics(level)
end
return Policy
