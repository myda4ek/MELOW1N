-- FAST ROB | common Roblox UI helpers
local U = {}

function U.New(className, parent, props)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

function U.Corner(parent, radius)
    return U.New("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 8),
    })
end

function U.Stroke(parent, color, transparency, thickness)
    return U.New("UIStroke", parent, {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

function U.Label(parent, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.BorderSizePixel = 0
    props.Font = props.Font or Enum.Font.Gotham
    props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
    props.TextSize = props.TextSize or 12
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
    return U.New("TextLabel", parent, props)
end

function U.Button(parent, props)
    props = props or {}
    props.BorderSizePixel = 0
    props.AutoButtonColor = false
    props.Font = props.Font or Enum.Font.Gotham
    props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
    props.TextSize = props.TextSize or 12
    return U.New("TextButton", parent, props)
end

function U.Tween(service, object, duration, props, style)
    if not object or not object.Parent then return end
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        Enum.EasingDirection.Out
    )
    local tween = service:Create(object, info, props)
    tween:Play()
    return tween
end

function U.Gradient(parent, colorA, colorB, rotation)
    return U.New("UIGradient", parent, {
        Color = ColorSequence.new(colorA, colorB),
        Rotation = rotation or 0,
    })
end

return U
