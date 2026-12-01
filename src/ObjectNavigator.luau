-- The personal sphere's renderer, capture, center/rim gestures and smoothing.
-- Only the projection and authority protocol differ for environmental objects.
local Legacy=require(script.Parent.ParallaxGravityNavigator)
local Continuous=require(script.Parent.Continuous.Navigator)
local Camera=require(script.Parent.Continuous.Camera)
local O=require(script.Parent.Continuous.Orientation)
local Math=require(script.Parent.ParallaxObjectMath)
local Navigator={}
local gold={color=Color3.fromRGB(230,164,31),guides=Color3.fromRGB(255,231,153),
    material=Enum.Material.SmoothPlastic,ringColor=Color3.fromRGB(255,210,79),
    ringTilt=math.rad(-22),ringRadius=1.22}

function Navigator.new(parent,label,getState,send,close)
    local self=Continuous.new(parent,label,getState,send,function() end,Legacy,gold)
    setmetatable(self,{__index=function(_,key) return Navigator[key] or Continuous[key] or Legacy[key] end})
    self.close=close;self.grip.Name="ObjectSphere"
    self.focusAction,self.focusPriority="ParallaxObjectSphereFocus",6000
    self.angles={pitch=0,yaw=0,roll=0};self.targetAngles=Math.copy(self.angles)
    return self
end
function Navigator:rebase(state,basis)
    local mapping=Math.controlMapping(Camera.base(state.profile),state.view,basis or (self.session and self.session.basis))
    if self.mapping and O.angle(self.mapping,mapping)>.000001 then
        -- Camera/gravity changes alter the view, never the physical target.
        self.frame=Math.controlFrame(Math.rotation(self.angles),mapping)
        self.target=Math.controlFrame(Math.rotation(self.targetAngles),mapping)
        if self.returnTarget then self.returnTarget=Math.controlFrame(Math.rotation(self.session.angles),mapping) end
    end
    self.mapping=mapping
end
function Navigator:sync(s)
    self:rebase(self.getState(),s.basis)
    s.frame=Math.controlFrame(Math.rotation(s.angles),self.mapping)
    local changed=not self.session or self.session.epoch~=s.epoch
    if changed then
        self.sequence=s.sequence;self.start,self.pointer,self.stick=nil,nil,nil
        self.ending,self.returnTarget=nil,nil
        self.angles=Math.copy(s.angles);self.targetAngles=Math.copy(s.angles)
        self.frame,self.target=s.frame,s.frame
    elseif (s.notice and not s.holding) or (self.start and not s.holding and s.sequence>=(self.beginSequence or math.huge)) then
        self.start,self.pointer,self.stick=nil,nil,nil
        self.ending=nil;self.targetAngles=Math.copy(s.angles)
        self.target,self.returnTarget=s.frame,s.frame
        -- A blocked turn must never leave a freely spinning prediction on screen.
        if s.notice then self.frame=s.frame;self.angles=Math.copy(s.angles);self.returnTarget=nil end
    elseif not self.start then
        self.targetAngles=Math.copy(s.angles);self.target=s.frame
        self.returnTarget=O.angle(self.frame,s.frame)>.001 and s.frame or nil
    end
    if self.ending and s.sequence>=self.ending then self.ending=nil end
    self.session=s;self:refresh()
end
function Navigator:packet(action,frame)
    if not self.session then return end
    self.sequence=math.max(self.sequence,self.session.sequence)+1
    self.send({action=action,id=self.session.id,epoch=self.session.epoch,sequence=self.sequence,
        angles=Math.project(Math.objectFrame(frame or self.frame,self.mapping),self.angles,self.session.axes)})
end
function Navigator:begin(point)
    self:rebase(self.getState())
    local begun=Continuous.begin(self,point)
    if begun then self.targetAngles=Math.copy(self.angles) end
    return begun
end
function Navigator:drag(point)
    self:rebase(self.getState())
    Continuous.drag(self,point)
    if not self.start then return end
    self.targetAngles=Math.project(Math.objectFrame(self.target,self.mapping),self.targetAngles,self.session.axes)
    self.target=Math.controlFrame(Math.rotation(self.targetAngles),self.mapping)
end
function Navigator:cancel()
    Legacy.cancel(self)
    if self.session then self.close() end
end
function Navigator:tick(dt)
    if not self.session then return end
    local state=self.getState()
    self:rebase(state)
    if self.start and (not state.enabled or self.start.context~=state.context) then self:cancel();return end
    -- Same stick rate, deadzone and center gesture as the personal sphere.
    if self.start and self.stick then self:drag(self.previous+self.stick*(2.8*math.min(dt,.05))) end
    if self.start or self.returnTarget then
        local control=O.smooth(self.frame,self.returnTarget or self.target,dt)
        self.angles=Math.project(Math.objectFrame(control,self.mapping),self.angles,self.session.axes)
        self.frame=Math.controlFrame(Math.rotation(self.angles),self.mapping)
        if self.returnTarget and O.angle(self.frame,self.returnTarget)<.001 then
            self.frame=self.returnTarget;self.angles=Math.copy(self.session.angles);self.returnTarget=nil
        end
    end
    if self.start and os.clock()-(self.sentAt or -100)>=.05 then self.sentAt=os.clock();self:packet("Update") end
    self.renderer:paint(O.sphere(self.frame,Camera.base(state.profile)),self.start~=nil,self.freeGrab,state.enabled)
    self:refresh()
end
return Navigator
