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
    local dragTarget
    local dockDragging, dockDragStart, dockDragOrigin, dockTarget = false, nil, nil, nil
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
        Size = UDim2.fromOffset(926, 628),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.46,
        BorderSizePixel = 0,
        ZIndex = 1,
    })
    U.Corner(shadow, 19)
    local window = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(918, 620),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    })
    U.Corner(window, 18)
    local windowStroke = U.Stroke(window, Theme.Accent, 0.12, 1.35)
    U.Gradient(window, Theme.Background, Theme.Panel, 90)
    local windowScale = U.New("UIScale", window, { Scale = 0.94 })
    local shadowScale = U.New("UIScale", shadow, { Scale = 0.94 })
    local function fitScale(value)
        local camera = Workspace.CurrentCamera
        if not camera then return math.clamp(value or 1, 0.65, 1.15) end
        local viewport = camera.ViewportSize
        local fit = math.min((viewport.X - 30) / 918, (viewport.Y - 30) / 620)
        return math.clamp(math.min(value or 1, fit), 0.65, 1.15)
    end
    local initialScale = fitScale(Config.UIScale)
    U.Tween(TweenService, windowScale, 0.42, { Scale = initialScale }, Enum.EasingStyle.Quint)
    U.Tween(TweenService, shadowScale, 0.42, { Scale = initialScale }, Enum.EasingStyle.Quint)

    local ambient = U.New("Frame", window, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, -110),
        Size = UDim2.fromOffset(440, 310),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
        ZIndex = 2,
    })
    U.Corner(ambient, 180)
    U.Gradient(ambient, Theme.Accent, Theme.Background, 25)

    local glow = U.New("Frame", window, {
        Position = UDim2.fromOffset(18, 0),
        Size = UDim2.new(1, -36, 0, 2),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 9,
    })
    U.Gradient(glow, Theme.Accent, Theme.Panel2, 0)

    local sidebar = U.New("Frame", window, {
        Size = UDim2.new(0, 188, 1, 0),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        ZIndex = 3,
    })
    local logo = U.New("Frame", sidebar, {
        Position = UDim2.fromOffset(16, 16),
        Size = UDim2.fromOffset(40, 40),
        BackgroundColor3 = Theme.Panel2,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    U.Corner(logo, 12)
    U.Gradient(logo, Theme.Accent, Theme.Panel2, 45)
    U.Stroke(logo, Theme.Accent, 0.38, 1)
    U.Label(logo, {
        Size = UDim2.fromScale(1, 1),
        Text = "F",
        Font = Enum.Font.GothamBlack,
        TextSize = 23,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    U.Label(sidebar, {
        Position = UDim2.fromOffset(65, 16),
        Size = UDim2.fromOffset(110, 24),
        Text = "FAST ROB",
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        TextColor3 = Theme.Text,
    })
    local brandCaption = U.Label(sidebar, {
        Position = UDim2.fromOffset(66, 39),
        Size = UDim2.fromOffset(108, 15),
        Text = "PURPLE EDITION",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Accent,
    })
    U.New("Frame", sidebar, {
        Position = UDim2.fromOffset(16, 75),
        Size = UDim2.new(1, -32, 0, 1),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
    })
    U.Label(sidebar, {
        Position = UDim2.fromOffset(18, 91),
        Size = UDim2.fromOffset(140, 15),
        Text = "WORKSPACE",
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.Muted,
    })

    local profile = U.New("Frame", sidebar, {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 11, 1, -12),
        Size = UDim2.new(1, -22, 0, 60),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    U.Corner(profile, 11)
    local profileStroke = U.Stroke(profile, Theme.Border, 0.32, 1)
    local profileDot = U.New("Frame", profile, {
        Position = UDim2.fromOffset(12, 18),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Theme.Good,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    U.Corner(profileDot, 5)
    U.Label(profile, {
        Position = UDim2.fromOffset(27, 9),
        Size = UDim2.new(1, -35, 0, 17),
        Text = "XENO SESSION",
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = Theme.Text,
        ZIndex = 5,
    })
    U.Label(profile, {
        Position = UDim2.fromOffset(27, 27),
        Size = UDim2.new(1, -35, 0, 16),
        Text = "CLIENT ACTIVE",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Muted,
        ZIndex = 5,
    })

    local marker = U.New("Frame", sidebar, {
        Position = UDim2.fromOffset(9, 127),
        Size = UDim2.new(1, -18, 0, 43),
        BackgroundColor3 = Theme.Panel2,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    U.Corner(marker, 10)
    U.Gradient(marker, Theme.Panel2, Theme.Hover, 0)
    local markerStroke = U.Stroke(marker, Theme.Accent, 0.55, 1)
    local markerLine = U.New("Frame", marker, {
        Position = UDim2.fromOffset(0, 9),
        Size = UDim2.fromOffset(3, 25),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    U.Corner(markerLine, 2)

    local header = U.New("Frame", window, {
        Position = UDim2.fromOffset(200, 14),
        Size = UDim2.new(1, -214, 0, 64),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    U.Corner(header, 13)
    local headerStroke = U.Stroke(header, Theme.Border, 0.22, 1)
    U.Gradient(header, Theme.Panel, Theme.Panel2, 0)
    U.Label(header, {
        Position = UDim2.fromOffset(17, 7),
        Size = UDim2.new(0.7, 0, 0, 13),
        Text = "FAST ROB  /  CONTROL CENTER",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Accent,
    })
    local pageTitle = U.Label(header, {
        Position = UDim2.fromOffset(16, 20),
        Size = UDim2.new(0.55, 0, 0, 24),
        Text = "COMBAT",
        Font = Enum.Font.GothamBlack,
        TextSize = 17,
        TextColor3 = Theme.Text,
    })
    local pageSubtitle = U.Label(header, {
        Position = UDim2.fromOffset(17, 44),
        Size = UDim2.new(0.72, 0, 0, 13),
        Text = "TARGET CONFIGURATION / UI PROFILE",
        Font = Enum.Font.Code,
        TextSize = 8,
        TextColor3 = Theme.Muted,
    })
    local readyBadge = U.New("Frame", header, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -104, 0.5, 0),
        Size = UDim2.fromOffset(94, 27),
        BackgroundColor3 = Theme.Panel2,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    U.Corner(readyBadge, 8)
    U.Stroke(readyBadge, Theme.Border, 0.35, 1)
    local readyDot = U.New("Frame", readyBadge, {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Theme.Good,
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    U.Corner(readyDot, 5)
    U.Label(readyBadge, {
        Position = UDim2.fromOffset(22, 0),
        Size = UDim2.new(1, -24, 1, 0),
        Text = "READY",
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.Good,
        ZIndex = 6,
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
        Position = UDim2.fromOffset(200, 90),
        Size = UDim2.new(1, -214, 1, -104),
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
            Position = UDim2.fromOffset(0, 0),
            Visible = false,
        })
        local pageScale = U.New("UIScale", root, { Scale = 1 })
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
        pages[name] = { Root = root, Columns = columns, Scale = pageScale }
    end

    local function showTab(name)
        if not pages[name] or (currentTab == name and pages[name].Root.Visible) then return end
        currentTab = name
        pageTitle.Text = name
        pageSubtitle.Text = descriptions[name]
        for tabName, tab in pairs(tabs) do
            local active = tabName == name
            tab.Label.TextColor3 = active and Theme.Text or Theme.Muted
            tab.Icon.TextColor3 = active and Theme.Text or Theme.Accent
            tab.Stroke.Transparency = active and 0.72 or 1
            if active then
                pages[tabName].Root.Visible = true
                pages[tabName].Root.Position = UDim2.fromOffset(9, 0)
                pages[tabName].Scale.Scale = 0.985
                U.Tween(TweenService, pages[tabName].Root, 0.28, {
                    Position = UDim2.fromOffset(0, 0),
                }, Enum.EasingStyle.Quint)
                U.Tween(TweenService, pages[tabName].Scale, 0.28, {
                    Scale = 1,
                }, Enum.EasingStyle.Quint)
            else
                pages[tabName].Root.Visible = false
            end
        end
        if tabs[name] then
            U.Tween(TweenService, marker, 0.32, {
                Position = UDim2.fromOffset(9, tabs[name].Y - 1),
            }, Enum.EasingStyle.Quint)
        end
    end

    for index, name in ipairs(names) do
        local y = 128 + (index - 1) * 48
        local button = U.Button(sidebar, {
            Position = UDim2.fromOffset(10, y),
            Size = UDim2.new(1, -18, 0, 43),
            BackgroundColor3 = Theme.Panel2,
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
        })
        U.Corner(button, 10)
        local tabStroke = U.Stroke(button, Theme.Accent, 1, 1)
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
        tabs[name] = { Button = button, Icon = icon, Label = label, Y = y, Stroke = tabStroke }
        button.Activated:Connect(function() showTab(name) end)
        button.MouseEnter:Connect(function()
            if currentTab ~= name then
                U.Tween(TweenService, button, 0.16, { BackgroundTransparency = 0.82 })
                U.Tween(TweenService, label, 0.16, { TextColor3 = Theme.Soft })
                U.Tween(TweenService, icon, 0.16, { TextColor3 = Theme.Text })
            end
        end)
        button.MouseLeave:Connect(function()
            if currentTab ~= name then
                U.Tween(TweenService, button, 0.16, { BackgroundTransparency = 1 })
                U.Tween(TweenService, label, 0.16, { TextColor3 = Theme.Muted })
                U.Tween(TweenService, icon, 0.16, { TextColor3 = Theme.Accent })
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
        U.Stroke(toast, Theme.Border, 0.38, 1)
        U.Tween(TweenService, toast, 0.26, { BackgroundTransparency = 0.04 })
        U.Tween(TweenService, edge, 0.26, { BackgroundTransparency = 0 })
        U.Tween(TweenService, label, 0.26, { TextTransparency = 0 })
        U.Tween(TweenService, scale, 0.32, { Scale = 1 }, Enum.EasingStyle.Quint)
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

    local dockShadow = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, 82),
        Size = UDim2.fromOffset(438, 66),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 69,
    })
    U.Corner(dockShadow, 17)

    local miniDock = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, 82),
        Size = UDim2.fromOffset(430, 58),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 70,
    })
    U.Corner(miniDock, 15)
    U.Gradient(miniDock, Theme.Panel, Theme.Panel2, 0)
    local dockStroke = U.Stroke(miniDock, Theme.Accent, 0.28, 1.1)
    local dockScale = U.New("UIScale", miniDock, { Scale = 0.92 })
    local dockShadowScale = U.New("UIScale", dockShadow, { Scale = 0.92 })

    local dockDragHandle = U.New("Frame", miniDock, {
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(38, 40),
        BackgroundColor3 = Theme.Panel2,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 73,
    })
    U.Corner(dockDragHandle, 11)
    U.Gradient(dockDragHandle, Theme.Accent, Theme.Panel2, 45)
    U.Stroke(dockDragHandle, Theme.Accent, 0.45, 1)
    U.Label(dockDragHandle, {
        Size = UDim2.fromScale(1, 1),
        Text = "F",
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 74,
    })
    U.Label(miniDock, {
        Position = UDim2.fromOffset(55, 10),
        Size = UDim2.fromOffset(88, 18),
        Text = "FAST ROB",
        Font = Enum.Font.GothamBlack,
        TextSize = 11,
        TextColor3 = Theme.Text,
        ZIndex = 73,
    })
    U.Label(miniDock, {
        Position = UDim2.fromOffset(56, 28),
        Size = UDim2.fromOffset(88, 13),
        Text = "QUICK PANEL",
        Font = Enum.Font.Code,
        TextSize = 7,
        TextColor3 = Theme.Accent,
        ZIndex = 73,
    })

    local dockControls = {}
    local function refreshDock()
        for key, control in pairs(dockControls) do
            local enabled = Config[key] == true
            control.Button.BackgroundColor3 = enabled and Theme.Accent or Theme.Panel2
            control.Button.TextColor3 = enabled and Theme.Text or Theme.Soft
            control.Stroke.Color = enabled and Theme.Accent or Theme.Border
            control.Stroke.Transparency = enabled and 0.12 or 0.45
        end
        dockStroke.Color = Theme.Accent
    end

    local function addDockToggle(key, caption, x, width)
        local button = U.Button(miniDock, {
            Position = UDim2.fromOffset(x, 14),
            Size = UDim2.fromOffset(width, 30),
            BackgroundColor3 = Theme.Panel2,
            BackgroundTransparency = 0,
            Text = caption,
            Font = Enum.Font.GothamBold,
            TextSize = 8,
            TextColor3 = Theme.Soft,
            ZIndex = 73,
        })
        U.Corner(button, 8)
        local stroke = U.Stroke(button, Theme.Border, 0.45, 1)
        dockControls[key] = { Button = button, Stroke = stroke }
        button.Activated:Connect(function()
            Config[key] = not Config[key]
            self:RefreshControls()
            refreshDock()
            self:Notify(caption .. (Config[key] and "  ON" or "  OFF"), Theme.Accent)
        end)
    end

    addDockToggle("AimAssist", "AIM", 153, 48)
    addDockToggle("PlayerESP", "ESP", 207, 48)
    addDockToggle("Chams", "CHAMS", 261, 58)

    local dockOpen = U.Button(miniDock, {
        Position = UDim2.fromOffset(327, 14),
        Size = UDim2.fromOffset(90, 30),
        BackgroundColor3 = Theme.Accent,
        Text = "OPEN  ↗",
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.Text,
        ZIndex = 73,
    })
    U.Corner(dockOpen, 8)
    U.Stroke(dockOpen, Theme.Text, 0.78, 1)
    dockOpen.Activated:Connect(function() self:SetVisible(true) end)

    local function animateDock(state)
        if state then
            miniDock.Visible, dockShadow.Visible = true, true
            miniDock.Position = UDim2.new(0.5, 0, 1, 82)
            dockShadow.Position = miniDock.Position
            dockScale.Scale, dockShadowScale.Scale = 0.92, 0.92
            U.Tween(TweenService, miniDock, 0.32, {
                Position = UDim2.new(0.5, 0, 1, -18),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadow, 0.32, {
                Position = UDim2.new(0.5, 0, 1, -14),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadowScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Quint)
            refreshDock()
        else
            U.Tween(TweenService, miniDock, 0.2, {
                Position = UDim2.new(0.5, 0, 1, 82),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadow, 0.2, {
                Position = UDim2.new(0.5, 0, 1, 86),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockScale, 0.2, { Scale = 0.92 }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadowScale, 0.2, { Scale = 0.92 }, Enum.EasingStyle.Quint)
            task.delay(0.22, function()
                if visible and not unloaded then
                    miniDock.Visible, dockShadow.Visible = false, false
                end
            end)
        end
    end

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
            dragging, dockDragging = false, false
            dragTarget, dockTarget = nil, nil
            animateDock(false)
            window.Visible, shadow.Visible = true, true
            local targetScale = fitScale(Config.UIScale)
            windowScale.Scale = targetScale * 0.965
            shadowScale.Scale = windowScale.Scale
            U.Tween(TweenService, windowScale, 0.3, { Scale = targetScale }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, shadowScale, 0.3, { Scale = targetScale }, Enum.EasingStyle.Quint)
        else
            dragging, dockDragging = false, false
            dragTarget, dockTarget = nil, nil
            animateDock(true)
            U.Tween(TweenService, windowScale, 0.18, { Scale = fitScale(Config.UIScale) * 0.965 }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, shadowScale, 0.18, { Scale = fitScale(Config.UIScale) * 0.965 }, Enum.EasingStyle.Quint)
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
        local scale = fitScale(value)
        windowScale.Scale, shadowScale.Scale = scale, scale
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
            dragTarget = window.Position
        end
    end)

    connect(dockDragHandle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dockDragging = true
            dockDragStart = input.Position
            dockDragOrigin = miniDock.Position
            dockTarget = miniDock.Position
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
            dragTarget = position
        end
        if dockDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dockDragStart
            local camera = Workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
            local xLimit = math.max(0, viewport.X / 2 - 220)
            local yOffset = math.clamp(dockDragOrigin.Y.Offset + delta.Y, -viewport.Y + 78, -8)
            local xOffset = math.clamp(dockDragOrigin.X.Offset + delta.X, -xLimit, xLimit)
            dockTarget = UDim2.new(0.5, xOffset, 1, yOffset)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dockDragging = false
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
    hideButton.BackgroundColor3 = Theme.Panel2
    hideButton.BackgroundTransparency = 1
    closeButton.BackgroundColor3 = Theme.Panel2
    closeButton.BackgroundTransparency = 1
    hideButton.MouseEnter:Connect(function()
        U.Tween(TweenService, hideButton, 0.16, { TextColor3 = Theme.Accent, BackgroundTransparency = 0.35 })
    end)
    hideButton.MouseLeave:Connect(function()
        U.Tween(TweenService, hideButton, 0.16, { TextColor3 = Theme.Soft, BackgroundTransparency = 1 })
    end)
    closeButton.MouseEnter:Connect(function()
        U.Tween(TweenService, closeButton, 0.16, { TextColor3 = Theme.Bad, BackgroundTransparency = 0.35 })
    end)
    closeButton.MouseLeave:Connect(function()
        U.Tween(TweenService, closeButton, 0.16, { TextColor3 = Theme.Soft, BackgroundTransparency = 1 })
    end)

    addThemeRefresh(function()
        windowStroke.Color = Theme.Accent
        markerStroke.Color = Theme.Accent
        markerLine.BackgroundColor3 = Theme.Accent
        brandCaption.TextColor3 = Theme.Accent
        glow.BackgroundColor3 = Theme.Accent
        ambient.BackgroundColor3 = Theme.Accent
        profileStroke.Color = Theme.Border
        dockStroke.Color = Theme.Accent
        dockOpen.BackgroundColor3 = Theme.Accent
        watermarkEdge.BackgroundColor3 = Theme.Accent
        refreshDock()
        for _, tab in pairs(tabs) do
            tab.Stroke.Color = Theme.Accent
        end
        for _, line in ipairs(crosshairLines) do line.BackgroundColor3 = Theme.Accent end
        for name, tab in pairs(tabs) do
            local active = name == currentTab
            tab.Label.TextColor3 = active and Theme.Text or Theme.Muted
            tab.Icon.TextColor3 = active and Theme.Text or Theme.Accent
            tab.Stroke.Transparency = active and 0.72 or 1
        end
        for _, page in pairs(pages) do
            for _, scroll in ipairs(page.Columns) do scroll.ScrollBarImageColor3 = Theme.Accent end
        end
    end)

    local frameCount, elapsed = 0, 0
    connect(RunService.RenderStepped, function(dt)
        if unloaded then return end
        local follow = 1 - math.exp(-22 * dt)
        if dragTarget and window.Visible then
            window.Position = window.Position:Lerp(dragTarget, follow)
            shadow.Position = window.Position
            if not dragging
                and math.abs(window.Position.X.Offset - dragTarget.X.Offset) < 0.5
                and math.abs(window.Position.Y.Offset - dragTarget.Y.Offset) < 0.5 then
                window.Position, shadow.Position = dragTarget, dragTarget
                dragTarget = nil
            end
        end
        if dockTarget and miniDock.Visible then
            miniDock.Position = miniDock.Position:Lerp(dockTarget, follow)
            dockShadow.Position = miniDock.Position
            if not dockDragging
                and math.abs(miniDock.Position.X.Offset - dockTarget.X.Offset) < 0.5
                and math.abs(miniDock.Position.Y.Offset - dockTarget.Y.Offset) < 0.5 then
                miniDock.Position = dockTarget
                dockShadow.Position = dockTarget
                dockTarget = nil
            end
        end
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
