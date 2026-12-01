-- Team-local checkpoint state and one reusable target/burst. Never affects physics.
local Effects={};Effects.__index=Effects
local gold=Color3.fromRGB(217,180,96);local cyan=Color3.fromRGB(113,201,204);local inactive=Color3.fromRGB(168,140,83)
function Effects.new(read,readCue,presentation,rooms)
    local self=setmetatable({read=read,readCue=readCue,presentation=presentation,rooms=rooms,checkpoints={},elapsed=0},Effects)
    self.link=game:GetService("RunService").Heartbeat:Connect(function(dt)
        self.elapsed+=dt;if self.elapsed<.08 then return end;self.elapsed=0;self:step()
    end)
    return self
end
function Effects:clear()
    for _,cp in self.checkpoints do
        for _,p in cp.trim do if p.Parent then p.Color=inactive end end
        if cp.number.Parent then cp.number.Text=string.format("%02d",cp.index)end
    end
    self.checkpoints={};self.room=nil;self.id=nil;self.cp=0
    if self.folder then self.folder:Destroy();self.folder=nil end
    self.target,self.burst,self.emitter,self.light,self.board,self.label=nil,nil,nil,nil,nil,nil
end
function Effects:create()
    local folder=Instance.new("Folder");folder.Name="ParallaxDuoEffects";folder.Parent=workspace;self.folder=folder
    local function anchor(name)
        local p=Instance.new("Part");p.Name=name;p.Size=Vector3.one*.1;p.Anchored=true;p.Transparency=1
        p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Parent=folder;return p
    end
    self.target=anchor("NextTeamTarget");self.burst=anchor("CheckpointBurst")
    local board=Instance.new("BillboardGui");board.Name="TeamCue";board.Size=UDim2.fromOffset(186,34);board.StudsOffset=Vector3.new(0,2,0)
    board.AlwaysOnTop=true;board.MaxDistance=160;board.Parent=self.target;self.board=board
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(20,40,51);label.BackgroundTransparency=.18
    label.TextColor3=gold;label.Font=Enum.Font.GothamBold;label.TextSize=11;label.BorderSizePixel=0;label.Parent=board;self.label=label
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,7);corner.Parent=label
    local a=Instance.new("Attachment");a.Parent=self.burst
    local emitter=Instance.new("ParticleEmitter");emitter.Texture="rbxasset://textures/particles/sparkles_main.dds";emitter.Rate=0
    emitter.Lifetime=NumberRange.new(.35,.55);emitter.Speed=NumberRange.new(1,3);emitter.SpreadAngle=Vector2.new(45,45)
    emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(1,0)})
    emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(1,1)})
    emitter.Color=ColorSequence.new(gold,cyan);emitter.LightEmission=.3;emitter.Parent=a;self.emitter=emitter
    local light=Instance.new("PointLight");light.Color=gold;light.Range=14;light.Shadows=false;light.Enabled=false;light.Parent=self.burst;self.light=light
end
function Effects:step()
    local s=self.read()
    if not s then if self.id then self:clear()end;return end
    if self.id~=s.id then self:clear();self.id=s.id;self.cp=0;self:create()end
    local room=self.rooms:FindFirstChild("SharedStage-1")
    if room and (room~=self.room or os.clock()>(self.scanAt or 0))then
        self.room=room;self.scanAt=os.clock()+1;self.checkpoints={}
        for i=1,10 do
            local gallery=room:FindFirstChild(string.format("Gallery%02d",i));local model=gallery and gallery:FindFirstChild("CheckpointPresentation")
            if model then
                local number=model:FindFirstChild("CheckpointNumber",true);local trim={}
                for _,p in model:GetChildren()do if p:IsA("BasePart")and p:GetAttribute("CheckpointTrim")then table.insert(trim,p)end end
                if number then self.checkpoints[i]={index=i,trim=trim,number=number}end
            end
        end
    end
    if (s.checkpoint or 0)>self.cp then self.cp=s.checkpoint;self.activation=os.clock();self.pendingBurst=true end
    local age=os.clock()-(self.activation or -100)
    local motion=not self.presentation.reduceMotion and self.presentation.quality>1
    for i,cp in self.checkpoints do
        local active=i<=(s.checkpoint or 0)
        cp.number.Text=active and "✓\n"..string.format("%02d",i)or string.format("%02d",i)
        for j,p in cp.trim do
            local sweep=motion and i==self.cp and age<.8 and math.abs(j/#cp.trim-age/.8)<.16
            p.Color=active and (sweep and cyan or gold)or inactive
        end
    end
    local cpPart=room and room:FindFirstChild("Checkpoint"..self.cp)
    if cpPart then self.burst.Position=cpPart.Position-Vector3.yAxis*2 end
    if self.pendingBurst and cpPart then
        if motion and age<1 then self.emitter:Emit(6)end;self.pendingBurst=false
    end
    self.light.Enabled=motion and age<.7 and cpPart~=nil
    if self.light.Enabled then self.light.Brightness=.4*math.max(0,1-age/.7)end
    local cue=self.readCue();local valid=cue and cue.id==s.id and cue.epoch==s.epoch and s.phase=="Playing"
    self.board.Enabled=valid==true
    if valid then self.target.Position=cue.point;self.label.Text=cue.message;self.label.TextColor3=cue.aligned and cyan or gold end
end
function Effects:destroy()self.link:Disconnect();self:clear()end
return Effects
