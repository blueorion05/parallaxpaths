-- Read-only source snapshots in an unsaved local Play client.
local R=game.ReplicatedStorage
local Renderer=require(R.Continuous.Renderer)
local items=require(R.ParallaxSphereCatalogue).items
local Q={renderers={},stats={}}
local gui=Instance.new('ScreenGui');gui.IgnoreGuiInset=true;gui.DisplayOrder=999;gui.Name='CollectionAudit';gui.Parent=game.Players.LocalPlayer.PlayerGui
local bg=Instance.new('Frame');bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(18,14,32);bg.Parent=gui
local function label(s,x,y,w,size)local l=Instance.new('TextLabel');l.Text=s;l.TextSize=size or 13;l.TextColor3=Color3.fromRGB(240,230,255);l.BackgroundTransparency=1;l.Size=UDim2.fromOffset(w,24);l.Position=UDim2.fromOffset(x,y);l.Parent=bg end
function Q.page(page)
 for _,r in Q.renderers do r:destroy()end;table.clear(Q.renderers);bg:ClearAllChildren()
 label('Collection audit / '..page..' of 9 / icon and unchanged current renderer',0,2,bg.AbsoluteSize.X,18)
 for row=1,2 do
  local item=items[(page-1)*2+row];local y=40+(row-1)*260
  label(item.name..(item.art=='Singularity'and' / APPROVED 562'or''),0,y,220,16)
  for i,spec in {{160,false},{160,true},{94,false},{94,true},{84,false},{84,true}}do
   local x=({5,180,365,475,590,690})[i]
   local h=Instance.new('Frame');h.BackgroundTransparency=1;h.Size=UDim2.fromOffset(spec[1],spec[1]);h.Position=UDim2.fromOffset(x,y+50);h.Parent=bg
   if spec[2]then
    local r=Renderer.new(h,item.key);assert(r.sculpted,item.name);r.reduceMotion=true;r.quality=3;r:paint(CFrame.identity,false,false,false);table.insert(Q.renderers,r)
    local c={parts=0,triangles=0};for _,p in r.sculpted.parts do if p.Transparency<1 then c.parts+=1;c.triangles+=p:GetAttribute('Triangles')or 0 end end;Q.stats[item.name]=c
   else local a=Instance.new('ImageLabel');a.Image=require(R.ParallaxUIAssets).spheres[item.art];a.BackgroundTransparency=1;a.Size=UDim2.fromScale(1,1);a.Parent=h end
   label((spec[2]and'3D 'or'Icon ')..spec[1],x,y+25,spec[1],11)
  end
 end
 return Q.stats
end
local b=Instance.new('BindableFunction');b.Name='AuditControl';b.OnInvoke=function(page)return Q.page(page)end;b.Parent=R
return Q
