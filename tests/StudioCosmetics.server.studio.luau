-- Isolated session data; any persistence attempt fails this test.
local O=require(game.ServerScriptService.ParallaxLiveOperations)
local wallet={equippedSphere='sphere.blue.v1',ownedSpheres={['sphere.blue.v1']=true},iq=123}
local data={wallet=wallet,studioSpheres=true,studioSphere=wallet.equippedSphere,tutorialMode=true,canSave=false}
local writes,sends=0,0
local op=setmetatable({context={state=function()return data end},
 change=function()writes+=1;error('Testing must never write a profile')end,
 send=function()sends+=1 end},{__index=O})
local player=game.Players:GetPlayers()[1]
local count=0
for _,item in require(game.ReplicatedStorage.ParallaxSphereCatalogue).items do
 data.nextOps=0;op:receive(player,'EquipSphere',item.key)
 assert(data.studioSphere==item.key,'Collection failed: '..item.key)
 assert(wallet.equippedSphere=='sphere.blue.v1' and wallet.iq==123)
 assert(not wallet.ownedSpheres[item.key] or item.key=='sphere.blue.v1')
 count+=1
end
local previous=data.studioSphere
assert(not op:cosmeticEquip(data,'not-registered'))
assert(data.studioSphere==previous)
data.studioSpheres=nil
assert(op:visibleSphere(data)==wallet.equippedSphere)
assert(not op:cosmeticEquip(data,'sphere.amber.v1'))
assert(writes==0 and sends==count)
return {registeredCollectionSwitches=count,persistenceWrites=writes,restoration=true,unknownRejected=true,tutorialAndReadOnlySession=true}
