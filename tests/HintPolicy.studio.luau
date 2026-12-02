-- PP-HINT-FIX-002. Run in Studio Server; all transaction stores are test doubles.
local SS,RS=game.ServerScriptService,game.ReplicatedStorage
local Hints=require(SS.ParallaxPuzzleHints)
local Rules=require(SS.ParallaxRewardRules)
local Ops=require(SS.ParallaxLiveOperations)
local Progress=require(SS.ParallaxProgression)
local Registry=require(RS.ParallaxLevelRegistry)
local passed={}
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));table.insert(passed,name) end
local function copy(v) if type(v)~="table" then return v end local t={} for k,x in v do t[k]=copy(x) end return t end
test("Level 3 free / Level 4 paid boundary and future default",function()
 local ops=setmetatable({context={byId={[3]={},[4]={},[9]={}},eligible=function()return true end},flags={Hints=true}},Ops)
 for _,id in {3,4,9} do
  local d={stage=id,wallet=Rules.read(nil)}
  assert((ops:canBuyHints({},d)==true)==(id==4))
  local w=Rules.read({tickets=2})
  assert((Rules.hint(w,id,1,3)==true)==(id==4))
  assert(w.tickets==(id==4 and 1 or 2))
 end
end)
test("Installed levels have distinct verified tiers; invalid content fails closed",function()
 for id=4,8 do assert(Hints.get(id) and #Hints.get(id).text==3) end
 for _,entry in {{verified=true,text={""}},{verified=true,text={string.rep("x",45),string.rep("x",45)}},
  {verified=true,text={"TODO: replace this placeholder with verified paid guidance."}},
  {verified=false,text=Hints[4].text},{verified=true,text={[1]=Hints[4].text[1],[3]=Hints[4].text[3]}}} do
  assert(not Hints.valid(entry))
 end
 Hints[99]={verified=true,text={""}}
 local w=Rules.read({tickets=2});assert(not Rules.hint(w,99,1,3) and w.tickets==2);Hints[99]=nil
end)
test("Sequential spending, free rereading and serialized reconnect ownership",function()
 local w=Rules.read({tickets=7,hints={["9"]=2}})
 for tier=1,3 do
  assert(Rules.hint(w,4,tier,999));local remaining=w.tickets
  for _=1,3 do assert(not Rules.hint(w,4,tier,999)) end
  assert(w.tickets==remaining)
  w=Rules.read(game.HttpService:JSONDecode(game.HttpService:JSONEncode(w)))
  assert(w.hints["4"]==tier and w.hints["9"]==2)
 end
 assert(w.tickets==4 and w.gleams==0)
 assert(not Rules.hint(w,5,2,3) and not Rules.hint(w,4,4,999) and w.tickets==4)
 local empty=Rules.read(nil);assert(not Rules.hint(empty,5,1,3) and not empty.hints["5"])
end)
test("Server duplicate requests and retried transforms consume once; no IQ change",function()
 local record={rewards={tickets=3},highestUnlocked=8}
 local db={}
 function db:UpdateAsync(_,fn) fn(copy(record));local result=fn(copy(record));if result then record=copy(result) end return copy(record) end
 local d={stage=4,canSave=true,progress=Progress.read(record),wallet=Rules.read(record.rewards),performanceAttempt={}}
 local ops=setmetatable({context={store=db,levels=Registry,state=function()return d end,eligible=function()return true end,
  saveDelta=function()end},flags={Hints=true}},Ops)
 function ops:send(_,_,tier,stage) self.shown={tier,stage} end
 function ops:metric()end
 function ops:alert(_,_,detail) error(detail) end
 local p={UserId=321,GetAttribute=function()return nil end}
 for _=1,4 do d.nextOps=0;ops:receive(p,"Hint",4,1) end
 assert(d.wallet.tickets==2 and d.wallet.hints["4"]==1 and d.wallet.gleams==0 and ops.shown[1]==1)
 -- Replay, death and respawn do not own the wallet; a reconnect reloads the same record.
 d.stage=5;d.performanceAttempt={};d.stage=4;d.wallet=Rules.read(copy(record.rewards))
 d.nextOps=0;ops:receive(p,"Hint",4,1);assert(d.wallet.tickets==2)
 d.stage=9;d.nextOps=0;ops:receive(p,"Hint",9,1);assert(d.wallet.tickets==2 and not d.wallet.hints["9"])
end)
test("Purchase eligibility excludes owned tiers, funded wallets, completed and unavailable content",function()
 local ops=setmetatable({options={},context={byId={[4]={},[5]={},[9]={}},eligible=function()return true end},flags={Hints=true}},Ops)
 local d={stage=4,wallet=Rules.read(nil)};assert(ops:canBuyHints({},d))
 d.wallet.tickets=1;assert(not ops:canBuyHints({},d));d.wallet.tickets=0
 d.wallet.hints["4"]=3;assert(not ops:canBuyHints({},d));d.wallet.hints["4"]=nil
 d.finished=true;assert(not ops:canBuyHints({},d));d.finished=nil
 d.stage=9;assert(not ops:canBuyHints({},d))
 local p={GetAttribute=function()return nil end}
 assert(ops:prompt(p,d,"Hints",{stage=4,tier=1,price=15}):find("unavailable"))
 d.stage=4;assert(ops:prompt(p,d,"Hints",{stage=4,tier=2,price=15}):find("unavailable"))
 assert(ops:prompt(p,d,"Hints"):find("unavailable"))
end)
test("Only owned text is sent to the client",function()
 local ops=setmetatable({context={levels=Registry,successor={},byId={}},flags={Shop=false}},Ops)
 function ops:owns()return false end
 local d={stage=4,wallet=Rules.read({hints={["4"]=1}}),progress=Progress.read(nil)}
 local view=ops:public(d);assert(view.hintCount==3 and view.revealedHints[1]==Hints[4].text[1] and not view.revealedHints[2])
 d.stage=9;view=ops:public(d);assert(view.hintCount==0 and next(view.revealedHints)==nil)
end)
return {passed=#passed,cases=passed,productionDataAccess=false,nativePurchases=false}
