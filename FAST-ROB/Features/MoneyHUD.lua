-- FAST ROB | local dollar balance HUD
return function(api, ui)
    local Players = api.Services.Players
    local RunService = api.Services.RunService
    local LocalPlayer = api.Services.LocalPlayer
    local U, Theme, Config = api.Utils, api.Theme, api.Config

    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FASTROB_MONEY_HUD"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 996
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = playerGui

    local panel = U.New("Frame", screenGui, {
        Name = "MoneyPanel",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 72),
        Size = UDim2.fromOffset(218, 58),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 2,
    })
    U.Corner(panel, 12)
    U.Gradient(panel, Theme.Panel, Theme.Panel2, 0)
    local outline = U.Stroke(panel, Theme.Accent, 0.28, 1.15)

    local accent = U.New("Frame", panel, {
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.fromOffset(3, 38),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 3,
    })
    U.Corner(accent, 3)

    local icon = U.Label(panel, {
        Position = UDim2.fromOffset(13, 10),
        Size = UDim2.fromOffset(31, 36),
        Text = "$",
        Font = Enum.Font.GothamBlack,
        TextSize = 25,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 3,
    })
    local caption = U.Label(panel, {
        Position = UDim2.fromOffset(52, 8),
        Size = UDim2.new(1, -62, 0, 15),
        Text = "WALLET BALANCE",
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.Muted,
        ZIndex = 3,
    })
    local amountLabel = U.Label(panel, {
        Position = UDim2.fromOffset(51, 22),
        Size = UDim2.new(1, -61, 0, 23),
        Text = "$ --",
        Font = Enum.Font.GothamBlack,
        TextSize = 17,
        TextColor3 = Theme.Text,
        ZIndex = 3,
    })
    local sourceLabel = U.Label(panel, {
        Position = UDim2.new(1, -9, 1, -10),
        AnchorPoint = Vector2.new(1, 1),
        Size = UDim2.fromOffset(100, 9),
        Text = "SCANNING",
        Font = Enum.Font.Code,
        TextSize = 7,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 3,
    })

    local function parseAmount(value)
        if type(value) == "number" then
            if value == value and value ~= math.huge and value ~= -math.huge then
                return value
            end
            return nil
        end
        if type(value) ~= "string" then return nil end
        local numeric = value:match("%-?%d[%d,]*%.?%d*")
        if not numeric then return nil end
        numeric = numeric:gsub(",", "")
        return tonumber(numeric)
    end

    local function nameScore(name)
        local key = string.lower(tostring(name)):gsub("[^%w]", "")
        if key == "money" or key == "cash" or key == "dollars"
            or key == "wallet" or key == "balance" or key == "currency" then
            return 110
        end
        if key:find("money", 1, true) or key:find("cash", 1, true)
            or key:find("dollar", 1, true) or key:find("wallet", 1, true)
            or key:find("balance", 1, true) or key:find("currency", 1, true) then
            return 92
        end
        return 0
    end

    local function formatMoney(value)
        local negative = value < 0
        local absolute = math.abs(value)
        local whole = tostring(math.floor(absolute))
        local grouped
        repeat
            local changed
            grouped, changed = whole:gsub("^(%d+)(%d%d%d)", "%1,%2")
            whole = grouped
        until changed == 0

        local decimals = absolute - math.floor(absolute)
        local formatted = whole
        if decimals >= 0.005 then
            formatted = formatted .. string.format(".%02d", math.floor(decimals * 100 + 0.5))
        end
        return (negative and "-$" or "$") .. formatted
    end

    local function findMoney()
        local best
        local function consider(value, name, score, source)
            local amount = parseAmount(value)
            if amount == nil then return end
            if not best or score > best.Score then
                best = { Amount = amount, Score = score, Source = source }
            end
        end

        local function scanAttributes(instance, source)
            local ok, attributes = pcall(function() return instance:GetAttributes() end)
            if not ok or type(attributes) ~= "table" then return end
            for name, value in pairs(attributes) do
                local score = nameScore(name)
                if score > 0 then consider(value, name, score + 4, source) end
            end
        end

        local function scanValueObjects(root, source)
            for _, item in ipairs(root:GetDescendants()) do
                if item:IsA("IntValue") or item:IsA("NumberValue") or item:IsA("StringValue") then
                    local score = nameScore(item.Name)
                    if score > 0 then
                        consider(item.Value, item.Name, score, source)
                    end
                end
            end
        end

        scanAttributes(LocalPlayer, "PLAYER ATTRIBUTE")
        if LocalPlayer.Character then
            scanAttributes(LocalPlayer.Character, "CHARACTER ATTRIBUTE")
        end

        local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            scanValueObjects(leaderstats, "LEADERSTATS")
        end
        scanValueObjects(LocalPlayer, "PLAYER VALUES")

        for _, item in ipairs(playerGui:GetDescendants()) do
            if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
                local labelText = tostring(item.Text or "")
                local parsed = parseAmount(labelText)
                if parsed ~= nil then
                    local lowerText = string.lower(labelText)
                    local path = ""
                    pcall(function() path = string.lower(item:GetFullName()) end)
                    local score = 0
                    if labelText:find("$", 1, true) then score = 72 end
                    if lowerText:find("cash", 1, true) or lowerText:find("money", 1, true)
                        or lowerText:find("dollar", 1, true) then
                        score = score + 22
                    end
                    if path:find("inventory", 1, true) or path:find("wallet", 1, true)
                        or path:find("money", 1, true) or path:find("cash", 1, true) then
                        score = score + 18
                    end
                    if score > 0 then
                        consider(parsed, item.Name, score, "GAME INTERFACE")
                    end
                end
            end
        end

        return best
    end

    local enabled = Config.MoneyHUD == true
    local function updateDisplay()
        local result = findMoney()
        if result then
            amountLabel.Text = formatMoney(result.Amount)
            sourceLabel.Text = result.Source
            sourceLabel.TextColor3 = Theme.Accent
            amountLabel.TextColor3 = Theme.Text
            return true
        end
        amountLabel.Text = "$ --"
        sourceLabel.Text = "SOURCE NOT FOUND"
        sourceLabel.TextColor3 = Theme.Muted
        amountLabel.TextColor3 = Theme.Muted
        return false
    end

    local function setEnabled(value)
        enabled = value == true
        Config.MoneyHUD = enabled
        panel.Visible = enabled
        if enabled then updateDisplay() end
    end

    api.SetMoneyHUD = setEnabled
    api.RefreshMoneyHUD = function()
        local found = updateDisplay()
        if found then
            ui:Notify("Dollar balance source found", Theme.Accent)
        else
            ui:Notify("Money source not found in game UI", Theme.Muted)
        end
        return found
    end

    Theme:Subscribe(function()
        panel.BackgroundColor3 = Theme.Panel
        outline.Color = Theme.Accent
        accent.BackgroundColor3 = Theme.Accent
        icon.TextColor3 = Theme.Accent
        caption.TextColor3 = Theme.Muted
        if enabled then updateDisplay() end
    end)

    local elapsed = 1
    local render = RunService.RenderStepped:Connect(function(dt)
        if not api.Alive or not enabled then return end
        elapsed = elapsed + dt
        if elapsed >= 0.75 then
            elapsed = 0
            updateDisplay()
        end
    end)

    setEnabled(enabled)
    table.insert(api.Cleanups, function()
        render:Disconnect()
        screenGui:Destroy()
        api.SetMoneyHUD = nil
        api.RefreshMoneyHUD = nil
    end)
end
