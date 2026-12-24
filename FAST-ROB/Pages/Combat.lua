-- FAST ROB | aimbot controls
return function(api, ui)
    local target = ui:CreateSection("COMBAT", 1, "AIMBOT", "HOLD YOUR KEY TO TRACK A TARGET")
    target:AddToggle("Enable aimbot", "Aimbot", false)
    target:AddToggle("Sticky target", "StickyTarget", true)
    target:AddToggle("Visible check", "VisibleCheck", true)
    target:AddToggle("FOV circle", "FOVCircle", true)
    target:AddSlider("Aim FOV", "AimFOV", 25, 400, 130, 1)
    target:AddSlider("Smoothness", "AimSmoothness", 0, 100, 35, 1)
    target:AddDropdown("Aim part", "AimPart", { "Head", "HumanoidRootPart", "UpperTorso" }, "Head")
    target:AddKeybind("Aim key", "AimKey")

    local diagnostics = ui:CreateSection("COMBAT", 2, "DIAGNOSTICS", "ROB RUNNER REMOTE CALL LOGGER")
    diagnostics:AddToggle("Remote inspector", "RemoteInspector", false, function(value)
        if api.SetRemoteInspector then
            api.SetRemoteInspector(value)
        end
    end)
    diagnostics:AddButton("Clear remote log counters", "CLEAR", function()
        if api.ClearRemoteInspector then
            api.ClearRemoteInspector()
        end
    end)
    diagnostics:Finish()
    target:Finish()

    local help = ui:CreateSection("COMBAT", 3, "CONTROL", "CAMERA AIMBOT")
    help:AddButton("Reset aim settings", "RESET", function()
        api.Config.Aimbot = false
        api.Config.StickyTarget = api.Defaults.StickyTarget
        api.Config.VisibleCheck = api.Defaults.VisibleCheck
        api.Config.FOVCircle = api.Defaults.FOVCircle
        api.Config.AimFOV = api.Defaults.AimFOV
        api.Config.AimSmoothness = api.Defaults.AimSmoothness
        api.Config.AimPart = api.Defaults.AimPart
        api.Config.AimKey = api.Defaults.AimKey
        ui:RefreshControls()
        ui:Notify("Aimbot settings restored", api.Theme.Accent)
    end)
    help:Finish()
end
