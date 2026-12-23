-- FAST ROB | player aim assist
-- Client-side camera assistance for controlled/private test experiences.
return function(api, ui)
    local Players = api.Services.Players
    local UIS = api.Services.UserInputService
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local LocalPlayer = api.Services.LocalPlayer
    local Config = api.Config

    local lockedPlayer
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local ringGui = Instance.new("ScreenGui")
    ringGui.Name = "FASTROB_AIM_FOV"
    ringGui.ResetOnSpawn = false
    ringGui.IgnoreGuiInset = true
    ringGui.DisplayOrder = 997
    ringGui.Parent = playerGui

    local ring = Instance.new("Frame")
    ring.Name = "FOVCircle"
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.Visible = false
    ring.Parent = ringGui
    local ringCorner = Instance.new("UICorner")
    ringCorner.CornerRadius = UDim.new(1, 0)
    ringCorner.Parent = ring
    local ringStroke = Instance.new("UIStroke")
    ringStroke.Color = api.Theme.Accent
    ringStroke.Transparency = 0.18
    ringStroke.Thickness = 1
    ringStroke.Parent = ring

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local function getPart(character)
        local preferred = character and character:FindFirstChild(Config.AimPart or "Head")
        if preferred and preferred:IsA("BasePart") then return preferred end
        local fallback = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head"))
        return fallback and fallback:IsA("BasePart") and fallback or nil
    end

    local function keyHeld()
        if UIS:GetFocusedTextBox() then return false end
        local key = Config.AimKey
        if typeof(key) ~= "EnumItem" then return false end
        if key.EnumType == Enum.UserInputType then
            return UIS:IsMouseButtonPressed(key)
        elseif key.EnumType == Enum.KeyCode then
            return UIS:IsKeyDown(key)
        end
        return false
    end

    local function validPlayer(player)
        if not player or player == LocalPlayer then return nil end
        if Config.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team then return nil end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not humanoid or humanoid.Health <= 0 then return nil end
        return character
    end

    local function isVisible(character, part, camera)
        if not Config.VisibleCheck then return true end
        rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
        local origin = camera.CFrame.Position
        local result = Workspace:Raycast(origin, part.Position - origin, rayParams)
        return not result or result.Instance:IsDescendantOf(character)
    end

    local function getInfo(player, mouse, camera)
        local character = validPlayer(player)
        if not character then return nil end
        local part = getPart(character)
        if not part then return nil end
        local screen, onScreen = camera:WorldToViewportPoint(part.Position)
        if not onScreen then return nil end
        local distance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
        if distance > (tonumber(Config.AimFOV) or 130) then return nil end
        if not isVisible(character, part, camera) then return nil end
        return { Player = player, Part = part, Distance = distance }
    end

    local connection = RunService.RenderStepped:Connect(function(dt)
        if not api.Alive or not Config.AimAssist or ui:IsVisible() then
            lockedPlayer = nil
            ring.Visible = false
            return
        end
        if not keyHeld() then
            lockedPlayer = nil
            local camera = Workspace.CurrentCamera
            if camera then
                local mouse = UIS:GetMouseLocation()
                local fov = math.max(tonumber(Config.AimFOV) or 130, 1)
                ring.Size = UDim2.fromOffset(fov * 2, fov * 2)
                ring.Position = UDim2.fromOffset(mouse.X, mouse.Y)
                ringStroke.Color = api.Theme.Accent
                ring.Visible = Config.FOVCircle ~= false
            else
                ring.Visible = false
            end
            return
        end
        local camera = Workspace.CurrentCamera
        if not camera then return end
        local mouse = UIS:GetMouseLocation()
        local fov = math.max(tonumber(Config.AimFOV) or 130, 1)
        ring.Size = UDim2.fromOffset(fov * 2, fov * 2)
        ring.Position = UDim2.fromOffset(mouse.X, mouse.Y)
        ringStroke.Color = api.Theme.Accent
        ring.Visible = Config.FOVCircle ~= false
        local target = Config.StickyTarget and lockedPlayer and getInfo(lockedPlayer, mouse, camera) or nil
        if not target then
            local bestDistance = math.huge
            for _, player in ipairs(Players:GetPlayers()) do
                local info = getInfo(player, mouse, camera)
                if info and info.Distance < bestDistance then
                    target, bestDistance = info, info.Distance
                end
            end
        end
        if not target then
            lockedPlayer = nil
            return
        end
        lockedPlayer = target.Player
        local origin = camera.CFrame.Position
        local goal = CFrame.lookAt(origin, target.Part.Position)
        local smoothness = math.max(tonumber(Config.AimSmoothness) or 8, 1)
        local alpha = 1 - math.exp(-smoothness * dt)
        camera.CFrame = camera.CFrame:Lerp(goal, alpha)
    end)

    table.insert(api.Cleanups, function()
        connection:Disconnect()
        ringGui:Destroy()
        lockedPlayer = nil
    end)
end
