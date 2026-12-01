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
    primary = Color3.fromRGB(116, 226, 73),
    reward = Color3.fromRGB(255, 208, 67),
    danger = Color3.fromRGB(248, 100, 124),
    syncDecline = Color3.fromRGB(248, 100, 124),
    syncAccept = Color3.fromRGB(116, 226, 73),
    pink = Color3.fromRGB(255, 133, 195),
    lavender = Color3.fromRGB(192, 150, 244),
    mint = Color3.fromRGB(116, 226, 73),
    blue = Color3.fromRGB(82, 185, 250),
    purple = Color3.fromRGB(174, 83, 238),
    shop = Color3.fromRGB(255, 102, 124),
    orange = Color3.fromRGB(255, 166, 51),
    sky = Color3.fromRGB(100, 209, 255),
    cream = Color3.fromRGB(255, 248, 232),
})
Theme.fonts = table.freeze({
    heading = Font.fromName("FredokaOne"),
    body = Font.fromName("Nunito", Enum.FontWeight.Regular),
    strong = Font.fromName("Nunito", Enum.FontWeight.ExtraBold),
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
    object.FontFace = if bold and points >= Theme.sizes.heading then Theme.fonts.heading
        elseif bold then Theme.fonts.strong else Theme.fonts.body
    object.TextSize = points or Theme.sizes.body
    object.LineHeight = bold and Theme.lineHeights.heading or Theme.lineHeights.body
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

function Theme.buttonDepth(button)
    if button:IsA("GuiButton")then Theme.focus(button)end
    local edge=Instance.new("Frame")
    edge.Name,edge.BorderSizePixel,edge.Active="RaisedEdge",0,false
    edge.BackgroundTransparency=0
    edge.Position,edge.Size=UDim2.new(0,3,1,-6),UDim2.new(1,-6,0,Theme.depth.height)
    edge.ZIndex,edge.Parent=button.ZIndex,button
    local corner=Instance.new("UICorner")
    corner.CornerRadius,corner.Parent=UDim.new(1,0),edge
    local function refresh()
        local base=button.BackgroundColor3
        edge.BackgroundColor3=base:Lerp(Theme.colors.outline,Theme.depth.darken)
        Theme.wash(button,Color3.new(1,1,1),Color3.new(.90,.90,.90))
    end
    button:GetPropertyChangedSignal("BackgroundColor3"):Connect(refresh)
    refresh()
end

return table.freeze(Theme)
