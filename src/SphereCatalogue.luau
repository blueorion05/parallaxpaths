-- Unlocks are permanent, never purchases with score. Premium IDs are server-only.
local Catalogue = {}
local function mastery(first, last) local ids={} for id=first,last do table.insert(ids,id) end return ids end
Catalogue.items = {
    {key="sphere.blue.v1",name="Starter Blue",art="StarterBlue",kind="Default",detail="Every great journey begins with a shift in perspective."},
    {key="sphere.amber.v1",name="Amber",art="Amber",kind="Milestone",threshold=500,detail="A warm golden crystal that captures the glow of discovery."},
    {key="sphere.jade.v1",name="Jade",art="Jade",kind="Milestone",threshold=1500,detail="A vibrant emerald sphere inspired by the energy of nature."},
    {key="sphere.frostbite.v1",name="Frostbite",art="Frostbite",kind="Milestone",threshold=3000,detail="A frozen crystal that carries the calm beauty of winter."},
    {key="sphere.magma.v1",name="Magma",art="Magma",kind="Milestone",threshold=5000,detail="A fiery core hidden beneath powerful volcanic stone."},
    {key="sphere.twinorbit.v1",name="Twin Orbit",art="TwinOrbit",kind="Duo",detail="Two paths, one connection. A symbol of perfect teamwork."},
    -- Existing Aurora stays at 3000; the proposed 10000 needs an explicit migration.
    {key="sphere.aurora.v1",name="Aurora",art="Aurora",kind="Milestone",threshold=3000,proposedThreshold=10000,detail="A brilliant display of shifting colors inspired by the northern lights."},
    {key="sphere.oceanheart.v1",name="Ocean Heart",art="OceanHeart",kind="Milestone",threshold=20000,detail="Carry the peaceful rhythm of the ocean wherever your path leads."},
    {key="sphere.royalamethyst.v1",name="Royal Amethyst",art="RoyalAmethyst",kind="VIP",entitlement="VIP",detail="A magnificent royal crystal reserved for distinguished explorers."},
    {key="sphere.celestialroyal.v1",name="Celestial Royal",art="CelestialRoyal",kind="VIP",entitlement="VIP",detail="Command the beauty of the night sky with an orbit of pure gold."},
    {key="sphere.royalblossom.v1",name="Royal Blossom",art="RoyalBlossom",kind="VIP",entitlement="VIP",detail="A graceful royal treasure blooming with elegance."},
    {key="sphere.imperialpearl.v1",name="Imperial Pearl",art="ImperialPearl",kind="VIP",entitlement="VIP",detail="A timeless pearl adorned with the elegance of imperial gold."},
    {key="sphere.cybercore.v1",name="Cyber Core",art="CyberCore",kind="Premium",premium="SphereCyberCore",proposedPrice=79,detail="An advanced energy core powered by brilliant circuitry."},
    {key="sphere.prismatic.v1",name="Prismatic",art="Prismatic",kind="Premium",premium="SpherePrismatic",proposedPrice=129,detail="Every angle reveals a different color."},
    {key="sphere.mastermind.v1",name="Mastermind",art="Mastermind",kind="Premium",premium="SphereMastermind",proposedPrice=149,detail="A cosmic tribute to curiosity, intelligence and creative thinking."},
    {key="sphere.singularity.v1",name="Singularity",art="Singularity",kind="Premium",premium="SphereSingularity",proposedPrice=199,detail="Bend the beauty of space into a mysterious cosmic vortex."},
    {key="sphere.sakura.v1",name="Sakura",art="Sakura",kind="Premium",premium="SphereSakura",proposedPrice=99,detail="A beautiful spring blossom captured inside a sphere."},
    {key="sphere.candypop.v1",name="Candy Pop",art="CandyPop",kind="Premium",premium="SphereCandyPop",proposedPrice=49,detail="A colorful swirl of sweetness for a playful adventure."},
    -- Retain every established key and unlock; no ownership migration.
    {key="sphere.verdant.v1",name="Verdant",kind="Milestone",threshold=1000,legacy=true},
    {key="sphere.starlight.v1",name="Starlight",kind="Milestone",threshold=2000,legacy=true},
    {key="sphere.mastery1.v2",name="Ruins Master",kind="Mastery",levels=mastery(1,10),legacy=true},
    {key="sphere.mastery2.v2",name="Horizon Master",kind="Mastery",levels=mastery(11,20),legacy=true},
    {key="sphere.mastery3.v2",name="Parallax Master",kind="Mastery",levels=mastery(21,30),legacy=true},
    {key="sphere.premium1.v2",name="Solar (premium slot)",kind="Premium",premium="SphereSolar",legacy=true},
    {key="sphere.premium2.v2",name="Lunar (premium slot)",kind="Premium",premium="SphereLunar",legacy=true},
}
Catalogue.byKey={}
for _,item in Catalogue.items do
    assert(not Catalogue.byKey[item.key],"Duplicate sphere")
    item.category=if item.kind=="VIP" then "VIP" elseif item.kind=="Premium" then "Premium" else "Earnable"
    item.official=not item.legacy
    if item.levels then table.freeze(item.levels) end
    Catalogue.byKey[item.key]=table.freeze(item)
end
table.freeze(Catalogue.items);table.freeze(Catalogue.byKey)
function Catalogue.progress(item, score, byId, rewardConfig)
    if item.kind=="Default" then return 1,1,"Included" end
    if item.kind=="Duo"then return 0,1,"Complete Twin Paths with a partner"end
    if item.kind=="VIP"then return 0,1,"Included with verified VIP ownership"end
    if item.kind=="Milestone" then
        return math.min(score.total,item.threshold),item.threshold,item.threshold.." lifetime IQ"
    end
    if item.kind=="Premium" then return 0,1,"Robux exclusive; not configured" end
    local count=0
    for _,id in item.levels do
        local level=byId[id]
        local record=score.levels[tostring(id)]
        if level and not level.placeholder and record and record.reward>=rewardConfig.config(level).maximum then count+=1 end
    end
    return count,#item.levels,"Maximum eligible IQ on Levels "..item.levels[1].."–"..item.levels[#item.levels]
end
return table.freeze(Catalogue)
