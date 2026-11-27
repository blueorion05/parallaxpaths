-- PP-CAMERA-002: one local preference in projected-size space, never gameplay
-- orientation. Five studs at default occupy 10% of the viewport's height.
local Framing={minZoom=.75,maxZoom=1.25,referenceHeight=5,heightFraction=.10,
    minFov=12,followFov=75,minDistance=24,maxDistance=40}
Framing.halfHeight=Framing.referenceHeight/(2*Framing.heightFraction)
function Framing.followDistance(value)
    return math.clamp(Framing.halfHeight*value/math.tan(math.rad(Framing.followFov/2)),
        Framing.minDistance,Framing.maxDistance)
end
function Framing.opticalFov(value,depth,authoredFov)
    -- Calibrate depth on entry, not every frame. Never widen the authored lens:
    -- widening compresses visible landmark errors without server authorization.
    return math.clamp(math.deg(2*math.atan(Framing.halfHeight*value/depth)),
        math.min(Framing.minFov,authoredFov),authoredFov)
end
return table.freeze(Framing)
