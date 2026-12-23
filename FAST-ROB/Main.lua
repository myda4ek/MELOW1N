--[[
    FAST ROB | modular purple client UI
    Executor requirements: loadstring + game:HttpGet
    Modular purple client UI with optional local aim and visual modules.
]]
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
if not player then error("FAST ROB: LocalPlayer unavailable") end
if type(loadstring) ~= "function" then error("FAST ROB: loadstring unavailable") end

local BASE = "https://raw.githubusercontent.com/myda4ek/MELOW1N/main/FAST-ROB"
local REVISION = "1.3.1"
local env = _G
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then env = value end
end

local old = env.FASTROB_HVH_UI
if old and type(old.Unload) == "function" then pcall(function() old:Unload() end) end

local function loadModule(path)
    local ok, source = pcall(function()
        return game:HttpGet(BASE .. "/" .. path .. "?v=" .. REVISION)
    end)
    if not ok or type(source) ~= "string" then
        error("FAST ROB: download failed: " .. path .. " / " .. tostring(source))
    end
    local chunk, compileError = loadstring(source)
    if not chunk then error("FAST ROB: syntax error in " .. path .. ": " .. tostring(compileError)) end
    local ran, result = pcall(chunk)
    if not ran then error("FAST ROB: module error in " .. path .. ": " .. tostring(result)) end
    return result
end

local Defaults = loadModule("Config/Defaults.lua")
local Config = {}
for key, value in pairs(Defaults) do Config[key] = value end
local ThemeFactory = loadModule("Config/Theme.lua")
local Theme = ThemeFactory()
local Utils = loadModule("Core/Utils.lua")
local ComponentsFactory = loadModule("Core/Components.lua")
local WindowFactory = loadModule("UI/Window.lua")

local api = {
    Config = Config,
    Defaults = Defaults,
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
local components = ComponentsFactory.new(api)
local ui = WindowFactory.new(api, components)

local pages = {
    "Pages/Combat.lua",
    "Pages/Rage.lua",
    "Pages/Visuals.lua",
    "Pages/World.lua",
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
        error("FAST ROB: page error " .. path .. ": " .. tostring(message))
    end
end

local features = {
    "Features/AimAssist.lua",
    "Features/CameraFOV.lua",
    "Features/Rage.lua",
    "Features/PlayerESP.lua",
    "Features/MoneyHUD.lua",
}
for _, path in ipairs(features) do
    local ok, start = pcall(loadModule, path)
    if not ok or type(start) ~= "function" then
        ui:Unload()
        error("FAST ROB: feature load failed " .. path .. ": " .. tostring(start))
    end
    local started, message = pcall(start, api, ui)
    if not started then
        ui:Unload()
        error("FAST ROB: feature init failed " .. path .. ": " .. tostring(message))
    end
end

ui:SetScale(Config.UIScale)
ui:SetCrosshairEnabled(Config.CrosshairEnabled)
ui:SetWatermarkEnabled(Config.WatermarkEnabled)
ui:RefreshControls()
ui:Notify("FAST ROB v" .. REVISION .. " loaded", Theme.Accent)
env.FASTROB_HVH_UI = ui
print("[FAST ROB] Modular Purple UI v" .. REVISION .. " loaded")
print("[FAST ROB] Menu key: " .. Config.MenuKey.Name)
return ui
