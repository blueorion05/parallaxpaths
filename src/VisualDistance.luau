-- Cosmetic LOD follows apparent size, including fixed-origin optical lens zoom.
-- Wide lenses retain the established physical-distance budget.
local Distance={}
function Distance.fromCamera(camera,position)
    local lens=math.min(1,math.tan(math.rad(camera.FieldOfView/2))/math.tan(math.rad(55/2)))
    return (camera.CFrame.Position-position).Magnitude*lens
end
return Distance
