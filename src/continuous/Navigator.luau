-- Reuse the established pointer/touch/gamepad bindings with continuous input
-- and the blue sphere. No discrete resolver or second active navigator.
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
        self.gestureCompletion=nil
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
    local gesture=self.gestureCompletion
    if gesture and snapshot.sequence>=gesture.sequence then
        self.gestureCompletion=nil
        local state=self.getState()
        if not snapshot.rejected and not snapshot.holding and state.context==gesture.context and state.onGesture then
            state.onGesture(gesture.mode,O.angle(gesture.from,snapshot.frame),gesture.directed)
        end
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
    self.dragFrom=self.session.frame
    self.guide=state.tutorialGesture
    self.gestureTravel=0
    if self.guide=="rim" and point.Magnitude<0.7 then
        if game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Gamepad then
            self.previous=Vector2.new(.85,0)
        else self.start=nil;return false end
    end
    self.freeGrab=point.Magnitude>=O.freeGrabRadius
    if self.guide=="horizontal" or self.guide=="vertical" then self.freeGrab=false end
    if self.guide=="rim" then self.freeGrab=true end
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
    if self.guide=="horizontal" then point=Vector2.new(point.X,self.previous.Y)
    elseif self.guide=="vertical" then point=Vector2.new(self.previous.X,point.Y)
    elseif self.guide=="rim" then
        if point.Magnitude<.35 then return end
        -- Tangential travel only: no pitch/yaw from moving into the centre.
        point=point.Unit*self.previous.Magnitude
    end
    if self.guide=="vertical" then self.gestureTravel+=self.previous.Y-point.Y end
    if workspace:GetAttribute("ParallaxTraceInput") then
        self.grip:SetAttribute("ArcPrevious",self.previous)
        self.grip:SetAttribute("ArcPoint",point)
        self.grip:SetAttribute("ArcBefore",self.target)
    end
    if self.guide=="rim" then
        local angle=math.atan2(self.previous.X*point.Y-self.previous.Y*point.X,self.previous:Dot(point))
        self.gestureTravel+=angle
        local base=Camera.base(self.start.profile).Rotation
        self.target=(self.target*base*CFrame.Angles(0,0,-angle*self.start.sensitivity)*base:Inverse()):Orthonormalize()
    else
        self.target=Camera.drag(self.target,self.start.profile,self.previous,point,self.freeGrab,self.start.sensitivity)
    end
    self.previous=point
end

function Navigator:finish(commit)
    if not self.start then
        if not commit then self.gestureCompletion=nil end
        return
    end
    local start=self.start
    self.start,self.pointer,self.stick=nil,nil,nil
    self.target=self.frame
    self:packet(commit and "End" or "Cancel",commit and self.frame or self.session.frame)
    self.ending=self.sequence
    self.gestureCompletion=commit and self.guide and {
        sequence=self.sequence,mode=self.guide,from=self.dragFrom,context=start.context,directed=self.gestureTravel,
    } or nil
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
        local delta=self.stick*(2.8*math.min(dt,0.05))
        if not self.guide then
            self.target=Camera.drag(self.target,state.profile,Vector2.zero,delta,self.freeGrab,self.start.sensitivity)
        elseif self.guide=="rim" then
            local a=math.atan2(self.previous.Y,self.previous.X)+delta.X
            self:drag(Vector2.new(math.cos(a),math.sin(a))*.85)
        else self:drag(self.previous+delta) end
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
