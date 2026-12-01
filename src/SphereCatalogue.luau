-- Unlocks are permanent, never purchases with score. Premium IDs are server-only.
local Catalogue = {}
local function mastery(first, last) local ids={} for id=first,last do table.insert(ids,id) end return ids end
Catalogue.items = {
    {key="sphere.blue.v1",name="Starter Blue",kind="Default",detail="Your original perspective sphere."},
    {key="sphere.twinorbit.v1",name="Twin Orbit",kind="Duo",detail="First verified Twin Paths completion."},
    {key="sphere.amber.v1",name="Amber",kind="Milestone",threshold=500},
    {key="sphere.verdant.v1",name="Verdant",kind="Milestone",threshold=1000},
    {key="sphere.starlight.v1",name="Starlight",kind="Milestone",threshold=2000},
    {key="sphere.aurora.v1",name="Aurora",kind="Milestone",threshold=3000},
    {key="sphere.mastery1.v2",name="Ruins Master",kind="Mastery",levels=mastery(1,10)},
    {key="sphere.mastery2.v2",name="Horizon Master",kind="Mastery",levels=mastery(11,20)},
    {key="sphere.mastery3.v2",name="Parallax Master",kind="Mastery",levels=mastery(21,30)},
    {key="sphere.premium1.v2",name="Solar (premium slot)",kind="Premium",premium="SphereSolar"},
    {key="sphere.premium2.v2",name="Lunar (premium slot)",kind="Premium",premium="SphereLunar"},
}
Catalogue.byKey={}
for _,item in Catalogue.items do
    assert(not Catalogue.byKey[item.key],"Duplicate sphere")
    if item.levels then table.freeze(item.levels) end
    Catalogue.byKey[item.key]=table.freeze(item)
end
table.freeze(Catalogue.items);table.freeze(Catalogue.byKey)
function Catalogue.progress(item, score, byId, rewardConfig)
    if item.kind=="Default" then return 1,1,"Included" end
    if item.kind=="Duo"then return 0,1,"Complete Twin Paths with a partner"end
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
