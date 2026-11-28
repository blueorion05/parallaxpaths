-- Shared display catalogue; the server independently resolves every key/cost.
-- Native materials, gradients and existing particle presentation; no asset IDs.
local Catalogue = {}
Catalogue.items = {
    {key="trial.speed", name="Speed Coil trial", kind="Trial", coil="Speed", cost=50, seconds=600, icon="SpeedCoil", detail="10 minutes of real time. Equip in Backpack."},
    {key="trial.jump", name="Jump Coil trial", kind="Trial", coil="Jump", cost=50, seconds=600, icon="JumpCoil", detail="10 minutes of real time. Equip in Backpack."},
    {key="trial.dual", name="Dual Coil trial", kind="Trial", coil="Dual", cost=80, seconds=600, icon="DualCoil", detail="10 minutes of real time. Both boosts; no stacking."},
    {key="sphere.amber.v1", name="Amber Sphere", kind="Sphere", cost=150, icon="sphere.amber.v1", detail="Warm bronze and amber ring. Permanent."},
    {key="sphere.verdant.v1", name="Verdant Sphere", kind="Sphere", cost=400, icon="sphere.verdant.v1", detail="Jade finish and mint ring. Permanent."},
    {key="sphere.starlight.v1", name="Starlight Sphere", kind="Sphere", cost=750, icon="sphere.starlight.v1", detail="Violet finish and pale gold ring. Permanent."},
    {key="trail.azure", name="Azure Ribbon", kind="Trail", cost=250, icon="Trail", color=Color3.fromRGB(72,207,255), color2=Color3.fromRGB(180,245,255), detail="A short azure character ribbon. Permanent."},
    {key="trail.verdant", name="Verdant Ribbon", kind="Trail", cost=600, icon="Trail", color=Color3.fromRGB(68,215,161), color2=Color3.fromRGB(224,248,165), detail="A jade-to-gold character ribbon. Permanent."},
    {key="trail.aurora", name="Aurora Ribbon", kind="Trail", cost=1000, icon="Trail", color=Color3.fromRGB(171,116,255), color2=Color3.fromRGB(83,241,205), detail="A violet-to-mint character ribbon. Permanent."},
    {key="title.wayfarer", name="Wayfarer", kind="Title", cost=100, icon="Title", title="WAYFARER", detail="An explorer's nameplate title. Permanent."},
    {key="title.stargazer", name="Stargazer", kind="Title", cost=750, icon="Title", title="STARGAZER", detail="A celestial nameplate title. Permanent."},
    {key="title.parallax", name="Parallax Sage", kind="Title", cost=2000, icon="Title", title="PARALLAX SAGE", detail="A master explorer's title. Permanent."},
    {key="completion.sunburst", name="Sunburst", kind="Completion", cost=750, icon="Completion", color=Color3.fromRGB(255,185,80), color2=Color3.fromRGB(255,239,170), detail="Warm gold completion sparks. Permanent."},
    {key="completion.aurora", name="Aurora Bloom", kind="Completion", cost=1500, icon="Completion", color=Color3.fromRGB(108,242,203), color2=Color3.fromRGB(184,124,255), detail="Two-tone aurora completion sparks. Permanent."},
    {key="completion.constellation", name="Constellation", kind="Completion", cost=2500, icon="Completion", color=Color3.fromRGB(178,202,255), color2=Color3.fromRGB(255,224,151), detail="Three small celestial spark bursts. Permanent."},
}
Catalogue.byKey = {
    ["title.gleamkeeper"] = {key="title.gleamkeeper",kind="Title",name="Gleamkeeper",title="GLEAMKEEPER",earned=true},
    ["title.trailblazer"] = {key="title.trailblazer",kind="Title",name="Trailblazer",title="TRAILBLAZER",earned=true},
}
for _, item in Catalogue.items do
    assert(not Catalogue.byKey[item.key], "Duplicate Gleams key")
    Catalogue.byKey[item.key] = table.freeze(item)
end
table.freeze(Catalogue.items)
table.freeze(Catalogue.byKey)

function Catalogue.permanentCovers(owned, coil)
    return owned[coil] == true or (coil ~= "Dual" and owned.Dual == true)
end

function Catalogue.trialCovered(wallet, owned, coil, now)
    if Catalogue.permanentCovers(owned, coil) then return true, "Permanent coil already owned." end
    if (wallet.trials[coil] or 0) > now or (coil ~= "Dual" and (wallet.trials.Dual or 0) > now) then
        return true, "A matching or superior trial is already active."
    end
    return false
end
return table.freeze(Catalogue)
