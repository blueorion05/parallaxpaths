-- Closed 44-triangle bevel: six faces, twelve edges, eight corners.
-- Shared placement/cache remain authoritative; no subdivision on flat surfaces.
return function(v,f,frame,size,radius,color)
    local h=size/2
    radius=math.min(radius,math.min(h.X,h.Y,h.Z)*.8)
    local inner=h-Vector3.one*radius
    local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
    local function vertex(p,n)
        n=frame:VectorToWorldSpace(n)
        local shade=math.clamp(.45+n.Y*.32-n.X*.12+n.Z*.08,0,1)
        local dark=color:Lerp(Color3.fromRGB(118,133,161),.18)
        local light=color:Lerp(Color3.new(1,1,1),.12)
        return v(frame*p,n,if shade<.5 then dark:Lerp(color,shade*2)else color:Lerp(light,(shade-.5)*2))
    end
    local function polygon(points,n)
        local vertices={}
        for _,p in points do table.insert(vertices,vertex(p,n))end
        for i=2,#vertices-1 do f(vertices[1],vertices[i],vertices[i+1])end
    end
    for i,a in axes do
        local b,c=axes[i%3+1],axes[(i+1)%3+1]
        for _,s in {-1,1}do
            local center=a*h*s
            polygon({center+b*inner+c*inner,center-b*inner+c*inner,center-b*inner-c*inner,center+b*inner-c*inner},a*s)
        end
    end
    for i=1,2 do for j=i+1,3 do
        local a,b,c=axes[i],axes[j],axes[6-i-j]
        for _,s in {-1,1}do for _,t in {-1,1}do
            local p=a*h*s+b*inner*t
            local q=a*inner*s+b*h*t
            polygon({p+c*inner,p-c*inner,q-c*inner,q+c*inner},(a*s+b*t).Unit)
        end end
    end end
    for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
        local sign=Vector3.new(x,y,z)
        local p=inner*sign
        polygon({p+Vector3.xAxis*x*radius,p+Vector3.yAxis*y*radius,p+Vector3.zAxis*z*radius},sign.Unit)
    end end end
end
