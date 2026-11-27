-- One policy for private tutorial interactions. Never grants progression or purchases.
local Gate = {}
Gate.__index = Gate
function Gate.blocks(data)
    return data ~= nil and data.tutorialMode ~= nil
end
function Gate.socialBlocked(sender,target)
    return Gate.blocks(sender) or Gate.blocks(target)
end
function Gate.new(roots, remote, context, close, refresh)
    return setmetatable({roots=roots,remote=remote,context=context,close=close,refresh=refresh,saved={}},Gate)
end
function Gate:sync(tour)
    local id=tour.active
    local key=id and (id..":"..tour.index) or nil
    if key~=self.key then
        self.key,self.tour=key,tour
        self:restore()
        if id then self.close() end
        self.remote:FireServer("TutorialMode",id or false)
        self.refresh()
    end
    if not id then return end
    local target=id==4 and tour.targets[tour:targetKey()] or nil
    for _,root in self.roots do
        for _,b in root:GetDescendants() do
            if b:IsA("GuiButton") and b~=tour.skip and b~=tour.next and (id==4 or b~=tour.targets.sphere) then
                if self.saved[b]==nil then self.saved[b]={b.Interactable,b.Selectable} end
                local enabled=b==target
                b.Interactable,b.Selectable=enabled,enabled
            end
        end
    end
end
function Gate:restore()
    for b,old in self.saved do if b.Parent then b.Interactable,b.Selectable=old[1],old[2] end end
    table.clear(self.saved)
end
function Gate:intercept(button)
    local t=self.tour
    if not t or not t.active then return false end
    if t.active==4 and button==t.targets[t:targetKey()] then
        -- Read-only rehearsal on the real entry, with no menu transactions or invitations.
        t:preview()
    end
    return true
end
function Gate:destroy()
    self:restore()
    self.remote:FireServer("TutorialMode",false)
end
return Gate
