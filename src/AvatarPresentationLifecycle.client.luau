-- Own the cleanup subscriptions outside the replaceable gameplay controller.
-- No polling, name-based sweeps or character manipulation.
local Hold=require(game:GetService("ReplicatedStorage"):WaitForChild("Continuous"):WaitForChild("HoldPresentation"))
local disconnect=Hold.observeOwner()
script.Destroying:Once(disconnect)
