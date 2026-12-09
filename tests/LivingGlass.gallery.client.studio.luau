-- Temporary, client-only visual fixture. Never mapped into the development place.
local Q = {frame=CFrame.identity}
local player = game.Players.LocalPlayer
local Renderer = require(game.ReplicatedStorage.Continuous.Renderer)
local gui = Instance.new("ScreenGui")
gui.Name,gui.IgnoreGuiInset,gui.DisplayOrder = "LivingGlassQA",true,999
gui.Parent = player.PlayerGui
Q.gui = gui
local bg=Instance.new("Frame")
bg.Size,bg.BackgroundColor3,bg.Parent = UDim2.fromScale(1,1),Color3.fromRGB(17,13,35),gui
local host=Instance.new("Frame")
host.BackgroundTransparency,host.Size = 1,UDim2.fromOffset(500,500)
host.Position,host.Parent = UDim2.new(.5,-250,.5,-250),bg
Q.renderer=Renderer.new(host,"sphere.singularity.v1")
assert(Q.renderer.sculpted,host:GetAttribute("SphereMeshFallback"))
Q.renderer.reduceMotion=true
Q.conn=game.RunService.RenderStepped:Connect(function()
    if Q.motion then Q.frame=Q.motion(os.clock()-Q.started) end
    Q.renderer:paint(Q.frame,false,false,false)
end)
function Q.close()
    Q.conn:Disconnect()
    Q.renderer:destroy()
    gui:Destroy()
end
return Q
