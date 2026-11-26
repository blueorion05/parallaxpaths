-- Reuse the established pointer/touch/gamepad bindings; replace only the
-- preset resolver and rendering for the integrated normal-gravity chapters.
local Camera=require(script.Parent.Camera)
local O=require(script.Parent.Orientation)
local Renderer=require(script.Parent.Renderer)
local Skins=require(script.Parent.Skins)
local Navigator={}

function Navigator.new(parent,label,getState,send,suspend,Legacy)
    local self=Legacy.new(parent,label,getState,send,suspend)
    setmetatable(self,{__index=function(_,key) return Navigator[key] or Legacy[key] end})
    self.viewport:Destroy()
    local gradient=self.grip:FindFirstChildOfClass("UIGradient")
    if gradient then gradient:Destroy() end
    self.grip.BackgroundTransparency=1
    self.renderer=Renderer.new(self.grip,Skins.defaultId)
    self.marker.Visible=false
    self.frame,self.target=CFrame.identity,CFrame.identity
    self.sequence=0
    return self
end

function Navigator:sync(snapshot)
    if not snapshot then return end
    local changed=not self.session or self.session.epoch~=snapshot.epoch
    self.session=snapshot
    if changed then
        self.returnTarget=nil
        self.start,self.pointer,self.stick=nil,nil,nil
        self.suspend(false)
        self.sequence=snapshot.sequence
        self.frame,self.target=snapshot.frame,snapshot.frame
    elseif snapshot.rejected or (self.start and snapshot.sequence>=(self.beginSequence or 0) and not snapshot.holding) then
        if snapshot.rejected then self.ending=nil end
        self.start,self.pointer,self.stick=nil,nil,nil
        self.suspend(false)
        self.returnTarget,self.target=snapshot.frame,snapshot.frame
    elseif not self.start and not self.ending then
        if self.returnTarget then self.returnTarget,self.target=snapshot.frame,snapshot.frame
        else self.frame,self.target=snapshot.frame,snapshot.frame end
    end
    if self.ending and snapshot.sequence>=self.ending then
        if O.angle(self.frame,snapshot.frame)>0.001 then self.returnTarget,self.target=snapshot.frame,snapshot.frame end
        self.ending=nil
    end
end

function Navigator:packet(action,frame)
    local s=self.session
    if not s then return end
    self.sequence+=1
    self.send({action=action,epoch=s.epoch,sequence=self.sequence,frame=frame or self.frame})
end

function Navigator:begin(point)
    local state=self.getState()
    if self.start or not state.enabled or not self.session or self.ending or self.returnTarget then return false end
    self.start,self.previous=state,point
    self.freeGrab=point.Magnitude>=O.freeGrabRadius
    if workspace:GetAttribute("ParallaxTraceInput") then self.grip:SetAttribute("ArcBegin",point) end
    self:packet("Begin",self.session.frame)
    self.beginSequence=self.sequence
    self.suspend(true)
    self:refresh()
    return true
end

function Navigator:drag(point)
    if not self.start then return end
    if (point-self.previous).Magnitude<O.inputFilter then return end
    if workspace:GetAttribute("ParallaxTraceInput") then
        self.grip:SetAttribute("ArcPrevious",self.previous)
        self.grip:SetAttribute("ArcPoint",point)
        self.grip:SetAttribute("ArcBefore",self.target)
    end
    self.target=Camera.drag(self.target,self.start.profile,self.previous,point,self.freeGrab,self.start.sensitivity)
    self.previous=point
end

function Navigator:finish(commit)
    if not self.start then return end
    self.start,self.pointer,self.stick=nil,nil,nil
    self.target=self.frame
    self:packet(commit and "End" or "Cancel",commit and self.frame or self.session.frame)
    self.ending=self.sequence
    self.suspend(false)
    self:refresh()
end

function Navigator:reset()
    self:cancel()
    self.ending=nil
    self.returnTarget=nil
end

function Navigator:tick(dt)
    local state=self.getState()
    if self.start and (not state.enabled or self.start.context~=state.context) then self:cancel() end
    if self.start and self.stick then
        self.target=Camera.drag(self.target,state.profile,Vector2.zero,self.stick*(2.8*math.min(dt,0.05)),self.freeGrab,self.start.sensitivity)
    end
    if self.start then
        self.frame=O.smooth(self.frame,self.target,dt)
        local now=os.clock()
        if now-(self.sentAt or -100)>=0.05 then self.sentAt=now;self:packet("Update") end
    elseif self.returnTarget then
        self.frame=O.smooth(self.frame,self.returnTarget,dt)
        if O.angle(self.frame,self.returnTarget)<0.001 then self.frame=self.returnTarget;self.returnTarget=nil end
    end
    self.renderer:paint(O.sphere(self.frame,Camera.base(state.profile)),self.start~=nil,self.freeGrab)
    return self.frame
end
return Navigator
