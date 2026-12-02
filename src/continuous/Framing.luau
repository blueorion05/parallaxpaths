-- Local presentation distance. The original 10%-height framing is the default;
-- the third-person boom may be moved from 8 to 80 studs without changing optics.
local Framing={referenceHeight=5,heightFraction=.10,
    minFov=12,followFov=75,minDistance=8,maxDistance=80}
Framing.halfHeight=Framing.referenceHeight/(2*Framing.heightFraction)
Framing.defaultDistance=Framing.halfHeight/math.tan(math.rad(Framing.followFov/2))
Framing.minZoom=Framing.minDistance/Framing.defaultDistance
Framing.maxZoom=Framing.maxDistance/Framing.defaultDistance
function Framing.followDistance(value)
    return math.clamp(Framing.defaultDistance*value,
        Framing.minDistance,Framing.maxDistance)
end
function Framing.opticalFov(value,depth,authoredFov)
    -- Calibrate depth on entry, not every frame. Never widen the authored lens:
    -- widening compresses visible landmark errors without server authorization.
    return math.clamp(math.deg(2*math.atan(Framing.halfHeight*value/depth)),
        math.min(Framing.minFov,authoredFov),authoredFov)
end
return table.freeze(Framing)
