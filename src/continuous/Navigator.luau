-- Reuse the established pointer/touch/gamepad bindings with continuous input
-- and the blue sphere. No discrete resolver or second active navigator.
local Camera=require(script.Parent.Camera)
local O=require(script.Parent.Orientation)
local Renderer=require(script.Parent.Renderer)
local Skins=require(script.Parent.Skins)
local Hit=require(game.ReplicatedStorage.ParallaxGravityNavigator)
local Audio=require(game.ReplicatedStorage.ParallaxAudioController)
local Navigator={}

function Navigator.new(parent,label,getState,send,suspend,Legacy,appearance)
    local self=Legacy.new(parent,label,getState,send,suspend)
    setmetatable(self,{__index=function(_,key) return Navigator[key] or Legacy[key] end})
    self.baseRefresh=Legacy.refresh
    self.viewport:Destroy()
    local gradient=self.grip:FindFirstChildOfClass("UIGradient")
    if gradient then gradient:Destroy() end
    self.grip.BackgroundTransparency=1
    self.skinId = Skins.defaultId
    self.renderer=Renderer.new(self.grip,self.skinId,appearance)
    self.marker.Visible=false
    self.frame,self.target=CFrame.identity,CFrame.identity
    self.sequence=0
    return self
end

function Navigator:refresh()
    self.baseRefresh(self)
    if not self.pad and game:GetService("UserInputService").PreferredInput~=Enum.PreferredInput.Gamepad then
        self.caption.Text,self.caption.Visible="",false
    end
end

function Navigator:setSkin(id, owned, studioTesting)
    -- Session access is separate from legitimate ownership. Production ignores it.
    if game:GetService("RunService"):IsStudio() and studioTesting==true then owned={[id or ""]=true} end
    id = Skins.equip(owned, id)
    self.requestedSkin=id
    if self.skinLoading or id==self.skinId then return end
    if self.skinRetryAfter and self.skinRetryId==id and os.clock()<self.skinRetryAfter then return end
    self.skinLoading=true
    task.spawn(function()
        while self.grip.Parent and self.requestedSkin~=self.skinId do
            local nextId=self.requestedSkin
            local staging=Instance.new("Frame");staging.Name="CosmeticStaging";staging.Visible=false
            staging.Size=UDim2.fromScale(1,1);staging.Parent=self.grip
            local ok,replacement=pcall(Renderer.new,staging,nextId)
            if not ok then staging:Destroy();warn("Sphere cosmetic could not load: "..tostring(replacement));break end
            if replacement.degraded then
                -- Keep the working renderer and input while assets are unavailable.
                self.skinRetryId,self.skinRetryAfter=nextId,os.clock()+5
                replacement:destroy();staging:Destroy()
                if self.requestedSkin==nextId then
                    self.grip:SetAttribute("SphereLoadError",tostring(replacement.loadError));break
                end
                continue
            end
            if self.grip.Parent and self.requestedSkin==nextId then
                replacement.viewport.Parent=self.grip;replacement.rim.Parent=self.grip;replacement.parent=self.grip
                self.renderer:destroy();self.renderer=replacement;self.skinId=nextId
                self.skinRetryAfter,self.skinRetryId=nil,nil
                self.grip:SetAttribute("SphereLoadError",nil)
            else replacement:destroy()end
            staging:Destroy()
        end
        self.skinLoading=false
    end)
end

function Navigator:sync(snapshot)
    if not snapshot then return end
    local changed=not self.session or self.session.epoch~=snapshot.epoch
    self.session=snapshot
    if changed then
        self.gestureCompletion=nil
        self.audioCancelled=false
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
    self.audioCancelled=false
    self.start,self.previous=state,point
    self.dragFrom=self.session.frame
    self.guide=state.tutorialGesture
    self.gestureTravel=0
    self.padPrevious=nil
    if self.guide=="rim" and point.Magnitude<0.7 then
        if game:GetService("UserInputService").PreferredInput~=Enum.PreferredInput.Gamepad then self.start=nil;return false end
    end
    self.freeGrab=if game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Gamepad or self.guide then point.Magnitude>=O.freeGrabRadius else Hit.classify(point,self.captureTouch)=="Rim"
    if self.guide=="horizontal" or self.guide=="vertical" then self.freeGrab=false end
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
    end
    self.target=Camera.drag(self.target,self.start.profile,self.previous,point,self.freeGrab,self.start.sensitivity)
    self.previous=point
end

function Navigator:finish(commit)
    if not commit then self.audioCancelled=true end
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
        if not self.guide or self.guide=="rim" then
            self.target=Camera.drag(self.target,state.profile,Vector2.zero,delta,self.freeGrab,self.start.sensitivity)
            if self.guide=="rim" and self.stick.Magnitude>.18 then
                if self.padPrevious then
                    self.gestureTravel+=math.atan2(self.padPrevious.X*self.stick.Y-self.padPrevious.Y*self.stick.X,self.padPrevious:Dot(self.stick))
                end
                self.padPrevious=self.stick
            end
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
    self.renderer:paint(O.sphere(self.frame,Camera.base(state.profile)),self.start~=nil,self.freeGrab,state.enabled)
    local audio=Audio.get()
    if audio then audio:rotation("Gravity",self.frame,self.session and not self.audioCancelled and not self.session.rejected and (self.session.holding or not self.start),self.session and self.session.epoch,dt) end
    return self.frame
end
return Navigator
