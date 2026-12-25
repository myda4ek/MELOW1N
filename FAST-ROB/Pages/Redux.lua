-- FAST ROB | Redux visual styles
return function(api, ui)
    local function apply()
        if api.ApplyRedux then api.ApplyRedux() end
    end

    local styles = ui:CreateSection("REDUX", 1, "REDUX VISUALS", "CLIENT-SIDE COLOR GRADING")
    styles:AddToggle("Enable Redux", "ReduxEnabled", false, apply)
    styles:AddDropdown("Visual style", "ReduxPreset",
        {"Clean", "Vibrant", "Cinematic", "Noir", "Frost", "Sunset"},
        "Clean", apply)
    styles:AddSlider("Effect strength", "ReduxIntensity", 0, 100, 65, 5, apply)
    styles:Finish()

    local effects = ui:CreateSection("REDUX", 2, "EXTRA EFFECTS", "BLOOM AND LIGHT")
    effects:AddToggle("Soft bloom", "ReduxBloom", true, apply)
    effects:AddToggle("Sun rays", "ReduxSunRays", false, apply)
    effects:AddButton("Reset Redux", "RESET", function()
        local cfg = api.Config
        for _, key in ipairs({
            "ReduxEnabled", "ReduxPreset", "ReduxIntensity", "ReduxBloom", "ReduxSunRays"
        }) do
            cfg[key] = api.Defaults[key]
        end
        apply()
        ui:RefreshControls()
        ui:Notify("Redux appearance reset", api.Theme.Accent)
    end)
    effects:Finish()

    local boost = ui:CreateSection("REDUX", 1, "FPS BOOST", "REVERSIBLE GRAPHICS OPTIMIZATION")
    local function optimise()
        if api.ApplyFPSBoost then api.ApplyFPSBoost() end
    end
    boost:AddToggle("Enable FPS Boost", "FPSBoost", false, optimise)
    boost:AddDropdown("Boost mode", "FPSBoostPreset",
        {"Light", "Balanced", "Maximum"}, "Balanced", optimise)
    boost:AddButton("Restore game graphics", "RESTORE", function()
        api.Config.FPSBoost = false
        optimise()
        ui:RefreshControls()
        ui:Notify("Original graphics restored", api.Theme.Accent)
    end)
    boost:Finish()
end
