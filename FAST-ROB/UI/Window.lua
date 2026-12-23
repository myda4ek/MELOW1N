-- FAST ROB | premium dark-purple interface
local Window = {}

function Window.new(api, Components)
    local U, Theme, Config = api.Utils, api.Theme, api.Config
    local S, TweenService = api.Services, api.Services.TweenService
    local UIS, RunService = S.UserInputService, S.RunService
    local Workspace, Player = S.Workspace, S.LocalPlayer
    local self = {}
    local pages, tabs, connections = {}, {}, {}
    local refreshers = api.Refreshers
    local currentTab, visible, unloaded = "COMBAT", true, false
    local dragging, dragStart, dragOrigin = false, nil, nil
    local toastOrder = 0

    local function connect(signal, callback)
        local c = signal:Connect(callback)
        table.insert(connections, c)
        return c
    end
    local function addThemeRefresh(fn)
        Theme:Subscribe(fn)
    end
    local function getParent()
        if type(gethui) == "function" then
            local ok, result = pcall(gethui)
            if ok and result then return result end
        end
        local ok, core = pcall(function() return game:GetService("CoreGui") end)
        if ok and core then return core end
        return Player:WaitForChild("PlayerGui")
    end

    local gui = U.New("ScreenGui", getParent(), {
        Name = "FASTROB_HVH_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local shadow = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(814, 554),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.46,
        BorderSizePixel = 0,
        ZIndex = 1,
    })
    U.Corner(shadow, 15)
    local window = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(810, 550),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    })
    U.Corner(window, 14)
    local windowStroke = U.Stroke(window, Theme.Accent, 0.15, 1.2)
    local windowScale = U.New("UIScale", window, { Scale = 0.94 })
    local shadowScale = U.New("UIScale", shadow, { Scale = 0.94 })
    U.Tween(TweenService, windowScale, 0.36, { Scale = Config.UIScale }, Enum.EasingStyle.Back)
    U.Tween(TweenService, shadowScale, 0.36, { Scale = Config.UIScale }, Enum.EasingStyle.Back)

    local glow = U.New("Frame", window, {
        Position = UDim2.fromOffset(18, 0),
        Size = UDim2.new(1, -36, 0, 2),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 9,
    })
    U.Gradient(glow, Theme.Accent, Theme.Panel2, 0)

    local sidebar = U.New("Frame", window, {
        Size = UDim2.new(0, 174, 1, 0),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        ZIndex = 3,
    })
    U.Label(sidebar, {
        Position = UDim2.fromOffset(18, 18),
        Size = UDim2.fromOffset(140, 27),
        Text = "FAST ROB",
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        TextColor3 = Theme.Text,
    })
    local brandCaption = U.Label(sidebar, {
        Position = UDim2.fromOffset(19, 46),
        Size = UDim2.fromOffset(140, 16),
        Text = "HVH  /  PREMIUM CLIENT",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Accent,
    })
    U.New("Frame", sidebar, {
        Position = UDim2.fromOffset(17, 76),
        Size = UDim2.new(1, -34, 0, 1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
    })
    U.Label(sidebar, {
        Position = UDim2.fromOffset(19, 91),
        Size = UDim2.fromOffset(130, 15),
        Text = "NAVIGATION",
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.Muted,
    })
    U.Label(sidebar, {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 18, 1, -12),
        Size = UDim2.new(1, -30, 0, 16),
        Text = "FAST ROB  •  CLIENT UI",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Muted,
    })

    local marker = U.New("Frame", sidebar, {
        Position = UDim2.fromOffset(10, 118),
        Size = UDim2.new(1, -20, 0, 39),
        BackgroundColor3 = Theme.Panel2,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    U.Corner(marker, 7)
    local markerStroke = U.Stroke(marker, Theme.Accent, 0.55, 1)
    local markerLine = U.New("Frame", marker, {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(3, 23),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    U.Corner(markerLine, 2)

    local header = U.New("Frame", window, {
        Position = UDim2.fromOffset(186, 11),
        Size = UDim2.new(1, -198, 0, 56),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    U.Corner(header, 9)
    local headerStroke = U.Stroke(header, Theme.Border, 0.3, 1)
    local pageTitle = U.Label(header, {
        Position = UDim2.fromOffset(15, 6),
        Size = UDim2.new(0.55, 0, 0, 23),
        Text = "COMBAT",
        Font = Enum.Font.GothamBlack,
        TextSize = 15,
        TextColor3 = Theme.Text,
    })
    local pageSubtitle = U.Label(header, {
        Position = UDim2.fromOffset(16, 29),
        Size = UDim2.new(0.7, 0, 0, 14),
        Text = "TARGET CONFIGURATION / UI PROFILE",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Muted,
    })
    U.Label(header, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -85, 0.5, 0),
        Size = UDim2.fromOffset(78, 18),
        Text = "●  READY",
        Font = Enum.Font.Code,
        TextSize = 9,
        TextColor3 = Theme.Good,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    local hideButton = U.Button(header, {
        Position = UDim2.new(1, -62, 0.5, -12),
        Size = UDim2.fromOffset(23, 24),
        Text = "—",
        TextSize = 15,
        TextColor3 = Theme.Soft,
        ZIndex = 8,
    })
    local closeButton = U.Button(header, {
        Position = UDim2.new(1, -32, 0.5, -12),
        Size = UDim2.fromOffset(23, 24),
        Text = "×",
        TextSize = 19,
        TextColor3 = Theme.Soft,
        ZIndex = 8,
    })
    local dragHandle = U.New("Frame", header, {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 340, 1, 0),
        BackgroundTransparency = 1,
        Active = true,
        ZIndex = 6,
    })

    local content = U.New("Frame", window, {
        Position = UDim2.fromOffset(186, 77),
        Size = UDim2.new(1, -198, 1, -89),
        BackgroundTransparency = 1,
        ZIndex = 3,
    })
    local descriptions = {
        COMBAT = "TARGET CONFIGURATION / SAVED UI VALUES",
        VISUALS = "CLIENT HUD / VISUAL PREFERENCES",
        WORLD = "WORLD PRESETS / SAVED UI VALUES",
        SETTINGS = "CLIENT / INTERFACE / CONFIGURATION",
    }
    local names = { "COMBAT", "VISUALS", "WORLD", "SETTINGS" }
    local icons = { "◈", "◉", "◇", "⚙" }

    for _, name in ipairs(names) do
        local root = U.New("Frame", content, {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Visible = false,
        })
        local columns = {}
        for col = 1, 2 do
            local x = col == 1 and 0 or 0.515
            local scroll = U.New("ScrollingFrame", root, {
                Position = UDim2.new(x, 0, 0, 0),
                Size = UDim2.new(0.485, -5, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = Theme.Accent,
                CanvasSize = UDim2.fromOffset(0, 0),
                ScrollingDirection = Enum.ScrollingDirection.Y,
            })
            U.New("UIPadding", scroll, {
                PaddingTop = UDim.new(0, 2),
                PaddingBottom = UDim.new(0, 12),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 7),
            })
            local list = U.New("UIListLayout", scroll, {
                Padding = UDim.new(0, 10),
                SortOrder = Enum.SortOrder.LayoutOrder,
            })
            connect(list:GetPropertyChangedSignal("AbsoluteContentSize"), function()
                scroll.CanvasSize = UDim2.fromOffset(0, list.AbsoluteContentSize.Y + 18)
            end)
            table.insert(columns, scroll)
        end
        pages[name] = { Root = root, Columns = columns }
    end

    local function showTab(name)
        currentTab = name
        pageTitle.Text = name
        pageSubtitle.Text = descriptions[name]
        for tabName, tab in pairs(tabs) do
            local active = tabName == name
            tab.Label.TextColor3 = active and Theme.Text or Theme.Muted
            tab.Icon.TextColor3 = active and Theme.Text or Theme.Accent
            pages[tabName].Root.Visible = active
        end
        if tabs[name] then
            U.Tween(TweenService, marker, 0.24, {
                Position = UDim2.fromOffset(10, tabs[name].Y),
            })
        end
    end

    for index, name in ipairs(names) do
        local y = 118 + (index - 1) * 45
        local button = U.Button(sidebar, {
            Position = UDim2.fromOffset(10, y),
            Size = UDim2.new(1, -20, 0, 39),
            Text = "",
            ZIndex = 6,
        })
        local icon = U.Label(button, {
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.fromOffset(22, 39),
            Text = icons[index],
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextColor3 = Theme.Accent,
            ZIndex = 7,
        })
        local label = U.Label(button, {
            Position = UDim2.fromOffset(43, 0),
            Size = UDim2.new(1, -48, 1, 0),
            Text = name,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = Theme.Muted,
            ZIndex = 7,
        })
        tabs[name] = { Button = button, Icon = icon, Label = label, Y = y }
        button.Activated:Connect(function() showTab(name) end)
        button.MouseEnter:Connect(function()
            if currentTab ~= name then
                label.TextColor3 = Theme.Soft
                icon.TextColor3 = Theme.Text
            end
        end)
        button.MouseLeave:Connect(function()
            if currentTab ~= name then
                label.TextColor3 = Theme.Muted
                icon.TextColor3 = Theme.Accent
            end
        end)
    end

    local toastHolder = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(270, 230),
        BackgroundTransparency = 1,
        ZIndex = 100,
    })
    U.New("UIListLayout", toastHolder, {
        Padding = UDim.new(0, 7),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    function self:Notify(message, color)
        if unloaded or Config.Notifications == false then return end
        toastOrder = toastOrder + 1
        local toast = U.New("Frame", toastHolder, {
            LayoutOrder = toastOrder,
            Size = UDim2.fromOffset(255, 42),
            BackgroundColor3 = Theme.Panel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 101,
        })
        U.Corner(toast, 8)
        local edge = U.New("Frame", toast, {
            Position = UDim2.fromOffset(0, 8),
            Size = UDim2.new(0, 3, 1, -16),
            BackgroundColor3 = color or Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 102,
        })
        U.Corner(edge, 2)
        local label = U.Label(toast, {
            Position = UDim2.fromOffset(13, 0),
            Size = UDim2.new(1, -20, 1, 0),
            Text = tostring(message),
            TextSize = 10,
            TextColor3 = Theme.Text,
            TextTransparency = 1,
            ZIndex = 102,
        })
        local scale = U.New("UIScale", toast, { Scale = 0.88 })
        U.Tween(TweenService, toast, 0.2, { BackgroundTransparency = 0.04 })
        U.Tween(TweenService, edge, 0.2, { BackgroundTransparency = 0 })
        U.Tween(TweenService, label, 0.2, { TextTransparency = 0 })
        U.Tween(TweenService, scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
        task.delay(2.3, function()
            if not toast.Parent then return end
            U.Tween(TweenService, toast, 0.2, { BackgroundTransparency = 1 })
            U.Tween(TweenService, edge, 0.2, { BackgroundTransparency = 1 })
            U.Tween(TweenService, label, 0.2, { TextTransparency = 1 })
            task.delay(0.22, function()
                if toast.Parent then toast:Destroy() end
            end)
        end)
    end

    local watermark = U.New("Frame", gui, {
        Position = UDim2.new(0, 15, 1, -39),
        Size = UDim2.fromOffset(220, 25),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 20,
    })
    U.Corner(watermark, 6)
    local watermarkStroke = U.Stroke(watermark, Theme.Border, 0.2, 1)
    local watermarkEdge = U.New("Frame", watermark, {
        Position = UDim2.fromOffset(0, 5),
        Size = UDim2.new(0, 2, 1, -10),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
    })
    U.Corner(watermarkEdge, 2)
    local watermarkText = U.Label(watermark, {
        Position = UDim2.fromOffset(11, 0),
        Size = UDim2.new(1, -15, 1, 0),
        Text = "FAST ROB  •  UI  |  -- FPS",
        Font = Enum.Font.Code,
        TextSize = 9,
        TextColor3 = Theme.Soft,
    })

    local crosshairLines = {}
    for i = 1, 4 do
        crosshairLines[i] = U.New("Frame", gui, {
            Size = UDim2.fromOffset(2, 8),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 30,
        })
        U.Corner(crosshairLines[i], 2)
    end

    function self:IsVisible()
        return visible
    end

    function self:SetVisible(state)
        visible = state == true
        if visible then
            window.Visible, shadow.Visible = true, true
            windowScale.Scale = math.max(0.88, (Config.UIScale or 1) * 0.93)
            shadowScale.Scale = windowScale.Scale
            U.Tween(TweenService, windowScale, 0.24, { Scale = Config.UIScale or 1 }, Enum.EasingStyle.Back)
            U.Tween(TweenService, shadowScale, 0.24, { Scale = Config.UIScale or 1 }, Enum.EasingStyle.Back)
        else
            U.Tween(TweenService, windowScale, 0.14, { Scale = 0.92 })
            U.Tween(TweenService, shadowScale, 0.14, { Scale = 0.92 })
            task.delay(0.15, function()
                if not visible and not unloaded then
                    window.Visible, shadow.Visible = false, false
                end
            end)
        end
    end

    function self:SetScale(value)
        value = math.clamp(tonumber(value) or 1, 0.75, 1.15)
        Config.UIScale = value
        windowScale.Scale, shadowScale.Scale = value, value
    end

    function self:SetCrosshairEnabled(value)
        Config.CrosshairEnabled = value == true
        if not Config.CrosshairEnabled then
            for _, line in ipairs(crosshairLines) do line.Visible = false end
        end
    end

    function self:SetWatermarkEnabled(value)
        Config.WatermarkEnabled = value == true
        watermark.Visible = Config.WatermarkEnabled
    end

    function self:CreateSection(pageName, column, title, subtitle)
        local page = pages[pageName]
        if not page or not page.Columns[column] then
            error("Invalid page or column: " .. tostring(pageName))
        end
        return Components.CreateSection(page.Columns[column], title, subtitle)
    end

    function self:RefreshControls()
        for _, fn in ipairs(refreshers) do pcall(fn, false) end
    end

    function self:ResetDefaults()
        for key, value in pairs(api.Defaults) do Config[key] = value end
        Theme:SetAccent(Config.AccentName)
        self:SetScale(Config.UIScale)
        self:SetCrosshairEnabled(Config.CrosshairEnabled)
        self:SetWatermarkEnabled(Config.WatermarkEnabled)
        self:RefreshControls()
    end

    function self:Unload()
        if unloaded then return end
        unloaded = true
        api.Alive = false
        for _, cleanup in ipairs(api.Cleanups or {}) do pcall(cleanup) end
        if api.Cleanups then table.clear(api.Cleanups) end
        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)
        pcall(function() gui:Destroy() end)
    end

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            dragOrigin = window.Position
        end
    end)

    connect(UIS.InputChanged, function(input)
        if api.ActiveSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            api.ActiveSlider(input.Position.X)
        end
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local position = UDim2.new(
                dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X,
                dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y
            )
            window.Position, shadow.Position = position, position
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            api.ActiveSlider = nil
        end
    end)
    connect(UIS.InputBegan, function(input, processed)
        if unloaded then return end
        if api.CaptureKeyFor then
            if input.KeyCode == Enum.KeyCode.Escape then
                api.CaptureKeyFor = nil
                self:RefreshControls()
                self:Notify("Keybind capture cancelled", Theme.Muted)
                return
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                Config[api.CaptureKeyFor] = Enum.UserInputType.MouseButton2
                api.CaptureKeyFor = nil
                self:RefreshControls()
                self:Notify("Aim key updated: RMB", Theme.Accent)
                return
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                Config[api.CaptureKeyFor] = input.KeyCode
                api.CaptureKeyFor = nil
                self:RefreshControls()
                self:Notify("Keybind updated", Theme.Accent)
                return
            end
        end
        if not processed and input.KeyCode == Config.MenuKey then
            self:SetVisible(not visible)
        end
    end)

    hideButton.Activated:Connect(function() self:SetVisible(false) end)
    closeButton.Activated:Connect(function() self:Unload() end)
    hideButton.MouseEnter:Connect(function() hideButton.TextColor3 = Theme.Accent end)
    hideButton.MouseLeave:Connect(function() hideButton.TextColor3 = Theme.Soft end)
    closeButton.MouseEnter:Connect(function() closeButton.TextColor3 = Theme.Bad end)
    closeButton.MouseLeave:Connect(function() closeButton.TextColor3 = Theme.Soft end)

    addThemeRefresh(function()
        windowStroke.Color = Theme.Accent
        markerStroke.Color = Theme.Accent
        markerLine.BackgroundColor3 = Theme.Accent
        brandCaption.TextColor3 = Theme.Accent
        glow.BackgroundColor3 = Theme.Accent
        watermarkEdge.BackgroundColor3 = Theme.Accent
        for _, line in ipairs(crosshairLines) do line.BackgroundColor3 = Theme.Accent end
        for name, tab in pairs(tabs) do
            local active = name == currentTab
            tab.Label.TextColor3 = active and Theme.Text or Theme.Muted
            tab.Icon.TextColor3 = active and Theme.Text or Theme.Accent
        end
        for _, page in pairs(pages) do
            for _, scroll in ipairs(page.Columns) do scroll.ScrollBarImageColor3 = Theme.Accent end
        end
    end)

    local frameCount, elapsed = 0, 0
    connect(RunService.RenderStepped, function(dt)
        if unloaded then return end
        frameCount, elapsed = frameCount + 1, elapsed + dt
        if elapsed >= 0.5 then
            watermarkText.Text = string.format("FAST ROB  •  UI  |  %d FPS", math.floor(frameCount / elapsed))
            frameCount, elapsed = 0, 0
        end
        if Config.CrosshairEnabled and Workspace.CurrentCamera then
            local center = Workspace.CurrentCamera.ViewportSize / 2
            local gap, length = Config.CrosshairGap or 5, Config.CrosshairLength or 8
            local items = {
                { center.X - 1, center.Y - gap - length, 2, length },
                { center.X - 1, center.Y + gap, 2, length },
                { center.X - gap - length, center.Y - 1, length, 2 },
                { center.X + gap, center.Y - 1, length, 2 },
            }
            for i, line in ipairs(crosshairLines) do
                local p = items[i]
                line.Position = UDim2.fromOffset(p[1], p[2])
                line.Size = UDim2.fromOffset(p[3], p[4])
                line.Visible = not visible
            end
        else
            for _, line in ipairs(crosshairLines) do line.Visible = false end
        end
    end)

    api.Notify = function(message, color) self:Notify(message, color) end
    showTab("COMBAT")
    self:SetVisible(true)
    watermark.Visible = Config.WatermarkEnabled ~= false
    return self
end

return Window
