-- FAST ROB | camera FOV and third-person distance
return function(api)
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local Player = api.Services.LocalPlayer
    local Config = api.Config

    local activeCamera
    local originalFOV
    local savedZoomMin
    local savedZoomMax
    local savedCameraMode
    local zoomCaptured = false
    local bindName = "FASTROB_CAMERA_CONTROLS"

    local function restoreFOV()
        if activeCamera and originalFOV ~= nil then
            pcall(function()
                activeCamera.FieldOfView = originalFOV
            end)
        end
        activeCamera = nil
        originalFOV = nil
    end

    local function restoreZoom()
        if not zoomCaptured then return end
        pcall(function()
            Player.CameraMinZoomDistance = savedZoomMin
            Player.CameraMaxZoomDistance = savedZoomMax
            Player.CameraMode = savedCameraMode
        end)
        savedZoomMin = nil
        savedZoomMax = nil
        savedCameraMode = nil
        zoomCaptured = false
    end

    local function applyFOV()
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

    local function applyZoom()
        if not Config.ThirdPersonZoom then
            restoreZoom()
            return
        end

        if not zoomCaptured then
            local ok = pcall(function()
                savedZoomMin = Player.CameraMinZoomDistance
                savedZoomMax = Player.CameraMaxZoomDistance
                savedCameraMode = Player.CameraMode
            end)
            if not ok then return end
            zoomCaptured = true
        end

        local distance = math.clamp(tonumber(Config.ThirdPersonDistance) or 12, 5, 30)
        pcall(function()
            Player.CameraMode = Enum.CameraMode.Classic
            Player.CameraMinZoomDistance = distance
            Player.CameraMaxZoomDistance = distance
        end)
    end

    local function apply()
        if not api.Alive then
            restoreFOV()
            restoreZoom()
            return
        end
        applyFOV()
        applyZoom()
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
    api.RestoreCameraFOV = function()
        restoreFOV()
        restoreZoom()
    end

    table.insert(api.Cleanups, function()
        if bound then
            pcall(function()
                RunService:UnbindFromRenderStep(bindName)
            end)
        end
        if fallback then fallback:Disconnect() end
        restoreFOV()
        restoreZoom()
        api.RefreshCameraFOV = nil
        api.RestoreCameraFOV = nil
    end)
end
