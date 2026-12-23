-- FAST ROB | advanced character and camera controls
return function(api, ui)
    local LocalPlayer = api.Services.LocalPlayer
    local RunService = api.Services.RunService
    local Config = api.Config

    local cameraSaved = nil
    local cameraActive = false
    local cameraTimer = 0

    local spinHumanoid = nil
    local savedAutoRotate = nil
    local spinAngle = 0

    local function getExecutorEnv()
        if type(getgenv) == "function" then
            local ok, env = pcall(getgenv)
            if ok and type(env) == "table" then
                return env
            end
        end
        return _G
    end

    local function checkSilentAimHooks()
        local env = getExecutorEnv()
        local hookMeta = env.hookmetamethod or hookmetamethod
        local getNamecall = env.getnamecallmethod or getnamecallmethod
        return type(hookMeta) == "function" and type(getNamecall) == "function"
    end

    local function restoreCamera()
        if not cameraActive or not cameraSaved then return end
        pcall(function()
            LocalPlayer.CameraMode = cameraSaved.CameraMode
            LocalPlayer.CameraMinZoomDistance = cameraSaved.MinZoom
            LocalPlayer.CameraMaxZoomDistance = cameraSaved.MaxZoom
        end)
        cameraSaved = nil
        cameraActive = false
    end

    local function applyCamera()
        if not cameraActive then
            local ok, snapshot = pcall(function()
                return {
                    CameraMode = LocalPlayer.CameraMode,
                    MinZoom = LocalPlayer.CameraMinZoomDistance,
                    MaxZoom = LocalPlayer.CameraMaxZoomDistance,
                }
            end)
            if not ok then return end
            cameraSaved = snapshot
            cameraActive = true
        end

        local distance = math.clamp(tonumber(Config.ThirdPersonDistance) or 16, 8, 32)
        pcall(function()
            LocalPlayer.CameraMode = Enum.CameraMode.Classic
            LocalPlayer.CameraMinZoomDistance = 5
            LocalPlayer.CameraMaxZoomDistance = distance
        end)
    end

    local function stopSpin()
        if spinHumanoid then
            pcall(function()
                if spinHumanoid.Parent then
                    spinHumanoid.AutoRotate = savedAutoRotate ~= false
                end
            end)
        end
        spinHumanoid = nil
        savedAutoRotate = nil
        spinAngle = 0
    end

    local function updateSpin(dt)
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
            stopSpin()
            return
        end

        if spinHumanoid ~= humanoid then
            stopSpin()
            spinHumanoid = humanoid
            savedAutoRotate = humanoid.AutoRotate
            humanoid.AutoRotate = false
            spinAngle = math.rad(root.Orientation.Y)
        end

        local speed = math.clamp(tonumber(Config.SpinbotSpeed) or 720, 90, 1440)
        spinAngle = (spinAngle + math.rad(speed) * math.max(dt, 0)) % (math.pi * 2)
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, spinAngle, 0)
    end

    api.CheckSilentAimHooks = checkSilentAimHooks

    local render = RunService.RenderStepped:Connect(function(dt)
        if not api.Alive then return end

        if Config.ThirdPersonEnabled then
            cameraTimer = cameraTimer + dt
            if not cameraActive or cameraTimer >= 0.25 then
                cameraTimer = 0
                applyCamera()
            end
        else
            cameraTimer = 0
            restoreCamera()
        end

        if Config.SpinbotEnabled and not ui:IsVisible() then
            updateSpin(dt)
        else
            stopSpin()
        end
    end)

    table.insert(api.Cleanups, function()
        render:Disconnect()
        restoreCamera()
        stopSpin()
        api.CheckSilentAimHooks = nil
    end)
end
