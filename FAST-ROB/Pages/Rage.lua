-- FAST ROB | simple local noclip toggle
-- Client-side CanCollide toggle only; no remote hooks or anti-cheat bypass.
return function(api, ui)
    local LocalPlayer = api.Services.LocalPlayer
    local UIS = api.Services.UserInputService
    local RunService = api.Services.RunService
    local Config = api.Config

    local enabled = Config.Noclip == true
    local currentCharacter
    local originalCollision = {}

    local function restoreCollision()
        for part, wasCollidable in pairs(originalCollision) do
            if part and part.Parent then
                pcall(function()
                    part.CanCollide = wasCollidable
                end)
            end
        end
        table.clear(originalCollision)
    end

    local function setEnabled(value, silent)
        enabled = value == true
        Config.Noclip = enabled

        if not enabled then
            restoreCollision()
            currentCharacter = nil
        end

        ui:RefreshControls()
        if not silent then
            ui:Notify(enabled and "Noclip enabled" or "Noclip disabled",
                enabled and api.Theme.Accent or api.Theme.Muted)
        end
    end

    local rage = ui:CreateSection("RAGE", 1, "NOCLIP", "TOGGLE LOCAL CHARACTER COLLISION")
    rage:AddToggle("Enable noclip", "Noclip", false, function(value)
        setEnabled(value)
    end)
    rage:AddKeybind("Noclip toggle key", "NoclipKey")
    rage:Finish()

    local stepConnection = RunService.Stepped:Connect(function()
        if not api.Alive or not enabled then return end

        local character = LocalPlayer.Character
        if character ~= currentCharacter then
            restoreCollision()
            currentCharacter = character
        end
        if not character then return end

        for _, item in ipairs(character:GetDescendants()) do
            if item:IsA("BasePart") then
                if originalCollision[item] == nil then
                    originalCollision[item] = item.CanCollide
                end
                if item.CanCollide then
                    item.CanCollide = false
                end
            end
        end
    end)

    local inputConnection = UIS.InputBegan:Connect(function(input, processed)
        if not api.Alive or processed or not enabled and ui:IsVisible()
            or ui:IsVisible() or UIS:GetFocusedTextBox() or api.CaptureKeyFor then
            return
        end
        if input.KeyCode == Config.NoclipKey then
            setEnabled(not enabled)
        end
    end)

    if enabled then
        setEnabled(true, true)
    end

    table.insert(api.Cleanups, function()
        enabled = false
        Config.Noclip = false
        stepConnection:Disconnect()
        inputConnection:Disconnect()
        restoreCollision()
        currentCharacter = nil
    end)
end
