-- FAST ROB | local spinbot with stabilized camera
return function(api, ui)
    local LocalPlayer = api.Services.LocalPlayer
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local Config = api.Config

    local spinHumanoid
    local savedAutoRotate
    local savedCameraRotation
    local spinAngle = 0
    local CAMERA_BIND = "FASTROB_SpinbotCamera"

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
        savedCameraRotation = nil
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

    local render = RunService.RenderStepped:Connect(function(dt)
        if not api.Alive then return end
        if Config.SpinbotEnabled and not ui:IsVisible() then
            updateSpin(dt)
        else
            stopSpin()
        end
    end)

    -- Stabilize camera only while seated; on foot the default camera remains untouched.
    RunService:BindToRenderStep(CAMERA_BIND, Enum.RenderPriority.Camera.Value + 1, function()
        if not api.Alive or not Config.SpinbotEnabled or ui:IsVisible() then
            savedCameraRotation = nil
            return
        end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or not humanoid.SeatPart then
            savedCameraRotation = nil
            return
        end

        local camera = Workspace.CurrentCamera
        if not camera then return end

        -- Capture the current view when entering a seat, then preserve that direction.
        if not savedCameraRotation then
            savedCameraRotation = camera.CFrame.Rotation
        end
        camera.CFrame = CFrame.new(camera.CFrame.Position) * savedCameraRotation
    end)

    table.insert(api.Cleanups, function()
        render:Disconnect()
        pcall(function() RunService:UnbindFromRenderStep(CAMERA_BIND) end)
        stopSpin()
    end)
end
