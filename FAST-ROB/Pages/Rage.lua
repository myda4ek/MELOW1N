-- FAST ROB | RAGE controls
return function(api, ui)
    local spin = ui:CreateSection("RAGE", 1, "SPINBOT", "LOCAL CHARACTER ROTATION")
    spin:AddToggle("Enable spinbot", "SpinbotEnabled", false)
    spin:AddSlider("Rotation speed", "SpinbotSpeed", 90, 1440, 720, 30)
    spin:AddButton("Stop and restore rotation", "STOP", function()
        api.Config.SpinbotEnabled = false
        ui:RefreshControls()
        ui:Notify("Spinbot stopped", api.Theme.Accent)
    end)
    spin:Finish()
end
