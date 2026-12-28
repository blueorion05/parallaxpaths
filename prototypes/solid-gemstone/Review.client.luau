local R=game.ReplicatedStorage
local F=require(R.Review.Foundations)
local Current=require(R.Continuous.Renderer)
local Q={skin='StarterBlue',quality=3,reduced=false,dark=true,items={},frame=CFrame.identity,view='front'}
local gui=Instance.new('ScreenGui');gui.Name='SolidGemReview';gui.IgnoreGuiInset=true;gui.DisplayOrder=999;gui.Parent=game.Players.LocalPlayer.PlayerGui
local bg=Instance.new('Frame');bg.Size=UDim2.fromScale(1,1);bg.BorderSizePixel=0;bg.Parent=gui
local function label(s,x,y,w,size)local l=Instance.new('TextLabel');l.Text=s;l.Size=UDim2.fromOffset(w,28);l.Position=UDim2.fromOffset(x,y);l.TextSize=size or 15;l.BackgroundTransparency=1;l.TextColor3=Q.dark and Color3.fromRGB(240,230,255)or Color3.fromRGB(31,24,56);l.Parent=bg end
function Q.draw()
 for _,i in Q.items do i.r:destroy()end;table.clear(Q.items);bg:ClearAllChildren()
 bg.BackgroundColor3=Q.dark and Color3.fromRGB(13,11,28)or Color3.fromRGB(197,226,248)
 local width=bg.AbsoluteSize.X;local step=width/3
 label(Q.skin..' / '..Q.view..' / '..(Q.quality==1 and'Low' or'Full')..' / Reduced Motion '..tostring(Q.reduced),0,7,width,20)
 for col,title in {'Official icon','Current implementation','Proposed / local only'}do
  local x=(col-1)*step;label(title,x,43,step,16)
  for row,size in {200,94,84}do
   local y=row==1 and 90 or 345
   local px=row==1 and x+step/2-size/2 or x+step/2+(row==2 and -110 or 12)
   local h=Instance.new('Frame');h.BackgroundTransparency=1;h.Size=UDim2.fromOffset(size,size);h.Position=UDim2.fromOffset(px,y);h.Parent=bg
   if col==1 then local im=Instance.new('ImageLabel');im.Image=require(R.ParallaxUIAssets).spheres[Q.skin];im.Size=UDim2.fromScale(1,1);im.BackgroundTransparency=1;im.Parent=h
   else
    local r=col==2 and Current.new(h,Q.skin=='Amber'and'sphere.amber.v1'or'sphere.blue.v1')or F.new(h,Q.skin,Q.quality)
    local pos=({front=Vector3.new(0,0,6),rear=Vector3.new(0,0,-6),side=Vector3.new(6,0,.01),top=Vector3.new(0,6,.01),angled=Vector3.new(4,3,5)})[Q.view]
    local cf=CFrame.lookAt(pos.Unit*6,Vector3.zero)
    r.viewport.CurrentCamera.CFrame=cf
    if col==3 then r.view:PivotTo(cf.Rotation)else for _,p in r.sculpted.parts do if p:GetAttribute('SphereFrame')=='View'then p.CFrame=cf.Rotation end end end
    table.insert(Q.items,{r=r,new=col==3})
   end
   label(tostring(size)..' UI px',px,y+size+7,size,12)
  end
 end
 label('Unapproved prototypes / main development and Singularity unchanged',0,510,width,13)
 label('S: skin   B: background   L: Low Effects   R: Reduced Motion   M: all-axis rotation',0,540,width,12)
end
game:GetService('UserInputService').InputBegan:Connect(function(input,processed)
 if processed then return end
 local k=input.KeyCode
 if k==Enum.KeyCode.S then Q.skin=Q.skin=='Amber'and'StarterBlue'or'Amber'
 elseif k==Enum.KeyCode.B then Q.dark=not Q.dark
 elseif k==Enum.KeyCode.L then Q.quality=Q.quality==1 and 3 or 1
 elseif k==Enum.KeyCode.R then Q.reduced=not Q.reduced
 elseif k==Enum.KeyCode.M then Q.started=os.clock();return
 else return end
 Q.draw()
end)
Q.draw()
game.RunService.RenderStepped:Connect(function()
 local now=os.clock();if Q.started then local t=now-Q.started;local axis=t<4 and Vector3.xAxis or t<8 and Vector3.yAxis or Vector3.zAxis;Q.frame=CFrame.fromAxisAngle(axis,(t%4)*math.pi/2);if t>12 then Q.started=nil;Q.frame=CFrame.identity end end
 for _,i in Q.items do if i.new then
  if Q.sample then local s=i.r.sparkle;s.mode=Q.quality==1 and'low'or'full';s.position=s.placements[1];s.start=now-.425 end
  i.r:paint(Q.frame,now,Q.reduced)
 else i.r.quality=Q.quality;i.r.reduceMotion=Q.reduced;i.r:paint(Q.frame,false,false,false)end end
end)
local b=Instance.new('BindableFunction');b.Name='FoundationControl';b.Parent=R
b.OnInvoke=function(action,value)
 if action=='motion'then Q.started=os.clock();return true
 elseif action=='sample'then Q.sample=value;return true
 elseif action=='pulse'then for _,i in Q.items do if i.new then local s=i.r.sparkle;s.mode=Q.quality==1 and'low'or'full';s.position=s.placements[1];s.start=os.clock()-.425 end end;return true
 elseif action=='stats'then local out={};for _,i in Q.items do if i.new then table.insert(out,i.r:counts())end end;return out
 else Q[action]=value;Q.draw()end;return true
end
