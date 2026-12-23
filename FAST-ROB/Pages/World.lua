-- Camera FOV plus saved environment and movement preferences.
return function(api, ui)
    local world = ui:CreateSection("WORLD", 1, "CAMERA & ENVIRONMENT", "LIVE CAMERA FOV / SAVED ENVIRONMENT PRESETS")
    world:AddToggle("Enable custom camera FOV", "CustomFOV", false, function()
        if api.RefreshCameraFOV then api.RefreshCameraFOV() end
    end)
    world:AddSlider("Camera FOV", "CameraFOV", 40, 120, 90, 1, function()
        if api.RefreshCameraFOV then api.RefreshCameraFOV() end
    end)
    world:AddButton("Apply camera FOV now", "APPLY", function()
        if api.RefreshCameraFOV then
            api.RefreshCameraFOV()
            ui:Notify("Camera FOV applied: " .. tostring(api.Config.CameraFOV), api.Theme.Accent)
        else
            ui:Notify("Camera FOV module is not ready", api.Theme.Muted)
        end
    end)
    world:AddToggle("Fullbright preference", "Fullbright", false)
    world:AddToggle("Remove fog preference", "RemoveFog", false)
    world:Finish()

    local movement = ui:CreateSection("WORLD", 2, "MOVEMENT PRESET", "SAVED VALUES ONLY")
    movement:AddToggle("Custom speed preference", "CustomSpeed", false)
    movement:AddSlider("Walk speed value", "WalkSpeed", 16, 150, 32, 1)
    movement:AddToggle("Custom jump preference", "CustomJump", false)
    movement:AddSlider("Jump power value", "JumpPower", 50, 250, 80, 1)
    movement:Finish()
end
