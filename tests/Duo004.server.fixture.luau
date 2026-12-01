-- Append only in Studio with Ephemeral profiles. Never mapped by Rojo or saved.
do
    assert(RunService:IsStudio()and not studioPersistence)
    local f=Instance.new("BindableFunction");f.Name="ParallaxDuo004Test"
    f.OnInvoke=function(action,args)
        args=args or {};local p=Players:FindFirstChild(args.player or "Player1")
        if action=="competition"then
            local s=duo.members[p];return {result=s and s.competition,verified=s and s.run:verified(),
                ms=s and s.run.durationMs,utc=s and s.run.finishedUtc,memory=competition.backend.storage.memory,
                stores=competition.backend.storage.data,rewards=playerStates[p].duoRewards}
        elseif action=="query"then return competition:query(p,args.view or "All-Time",args.partner)
        elseif action=="seedPreview"then
            local R=require(script.Parent.ParallaxDuoRecords)
            competition.nameLookup=function(ids)local rows={}for _,id in ids do table.insert(rows,{Id=id,Username="PreviewUser"..id})end return rows end
            for i=1,55 do
                local t={id=string.format("00000000-0000-4000-8000-%012d",i),pilot=101,pathfinder=200+i,ms=100000+i*137,finished=os.time(),deaths=i%3,season=R.season}
                t.team=R.team(t.pilot,t.pathfinder);t.week=R.week(t.finished);competition.backend:submit(t)
            end
            if p then
                for i=56,57 do
                    local t={id=string.format("00000000-0000-4000-8000-%012d",i),pilot=i==56 and p.UserId or 101,pathfinder=i==56 and 101 or p.UserId,
                        ms=i==56 and 148321 or 150000,finished=os.time(),deaths=i==56 and 0 or 1,season=R.season}
                    t.team=R.team(t.pilot,t.pathfinder);t.week=R.week(t.finished);competition.backend:submit(t)
                end
                competition:load(p)
            end
            competition.cache={};return true
        elseif action=="sendPreview"then
            local value=competition:query(p,args.view or "All-Time",args.partner)
            recordsRemote:FireClient(p,args.view or "All-Time",value);return value
        end
    end
    f.Parent=ServerStorage
end
