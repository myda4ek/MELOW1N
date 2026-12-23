-- FAST ROB | config profiles and automatic last-state saving
return function(api, ui)
    local store = api.ConfigStore
    local configName = store.SelectedName or "default"

    local profiles = ui:CreateSection("CONFIG", 1, "CONFIGURATION FILES", "SAVE / LOAD NAMED PROFILES")
    local configNameInput = profiles:AddTextbox("Config name", configName, "e.g. legit, rage, default", function(value)
        configName = value
    end)
    profiles:AddButton("Save current config", "SAVE", function()
        local ok, mode = store:SaveNamed(api.Config, configNameInput.Text)
        if ok then
            ui:Notify("Config saved: " .. tostring(store.SelectedName) .. (mode == "FILE" and "  /  DISK" or "  /  SESSION"), api.Theme.Accent)
        else
            ui:Notify(tostring(mode), api.Theme.Muted)
        end
    end)
    profiles:AddButton("Load config", "LOAD", function()
        local ok, result = store:LoadNamed(api.Config, api.Defaults, configNameInput.Text)
        if ok then
            if api.Theme.SetAccent then api.Theme:SetAccent(api.Config.AccentName) end
            ui:SetScale(api.Config.UIScale)
            ui:SetCrosshairEnabled(api.Config.CrosshairEnabled)
            ui:SetWatermarkEnabled(api.Config.WatermarkEnabled)
            ui:RefreshControls()
            if api.RefreshCameraFOV then api.RefreshCameraFOV() end
            ui:Notify("Config loaded: " .. tostring(configNameInput.Text), api.Theme.Accent)
        else
            ui:Notify(tostring(result), api.Theme.Muted)
        end
    end)
    profiles:AddButton("Delete named config", "DELETE", function()
        local ok, mode = store:DeleteNamed(configNameInput.Text)
        ui:Notify(ok and ("Deleted: " .. tostring(configNameInput.Text)) or tostring(mode), api.Theme.Muted)
    end)
    profiles:Finish()

    local automatic = ui:CreateSection("CONFIG", 2, "AUTOMATIC SAVE", "LAST SETTINGS RESTORE ON NEXT START")
    automatic:AddButton("Save last settings now", "SAVE", function()
        local ok, mode = store:SaveLast(api.Config)
        ui:Notify(ok and ("Last settings saved  /  " .. mode) or "Could not save settings", api.Theme.Accent)
    end)
    automatic:AddButton("Load last settings", "LOAD", function()
        local ok = store:LoadLast(api.Config, api.Defaults)
        if ok then
            if api.Theme.SetAccent then api.Theme:SetAccent(api.Config.AccentName) end
            ui:SetScale(api.Config.UIScale)
            ui:SetCrosshairEnabled(api.Config.CrosshairEnabled)
            ui:SetWatermarkEnabled(api.Config.WatermarkEnabled)
            ui:RefreshControls()
            if api.RefreshCameraFOV then api.RefreshCameraFOV() end
            ui:Notify("Last settings restored", api.Theme.Accent)
        else
            ui:Notify("No previous settings found", api.Theme.Muted)
        end
    end)
    automatic:AddButton("Reset all settings", "RESET", function()
        ui:ResetDefaults()
        store:SaveLast(api.Config)
        ui:Notify("Defaults restored and saved", api.Theme.Accent)
    end)
    automatic:Finish()
end
