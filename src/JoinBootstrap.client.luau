-- ReplicatedFirst starts before StarterPlayerScripts and normal HUD construction.
local ok,err=pcall(function()
    require(script.Parent:WaitForChild("ParallaxJoinExperience",5)).run()
end)
if not ok then
    game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
    local pg=game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    local gui=pg and pg:FindFirstChild("ParallaxJoin")
    if gui then gui:Destroy() end
    warn("Parallax join bootstrap: "..tostring(err))
end
