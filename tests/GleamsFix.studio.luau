local SS,RS=game.ServerScriptService,game.ReplicatedStorage
local Rules=require(SS.ParallaxRewardRules)
local Score=require(SS.ParallaxPerformanceScore)
local Spheres=require(RS.ParallaxSphereCatalogue)
local Ops=require(SS.ParallaxLiveOperations)
local Config=require(SS.ParallaxProductRegistry)
local Journal=require(SS.ParallaxReceiptJournal)
local passed={}
local function test(n,f)f();table.insert(passed,n)end
test('499/500 and 999/1000 automatic permanent unlocks and exact UI progress',function()
 for _,total in {499,500,999,1000}do
  local w=Rules.read(nil);w.performance.total=total;Score.unlock(w)
  assert((w.ownedSpheres['sphere.amber.v1']==true)==(total>=500))
  assert((w.ownedSpheres['sphere.verdant.v1']==true)==(total>=1000))
  local items=Score.collection(w,{})
  assert(items[2].progress==math.min(total,500) and items[2].total==500)
  assert(items[3].progress==math.min(total,1000) and items[3].total==1000)
  assert(w.gleams==0 and w.performance.total==total)
 end
 assert(Spheres.byKey['sphere.starlight.v1'].threshold==2000 and Spheres.byKey['sphere.aurora.v1'].threshold==3000)
end)
test('existing ownership and equipped appearance survive reconnect below new threshold',function()
 local w=Rules.read({ownedSpheres={['sphere.amber.v1']=true,['sphere.verdant.v1']=true},equippedSphere='sphere.verdant.v1',tickets=7})
 w=Rules.read(game.HttpService:JSONDecode(game.HttpService:JSONEncode(w)))
 assert(w.gleams==0 and w.tickets==7 and w.equippedSphere=='sphere.verdant.v1' and w.ownedSpheres['sphere.amber.v1'])
end)
test('Hint receipt configured once; pending and duplicate receipts preserve tickets',function()
 local product=Config.products[1];assert(product.id==3737296272 and product.amount==1 and product.balance=='tickets')
 local function copy(v)if type(v)~='table'then return v end local t={}for k,x in v do t[k]=copy(x)end return t end
 local function db()local d={r={}}function d:GetAsync(k)return copy(self.r[k])end function d:UpdateAsync(k,f)local old=copy(self.r[k]);f(copy(old));local v=f(copy(old));if v then self.r[k]=copy(v)end return copy(v)end return d end
 local p,l=db(),db();p.r.user_321={rewards={tickets=7},receiptSequence=1,pendingReceipt={id='pending',productId=product.id,sequence=1,balance='tickets',amount=1}}
 local info={PlayerId=321,ProductId=product.id,PurchaseId='pending'}
 for _=1,4 do assert(Journal.process(p,l,Rules,info,product))end
 assert(Rules.read(p.r.user_321.rewards).tickets==8 and not p.r.user_321.pendingReceipt and l.r.pending.done)
end)
test('free levels cannot prompt paid hints; VIP score multiplier is neutral',function()
 local o=setmetatable({options={Hints=Config.products[1]},context={byId={},eligible=function()return true end},flags={Hints=true}},Ops)
 for stage=1,3 do local d={stage=stage,wallet=Rules.read(nil)};assert(not o:canBuyHints({},d));assert(o:prompt({},d,'Hints'):find('unavailable'))end
 assert(Config.benefits.vipGleamsMultiplier==1 and Config.benefits.vipDailyGleams==0)
 assert(o:rewardMultiplier({entitlements={VIP={owned=true}}})==o:rewardMultiplier({}))
end)
return {passed=#passed,cases=passed}
