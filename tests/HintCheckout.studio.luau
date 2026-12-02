-- Server-only marketplace double: never opens native checkout or grants receipts.
local SS=game.ServerScriptService
local Rules=require(SS.ParallaxRewardRules)
local Config=require(SS.ParallaxProductRegistry)
local product=Config.products[1]
local module=SS.ParallaxLiveOperations:Clone()
module.Source=module.Source:gsub('local Market = game:GetService%("MarketplaceService"%)','local Market = _G.PPHintMarket',1)
local calls,lookup=0,nil
_G.PPHintMarket={
 GetProductInfoAsync=function()return lookup()end,
 PromptProductPurchase=function(_,_,id)assert(id==3737296272);calls+=1 end,
}
module.Parent=SS
local ok,result=pcall(function()
 local Ops=require(module)
 local d={stage=4,canSave=true,wallet=Rules.read(nil)}
 local ops=setmetatable({options={Hints=product},products={[product.id]=product},flags={Hints=true,Shop=true},
  context={byId={[4]={},[5]={}},eligible=function()return true end}},Ops)
 function ops:checkoutEnabled()return true end
 local function quote()return {IsForSale=true,PriceInRobux=15,ProductId=product.id}end
 local function reset()calls=0;d.stage=4;d.finished=nil;d.wallet=Rules.read(nil);lookup=quote end
 local intent={stage=4,tier=1,price=15}
 local player={GetAttribute=function()return nil end}
 reset();assert(not ops:prompt(player,d,"Hints",intent) and calls==1 and d.wallet.tickets==0 and not d.wallet.hints["4"])
 for _,mutate in {
  function()d.stage=5 end,function()d.wallet.tickets=1 end,function()d.wallet.hints["4"]=1 end,
  function()d.finished=true end,
 } do
  reset();lookup=function()mutate();return quote()end
  assert(ops:prompt(player,d,"Hints",intent) and calls==0)
 end
 reset();lookup=function()local q=quote();q.PriceInRobux=16;return q end
 assert(ops:prompt(player,d,"Hints",intent) and calls==0)
 reset();lookup=function()error("pricing unavailable")end
 assert(ops:prompt(player,d,"Hints",intent) and calls==0 and d.wallet.tickets==0 and not d.wallet.hints["4"])
 return {passed=7,cases="eligible prompt only; level/tier/funds/completion/price rechecks; failed pricing grants nothing",nativePurchases=false}
end)
module:Destroy();_G.PPHintMarket=nil
assert(ok,result)
return result
