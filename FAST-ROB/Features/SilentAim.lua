-- FAST ROB | Raycast-based Silent Aim for controlled test experiences
return function(api, ui)
    local Players = api.Services.Players
    local UIS = api.Services.UserInputService
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local LocalPlayer = api.Services.LocalPlayer
    local Config = api.Config
    local env = _G

    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then env = value end
    end

    local state = env.FASTROB_SILENT_AIM
    if type(state) ~= "table" then
        state = { Installed = false, Active = false, Bypass = false }
        env.FASTROB_SILENT_AIM = state
    end
    state.Active = false
    state.Api = api
    state.Ui = ui
    state.Bypass = false
    -- The __namecall hook survives script reloads, so always read the
    -- current Config table instead of the table captured by the first load.
    state.GetConfig = function()
        return state.Api and state.Api.Config or Config
    end

    local function getGuiParent()
        if type(gethui) == "function" then
            local ok, parent = pcall(gethui)
            if ok and parent then return parent end
        end
        local ok, core = pcall(function() return game:GetService("CoreGui") end)
        if ok and core then return core end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    local ringGui = Instance.new("ScreenGui")
    ringGui.Name = "FASTROB_SILENT_FOV"
    ringGui.ResetOnSpawn = false
    ringGui.IgnoreGuiInset = true
    ringGui.DisplayOrder = 1001
    ringGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ringGui.Parent = getGuiParent()

    local ring = Instance.new("Frame")
    ring.Name = "SilentFOV"
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.Visible = false
    ring.Parent = ringGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = ring
    local stroke = Instance.new("UIStroke")
    stroke.Color = api.Theme.Accent
    stroke.Transparency = 0.16
    stroke.Thickness = 1
    stroke.Parent = ring

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local function getTarget(origin)
        local activeConfig = state.GetConfig and state.GetConfig() or Config
        local camera = Workspace.CurrentCamera
        if not camera then return nil end
        local mouse = UIS:GetMouseLocation()
        local fov = tonumber(activeConfig.SilentAimFOV) or 130
        local priority = activeConfig.SilentAimPriority or "Closest to Crosshair"
        local localCharacter = LocalPlayer.Character
        local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
        local best, bestScore = nil, math.huge

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local part = character and character:FindFirstChild(activeConfig.SilentAimPart or "Head")
                if humanoid and humanoid.Health > 0 and part and part:IsA("BasePart") then
                    local screen, onScreen = camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local screenDistance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
                        if screenDistance <= fov then
                            local visible = true
                            if activeConfig.SilentAimWallCheck then
                                rayParams.FilterDescendantsInstances = { localCharacter }
                                state.Bypass = true
                                local checkOrigin = origin or camera.CFrame.Position
                                local ok, result = pcall(function()
                                    return Workspace:Raycast(checkOrigin, part.Position - checkOrigin, rayParams)
                                end)
                                state.Bypass = false
                                visible = ok and (not result or result.Instance:IsDescendantOf(character))
                            end
                            if visible then
                                local score
                                if priority == "Lowest Health" then
                                    score = humanoid.Health
                                elseif priority == "Closest Distance" then
                                    score = localRoot and (part.Position - localRoot.Position).Magnitude
                                        or (part.Position - camera.CFrame.Position).Magnitude
                                else
                                    score = screenDistance
                                end
                                if score < bestScore then
                                    best, bestScore = part, score
                                end
                            end
                        end
                    end
                end
            end
        end
        return best
    end

    local function getExecutorFunction(name)
        local value = env[name]
        if type(value) ~= "function" then value = _G[name] end
        return type(value) == "function" and value or nil
    end

    local function install()
        if state.Installed then
            state.Active = true
            return true
        end

        local hook = getExecutorFunction("hookmetamethod")
        local getMethod = getExecutorFunction("getnamecallmethod")
        if not hook or not getMethod then
            ui:Notify("Silent Aim unavailable: Raycast hook API missing", api.Theme.Muted)
            return false
        end

        local newClosure = getExecutorFunction("newcclosure") or function(callback) return callback end
        local pack = table.pack or function(...) return { n = select("#", ...), ... } end
        local unpackValues = table.unpack or unpack

        local callback = newClosure(function(object, ...)
            local method
            local okMethod, methodValue = pcall(getMethod)
            if okMethod then method = methodValue end

            local activeConfig = state.GetConfig and state.GetConfig() or Config
            if state.Active and not state.Bypass and state.Api and state.Api.Alive
                and method == "Raycast" and object == Workspace
                and activeConfig.SilentAim and state.Ui and not state.Ui:IsVisible() then
                local args = pack(...)
                local origin, direction = args[1], args[2]
                if typeof(origin) == "Vector3" and typeof(direction) == "Vector3"
                    and direction.Magnitude > 0 then
                    local camera = Workspace.CurrentCamera
                    local aligned = camera and direction.Unit:Dot(camera.CFrame.LookVector) > 0.55
                    if aligned then
                        local target = getTarget(origin)
                        if target then
                            args[2] = (target.Position - origin).Unit * direction.Magnitude
                            return state.OldNamecall(object, unpackValues(args, 1, args.n))
                        end
                    end
                end
            end

            return state.OldNamecall(object, ...)
        end)

        local ok, previous = pcall(function()
            return hook(game, "__namecall", callback)
        end)
        if not ok or type(previous) ~= "function" then
            ui:Notify("Silent Aim hook failed: " .. tostring(previous), api.Theme.Muted)
            return false
        end

        state.OldNamecall = previous
        state.Installed = true
        state.Active = true
        return true
    end

    api.SetSilentAim = function(enabled)
        if enabled then
            local ok = install()
            Config.SilentAim = true
            if ok then
                ui:Notify("Silent Aim enabled", api.Theme.Accent)
            else
                ui:Notify("FOV preview enabled; Raycast hook unavailable", api.Theme.Muted)
            end
            return ok
        end
        state.Active = false
        Config.SilentAim = false
        ui:Notify("Silent Aim disabled", api.Theme.Muted)
        return true
    end

    local render = RunService.RenderStepped:Connect(function()
        if not api.Alive or not Config.SilentAim then
            ring.Visible = false
            return
        end
        local camera = Workspace.CurrentCamera
        if not camera then ring.Visible = false return end
        local mouse = UIS:GetMouseLocation()
        local fov = math.max(tonumber(Config.SilentAimFOV) or 130, 1)
        ring.Size = UDim2.fromOffset(fov * 2, fov * 2)
        ring.Position = UDim2.fromOffset(mouse.X, mouse.Y)
        stroke.Color = api.Theme.Accent
        ring.Visible = Config.SilentAimShowFOV ~= false
    end)

    if Config.SilentAim then api.SetSilentAim(true) end

    table.insert(api.Cleanups, function()
        state.Active = false
        state.Api = nil
        state.Ui = nil
        state.Bypass = false
        render:Disconnect()
        ringGui:Destroy()
        api.SetSilentAim = nil
    end)
end
