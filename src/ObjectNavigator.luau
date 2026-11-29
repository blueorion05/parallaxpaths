-- Reuses the personal sphere's pointer/touch capture and gamepad selection UI.
local Legacy=require(script.Parent.ParallaxGravityNavigator)
local Math=require(script.Parent.ParallaxObjectMath)
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local Gui=game:GetService("GuiService")
local Navigator={}
function Navigator.new(parent,label,getState,send,close)
    local self=Legacy.new(parent,label,getState,send,function() end)
    setmetatable(self,{__index=function(_,key) return Navigator[key] or Legacy[key] end})
    self.close=close;self.grip.Name="ObjectSphere";self.marker.Visible=false
    self.grip.BackgroundColor3=Color3.fromRGB(210,151,32)
    for _,p in self.viewport:GetDescendants() do if p:IsA("BasePart") then p.Color=Color3.fromRGB(244,184,51) end end
    self.angles={pitch=0,yaw=90,roll=0};self.target=Math.copy(self.angles)
    return self
end
function Navigator:sync(s)
    if self.start and not s.holding and s.sequence>=(self.beginSequence or math.huge) then
        self.start,self.pointer,self.stick=nil,nil,nil
    end
    if not self.session or self.session.epoch~=s.epoch then
        self.sequence=s.sequence;self.start,self.pointer,self.stick=nil,nil,nil
        self.angles=Math.copy(s.angles);self.target=Math.copy(s.angles)
    elseif not self.start then self.angles=Math.copy(s.angles);self.target=Math.copy(s.angles) end
    self.session=s;self:refresh()
end
function Navigator:packet(action)
    if not self.session then return end
    self.sequence=math.max(self.sequence,self.session.sequence)+1
    self.send({action=action,id=self.session.id,epoch=self.session.epoch,sequence=self.sequence,angles=Math.copy(self.angles)})
end
function Navigator:begin(point)
    local state=self.getState()
    if self.start or not state.enabled or not self.session then return false end
    self.start,self.previous=state,point
    self.target=Math.copy(self.angles)
    self:packet("Begin");self.beginSequence=self.sequence;self:refresh();return true
end
function Navigator:drag(point)
    if not self.start then return end
    self.target=Math.drag(self.target,self.previous,point,self.session.axes)
    self.previous=point
end
function Navigator:finish(commit)
    if not self.start then return end
    self.start,self.pointer,self.stick=nil,nil,nil
    self:packet(commit and "End" or "Cancel")
    self:refresh()
end
function Navigator:cancel()
    self:finish(false);self.pad=false
    Actions:UnbindAction("ParallaxObjectSphereFocus")
    if Gui.SelectedObject==self.grip then Gui.SelectedObject=nil end
    if self.session then self.close() end
end
function Navigator:focus()
    if self.pad or not self.getState().enabled then return end
    self.pad=true;Gui.SelectedObject=self.grip
    Actions:BindActionAtPriority("ParallaxObjectSphereFocus",function(_,phase,input)
        if input.KeyCode==Enum.KeyCode.Thumbstick2 then
            local stick=Vector2.new(input.Position.X,-input.Position.Y)
            if phase==Enum.UserInputState.Cancel then self:finish(false)
            elseif phase==Enum.UserInputState.End or stick.Magnitude<.18 then
                if self.stick then self:finish(true) end
            elseif not self.pointer and (self.start or self:begin(Vector2.zero)) then self.stick=stick end
        elseif phase==Enum.UserInputState.Begin then
            if input.KeyCode==Enum.KeyCode.ButtonB or input.KeyCode==Enum.KeyCode.ButtonY then self:cancel() end
        end
        return Enum.ContextActionResult.Sink
    end,false,6000,Enum.KeyCode.Thumbstick2,Enum.KeyCode.ButtonB,Enum.KeyCode.ButtonY,Enum.KeyCode.ButtonA)
    self:refresh()
end
function Navigator:tick(dt)
    if not self.session then return end
    if self.start and not self.getState().enabled then self:cancel();return end
    if self.start and self.stick then self:drag(self.previous+self.stick*(2.8*math.min(dt,.05))) end
    if self.start then
        for _,axis in Math.axes do self.angles[axis]+=(self.target[axis]-self.angles[axis])*(1-math.exp(-dt*18)) end
        if os.clock()-(self.sentAt or 0)>.05 then self.sentAt=os.clock();self:packet("Update") end
    end
    self.camera.CFrame=Math.rotation(self.angles)*CFrame.new(0,0,5.6)
    self:refresh()
end
function Navigator:refresh()
    local state=self.getState()
    self.grip.Visible=state.visible
    self.caption.Text=self.start and "Turning object" or self.pad and "Right stick / B to finish" or "Drag to turn the object"
    self.caption.Visible=state.visible
end
return Navigator
