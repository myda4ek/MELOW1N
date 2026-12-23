-- FAST ROB | spinbot and Silent Aim capability check
return function(api, ui)
    local LocalPlayer = api.Services.LocalPlayer
    local RunService = api.Services.RunService
    local Config = api.Config

    local spinHumanoid
    local savedAutoRotate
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
        if Config.SpinbotEnabled and not ui:IsVisible() then
            updateSpin(dt)
        else
            stopSpin()
        end
    end)

    table.insert(api.Cleanups, function()
        render:Disconnect()
        stopSpin()
        api.CheckSilentAimHooks = nil
    end)
end
