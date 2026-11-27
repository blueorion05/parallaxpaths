-- Observation subscriptions. Drive consent and control stay in ServerMain.
local Players=game:GetService("Players")
local Stream=require(game.ReplicatedStorage.ParallaxSyncCamera)
local Relay={}
Relay.__index=Relay
function Relay.new(remote,control,states,controlling,controlledBy)
    return setmetatable({remote=remote,control=control,states=states,controlling=controlling,
        controlledBy=controlledBy,watching={},watchStarted={},packets={}},Relay)
end
function Relay:audience()
    local counts={}
    for _,target in self.watching do counts[target]=(counts[target] or 0)+1 end
    for _,driver in self.controlledBy do counts[driver]=(counts[driver] or 0)+1 end
    for p,data in self.states do
        local subject=self.controlling[p] or p
        if counts[p]~=data.cameraAudience or subject~=data.cameraSubject then
            data.cameraAudience,data.cameraSubject=counts[p],subject
            self.control:FireClient(p,"CameraAudience",{enabled=(counts[p] or 0)>0})
        end
        local names={}
        for watcher,target in self.watching do if target==p then table.insert(names,watcher.DisplayName) end end
        table.sort(names)
        local text=table.concat(names,", ")
        if text~=data.watcherNames then
            data.watcherNames=text
            self.control:FireClient(p,"WatchAudience",{names=text})
        end
    end
end
function Relay:stop(watcher,message)
    if not self.watching[watcher] then return end
    self.watching[watcher]=nil
    self.watchStarted[watcher]=nil
    watcher:SetAttribute("ParallaxSyncBusy",nil)
    if watcher.Parent==Players then self.control:FireClient(watcher,"WatchStopped",{message=message}) end
end
function Relay:clear(p)
    self:stop(p,"Watch ended.")
    for watcher,target in self.watching do
        if target==p then self:stop(watcher,"Watch ended: teammate changed or left.") end
    end
    self.packets[p]=nil
    self:audience()
end
function Relay:watch(watcher,target)
    local a,b=self.states[watcher],self.states[target]
    local function alive(p)
        local h=p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        return h and h.Health>0
    end
    if watcher==target or not a or not b or a.stage~=b.stage or not alive(watcher) or not alive(target)
        or self.controlling[watcher] or self.controlledBy[watcher] or self.controlling[target]
        or self.controlledBy[target] or self.watching[target] then return end
    self:clear(watcher)
    self.watching[watcher]=target
    watcher:SetAttribute("ParallaxSyncBusy","Watch")
    self.watchStarted[watcher]=os.clock()
    self.control:FireClient(watcher,"WatchStarted",{partnerId=target.UserId})
    self:audience()
    return true
end
function Relay:step(now)
    local changed=false
    for watcher,target in self.watching do
        local a,b=self.states[watcher],self.states[target]
        local started=self.watchStarted[watcher]
        local last=self.packets[target]
        if not a or not b or a.stage~=b.stage or target.Parent~=Players or watcher.Parent~=Players
            or now-started>90 or (now-started>3 and (not last or now-last.at>3)) then
            self:stop(watcher,"Watch ended or timed out.");changed=true
        end
    end
    if changed then self:audience() end
end
function Relay:receive(sender,p,now)
    local subject=self.controlling[sender] or sender
    local data=self.states[subject]
    local root=subject.Character and subject.Character:FindFirstChild("HumanoidRootPart")
    local h=subject.Character and subject.Character:FindFirstChildOfClass("Humanoid")
    if self.controlledBy[sender] or self.watching[sender] or not data or not root or not h or h.Health<=0
        or not data.continuous or not Stream.valid(p,root) or p.subjectId~=subject.UserId
        or p.character~=subject.Character or p.epoch~=data.continuous.protocol.epoch or p.stage~=data.stage then return end
    local previous=self.packets[sender]
    if previous and previous.epoch==p.epoch and (p.sequence<=previous.sequence or now-previous.at<0.04) then return end
    self.packets[sender]={epoch=p.epoch,sequence=p.sequence,at=now}
    -- Presentation metadata comes from validated gameplay, never the camera sender.
    p={subjectId=subject.UserId,character=subject.Character,epoch=p.epoch,stage=data.stage,
        sequence=p.sequence,pose=p.pose,focus=p.focus,fov=p.fov,frame=p.frame,
        holding=data.continuous.hold~=nil,active=table.clone(data.continuous.active),
        routeActive=data.routeActive==true,dialTurned=data.dialTurned==true}
    local owner=self.controlling[sender]
    if owner then self.remote:FireClient(owner,p) end
    for watcher,target in self.watching do if target==subject then self.remote:FireClient(watcher,p) end end
end
return Relay
