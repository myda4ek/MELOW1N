
--[[
    VOIDWARE v1.1
    Custom Roblox Game Client
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    MenuKey = Enum.KeyCode.K,
    AimEnabled = false,
    WallCheck = true,
    FOV = 120,
    Smoothness = 5,
    BoxESP = false,
    NameESP = false,
    HealthESP = false,
    DistanceESP = false,
    Fullbright = false
}

local GUI = Instance.new("ScreenGui")
GUI.Name = "VOIDWARE"
GUI.ResetOnSpawn = false
GUI.Parent = LP:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(620, 430)
Main.Position = UDim2.new(.5, -310, .5, -215)
Main.BackgroundColor3 = Color3.fromRGB(17, 16, 25)
Main.BorderSizePixel = 0
Main.Parent = GUI

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = Main

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Color3.fromRGB(28, 23, 42)
Header.Text = "VOIDWARE  |  HVH CLIENT"
Header.TextColor3 = Color3.fromRGB(175, 110, 255)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 19
Header.Parent = Main

local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(0, 60)
Sidebar.Size = UDim2.new(0, 145, 1, -60)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 20, 31)
Sidebar.Parent = Main

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(155, 70)
Content.Size = UDim2.new(1, -165, 1, -80)
Content.BackgroundTransparency = 1
Content.Parent = Main

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.AnchorPoint = Vector2.new(.5, .5)
FOVCircle.Position = UDim2.fromScale(.5, .5)
FOVCircle.Size = UDim2.fromOffset(Config.FOV * 2, Config.FOV * 2)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = GUI

local CircleCorner = Instance.new("UICorner")
CircleCorner.CornerRadius = UDim.new(1, 0)
CircleCorner.Parent = FOVCircle

local CircleStroke = Instance.new("UIStroke")
CircleStroke.Color = Color3.fromRGB(175, 110, 255)
CircleStroke.Thickness = 1.5
CircleStroke.Parent = FOVCircle

local function clear()
    for _, v in ipairs(Content:GetChildren()) do
        v:Destroy()
    end
end

local function button(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 36)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = Color3.fromRGB(38, 32, 51)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Text = text
    b.Parent = Content

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b

    b.MouseButton1Click:Connect(callback)
    return b
end

local function toggle(name, key, y, callback)
    local b
    b = button(name .. ": " .. (Config[key] and "ON" or "OFF"), y, function()
        Config[key] = not Config[key]
        b.Text = name .. ": " .. (Config[key] and "ON" or "OFF")
        if callback then callback(Config[key]) end
    end)
end

local function slider(name, key, y, min, max)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 25)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Text = name .. ": " .. Config[key]
    label.Parent = Content

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -20, 0, 25)
    bar.Position = UDim2.fromOffset(10, y + 27)
    bar.BackgroundColor3 = Color3.fromRGB(65, 48, 85)
    bar.Text = "Click to increase"
    bar.TextColor3 = Color3.new(1, 1, 1)
    bar.Parent = Content

    bar.MouseButton1Click:Connect(function()
        Config[key] = Config[key] + 10
        if Config[key] > max then Config[key] = min end
        label.Text = name .. ": " .. Config[key]
        if key == "FOV" then
            FOVCircle.Size = UDim2.fromOffset(Config.FOV * 2, Config.FOV * 2)
        end
    end)
end

local function showTab(tab)
    clear()

    if tab == "COMBAT" then
        toggle("AIM", "AimEnabled", 10)
        toggle("Wall Check", "WallCheck", 55)
        slider("FOV Radius", "FOV", 105, 30, 300)
        slider("Smoothness", "Smoothness", 165, 1, 20)

        button("AIM: weapon integration required", 235, function() end)

    elseif tab == "ESP" then
        toggle("Box ESP", "BoxESP", 10)
        toggle("Name ESP", "NameESP", 55)
        toggle("Health ESP", "HealthESP", 100)
        toggle("Distance ESP", "DistanceESP", 145)

    elseif tab == "WORLD" then
        toggle("Fullbright", "Fullbright", 10, function(v)
            Lighting.Brightness = v and 3 or 1
            Lighting.GlobalShadows = not v
        end)

    elseif tab == "SETTINGS" then
        button("Menu Key: K", 10, function()
            Config.MenuKey = Enum.KeyCode.K
        end)
    end
end

for i, tab in ipairs({"COMBAT", "ESP", "WORLD", "SETTINGS"}) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 38)
    b.Position = UDim2.fromOffset(6, 10 + (i-1)*46)
    b.BackgroundColor3 = Color3.fromRGB(40, 32, 55)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = tab
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = Sidebar
    b.MouseButton1Click:Connect(function()
        showTab(tab)
    end)
end

RunService.RenderStepped:Connect(function()
    local pos = UIS:GetMouseLocation()
    FOVCircle.Position = UDim2.fromOffset(pos.X, pos.Y)
    FOVCircle.Size = UDim2.fromOffset(Config.FOV*2, Config.FOV*2)
    FOVCircle.Visible = Config.AimEnabled
end)

UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Config.MenuKey then
        Main.Visible = not Main.Visible
    end
end)

showTab("COMBAT")

print("[VOIDWARE] Loaded - Press K")
