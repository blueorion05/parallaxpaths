-- Isolated server module doubles. No native checkout, player records or real grants.
local S=game.ServerScriptService
local Config=require(S.ParallaxProductRegistry)
local Rules=require(S.ParallaxRewardRules)
local Studio=require(S.ParallaxStudioCommerce)
local Catalogue=require(game.ReplicatedStorage.ParallaxSphereCatalogue)
local module=S.ParallaxLiveOperations:Clone()
module.Name="SpherePassIntegrationFixture"
module.Source=module.Source:gsub('local Market = game:GetService%("MarketplaceService"%)','local Market = require(script.TestMarket)',1)
local stub=Instance.new("ModuleScript")
stub.Name="TestMarket"
stub.Source=[[local m={ownership={},prompts={},price=17,sale=true}
function m:GetProductInfoAsync(id) if self.priceFail then error("price outage") end return {IsForSale=self.sale,PriceInRobux=self.price} end
function m:UserOwnsGamePassAsync(user,id)
 if self.onQuery then return self.onQuery(user,id) end
 if self.fail then error("ownership outage") end
 return self.ownership[user] and self.ownership[user][id]==true or false
end
function m:PromptGamePassPurchase(player,id) table.insert(self.prompts,{user=player.UserId,id=id}) end
return m]]
stub.Parent=module;module.Parent=S
local ok,result=pcall(function()
 local Ops=require(module);local market=require(stub)
 local checks={}
 local function check(name,condition)assert(condition,name);table.insert(checks,name)end
 local expected={SphereCandyPop={2108368760,"sphere.candypop.v1",49},SphereCyberCore={2104547288,"sphere.cybercore.v1",79},
  SphereSakura={2108656646,"sphere.sakura.v1",99},SpherePrismatic={2107522873,"sphere.prismatic.v1",129},
  SphereMastermind={2108290759,"sphere.mastermind.v1",149},SphereSingularity={2105735275,"sphere.singularity.v1",199}}
 local mode=assert(Studio.new(true),"Run with ParallaxMonetizationTest=true")
 local states={};local saved={};local messages={}
 local ops=setmetatable({passes={},options={},flags={Shop=true},studioCommerce=mode,
  context={fixture=true,state=function(p)return states[p.UserId]end}},Ops)
 function ops:change(p,d,callback)local changed=callback(d,d.wallet);saved[p.UserId]=Rules.read(d.wallet);return changed end
 function ops:send(p,message)messages[p.UserId]=message end
 local function player(id)return {UserId=id,GetAttribute=function()return nil end}end
 local a,b=player(99101),player(99102)
 local function fresh(p,w)local d={wallet=Rules.read(w),canSave=true};states[p.UserId]=d;return d end
 local da,db=fresh(a),fresh(b)
 for _,pass in Config.spherePasses do ops.passes[pass.key]=pass;ops.options[pass.key]=pass end
 ops.passes.VIP=Config.passes[1]
 check("VIP ID preserved",ops.passes.VIP.id==2100337602)
 local count,ids=0,{}
 for _,pass in Config.spherePasses do
  local e=expected[pass.key];if not e then continue end
  count+=1
  check(pass.key.." verified mapping",pass.id==e[1] and pass.sphere==e[2] and pass.targetPrice==e[3] and not ids[pass.id] and Catalogue.byKey[pass.sphere].kind=="Premium")
  ids[pass.id]=true
  check(pass.key.." unauthorized equip",not Rules.equip(da.wallet,pass.sphere))
  local before=#market.prompts
  check(pass.key.." prompt",ops:prompt(a,da,pass.key)==nil and #market.prompts==before+1 and market.prompts[#market.prompts].id==pass.id)
  ops:passFinished(a,pass.id,false)
  check(pass.key.." cancellation",not da.wallet.ownedSpheres[pass.sphere] and not Studio.owns(mode,a.UserId,pass.id) and messages[a.UserId]:find("cancelled"))
  ops:passFinished(a,pass.id,true)
  check(pass.key.." verified simulated purchase",da.wallet.ownedSpheres[pass.sphere] and ops:owns(da,pass.key))
  check(pass.key.." equip/switch",Rules.equip(da.wallet,pass.sphere) and da.wallet.equippedSphere==pass.sphere)
  check(pass.key.." other player isolated",not ops:checkPass(b,db,pass.key,true) and not Rules.equip(db.wallet,pass.sphere))
  local restored=Rules.read(saved[a.UserId]);check(pass.key.." saved restoration",restored.ownedSpheres[pass.sphere])
  local rejoin=fresh(a)
  check(pass.key.." fresh ownership restoration",ops:checkPass(a,rejoin,pass.key,true) and rejoin.wallet.ownedSpheres[pass.sphere])
  states[a.UserId]=da
 end
 check("all six tested",count==6)
 local pass=ops.passes.SphereCyberCore
 mode.ownershipFailures[b.UserId]=true
 local before=#market.prompts
 check("failed lookup blocks checkout",ops:prompt(b,db,pass.key)~=nil and #market.prompts==before and not db.wallet.ownedSpheres[pass.sphere])
 mode.ownershipFailures[a.UserId]=true
 check("outage retains verified ownership",ops:checkPass(a,da,pass.key,true) and da.wallet.ownedSpheres[pass.sphere])
 mode.ownershipFailures={}
 market.sale=false;check("off sale blocks checkout",ops:prompt(b,db,pass.key)~=nil and #market.prompts==before)
 market.sale=true;market.priceFail=true;check("price failure blocks checkout",ops:prompt(b,db,pass.key)~=nil and #market.prompts==before)
 market.priceFail=false
 ops:passFinished(b,0,true);check("unknown callback grants nothing",next(mode.ownership[b.UserId] or {})==nil)
 Studio.completePass(mode,a.UserId,2100337602,true)
 check("VIP verified",ops:checkPass(a,da,"VIP",true))
 local vip=0
 for _,item in Catalogue.items do if item.kind=="VIP" then vip+=1;check("VIP "..item.name,da.wallet.ownedSpheres[item.key] and Rules.equip(da.wallet,item.key)) end end
 check("four VIP skins",vip==4)
 check("no paid IQ benefits",da.wallet.gleams==0 and da.wallet.performance.total==0 and ops:rewardMultiplier(da)==1 and ops:dailyBonus(da)==0)
 -- Production branch uses server lookup, never the purchase event as proof.
 ops.studioCommerce=nil
 db=fresh(b)
 ops:passFinished(b,pass.id,true)
 check("unverified success grants nothing",not db.wallet.ownedSpheres[pass.sphere])
 market.ownership[b.UserId]={[pass.id]=true}
 ops:passFinished(b,pass.id,true)
 check("server verified success unlocks immediately",db.wallet.ownedSpheres[pass.sphere])
 market.fail=true;db=fresh(b)
 ops:passFinished(b,pass.id,true)
 check("failed success verification grants nothing",not db.wallet.ownedSpheres[pass.sphere] and messages[b.UserId]:find("pending"))
 market.fail=false
 market.onQuery=function()
  market.onQuery=nil
  ops:checkPass(b,db,pass.key,true)
  return false
 end
 check("purchase racing stale query refreshes",ops:checkPass(b,db,pass.key,true) and db.wallet.ownedSpheres[pass.sphere])
 local detached=db
 market.onQuery=function()states[b.UserId]=nil;return true end
 check("departed context rejected",not ops:checkPass(b,detached,pass.key,true))
 return {passed=#checks,cases=checks,nativeCheckout=false,productionData=false}
end)
module:Destroy()
assert(ok,result)
return result
