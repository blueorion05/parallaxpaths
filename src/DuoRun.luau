-- Ephemeral ordered traversal evidence and server clock. No profile writes.
local Run={};Run.__index=Run
local function find(room,section,node)
    if node.reference then local a,b=node.reference:match("^([^/]+)/(.+)$");local model=room:FindFirstChild(a);return model and model:FindFirstChild(b) end
    local model=room:FindFirstChild(string.format("Gallery%02d",section));return model and model:FindFirstChild(node.part)
end
function Run.new(room,definitions)
    return setmetatable({room=room,definitions=definitions,checkpoint=0,node=1,deaths=0,proof={},finished=false},Run)
end
function Run:begin(now) self.started=now end
function Run:elapsed(now) return self.duration or (self.started and math.max(0,now-self.started) or 0) end
function Run:cue(data,root)
    local section=math.min(10,self.checkpoint+1);local definition=self.definitions[section]
    if section==7 then
        local origin=require(game.ReplicatedStorage.ParallaxDuoCourse).ORIGIN+Vector3.new(720,0,0)
        local p=root.Position-origin
        if p.X<52 and data.gravityController.up.Y>.8 then
            local target=p.X<33 and 34 or 49
            return {point=origin+Vector3.new(target,2.65,0),normal=Vector3.yAxis,message="PATH · JUMP THE STRIP",safe=data.gravitySupport~=nil,key="7/strip/"..target}
        elseif p.X>54 and p.Y<16 and data.gravityController.up:Dot(-Vector3.xAxis)>.8 then
            return {point=origin+Vector3.new(58.35,19,0),normal=-Vector3.xAxis,message="PATH · JUMP WALL STRIP",safe=data.gravitySupport~=nil,key="7/walljump"}
        end
    end
    local node=definition.nodes[self.node]
    if not node then return {point=self.room[definition.checkpoint].Position,normal=Vector3.yAxis,message="STEP ON THE SEAL",safe=true,key=section.."/seal"}end
    local normal=node.up;local aligned=node.route and data.continuous.active[node.route]==true
    local safe=data.gravitySupport~=nil and root.AssemblyLinearVelocity.Magnitude<2 and not data.continuous.hold
    local plane=data.gravityController.up:Dot(normal)>.8
    local orientation=normal.Y<-.7 and "CEILING"or normal.Y>.7 and "FLOOR"or "WALL"
    local message=data.continuous.hold and "WAIT · TURNING"or not plane and (node.jumpFrom and "JUMP · THEN "..orientation or (safe and "SAFE · "or "STAGE · ")..orientation)
        or node.route and (aligned and "ALIGNED · CROSS"or "WAIT · ALIGN GOLD EDGES")or node.jumpFrom and "PATH · JUMP"or "PATH · MOVE TO MARK"
    return {point=require(game.ReplicatedStorage.ParallaxDuoCourse).ORIGIN+Vector3.new((section-1)*120,0,0)+node.point+normal*2.65,
        normal=normal,message=message,safe=safe,aligned=aligned==true,key=section.."/"..self.node.."/"..message}
end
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
    if index==10 then self.duration=math.floor((now-self.started)*1000+.5)/1000;self.finished=true end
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
