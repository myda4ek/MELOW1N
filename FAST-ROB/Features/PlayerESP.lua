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
        if data.MoneyConnection then data.MoneyConnection:Disconnect() end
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
        local cleaned = value:lower():gsub(",", ""):gsub("%s+", "")
            :gsub("%$", ""):gsub("usd$", "")
        local number, suffix = cleaned:match("^([+-]?%d+%.?%d*)([kmb]?)$")
        if not number then return nil end
        local multiplier = ({ k = 1000, m = 1000000, b = 1000000000 })[suffix] or 1
        return tonumber(number) * multiplier
    end

    local function normalizeKey(name)
        return tostring(name):lower():gsub("[^%w]", "")
    end

    -- Do not confuse carried money with bank balances or leaderstats.
    local explicitMoneyNames = {
        inventorycash = true, inventorymoney = true, inventorydollars = true,
        carriedcash = true, carriedmoney = true, carrieddollars = true,
        cashinbag = true, moneyinbag = true, dollarsinbag = true,
        pocketcash = true, pocketmoney = true, bagcash = true, bagmoney = true,
        walletcash = true, walletmoney = true,
    }
    local simpleMoneyNames = {
        cash = true, money = true, dollars = true,
        cashamount = true, moneyamount = true, dollaramount = true,
        amount = true, balance = true, value = true,
    }
    local inventoryContainers = {
        inventory = true, backpack = true, carrieditems = true,
        cashbag = true, moneybag = true, bag = true,
        pocket = true, pockets = true, wallet = true, loot = true,
    }

    local function insideInventory(item, player, character)
        local current = item
        while current and current ~= player and current ~= character do
            local key = normalizeKey(current.Name)
            if inventoryContainers[key] or key:find("inventory", 1, true) then
                return true
            end
            if current:IsA("Tool")
                and (key:find("cash", 1, true) or key:find("money", 1, true)
                    or key:find("dollar", 1, true)) then
                return true
            end
            current = current.Parent
        end
        return false
    end

    local function formatMoney(value)
        local negative = value < 0
        local whole = tostring(math.floor(math.abs(value) + 0.5))
        whole = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
        return (negative and "-$" or "$") .. whole
    end

    -- Only replicated, explicitly identified inventory amounts are trusted.
    -- Unreplicated wallet data is unknown, NEVER guessed from the leaderboard.
    local function findPlayerMoney(player, character)
        local best, ambiguous = nil, false
        local function consider(value, name, source, attribute, fromInventory, direct)
            local key = normalizeKey(name)
            local explicit = explicitMoneyNames[key] == true
            if not explicit and not (fromInventory and simpleMoneyNames[key]) then return end
            local amount = parseMoney(value)
            if amount == nil then return end

            local score = explicit and (direct and 160 or 140) or 115
            if fromInventory then score = score + 5 end
            if not best or score > best.score then
                best = {amount = amount, score = score, source = source, attribute = attribute}
                ambiguous = false
            elseif score == best.score and best.amount ~= amount then
                ambiguous = true
            end
        end

        local function inspect(item)
            local direct = item == player or item == character
            local inInventory = insideInventory(item, player, character)
            if item:IsA("IntValue") or item:IsA("NumberValue") or item:IsA("StringValue") then
                consider(item.Value, item.Name, item, nil, inInventory, direct)
            end

            -- Keep attribute scans narrow to prevent inventory ESP stutters.
            if direct or inInventory or item:IsA("Folder")
                or item:IsA("Configuration") then
                local ok, attributes = pcall(function() return item:GetAttributes() end)
                if ok then
                    for name, value in pairs(attributes) do
                        consider(value, name, item, name, inInventory, direct)
                    end
                end
            end

            -- Some cash tools encode the carried amount directly in "$100".
            if item:IsA("Tool") and inInventory then
                local text = item.Name:match("%$[%d,.]+")
                if text then
                    consider(text, "cash", item, "ToolName", true, false)
                end
            end
        end

        local function scanTree(root)
            inspect(root)
            for _, item in ipairs(root:GetDescendants()) do inspect(item) end
        end

        inspect(player)
        for _, child in ipairs(player:GetChildren()) do
            if child:IsA("Folder") or child:IsA("Configuration")
                or child:IsA("Backpack") then
                scanTree(child)
            elseif child:IsA("IntValue") or child:IsA("NumberValue")
                or child:IsA("StringValue") then
                inspect(child)
            end
        end
        if character then scanTree(character) end
        if ambiguous then return nil end
        return best
    end

    local function clearMoneyWatcher(data)
        if data.MoneyConnection then
            data.MoneyConnection:Disconnect()
            data.MoneyConnection = nil
        end
    end

    local function getPlayerMoney(player, character, data)
        local now = os.clock()
        if data.MoneyCharacter ~= character then
            data.MoneyCharacter = character
            data.MoneyRefreshAt = 0
            clearMoneyWatcher(data)
        end
        if now < data.MoneyRefreshAt then return data.MoneyValue end

        clearMoneyWatcher(data)
        local found = findPlayerMoney(player, character)
        data.MoneyValue = found and found.amount or nil
        -- Spread rescans slightly to avoid a synchronized 20-second hitch.
        data.MoneyRefreshAt = now + 20 + (player.UserId % 7) * 0.23

        if found and found.source and found.attribute ~= "ToolName" then
            local function changed()
                if not api.Alive then return end
                local value
                if found.attribute then
                    value = found.source:GetAttribute(found.attribute)
                else
                    value = found.source.Value
                end
                data.MoneyValue = parseMoney(value)
                if data.MoneyValue == nil then data.MoneyRefreshAt = 0 end
            end
            if found.attribute then
                data.MoneyConnection = found.source
                    :GetAttributeChangedSignal(found.attribute):Connect(changed)
            else
                data.MoneyConnection = found.source:GetPropertyChangedSignal("Value"):Connect(changed)
            end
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

        if Config.PlayerMoneyESP then
            local money = getPlayerMoney(player, character, data)
            data.Money.AnchorPoint = Vector2.new(0.5, 0)
            data.Money.Position = UDim2.fromOffset(x + width / 2, y - (Config.Names ~= false and 32 or 17))
            data.Money.Size = UDim2.fromOffset(math.max(width, 70), 14)
            data.Money.Text = money ~= nil and formatMoney(money) or "$ --"
            data.Money.TextColor3 = money ~= nil and Theme.Good or Theme.Muted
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
