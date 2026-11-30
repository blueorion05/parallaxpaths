-- Real body traversal driven by production input through two real clients.
-- No pose writes, checkpoint grants or changes to production validation.
local result={kind="Scripted intent in real multi-client physics",sections={}}
local ok,issue=xpcall(function()
    for index=1,10 do
        local snapshot=game.ServerStorage.Duo002Driver:Invoke(index)
        result.sections[index]=snapshot.members.Player2
        workspace:SetAttribute("Duo002TraversalCheckpoint",index)
        workspace:SetAttribute("Duo002Traversal",game.HttpService:JSONEncode(result))
    end
    result.final=game.ServerStorage.ParallaxDuo002Test:Invoke("snapshot")
end,debug.traceback)
result.passed=ok
if not ok then result.error=tostring(issue)end
workspace:SetAttribute("Duo002Traversal",game.HttpService:JSONEncode(result))
