-- Official cartoon identity. Presentation tokens only; independent of room themes.
-- The same source is mapped into ReplicatedFirst for the earliest join frame.
local Theme = {}
Theme.colors = table.freeze({
    base = Color3.fromRGB(99, 66, 139),
    panelTop = Color3.fromRGB(138, 96, 178),
    surface = Color3.fromRGB(218, 197, 242),
    card = Color3.fromRGB(239, 224, 251),
    inset = Color3.fromRGB(193, 166, 225),
    text = Color3.fromRGB(52, 31, 65),
    muted = Color3.fromRGB(94, 67, 116),
    onPanel = Color3.fromRGB(255, 249, 240),
    panelMuted = Color3.fromRGB(237, 224, 253),
    outline = Color3.fromRGB(65, 37, 61),
    shadow = Color3.fromRGB(64, 37, 85),
    cyan = Color3.fromRGB(65, 88, 141), -- semantic accent ink, retained API name
    gold = Color3.fromRGB(137, 79, 26), -- reward ink
    primary = Color3.fromRGB(65, 225, 51),
    reward = Color3.fromRGB(255, 208, 67),
    danger = Color3.fromRGB(248, 100, 124),
    syncDecline = Color3.fromRGB(248, 100, 124),
    syncAccept = Color3.fromRGB(65, 225, 51),
    pink = Color3.fromRGB(255, 109, 184),
    lavender = Color3.fromRGB(192, 150, 244),
    mint = Color3.fromRGB(65, 225, 51),
    blue = Color3.fromRGB(43, 170, 255),
    purple = Color3.fromRGB(165, 55, 245),
    shop = Color3.fromRGB(255, 102, 124),
    orange = Color3.fromRGB(255, 149, 26),
    sky = Color3.fromRGB(100, 209, 255),
    cream = Color3.fromRGB(255, 248, 232),
})
Theme.fonts = table.freeze({
    heading = Font.fromName("FredokaOne"),
    body = Font.fromName("Nunito", Enum.FontWeight.Regular),
    strong = Font.fromName("Nunito", Enum.FontWeight.Bold),
    bodyEnum = Enum.Font.Nunito,
    headingEnum = Enum.Font.FredokaOne,
})
Theme.sizes = table.freeze({micro=10,caption=12,body=14,action=14,lead=16,heading=20,title=23,display=54,touch=44})
Theme.lineHeights = table.freeze({body=1.08,heading=1,action=1})
Theme.radii = table.freeze({small=10,card=14,menu=20})
Theme.spacing = table.freeze({xs=4,small=8,medium=12,large=16,section=24})
Theme.motion = table.freeze({press=.96,focus=1.025,feedback=.1,enter=.25,exit=.18})
Theme.borders = table.freeze({normal=2,focus=3,text=.18})
Theme.depth = table.freeze({height=4,darken=.42,highlight=.16})
Theme.states=table.freeze({hoverMix=.25,pressMix=.25,disabledAlpha=.3,lockedAlpha=.3,disabledArt=.56})
Theme.contexts = table.freeze({StarterSphere="purple",Shop="shop",Friends="syncAccept",Settings="blue",
    Hint="reward",Skip="orange",Gem="pink",IQ="pink",VIP="reward",VIPEmblem="reward",
    Completion="reward",CompletionEmblem="reward",Left="sky",Right="sky"})

function Theme.context(kind)
    return Theme.colors[Theme.contexts[kind] or "purple"]
end

function Theme.wash(object,top,bottom)
    local gradient=object:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
    gradient.Color,gradient.Rotation,gradient.Parent=ColorSequence.new(top,bottom),90,object
end

function Theme.typography(object, points, bold)
    object.FontFace = if bold and points >= 20 then Theme.fonts.heading
        elseif bold then Theme.fonts.strong else Theme.fonts.body
    object.TextSize = points or Theme.sizes.body
    object.LineHeight = bold and Theme.lineHeights.heading or Theme.lineHeights.body
    object.TextStrokeColor3 = Theme.colors.outline
    object.TextStrokeTransparency = 1
end

function Theme.outline(object, thickness)
    local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color, stroke.Thickness, stroke.Transparency = Theme.colors.outline, thickness or Theme.borders.normal, 0
    stroke.Parent = object
    return stroke
end

function Theme.focus(button)
    local selection=Instance.new("Frame")
    selection.Name,selection.BackgroundTransparency="CartoonFocus",1
    selection.Size,selection.Position=UDim2.new(1,8,1,8),UDim2.fromOffset(-4,-4)
    local radius=Instance.new("UICorner")
    radius.CornerRadius,radius.Parent=UDim.new(0,Theme.radii.card),selection
    Theme.outline(selection,Theme.borders.focus)
    button.SelectionImageObject=selection
    button.Destroying:Once(function()selection:Destroy()end)
end

-- Stable hitbox; all shell layers are passive children. No texture dependency.
function Theme.panelDepth(object)
    if object:FindFirstChild("CartoonShell") or object:FindFirstChildWhichIsA("UIGridStyleLayout")then return end
    local shell=Instance.new("Frame")
    shell.Name,shell.BackgroundTransparency,shell.Size="CartoonShell",1,UDim2.fromScale(1,1)
    shell.Active,shell.Selectable,shell.ZIndex=false,false,0
    shell.Parent=object
    local function visibility()shell.Visible=object.BackgroundTransparency<.5 end
    object:GetPropertyChangedSignal("BackgroundTransparency"):Connect(visibility)
    object.ChildAdded:Connect(function(c)if c:IsA("UIGridStyleLayout")then shell:Destroy()end end)
    visibility()
    local function layer(name,inset,y,color)
        local f=Instance.new("Frame")
        f.Name,f.BorderSizePixel,f.Active,f.Selectable=name,0,false,false
        f.Position,f.Size=UDim2.fromOffset(inset,inset+y),UDim2.new(1,-inset*2,1,-inset*2)
        f.BackgroundColor3,f.ZIndex,f.Parent=color,0,shell
        local c=Instance.new("UICorner",f);c.CornerRadius=UDim.new(0,math.max(2,(object:FindFirstChildOfClass("UICorner") and object:FindFirstChildOfClass("UICorner").CornerRadius.Offset or Theme.radii.card)-inset))
        return f
    end
    -- Depth stays inside the original control bounds; no external shadow.
    local silhouette=layer("Silhouette",0,0,Theme.colors.outline)
    local base=layer("RaisedBase",2,0,Theme.colors.shadow)
    local face=layer("FrontFace",3,-1,object.BackgroundColor3)
    face.Size=UDim2.new(1,-6,1,-9)
    local bevel=Instance.new("UIStroke",face)
    bevel.ApplyStrokeMode,bevel.Thickness,bevel.Color,bevel.Transparency=Enum.ApplyStrokeMode.Border,1,Color3.new(1,1,1),.85
    local function refresh()
        local ready=not object:IsA("GuiButton") or object.Interactable
        local color=object.BackgroundColor3
        if not ready then color=color:Lerp(Theme.colors.inset,.65) end
        face.BackgroundColor3=color
        base.BackgroundColor3=color:Lerp(Theme.colors.outline,.6)
        Theme.wash(face,Color3.new(1,1,1),Color3.new(.90,.90,.94))
        bevel.Transparency=ready and .85 or 1
        face.Size=UDim2.new(1,-6,1,ready and -9 or -6)
    end
    object:GetPropertyChangedSignal("BackgroundColor3"):Connect(refresh)
    if object:IsA("GuiButton") then object:GetPropertyChangedSignal("Interactable"):Connect(refresh)end
    refresh()
    return face
end

function Theme.buttonDepth(button)
    if button:FindFirstChild("CartoonShell")then return end
    if button:IsA("GuiButton")then Theme.focus(button)end
    local face=Theme.panelDepth(button)
    local border=button:FindFirstChildOfClass("UIStroke");if border then border.Enabled=false end
    if not button:IsA("GuiButton")then return end
    local text
    if button:IsA("TextButton") then
        text=Instance.new("TextLabel")
        text.Name,text.BackgroundTransparency,text.Size="FaceLettering",1,UDim2.fromScale(1,1)
        text.Active,text.Selectable,text.ZIndex=false,false,2
        text.Parent=button
        local ink=button.TextStrokeTransparency
        local function copy()
            for _,key in {"Text","TextSize","FontFace","TextColor3","TextWrapped","TextScaled","TextXAlignment","TextYAlignment","TextStrokeColor3"}do text[key]=button[key]end
            text.TextStrokeTransparency=ink
            button.TextTransparency,button.TextStrokeTransparency=1,1
        end
        for _,key in {"Text","TextSize","FontFace","TextColor3","TextWrapped","TextScaled"}do button:GetPropertyChangedSignal(key):Connect(copy)end
        button.ChildAdded:Connect(function(c)if c:IsA("UITextSizeConstraint")then c:Clone().Parent=text end end)
        for _,c in button:GetChildren()do if c:IsA("UITextSizeConstraint")then c:Clone().Parent=text end end
        copy()
    end
    local tween
    local function press()
        local player=game:GetService("Players").LocalPlayer
        local reduced=not player or player:GetAttribute("ParallaxJoinReduceMotion")~=false
        local down=button.Interactable and button.GuiState==Enum.GuiState.Press and not reduced
        local hover=button.Interactable and (button.GuiState==Enum.GuiState.Hover or game:GetService("GuiService").SelectedObject==button)
        local resting=button.Interactable and button.BackgroundColor3 or button.BackgroundColor3:Lerp(Theme.colors.inset,.65)
        face.BackgroundColor3=hover and resting:Lerp(Color3.new(1,1,1),.10)or resting
        if tween then tween:Cancel()end
        tween=game:GetService("TweenService"):Create(face,TweenInfo.new(.09),{Position=UDim2.fromOffset(3,down and 5 or 2)})
        tween:Play()
        if text then text.Position=UDim2.fromOffset(0,down and 3 or 0)end
    end
    button:GetPropertyChangedSignal("GuiState"):Connect(press)
    button:GetPropertyChangedSignal("Interactable"):Connect(press)
    button.SelectionGained:Connect(press)
    button.SelectionLost:Connect(press)
    local player=game:GetService("Players").LocalPlayer
    if player then local conn=player:GetAttributeChangedSignal("ParallaxJoinReduceMotion"):Connect(press);button.Destroying:Once(function()conn:Disconnect()end)end
end

return table.freeze(Theme)
