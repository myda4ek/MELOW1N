
-- VOIDWARE v1.0
-- Custom Roblox game client
-- Place as a LocalScript in StarterPlayerScripts

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Config = {
    MenuKey = Enum.KeyCode.K,
    Fullbright = false,
    BoxESP = false,
    NameESP = false,
    HealthESP = false,
    DistanceESP = false,
    AimEnabled = false,
    WallCheck = false,
    Accent = Color3.fromRGB(155, 90, 255)
}

local GUI = Instance.new("ScreenGui")
GUI.Name = "VOIDWARE"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(620, 410)
Main.Position = UDim2.new(0.5, -310, 0.5, -205)
Main.BackgroundColor3 = Color3.fromRGB(17, 16, 24)
Main.BorderSizePixel = 0
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Color3.fromRGB(25, 22, 36)
Header.Text = "VOIDWARE  |  HVH CLIENT"
Header.TextColor3 = Config.Accent
Header.Font = Enum.Font.GothamBold
Header.TextSize = 19
Header.Parent = Main

local function createButton(parent, text, y, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -24, 0, 34)
    Button.Position = UDim2.fromOffset(12, y)
    Button.BackgroundColor3 = Color3.fromRGB(35, 31, 47)
    Button.TextColor3 = Color3.new(1, 1, 1)
    Button.Text = text
    Button.Font = Enum.Font.Gotham
    Button.TextSize = 13
    Button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = Button

    Button.MouseButton1Click:Connect(callback)
    return Button
end

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 145, 1, -65)
Sidebar.Position = UDim2.fromOffset(0, 65)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 20, 30)
Sidebar.Parent = Main

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -155, 1, -70)
Content.Position = UDim2.fromOffset(150, 65)
Content.BackgroundTransparency = 1
Content.Parent = Main

local function clearContent()
    for _, child in ipairs(Content:GetChildren()) do
        child:Destroy()
    end
end

local function toggle(name, y, configKey, callback)
    local button
    button = createButton(Content, name .. ": OFF", y, function()
        Config[configKey] = not Config[configKey]
        button.Text = name .. ": " ..
            (Config[configKey] and "ON" or "OFF")
        if callback then callback(Config[configKey]) end
    end)
end

local function showTab(tab)
    clearContent()

    if tab == "COMBAT" then
        toggle("AIM", 10, "AimEnabled")
        toggle("Wall Check", 54, "WallCheck")
        createButton(Content, "Silent Aim - requires weapon integration",
            98, function() end).TextColor3 = Color3.fromRGB(170, 150, 190)

    elseif tab == "ESP" then
        toggle("Box ESP", 10, "BoxESP")
        toggle("Name ESP", 54, "NameESP")
        toggle("Health ESP", 98, "HealthESP")
        toggle("Distance ESP", 142, "DistanceESP")

    elseif tab == "WORLD" then
        toggle("Fullbright", 10, "Fullbright", function(enabled)
            if enabled then
                Lighting.Brightness = 3
                Lighting.ClockTime = 14
                Lighting.GlobalShadows = false
            else
                Lighting.Brightness = 1
                Lighting.ClockTime = 14
                Lighting.GlobalShadows = true
            end
        end)

        toggle("World Color", 54, "WorldColor")

    elseif tab == "SETTINGS" then
        createButton(Content, "Menu Key: K", 10, function()
            Config.MenuKey = Enum.KeyCode.Insert
        end).Text = "Menu Key: INSERT"
    end
end

local tabs = {"COMBAT", "ESP", "WORLD", "SETTINGS"}

for i, tab in ipairs(tabs) do
    createButton(Sidebar, tab, 12 + (i - 1) * 48, function()
        showTab(tab)
    end)
end

showTab("ESP")

local visible = true

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Config.MenuKey then
        visible = not visible
        Main.Visible = visible
    end
end)

print("[VOIDWARE] Loaded successfully")
