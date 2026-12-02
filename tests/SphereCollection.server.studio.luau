-- Pure in-memory server policy tests; no datastore, receipts, grants to real profiles,
-- Marketplace writes or purchase prompts. Run in Play Server.
local R=game.ReplicatedStorage
local Catalogue=require(R.ParallaxSphereCatalogue)
local Score=require(game.ServerScriptService.ParallaxPerformanceScore)
local Rules=require(game.ServerScriptService.ParallaxRewardRules)
local Config=require(game.ServerScriptService.ParallaxProductRegistry)
local Operations=require(game.ServerScriptService.ParallaxLiveOperations)
local results={}
local function check(name,ok)assert(ok,name);table.insert(results,name)end
local wallet=Rules.read({ownedSpheres={['sphere.verdant.v1']=true,['sphere.aurora.v1']=true},equippedSphere='sphere.verdant.v1'})
check('18 official + 7 retained',#Catalogue.items==25)
check('released maximum 900',Score.summary(wallet,require(R.ParallaxLevelRegistry)).maximum==900)
check('legacy Verdant equip survives',wallet.equippedSphere=='sphere.verdant.v1')
check('legacy thresholds unchanged',Catalogue.byKey['sphere.verdant.v1'].threshold==1000 and Catalogue.byKey['sphere.aurora.v1'].threshold==3000)
local vipCount,premiumCount=0,0
for _,item in Catalogue.items do
    if item.kind=='VIP'then vipCount+=1;check('score cannot grant '..item.key,not wallet.ownedSpheres[item.key])end
    if item.kind=='Premium'then premiumCount+=1;check('score cannot grant '..item.key,not wallet.ownedSpheres[item.key])end
end
check('four VIP',vipCount==4);check('six new + two retained premium',premiumCount==8)
check('unknown entitlement no grant',not Score.entitlement(wallet,'Unverified'))
local player=game.Players:GetPlayers()[1]
local previousVIP=player:GetAttribute('ParallaxVIP')
local data={wallet=wallet}
local writes=0
local operation=setmetatable({passes={VIP=Config.passes[1]},studioCommerce={ownership={[player.UserId]={}}},
    context={state=function()return data end}},Operations)
operation.change=function(_,_,_,callback)writes+=1;return callback(data,wallet)end
check('unowned VIP fails',operation:checkPass(player,data,'VIP',true)==false)
check('unowned VIP writes nothing',writes==0)
operation.studioCommerce.ownership[player.UserId][Config.passes[1].id]=true
check('verified VIP succeeds',operation:checkPass(player,data,'VIP',true)==true)
for _,item in Catalogue.items do if item.kind=='VIP'then check('VIP grants '..item.key,wallet.ownedSpheres[item.key]==true)end end
check('single saved grant',writes==1)
operation:checkPass(player,data,'VIP',true);check('repeated verification idempotent',writes==1)
check('VIP does not change score',wallet.performance.total==0 and wallet.gleams==0)
local reloaded=Rules.read(wallet)
check('VIP ownership persists',reloaded.ownedSpheres['sphere.royalamethyst.v1']==true)
check('owned VIP equips',Rules.equip(reloaded,'sphere.royalamethyst.v1')==true)
check('unowned premium rejects equip',Rules.equip(reloaded,'sphere.cybercore.v1')==false)
for _,pass in Config.spherePasses do
    if pass.sphere:match('%.v1$')then check(pass.key..' remains unconfigured',pass.id==0)end
end
operation.flags={Shop=true};operation.checkoutEnabled=function()return true end;operation.options={}
for _,pass in Config.spherePasses do operation.options[pass.key]=pass end
data.canSave=true
check('unconfigured forged purchase fails closed',operation:prompt(player,data,'SphereCyberCore')=='This item is unavailable.')
local sum=Score.summary(wallet,require(R.ParallaxLevelRegistry))
local collection,nextUnlock=Score.collection(wallet,require(R.ParallaxLevelRegistry))
check('next attainable unlock is Amber',nextUnlock.name=='Amber')
for _,item in collection do if item.key=='sphere.jade.v1' then check('unreachable IQ disclosed',item.requirement:find('900 IQ currently obtainable',1,true)~=nil)end end
player:SetAttribute('ParallaxVIP',previousVIP)
return {checks=results,maximum=sum.maximum}
