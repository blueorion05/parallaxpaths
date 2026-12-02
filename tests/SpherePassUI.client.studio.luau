-- Client quote/Buy contract tests. Stub marketplace and remote; no native prompts.
local R=game.ReplicatedStorage
local module=R.ParallaxOperationsUI:Clone()
module.Name="SpherePassUIFixture"
module.Source=module.Source:gsub('local Market = game:GetService%("MarketplaceService"%)','local Market = require(script.TestMarket)',1)
local stub=Instance.new("ModuleScript");stub.Name="TestMarket"
stub.Source=[[local m={price=23,sale=true,calls=0}
function m:GetProductInfoAsync(id,kind)
 self.calls+=1;assert(kind==Enum.InfoType.GamePass)
 task.wait() -- Match the yielding Roblox API.
 if self.fail then error("Roblox quote unavailable") end
 return {IsForSale=self.sale,PriceInRobux=self.price}
end
return m]]
stub.Parent=module;module.Parent=R
local ok,result=pcall(function()
 local Panel=require(module);local market=require(stub)
 local checks={};local renders,sent,closed=0,{},0
 local function check(n,c)assert(c,n);table.insert(checks,n)end
 local panel=setmetatable({prices={},open=true,page="Rewards",remote={FireServer=function(_,...)table.insert(sent,{...})end}},Panel)
 function panel:render()renders+=1 end
 function panel:close()closed+=1 end
 function panel:ask()error("Sphere Buy should open native checkout directly")end
 local offer={key="SphereCyberCore",id=2104547288,pass=true,sphere="sphere.cybercore.v1",ready=true,targetPrice=79}
 local function settle()
  local deadline=os.clock()+3
  repeat task.wait() until panel.prices[offer.key..":"..offer.id].expires or os.clock()>deadline
 end
 check("initial quote pending",panel:price(offer)==nil);settle()
 check("player quote replaces base recommendation",panel:price(offer)==23)
 check("collection rerenders when quote arrives",renders==1)
 panel:price(offer);check("quote coalesced",market.calls==1)
 panel:purchase(offer,"23 Robux")
 check("Buy closes collection and requests native checkout directly",closed==1 and #sent==1 and sent[1][1]=="Purchase" and sent[1][2]==offer.key)
 offer.ready=false;panel:purchase(offer,"23 Robux");check("unavailable Buy cannot send",#sent==1)
 for _,scenario in {"sale","fail"}do
  panel.prices={};market.sale=scenario~="sale";market.fail=scenario=="fail"
  panel:price(offer);settle()
  local price,label=panel:price(offer)
  check(scenario.." fails closed",price==nil and label=="Unavailable")
 end
 market.sale,market.fail,market.price=true,false,31
 panel.prices[offer.key..":"..offer.id].expires=0
 panel:price(offer);settle();check("failed quote retries with fresh Roblox price",panel:price(offer)==31)
 local before=market.calls
 check("ID zero unavailable",panel:price({key="Retired",id=0,pass=true})==nil and market.calls==before)
 local rows={}
 function panel:row()local row=Instance.new("Frame");table.insert(rows,row);return row end
 local entries
 function panel:grid(value)entries=value end
 panel.state={save=true,collection={{key=offer.sphere,name="Cyber Core",kind="Premium",category="Premium",owned=true,equipped=true,requirement="Robux exclusive; not configured"}}}
 panel:showCollection()
 check("owned premium label reflects permanent access",entries[1].status=="Owned · Permanent cosmetic" and entries[1].caption=="Equipped")
 for _,row in rows do row:Destroy()end
 return {passed=#checks,cases=checks,nativeCheckout=false,regionalPriceStub=23}
end)
module:Destroy();assert(ok,result);return result
