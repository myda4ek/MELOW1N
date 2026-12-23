-- FAST ROB | player ESP, chams and local HUD
return function(api, ui)
    local esp = ui:CreateSection("VISUALS", 1, "PLAYER ESP", "CLIENT-SIDE PLAYER VISUALS")
    esp:AddToggle("Enable player ESP", "PlayerESP", false)
    esp:AddToggle("Team filter (ESP)", "ESPTeamCheck", true)
    esp:AddToggle("Bounding boxes", "Boxes", true)
    esp:AddToggle("Player names", "Names", true)
    esp:AddToggle("Player dollar amount", "PlayerMoneyESP", true)
    esp:AddToggle("Distance", "Distance", true)
    esp:AddToggle("Health bar", "HealthBar", true)
    esp:AddToggle("Chams / through-wall highlight", "Chams", false)
    esp:AddSlider("Max distance", "MaxDistance", 100, 5000, 1500, 50)
    esp:Finish()

    local hud = ui:CreateSection("VISUALS", 2, "SCREEN HUD", "LOCAL DISPLAY ELEMENTS")
    hud:AddToggle("Center crosshair", "CrosshairEnabled", true, function(value)
        ui:SetCrosshairEnabled(value)
    end)
    hud:AddSlider("Crosshair length", "CrosshairLength", 2, 24, 8, 1, function()
        ui:SetCrosshairEnabled(api.Config.CrosshairEnabled)
    end)
    hud:AddSlider("Crosshair gap", "CrosshairGap", 0, 24, 5, 1, function()
        ui:SetCrosshairEnabled(api.Config.CrosshairEnabled)
    end)
    hud:AddToggle("Watermark", "WatermarkEnabled", true, function(value)
        ui:SetWatermarkEnabled(value)
    end)
    hud:Finish()

    local wallet = ui:CreateSection("VISUALS", 1, "WALLET DISPLAY", "YOUR IN-GAME DOLLAR BALANCE")
    wallet:AddToggle("Dollar counter", "MoneyHUD", false, function(value)
        if api.SetMoneyHUD then api.SetMoneyHUD(value) end
    end)
    wallet:AddButton("Rescan money source", "SCAN", function()
        if api.RefreshMoneyHUD then
            api.RefreshMoneyHUD()
        else
            ui:Notify("Money HUD is not ready", api.Theme.Muted)
        end
    end)
    wallet:Finish()

    local preview = ui:CreateSection("VISUALS", 2, "PREVIEW", "LOCAL HUD")
    preview:AddButton("Show crosshair", "SHOW", function()
        api.Config.CrosshairEnabled = true
        ui:SetCrosshairEnabled(true)
        ui:RefreshControls()
    end)
    preview:AddButton("Hide crosshair", "HIDE", function()
        api.Config.CrosshairEnabled = false
        ui:SetCrosshairEnabled(false)
        ui:RefreshControls()
    end)
    preview:Finish()
end
