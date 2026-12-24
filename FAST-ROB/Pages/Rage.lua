-- FAST ROB | RAGE movement controls
return function(api, ui)
    local LocalPlayer = api.Services.LocalPlayer
    local UIS = api.Services.UserInputService
    local RunService = api.Services.RunService
    local Config = api.Config

    local enabled = Config.Noclip == true
    local currentCharacter
    local originalCollision = {}

    local tracked, normalSpeed, slowedSpeed

    local function restoreSpeed()
        if tracked and tracked.Parent and tracked.WalkSpeed == slowedSpeed then
            tracked.WalkSpeed = normalSpeed
        end
        tracked, normalSpeed, slowedSpeed = nil, nil, nil
    end

    local function updateSpeed(humanoid)
        if tracked ~= humanoid then
            restoreSpeed()
            tracked = humanoid
        end
        if humanoid and humanoid.WalkSpeed ~= slowedSpeed then
            normalSpeed = humanoid.WalkSpeed
            humanoid.WalkSpeed = normalSpeed * 0.5
            slowedSpeed = humanoid.WalkSpeed
        end
    end

    local function restoreCharacter()
        restoreSpeed()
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
            restoreCharacter()
            currentCharacter = nil
        end

        ui:RefreshControls()
        if not silent then
            ui:Notify(enabled and "Noclip enabled" or "Noclip disabled",
                enabled and api.Theme.Accent or api.Theme.Muted)
        end
    end

    local rage = ui:CreateSection("RAGE", 1, "NOCLIP", "50% WALK SPEED WHILE ACTIVE")
    rage:AddToggle("Enable noclip", "Noclip", false, function(value)
        setEnabled(value)
    end)
    rage:AddKeybind("Noclip toggle key", "NoclipKey")
    rage:Finish()

    local stepConnection = RunService.Stepped:Connect(function()
        if not api.Alive then return end
        if enabled ~= (Config.Noclip == true) then
            setEnabled(Config.Noclip, true)
        end
        if not enabled then return end

        local character = LocalPlayer.Character
        if character ~= currentCharacter then
            restoreCharacter()
            currentCharacter = character
        end
        if not character then return end
        updateSpeed(character:FindFirstChildOfClass("Humanoid"))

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

    local flight
    local function stopFlight()
        if not flight then return end
        local f = flight
        flight = nil
        f.velocity:Destroy()
        f.align:Destroy()
        f.anchor:Destroy()
        if f.hum.Parent then
            f.hum.PlatformStand = false
            f.hum.AutoRotate = f.rotate
            if f.hum.Health > 0 then
                f.hum:ChangeState(Enum.HumanoidStateType.Freefall)
            end
        end
    end

    local function toggleFly(value)
        Config.Fly = value == true
        if not Config.Fly then stopFlight() end
        ui:RefreshControls()
    end

    local fly = ui:CreateSection("RAGE", 2, "FLY", "WASD / SPACE UP / LEFT CTRL DOWN")
    fly:AddToggle("Enable fly", "Fly", false, toggleFly)
    fly:AddKeybind("Fly toggle key", "FlyKey")
    fly:AddSlider("Flight speed", "FlySpeed", 5, 80, 30, 1)
    fly:Finish()

    local function axis(positive, negative)
        return (UIS:IsKeyDown(positive) and 1 or 0) - (UIS:IsKeyDown(negative) and 1 or 0)
    end

    local flyConnection = RunService.Heartbeat:Connect(function()
        if not api.Alive or not Config.Fly then
            stopFlight()
            return
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if flight and (flight.root ~= root or flight.hum ~= hum) then stopFlight() end
        if not root or not hum or hum.Health <= 0 or hum.Sit or root.Anchored then
            stopFlight()
            return
        end
        if not flight then
            if hum.PlatformStand then return end
            local anchor = Instance.new("Attachment", root)
            local velocity = Instance.new("LinearVelocity")
            velocity.Attachment0 = anchor
            velocity.RelativeTo = Enum.ActuatorRelativeTo.World
            velocity.ForceLimitsEnabled = false
            velocity.VectorVelocity = Vector3.zero
            velocity.Parent = root
            local align = Instance.new("AlignOrientation")
            align.Mode = Enum.OrientationAlignmentMode.OneAttachment
            align.Attachment0 = anchor
            align.CFrame = root.CFrame.Rotation
            align.MaxTorque = 100000
            align.Responsiveness = 20
            align.Parent = root
            flight = {hum = hum, root = root, rotate = hum.AutoRotate,
                anchor = anchor, velocity = velocity, align = align}
            hum.AutoRotate = false
            hum.PlatformStand = true
        end
        local camera = workspace.CurrentCamera
        if not camera or ui:IsVisible() or UIS:GetFocusedTextBox() or api.CaptureKeyFor then
            flight.velocity.VectorVelocity = Vector3.zero
            return
        end
        local look = camera.CFrame.LookVector
        local forward = Vector3.new(look.X, 0, look.Z)
        if forward.Magnitude < 0.001 then
            forward = Vector3.yAxis:Cross(camera.CFrame.RightVector)
        end
        forward = forward.Unit
        flight.align.CFrame = CFrame.lookAt(Vector3.zero, forward)
        local key = Enum.KeyCode
        local move = forward * axis(key.W, key.S)
            + forward:Cross(Vector3.yAxis) * axis(key.D, key.A)
            + Vector3.yAxis * axis(key.Space, key.LeftControl)
        flight.velocity.VectorVelocity = move / math.max(1, move.Magnitude)
            * math.clamp(Config.FlySpeed, 5, 80)
    end)

    local inputConnection = UIS.InputBegan:Connect(function(input, processed)
        if not api.Alive or processed or ui:IsVisible()
            or UIS:GetFocusedTextBox() or api.CaptureKeyFor then
            return
        end
        if input.KeyCode == Config.NoclipKey then
            setEnabled(not enabled)
        elseif input.KeyCode == Config.FlyKey then
            toggleFly(not Config.Fly)
        end
    end)

    if enabled then
        setEnabled(true, true)
    end

    table.insert(api.Cleanups, function()
        enabled = false
        Config.Noclip = false
        flyConnection:Disconnect()
        stopFlight()
        stepConnection:Disconnect()
        inputConnection:Disconnect()
        restoreCharacter()
        currentCharacter = nil
    end)
end
