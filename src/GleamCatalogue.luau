-- Shared display catalogue; the server independently resolves every key/cost.
-- Native materials, gradients and existing particle presentation; no asset IDs.
local Catalogue = {}
Catalogue.items = {
    {key="trial.speed", name="Speed Coil trial", kind="Trial", coil="Speed", retired=true, seconds=900, icon="SpeedCoil", detail="15 minutes of real time. Equip in Backpack."},
    {key="trial.jump", name="Jump Coil trial", kind="Trial", coil="Jump", retired=true, seconds=900, icon="JumpCoil", detail="15 minutes of real time. Equip in Backpack."},
    {key="trial.dual", name="Dual Coil trial", kind="Trial", coil="Dual", retired=true, seconds=900, icon="DualCoil", detail="15 minutes of real time. Both boosts; no stacking."},
    {key="sphere.amber.v1", name="Amber Sphere", kind="Sphere", retired=true, icon="sphere.amber.v1", detail="Warm bronze and amber ring. Permanent."},
    {key="sphere.verdant.v1", name="Verdant Sphere", kind="Sphere", retired=true, icon="sphere.verdant.v1", detail="Jade finish and mint ring. Permanent."},
    {key="sphere.starlight.v1", name="Starlight Sphere", kind="Sphere", retired=true, icon="sphere.starlight.v1", detail="Violet finish and pale gold ring. Permanent."},
    {key="trail.azure", name="Azure Ribbon", kind="Trail", retired=true, icon="Trail", color=Color3.fromRGB(72,207,255), color2=Color3.fromRGB(180,245,255), detail="A short azure character ribbon. Permanent."},
    {key="trail.verdant", name="Verdant Ribbon", kind="Trail", retired=true, icon="Trail", color=Color3.fromRGB(68,215,161), color2=Color3.fromRGB(224,248,165), detail="A jade-to-gold character ribbon. Permanent."},
    {key="trail.aurora", name="Aurora Ribbon", kind="Trail", retired=true, icon="Trail", color=Color3.fromRGB(171,116,255), color2=Color3.fromRGB(83,241,205), detail="A violet-to-mint character ribbon. Permanent."},
    {key="title.wayfarer", name="Wayfarer", kind="Title", retired=true, icon="Title", title="WAYFARER", detail="An explorer's nameplate title. Permanent."},
    {key="title.stargazer", name="Stargazer", kind="Title", retired=true, icon="Title", title="STARGAZER", detail="A celestial nameplate title. Permanent."},
    {key="title.parallax", name="Parallax Sage", kind="Title", retired=true, icon="Title", title="PARALLAX SAGE", detail="A master explorer's title. Permanent."},
    {key="completion.sunburst", name="Sunburst", kind="Completion", retired=true, icon="Completion", color=Color3.fromRGB(255,185,80), color2=Color3.fromRGB(255,239,170), detail="Warm gold completion sparks. Permanent."},
    {key="completion.aurora", name="Aurora Bloom", kind="Completion", retired=true, icon="Completion", color=Color3.fromRGB(108,242,203), color2=Color3.fromRGB(184,124,255), detail="Two-tone aurora completion sparks. Permanent."},
    {key="completion.constellation", name="Constellation", kind="Completion", retired=true, icon="Completion", color=Color3.fromRGB(178,202,255), color2=Color3.fromRGB(255,224,151), detail="Three small celestial spark bursts. Permanent."},
}
Catalogue.byKey = {
    ["title.linkedminds"]={key="title.linkedminds",kind="Title",name="Linked Minds",title="LINKED MINDS",earned=true},
    ["title.gleamkeeper"] = {key="title.gleamkeeper",kind="Title",name="IQ Keeper",title="IQ KEEPER",earned=true},
    ["title.trailblazer"] = {key="title.trailblazer",kind="Title",name="Trailblazer",title="TRAILBLAZER",earned=true},
}
for _, item in Catalogue.items do
    assert(not Catalogue.byKey[item.key], "Duplicate IQ key")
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
