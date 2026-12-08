local Config=require(script.Parent.ParallaxAdminConfig)
local Policy={}
export type Command = {action: string, target: number?, value: number?, key: string?, prior: string?, reason: string}
function Policy.integer(v,lo,hi)
    return type(v)=="number" and v==v and v%1==0 and v>=lo and v<=hi
end
function Policy.text(v,max)
    return type(v)=="string" and #v>=3 and #v<=max and v:find("%S")~=nil and not v:find("[%z\1-\8\11\12\14-\31]")
end
function Policy.role(userId,ownerId,moderators)
    if ownerId and userId==ownerId then return "Owner" end
    if not ownerId then return nil end -- An unknown owner must never become a moderator target.
    for _,id in moderators or {} do if userId==id then return "Moderator" end end
    return nil
end
function Policy.validate(role,command,catalogue,levels,studioIds)
    if type(command)~="table" then return false,"Malformed command." end
    for k,v in command do
        if not table.find({"action","target","value","key","prior","reason"},k) or (type(v)~="string" and type(v)~="number") then return false,"Unknown command field." end
    end
    if not Policy.text(command.reason,180) then return false,"Enter a reason (3–180 characters)." end
    local a=command.action
    if role~="Owner" and not (role=="Moderator" and a=="Kick") then return false,"Permission denied." end
    if a=="Announce" then return Policy.text(command.key,160)==true,"Enter a message (3–160 characters)." end
    if not Policy.integer(command.target,studioIds and -(2^52-1) or 1,2^52-1) or command.target==0 then return false,"Select a connected UserId." end
    if a=="IQAdd" or a=="IQDeduct" then return Policy.integer(command.value,1,Config.maxIQDelta),"IQ adjustment exceeds limits." end
    if a=="IQSet" then return Policy.integer(command.value,0,Config.maxIQ),"IQ target exceeds limits." end
    if a=="Tickets" then return Policy.integer(command.value,1,Config.maxTickets),"Ticket quantity exceeds limits." end
    if a=="Sphere" or a=="Title" then return catalogue[a][command.key]~=nil,"Choose a supported item." end
    if a=="Unlock" then return levels[command.value]~=nil and command.value>0,"Choose a released Solo level." end
    if a=="Reverse" then return type(command.prior)=="string" and #command.prior==36,"Choose a prior transaction." end
    if a=="EndDuo" or a=="Kick" or a=="TestRecovery" then return true end
    return false,"Unsupported action."
end
return Policy
