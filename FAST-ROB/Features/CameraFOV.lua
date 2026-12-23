-- FAST ROB | camera FOV override
-- Runs immediately after the default Roblox camera update so game camera scripts
-- cannot overwrite the selected FOV later in the same frame.
return function(api)
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local Config = api.Config

    local activeCamera
    local originalFOV
    local isApplied = false
    local bindName = "FASTROB_CUSTOM_CAMERA_FOV"

    local function restore()
        if activeCamera and originalFOV then
            pcall(function()
                activeCamera.FieldOfView = originalFOV
            end)
        end
        activeCamera = nil
        originalFOV = nil
        isApplied = false
    end

    local function apply()
        if not api.Alive or not Config.CustomFOV then
            if isApplied then restore() end
            return
        end

        local camera = Workspace.CurrentCamera
        if not camera then return end

        if camera ~= activeCamera then
            restore()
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
        local ok = pcall(function()
            if math.abs(camera.FieldOfView - target) > 0.01 then
                camera.FieldOfView = target
            end
        end)
        isApplied = ok
    end

    local bound = pcall(function()
        RunService:BindToRenderStep(
            bindName,
            Enum.RenderPriority.Camera.Value + 1,
            apply
        )
    end)

    local fallback
    if not bound then
        fallback = RunService.RenderStepped:Connect(apply)
    end

    api.RefreshCameraFOV = apply
    api.RestoreCameraFOV = restore

    table.insert(api.Cleanups, function()
        if bound then
            pcall(function()
                RunService:UnbindFromRenderStep(bindName)
            end)
        end
        if fallback then fallback:Disconnect() end
        restore()
        api.RefreshCameraFOV = nil
        api.RestoreCameraFOV = nil
    end)
end
