--[[
    FAST ROB | HVH CLIENT
    Premium Purple UI + client-side features
    Executor: Xeno (best-effort compatibility)
    Menu: INSERT | Aim: hold RMB by default

    NOTE:
    This is a client-side test HUD. ESP/camera/UI work locally.
    Movement and firing may be corrected or rejected by the game server.
    Use only in your own/private FAST ROB test experience.
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    error("FAST ROB HVH: LocalPlayer unavailable")
end

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then
            return result
        end
    end
    local ok, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and core then
        return core
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
pcall(function()
    local old = GuiParent:FindFirstChild("FASTROB_HVH_CLIENT")
    if old then old:Destroy() end
end)

--============================================================
-- CONFIG / THEME
--============================================================

local Accents = {
    PURPLE = Color3.fromRGB(166, 112, 255),
    PINK = Color3.fromRGB(255, 96, 190),
    CYAN = Color3.fromRGB(93, 205, 255),
    RED = Color3.fromRGB(255, 88, 108),
    LIME = Color3.fromRGB(185, 235, 105),
}

local Config = {
    MenuKey = Enum.KeyCode.Insert,
    Notifications = true,
    AccentName = "PURPLE",
    UIScale = 1,

    -- COMBAT
    AimAssist = false,
    AimKey = Enum.UserInputType.MouseButton2,
    AimPart = "Head",
    AimFOV = 130,
    AimSmoothness = 8,
    StickyTarget = true,
    TeamCheck = true,
    VisibleCheck = true,
    TargetNPCs = true,
    TriggerBot = false,
    TriggerDelay = 60,
    TriggerInterval = 120,

    -- VISUALS
    ESP = false,
    Boxes = true,
    BoxStyle = "FULL",
    Names = true,
    HealthBar = true,
    Distance = true,
    Chams = false,
    Skeleton = false,
    Snaplines = false,
    OffscreenArrows = false,
    MaxDistance = 1500,
    FOVCircle = true,
    Tracers = true,
    Crosshair = true,
    CrosshairSize = 7,
    CrosshairGap = 5,
    CrosshairSpin = false,
    Hitmarker = true,
    TargetPanel = true,
    Radar = false,
    RadarRange = 250,
    Watermark = true,
    ModuleList = true,

    -- WORLD / MOVEMENT
    Fullbright = false,
    NoFog = false,
    CustomFOV = false,
    CameraFOV = 90,
    Speed = false,
    WalkSpeed = 32,
    Jump = false,
    JumpPower = 80,
    Bhop = false,
    InfiniteJump = false,
    Fly = false,
    FlySpeed = 60,
    NoClip = false,
}

local Theme = {
    Background = Color3.fromRGB(12, 11, 18),
    Sidebar = Color3.fromRGB(17, 15, 25),
    Panel = Color3.fromRGB(22, 19, 32),
    Panel2 = Color3.fromRGB(30, 26, 43),
    Hover = Color3.fromRGB(41, 35, 57),
    Border = Color3.fromRGB(56, 47, 75),
    Text = Color3.fromRGB(245, 241, 255),
    Soft = Color3.fromRGB(181, 171, 201),
    Muted = Color3.fromRGB(112, 103, 133),
    Green = Color3.fromRGB(105, 235, 160),
    Red = Color3.fromRGB(255, 92, 112),
    Accent = Accents.PURPLE,
}

local ThemeCallbacks = {}
local function OnTheme(callback)
    table.insert(ThemeCallbacks, callback)
end

local function ApplyTheme()
    Theme.Accent = Accents[Config.AccentName] or Accents.PURPLE
    for _, callback in ipairs(ThemeCallbacks) do
        pcall(callback)
    end
end

local Connections = {}
local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

local Unloaded = false
local Unload

--============================================================
-- UI HELPERS
--============================================================

local function New(className, parent, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function Corner(object, radius)
    return New("UICorner", object, {
        CornerRadius = UDim.new(0, radius or 7)
    })
end

local function Stroke(object, color, transparency, thickness)
    return New("UIStroke", object, {
        Color = color or Theme.Border,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
    })
end

local function MakeText(parent, properties)
    properties = properties or {}
    properties.BackgroundTransparency = properties.BackgroundTransparency or 1
    properties.Font = properties.Font or Enum.Font.Gotham
    properties.TextColor3 = properties.TextColor3 or Theme.Text
    properties.TextSize = properties.TextSize or 12
    properties.TextXAlignment = properties.TextXAlignment or Enum.TextXAlignment.Left
    properties.TextYAlignment = properties.TextYAlignment or Enum.TextYAlignment.Center
    return New("TextLabel", parent, properties)
end

local function MakeButton(parent, properties)
    properties = properties or {}
    properties.BackgroundTransparency = properties.BackgroundTransparency or 1
    properties.BorderSizePixel = 0
    properties.AutoButtonColor = false
    properties.Font = properties.Font or Enum.Font.Gotham
    properties.TextColor3 = properties.TextColor3 or Theme.Text
    properties.TextSize = properties.TextSize or 12
    return New("TextButton", parent, properties)
end

local function Tween(object, duration, properties, style)
    if not object or not object.Parent then return end
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local Gui = New("ScreenGui", GuiParent, {
    Name = "FASTROB_HVH_CLIENT",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

--============================================================
-- NOTIFICATIONS
--============================================================

local ToastHolder = New("Frame", Gui, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -18, 0, 18),
    Size = UDim2.fromOffset(280, 260),
    BackgroundTransparency = 1,
    ZIndex = 100,
})
New("UIListLayout", ToastHolder, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
})

local ToastOrder = 0
local function Notify(message, color)
    if Unloaded or not Config.Notifications then return end
    ToastOrder += 1

    local toast = New("Frame", ToastHolder, {
        LayoutOrder = ToastOrder,
        Size = UDim2.fromOffset(260, 42),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 1,
        ZIndex = 101,
    })
    Corner(toast, 8)
    Stroke(toast, Theme.Border, 0.2)

    local edge = New("Frame", toast, {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new(0, 3, 1, -16),
        BackgroundColor3 = color or Theme.Accent,
        BackgroundTransparency = 1,
        ZIndex = 102,
    })
    Corner(edge, 3)

    local label = MakeText(toast, {
        Position = UDim2.fromOffset(13, 0),
        Size = UDim2.new(1, -20, 1, 0),
        Text = tostring(message),
        Font = Enum.Font.Code,
        TextSize = 11,
        TextTransparency = 1,
        ZIndex = 102,
    })
    local scale = New("UIScale", toast, { Scale = 0.88 })

    Tween(toast, 0.2, { BackgroundTransparency = 0.04 })
    Tween(edge, 0.2, { BackgroundTransparency = 0 })
    Tween(label, 0.2, { TextTransparency = 0 })
    Tween(scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)

    task.delay(2.4, function()
        if not toast.Parent then return end
        Tween(toast, 0.2, { BackgroundTransparency = 1 })
        Tween(edge, 0.2, { BackgroundTransparency = 1 })
        Tween(label, 0.2, { TextTransparency = 1 })
        Tween(scale, 0.2, { Scale = 0.9 })
        task.delay(0.24, function()
            if toast.Parent then toast:Destroy() end
        end)
    end)
end

--============================================================
-- MAIN WINDOW
--============================================================

local Shadow = New("Frame", Gui, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(790, 550),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.42,
    ZIndex = 1,
})
Corner(Shadow, 14)

local Window = New("Frame", Gui, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(790, 550),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 2,
})
Corner(Window, 13)
local WindowStroke = Stroke(Window, Theme.Accent, 0.15, 1.2)
local WindowScale = New("UIScale", Window, { Scale = 0.94 })
local ShadowScale = New("UIScale", Shadow, { Scale = 0.94 })
Tween(WindowScale, 0.35, { Scale = Config.UIScale }, Enum.EasingStyle.Back)
Tween(ShadowScale, 0.35, { Scale = Config.UIScale }, Enum.EasingStyle.Back)

local topGlow = New("Frame", Window, {
    Position = UDim2.fromOffset(22, 0),
    Size = UDim2.new(1, -44, 0, 2),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    ZIndex = 8,
})
New("UIGradient", topGlow, {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    }),
})

-- Sidebar
local Sidebar = New("Frame", Window, {
    Size = UDim2.new(0, 174, 1, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0,
    ZIndex = 3,
})

local Brand = MakeText(Sidebar, {
    Position = UDim2.fromOffset(19, 19),
    Size = UDim2.fromOffset(140, 28),
    Text = "FAST ROB",
    Font = Enum.Font.GothamBlack,
    TextSize = 21,
})
local BrandSub = MakeText(Sidebar, {
    Position = UDim2.fromOffset(20, 48),
    Size = UDim2.fromOffset(145, 17),
    Text = "HVH  /  PREMIUM CLIENT",
    Font = Enum.Font.Code,
    TextSize = 9,
    TextColor3 = Theme.Accent,
})
New("Frame", Sidebar, {
    Position = UDim2.fromOffset(17, 78),
    Size = UDim2.new(1, -34, 0, 1),
    BackgroundColor3 = Theme.Border,
})
MakeText(Sidebar, {
    Position = UDim2.fromOffset(20, 94),
    Size = UDim2.fromOffset(130, 16),
    Text = "NAVIGATION",
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = Theme.Muted,
})

local NavMarker = New("Frame", Sidebar, {
    Position = UDim2.fromOffset(10, 121),
    Size = UDim2.new(1, -20, 0, 40),
    BackgroundColor3 = Theme.Panel2,
    BackgroundTransparency = 0.08,
    ZIndex = 3,
})
Corner(NavMarker, 7)
local NavMarkerLine = New("Frame", NavMarker, {
    Position = UDim2.fromOffset(0, 9),
    Size = UDim2.fromOffset(3, 22),
    BackgroundColor3 = Theme.Accent,
    ZIndex = 5,
})
Corner(NavMarkerLine, 3)

local TabNames = { "COMBAT", "VISUALS", "WORLD", "SETTINGS" }
local TabIcons = { "◈", "◉", "◇", "⚙" }
local Tabs, Pages = {}, {}
local CurrentTab = "COMBAT"

-- Header
local Header = New("Frame", Window, {
    Position = UDim2.fromOffset(186, 12),
    Size = UDim2.new(1, -200, 0, 54),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    ZIndex = 4,
})
Corner(Header, 9)
Stroke(Header, Theme.Border, 0.3)

local PageTitle = MakeText(Header, {
    Position = UDim2.fromOffset(15, 6),
    Size = UDim2.new(0.55, 0, 0, 23),
    Text = "COMBAT",
    Font = Enum.Font.GothamBlack,
    TextSize = 16,
})
local PageSubtitle = MakeText(Header, {
    Position = UDim2.fromOffset(16, 29),
    Size = UDim2.new(0.7, 0, 0, 15),
    Text = "TARGETING / INPUT / CONFIGURATION",
    Font = Enum.Font.Code,
    TextSize = 9,
    TextColor3 = Theme.Muted,
})
local StatusLabel = MakeText(Header, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -83, 0.5, 0),
    Size = UDim2.fromOffset(80, 20),
    Text = "●  READY",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = Theme.Green,
    TextXAlignment = Enum.TextXAlignment.Center,
})
local HideButton = MakeButton(Header, {
    Position = UDim2.new(1, -61, 0.5, -12),
    Size = UDim2.fromOffset(23, 24),
    Text = "—",
    TextSize = 16,
    TextColor3 = Theme.Soft,
    ZIndex = 8,
})
local CloseButton = MakeButton(Header, {
    Position = UDim2.new(1, -32, 0.5, -12),
    Size = UDim2.fromOffset(23, 24),
    Text = "×",
    TextSize = 19,
    TextColor3 = Theme.Soft,
    ZIndex = 8,
})

local Content = New("Frame", Window, {
    Position = UDim2.fromOffset(186, 77),
    Size = UDim2.new(1, -200, 1, -89),
    BackgroundTransparency = 1,
    ZIndex = 3,
})

local PageDescriptions = {
    COMBAT = "TARGETING / INPUT / CONFIGURATION",
    VISUALS = "PLAYER OVERLAY / SCREEN EFFECTS",
    WORLD = "ENVIRONMENT / MOVEMENT",
    SETTINGS = "CLIENT / INTERFACE / CONFIGURATION",
}

local function CreatePage(name)
    local root = New("Frame", Content, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    })
    local columns = {}

    for i = 1, 2 do
        local xScale = i == 1 and 0 or 0.515
        local scroll = New("ScrollingFrame", root, {
            Position = UDim2.new(xScale, 0, 0, 0),
            Size = UDim2.new(0.485, -5, 1, -2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
        })
        New("UIPadding", scroll, {
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 7),
        })
        local layout = New("UIListLayout", scroll, {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 18)
        end)
        table.insert(columns, scroll)
    end

    Pages[name] = { Root = root, Columns = columns }
end

for _, name in ipairs(TabNames) do
    CreatePage(name)
end

local function ShowTab(name)
    CurrentTab = name
    PageTitle.Text = name
    PageSubtitle.Text = PageDescriptions[name]

    for tabName, data in pairs(Tabs) do
        local selected = tabName == name
        data.Label.TextColor3 = selected and Theme.Text or Theme.Muted
        data.Icon.TextColor3 = selected and Theme.Accent or Theme.Muted
        Pages[tabName].Root.Visible = selected
    end

    local data = Tabs[name]
    if data then
        Tween(NavMarker, 0.25, {
            Position = UDim2.fromOffset(10, data.Y)
        }, Enum.EasingStyle.Quart)
    end
end

for index, name in ipairs(TabNames) do
    local y = 121 + (index - 1) * 47
    local nav = MakeButton(Sidebar, {
        Position = UDim2.fromOffset(10, y),
        Size = UDim2.new(1, -20, 0, 40),
        ZIndex = 5,
    })
    local icon = MakeText(nav, {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.fromOffset(23, 40),
        Text = TabIcons[index],
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextColor3 = Theme.Muted,
        ZIndex = 6,
    })
    local label = MakeText(nav, {
        Position = UDim2.fromOffset(43, 0),
        Size = UDim2.new(1, -50, 1, 0),
        Text = name,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextColor3 = Theme.Muted,
        ZIndex = 6,
    })
    Tabs[name] = { Button = nav, Icon = icon, Label = label, Y = y }
    nav.Activated:Connect(function() ShowTab(name) end)
    nav.MouseEnter:Connect(function()
        if CurrentTab ~= name then
            Tween(label, 0.12, { TextColor3 = Theme.Soft })
            Tween(icon, 0.12, { TextColor3 = Theme.Soft })
        end
    end)
    nav.MouseLeave:Connect(function()
        if CurrentTab ~= name then
            Tween(label, 0.12, { TextColor3 = Theme.Muted })
            Tween(icon, 0.12, { TextColor3 = Theme.Muted })
        end
    end)
end

--============================================================
-- CONTROL BUILDERS
--============================================================

local ToggleRefreshers = {}
local ThemeRefreshers = {}
local ActiveSlider = nil
local ListeningForKey = false
local MenuVisible = true
local MenuKeyButton

local function RegisterThemeRefresh(callback)
    table.insert(ThemeRefreshers, callback)
end

local function CreateCard(pageName, column, title, subtitle)
    local parent = Pages[pageName].Columns[column]
    local card = New("Frame", parent, {
        Size = UDim2.new(1, -7, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
    })
    Corner(card, 8)
    local cardStroke = Stroke(card, Theme.Border, 0.35)

    local header = New("Frame", card, {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
    })
    MakeText(header, {
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -24, 0, 18),
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
    })
    MakeText(header, {
        Position = UDim2.fromOffset(12, 25),
        Size = UDim2.new(1, -24, 0, 13),
        Text = subtitle or "CLIENT CONFIGURATION",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Muted,
    })
    New("Frame", header, {
        Position = UDim2.fromOffset(11, 45),
        Size = UDim2.new(1, -22, 0, 1),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = 0.3,
    })

    local body = New("Frame", card, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    })
    New("UIPadding", body, {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    })
    New("UIListLayout", body, {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    local cardData = { Body = body, Stroke = cardStroke }
    function cardData:AddRow(height)
        return New("Frame", body, {
            Size = UDim2.new(1, 0, 0, height),
            BackgroundTransparency = 1,
        })
    end
    return cardData
end

local function AddToggle(card, labelText, key, defaultValue)
    if Config[key] == nil then Config[key] = defaultValue == true end
    local row = card:AddRow(30)
    local label = MakeText(row, {
        Position = UDim2.fromOffset(2, 0),
        Size = UDim2.new(1, -65, 1, 0),
        Text = labelText,
        TextSize = 10,
        TextColor3 = Theme.Soft,
    })
    local switch = MakeButton(row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        Size = UDim2.fromOffset(40, 21),
        BackgroundColor3 = Theme.Panel2,
        Text = "",
        ZIndex = 7,
    })
    Corner(switch, 20)
    local switchStroke = Stroke(switch, Theme.Border, 0.1)
    local knob = New("Frame", switch, {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = Theme.Soft,
        BorderSizePixel = 0,
        ZIndex = 8,
    })
    Corner(knob, 20)

    local function refresh(animated)
        local enabled = Config[key] == true
        local position = UDim2.fromOffset(enabled and 22 or 3, 3)
        local bg = enabled and Theme.Accent or Theme.Panel2
        local knobColor = enabled and Theme.Text or Theme.Soft
        if animated then
            Tween(switch, 0.18, { BackgroundColor3 = bg })
            Tween(knob, 0.2, { Position = position, BackgroundColor3 = knobColor }, Enum.EasingStyle.Back)
        else
            switch.BackgroundColor3 = bg
            knob.Position = position
            knob.BackgroundColor3 = knobColor
        end
        switchStroke.Color = enabled and Theme.Accent or Theme.Border
        label.TextColor3 = enabled and Theme.Text or Theme.Soft
    end

    switch.Activated:Connect(function()
        Config[key] = not Config[key]
        refresh(true)
    end)
    table.insert(ToggleRefreshers, refresh)
    RegisterThemeRefresh(function() refresh(false) end)
    refresh(false)
end

local function AddSlider(card, labelText, key, minimum, maximum, defaultValue, step, onChanged)
    step = step or 1
    Config[key] = Config[key] or defaultValue
    local row = card:AddRow(49)
    MakeText(row, {
        Position = UDim2.fromOffset(2, 0),
        Size = UDim2.new(1, -65, 0, 17),
        Text = labelText,
        TextSize = 10,
        TextColor3 = Theme.Soft,
    })
    local valueLabel = MakeText(row, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -2, 0, 0),
        Size = UDim2.fromOffset(60, 17),
        Text = tostring(Config[key]),
        TextSize = 10,
        Font = Enum.Font.Code,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    local rail = New("Frame", row, {
        Position = UDim2.fromOffset(2, 32),
        Size = UDim2.new(1, -4, 0, 4),
        BackgroundColor3 = Theme.Panel2,
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    Corner(rail, 4)
    local fill = New("Frame", rail, {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 7,
    })
    Corner(fill, 4)
    local knob = New("Frame", rail, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        ZIndex = 8,
    })
    Corner(knob, 8)
    Stroke(knob, Theme.Accent, 0, 1)
    local hitbox = MakeButton(row, {
        Position = UDim2.fromOffset(0, 22),
        Size = UDim2.new(1, 0, 0, 18),
        ZIndex = 9,
    })

    local function refresh()
        local alpha = math.clamp((Config[key] - minimum) / (maximum - minimum), 0, 1)
        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        valueLabel.Text = step < 1 and string.format("%.2f", Config[key]) or tostring(Config[key])
    end

    local function setFromX(x)
        local width = math.max(rail.AbsoluteSize.X, 1)
        local alpha = math.clamp((x - rail.AbsolutePosition.X) / width, 0, 1)
        local raw = minimum + (maximum - minimum) * alpha
        local rounded = math.floor(raw / step + 0.5) * step
        Config[key] = math.clamp(rounded, minimum, maximum)
        refresh()
        if onChanged then pcall(onChanged, Config[key]) end
    end

    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            ActiveSlider = setFromX
            setFromX(input.Position.X)
        end
    end)
    RegisterThemeRefresh(function()
        fill.BackgroundColor3 = Theme.Accent
        refresh()
    end)
    refresh()
end

local function AddCycle(card, labelText, values, defaultValue, callback)
    local row = card:AddRow(31)
    MakeText(row, {
        Position = UDim2.fromOffset(2, 0),
        Size = UDim2.new(0.48, 0, 1, 0),
        Text = labelText,
        TextSize = 10,
        TextColor3 = Theme.Soft,
    })
    local index = 1
    for i, value in ipairs(values) do
        if value == defaultValue then index = i break end
    end
    local button = MakeButton(row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        Size = UDim2.fromOffset(112, 24),
        BackgroundColor3 = Theme.Panel2,
        Text = "",
        ZIndex = 7,
    })
    Corner(button, 5)
    Stroke(button, Theme.Border, 0.15)
    local valueLabel = MakeText(button, {
        Size = UDim2.fromScale(1, 1),
        Text = tostring(values[index]),
        TextSize = 9,
        Font = Enum.Font.Code,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 8,
    })
    button.Activated:Connect(function()
        index = index % #values + 1
        valueLabel.Text = tostring(values[index])
        if callback then callback(values[index], index) end
    end)
    RegisterThemeRefresh(function() valueLabel.TextColor3 = Theme.Accent end)
end

local function AddAction(card, labelText, buttonText, callback, danger)
    local row = card:AddRow(34)
    MakeText(row, {
        Position = UDim2.fromOffset(2, 0),
        Size = UDim2.new(1, -88, 1, 0),
        Text = labelText,
        TextSize = 10,
        TextColor3 = Theme.Soft,
    })
    local button = MakeButton(row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        Size = UDim2.fromOffset(78, 25),
        BackgroundColor3 = Theme.Panel2,
        Text = buttonText,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        TextColor3 = danger and Theme.Red or Theme.Accent,
        ZIndex = 7,
    })
    Corner(button, 5)
    Stroke(button, danger and Theme.Red or Theme.Accent, 0.4)
    button.MouseEnter:Connect(function()
        Tween(button, 0.12, { BackgroundColor3 = Theme.Hover })
    end)
    button.MouseLeave:Connect(function()
        Tween(button, 0.12, { BackgroundColor3 = Theme.Panel2 })
    end)
    button.Activated:Connect(callback)
    RegisterThemeRefresh(function()
        button.TextColor3 = danger and Theme.Red or Theme.Accent
    end)
    return button
end

--============================================================
-- BUILD COMBAT PAGE
--============================================================

local combatA = CreateCard("COMBAT", 1, "AIM ASSIST", "TARGET ACQUISITION")
AddToggle(combatA, "Enable aim assist", "AimAssist", false)
AddToggle(combatA, "Sticky target", "StickyTarget", true)
AddToggle(combatA, "Team check", "TeamCheck", true)
AddToggle(combatA, "Visible check", "VisibleCheck", true)
AddToggle(combatA, "Include NPCs", "TargetNPCs", true)
AddSlider(combatA, "Aim FOV", "AimFOV", 25, 400, 130)
AddSlider(combatA, "Smoothness", "AimSmoothness", 1, 30, 8)
AddCycle(combatA, "Aim part", { "Head", "HumanoidRootPart", "UpperTorso" }, "Head", function(value)
    Config.AimPart = value
end)
AddCycle(combatA, "Aim key", { "RMB", "LEFT ALT", "Q" }, "RMB", function(value)
    if value == "RMB" then
        Config.AimKey = Enum.UserInputType.MouseButton2
    elseif value == "LEFT ALT" then
        Config.AimKey = Enum.KeyCode.LeftAlt
    else
        Config.AimKey = Enum.KeyCode.Q
    end
    Notify("Aim key: " .. value, Theme.Accent)
end)

local combatB = CreateCard("COMBAT", 2, "TRIGGERBOT", "TOOL ACTIVATION")
AddToggle(combatB, "Enable triggerbot", "TriggerBot", false)
AddSlider(combatB, "Reaction delay (ms)", "TriggerDelay", 0, 500, 60)
AddSlider(combatB, "Fire interval (ms)", "TriggerInterval", 50, 1000, 120)

local combatC = CreateCard("COMBAT", 2, "TARGET FILTER", "TARGET ELIGIBILITY")
AddAction(combatC, "Reset aim settings", "RESET", function()
    Config.AimFOV = 130
    Config.AimSmoothness = 8
    Config.AimPart = "Head"
    Config.TeamCheck = true
    Config.VisibleCheck = true
    Notify("Aim defaults restored", Theme.Accent)
end)

--============================================================
-- BUILD VISUALS PAGE
--============================================================

local visualA = CreateCard("VISUALS", 1, "PLAYER ESP", "PLAYER INFORMATION")
AddToggle(visualA, "Enable ESP", "ESP", false)
AddToggle(visualA, "Bounding boxes", "Boxes", true)
AddCycle(visualA, "Box style", { "FULL", "CORNER" }, "FULL", function(value)
    Config.BoxStyle = value
end)
AddToggle(visualA, "Player names", "Names", true)
AddToggle(visualA, "Health bar", "HealthBar", true)
AddToggle(visualA, "Distance", "Distance", true)
AddToggle(visualA, "Chams / highlight", "Chams", false)
AddToggle(visualA, "Skeleton", "Skeleton", false)
AddToggle(visualA, "Snaplines", "Snaplines", false)
AddToggle(visualA, "Offscreen arrows", "OffscreenArrows", false)
AddSlider(visualA, "Max distance", "MaxDistance", 100, 5000, 1500)

local visualB = CreateCard("VISUALS", 2, "SCREEN HUD", "CROSSHAIR / RADAR / FEEDBACK")
AddToggle(visualB, "FOV circle", "FOVCircle", true)
AddToggle(visualB, "Target tracer", "Tracers", true)
AddToggle(visualB, "Custom crosshair", "Crosshair", true)
AddToggle(visualB, "Rotate crosshair", "CrosshairSpin", false)
AddSlider(visualB, "Crosshair length", "CrosshairSize", 2, 25, 7)
AddSlider(visualB, "Crosshair gap", "CrosshairGap", 0, 25, 5)
AddToggle(visualB, "Hitmarker", "Hitmarker", true)
AddToggle(visualB, "Target panel", "TargetPanel", true)
AddToggle(visualB, "Radar", "Radar", false)
AddSlider(visualB, "Radar range", "RadarRange", 50, 1000, 250)
AddToggle(visualB, "Watermark", "Watermark", true)
AddToggle(visualB, "Module list", "ModuleList", true)

--============================================================
-- BUILD WORLD PAGE
--============================================================

local worldA = CreateCard("WORLD", 1, "ENVIRONMENT", "LOCAL CLIENT VISUALS")
AddToggle(worldA, "Fullbright", "Fullbright", false)
AddToggle(worldA, "Remove fog", "NoFog", false)
AddToggle(worldA, "Custom camera FOV", "CustomFOV", false)
AddSlider(worldA, "Camera FOV", "CameraFOV", 40, 120, 90)

local worldB = CreateCard("WORLD", 2, "MOVEMENT", "LOCAL CHARACTER SETTINGS")
AddToggle(worldB, "Custom walk speed", "Speed", false)
AddSlider(worldB, "Walk speed", "WalkSpeed", 16, 150, 32)
AddToggle(worldB, "Custom jump", "Jump", false)
AddSlider(worldB, "Jump power", "JumpPower", 50, 250, 80)
AddToggle(worldB, "Bunny hop", "Bhop", false)
AddToggle(worldB, "Infinite jump", "InfiniteJump", false)
AddToggle(worldB, "Fly", "Fly", false)
AddSlider(worldB, "Fly speed", "FlySpeed", 10, 250, 60)
AddToggle(worldB, "No clip", "NoClip", false)

--============================================================
-- BUILD SETTINGS PAGE
--============================================================

local settingsA = CreateCard("SETTINGS", 1, "INTERFACE", "LOOK AND FEEL")
AddCycle(settingsA, "Accent color", { "PURPLE", "PINK", "CYAN", "RED", "LIME" }, "PURPLE", function(value)
    Config.AccentName = value
    ApplyTheme()
    Notify("Accent changed to " .. value, Theme.Accent)
end)
AddSlider(settingsA, "UI scale", "UIScale", 0.75, 1.15, 1, 0.05, function(value)
    Tween(WindowScale, 0.15, { Scale = value })
    Tween(ShadowScale, 0.15, { Scale = value })
end)
AddToggle(settingsA, "Notifications", "Notifications", true)
MenuKeyButton = AddAction(settingsA, "Menu hotkey", "INSERT", function()
    Notify("Press a key to set menu hotkey", Theme.Accent)
    ListeningForKey = true
    MenuKeyButton.Text = "PRESS KEY"
end)

local settingsB = CreateCard("SETTINGS", 2, "CLIENT CONTROL", "SESSION MANAGEMENT")
AddAction(settingsB, "Disable active features", "PANIC", function()
    local keys = {
        "AimAssist", "TriggerBot", "ESP", "Chams", "Skeleton", "Snaplines",
        "OffscreenArrows", "FOVCircle", "Tracers", "Crosshair", "Hitmarker",
        "TargetPanel", "Radar", "Fullbright", "NoFog", "CustomFOV", "Speed",
        "Jump", "Bhop", "InfiniteJump", "Fly", "NoClip",
    }
    for _, key in ipairs(keys) do Config[key] = false end
    for _, refresh in ipairs(ToggleRefreshers) do pcall(refresh, true) end
    Notify("Panic: features disabled", Theme.Red)
end, true)
AddAction(settingsB, "Unload client and restore changes", "UNLOAD", function()
    if Unload then Unload() end
end, true)
AddAction(settingsB, "Reset accent", "DEFAULT", function()
    Config.AccentName = "PURPLE"
    ApplyTheme()
    Notify("Default theme restored", Theme.Accent)
end)

--============================================================
-- THEME CALLBACKS
--============================================================

OnTheme(function()
    WindowStroke.Color = Theme.Accent
    topGlow.BackgroundColor3 = Theme.Accent
    BrandSub.TextColor3 = Theme.Accent
    NavMarkerLine.BackgroundColor3 = Theme.Accent
    for tabName, data in pairs(Tabs) do
        local selected = tabName == CurrentTab
        data.Label.TextColor3 = selected and Theme.Text or Theme.Muted
        data.Icon.TextColor3 = selected and Theme.Accent or Theme.Muted
    end
    for _, page in pairs(Pages) do
        for _, scroll in ipairs(page.Columns) do
            scroll.ScrollBarImageColor3 = Theme.Accent
        end
    end
end)

for _, callback in ipairs(ThemeRefreshers) do
    -- callbacks are also run by ApplyTheme below via the table copy
end
for _, callback in ipairs(ThemeRefreshers) do
    OnTheme(callback)
end

--============================================================
-- MENU DRAG / VISIBILITY / INPUT
--============================================================

local DragArea = New("Frame", Header, {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(0, 340, 1, 0),
    BackgroundTransparency = 1,
    ZIndex = 5,
})
local Dragging, DragStart, StartPosition = false, nil, nil

DragArea.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = input.Position
        StartPosition = Window.Position
    end
end)

local function SetMenuVisible(visible)
    MenuVisible = visible
    if visible then
        Window.Visible = true
        Shadow.Visible = true
        WindowScale.Scale = math.max(0.7, Config.UIScale * 0.92)
        ShadowScale.Scale = math.max(0.7, Config.UIScale * 0.92)
        Tween(WindowScale, 0.24, { Scale = Config.UIScale }, Enum.EasingStyle.Back)
        Tween(ShadowScale, 0.24, { Scale = Config.UIScale }, Enum.EasingStyle.Back)
    else
        Tween(WindowScale, 0.14, { Scale = math.max(0.7, Config.UIScale * 0.92) })
        Tween(ShadowScale, 0.14, { Scale = math.max(0.7, Config.UIScale * 0.92) })
        task.delay(0.15, function()
            if not MenuVisible and not Unloaded then
                Window.Visible = false
                Shadow.Visible = false
            end
        end)
    end
end

HideButton.Activated:Connect(function() SetMenuVisible(false) end)
CloseButton.Activated:Connect(function() if Unload then Unload() end end)

Connect(UserInputService.InputChanged, function(input)
    if ActiveSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        ActiveSlider(input.Position.X)
    end
    if Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - DragStart
        local position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + delta.Y
        )
        Window.Position = position
        Shadow.Position = position
    end
end)

Connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ActiveSlider = nil
        Dragging = false
    end
end)

--============================================================
-- VISUAL OVERLAY OBJECTS
--============================================================

local Overlay = New("Folder", Gui, { Name = "Overlay" })
local EspObjects = {}
local Humanoids = {}

local function MakeLine(parent, zIndex)
    local line = New("Frame", parent, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = zIndex or 20,
    })
    return line
end

local function SetLine(line, pointA, pointB, thickness, color)
    local delta = pointB - pointA
    local midpoint = pointA + delta / 2
    line.Position = UDim2.fromOffset(midpoint.X, midpoint.Y)
    line.Size = UDim2.fromOffset(delta.Magnitude, thickness or 1)
    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
    line.BackgroundColor3 = color or Theme.Accent
    line.Visible = true
end

local CrosshairLines = {}
for i = 1, 4 do CrosshairLines[i] = MakeLine(Overlay, 30) end

local FOVCircle = New("Frame", Overlay, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(Config.AimFOV * 2, Config.AimFOV * 2),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 15,
})
Corner(FOVCircle, 1000)
local FOVStroke = Stroke(FOVCircle, Theme.Accent, 0.12, 1.5)

local TracerLine = MakeLine(Overlay, 25)
local TargetDot = New("Frame", Overlay, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Theme.Accent,
    Visible = false,
    ZIndex = 26,
})
Corner(TargetDot, 10)
Stroke(TargetDot, Color3.new(0, 0, 0), 0.2, 1)

local HitmarkerLines = {}
for i = 1, 4 do HitmarkerLines[i] = MakeLine(Overlay, 32) end
local DamageLabel = MakeText(Overlay, {
    Size = UDim2.fromOffset(90, 18),
    Text = "",
    Font = Enum.Font.Code,
    TextSize = 14,
    TextStrokeTransparency = 0.35,
    Visible = false,
    ZIndex = 33,
})

local LockLabel = MakeText(Overlay, {
    AnchorPoint = Vector2.new(0.5, 0),
    Size = UDim2.fromOffset(240, 18),
    Text = "",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = Theme.Accent,
    TextXAlignment = Enum.TextXAlignment.Center,
    Visible = false,
    ZIndex = 30,
})

local TargetPanel = New("Frame", Overlay, {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.74, 0),
    Size = UDim2.fromOffset(235, 54),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.08,
    Visible = false,
    ZIndex = 35,
})
Corner(TargetPanel, 7)
Stroke(TargetPanel, Theme.Border, 0.1)
local TargetName = MakeText(TargetPanel, {
    Position = UDim2.fromOffset(11, 6),
    Size = UDim2.new(0.6, 0, 0, 17),
    Text = "target",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
})
local TargetStats = MakeText(TargetPanel, {
    Position = UDim2.new(0.5, 0, 0, 6),
    Size = UDim2.new(0.45, -10, 0, 17),
    Text = "100 HP",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = Theme.Soft,
    TextXAlignment = Enum.TextXAlignment.Right,
})
local TargetRail = New("Frame", TargetPanel, {
    Position = UDim2.fromOffset(11, 34),
    Size = UDim2.new(1, -22, 0, 7),
    BackgroundColor3 = Theme.Panel2,
    BorderSizePixel = 0,
    ZIndex = 36,
})
Corner(TargetRail, 4)
local TargetFill = New("Frame", TargetRail, {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    ZIndex = 37,
})
Corner(TargetFill, 4)

local Watermark = New("Frame", Overlay, {
    Position = UDim2.new(0, 14, 1, -42),
    Size = UDim2.fromOffset(250, 27),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.1,
    ZIndex = 40,
})
Corner(Watermark, 6)
Stroke(Watermark, Theme.Border, 0.2)
local WatermarkEdge = New("Frame", Watermark, {
    Position = UDim2.fromOffset(0, 6),
    Size = UDim2.fromOffset(3, 15),
    BackgroundColor3 = Theme.Accent,
    ZIndex = 41,
})
Corner(WatermarkEdge, 2)
local WatermarkText = MakeText(Watermark, {
    Position = UDim2.fromOffset(11, 0),
    Size = UDim2.new(1, -17, 1, 0),
    Text = "FAST ROB  |  HVH CLIENT",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = Theme.Soft,
    ZIndex = 41,
})

local ModuleList = New("Frame", Overlay, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 110),
    Size = UDim2.fromOffset(165, 250),
    BackgroundTransparency = 1,
    ZIndex = 40,
})
New("UIListLayout", ModuleList, {
    Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
})
local ModuleLabels = {}
local ModuleNames = {
    { "AimAssist", "aim assist" }, { "TriggerBot", "triggerbot" },
    { "ESP", "player esp" }, { "Chams", "chams" }, { "Radar", "radar" },
    { "Fullbright", "fullbright" }, { "Speed", "speed" }, { "Jump", "jump" },
    { "Fly", "fly" }, { "NoClip", "noclip" },
}
for index, module in ipairs(ModuleNames) do
    local label = MakeText(ModuleList, {
        LayoutOrder = index,
        Size = UDim2.fromOffset(145, 20),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.18,
        Text = module[2] .. "   ",
        Font = Enum.Font.Code,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        Visible = false,
        ZIndex = 41,
    })
    Corner(label, 4)
    local edge = New("Frame", label, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -3, 0.5, 0),
        Size = UDim2.fromOffset(2, 12),
        BackgroundColor3 = Theme.Accent,
        ZIndex = 42,
    })
    Corner(edge, 2)
    ModuleLabels[module[1]] = { Label = label, Edge = edge }
end

-- Radar
local Radar = New("Frame", Overlay, {
    Position = UDim2.fromOffset(16, 90),
    Size = UDim2.fromOffset(150, 150),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.15,
    Visible = false,
    ZIndex = 20,
})
Corner(Radar, 1000)
local RadarStroke = Stroke(Radar, Theme.Accent, 0.15, 1.2)
New("Frame", Radar, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0, 1, 1, -18),
    BackgroundColor3 = Theme.Border,
    ZIndex = 21,
})
New("Frame", Radar, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, -18, 0, 1),
    BackgroundColor3 = Theme.Border,
    ZIndex = 21,
})
local RadarSelf = New("Frame", Radar, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(6, 6),
    BackgroundColor3 = Theme.Text,
    ZIndex = 23,
})
Corner(RadarSelf, 6)

--============================================================
-- PLAYER TRACKING / ESP
--============================================================

local function CreateEspObject()
    local root = New("Folder", Overlay, {})
    local box = New("Frame", root, {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 10,
    })
    local boxStroke = Stroke(box, Theme.Accent, 0, 1)
    local corners = {}
    local cornerSpecs = {
        { Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.new(0.28, 0, 0, 1) },
        { Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.new(0, 1, 0.22, 0) },
        { Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.new(0.28, 0, 0, 1) },
        { Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.new(0, 1, 0.22, 0) },
        { Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(0.28, 0, 0, 1) },
        { Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(0, 1, 0.22, 0) },
        { Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.new(0.28, 0, 0, 1) },
        { Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.new(0, 1, 0.22, 0) },
    }
    for _, spec in ipairs(cornerSpecs) do
        local segment = New("Frame", box, {
            AnchorPoint = spec[1],
            Position = spec[2],
            Size = spec[3],
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 11,
        })
        table.insert(corners, segment)
    end

    local name = MakeText(root, {
        AnchorPoint = Vector2.new(0.5, 1),
        Size = UDim2.fromOffset(190, 16),
        Text = "player",
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeTransparency = 0.35,
        Visible = false,
        ZIndex = 12,
    })
    local distance = MakeText(root, {
        AnchorPoint = Vector2.new(0.5, 0),
        Size = UDim2.fromOffset(190, 15),
        Text = "0 studs",
        Font = Enum.Font.Code,
        TextSize = 10,
        TextColor3 = Theme.Soft,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeTransparency = 0.4,
        Visible = false,
        ZIndex = 12,
    })
    local healthBack = New("Frame", root, {
        BackgroundColor3 = Color3.fromRGB(12, 12, 15),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 11,
    })
    local healthFill = New("Frame", healthBack, {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        ZIndex = 12,
    })
    local arrow = MakeText(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(24, 24),
        Text = "▲",
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Center,
        Visible = false,
        ZIndex = 14,
    })

    local highlight = New("Highlight", Workspace, {
        Enabled = false,
        FillTransparency = 0.72,
        OutlineTransparency = 0.12,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
    })

    local snap = MakeLine(root, 13)
    local bones = {}
    local blip = New("Frame", Radar, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = Theme.Accent,
        Visible = false,
        ZIndex = 24,
    })
    Corner(blip, 5)

    return {
        Root = root, Box = box, BoxStroke = boxStroke, Corners = corners,
        Name = name, Distance = distance,
        HealthBack = healthBack, HealthFill = healthFill,
        Arrow = arrow, Highlight = highlight, Snap = snap,
        Bones = bones, Blip = blip,
    }
end

local function TrackHumanoid(instance)
    if not instance or not instance:IsA("Humanoid") then return end
    if Humanoids[instance] then return end
    Humanoids[instance] = CreateEspObject()
end

local function UntrackHumanoid(instance)
    local data = Humanoids[instance]
    if data then
        if data.Root then data.Root:Destroy() end
        if data.Highlight then data.Highlight:Destroy() end
        if data.Blip then data.Blip:Destroy() end
        Humanoids[instance] = nil
    end
end

Connect(Workspace.DescendantAdded, TrackHumanoid)
Connect(Workspace.DescendantRemoving, UntrackHumanoid)
for _, instance in ipairs(Workspace:GetDescendants()) do
    TrackHumanoid(instance)
end

local function GetValidModel(humanoid)
    if not humanoid or humanoid.Health <= 0 then return nil end
    local model = humanoid.Parent
    if not model or not model:IsA("Model") or model == LocalPlayer.Character then return nil end
    local otherPlayer = Players:GetPlayerFromCharacter(model)
    if not otherPlayer and not Config.TargetNPCs then return nil end
    if otherPlayer and Config.TeamCheck and LocalPlayer.Team and otherPlayer.Team == LocalPlayer.Team then
        return nil
    end
    return model, otherPlayer
end

local BonePairs = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

local function ProjectBounds(model, camera)
    local ok, cf, size = pcall(function()
        local boxCF, boxSize = model:GetBoundingBox()
        return boxCF, boxSize
    end)
    if not ok or not cf or not size then return nil end

    local half = size / 2
    local min = Vector2.new(math.huge, math.huge)
    local max = Vector2.new(-math.huge, -math.huge)
    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local worldPoint = cf:PointToWorldSpace(Vector3.new(half.X * x, half.Y * y, half.Z * z))
                local screenPoint = camera:WorldToViewportPoint(worldPoint)
                if screenPoint.Z <= 0 then return nil end
                local point = Vector2.new(screenPoint.X, screenPoint.Y)
                min = Vector2.new(math.min(min.X, point.X), math.min(min.Y, point.Y))
                max = Vector2.new(math.max(max.X, point.X), math.max(max.Y, point.Y))
            end
        end
    end

    local viewport = camera.ViewportSize
    if max.X < 0 or max.Y < 0 or min.X > viewport.X or min.Y > viewport.Y then return nil end
    return min, max - min
end

local RayParams = RaycastParams.new()
RayParams.FilterType = Enum.RaycastFilterType.Exclude

local function RaycastFrom(origin, direction)
    local ignore = { Overlay, Gui }
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    RayParams.FilterDescendantsInstances = ignore
    return Workspace:Raycast(origin, direction, RayParams)
end

local function IsVisible(model, part)
    local camera = Workspace.CurrentCamera
    if not camera or not part then return false end
    local origin = camera.CFrame.Position
    local direction = part.Position - origin
    local result = RaycastFrom(origin, direction)
    return not result or result.Instance:IsDescendantOf(model)
end

local function HideEsp(data)
    data.Box.Visible = false
    for _, segment in ipairs(data.Corners) do segment.Visible = false end
    data.Name.Visible = false
    data.Distance.Visible = false
    data.HealthBack.Visible = false
    data.Arrow.Visible = false
    data.Highlight.Enabled = false
    data.Snap.Visible = false
    for _, line in pairs(data.Bones) do line.Visible = false end
end

local function UpdateEsp(humanoid, data, camera)
    local model, otherPlayer = GetValidModel(humanoid)
    local rootPart = model and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso"))
    if not rootPart or not rootPart:IsA("BasePart") then
        HideEsp(data)
        data.Blip.Visible = false
        return
    end

    local distance = (rootPart.Position - camera.CFrame.Position).Magnitude
    local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if localRoot then
        local relative = rootPart.Position - localRoot.Position
        local flatLook = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
        local flatRight = Vector3.new(camera.CFrame.RightVector.X, 0, camera.CFrame.RightVector.Z)
        if Config.Radar and flatLook.Magnitude > 0.001 then
            flatLook = flatLook.Unit
            flatRight = flatRight.Magnitude > 0.001 and flatRight.Unit or Vector3.xAxis
            local x = relative:Dot(flatRight) / Config.RadarRange
            local y = relative:Dot(flatLook) / Config.RadarRange
            if x * x + y * y <= 1 then
                data.Blip.Position = UDim2.fromScale(0.5 + x * 0.44, 0.5 - y * 0.44)
                data.Blip.BackgroundColor3 = Theme.Accent
                data.Blip.Visible = true
            else
                data.Blip.Visible = false
            end
        else
            data.Blip.Visible = false
        end
    else
        data.Blip.Visible = false
    end

    if not Config.ESP or distance > Config.MaxDistance then
        HideEsp(data)
        return
    end

    local visible = IsVisible(model, rootPart)
    local color = visible and Theme.Accent or Theme.Red
    data.Highlight.Adornee = model
    data.Highlight.FillColor = color
    data.Highlight.OutlineColor = color
    data.Highlight.Enabled = Config.Chams

    local screenPos, onScreen = camera:WorldToViewportPoint(rootPart.Position)
    data.Arrow.Visible = Config.OffscreenArrows and not onScreen
    if data.Arrow.Visible then
        local objectSpace = camera.CFrame:PointToObjectSpace(rootPart.Position)
        local direction = Vector2.new(objectSpace.X, -objectSpace.Y)
        if direction.Magnitude < 0.001 then direction = Vector2.new(0, 1) end
        direction = direction.Unit
        local viewport = camera.ViewportSize
        local position = viewport / 2 + direction * math.min(viewport.X, viewport.Y) * 0.38
        data.Arrow.Position = UDim2.fromOffset(position.X, position.Y)
        data.Arrow.Rotation = math.deg(math.atan2(direction.Y, direction.X)) + 90
        data.Arrow.TextColor3 = color
    end

    local topLeft, boxSize = ProjectBounds(model, camera)
    data.Box.Visible = Config.Boxes and topLeft ~= nil
    if topLeft and boxSize then
        data.Box.Position = UDim2.fromOffset(topLeft.X, topLeft.Y)
        data.Box.Size = UDim2.fromOffset(boxSize.X, boxSize.Y)
        data.BoxStroke.Color = color
        data.BoxStroke.Enabled = Config.BoxStyle == "FULL"
        for _, segment in ipairs(data.Corners) do
            segment.BackgroundColor3 = color
            segment.Visible = Config.Boxes and Config.BoxStyle == "CORNER"
        end

        data.Name.Visible = Config.Names
        data.Name.Position = UDim2.fromOffset(topLeft.X + boxSize.X / 2, topLeft.Y - 2)
        data.Name.Text = otherPlayer and otherPlayer.DisplayName or model.Name
        data.Name.TextColor3 = color

        data.Distance.Visible = Config.Distance
        data.Distance.Position = UDim2.fromOffset(topLeft.X + boxSize.X / 2, topLeft.Y + boxSize.Y + 1)
        data.Distance.Text = string.format("%d studs", math.floor(distance))

        local hp = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        data.HealthBack.Visible = Config.HealthBar
        data.HealthBack.Position = UDim2.fromOffset(topLeft.X - 6, topLeft.Y)
        data.HealthBack.Size = UDim2.fromOffset(3, boxSize.Y)
        data.HealthFill.Size = UDim2.fromScale(1, hp)
        data.HealthFill.BackgroundColor3 = Theme.Red:Lerp(Theme.Green, hp)

        if Config.Snaplines then
            local viewport = camera.ViewportSize
            SetLine(data.Snap, Vector2.new(viewport.X / 2, viewport.Y), topLeft + Vector2.new(boxSize.X / 2, boxSize.Y), 1, color)
        else
            data.Snap.Visible = false
        end
    else
        data.Box.Visible = false
        data.Name.Visible = false
        data.Distance.Visible = false
        data.HealthBack.Visible = false
        data.Snap.Visible = false
    end

    for index, pair in ipairs(BonePairs) do
        local line = data.Bones[index]
        if Config.Skeleton then
            local first = model:FindFirstChild(pair[1])
            local second = model:FindFirstChild(pair[2])
            if first and second and first:IsA("BasePart") and second:IsA("BasePart") then
                if not line then
                    line = MakeLine(data.Root, 12)
                    data.Bones[index] = line
                end
                local a = camera:WorldToViewportPoint(first.Position)
                local b = camera:WorldToViewportPoint(second.Position)
                if a.Z > 0 and b.Z > 0 then
                    SetLine(line, Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y), 1, color)
                else
                    line.Visible = false
                end
            elseif line then
                line.Visible = false
            end
        elseif line then
            line.Visible = false
        end
    end
end

--============================================================
-- AIM / TRIGGER TARGETING
--============================================================

local function GetAimPart(model)
    local preferred = model:FindFirstChild(Config.AimPart)
    if preferred and preferred:IsA("BasePart") then return preferred end
    local fallback = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
    if fallback and fallback:IsA("BasePart") then return fallback end
    return nil
end

local function IsAimKeyHeld()
    local bind = Config.AimKey
    if not bind or UserInputService:GetFocusedTextBox() then return false end
    if typeof(bind) == "EnumItem" and bind.EnumType == Enum.UserInputType then
        return UserInputService:IsMouseButtonPressed(bind)
    elseif typeof(bind) == "EnumItem" and bind.EnumType == Enum.KeyCode then
        return UserInputService:IsKeyDown(bind)
    end
    return false
end

local function GetAimInfo(humanoid, mousePosition, camera)
    local model = GetValidModel(humanoid)
    if not model then return nil end
    local part = GetAimPart(model)
    if not part then return nil end
    local screen, onScreen = camera:WorldToViewportPoint(part.Position)
    if not onScreen then return nil end
    local screenDistance = (Vector2.new(screen.X, screen.Y) - mousePosition).Magnitude
    if screenDistance > Config.AimFOV then return nil end
    if Config.VisibleCheck and not IsVisible(model, part) then return nil end
    return {
        Humanoid = humanoid,
        Model = model,
        Part = part,
        Position = part.Position,
        ScreenDistance = screenDistance,
    }
end

local function GetClosestTarget(mousePosition, camera)
    local best, bestDistance = nil, math.huge
    for humanoid in pairs(Humanoids) do
        local target = GetAimInfo(humanoid, mousePosition, camera)
        if target and target.ScreenDistance < bestDistance then
            best = target
            bestDistance = target.ScreenDistance
        end
    end
    return best
end

local function GetHumanoidUnderCursor()
    local camera = Workspace.CurrentCamera
    if not camera then return nil end
    local mouse = UserInputService:GetMouseLocation()
    local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
    local result = RaycastFrom(ray.Origin, ray.Direction * 5000)
    local node = result and result.Instance
    while node and node ~= Workspace do
        local humanoid = node:FindFirstChildOfClass("Humanoid")
        if humanoid and GetValidModel(humanoid) then return humanoid end
        node = node.Parent
    end
    return nil
end

local LockedTarget = nil
local function UpdateAim(mousePosition, dt, camera)
    if not Config.AimAssist or MenuVisible or not IsAimKeyHeld() then
        LockedTarget = nil
        return nil, false
    end

    local target
    if Config.StickyTarget and LockedTarget and Humanoids[LockedTarget] then
        target = GetAimInfo(LockedTarget, mousePosition, camera)
    end
    if not target then target = GetClosestTarget(mousePosition, camera) end

    if target then
        LockedTarget = target.Humanoid
        local origin = camera.CFrame.Position
        local goal = CFrame.lookAt(origin, target.Position)
        local smooth = math.max(Config.AimSmoothness, 1)
        local alpha = 1 - math.exp(-smooth * dt)
        camera.CFrame = camera.CFrame:Lerp(goal, alpha)
        return target, true
    end

    LockedTarget = nil
    return nil, false
end

local triggerStarted = nil
local lastFire = 0
local function UpdateTriggerBot()
    if not Config.TriggerBot or MenuVisible then
        triggerStarted = nil
        return
    end
    local humanoid = GetHumanoidUnderCursor()
    if not humanoid then
        triggerStarted = nil
        return
    end
    local now = os.clock()
    triggerStarted = triggerStarted or now
    if now - triggerStarted < Config.TriggerDelay / 1000 then return end
    if now - lastFire < Config.TriggerInterval / 1000 then return end

    local character = LocalPlayer.Character
    local tool = character and character:FindFirstChildOfClass("Tool")
    if tool then
        lastFire = now
        pcall(function()
            tool:Activate()
            task.defer(function()
                pcall(function() tool:Deactivate() end)
            end)
        end)
        triggerStarted = now
    end
end

--============================================================
-- SHOT / HITMARKER
--============================================================

local ShotRecord = nil
local HitUntil = 0
local HitDamage = 0

local function RecordShot()
    local humanoid = GetHumanoidUnderCursor()
    if humanoid then
        ShotRecord = {
            Humanoid = humanoid,
            Health = humanoid.Health,
            Time = os.clock(),
        }
    end
end

--============================================================
-- MOVEMENT / ENVIRONMENT OVERRIDES
--============================================================

local Overrides = {}
local function SetOverride(key, instance, properties, enabled)
    local entry = Overrides[key]
    if enabled and instance then
        if not entry or entry.Instance ~= instance then
            if entry and entry.Instance then
                for property, oldValue in pairs(entry.Values) do
                    pcall(function() entry.Instance[property] = oldValue end)
                end
            end
            local values = {}
            for property in pairs(properties) do
                local ok, value = pcall(function() return instance[property] end)
                if ok then values[property] = value end
            end
            entry = { Instance = instance, Values = values }
            Overrides[key] = entry
        end
        for property, value in pairs(properties) do
            pcall(function() instance[property] = value end)
        end
    elseif entry then
        for property, value in pairs(entry.Values) do
            pcall(function() entry.Instance[property] = value end)
        end
        Overrides[key] = nil
    end
end

local NoClipOriginal = {}
local FlyBodyVelocity, FlyBodyGyro, FlyHumanoid, FlyRoot
local LastAirJump = 0

local function RestoreNoClip()
    for part, original in pairs(NoClipOriginal) do
        if part and part.Parent then
            pcall(function() part.CanCollide = original end)
        end
    end
    table.clear(NoClipOriginal)
end

local function StopFly()
    if FlyBodyVelocity then pcall(function() FlyBodyVelocity:Destroy() end) end
    if FlyBodyGyro then pcall(function() FlyBodyGyro:Destroy() end) end
    if FlyHumanoid and FlyHumanoid.Parent then
        pcall(function() FlyHumanoid.PlatformStand = false end)
    end
    FlyBodyVelocity, FlyBodyGyro, FlyHumanoid, FlyRoot = nil, nil, nil, nil
end

local function UpdateFly(character, humanoid, root)
    if not Config.Fly or not character or not humanoid or not root then
        if FlyBodyVelocity or FlyBodyGyro then StopFly() end
        return
    end

    if FlyRoot ~= root then
        StopFly()
        FlyRoot = root
        FlyHumanoid = humanoid
        pcall(function() humanoid.PlatformStand = true end)
        FlyBodyVelocity = New("BodyVelocity", root, {
            MaxForce = Vector3.new(1000000, 1000000, 1000000),
            P = 25000,
            Velocity = Vector3.zero,
        })
        FlyBodyGyro = New("BodyGyro", root, {
            MaxTorque = Vector3.new(1000000, 1000000, 1000000),
            P = 25000,
            CFrame = root.CFrame,
        })
    end

    local camera = Workspace.CurrentCamera
    if not camera or not FlyBodyVelocity or not FlyBodyGyro then return end
    local move = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camera.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camera.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camera.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camera.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
    if move.Magnitude > 0 then move = move.Unit * Config.FlySpeed end
    FlyBodyVelocity.Velocity = move
    local look = camera.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    if flatLook.Magnitude > 0.001 then
        FlyBodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
    end
end

local function ApplyWorldSettings(dt)
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    SetOverride("walkSpeed", humanoid, { WalkSpeed = Config.WalkSpeed }, Config.Speed)
    SetOverride("jumpPower", humanoid, {
        UseJumpPower = true,
        JumpPower = Config.JumpPower,
    }, Config.Jump)

    local camera = Workspace.CurrentCamera
    SetOverride("cameraFov", camera, { FieldOfView = Config.CameraFOV }, Config.CustomFOV)
    SetOverride("fullbright", Lighting, {
        Brightness = 2,
        ClockTime = 14,
        GlobalShadows = false,
        Ambient = Color3.fromRGB(180, 180, 180),
        OutdoorAmbient = Color3.fromRGB(180, 180, 180),
    }, Config.Fullbright)
    SetOverride("noFog", Lighting, {
        FogStart = 0,
        FogEnd = 100000,
    }, Config.NoFog)

    if Config.NoClip and character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                if NoClipOriginal[part] == nil then NoClipOriginal[part] = true end
                part.CanCollide = false
            end
        end
    elseif next(NoClipOriginal) then
        RestoreNoClip()
    end

    UpdateFly(character, humanoid, root)

    if Config.Bhop and humanoid and not Config.Fly then
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) and humanoid.FloorMaterial ~= Enum.Material.Air then
            humanoid.Jump = true
        end
    end
end

Connect(UserInputService.JumpRequest, function()
    if not Config.InfiniteJump or Config.Fly then return end
    local now = os.clock()
    if now - LastAirJump < 0.18 then return end
    LastAirJump = now
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end)

--============================================================
-- OVERLAY UPDATE
--============================================================

local function DrawCrosshair(center)
    local show = Config.Crosshair and not MenuVisible
    local spin = Config.CrosshairSpin and os.clock() * 2.3 or 0
    for index, line in ipairs(CrosshairLines) do
        if show then
            local angle = spin + (index - 1) * math.pi / 2
            local direction = Vector2.new(math.cos(angle), math.sin(angle))
            local first = center + direction * Config.CrosshairGap
            local second = center + direction * (Config.CrosshairGap + Config.CrosshairSize)
            SetLine(line, first, second, 2, Theme.Accent)
        else
            line.Visible = false
        end
    end
end

local function DrawHitmarker(mousePosition)
    local now = os.clock()
    if ShotRecord then
        local humanoid = ShotRecord.Humanoid
        if not humanoid or not humanoid.Parent then
            ShotRecord = nil
        elseif humanoid.Health < ShotRecord.Health then
            HitDamage = math.ceil(ShotRecord.Health - humanoid.Health)
            HitUntil = now + 0.38
            ShotRecord = nil
        elseif now - ShotRecord.Time > 0.8 then
            ShotRecord = nil
        end
    end

    local show = Config.Hitmarker and now < HitUntil and not MenuVisible
    for index, line in ipairs(HitmarkerLines) do
        if show then
            local angle = math.pi / 4 + (index - 1) * math.pi / 2
            local direction = Vector2.new(math.cos(angle), math.sin(angle))
            SetLine(line, mousePosition + direction * 6, mousePosition + direction * 15, 2, Theme.Text)
        else
            line.Visible = false
        end
    end
    DamageLabel.Visible = show
    if show then
        DamageLabel.Position = UDim2.fromOffset(mousePosition.X + 18, mousePosition.Y - 27)
        DamageLabel.Text = "-" .. tostring(HitDamage)
        DamageLabel.TextColor3 = Theme.Accent
    end
end

local function DrawTargetInfo(target, aiming, mousePosition)
    local showCircle = Config.FOVCircle and Config.AimAssist and not MenuVisible
    FOVCircle.Visible = showCircle
    if showCircle then
        FOVCircle.Position = UDim2.fromOffset(mousePosition.X, mousePosition.Y)
        FOVCircle.Size = UDim2.fromOffset(Config.AimFOV * 2, Config.AimFOV * 2)
    end

    local showTracer = target and Config.Tracers and not MenuVisible
    TracerLine.Visible = showTracer == true
    TargetDot.Visible = showTracer == true
    if showTracer then
        local camera = Workspace.CurrentCamera
        local screen = camera:WorldToViewportPoint(target.Position)
        local point = Vector2.new(screen.X, screen.Y)
        SetLine(TracerLine, mousePosition, point, 1.5, Theme.Accent)
        TargetDot.Position = UDim2.fromOffset(point.X, point.Y)
    end

    LockLabel.Visible = aiming and Config.AimAssist and not MenuVisible
    if LockLabel.Visible and target then
        LockLabel.Position = UDim2.fromOffset(mousePosition.X, mousePosition.Y + 21)
        LockLabel.Text = "LOCKED  /  " .. target.Model.Name
    end

    TargetPanel.Visible = target ~= nil and Config.TargetPanel and not MenuVisible
    if target then
        local humanoid = target.Humanoid
        local hp = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        local distance = (target.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude
        TargetName.Text = target.Model.Name
        TargetStats.Text = string.format("%d HP  /  %d ST", math.floor(humanoid.Health), math.floor(distance))
        TargetFill.Size = UDim2.fromScale(hp, 1)
        TargetFill.BackgroundColor3 = Theme.Red:Lerp(Theme.Green, hp)
    end
end

local function UpdateModuleList()
    ModuleList.Visible = Config.ModuleList and not MenuVisible
    for key, pair in pairs(ModuleLabels) do
        pair.Label.Visible = Config.ModuleList and not MenuVisible and Config[key] == true
        pair.Edge.BackgroundColor3 = Theme.Accent
    end
end

--============================================================
-- CLEANUP / PANIC
--============================================================

local function RestoreAllOverrides()
    local keys = {}
    for key in pairs(Overrides) do table.insert(keys, key) end
    for _, key in ipairs(keys) do SetOverride(key, nil, {}, false) end
    RestoreNoClip()
    StopFly()
end

Unload = function()
    if Unloaded then return end
    Unloaded = true

    pcall(function() RunService:UnbindFromRenderStep("FASTROB_HVH_RENDER") end)
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(Connections)
    RestoreAllOverrides()
    for humanoid in pairs(Humanoids) do
        UntrackHumanoid(humanoid)
    end
    pcall(function() Gui:Destroy() end)
    pcall(function() Shadow:Destroy() end)
end

--============================================================
-- INPUT HANDLING
--============================================================

Connect(UserInputService.InputBegan, function(input, processed)
    if Unloaded then return end

    if ListeningForKey then
        if input.KeyCode == Enum.KeyCode.Escape then
            ListeningForKey = false
            if MenuKeyButton then MenuKeyButton.Text = string.upper(Config.MenuKey.Name) end
            Notify("Keybind unchanged", Theme.Muted)
            return
        end
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            Config.MenuKey = input.KeyCode
            ListeningForKey = false
            if MenuKeyButton then MenuKeyButton.Text = string.upper(Config.MenuKey.Name) end
            Notify("Menu key: " .. input.KeyCode.Name, Theme.Accent)
        end
        return
    end

    if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 and not MenuVisible then
        RecordShot()
    end

    if not processed and input.KeyCode == Config.MenuKey then
        SetMenuVisible(not MenuVisible)
    end
end)

--============================================================
-- MAIN RENDER LOOP
--============================================================

local FrameCount, Elapsed, CurrentFPS = 0, 0, 0

RunService:BindToRenderStep("FASTROB_HVH_RENDER", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if Unloaded then return end

    local camera = Workspace.CurrentCamera
    if not camera then return end

    ApplyWorldSettings(dt)

    local mousePosition = UserInputService:GetMouseLocation()
    local target, aiming = UpdateAim(mousePosition, dt, camera)
    UpdateTriggerBot()
    DrawTargetInfo(target, aiming, mousePosition)
    DrawCrosshair(camera.ViewportSize / 2)
    DrawHitmarker(mousePosition)

    Radar.Visible = Config.Radar and not MenuVisible
    RadarStroke.Color = Theme.Accent
    TargetFill.BackgroundColor3 = Theme.Accent:Lerp(Theme.Green, 0.4)
    FOVStroke.Color = Theme.Accent
    WatermarkEdge.BackgroundColor3 = Theme.Accent
    Watermark.Visible = Config.Watermark and not MenuVisible
    UpdateModuleList()

    for humanoid, data in pairs(Humanoids) do
        if humanoid.Parent then
            UpdateEsp(humanoid, data, camera)
        else
            HideEsp(data)
        end
    end

    FrameCount += 1
    Elapsed += dt
    if Elapsed >= 0.5 then
        CurrentFPS = math.floor(FrameCount / Elapsed)
        WatermarkText.Text = string.format("FAST ROB  |  %d FPS  |  HVH CLIENT", CurrentFPS)
        FrameCount, Elapsed = 0, 0
    end
end)

--============================================================
-- FINAL INIT
--============================================================

ShowTab("COMBAT")
ApplyTheme()
Notify("FAST ROB HVH client loaded", Theme.Accent)
print("[FAST ROB HVH] Client loaded")
print("[FAST ROB HVH] INSERT = menu | RMB = aim (when enabled)")
