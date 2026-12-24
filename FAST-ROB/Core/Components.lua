-- MELON X | reusable card controls
local Components = {}

function Components.new(api)
    local U, Theme, Config = api.Utils, api.Theme, api.Config
    local TweenService = api.Services.TweenService

    local function section(parent, title, subtitle)
        local card = U.New("Frame", parent, {
            Size = UDim2.new(1, -8, 0, 58),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
        })
        U.Corner(card, 20)
        card.BackgroundColor3 = Color3.new(1,1,1)
        card.BackgroundTransparency = 0.14
        local surface = U.Gradient(card, Theme.Panel2, Theme.Background, 68)
        local outline = U.Stroke(card, Theme.Border, 0.32, 1)
        local topAccent = U.New("Frame", card, {
            Position = UDim2.fromOffset(16, 15),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
        })
        U.Corner(topAccent, 3)
        local topGradient = U.Gradient(topAccent, Theme.Accent, Theme.Panel2, 0)
        U.Label(card, {
            Position = UDim2.fromOffset(30, 9),
            Size = UDim2.new(1, -44, 0, 18),
            Text = string.upper(title), TextTruncate = Enum.TextTruncate.AtEnd,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = Theme.Text,
        })
        U.Label(card, {
            Position = UDim2.fromOffset(14, 29),
            Size = UDim2.new(1, -28, 0, 13),
            Text = subtitle or "CONFIGURATION", TextTruncate = Enum.TextTruncate.AtEnd,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextColor3 = Theme.Muted,
        })
        local rule = U.New("Frame", card, {
            Position = UDim2.fromOffset(14, 49),
            Size = UDim2.new(1, -28, 0, 1),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
        })

        local rows = U.New("Frame", card, {
            Position = UDim2.fromOffset(11, 57),
            Size = UDim2.new(1, -22, 0, 0),
            BackgroundTransparency = 1,
        })
        local layout = U.New("UIListLayout", rows, {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            rows.Size = UDim2.new(1, -22, 0, layout.AbsoluteContentSize.Y)
            card.Size = UDim2.new(1, -8, 0, 65 + layout.AbsoluteContentSize.Y)
        end)

        local refreshers = {}
        local function registerRefresh(fn)
            table.insert(refreshers, fn)
            table.insert(api.Refreshers, fn)
        end
        Theme:Subscribe(function()
            surface.Color = ColorSequence.new(Theme.Panel2, Theme.Background)
            outline.Color = Theme.Border
            rule.BackgroundColor3 = Theme.Border
            topAccent.BackgroundColor3 = Theme.Accent
            topGradient.Color = ColorSequence.new(Theme.Accent, Theme.Panel2)
            for _, fn in ipairs(refreshers) do pcall(fn, false) end
        end)

        local obj = { Title = title }
        local labels, searchIndex = {}, {}
        function obj:GetSearchEntries(query)
            local results = {}
            local sectionMatch = U.SearchTerms(title .. " " .. (subtitle or "")):find(query, 1, true) ~= nil
            for _, entry in ipairs(searchIndex) do
                if sectionMatch or entry.Terms:find(query, 1, true) then
                    table.insert(results, { Label = entry.Label, Row = entry.Row })
                end
            end
            return results
        end
        function obj:Filter(query)
            local all = query == "" or U.SearchTerms(title):find(query, 1, true)
            local any = false
            for item, name in pairs(labels) do
                item.Visible = all ~= nil or name:find(query, 1, true) ~= nil
                any = any or item.Visible
            end
            card.Visible = any
            return any
        end
        local function row(height, label)
            local item = U.New("Frame", rows, {
                Size = UDim2.new(1, 0, 0, height),
                BackgroundTransparency = 1,
            })
            labels[item] = U.SearchTerms(label)
            table.insert(searchIndex, { Row = item, Label = label, Terms = labels[item] })
            return item
        end

        function obj:AddToggle(labelText, key, defaultValue, callback)
            if Config[key] == nil then Config[key] = defaultValue == true end
            local r = row(29, labelText)
            local label = U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -58, 1, 0),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Soft,
            })
            local switch = U.Button(r, {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -2, 0.5, 0),
                Size = UDim2.fromOffset(39, 21),
                BackgroundColor3 = Theme.Panel2,
                Text = "",
            })
            U.Corner(switch, 20)
            U.Gradient(switch, Color3.fromRGB(198,198,198), Color3.new(1,1,1), 15)
            local stroke = U.Stroke(switch, Theme.Border, 0.2, 1)
            local knob = U.New("Frame", switch, {
                Position = UDim2.fromOffset(3, 3),
                Size = UDim2.fromOffset(15, 15),
                BackgroundColor3 = Theme.Soft,
                BorderSizePixel = 0,
            })
            U.Corner(knob, 20)

            local function refresh(animated)
                local enabled = Config[key] == true
                local pos = UDim2.fromOffset(enabled and 21 or 3, 3)
                local bg = enabled and Theme.Accent or Theme.Panel2
                if animated then
                    U.Tween(TweenService, switch, 0.18, { BackgroundColor3 = bg })
                    U.Tween(TweenService, knob, 0.2, {
                        Position = pos,
                        BackgroundColor3 = enabled and Theme.Text or Theme.Soft,
                    }, Enum.EasingStyle.Back)
                else
                    switch.BackgroundColor3 = bg
                    knob.Position = pos
                    knob.BackgroundColor3 = enabled and Theme.Text or Theme.Soft
                end
                stroke.Color = enabled and Theme.Accent or Theme.Border
                label.TextColor3 = enabled and Theme.Text or Theme.Soft
            end
            switch.Activated:Connect(function()
                Config[key] = not Config[key]
                refresh(true)
                if callback then callback(Config[key]) end
            end)
            registerRefresh(refresh)
            refresh(false)
            return switch
        end

        function obj:AddSlider(labelText, key, minValue, maxValue, defaultValue, step, callback)
            step = step or 1
            if Config[key] == nil then Config[key] = defaultValue end
            local r = row(47, labelText)
            local label = U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -65, 0, 17),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Text,
            })
            local valueText = U.Label(r, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -2, 0, 0),
                Size = UDim2.fromOffset(58, 17),
                Text = tostring(Config[key]),
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Right,
            })
            local rail = U.New("Frame", r, {
                Position = UDim2.fromOffset(2, 31),
                Size = UDim2.new(1, -4, 0, 5),
                BackgroundColor3 = Theme.Panel2,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
            })
            U.Corner(rail, 4)
            local fill = U.New("Frame", rail, {
                Size = UDim2.fromScale(0, 1),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
            })
            U.Corner(fill, 4)
            U.Gradient(fill, Color3.fromRGB(198,198,198), Color3.new(1,1,1), 0)
            local knob = U.New("Frame", rail, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(11, 11),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 3,
            })
            U.Corner(knob, 8)
            local knobStroke = U.Stroke(knob, Theme.Text, 0.12, 1.2)
            local hitbox = U.Button(r, {
                Position = UDim2.fromOffset(0, 22),
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                TextTransparency = 1,
                Text = "",
                ZIndex = 5,
            })

            local function refresh(animated)
                local alpha = math.clamp((Config[key] - minValue) / (maxValue - minValue), 0, 1)
                local fillSize = UDim2.fromScale(alpha, 1)
                local knobPosition = UDim2.fromScale(alpha, 0.5)
                if animated then
                    U.Tween(TweenService, fill, 0.08, { Size = fillSize }, Enum.EasingStyle.Quint)
                    U.Tween(TweenService, knob, 0.08, { Position = knobPosition }, Enum.EasingStyle.Quint)
                else
                    fill.Size = fillSize
                    knob.Position = knobPosition
                end
                valueText.Text = step < 1 and string.format("%.2f", Config[key]) or tostring(Config[key])
                valueText.TextColor3 = Theme.Accent
                label.TextColor3 = Theme.Text
            end
            local function setFromX(x)
                local width = math.max(rail.AbsoluteSize.X, 1)
                local alpha = math.clamp((x - rail.AbsolutePosition.X) / width, 0, 1)
                local raw = minValue + (maxValue - minValue) * alpha
                local value = math.floor(raw / step + 0.5) * step
                if step < 1 then value = math.floor(value * 100 + 0.5) / 100 end
                value = math.clamp(value, minValue, maxValue)
                if Config[key] ~= value then
                    Config[key] = value
                    refresh(true)
                    if callback then callback(value) end
                end
            end
            hitbox.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    api.ActiveSlider = setFromX
                    setFromX(input.Position.X)
                end
            end)
            registerRefresh(refresh)
            Theme:Subscribe(function()
                fill.BackgroundColor3 = Theme.Accent
                rail.BackgroundColor3 = Theme.Panel2
                knob.BackgroundColor3 = Theme.Accent
                knobStroke.Color = Theme.Text
                refresh(false)
            end)
            refresh()
            return hitbox
        end

        function obj:AddDropdown(labelText, key, values, defaultValue, callback)
            if Config[key] == nil then Config[key] = defaultValue or values[1] end
            local r = row(30, labelText)
            U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(0.48, 0, 1, 0),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Soft,
            })
            local button = U.Button(r, {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -2, 0.5, 0),
                Size = UDim2.fromOffset(112, 24),
                BackgroundColor3 = Theme.Panel2,
                Text = "",
            })
            U.Corner(button, 13)
            local outline = U.Stroke(button, Theme.Border, 0.2, 1)
            local valueLabel = U.Label(button, {
                Size = UDim2.fromScale(1, 1),
                Text = tostring(Config[key]),
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Center,
            })
            local function refresh()
                valueLabel.Text = U.T(tostring(Config[key]))
                valueLabel.TextColor3 = Theme.Accent
                outline.Color = Theme.Border
            end
            button.Activated:Connect(function()
                local index = table.find(values, Config[key]) or 0
                Config[key] = values[index % #values + 1]
                refresh()
                if callback then callback(Config[key]) end
            end)
            registerRefresh(refresh)
            refresh()
            return button
        end

        function obj:AddKeybind(labelText, key)
            if api.RegisterBinding then api.RegisterBinding(labelText,key) end
            if Config[key] == nil then Config[key] = Enum.KeyCode.Insert end
            local r = row(30, labelText)
            U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(0.48, 0, 1, 0),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Soft,
            })
            local button = U.Button(r, {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -2, 0.5, 0),
                Size = UDim2.fromOffset(112, 24),
                BackgroundColor3 = Theme.Panel2,
                Text = "[ " .. (Config[key] == Enum.UserInputType.MouseButton2 and "RMB" or Config[key].Name) .. " ]",
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Theme.Accent,
            })
            U.Corner(button, 13)
            U.Stroke(button, Theme.Border, 0.2, 1)
            local function refresh()
                local displayName = Config[key] == Enum.UserInputType.MouseButton2 and "RMB" or Config[key].Name
                button.Text = api.CaptureKeyFor == key and "[ PRESS KEY ]" or "[ " .. displayName .. " ]"
                button.TextColor3 = Theme.Accent
            end
            button.Activated:Connect(function()
                api.CaptureKeyFor = key
                refresh()
                api.Notify("Press a key; ESC cancels", Theme.Accent)
            end)
            registerRefresh(refresh)
        end


        function obj:AddTextbox(labelText, defaultValue, placeholderText, callback)
            local r = row(34, labelText)
            U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(0.43, 0, 1, 0),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Soft,
            })
            local currentText = tostring(defaultValue or "")
            local input = U.New("TextBox", r, {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -2, 0.5, 0),
                Size = UDim2.fromOffset(132, 26),
                BackgroundColor3 = Theme.Panel2,
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                Text = currentText,
                PlaceholderText = placeholderText or "Enter value",
                PlaceholderColor3 = Theme.Muted,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Center,
            })
            U.Corner(input, 12)
            local outline = U.Stroke(input, Theme.Border, 0.25, 1)
            input.Focused:Connect(function()
                outline.Color = Theme.Accent
            end)
            input.FocusLost:Connect(function()
                outline.Color = Theme.Border
                currentText = input.Text
                if callback then callback(currentText) end
            end)
            registerRefresh(function()
                if not input:IsFocused() then
                    input.Text = currentText
                end
            end)
            return input
        end

        function obj:AddLogViewer(labelText, height)
            local r = row(height or 190, labelText)
            U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -4, 0, 18),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Soft,
            })
            local output = U.New("TextBox", r, {
                Position = UDim2.fromOffset(2, 21),
                Size = UDim2.new(1, -4, 1, -23),
                BackgroundColor3 = Theme.Panel2,
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                MultiLine = true,
                TextEditable = false,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Text = "",
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Theme.Text,
            })
            U.Corner(output, 12)
            U.Stroke(output, Theme.Border, 0.25, 1)
            return { SetText = function(_, value)
                output.Text = tostring(value or "")
                output.CursorPosition = -1
            end }
        end

        function obj:AddButton(labelText, buttonText, callback, danger)
            local r = row(33, labelText)
            U.Label(r, {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -94, 1, 0),
                Text = labelText, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                TextColor3 = Theme.Soft,
            })
            local button = U.Button(r, {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -2, 0.5, 0),
                Size = UDim2.fromOffset(82, 25),
                BackgroundColor3 = Theme.Panel2,
                Text = buttonText,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextColor3 = danger and Theme.Bad or Theme.Accent,
            })
            U.Corner(button, 13)
            local outline = U.Stroke(button, danger and Theme.Bad or Theme.Accent, 0.35, 1)
            button.MouseEnter:Connect(function()
                U.Tween(TweenService, button, 0.13, { BackgroundColor3 = Theme.Hover })
            end)
            button.MouseLeave:Connect(function()
                U.Tween(TweenService, button, 0.13, { BackgroundColor3 = Theme.Panel2 })
            end)
            button.Activated:Connect(callback)
            Theme:Subscribe(function()
                button.TextColor3 = danger and Theme.Bad or Theme.Accent
                outline.Color = danger and Theme.Bad or Theme.Accent
            end)
        end

        function obj:AddPreview(label, height)
            return row(height,label)
        end

        function obj:Finish()
            rows.Size = UDim2.new(1, -22, 0, layout.AbsoluteContentSize.Y)
            card.Size = UDim2.new(1, -8, 0, 65 + layout.AbsoluteContentSize.Y)
        end
        return obj
    end

    return { CreateSection = section }
end

return Components
