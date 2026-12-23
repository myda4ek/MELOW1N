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

    local silent = ui:CreateSection("RAGE", 2, "SILENT AIM", "EXECUTOR + GAME WEAPON ADAPTER")
    silent:AddButton("Check Silent Aim compatibility", "CHECK", function()
        local supported = api.CheckSilentAimHooks and api.CheckSilentAimHooks()
        if not supported then
            ui:Notify("Silent Aim unavailable: Xeno needs namecall hooks", api.Theme.Muted)
        else
            ui:Notify("Hooks detected; a game-specific weapon adapter is still required", api.Theme.Accent)
        end
    end)
    silent:Finish()
end
