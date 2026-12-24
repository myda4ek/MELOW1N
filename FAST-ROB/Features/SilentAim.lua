-- FAST ROB | visual-only Silent Aim target selector
-- Selects and marks a target locally; does not modify weapon shots or remotes.
return function(api, ui)
    local Players = api.Services.Players
    local UIS = api.Services.UserInputService
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local LocalPlayer = api.Services.LocalPlayer
    local Config = api.Config

    local function getGuiParent()
        if type(gethui) == "function" then
            local ok, parent = pcall(gethui)
            if ok and parent then return parent end
        end
        local ok, core = pcall(function()
            return game:GetService("CoreGui")
        end)
        if ok and core then return core end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "FASTROB_VISUAL_SILENT_AIM"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1002
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function()
        gui.ScreenInsets = Enum.ScreenInsets.None
        gui.ClipToDeviceSafeArea = false
    end)
    gui.Parent = getGuiParent()

    local fovRing = Instance.new("Frame")
    fovRing.Name = "FOV"
    fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
    fovRing.BackgroundTransparency = 1
    fovRing.BorderSizePixel = 0
    fovRing.Visible = false
    fovRing.Parent = gui
    local fovCorner = Instance.new("UICorner")
    fovCorner.CornerRadius = UDim.new(1, 0)
    fovCorner.Parent = fovRing
    local fovStroke = Instance.new("UIStroke")
    fovStroke.Thickness = 1
    fovStroke.Transparency = 0.18
    fovStroke.Parent = fovRing

    local targetRing = Instance.new("Frame")
    targetRing.Name = "SelectedTarget"
    targetRing.AnchorPoint = Vector2.new(0.5, 0.5)
    targetRing.Size = UDim2.fromOffset(18, 18)
    targetRing.BackgroundTransparency = 1
    targetRing.BorderSizePixel = 0
    targetRing.Visible = false
    targetRing.Parent = gui
    local targetCorner = Instance.new("UICorner")
    targetCorner.CornerRadius = UDim.new(1, 0)
    targetCorner.Parent = targetRing
    local targetStroke = Instance.new("UIStroke")
    targetStroke.Thickness = 1.8
    targetStroke.Parent = targetRing

    local targetLabel = Instance.new("TextLabel")
    targetLabel.Name = "TargetInfo"
    targetLabel.AnchorPoint = Vector2.new(0.5, 1)
    targetLabel.Size = UDim2.fromOffset(190, 18)
    targetLabel.BackgroundTransparency = 1
    targetLabel.Font = Enum.Font.GothamBold
    targetLabel.TextSize = 10
    targetLabel.TextStrokeTransparency = 0.25
    targetLabel.TextXAlignment = Enum.TextXAlignment.Center
    targetLabel.Visible = false
    targetLabel.Parent = gui

    local highlight = Instance.new("Highlight")
    highlight.Name = "FASTROB_VISUAL_TARGET"
    highlight.Enabled = false
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.88
    highlight.OutlineTransparency = 0.05
    highlight.Parent = Workspace

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local function getTarget()
        local camera = Workspace.CurrentCamera
        if not camera then return nil end

        local mouse = UIS:GetMouseLocation()
        local fov = math.max(tonumber(Config.SilentAimFOV) or 130, 1)
        local priority = Config.SilentAimPriority or "Closest to Crosshair"
        local localCharacter = LocalPlayer.Character
        local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
        local best, bestScore = nil, math.huge

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local partName = Config.SilentAimPart or "Head"
                local part = character and character:FindFirstChild(partName)

                if humanoid and humanoid.Health > 0 and part and part:IsA("BasePart") then
                    local screen, onScreen = camera:WorldToViewportPoint(part.Position)
                    if onScreen and screen.Z > 0 then
                        local screenDistance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
                        if screenDistance <= fov then
                            local visible = true
                            if Config.SilentAimWallCheck then
                                rayParams.FilterDescendantsInstances = { localCharacter }
                                local origin = camera.CFrame.Position
                                local ok, result = pcall(function()
                                    return Workspace:Raycast(origin, part.Position - origin, rayParams)
                                end)
                                visible = ok and (not result or result.Instance:IsDescendantOf(character))
                            end

                            if visible then
                                local score
                                if priority == "Lowest Health" then
                                    score = humanoid.Health
                                elseif priority == "Closest Distance" then
                                    score = localRoot
                                        and (part.Position - localRoot.Position).Magnitude
                                        or (part.Position - camera.CFrame.Position).Magnitude
                                else
                                    score = screenDistance
                                end

                                if score < bestScore then
                                    bestScore = score
                                    best = {
                                        Player = player,
                                        Character = character,
                                        Humanoid = humanoid,
                                        Part = part,
                                        Screen = screen,
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end

        return best
    end

    local function setEnabled(enabled)
        Config.SilentAim = enabled == true
        if enabled then
            ui:Notify("Visual target selector enabled", api.Theme.Accent)
        else
            highlight.Enabled = false
            highlight.Adornee = nil
            targetRing.Visible = false
            targetLabel.Visible = false
            ui:Notify("Visual target selector disabled", api.Theme.Muted)
        end
        return true
    end

    api.SetSilentAim = setEnabled

    local render = RunService.RenderStepped:Connect(function()
        if not api.Alive or not Config.SilentAim then
            fovRing.Visible = false
            targetRing.Visible = false
            targetLabel.Visible = false
            highlight.Enabled = false
            highlight.Adornee = nil
            return
        end

        local camera = Workspace.CurrentCamera
        if not camera then
            fovRing.Visible = false
            targetRing.Visible = false
            targetLabel.Visible = false
            highlight.Enabled = false
            highlight.Adornee = nil
            return
        end

        local mouse = UIS:GetMouseLocation()
        local fov = math.max(tonumber(Config.SilentAimFOV) or 130, 1)
        fovRing.Size = UDim2.fromOffset(fov * 2, fov * 2)
        fovRing.Position = UDim2.fromOffset(mouse.X, mouse.Y)
        fovStroke.Color = api.Theme.Accent
        fovRing.Visible = Config.SilentAimShowFOV ~= false

        local target = getTarget()
        if not target then
            highlight.Enabled = false
            highlight.Adornee = nil
            targetRing.Visible = false
            targetLabel.Visible = false
            return
        end

        highlight.Adornee = target.Character
        highlight.FillColor = api.Theme.Accent
        highlight.OutlineColor = api.Theme.Accent
        highlight.Enabled = true

        targetRing.Position = UDim2.fromOffset(target.Screen.X, target.Screen.Y)
        targetRingStrokeColor = api.Theme.Accent
        targetStroke.Color = api.Theme.Accent
        targetRing.Visible = true

        targetLabel.Position = UDim2.fromOffset(target.Screen.X, target.Screen.Y - 13)
        targetLabel.Text = string.format("%s  |  %d HP",
            target.Player.DisplayName, math.floor(target.Humanoid.Health + 0.5))
        targetLabel.TextColor3 = api.Theme.Text
        targetLabel.Visible = true
    end)

    if Config.SilentAim then
        setEnabled(true)
    end

    table.insert(api.Cleanups, function()
        render:Disconnect()
        highlight:Destroy()
        gui:Destroy()
        api.SetSilentAim = nil
    end)
end
