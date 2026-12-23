
--[[
    VOIDWARE NEBULA v1.5
    Premium UI + Chams
    Menu key: K
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local old = PG:FindFirstChild("VOIDWARE")
if old then old:Destroy() end

local Theme = {
    Background = Color3.fromRGB(13, 10, 20),
    Panel = Color3.fromRGB(23, 17, 34),
    Element = Color3.fromRGB(34, 25, 48),
    Accent = Color3.fromRGB(160, 85, 255),
    Text = Color3.fromRGB(245, 235, 255),
    Muted = Color3.fromRGB(155, 135, 175)
}

local Config = {
    Chams = false,
    ThroughWalls = true,
    FillColor = Theme.Accent,
    OutlineColor = Color3.fromRGB(220, 185, 255)
}

local GUI = Instance.new("ScreenGui")
GUI.Name = "VOIDWARE"
GUI.ResetOnSpawn = false
GUI.Parent = PG

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(720, 470)
Main.Position = UDim2.new(.5, -360, .5, -235)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.Parent = GUI

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

corner(Main, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Theme.Accent
stroke.Transparency = .35
stroke.Thickness = 1.5
stroke.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 75)
Header.BackgroundColor3 = Theme.Panel
Header.BorderSizePixel = 0
Header.Parent = Main
corner(Header, 14)

local Title = Instance.new("TextLabel")
Title.Position = UDim2.fromOffset(22, 10)
Title.Size = UDim2.fromOffset(260, 32)
Title.BackgroundTransparency = 1
Title.Text = "VOIDWARE"
Title.TextColor3 = Theme.Text
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 25
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Position = UDim2.fromOffset(24, 43)
Subtitle.Size = UDim2.fromOffset(250, 18)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "NEBULA EDITION  •  v1.5"
Subtitle.TextColor3 = Theme.Accent
Subtitle.Font = Enum.Font.GothamBold
Subtitle.TextSize = 10
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Header

local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(12, 88)
Sidebar.Size = UDim2.new(0, 165, 1, -100)
Sidebar.BackgroundColor3 = Theme.Panel
Sidebar.Parent = Main
corner(Sidebar, 10)

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(190, 90)
Content.Size = UDim2.new(1, -205, 1, -105)
Content.BackgroundTransparency = 1
Content.Parent = Main

local function tween(obj, props, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or .2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    ):Play()
end

local function clear()
    for _, v in ipairs(Content:GetChildren()) do
        v:Destroy()
    end
end

local function makeButton(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 43)
    b.Position = UDim2.fromOffset(5, y)
    b.BackgroundColor3 = Theme.Element
    b.Text = text
    b.TextColor3 = Theme.Text
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    b.Parent = Content
    corner(b, 8)

    b.MouseEnter:Connect(function()
        tween(b, {BackgroundColor3 = Theme.Accent})
    end)

    b.MouseLeave:Connect(function()
        tween(b, {BackgroundColor3 = Theme.Element})
    end)

    b.MouseButton1Click:Connect(callback)
    return b
end

local function toggle(name, value, y, callback)
    local b = makeButton("", y, function()
        value = not value
        b.Text = name .. "    [" .. (value and "ON" or "OFF") .. "]"
        callback(value)
    end)

    b.Text = name .. "    [" .. (value and "ON" or "OFF") .. "]"
end

-- CHAMS
local Chams = {}

local function removeChams(player)
    if Chams[player] then
        Chams[player]:Destroy()
        Chams[player] = nil
    end
end

local function createChams(player)
    removeChams(player)

    if not Config.Chams or player == LP then return end
    if not player.Character then return end

    local h = Instance.new("Highlight")
    h.Name = "VOIDWARE_Chams"
    h.Adornee = player.Character
    h.DepthMode = Config.ThroughWalls
        and Enum.HighlightDepthMode.AlwaysOnTop
        or Enum.HighlightDepthMode.Occluded

    h.FillColor = Config.FillColor
    h.OutlineColor = Config.OutlineColor
    h.FillTransparency = .35
    h.OutlineTransparency = 0
    h.Parent = player.Character

    Chams[player] = h
end

local function refreshChams()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then createChams(p) end
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(.5)
        createChams(p)
    end)
end)

Players.PlayerRemoving:Connect(removeChams)

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then
        p.CharacterAdded:Connect(function()
            task.wait(.5)
            createChams(p)
        end)
    end
end

local function showTab(tab)
    clear()

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, 0, 0, 40)
    heading.BackgroundTransparency = 1
    heading.Text = string.upper(tab)
    heading.TextColor3 = Theme.Text
    heading.Font = Enum.Font.GothamBlack
    heading.TextSize = 21
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = Content

    if tab == "CHAMS" then
        toggle("Player Chams", Config.Chams, 55, function(v)
            Config.Chams = v
            if v then refreshChams()
            else
                for p in pairs(Chams) do removeChams(p) end
            end
        end)

        toggle("Through Walls", Config.ThroughWalls, 110, function(v)
            Config.ThroughWalls = v
            refreshChams()
        end)

    elseif tab == "VISUALS" then
        makeButton("CHAMS SETTINGS", 55, function()
            showTab("CHAMS")
        end)

        makeButton("Purple Theme Active", 110, function() end)

    elseif tab == "COMBAT" then
        makeButton("AIM — weapon integration required", 55, function() end)
        makeButton("FOV configuration", 110, function() end)

    elseif tab == "WORLD" then
        makeButton("World settings", 55, function() end)

    elseif tab == "SETTINGS" then
        makeButton("Menu Key: K", 55, function() end)
        makeButton("NEBULA UI v1.5", 110, function() end)
    end
end

local tabs = {"COMBAT", "VISUALS", "CHAMS", "WORLD", "SETTINGS"}

for i, tab in ipairs(tabs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -14, 0, 42)
    b.Position = UDim2.fromOffset(7, 10 + (i-1)*49)
    b.BackgroundColor3 = Theme.Element
    b.Text = tab
    b.TextColor3 = Theme.Text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = Sidebar
    corner(b, 8)

    b.MouseButton1Click:Connect(function()
        showTab(tab)
    end)

    b.MouseEnter:Connect(function()
        tween(b, {BackgroundColor3 = Theme.Accent})
    end)

    b.MouseLeave:Connect(function()
        tween(b, {BackgroundColor3 = Theme.Element})
    end)
end

-- Drag window
local dragging = false
local dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Menu animation
local opened = true

UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.K then
        opened = not opened

        if opened then
            Main.Visible = true
            Main.Size = UDim2.fromOffset(680, 440)
            tween(Main, {Size = UDim2.fromOffset(720, 470)}, .25)
        else
            tween(Main, {Size = UDim2.fromOffset(680, 440)}, .2)
            task.wait(.2)
            Main.Visible = false
        end
    end
end)

showTab("COMBAT")

print("[VOIDWARE] NEBULA v1.5 loaded")
