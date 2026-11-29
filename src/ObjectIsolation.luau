-- Query filtering complements NoCollisionConstraints, which do not filter casts.
local Players=game:GetService("Players")
local Isolation={revision=0}
local folder,added,removed,partAdded,partRemoved
local function current()
    local found=workspace:FindFirstChild("ParallaxObjectInstances")
    if found~=folder then
        if added then added:Disconnect();removed:Disconnect();partAdded:Disconnect();partRemoved:Disconnect() end
        folder=found;Isolation.revision+=1
        if folder then
            added=folder.ChildAdded:Connect(function() Isolation.revision+=1 end)
            removed=folder.ChildRemoved:Connect(function() Isolation.revision+=1 end)
            -- Private models can replicate their parts after ChildAdded. Refresh
            -- the camera's nonqueryable-decoration cache when those parts arrive.
            partAdded=folder.DescendantAdded:Connect(function(p) if p:IsA("BasePart") then Isolation.revision+=1 end end)
            partRemoved=folder.DescendantRemoving:Connect(function(p) if p:IsA("BasePart") then Isolation.revision+=1 end end)
        end
    end
    return folder
end
function Isolation.owner(character)
    local player=character and Players:GetPlayerFromCharacter(character)
    return player and player.UserId
end
function Isolation.model(part)
    local node=part.Parent
    while node and node~=workspace do
        if node:IsA("Model") and node:GetAttribute("ObjectOwnerId")~=nil then return node end
        node=node.Parent
    end
end
function Isolation.models(character)
    local result={}
    local root=current()
    local owner=Isolation.owner(character)
    if root then for _,model in root:GetChildren() do
        if model:GetAttribute("ObjectOwnerId")==owner then table.insert(result,model) end
    end end
    return result
end
function Isolation.exclude(character)
    local result={character}
    local root=current()
    local owner=Isolation.owner(character)
    if root then for _,model in root:GetChildren() do
        if model:GetAttribute("ObjectOwnerId")~=owner then table.insert(result,model) end
    end end
    return result
end
function Isolation.include(room,character)
    local result={room}
    for _,model in Isolation.models(character) do table.insert(result,model) end
    return result
end
function Isolation.contains(part,roots)
    for _,root in roots do if part:IsDescendantOf(root) then return true end end
    return false
end
return Isolation
