-- Client UI fixture using production Panel; fake remote records requests only.
-- Set _G.PPHintFixtureText to the server-authored Level5 tiers before running.
local Panel=require(game.ReplicatedStorage.ParallaxOperationsUI)
local player=game.Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name,gui.ScreenInsets,gui.DisplayOrder="PPHintReadability",Enum.ScreenInsets.CoreUISafeInsets,100
gui.Parent=player.PlayerGui
local event=Instance.new("BindableEvent")
local sent={}
local remote={OnClientEvent=event.Event}
function remote:FireServer(...)table.insert(sent,{...})end
local p=Panel.new(gui,remote,{reduceMotion=true})
p.state={stage=5,tickets=1,hintTier=0,hintCount=3,hintCost=1,revealedHints={},catalogue={}}
p:show("Hints");p:hint(5,1)
assert(p.confirm and p.confirm.title:find("NEW hint 1"))
p:close(true);assert(#sent==0,"Cancel consumed a ticket")
p.state.tickets=0;p.state.catalogue={{key="Hints",id=3737296272,ready=true}}
p.prices["Hints:3737296272"]={price=15,expires=os.clock()+60}
p:hint(5,1)
assert(p.confirm and p.confirm.message:find("15 Robux",1,true) and p.confirm.title:find("hint 1 of 3",1,true))
p:close(true);assert(#sent==0,"Checkout cancellation emitted purchase")
p:hint(5,1);p.confirm.callback()
assert(#sent==1 and sent[1][1]=="Purchase" and sent[1][3].tier==1 and sent[1][3].price==15)
assert(p.state.tickets==0 and p.state.hintTier==0,"Prompt granted guidance")
p.confirm=nil
p.state.hintTier=3;p.state.revealedHints=_G.PPHintFixtureText
p:hint(5,3)
assert(sent[2][1]=="Hint" and sent[2][3]==3 and not p.confirm)
_G.HintUIFixture={panel=p,gui=gui,event=event,sent=sent,checks=5}
return "PASS: cancellation, quoted next tier, request-only purchase, free reread; Level5 tier3 shown"
