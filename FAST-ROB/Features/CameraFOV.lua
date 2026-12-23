-- FAST ROB | live camera FieldOfView controller
return function(api)
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local Config = api.Config

    local activeCamera
    local originalFOV
    local appliedFOV

    local function restore()
        if activeCamera and originalFOV then
            pcall(function()
                activeCamera.FieldOfView = originalFOV
            end)
        end
        activeCamera = nil
        originalFOV = nil
        appliedFOV = nil
    end

    local function apply()
        local camera = Workspace.CurrentCamera
        if not camera then return end

        if camera ~= activeCamera then
            restore()
            activeCamera = camera
            originalFOV = camera.FieldOfView
            appliedFOV = nil
        end

        local target = math.clamp(tonumber(Config.CameraFOV) or 90, 40, 120)
        if appliedFOV ~= target or math.abs(camera.FieldOfView - target) > 0.05 then
            camera.FieldOfView = target
            appliedFOV = target
        end
    end

    local render = RunService.RenderStepped:Connect(function()
        if not api.Alive then return end
        if Config.CustomFOV then
            apply()
        else
            restore()
        end
    end)

    table.insert(api.Cleanups, function()
        render:Disconnect()
        restore()
    end)
end
