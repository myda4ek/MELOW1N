--[[
    MELON X | modular purple client UI
    Executor requirements: loadstring + game:HttpGet
    Modular purple client UI with optional local aim and visual modules.
]]
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
if not player then error("MELON X: LocalPlayer unavailable") end

if type(loadstring) ~= "function" then error("MELON X: loadstring unavailable") end

local BASE = "https://raw.githubusercontent.com/myda4ek/MELOW1N/main/FAST-ROB"
local REVISION = "1.3.44"
local env = _G
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then env = value end
end

local old = env.FASTROB_HVH_UI
if old and type(old.Unload) == "function" then pcall(function() old:Unload() end) end

-- Four crystal strokes make a rounded X with a small diamond-shaped gap.
-- The emblem is independent of external images and respects the selected accent.
local function melon(parent, x, y, width, color, layer)
    local pieces = {}
    local wings = {
        {-0.20, -0.15, 36}, {0.20, 0.15, 36},
        {0.20, -0.15, -36}, {-0.20, 0.15, -36},
    }
    for _, wing in ipairs(wings) do
        local part = Instance.new("Frame")
        part.Name = "CrystalX"
        part.AnchorPoint = Vector2.new(0.5, 0.5)
        part.Position = UDim2.fromOffset(x + width * (0.5 + wing[1]), y + width * (0.38 + wing[2]))
        part.Size = UDim2.fromOffset(width * 0.37, math.max(2, width * 0.115))
        part.Rotation = wing[3]
        part.BackgroundColor3 = color
        part.BorderSizePixel = 0
        part.ZIndex = layer
        part.Parent = parent
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = part
        table.insert(pieces, part)
    end
    return pieces
end
local wordmark = 'MELON <font color="#D58FFF">X</font>'
local introFontMedium = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
local introFontBold = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local function createIntro()
    local parent
    if type(gethui) == "function" then
        local ok, value = pcall(gethui)
        if ok then parent = value end
    end
    if not parent then
        local ok, value = pcall(function() return game:GetService("CoreGui") end)
        if ok then parent = value end
    end
    if not parent then parent = player:WaitForChild("PlayerGui") end

    local gui = Instance.new("ScreenGui")
    gui.Name = "FASTROB_STARTUP"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 10000
    gui.Parent = parent

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(7, 5, 12)
    backdrop.BackgroundTransparency = 1
    backdrop.BorderSizePixel = 0
    backdrop.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(370, 202)
    card.BackgroundColor3 = Color3.new(1,1,1)
    local tint = Instance.new("UIGradient")
    tint.Color = ColorSequence.new(Color3.fromRGB(13,14,31), Color3.fromRGB(64,17,83))
    tint.Rotation = 18
    tint.Parent = card
    card.BackgroundTransparency = 0.04
    card.BorderSizePixel = 0
    card.Parent = backdrop
    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 28)
    cardCorner.Parent = card
    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(213, 143, 255)
    cardStroke.Transparency = 0.24
    cardStroke.Thickness = 1.2
    cardStroke.Parent = card
    local cardScale = Instance.new("UIScale")
    cardScale.Scale = 0.86
    cardScale.Parent = card

    local logoRing = Instance.new("Frame")
    logoRing.AnchorPoint = Vector2.new(0.5, 0)
    logoRing.Position = UDim2.new(0.5, 0, 0, 20)
    logoRing.Size = UDim2.fromOffset(48, 48)
    logoRing.BackgroundTransparency = 1
    logoRing.Parent = card
    local ringCorner = Instance.new("UICorner")
    ringCorner.CornerRadius = UDim.new(1, 0)
    ringCorner.Parent = logoRing
    local ringStroke = Instance.new("UIStroke")
    ringStroke.Color = Color3.fromRGB(188, 135, 255)
    ringStroke.Thickness = 2
    ringStroke.Transparency = 0.12
    ringStroke.Parent = logoRing

    melon(logoRing, 8, 13, 32, Color3.fromRGB(213,143,255), 2)

    local title = Instance.new("TextLabel")
    title.AnchorPoint = Vector2.new(0.5, 0)
    title.Position = UDim2.new(0.5, 0, 0, 78)
    title.Size = UDim2.new(1, -30, 0, 29)
    title.BackgroundTransparency = 1
    title.RichText = true
    title.Text = wordmark
    title.FontFace = introFontBold
    title.TextSize = 22
    title.TextColor3 = Color3.fromRGB(250, 246, 255)
    title.Parent = card

    local subtitle = Instance.new("TextLabel")
    subtitle.AnchorPoint = Vector2.new(0.5, 0)
    subtitle.Position = UDim2.new(0.5, 0, 0, 107)
    subtitle.Size = UDim2.new(1, -30, 0, 15)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "INITIALIZING CLIENT"
    subtitle.FontFace = introFontMedium
    subtitle.TextSize = 11
    subtitle.TextColor3 = Color3.fromRGB(167, 139, 204)
    subtitle.Parent = card

    local track = Instance.new("Frame")
    track.Position = UDim2.fromOffset(35, 150)
    track.Size = UDim2.new(1, -70, 0, 4)
    track.BackgroundColor3 = Color3.fromRGB(48, 36, 65)
    track.BorderSizePixel = 0
    track.Parent = card
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = Color3.fromRGB(213, 143, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local status = Instance.new("TextLabel")
    status.Position = UDim2.fromOffset(35, 163)
    status.Size = UDim2.new(1, -85, 0, 18)
    status.BackgroundTransparency = 1
    status.Text = "PREPARING MODULES..."
    status.FontFace = introFontMedium
    status.TextSize = 10
    status.TextColor3 = Color3.fromRGB(151, 133, 178)
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = card

    local percent = Instance.new("TextLabel")
    percent.AnchorPoint = Vector2.new(1, 0)
    percent.Position = UDim2.new(1, -35, 0, 163)
    percent.Size = UDim2.fromOffset(48, 18)
    percent.BackgroundTransparency = 1
    percent.Text = "0%"
    percent.FontFace = introFontMedium
    percent.TextSize = 10
    percent.TextColor3 = Color3.fromRGB(202, 171, 255)
    percent.TextXAlignment = Enum.TextXAlignment.Right
    percent.Parent = card

    local ringTween = TweenService:Create(
        ringStroke,
        TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Transparency = 0.68 }
    )
    ringTween:Play()
    TweenService:Create(backdrop, TweenInfo.new(0.24), {
        BackgroundTransparency = 0.1,
    }):Play()
    TweenService:Create(cardScale, TweenInfo.new(0.48, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()

    local finished = false
    local intro = {}
    function intro:SetProgress(value, message)
        if finished then return end
        value = math.clamp(tonumber(value) or 0, 0, 1)
        percent.Text = tostring(math.floor(value * 100 + 0.5)) .. "%"
        if message then
            status.Text = string.upper(tostring(message))
        end
        TweenService:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
            Size = UDim2.fromScale(value, 1),
        }):Play()
    end
    function intro:Finish()
        if finished then return end
        finished = true
        pcall(function() ringTween:Cancel() end)
        TweenService:Create(backdrop, TweenInfo.new(0.36), {
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(card, TweenInfo.new(0.34), {
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(cardScale, TweenInfo.new(0.34, Enum.EasingStyle.Quint), {
            Scale = 0.93,
        }):Play()
        for _, item in ipairs(card:GetDescendants()) do
            if item:IsA("TextLabel") then
                TweenService:Create(item, TweenInfo.new(0.28), { TextTransparency = 1 }):Play()
            elseif item:IsA("Frame") then
                TweenService:Create(item, TweenInfo.new(0.28), { BackgroundTransparency = 1 }):Play()
            elseif item:IsA("UIStroke") then
                TweenService:Create(item, TweenInfo.new(0.28), { Transparency = 1 }):Play()
            end
        end
        task.delay(0.42, function()
            pcall(function() gui:Destroy() end)
        end)
    end
    task.delay(14, function() intro:Finish() end)
    return intro
end

local intro = createIntro()
local loadedModules = 0
local TOTAL_MODULES = 19

local function loadModule(path)
    local ok, source = pcall(function()
        return game:HttpGet(BASE .. "/" .. path .. "?v=" .. REVISION)
    end)
    if not ok or type(source) ~= "string" then
        error("MELON X: download failed: " .. path .. " / " .. tostring(source))
    end
    local chunk, compileError = loadstring(source)
    if not chunk then error("MELON X: syntax error in " .. path .. ": " .. tostring(compileError)) end
    local ran, result = pcall(chunk)
    if not ran then error("MELON X: module error in " .. path .. ": " .. tostring(result)) end
    loadedModules = loadedModules + 1
    intro:SetProgress(loadedModules / TOTAL_MODULES, path)
    return result
end

local Defaults = loadModule("Config/Defaults.lua")
local Config = {}
for key, value in pairs(Defaults) do Config[key] = value end
local ConfigStoreFactory = loadModule("Config/Store.lua")
local ConfigStore = ConfigStoreFactory(HttpService, env)
local restoredLastSettings = ConfigStore:LoadLast(Config, Defaults)
local ThemeFactory = loadModule("Config/Theme.lua")
local Theme = ThemeFactory()
local Utils = loadModule("Core/Utils.lua")
local ComponentsFactory = loadModule("Core/Components.lua")
local WindowFactory = loadModule("UI/Window.lua")

local api = {
    Melon = melon, Wordmark = wordmark, Revision = REVISION,
    Config = Config,
    Defaults = Defaults,
    ConfigStore = ConfigStore,
    Theme = Theme,
    Utils = Utils,
    Refreshers = {},
    Cleanups = {},
    Services = {
        Players = Players,
        RunService = RunService,
        UserInputService = UserInputService,
        TweenService = TweenService,
        Workspace = Workspace,
        LocalPlayer = player,
    },
    Alive = true,
}
ConfigStore:Start(api)

local components = ComponentsFactory.new(api)
local ui = WindowFactory.new(api, components)

local pages = {
    "Pages/Combat.lua",
    "Pages/Rage.lua",
    "Pages/Visuals.lua",
    "Pages/Redux.lua",
    "Pages/World.lua",
    "Pages/Config.lua",
    "Pages/Settings.lua",
}
for _, path in ipairs(pages) do
    local ok, message = pcall(function()
        local build = loadModule(path)
        if type(build) ~= "function" then error("page must return a function") end
        build(api, ui)
    end)
    if not ok then
        ui:Unload()
        intro:Finish()
        error("MELON X: page error " .. path .. ": " .. tostring(message))
    end
end

local features = {
    "Features/Aimbot.lua",
    "Features/CameraFOV.lua",
    "Features/PlayerESP.lua",
    "Features/Redux.lua",
    "Features/FPSBoost.lua",
    "Features/MoneyHUD.lua",
}
for _, path in ipairs(features) do
    local ok, start = pcall(loadModule, path)
    if not ok or type(start) ~= "function" then
        ui:Unload()
        intro:Finish()
        error("MELON X: feature load failed " .. path .. ": " .. tostring(start))
    end
    local started, message = pcall(start, api, ui)
    if not started then
        ui:Unload()
        intro:Finish()
        error("MELON X: feature init failed " .. path .. ": " .. tostring(message))
    end
end

ui:SetScale(Config.UIScale)
ui:SetCrosshairEnabled(Config.CrosshairEnabled)
ui:SetWatermarkEnabled(Config.WatermarkEnabled)
ui:RefreshControls()
ui:Notify("MELON X v" .. REVISION .. " loaded", Theme.Accent)
if restoredLastSettings then
    ui:Notify("Last settings restored automatically", Theme.Accent)
elseif not ConfigStore.FileStorageAvailable then
    ui:Notify("Config files unavailable: session-only fallback", Theme.Muted)
end
intro:SetProgress(1, "CLIENT READY")
intro:Finish()
env.FASTROB_HVH_UI = ui
print("[MELON X] Modular Purple UI v" .. REVISION .. " loaded")
print("[MELON X] Menu key: " .. Config.MenuKey.Name)
return ui
