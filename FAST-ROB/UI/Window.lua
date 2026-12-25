-- MELON X | premium dark-purple interface
local Window = {}

function Window.new(api, Components)
    local U, Theme, Config = api.Utils, api.Theme, api.Config
    local S, TweenService = api.Services, api.Services.TweenService
    local UIS, RunService = S.UserInputService, S.RunService

    U.SetLanguage(Config.Language)
    Theme:UsePalette(Config.Palette,Config.AccentName)
    local savedMouseIconEnabled, savedMouseBehavior
    local cursorOverrideActive = false
    local cursorStepBound = false
    local cursorStepName = "FASTROB_CURSOR_" .. tostring({})
    local function enableMenuCursor()
        if not cursorOverrideActive then
            savedMouseIconEnabled = UIS.MouseIconEnabled
            savedMouseBehavior = UIS.MouseBehavior
            cursorOverrideActive = true
        end
        UIS.MouseIconEnabled = true
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end
    local function restoreGameCursor()
        if not cursorOverrideActive then return end
        pcall(function()
            UIS.MouseIconEnabled = savedMouseIconEnabled
            UIS.MouseBehavior = savedMouseBehavior
        end)
        cursorOverrideActive = false
    end
    local Workspace, Player = S.Workspace, S.LocalPlayer
    local self = {}
    local pages, tabs, connections = {}, {}, {}
    local refreshers = api.Refreshers
    local currentTab, visible, unloaded = "HOME", true, false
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
    U.Corner(shadow, 29)
    local window = U.New("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(918, 620),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    })
    U.Corner(window, 22)
    local windowStroke = U.Stroke(window, Theme.Accent, 0.12, 1.35)
    local snow = Color3.new(1,1,1)
    window.BackgroundColor3 = snow
    window.BackgroundTransparency = 0.09
    windowStroke.Color = snow
    local rimGradient = U.Gradient(windowStroke, Color3.fromRGB(176,175,255), Theme.Accent, 12)
    local surface = U.Gradient(window, Color3.fromRGB(13,14,31), Color3.fromRGB(49,19,65), 22)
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

    local sidebar = U.New("Frame", window, {
        Size = UDim2.new(0,188,1,0), BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 0.24, BorderSizePixel = 0, ZIndex = 3,
    })
    U.Corner(sidebar, 20)
    local emblemParts = api.Melon(sidebar, 17, 23, 38, Theme.Accent, 5)
    local sideBrand = U.Label(sidebar, {
        Position = UDim2.fromOffset(65, 16),
        Size = UDim2.fromOffset(110, 24),
        Text = api.Wordmark, RichText = true,
        Font = Enum.Font.GothamMedium,
        TextSize = 18,
        TextColor3 = Theme.Text,
    })
    local brandCaption = U.Label(sidebar, {
        Position = UDim2.fromOffset(66, 39),
        Size = UDim2.fromOffset(108, 15),
        Text = "PURPLE EDITION",
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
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
        Text = "NAVIGATION",
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = Theme.Muted,
    })

    local marker = U.New("Frame", sidebar, {
        Position = UDim2.fromOffset(9, 127),
        Size = UDim2.new(1, -18, 0, 43),
        BackgroundColor3 = Theme.Panel2,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    U.Corner(marker, 22)
    marker.BackgroundColor3 = snow
    local markerFill = U.Gradient(marker, Theme.Panel2, Theme.Hover, 0)
    local markerStroke = U.Stroke(marker, Theme.Accent, 0.55, 1)
    local markerLine = U.New("Frame", marker, {
        Position = UDim2.fromOffset(156, 19),
        Size = UDim2.fromOffset(5, 5),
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
    U.Corner(header, 20)
    local headerStroke = U.Stroke(header, Theme.Border, 0.22, 1)
    header.BackgroundColor3 = snow
    header.BackgroundTransparency = 0.12
    headerStroke.Color = Theme.Accent
    local band = U.Gradient(header, Theme.Background, Theme.Panel2, 0)
    local function tintBand()
        band.Color = Theme.Band
    end
    tintBand()
    local headerBrand = U.Label(header, {
        Position = UDim2.fromOffset(17, 7),
        Size = UDim2.fromOffset(235,13),
        Text = "M E L O N  X  /  INTERFACE",
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = Theme.Accent,
    })
    local pageTitle = U.Label(header, {
        Position = UDim2.fromOffset(16, 26),
        Size = UDim2.fromOffset(235,24),
        Text = "HOME",
        Font = Enum.Font.GothamMedium,
        TextSize = 17,
        TextColor3 = Theme.Text,
    })
    local searchBox = U.New("Frame",header,{
        Position=UDim2.new(1,-344,0.5,-17), Size=UDim2.fromOffset(256,34),
        BackgroundColor3=Theme.Panel2, BorderSizePixel=0, ZIndex=7, Visible=false,
    })
    U.Corner(searchBox,12)
    U.Stroke(searchBox,Theme.Border,0.25,1)
    local lens = U.New("Frame",searchBox,{
        Position=UDim2.fromOffset(13,10),Size=UDim2.fromOffset(11,11),BackgroundTransparency=1,ZIndex=8,
    })
    U.Corner(lens,6)
    local lensRing = U.Stroke(lens,Theme.Accent,0,1.5)
    local handle = U.New("Frame",searchBox,{Position=UDim2.fromOffset(22,22),Size=UDim2.fromOffset(7,2),
        Rotation=45, BackgroundColor3=Theme.Accent, BorderSizePixel=0, ZIndex=8})
    local search = U.New("TextBox",searchBox,{
        Position=UDim2.fromOffset(36,0), Size=UDim2.fromOffset(208,34), Text="",
        ClearTextOnFocus=false, BackgroundTransparency=1, PlaceholderText="Search all settings",
        TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.GothamMedium, TextSize=13,
        TextColor3=Theme.Text, PlaceholderColor3=Theme.Muted, ZIndex=8,
    })
    local language = U.Button(header,{
        Position=UDim2.new(1,-418,0.5,-17),Size=UDim2.fromOffset(64,34),
        Text=Config.Language,TextSize=13,Font=Enum.Font.GothamMedium,
        BackgroundColor3=Theme.Panel2,TextColor3=Theme.Accent,ZIndex=8,
    })
    U.Corner(language,17)
    local langEdge = U.Stroke(language,Theme.Accent,0.52,1)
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
        Size = UDim2.new(0, 254, 1, 0),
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
    local empty = U.Label(content,{Text="No matching settings",Visible=false,
        Size=UDim2.new(1,0,0,64),TextXAlignment=Enum.TextXAlignment.Center,TextColor3=Theme.Muted})
    local names = { "HOME", "COMBAT", "RAGE", "VISUALS", "REDUX", "WORLD", "CONFIG", "SETTINGS" }
    local searchOverlay = U.New("Frame", content, {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.02, BorderSizePixel = 0,
        Visible = false, ZIndex = 40,
    })
    U.Corner(searchOverlay, 18)
    local searchOverlayEdge = U.Stroke(searchOverlay, Theme.Accent, 0.58, 1)
    local globalTitle = U.Label(searchOverlay, {
        Position = UDim2.fromOffset(20, 13), Size = UDim2.new(1, -40, 0, 26),
        Text = "GLOBAL SEARCH", Font = Enum.Font.GothamBold,
        TextSize = 18, TextColor3 = Theme.Text, ZIndex = 41,
    })
    local resultCount = U.Label(searchOverlay, {
        Position = UDim2.fromOffset(20, 39), Size = UDim2.new(1, -40, 0, 17),
        Text = "", TextSize = 11, TextColor3 = Theme.Muted, ZIndex = 41,
    })
    local resultScroll = U.New("ScrollingFrame", searchOverlay, {
        Position = UDim2.fromOffset(18, 68), Size = UDim2.new(1, -36, 1, -82),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.fromOffset(0, 0),
        ZIndex = 41,
    })
    local resultRows = U.New("Frame", resultScroll, {
        Size = UDim2.new(1, -8, 0, 0), BackgroundTransparency = 1, ZIndex = 42,
    })
    local resultLayout = U.New("UIListLayout", resultRows, {
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    })
    connect(resultLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        local height = resultLayout.AbsoluteContentSize.Y
        resultRows.Size = UDim2.new(1, -8, 0, height)
        resultScroll.CanvasSize = UDim2.fromOffset(0, height + 12)
    end)
    local resultEmpty = U.Label(searchOverlay, {
        Position = UDim2.fromOffset(20, 80), Size = UDim2.new(1, -40, 0, 40),
        Text = "No matches across pages", TextSize = 14,
        TextColor3 = Theme.Muted, ZIndex = 43, Visible = false,
    })

    -- Local line art keeps the navigation independent of font glyph coverage.
    local function drawIcon(button, name)
        local canvas = U.New("Frame", button, {
            Position = UDim2.new(0, 14, 0.5, -10), Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7,
        })
        local lines, rings = {}, {}
        local function path(points)
            for i = 1, #points - 2, 2 do
                local x, y = points[i], points[i+1]
                local dx, dy = points[i+2]-x, points[i+3]-y
                local line = U.New("Frame", canvas, {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromOffset(x+dx/2, y+dy/2),
                    Size = UDim2.fromOffset(math.sqrt(dx*dx + dy*dy)+1, 1.6),
                    Rotation = math.deg(math.atan2(dy, dx)), BorderSizePixel = 0,
                    BackgroundColor3 = Theme.Accent, ZIndex = 7,
                })
                U.Corner(line, 1)
                table.insert(lines, line)
            end
        end
        local function ring(x, y, radius)
            local circle = U.New("Frame", canvas, {
                Position = UDim2.fromOffset(x-radius, y-radius),
                Size = UDim2.fromOffset(2*radius, 2*radius),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7,
            })
            U.Corner(circle, radius)
            table.insert(rings, U.Stroke(circle, Theme.Accent, 0, 1.6))
        end
        if name == "HOME" then
            path({2,9,10,2,18,9,18,18,12,18,12,12,8,12,8,18,2,18,2,9})
        elseif name == "COMBAT" then
            ring(10,10,7)
            path({1,10,5,10}) path({15,10,19,10})
            path({10,1,10,5}) path({10,15,10,19})
            path({9.5,10,10.5,10})
        elseif name == "RAGE" then
            path({12,1,3,12,9,12,8,19,17,8,11,8,12,1})
        elseif name == "VISUALS" then
            path({1,10,4,6,7,4.5,10,4,13,4.5,16,6,19,10,16,14,13,15.5,10,16,7,15.5,4,14,1,10})
            ring(10,10,2.8)
        elseif name == "REDUX" then
            path({2,13,10,2,18,13,10,18,2,13})
            path({5,12,10,7,15,12})
        elseif name == "WORLD" then
            ring(10,10,8)
            path({2,10,18,10})
            path({10,2,7.5,6,7,10,7.5,14,10,18,12.5,14,13,10,12.5,6,10,2})
        elseif name == "CONFIG" then
            path({2,5,3,4,8,4,10,6,17,6,18,7,18,15,17,16,3,16,2,15,2,5})
            path({2,9,18,9})
        elseif name == "SETTINGS" then
            for i, x in ipairs({7,13,7}) do
                local y = i*6-2
                path({2,y,x-2,y}) path({x+2,y,18,y})
                ring(x,y,2)
            end
        end
        return function(color)
            for _, line in ipairs(lines) do line.BackgroundColor3 = color end
            for _, stroke in ipairs(rings) do stroke.Color = color end
        end
    end

    for _, name in ipairs(names) do
        local root = U.New("Frame", content, {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 0),
            Visible = false,
        })
        local pageScale = U.New("UIScale", root, { Scale = 1 })
        local columns = {}
        for col = 1, (name == "HOME" and 0 or 2) do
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
        pages[name] = { Root = root, Columns = columns, Scale = pageScale, Sections = {} }
    end

    local home = pages.HOME.Root
    local dashboard = U.New("Frame",home,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
    local prefs = U.New("Frame",home,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false})
    local customize = U.Button(header,{
        Position=UDim2.new(1,-234,0.5,-17),Size=UDim2.fromOffset(146,34),
        BackgroundColor3=Theme.Panel2,Text="Customize",TextColor3=Theme.Text,
        Font=Enum.Font.GothamMedium,TextSize=13,ZIndex=7,
    })
    U.Corner(customize,17)
    U.Stroke(customize,Theme.Border,0.25,1)
    local recent, recentButtons, keyLabels = {}, {}, {}
    local function remember()
        if currentTab == "HOME" then return end
        local q = search.Text:match("^%s*(.-)%s*$")
        if q == "" or #q > 80 then return end
        for i,item in ipairs(recent) do
            if item.tab == currentTab and U.Fold(item.query) == U.Fold(q) then
                table.remove(recent,i)
                break
            end
        end
        table.insert(recent,1,{tab=currentTab,query=q})
        recent[4] = nil
    end
    connect(search.FocusLost,remember)
    local function transparency(value)
        local pct = math.clamp(tonumber(value) or 9,0,60)
        Config.MenuTransparency = pct
        window.BackgroundTransparency = pct/100
        shadow.BackgroundTransparency = 0.46 + (pct-9)*0.007
    end
    local function refreshPrefs()
        if Theme.Palette ~= Config.Palette then Theme:UsePalette(Config.Palette,Config.AccentName) end
        transparency(Config.MenuTransparency)
        for key,row in pairs(keyLabels) do
            local binding = Config[key]
            row.Text = binding == Enum.UserInputType.MouseButton2 and "RMB" or (binding and binding.Name or "—")
        end
        for i,button in ipairs(recentButtons) do
            local item = recent[i]
            button.Visible = item ~= nil
            if item then button.Text = "   " .. U.T(item.tab) .. "   /   " .. item.query end
        end
    end
    table.insert(refreshers,refreshPrefs)
    local function setPrefs(open)
        dashboard.Visible, prefs.Visible = not open,open
        customize.Text = U.T(open and "Back to Home" or "Customize")
        if open then
            self:RefreshControls()
            prefs.Position = UDim2.fromOffset(0,10)
            U.Tween(TweenService,prefs,0.24,{Position=UDim2.fromOffset(0,0)},Enum.EasingStyle.Quint)
        end
    end
    connect(customize.Activated,function() setPrefs(not prefs.Visible) end)
    local function resetAppearance()
        for _,key in ipairs({"Palette","AccentName","MenuTransparency","UIScale"}) do Config[key] = api.Defaults[key] end
        Theme:UsePalette(Config.Palette,Config.AccentName)
        self:SetScale(Config.UIScale)
        self:RefreshControls()
    end
    self.ResetAppearance = resetAppearance
    local left = U.New("Frame",prefs,{Size=UDim2.fromOffset(350,512),BackgroundTransparency=1})
    local style = Components.CreateSection(left,"Appearance","MENU AND DISPLAY")
    style:AddDropdown("Accent","AccentName",Theme:GetAccentNames(),"PURPLE",function(value) Theme:SetAccent(value) end)
    style:AddSlider("UI scale","UIScale",0.75,1.15,1,0.05,function(value) self:SetScale(value) end)
    style:AddSlider("Transparency (%)","MenuTransparency",0,60,9,1,transparency)
    style:AddButton("Reset appearance","RESET",resetAppearance)
    style:Finish()
    local quiet = U.Button(left,{Position=UDim2.fromOffset(0,292),Size=UDim2.fromOffset(342,48),
        BackgroundColor3=Theme.Panel2,Text="",TextSize=13,Font=Enum.Font.GothamMedium})
    U.Corner(quiet,18)
    local function refreshQuiet()
        quiet.Text = U.T(Config.Notifications == false and "Quiet mode   •   On" or "Quiet mode   •   Off")
        quiet.TextColor3 = Config.Notifications == false and Theme.Accent or Theme.Text
    end
    table.insert(refreshers,refreshQuiet)
    connect(quiet.Activated,function()
        Config.Notifications = Config.Notifications == false
        self:RefreshControls()
    end)
    transparency(Config.MenuTransparency)
    local tiles = {}
    U.Label(left,{Position=UDim2.fromOffset(8,347),Size=UDim2.fromOffset(300,22),
        Text="THEMES",TextSize=11,Font=Enum.Font.GothamMedium,TextColor3=Theme.Muted})
    for index,p in ipairs(Theme.Palettes) do
        local name,accent = p[1],p[2]
        local tile = U.Button(left,{
            Position=UDim2.fromOffset(((index-1)%3)*116,378+math.floor((index-1)/3)*62),
            Size=UDim2.fromOffset(110,54),BackgroundColor3=snow,Text="",
        })
        U.Corner(tile,15)
        U.Gradient(tile,p[3],p[5],24)
        local outline = U.Stroke(tile,Theme.Accents[accent],0.68,1)
        local tag = U.Label(tile,{Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-26,1,0),
            Text=name,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=Theme.Text})
        local dot = U.New("Frame",tile,{Position=UDim2.new(1,-17,0.5,-4),Size=UDim2.fromOffset(8,8),
            BackgroundColor3=Theme.Accents[accent],BorderSizePixel=0})
        U.Corner(dot,4)
        local function paint()
            local active = Theme.Palette == name
            tag.TextColor3 = active and Theme.Accents[accent] or Theme.Text
            outline.Thickness = active and 2 or 1
            U.Tween(TweenService,outline,0.16,{Transparency=active and 0 or 0.68},Enum.EasingStyle.Quint)
        end
        tiles[index] = tile
        connect(tile.MouseEnter,function()
            U.Tween(TweenService,outline,0.16,{Transparency=0.1},Enum.EasingStyle.Quint)
        end)
        connect(tile.MouseLeave,paint)
        connect(tile.Activated,function()
            Config.Palette,Config.AccentName = name,accent
            Theme:UsePalette(name,accent)
            self:RefreshControls()
        end)
        addThemeRefresh(paint)
        paint()
    end
    local function panel(x, y, w, h, tint,parent)
        local box = U.New("Frame", parent or dashboard, {
            Position = UDim2.fromOffset(x,y), Size = UDim2.fromOffset(w,h),
            BackgroundColor3 = snow, BackgroundTransparency = 0.12, BorderSizePixel = 0,
        })
        U.Corner(box, 22)
        local edge = U.Stroke(box, Theme.Border, 0.35, 1)
        local fill = U.Gradient(box,Theme.Panel2,Theme.Background,28)
        local function recolor()
            fill.Color = ColorSequence.new(tint and Theme.Highlight or Theme.Panel2,Theme.Background)
            edge.Color = Theme.Border
        end
        addThemeRefresh(recolor)
        recolor()
        return box
    end
    local function caption(parent,x,y,w,h,value,size,color)
        local label = U.Label(parent, {
            Position = UDim2.fromOffset(x,y), Size = UDim2.fromOffset(w,h),
            Text = value, TextSize = size, TextColor3 = color or Theme.Text,
            TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.GothamMedium,
        })
        if color == Theme.Accent then addThemeRefresh(function() label.TextColor3 = Theme.Accent end) end
        return label
    end
    local hero = panel(2,2,700,154,true)
    local emblem = U.New("Frame",hero,{
        AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset(80,80),
        Size = UDim2.fromOffset(92,68), BackgroundTransparency = 1,
    })
    local homeLogo = api.Melon(emblem,0,0,92,Color3.fromRGB(213,143,255),5)
    local zoom = U.New("UIScale",emblem,{Scale=1})
    local homeBrand = caption(hero,154,37,300,46,api.Wordmark,34)
    homeBrand.RichText = true
    local greeting = caption(hero,155,87,320,20,"Welcome, " .. S.LocalPlayer.DisplayName,14,Theme.Soft)
    caption(hero,510,51,165,16,"SESSION TIME",11,Theme.Accent)
    local clock = caption(hero,510,73,170,34,"00:00:00",26)
    local chart = panel(2,172,700,218)
    caption(chart,24,18,300,18,"FRAME RATE  /  30 SEC",11,Theme.Muted)
    local rate = caption(chart,24,39,240,36,"-- FPS",26)
    caption(chart,510,18,160,18,"NETWORK",11,Theme.Muted)
    local latency = caption(chart,510,39,160,36,"-- ms",26)
    local bars, history, started = {}, {}, time()
    for i=1,60 do
        local bar = U.New("Frame",chart,{
            AnchorPoint = Vector2.new(0,1), Position = UDim2.fromOffset(22+(i-1)*11,194),
            Size = UDim2.fromOffset(7,3), BorderSizePixel = 0,
            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.8,
        })
        U.Corner(bar,4)
        bars[i] = bar
    end
    local function updateHome(fps,ping)
        table.insert(history,fps)
        if #history > #bars then table.remove(history,1) end
        if currentTab ~= "HOME" or prefs.Visible or not visible then return end
        local t = math.floor(time()-started)
        clock.Text = string.format("%02d:%02d:%02d",math.floor(t/3600),math.floor(t/60)%60,t%60)
        rate.Text, latency.Text = fps .. " FPS", ping
        local peak = math.max(60,table.unpack(history))
        for i,bar in ipairs(bars) do
            local sample = history[i-#bars+#history]
            if sample then
                bar.BackgroundColor3 = Theme.Accent
                bar.BackgroundTransparency = 0.55*(1-i/#bars)
                local target = UDim2.fromOffset(7,math.max(3,math.floor(104*sample/peak)))
                if bar.Size ~= target then U.Tween(TweenService,bar,0.22,{Size=target},Enum.EasingStyle.Quint) end
            end
        end
    end
    local showTab
    local function filterPage()
        local query = U.Fold(search.Text):match("^%s*(.-)%s*$")
        searchOverlay.Visible = query ~= "" and currentTab ~= "HOME"
        empty.Visible = false
        if not searchOverlay.Visible then return end

        for _, child in ipairs(resultRows:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        resultScroll.CanvasPosition = Vector2.new(0, 0)
        local count, displayed = 0, 0
        for _, tabName in ipairs(names) do
            if tabName ~= "HOME" then
                for _, section in ipairs(pages[tabName].Sections) do
                    for _, entry in ipairs(section:GetSearchEntries(query)) do
                        count = count + 1
                        if displayed < 30 then
                            displayed = displayed + 1
                            local button = U.Button(resultRows, {
                                Size = UDim2.new(1, 0, 0, 43),
                                BackgroundColor3 = Theme.Panel2, BackgroundTransparency = 0.1,
                                Text = "  " .. U.T(tabName) .. "  /  " .. U.T(section.Title)
                                    .. "   •   " .. U.T(entry.Label),
                                Font = Enum.Font.GothamMedium, TextSize = 13,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                                TextColor3 = Theme.Text, ZIndex = 43,
                            })
                            U.Corner(button, 12)
                            button.Activated:Connect(function()
                                showTab(tabName)
                                search.Text = ""
                                task.defer(function()
                                    if unloaded or not entry.Row.Parent then return end
                                    local scrolling = entry.Row:FindFirstAncestorWhichIsA("ScrollingFrame")
                                    if scrolling then
                                        local y = entry.Row.AbsolutePosition.Y
                                            - scrolling.AbsolutePosition.Y
                                            + scrolling.CanvasPosition.Y - 20
                                        scrolling.CanvasPosition = Vector2.new(0, math.max(0, y))
                                    end
                                    entry.Row.BackgroundColor3 = Theme.Accent
                                    entry.Row.BackgroundTransparency = 0.8
                                    U.Tween(TweenService, entry.Row, 0.9, { BackgroundTransparency = 1 })
                                end)
                            end)
                        end
                    end
                end
            end
        end
        resultCount.Text = tostring(count) .. (Config.Language == "RU"
            and " совпадений во всех разделах" or " matches across all tabs")
        globalTitle.Text = U.T("GLOBAL SEARCH")
        resultEmpty.Text = U.T("No matches across pages")
        resultEmpty.Visible = count == 0
    end
    connect(search:GetPropertyChangedSignal("Text"), filterPage)
    local lastLanguage
    local function translate()
        if lastLanguage == Config.Language then return end
        lastLanguage = Config.Language
        U.SetLanguage(lastLanguage)
        language.Text = lastLanguage
        search.PlaceholderText = U.T("Search all settings")
        pageTitle.Text = U.T(currentTab)
        customize.Text = U.T(prefs.Visible and "Back to Home" or "Customize")
        greeting.Text = (lastLanguage == "RU" and "Привет, " or "Welcome, ") .. S.LocalPlayer.DisplayName
        refreshQuiet()
        refreshPrefs()
        filterPage()
    end
    table.insert(refreshers,translate)
    connect(language.Activated,function()
        Config.Language = Config.Language=="RU" and "ENG" or "RU"
        translate()
        self:RefreshControls()
    end)

    showTab = function(name)
        if not pages[name] or (currentTab == name and pages[name].Root.Visible) then return end
        remember()
        currentTab = name
        customize.Visible = name == "HOME"
        language.Position = UDim2.new(1,name=="HOME" and -308 or -418,0.5,-17)
        setPrefs(false)
        pageTitle.Text = U.T(name)
        searchBox.Visible = name ~= "HOME"
        if search.Text ~= "" then search.Text = "" end
        filterPage()
        if name == "HOME" then
            zoom.Scale = 0.76
            U.Tween(TweenService,zoom,0.52,{Scale=1},Enum.EasingStyle.Quint)
        end
        for tabName, tab in pairs(tabs) do
            local active = tabName == name
            tab.Label.TextColor3 = active and Theme.Text or Theme.Muted
            tab.TintIcon(active and Theme.Text or Theme.Accent)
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

    local keys = panel(360,2,342,258,nil,prefs)
    caption(keys,20,14,300,24,"KEYBINDS",12,Theme.Accent)
    local keyList = U.New("ScrollingFrame",keys,{
        Position=UDim2.fromOffset(18,46),Size=UDim2.fromOffset(306,194),BackgroundTransparency=1,
        BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.fromOffset(0,0),
    })
    local count = 0
    api.RegisterBinding = function(label,key)
        if keyLabels[key] then return end
        caption(keyList,2,count*40,174,38,label,12,Theme.Soft)
        local value = caption(keyList,179,count*40,114,38,"",13)
        value.TextXAlignment = Enum.TextXAlignment.Right
        keyLabels[key] = value
        count = count + 1
        keyList.CanvasSize = UDim2.fromOffset(0,count*40)
    end
    local log = panel(360,276,342,220,nil,prefs)
    caption(log,20,14,300,24,"RECENT SEARCHES",12,Theme.Accent)
    local hint = caption(log,20,58,300,22,"No searches this session",13,Theme.Muted)
    table.insert(refreshers,function() hint.Visible = #recent == 0 end)
    for i=1,3 do
        local button = U.Button(log,{
            Position=UDim2.fromOffset(16,50+(i-1)*52), Size=UDim2.fromOffset(310,42),
            Text="",TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,
            BackgroundColor3=Theme.Panel2,TextColor3=Theme.Text,TextSize=12,
        })
        U.Corner(button,14)
        recentButtons[i] = button
        connect(button.Activated,function()
            local item = recent[i]
            if item then showTab(item.tab) search.Text = item.query end
        end)
    end
    for i,name in ipairs({"VISUALS","CONFIG","SETTINGS"}) do
        local shortcut = U.Button(dashboard,{
            Position=UDim2.fromOffset(2+(i-1)*238,408),Size=UDim2.fromOffset(224,88),
            Text="", BackgroundColor3=Theme.Panel2, BackgroundTransparency=0.2,
        })
        U.Corner(shortcut,20)
        local border = U.Stroke(shortcut,Theme.Accent,0.7,1)
        local recolorIcon = drawIcon(shortcut,name)
        addThemeRefresh(function()
            shortcut.BackgroundColor3 = Theme.Panel2
            border.Color = Theme.Accent
            recolorIcon(Theme.Accent)
        end)
        caption(shortcut,49,0,140,88,name:sub(1,1)..name:sub(2):lower(),15)
        caption(shortcut,192,0,24,88,"›",24,Theme.Accent)
        connect(shortcut.MouseEnter,function() U.Tween(TweenService,border,0.16,{Transparency=0.1},Enum.EasingStyle.Quint) end)
        connect(shortcut.MouseLeave,function() U.Tween(TweenService,border,0.16,{Transparency=0.7},Enum.EasingStyle.Quint) end)
        connect(shortcut.Activated,function() showTab(name) end)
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
        U.Corner(button, 22)
        local tabStroke = U.Stroke(button, Theme.Accent, 1, 1)
        local tintIcon = drawIcon(button, name)
        local label = U.Label(button, {
            Position = UDim2.fromOffset(43, 0),
            Size = UDim2.new(1, -48, 1, 0),
            Text = name:sub(1,1) .. name:sub(2):lower(),
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = Theme.Muted,
            ZIndex = 7,
        })
        tabs[name] = { Button = button, TintIcon = tintIcon, Label = label, Y = y, Stroke = tabStroke }
        button.Activated:Connect(function() showTab(name) end)
        button.MouseEnter:Connect(function()
            if currentTab ~= name then
                U.Tween(TweenService, button, 0.16, { BackgroundTransparency = 0.82 })
                U.Tween(TweenService, label, 0.16, { TextColor3 = Theme.Soft })
                tintIcon(Theme.Text)
            end
        end)
        button.MouseLeave:Connect(function()
            if currentTab ~= name then
                U.Tween(TweenService, button, 0.16, { BackgroundTransparency = 1 })
                U.Tween(TweenService, label, 0.16, { TextColor3 = Theme.Muted })
                tintIcon(Theme.Accent)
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
        U.Corner(toast, 21)
        toast.BackgroundColor3 = snow
        U.Gradient(toast, Theme.Background, Theme.Hover, 0)
        local edge = U.New("Frame", toast, {
            Position = UDim2.fromOffset(12, 18),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = color or Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 102,
        })
        U.Corner(edge, 2)
        local label = U.Label(toast, {
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -38, 1, 0),
            Text = tostring(message), TextWrapped = true,
            TextSize = 12,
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
    U.Corner(watermark, 13)
    local watermarkStroke = U.Stroke(watermark, Theme.Border, 0.2, 1)
    local watermarkEdge = U.New("Frame", watermark, {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
    })
    U.Corner(watermarkEdge, 2)
    local watermarkText = U.Label(watermark, {
        Position = UDim2.fromOffset(22, 0),
        Size = UDim2.new(1, -15, 1, 0),
        Text = "MELON X  •  UI  |  -- FPS",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.Soft,
    })

    -- Single-row HUD, drawn locally so the icons need no asset downloads.
    local rgb = Color3.fromRGB
    local lilac, white = rgb(213, 143, 255), rgb(250, 248, 255)
    local function capsule(layer, shadow)
        local frame = U.New("Frame", gui, {
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -110),
            Size = UDim2.fromOffset(748, 48), BorderSizePixel = 0, ZIndex = layer,
            BackgroundColor3 = shadow and rgb(0,0,0) or rgb(255,255,255),
            BackgroundTransparency = shadow and 0.74 or 0.16, Visible = false,
        })
        U.Corner(frame, 24)
        return frame, U.New("UIScale", frame, { Scale = 1 })
    end
    local dockShadow, dockShadowScale = capsule(69, true)
    local miniDock, dockScale = capsule(70, false)
    local dockGradient = U.New("UIGradient", miniDock, {
        Color = Theme.Band, Offset = Vector2.new(-0.09, 0),
    })
    local gradientTween = TweenService:Create(dockGradient,
        TweenInfo.new(6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Offset = Vector2.new(0.09, 0)})
    gradientTween:Play()
    local rim = U.Stroke(miniDock, white, 0.1, 1)
    local dockEdge = U.New("UIGradient", rim, { Color = ColorSequence.new(rgb(176,175,255), rgb(245,145,255)) })

    local function fitDock()
        return math.clamp((gui.AbsoluteSize.X - 24) / 748, 0.1, 1)
    end
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
        dockScale.Scale, dockShadowScale.Scale = fitDock(), fitDock()
        if miniDock.Visible then
            dockTarget = nil
            miniDock.Position = UDim2.new(0.5, 0, 0, 27)
            dockShadow.Position = UDim2.new(0.5, 0, 0, 31)
        end
    end)
    local function label(x, width, size, value, font)
        return U.Label(miniDock, {
            Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(width, 48),
            Text = value, Font = font or Enum.Font.GothamMedium,
            TextSize = size, TextColor3 = white, ZIndex = 72,
        })
    end
    local function hit(x, width, name)
        return U.New("TextButton", miniDock, {
            Name = name, Position = UDim2.fromOffset(x,0), Size = UDim2.fromOffset(width,48),
            Text = "", BackgroundTransparency = 1, AutoButtonColor = false, ZIndex = 74,
        })
    end
    local dockInk = {}
    local function segment(x, y, xx, yy, thickness, color)
        local dx, dy = xx-x, yy-y
        local line = U.New("Frame", miniDock, {
            AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset((x+xx)/2,(y+yy)/2),
            Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+0.6, thickness or 1.7),
            Rotation = math.deg(math.atan2(dy,dx)), BorderSizePixel = 0,
            BackgroundColor3 = color or lilac, ZIndex = 71,
        })
        if not color then table.insert(dockInk,line) end
        U.Corner(line, 1)
    end
    local function path(x, points)
        for i = 1, #points-2, 2 do
            segment(x+points[i], points[i+1], x+points[i+2], points[i+3])
        end
    end
    for _, x in ipairs({222, 483}) do segment(x,11,x,37,1,rgb(125,109,155)) end
    local dockLogo = api.Melon(miniDock, 27, 11, 38, lilac, 71)
    local dockBrand = label(76, 141, 22, api.Wordmark, Enum.Font.GothamMedium)
    dockBrand.RichText = true
    local dockDragHandle = hit(0,222,"Drag")
    path(242,{0,17,18,17,18,29,0,29,0,17})
    segment(251,29,251,32)
    segment(246,32,256,32)
    local dockFps = label(266, 91, 18, "-- FPS")
    path(365,{0,25,6,25,10,16,16,32,20,24,26,24})
    local dockPing = label(398, 83, 18, "-- ms")
    hit(223,259,"OpenMenu").Activated:Connect(function() self:SetVisible(true) end)
    path(500,{0,19,3,13,21,13,21,27,15,33,10,33,5,37,5,33,0,33,0,19})
    path(500,{3,13,3,29,8,29,8,33,12,29,16,29,21,24})
    segment(510,18,510,24,2.5)
    segment(516,18,516,24,2.5)
    label(529,88,16,"defom1ne")
    path(617,{0,24,20,15,16,33,7,27,0,24})
    path(617,{7,27,15,20})
    label(644,100,16,"defom1ne0")
    local function copySocial(label, url)
        local copied = false
        if type(setclipboard) == "function" then
            copied = pcall(setclipboard, url)
        elseif type(toclipboard) == "function" then
            copied = pcall(toclipboard, url)
        end
        if copied then
            self:Notify(label .. " link copied", Theme.Accent)
        else
            self:Notify(url, Theme.Accent)
        end
    end

    hit(487,123,"Twitch").Activated:Connect(function()
        copySocial("Twitch", "https://twitch.tv/defom1ne")
    end)
    hit(610,138,"Telegram").Activated:Connect(function()
        copySocial("Telegram", "https://t.me/defom1ne0")
    end)

    local function animateDock(state)
        if state then
            miniDock.Visible, dockShadow.Visible = true, true
            miniDock.Position = UDim2.new(0.5, 0, 0, -110)
            dockShadow.Position = UDim2.new(0.5, 0, 0, -106)
            dockScale.Scale, dockShadowScale.Scale = fitDock()*0.94, fitDock()*0.94
            U.Tween(TweenService, miniDock, 0.38, {
                Position = UDim2.new(0.5, 0, 0, 27),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadow, 0.38, {
                Position = UDim2.new(0.5, 0, 0, 31),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockScale, 0.38, { Scale = fitDock() }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadowScale, 0.38, { Scale = fitDock() }, Enum.EasingStyle.Quint)
        else
            U.Tween(TweenService, miniDock, 0.24, {
                Position = UDim2.new(0.5, 0, 0, -110),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadow, 0.24, {
                Position = UDim2.new(0.5, 0, 0, -106),
            }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockScale, 0.24, { Scale = fitDock()*0.94 }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, dockShadowScale, 0.24, { Scale = fitDock()*0.94 }, Enum.EasingStyle.Quint)
            task.delay(0.26, function()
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
            enableMenuCursor()
            dragging, dockDragging = false, false
            dragTarget, dockTarget = nil, nil
            animateDock(false)
            watermark.Visible = Config.WatermarkEnabled ~= false
            window.Visible, shadow.Visible = true, true
            local targetScale = fitScale(Config.UIScale)
            windowScale.Scale = targetScale * 0.965
            shadowScale.Scale = windowScale.Scale
            U.Tween(TweenService, windowScale, 0.3, { Scale = targetScale }, Enum.EasingStyle.Quint)
            U.Tween(TweenService, shadowScale, 0.3, { Scale = targetScale }, Enum.EasingStyle.Quint)
        else
            restoreGameCursor()
            dragging, dockDragging = false, false
            dragTarget, dockTarget = nil, nil
            animateDock(true)
            watermark.Visible = false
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
        watermark.Visible = Config.WatermarkEnabled and visible
    end

    function self:CreateSection(pageName, column, title, subtitle)
        local page = pages[pageName]
        if not page or not page.Columns[column] then
            error("Invalid page or column: " .. tostring(pageName))
        end
        local section = Components.CreateSection(page.Columns[column], title, subtitle)
        table.insert(page.Sections,section)
        return section
    end

    function self:RefreshControls()
        for _, fn in ipairs(refreshers) do pcall(fn, false) end
    end

    function self:ResetDefaults()
        for key, value in pairs(api.Defaults) do Config[key] = value end
        Theme:UsePalette(Config.Palette,Config.AccentName)
        self:SetScale(Config.UIScale)
        self:SetCrosshairEnabled(Config.CrosshairEnabled)
        self:SetWatermarkEnabled(Config.WatermarkEnabled)
        self:RefreshControls()
    end

    function self:Unload()
        if unloaded then return end
        unloaded = true
        restoreGameCursor()
        api.Alive = false
        for _, cleanup in ipairs(api.Cleanups or {}) do pcall(cleanup) end
        if api.Cleanups then table.clear(api.Cleanups) end
        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)
        if cursorStepBound then
            pcall(function() RunService:UnbindFromRenderStep(cursorStepName) end)
            cursorStepBound = false
        end
        pcall(function() gradientTween:Cancel() end)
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
            local xLimit = math.max(0, viewport.X / 2 - 374 * fitDock() - 5)
            local yOffset = math.clamp(dockDragOrigin.Y.Offset + delta.Y, 25, math.max(25, viewport.Y - 54))
            local xOffset = math.clamp(dockDragOrigin.X.Offset + delta.X, -xLimit, xLimit)
            dockTarget = UDim2.new(0.5, xOffset, 0, yOffset)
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
        if input.KeyCode == Config.MenuKey and not UIS:GetFocusedTextBox() then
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

    local function applyPalette()
        local ink = Theme.Accent
        surface.Color = ColorSequence.new(Theme.Background,Theme.Hover)
        markerFill.Color = ColorSequence.new(Theme.Panel2,Theme.Hover)
        sidebar.BackgroundColor3 = Theme.Sidebar
        customize.BackgroundColor3,quiet.BackgroundColor3 = Theme.Panel2,Theme.Panel2
        for _,button in ipairs(recentButtons) do button.BackgroundColor3 = Theme.Panel2 end
        language.TextColor3,language.BackgroundColor3,langEdge.Color = ink,Theme.Panel2,ink
        searchBox.BackgroundColor3 = Theme.Panel2
        searchOverlay.BackgroundColor3 = Theme.Background
        searchOverlayEdge.Color = Theme.Accent
        resultScroll.ScrollBarImageColor3 = Theme.Accent
        lensRing.Color,handle.BackgroundColor3 = ink,ink
        headerBrand.TextColor3 = ink
        dockGradient.Color = Theme.Band
        rimGradient.Color = ColorSequence.new(Theme.Soft,ink)
        dockEdge.Color = rimGradient.Color
        for _,piece in ipairs(dockInk) do piece.BackgroundColor3 = ink end
        for _,piece in ipairs(dockLogo) do piece.BackgroundColor3 = ink end
        for _,bar in ipairs(bars) do bar.BackgroundColor3 = ink end
        local title = 'M E L O N <font color="#' .. ink:ToHex() .. '">X</font>'
        sideBrand.Text,homeBrand.Text,dockBrand.Text = title,title,title
        headerStroke.Color = Theme.Accent
        tintBand()
        markerStroke.Color = Theme.Accent
        markerLine.BackgroundColor3 = Theme.Accent
        brandCaption.TextColor3 = Theme.Accent
        for _,part in ipairs(homeLogo) do part.BackgroundColor3 = Theme.Accent end
        refreshQuiet()
        for _, part in ipairs(emblemParts) do part.BackgroundColor3 = Theme.Accent end
        watermarkEdge.BackgroundColor3 = Theme.Accent
        for _, tab in pairs(tabs) do
            tab.Stroke.Color = Theme.Accent
        end
        for _, line in ipairs(crosshairLines) do line.BackgroundColor3 = Theme.Accent end
        for name, tab in pairs(tabs) do
            local active = name == currentTab
            tab.Label.TextColor3 = active and Theme.Text or Theme.Muted
            tab.TintIcon(active and Theme.Text or Theme.Accent)
            tab.Stroke.Transparency = active and 0.72 or 1
        end
        for _, page in pairs(pages) do
            for _, scroll in ipairs(page.Columns) do scroll.ScrollBarImageColor3 = Theme.Accent end
        end
    end
    addThemeRefresh(applyPalette)
    applyPalette()

    local function maintainMenuCursor()
        if unloaded or not visible or not cursorOverrideActive then return end
        pcall(function()
            if not UIS.MouseIconEnabled then
                UIS.MouseIconEnabled = true
            end
            if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then
                UIS.MouseBehavior = Enum.MouseBehavior.Default
            end
        end)
    end
    local cursorBound = pcall(function()
        RunService:BindToRenderStep(
            cursorStepName,
            Enum.RenderPriority.Last.Value,
            maintainMenuCursor
        )
    end)
    cursorStepBound = cursorBound
    if not cursorBound then
        connect(RunService.RenderStepped, maintainMenuCursor)
    end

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
            dockShadow.Position = miniDock.Position + UDim2.fromOffset(0,4)
            if not dockDragging
                and math.abs(miniDock.Position.X.Offset - dockTarget.X.Offset) < 0.5
                and math.abs(miniDock.Position.Y.Offset - dockTarget.Y.Offset) < 0.5 then
                miniDock.Position = dockTarget
                dockShadow.Position = dockTarget + UDim2.fromOffset(0,4)
                dockTarget = nil
            end
        end
        frameCount, elapsed = frameCount + 1, elapsed + dt
        if elapsed >= 0.5 then
            local fps = math.floor(frameCount / elapsed + 0.5)
            watermarkText.Text = string.format("MELON X  •  UI  |  %d FPS", fps)
            dockFps.Text = tostring(fps) .. " FPS"
            if miniDock.Visible or (visible and currentTab == "HOME") then
                local ok, ping = pcall(function()
                    return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
                end)
                dockPing.Text = ok and type(ping) == "number" and string.format("%.0f ms", ping) or "-- ms"
            end
            updateHome(fps,dockPing.Text)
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
    translate()
    showTab("HOME")
    self:SetVisible(true)
    watermark.Visible = Config.WatermarkEnabled ~= false
    return self
end

return Window
