-- Ephemeral ordered traversal evidence and server clock. No profile writes.
local Run={};Run.__index=Run
local function find(room,section,node)
    if node.reference then local a,b=node.reference:match("^([^/]+)/(.+)$");local model=room:FindFirstChild(a);return model and model:FindFirstChild(b) end
    local model=room:FindFirstChild(string.format("Gallery%02d",section));return model and model:FindFirstChild(node.part)
end
function Run.new(room,definitions)
    return setmetatable({room=room,definitions=definitions,checkpoint=0,node=1,deaths=0,proof={},finished=false},Run)
end
function Run:begin(now)
    assert(not self.started and self.checkpoint==0,"Run already started")
    self.started=now
end
function Run:verified()
    if not self.finished or self.checkpoint~=10 or not self.started or not self.durationMs or self.durationMs<=0 then return false end
    local previous=0
    for i=1,10 do
        local proof=self.proof[i]
        if not proof or proof.nodes~=#self.definitions[i].nodes or proof.at<=previous then return false end
        previous=proof.at
    end
    return true
end
function Run:elapsed(now) return self.duration or (self.started and math.max(0,now-self.started) or 0) end
function Run:resetSection()
    self.node=1;self.crossing=nil;self.jump=nil;self.lastSupport=nil;self.lastJump=nil
end
function Run:checkpointAt(index,data,root,now)
    if self.finished or not self.started or index~=self.checkpoint+1 or index>10 then return false,"order" end
    local section=self.definitions[index]
    if self.node<=#section.nodes then return false,"traversal" end
    local zone=self.room:FindFirstChild(section.checkpoint)
    local p=zone.CFrame:PointToObjectSpace(root.Position);local h=zone.Size/2
    local landing=self.room[string.format("Gallery%02d",index)].CheckpointLanding
    if math.abs(p.X)>h.X or math.abs(p.Y)>h.Y or math.abs(p.Z)>h.Z or data.gravitySupport~=landing
        or data.continuous.hold or data.gravityController.up:Dot(Vector3.yAxis)<.8 then return false,"landing" end
    self.checkpoint=index;self.proof[index]={at=now-self.started,nodes=#section.nodes}
    self:resetSection()
    if index==10 then
        self.durationMs=math.floor((now-self.started)*1000+.5);self.duration=self.durationMs/1000
        self.finishedUtc=os.time();self.finished=true
    end
    return true
end
function Run:step(data,root,now)
    if self.finished or not self.started then return end
    local section=math.min(10,self.checkpoint+1);local definition=self.definitions[section]
    local support=data.gravitySupport;local continuous=data.continuous
    if not continuous or not data.gravityController then return end
    local jumpStamp=root:GetAttribute("ParallaxAudioJump")
    if jumpStamp and jumpStamp~=self.lastJump then
        self.lastJump=jumpStamp
        self.jump={from=self.lastSupport,at=now,position=root.Position,air=0}
    end
    if self.jump and not support and not continuous.hold then self.jump.air+=1 end
    if continuous.hold then self.crossing=nil;return end
    local node=definition.nodes[self.node]
    if node then
        local expected=find(self.room,section,node)
        local up=data.gravityController.up
        local point=require(game.ReplicatedStorage.ParallaxDuoCourse).ORIGIN+Vector3.new((section-1)*120,0,0)+node.point
        local offset=root.Position-point;local tangent=offset-node.up*offset:Dot(node.up)
        local valid=support==expected and up:Dot(node.up)>.7 and tangent.Magnitude<8
        if node.jumpFrom then
            local source=find(self.room,section,{part=node.jumpFrom})
            valid=valid and self.jump~=nil and self.jump.from==source and self.jump.air>=2
                and now-self.jump.at<6 and (root.Position-self.jump.position).Magnitude>3
        end
        if node.route then valid=valid and continuous.active[node.route]==true end
        if node.crossing then
            local origin=require(game.ReplicatedStorage.ParallaxDuoCourse).ORIGIN+Vector3.new((section-1)*120,0,0)
            local a,b=origin+node.from,origin+node.to;local path=b-a
            local t=(root.Position-a):Dot(path)/path:Dot(path)
            if valid and t<.4 then self.crossing=self.crossing or {at=now} end
            valid=valid and self.crossing~=nil and now-self.crossing.at>=.25 and t>.65
            if support~=expected and self.crossing and t<.7 then self.crossing=nil end
        end
        if valid then
            self.node+=1;self.crossing=nil
            if node.jumpFrom then self.jump=nil end
        end
    end
    self.lastSupport=support or self.lastSupport
    return self:checkpointAt(section,data,root,now)
end
return Run
