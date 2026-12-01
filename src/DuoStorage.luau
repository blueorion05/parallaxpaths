-- Separate from Solo profiles/receipts. Studio never obtains a production store handle.
local Storage={}
local function copy(v)
    if type(v)~="table"then return v end
    local r={}for k,x in v do r[k]=copy(x)end return r
end
function Storage.memory()
    local data={};local adapter={memory=true,data=data,failures={},calls={},failAt={}}
    function adapter:store(name,ordered)
        local bucket=data[name]or {};data[name]=bucket
        local function call(op)
            self.calls[op]=(self.calls[op]or 0)+1
            if self.failAt[op]==self.calls[op]then error("Injected "..op.." interruption")end
            local n=self.failures[op]or 0;if n>0 then self.failures[op]=n-1;error("Injected "..op.." failure")end
        end
        return {
            GetAsync=function(_,key)call("get");return copy(bucket[key])end,
            UpdateAsync=function(_,key,fn)
                call("update");local value=fn(copy(bucket[key]))
                if self.beforeCommit then local hook=self.beforeCommit;self.beforeCommit=nil;hook(name,key);value=fn(copy(bucket[key]))end
                if value~=nil then bucket[key]=copy(value)end;return copy(bucket[key])
            end,
            RemoveAsync=function(_,key)call("remove");bucket[key]=nil end,
            GetSortedAsync=function(_,ascending,size)
                assert(ordered);call("sorted");local rows={}
                for key,value in bucket do table.insert(rows,{key=key,value=value})end
                table.sort(rows,function(a,b)if a.value==b.value then return a.key<b.key end;return if ascending then a.value<b.value else a.value>b.value end)
                while #rows>size do table.remove(rows)end
                return {GetCurrentPage=function()return copy(rows)end}
            end,
        }
    end
    return adapter
end
function Storage.open()
    if game:GetService("RunService"):IsStudio()then return Storage.memory()end
    local service=game:GetService("DataStoreService")
    local stores={}
    return {memory=false,store=function(_,name,ordered)
        local id=(ordered and "o/"or "s/")..name
        if not stores[id]then
            stores[id]=if ordered then service:GetOrderedDataStore("PP_Duo1_"..name)else service:GetDataStore("PP_Duo1_"..name)
        end
        return stores[id]
    end}
end
return Storage
