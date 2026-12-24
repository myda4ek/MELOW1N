-- FAST ROB | player ESP and highlight overlay
-- Client-side visualization for controlled/private test experiences.
return function(api, ui)
    local Players = api.Services.Players
    local RunService = api.Services.RunService
    local Workspace = api.Services.Workspace
    local LocalPlayer = api.Services.LocalPlayer
    local Config, Theme = api.Config, api.Theme
    local nunitoBold = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
    local nunitoMedium = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)

    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FASTROB_PLAYER_ESP"
    screenGui.ResetOnSpawn = false
    -- Keep the ESP canvas aligned with WorldToViewportPoint's viewport origin.
    screenGui.IgnoreGuiInset = true
    pcall(function()
        screenGui.ScreenInsets = Enum.ScreenInsets.None
        screenGui.ClipToDeviceSafeArea = false
    end)
    screenGui.DisplayOrder = 998
    screenGui.Parent = playerGui

    local tracked = {}
    local function makeDrawing()
        local box = Instance.new("Frame")
        box.Name = "Box"
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Visible = false
        box.Parent = screenGui
        local stroke = Instance.new("UIStroke")
        stroke.Color = Theme.Accent
        stroke.Thickness = 1.4
        stroke.Parent = box

        local name = Instance.new("TextLabel")
        name.Name = "Name"
        name.BackgroundTransparency = 1
        name.FontFace = nunitoBold
        name.TextSize = 11
        name.TextColor3 = Theme.Text
        name.TextStrokeTransparency = 0.35
        name.TextXAlignment = Enum.TextXAlignment.Center
        name.Visible = false
        name.Parent = screenGui

        local money = Instance.new("TextLabel")
        money.Name = "Money"
        money.BackgroundTransparency = 1
        money.FontFace = nunitoBold
        money.TextSize = 10
        money.TextColor3 = Theme.Good
        money.TextStrokeTransparency = 0.35
        money.TextXAlignment = Enum.TextXAlignment.Center
        money.Visible = false
        money.Parent = screenGui

        local distance = Instance.new("TextLabel")
        distance.Name = "Distance"
        distance.BackgroundTransparency = 1
        distance.FontFace = nunitoMedium
        distance.TextSize = 10
        distance.TextColor3 = Theme.Soft
        distance.TextStrokeTransparency = 0.35
        distance.TextXAlignment = Enum.TextXAlignment.Center
        distance.Visible = false
        distance.Parent = screenGui

        local healthBack = Instance.new("Frame")
        healthBack.Name = "HealthBack"
        healthBack.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
        healthBack.BorderSizePixel = 0
        healthBack.Visible = false
        healthBack.Parent = screenGui
        local healthFill = Instance.new("Frame")
        healthFill.Name = "HealthFill"
        healthFill.AnchorPoint = Vector2.new(0, 1)
        healthFill.Position = UDim2.fromScale(0, 1)
        healthFill.Size = UDim2.fromScale(1, 1)
        healthFill.BackgroundColor3 = Theme.Good
        healthFill.BorderSizePixel = 0
        healthFill.Parent = healthBack

        local highlight = Instance.new("Highlight")
        highlight.Name = "FASTROB_CHAMS"
        highlight.Enabled = false
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillTransparency = 0.78
        highlight.OutlineTransparency = 0.08
        highlight.FillColor = Theme.Accent
        highlight.OutlineColor = Theme.Accent
        highlight.Parent = Workspace

        return {
            Box = box, Stroke = stroke, Name = name, Money = money, Distance = distance,
            HealthBack = healthBack, HealthFill = healthFill, Highlight = highlight,
            MoneyRefreshAt = 0, MoneyValue = nil,
        }
    end

    local function hide(data)
        data.Box.Visible = false
        data.Name.Visible = false
        data.Money.Visible = false
        data.Distance.Visible = false
        data.HealthBack.Visible = false
        data.Highlight.Enabled = false
    end

    local function remove(player)
        local data = tracked[player]
        if not data then return end
        for _, item in pairs(data) do
            if typeof(item) == "Instance" then item:Destroy() end
        end
        tracked[player] = nil
    end

    local function bounds(character, camera)
        local ok, cf, size = pcall(function()
            return character:GetBoundingBox()
        end)
        if not ok or not cf or not size then return nil end

        local half = size * 0.5
        local minX, minY = math.huge, math.huge
        local maxX, maxY = -math.huge, -math.huge
        local frontCorners = 0

        for x = -1, 1, 2 do
            for y = -1, 1, 2 do
                for z = -1, 1, 2 do
                    local worldPoint = cf:PointToWorldSpace(Vector3.new(
                        half.X * x,
                        half.Y * y,
                        half.Z * z
                    ))
                    local point = camera:WorldToViewportPoint(worldPoint)
                    if point.Z > 0 then
                        frontCorners = frontCorners + 1
                        minX = math.min(minX, point.X)
                        minY = math.min(minY, point.Y)
                        maxX = math.max(maxX, point.X)
                        maxY = math.max(maxY, point.Y)
                    end
                end
            end
        end

        if frontCorners == 0 then return nil end
        local width = maxX - minX
        local height = maxY - minY
        if width < 2 or height < 2 then return nil end
        return minX, minY, width, height
    end

    local function parseMoney(value)
        if type(value) == "number" then
            if value == value and value ~= math.huge and value ~= -math.huge then
                return value
            end
            return nil
        end
        if type(value) ~= "string" then return nil end

        local normalized = string.lower(value)
            :gsub(",", "")
            :gsub("%$", "")
            :gsub("%s+", "")
            :gsub("usd$", "")
        local numeric, suffix = normalized:match("^([+-]?%d+%.?%d*)([kmb]?)$")
        local amount = numeric and tonumber(numeric)
        if not amount then return nil end

        local multiplier = 1
        if suffix == "k" then multiplier = 1000
        elseif suffix == "m" then multiplier = 1000000
        elseif suffix == "b" then multiplier = 1000000000 end
        return amount * multiplier
    end

    local function normalizeMoneyKey(name)
        return string.lower(tostring(name)):gsub("[^%w]", "")
    end

    local function moneyNameScore(name)
        local key = normalizeMoneyKey(name)
        local exact = {
            cash = 120,
            money = 110,
            dollars = 110,
            wallet = 100,
            inventorycash = 130,
            inventorymoney = 130,
            inventorydollars = 130,
            carriedcash = 130,
            carriedmoney = 130,
            carrieddollars = 130,
            cashinbag = 125,
            moneyinbag = 125,
            dollarsinbag = 125,
        }
        return exact[key] or 0
    end

    local function isInventoryData(instance, player)
        local current = instance
        while current and current ~= player do
            local key = normalizeMoneyKey(current.Name)
            if key:find("inventory", 1, true)
                or key == "cashbag"
                or key == "moneybag"
                or key == "carrieditems" then
                return true
            end
            current = current.Parent
        end
        return false
    end

    local function formatMoney(value)
        local negative = value < 0
        local whole = tostring(math.floor(math.abs(value) + 0.5))
        local reversed = whole:reverse():gsub("(%d%d%d)", "%1,")
        whole = reversed:reverse():gsub("^,", "")
        return (negative and "-$" or "$") .. whole
    end

    local function findPlayerMoney(player)
        local bestAmount, bestScore
        local ambiguous = false

        local function consider(value, name)
            local score = moneyNameScore(name)
            if score <= 0 then return end
            local amount = parseMoney(value)
            if amount == nil then return end

            if not bestScore or score > bestScore then
                bestAmount, bestScore, ambiguous = amount, score, false
            elseif score == bestScore and amount ~= bestAmount then
                ambiguous = true
            end
        end

        -- Direct player attributes are accepted only when explicitly named
        -- as carried/inventory money, never generic Cash or leaderstats.
        local attrOk, playerAttributes = pcall(function()
            return player:GetAttributes()
        end)
        if attrOk and type(playerAttributes) == "table" then
            for name, value in pairs(playerAttributes) do
                local key = normalizeMoneyKey(name)
                if key == "inventorycash" or key == "inventorymoney"
                    or key == "inventorydollars" or key == "carriedcash"
                    or key == "carriedmoney" or key == "carrieddollars"
                    or key == "cashinbag" or key == "moneyinbag"
                    or key == "dollarsinbag" then
                    consider(value, name)
                end
            end
        end

        local ok, descendants = pcall(function()
            return player:GetDescendants()
        end)
        if ok then
            for _, item in ipairs(descendants) do
                if isInventoryData(item, player) then
                    local attributesOk, attributes = pcall(function()
                        return item:GetAttributes()
                    end)
                    if attributesOk and type(attributes) == "table" then
                        for name, value in pairs(attributes) do
                            consider(value, name)
                        end
                    end

                    if item:IsA("IntValue") or item:IsA("NumberValue") or item:IsA("StringValue") then
                        local valueOk, value = pcall(function()
                            return item.Value
                        end)
                        if valueOk then
                            consider(value, item.Name)
                        end
                    end
                end
            end
        end

        -- Never fall back to leaderstats or unrelated player values: those
        -- may be bank balance, lifetime earnings, or another wallet amount.
        if ambiguous then return nil end
        return bestAmount
    end

    local function getPlayerMoney(player, character, data)
        local now = os.clock()
        if now >= data.MoneyRefreshAt then
            data.MoneyValue = findPlayerMoney(player)
            data.MoneyRefreshAt = now + 20
        end
        return data.MoneyValue
    end

    local function updatePlayer(player, camera)
        if player == LocalPlayer then return end
        local data = tracked[player]
        if not data then
            data = makeDrawing()
            tracked[player] = data
        end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso"))
        if not character or not humanoid or humanoid.Health <= 0 or not root then
            hide(data)
            return
        end

        local distanceFromCamera = (root.Position - camera.CFrame.Position).Magnitude
        local inRange = distanceFromCamera <= (tonumber(Config.MaxDistance) or 1500)
        local menuVisible = ui:IsVisible()
        local espEnabled = Config.PlayerESP and not menuVisible and inRange
        local chamsEnabled = Config.Chams and not menuVisible and inRange

        data.Highlight.Adornee = character
        data.Highlight.FillColor = Theme.Accent
        data.Highlight.OutlineColor = Theme.Accent
        data.Money.TextColor3 = Theme.Good
        data.Highlight.Enabled = chamsEnabled == true

        if not espEnabled then
            data.Box.Visible = false
            data.Name.Visible = false
            data.Money.Visible = false
            data.Distance.Visible = false
            data.HealthBack.Visible = false
            return
        end

        local x, y, width, height = bounds(character, camera)
        if not x then
            data.Box.Visible, data.Name.Visible = false, false
            data.Money.Visible = false
            data.Distance.Visible, data.HealthBack.Visible = false, false
            return
        end

        data.Box.Position = UDim2.fromOffset(x, y)
        data.Box.Size = UDim2.fromOffset(width, height)
        data.Box.Visible = Config.Boxes ~= false
        data.Stroke.Color = Theme.Accent

        data.Name.Position = UDim2.fromOffset(x, y - 17)
        data.Name.Size = UDim2.fromOffset(width, 15)
        data.Name.Text = player.DisplayName
        data.Name.Visible = Config.Names ~= false

        local money = Config.PlayerMoneyESP and getPlayerMoney(player, character, data) or nil
        if money ~= nil then
            data.Money.AnchorPoint = Vector2.new(0.5, 0)
            data.Money.Position = UDim2.fromOffset(x + width / 2, y - (Config.Names ~= false and 32 or 17))
            data.Money.Size = UDim2.fromOffset(math.max(width, 60), 14)
            data.Money.Text = formatMoney(money)
            data.Money.TextColor3 = Theme.Good
            data.Money.Visible = true
        else
            data.Money.Visible = false
        end

        data.Distance.Position = UDim2.fromOffset(x, y + height + 1)
        data.Distance.Size = UDim2.fromOffset(width, 14)
        data.Distance.Text = string.format("%d studs", math.floor(distanceFromCamera))
        data.Distance.Visible = Config.Distance == true

        local hp = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        data.HealthBack.Position = UDim2.fromOffset(x - 5, y)
        data.HealthBack.Size = UDim2.fromOffset(3, height)
        data.HealthBack.Visible = Config.HealthBar == true
        data.HealthFill.Size = UDim2.fromScale(1, hp)
        data.HealthFill.BackgroundColor3 = Theme.Bad:Lerp(Theme.Good, hp)
    end

    local playerRemoving = Players.PlayerRemoving:Connect(remove)
    local render = RunService.RenderStepped:Connect(function()
        if not api.Alive then return end
        local camera = Workspace.CurrentCamera
        if not camera then return end
        for _, player in ipairs(Players:GetPlayers()) do
            updatePlayer(player, camera)
        end
    end)

    table.insert(api.Cleanups, function()
        render:Disconnect()
        playerRemoving:Disconnect()
        for player in pairs(tracked) do remove(player) end
        screenGui:Destroy()
    end)
end
