-- UI profile values only. No aim or firing automation is attached.
return function(api, ui)
    local target = ui:CreateSection("COMBAT", 1, "TARGET PROFILE", "LOCAL UI SETTINGS ONLY")
    target:AddToggle("Aim assist preference", "AimAssist", false)
    target:AddToggle("Sticky target preference", "StickyTarget", true)
    target:AddToggle("Team check preference", "TeamCheck", true)
    target:AddToggle("Visible check preference", "VisibleCheck", true)
    target:AddSlider("FOV value", "AimFOV", 30, 300, 120, 1)
    target:AddSlider("Smoothness", "AimSmoothness", 1, 20, 8, 1)
    target:Finish()

    local input = ui:CreateSection("COMBAT", 2, "INPUT PROFILE", "SAVED VALUES / NOT CONNECTED TO GAME INPUT")
    input:AddToggle("Trigger preference", "TriggerAssist", false)
    input:AddSlider("Trigger delay", "TriggerDelay", 0, 500, 60, 1)
    input:AddDropdown("Aim point", "AimPoint", { "Head", "Torso", "Root" }, "Head")
    input:Finish()

    local tools = ui:CreateSection("COMBAT", 2, "PROFILE TOOLS", "CONFIGURATION")
    tools:AddButton("Restore combat defaults", "RESET", function()
        local defaults = { "AimAssist", "StickyTarget", "TeamCheck", "VisibleCheck", "AimFOV", "AimSmoothness", "AimPoint", "TriggerAssist", "TriggerDelay" }
        for _, key in ipairs(defaults) do api.Config[key] = api.Defaults[key] end
        ui:RefreshControls()
        ui:Notify("Combat profile reset", api.Theme.Accent)
    end)
    tools:Finish()
end
