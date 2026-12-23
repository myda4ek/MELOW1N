-- FAST ROB | aim assist controls
return function(api, ui)
    local target = ui:CreateSection("COMBAT", 1, "AIM ASSIST", "HOLD YOUR KEY TO TRACK A TARGET")
    target:AddToggle("Enable aim assist", "AimAssist", false)
    target:AddToggle("Sticky target", "StickyTarget", true)
    target:AddToggle("Team check", "TeamCheck", true)
    target:AddToggle("Visible check", "VisibleCheck", true)
    target:AddToggle("FOV circle", "FOVCircle", true)
    target:AddSlider("Aim FOV", "AimFOV", 25, 400, 130, 1)
    target:AddSlider("Smoothness", "AimSmoothness", 1, 30, 8, 1)
    target:AddDropdown("Aim part", "AimPart", { "Head", "HumanoidRootPart", "UpperTorso" }, "Head")
    target:AddKeybind("Aim key", "AimKey")
    target:Finish()

    local help = ui:CreateSection("COMBAT", 2, "CONTROL", "CAMERA ASSIST")
    help:AddButton("Reset aim settings", "RESET", function()
        api.Config.AimAssist = false
        api.Config.StickyTarget = api.Defaults.StickyTarget
        api.Config.TeamCheck = api.Defaults.TeamCheck
        api.Config.VisibleCheck = api.Defaults.VisibleCheck
        api.Config.FOVCircle = api.Defaults.FOVCircle
        api.Config.AimFOV = api.Defaults.AimFOV
        api.Config.AimSmoothness = api.Defaults.AimSmoothness
        api.Config.AimPart = api.Defaults.AimPart
        api.Config.AimKey = api.Defaults.AimKey
        ui:RefreshControls()
        ui:Notify("Aim settings restored", api.Theme.Accent)
    end)
    help:Finish()
end
