-- FAST ROB | camera FOV override only
return function(api)
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local Config = api.Config

    local activeCamera
    local originalFOV
    local bindName = "FASTROB_CAMERA_FOV"

    local function restoreFOV()
        if activeCamera and originalFOV ~= nil then
            pcall(function()
                activeCamera.FieldOfView = originalFOV
            end)
        end
        activeCamera = nil
        originalFOV = nil
    end

    local function apply()
        if not api.Alive then
            restoreFOV()
            return
        end

        local camera = Workspace.CurrentCamera
        if not Config.CustomFOV or not camera then
            if activeCamera then restoreFOV() end
            return
        end

        if camera ~= activeCamera then
            restoreFOV()
            activeCamera = camera
            local ok, value = pcall(function()
                return camera.FieldOfView
            end)
            if not ok then
                activeCamera = nil
                return
            end
            originalFOV = value
        end

        local target = math.clamp(tonumber(Config.CameraFOV) or 90, 40, 120)
        pcall(function()
            if math.abs(camera.FieldOfView - target) > 0.01 then
                camera.FieldOfView = target
            end
        end)
    end

    local bound = pcall(function()
        RunService:BindToRenderStep(
            bindName,
            Enum.RenderPriority.Last.Value,
            apply
        )
    end)

    local fallback
    if not bound then
        fallback = RunService.RenderStepped:Connect(apply)
    end

    api.RefreshCameraFOV = apply
    api.RestoreCameraFOV = restoreFOV

    table.insert(api.Cleanups, function()
        if bound then
            pcall(function()
                RunService:UnbindFromRenderStep(bindName)
            end)
        end
        if fallback then fallback:Disconnect() end
        restoreFOV()
        api.RefreshCameraFOV = nil
        api.RestoreCameraFOV = nil
    end)
end
