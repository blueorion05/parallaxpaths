-- Deterministic guard/storage tests. No native prompt or real purchase here.
local S=game:GetService("ServerScriptService")
local function mode(studio,flag)
    local m=S.ParallaxStudioCommerce:Clone()
    m.Source=m.Source:gsub('local Run = game:GetService%("RunService"%)',
        'local Run = {IsStudio=function() return '..tostring(studio)..' end}')
    m.Source=m.Source:gsub('local Storage = game:GetService%("ServerStorage"%)',
        'local Storage = {GetAttribute=function() return '..tostring(flag)..' end}')
    m.Parent=S
    local result=require(m);m:Destroy();return result
end
assert(mode(false,true).new(true)==nil, "Published servers must ignore opt-in")
assert(mode(true,false).new(true)==nil, "Studio defaults off")
assert(mode(true,true).new(false)==nil, "Memory profiles required")
local a=mode(true,true).new(true)
assert(next(a.ownership)==nil)
a.store:UpdateAsync("receipt",function()return {done=true,nested={amount=100}}end)
local read=a.store:GetAsync("receipt");read.nested.amount=999
assert(a.store:GetAsync("receipt").nested.amount==100)
local b=mode(true,true).new(true)
assert(b.store:GetAsync("receipt")==nil, "Sessions must not retain a ledger")
local O=require(S.ParallaxLiveOperations)
assert(not setmetatable({context={fixture=true}},O):checkoutEnabled())
assert(setmetatable({context={fixture=true},studioCommerce=a},O):checkoutEnabled())
assert(not setmetatable({context={fixture=false},studioCommerce=a},O):checkoutEnabled())
assert(setmetatable({context={fixture=false},studioCommerce=a},O):receipt({})==Enum.ProductPurchaseDecision.NotProcessedYet)
return {passed=4,cases={"Studio/flag/memory triple guard","unowned simulation defaults","isolated copy-safe session ledger","checkout memory guard"}}
