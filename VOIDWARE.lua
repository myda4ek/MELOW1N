
--[[
    VOIDWARE NEBULA PREMIUM v2.0
    Premium Visual Client
    Menu: K
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

-- CLEANUP
local old = PG:FindFirstChild("VOIDWARE")
if old then old:Destroy() end

local Theme = {
    BG = Color3.fromRGB(10, 8, 16),
    Panel = Color3.fromRGB(19, 15, 29),
    Card = Color3.fromRGB(29, 22, 43),
    Accent = Color3.fromRGB(157, 83, 255),
    White = Color3.fromRGB(245, 240, 255),
    Muted = Color3.fromRGB(151, 135, 171),
    Green = Color3.fromRGB(105, 230, 160)
}

local Config = {
    Chams = false,
    ThroughWalls = true,
    FillColor = Theme.Accent,
    OutlineColor = Color3.fromRGB(225, 195, 255),
    FillTransparency = 0.35
}

local Chams = {}

local function removeChams(player)
    if Chams[player] then
        Chams[player]:Destroy()
        Chams[player] = nil
    end
end

local function applyChams(player)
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
    h.FillTransparency = Config.FillTransparency
    h.OutlineTransparency = 0
    h.Parent = player.Character

    Chams[player] = h
end

local function refreshChams()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            applyChams(player)
        end
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        applyChams(player)
    end)
end)

Players.PlayerRemoving:Connect(removeChams)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LP then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            applyChams(player)
        end)
    end
end

-- GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "VOIDWARE"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PG

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(800, 520)
Main.Position = UDim2.new(0.5, -400, 0.5, -260)
Main.BackgroundColor3 = Theme.BG
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = GUI

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function outline(obj, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = transparency or 0
    s.Thickness = 1
    s.Parent = obj
    return s
end

round(Main, 16)
outline(Main, Theme.Accent, 0.35)

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function animate(obj, props, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        props
    ):Play()
end

-- HEADER
local Header = make("Frame", Main, {
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
})

local Logo = make("Frame", Header, {
    Position = UDim2.fromOffset(22, 15),
    Size = UDim2.fromOffset(45, 45),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0
})
round(Logo, 12)

make("TextLabel", Logo, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "V",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 27
})

make("TextLabel", Header, {
    Position = UDim2.fromOffset(80, 13),
    Size = UDim2.fromOffset(260, 30),
    BackgroundTransparency = 1,
    Text = "VOIDWARE",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 23,
    TextXAlignment = Enum.TextXAlignment.Left
})

make("TextLabel", Header, {
    Position = UDim2.fromOffset(82, 43),
    Size = UDim2.fromOffset(260, 17),
    BackgroundTransparency = 1,
    Text = "NEBULA PREMIUM  /  VERSION 2.0",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
})

make("TextLabel", Header, {
    Position = UDim2.new(1, -160, 0, 25),
    Size = UDim2.fromOffset(135, 25),
    BackgroundTransparency = 1,
    Text = "●  CLIENT ACTIVE",
    TextColor3 = Theme.Green,
    Font = Enum.Font.GothamBold,
    TextSize = 11
})

-- SIDEBAR
local Sidebar = make("Frame", Main, {
    Position = UDim2.fromOffset(14, 91),
    Size = UDim2.new(0, 185, 1, -105),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
})
round(Sidebar, 12)

make("TextLabel", Sidebar, {
    Position = UDim2.fromOffset(17, 16),
    Size = UDim2.new(1, -25, 0, 20),
    BackgroundTransparency = 1,
    Text = "NAVIGATION",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
})

local Content = make("Frame", Main, {
    Position = UDim2.fromOffset(215, 91),
    Size = UDim2.new(1, -230, 1, -105),
    BackgroundTransparency = 1
})

local CurrentTab = "HOME"

local function clearContent()
    for _, child in ipairs(Content:GetChildren()) do
        child:Destroy()
    end
end

local function label(text, y, size, color)
    return make("TextLabel", Content, {
        Position = UDim2.fromOffset(8, y),
        Size = UDim2.new(1, -16, 0, 30),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = size or 20,
        TextXAlignment = Enum.TextXAlignment.Left
    })
end

local function card(y, height)
    local c = make("Frame", Content, {
        Position = UDim2.fromOffset(8, y),
        Size = UDim2.new(1, -16, 0, height),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    })
    round(c, 12)
    outline(c, Theme.Accent, 0.8)
    return c
end

local function toggle(parent, name, description, initial, y, callback)
    local row = make("Frame", parent, {
        Position = UDim2.fromOffset(12, y),
        Size = UDim2.new(1, -24, 0, 58),
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0
    })
    round(row, 9)

    make("TextLabel", row, {
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -100, 0, 22),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    make("TextLabel", row, {
        Position = UDim2.fromOffset(12, 30),
        Size = UDim2.new(1, -100, 0, 17),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Theme.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local state = initial

    local switch = make("TextButton", row, {
        Position = UDim2.new(1, -72, 0.5, -13),
        Size = UDim2.fromOffset(56, 26),
        BackgroundColor3 = state and Theme.Accent or Theme.BG,
        Text = state and "ON" or "OFF",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false
    })
    round(switch, 8)

    switch.MouseButton1Click:Connect(function()
        state = not state
        switch.Text = state and "ON" or "OFF"
        animate(switch, {
            BackgroundColor3 = state and Theme.Accent or Theme.BG
        }, 0.18)
        callback(state)
    end)
end

local function action(parent, text, y, callback)
    local b = make("TextButton", parent, {
        Position = UDim2.fromOffset(12, y),
        Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Theme.Card,
        Text = text,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false
    })
    round(b, 9)
    b.MouseButton1Click:Connect(callback)
end

local function showTab(tab)
    CurrentTab = tab
    clearContent()

    if tab == "HOME" then
        label("Welcome to VOIDWARE", 8, 23)
        label("Your premium visual workspace.", 42, 12, Theme.Muted)

        local c = card(90, 125)
        make("TextLabel", c, {
            Position = UDim2.fromOffset(18, 17),
            Size = UDim2.new(1, -30, 0, 28),
            BackgroundTransparency = 1,
            Text = "NEBULA EDITION",
            TextColor3 = Theme.Accent,
            Font = Enum.Font.GothamBlack,
            TextSize = 19,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        make("TextLabel", c, {
            Position = UDim2.fromOffset(18, 53),
            Size = UDim2.new(1, -30, 0, 45),
            BackgroundTransparency = 1,
            Text = "Premium interface loaded.\nPress K to hide or show the menu.",
            TextColor3 = Theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left
        })

    elseif tab == "CHAMS" then
        label("Player Chams", 8, 23)
        label("Character highlighting controls", 42, 12, Theme.Muted)

        local c = card(85, 195)

        toggle(c, "Player Chams",
            "Enable character highlights",
            Config.Chams, 12,
            function(v)
                Config.Chams = v
                if v then refreshChams()
                else
                    for p in pairs(Chams) do removeChams(p) end
                end
            end)

        toggle(c, "Through Walls",
            "Always visible highlight mode",
            Config.ThroughWalls, 82,
            function(v)
                Config.ThroughWalls = v
                refreshChams()
            end)

        action(c, "RESET CHAMS", 150, function()
            Config.FillColor = Theme.Accent
            Config.OutlineColor = Theme.White
            refreshChams()
        end)

    elseif tab == "VISUALS" then
        label("Visual Settings", 8, 23)
        label("Available visual modules", 42, 12, Theme.Muted)

        local c = card(85, 120)
        make("TextLabel", c, {
            Position = UDim2.fromOffset(15, 15),
            Size = UDim2.new(1, -30, 0, 50),
            BackgroundTransparency = 1,
            Text = "Chams is available in the CHAMS tab.\nOther ESP modules require game-specific integration.",
            TextColor3 = Theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left
        })

    elseif tab == "SETTINGS" then
        label("Settings", 8, 23)
        label("Interface customization", 42, 12, Theme.Muted)

        local c = card(85, 120)
        action(c, "RESET WINDOW POSITION", 15, function()
            Main.Position = UDim2.new(0.5, -400, 0.5, -260)
        end)
        action(c, "RESET THEME", 67, function()
            Theme.Accent = Color3.fromRGB(157, 83, 255)
            stroke.Color = Theme.Accent
        end)

    elseif tab == "COMBAT" or tab == "WORLD" then
        label(tab, 8, 23)
        label("Not connected to game-specific systems.", 42, 12, Theme.Muted)
    end
end

local tabs = {
    {"HOME", "⌂"},
    {"COMBAT", "◎"},
    {"VISUALS", "◈"},
    {"CHAMS", "✧"},
    {"WORLD", "◇"},
    {"SETTINGS", "⚙"}
}

for i, item in ipairs(tabs) do
    local tab, symbol = item[1], item[2]

    local b = make("TextButton", Sidebar, {
        Position = UDim2.fromOffset(9, 48 + (i-1)*54),
        Size = UDim2.new(1, -18, 0, 45),
        BackgroundColor3 = tab == "HOME" and Theme.Accent or Theme.Panel,
        Text = symbol .. "     " .. tab,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false
    })
    round(b, 9)

    b.MouseButton1Click:Connect(function()
        for _, obj in ipairs(Sidebar:GetChildren()) do
            if obj:IsA("TextButton") then
                animate(obj, {
                    BackgroundColor3 =
                        obj == b and Theme.Accent or Theme.Panel
                }, 0.2)
            end
        end

        showTab(tab)
    end)
end

-- DRAG
local dragging = false
local dragStart, startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- OPEN / CLOSE
local opened = true
local busy = false

UIS.InputBegan:Connect(function(input, processed)
    if processed or input.KeyCode ~= Enum.KeyCode.K or busy then
        return
    end

    busy = true
    opened = not opened

    if opened then
        Main.Visible = true
        Main.Size = UDim2.fromOffset(760, 490)
        animate(Main, {
            Size = UDim2.fromOffset(800, 520)
        }, 0.25)
        task.wait(0.26)
    else
        animate(Main, {
            Size = UDim2.fromOffset(760, 490)
        }, 0.2)
        task.wait(0.21)
        Main.Visible = false
    end

    busy = false
end)

showTab("HOME")

print("[VOIDWARE] NEBULA PREMIUM v2.0 loaded")

