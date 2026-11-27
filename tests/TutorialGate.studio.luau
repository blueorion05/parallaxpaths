-- Play Server: policy and restoration contracts without live services or records.
local Gate=require(game.ReplicatedStorage.ParallaxTutorialGate)
local a,b={tutorialMode=2},{}
assert(Gate.socialBlocked(a,b) and Gate.socialBlocked(b,a))
assert(not Gate.blocks(b),"Another player's tutorial leaked")
local root=Instance.new("Folder")
local function button(name)
    local b=Instance.new("TextButton");b.Name=name;b.Parent=root;return b
end
local levels,shop,skip,nextButton,sphere=button("Levels"),button("Shop"),button("Skip"),button("Next"),button("Sphere")
local packets,closed,previews={},0,0
local remote={FireServer=function(_,action,id) table.insert(packets,{action,id}) end}
local gate=Gate.new({root},remote,function() return 4 end,function() closed+=1 end,function() end)
local tour={active=1,index=1,targets={levels=levels,inventory=shop,sphere=sphere},skip=skip,next=nextButton}
function tour:targetKey() return self.index==1 and "levels" or "inventory" end
function tour:preview() previews+=1 end
gate:sync(tour)
assert(not levels.Interactable and not shop.Interactable and sphere.Interactable)
assert(gate:intercept(shop) and previews==0)
tour.active=4;gate:sync(tour)
assert(levels.Interactable and not shop.Interactable and not sphere.Interactable)
assert(gate:intercept(levels) and previews==1)
tour.index=2;gate:sync(tour)
assert(not levels.Interactable and shop.Interactable)
tour.active=nil;gate:sync(tour)
assert(levels.Interactable and shop.Interactable and sphere.Interactable)
assert(not gate:intercept(shop))
assert(packets[#packets][2]==false and closed==3)
root:Destroy()
return "Tutorial policy: private social rejection, per-step read-only menu access, handler interception and restoration passed"
