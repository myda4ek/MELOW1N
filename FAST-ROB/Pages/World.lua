-- Camera FOV and saved environment preferences.
return function(api, ui)
    local world = ui:CreateSection("WORLD", 1, "CAMERA & ENVIRONMENT", "LIVE CAMERA FOV")
    world:AddToggle("Enable custom camera FOV", "CustomFOV", false, function()
        if api.RefreshCameraFOV then api.RefreshCameraFOV() end
    end)
    world:AddSlider("Camera FOV", "CameraFOV", 40, 120, 90, 1, function()
        if api.RefreshCameraFOV then api.RefreshCameraFOV() end
    end)
    world:AddButton("Apply camera FOV now", "APPLY", function()
        if api.RefreshCameraFOV then
            api.RefreshCameraFOV()
            ui:Notify("Camera FOV applied", api.Theme.Accent)
        else
            ui:Notify("Camera module is not ready", api.Theme.Muted)
        end
    end)
    world:AddToggle("Fullbright preference", "Fullbright", false)
    world:AddToggle("Remove fog preference", "RemoveFog", false)
    world:Finish()

    local cfg, scene = api.Config, api.Services.Workspace
    local lighting = game:GetService("Lighting")
    local styles = {
        Glacier = {14, 0, Color3.fromRGB(213,237,255)},
        Sunset = {17.8, 500, Color3.fromRGB(255,205,175)},
        Midnight = {0.4, 5000, Color3.fromRGB(188,195,255)},
    }
    local saved, sky, grade, snow, emitter, follow, active
    local function restore()
        if not saved then return end
        sky:Destroy()
        grade:Destroy()
        lighting.ClockTime = saved.hour
        for _,item in ipairs(saved.skies) do
            if not item.Parent then pcall(function() item.Parent = lighting end) end
        end
        saved, active = nil, nil
    end
    local function skyChanged()
        local p = styles[cfg.SkyStyle]
        if not p then restore() return end
        if active == p then return end
        if not saved then
            saved = {hour=lighting.ClockTime, skies={}}
            sky = Instance.new("Sky")
            grade = Instance.new("ColorCorrectionEffect")
            for _,item in ipairs(lighting:GetChildren()) do
                if item:IsA("Sky") then
                    table.insert(saved.skies,item)
                    item.Parent = nil
                end
            end
            sky.Parent, grade.Parent = lighting, lighting
        end
        lighting.ClockTime, sky.StarCount, grade.TintColor = p[1],p[2],p[3]
        active = p
    end
    local function stopSnow()
        if follow then follow:Disconnect() follow = nil end
        if snow then snow:Destroy() snow, emitter = nil,nil end
    end
    local function snowChanged()
        if not cfg.SnowEnabled then stopSnow() return end
        if not snow then
            snow = Instance.new("Part")
            snow.Name = "MelonSnow"
            snow.Anchored, snow.CanCollide, snow.CanTouch, snow.CanQuery = true,false,false,false
            snow.Transparency, snow.CastShadow = 1,false
            snow.Size = Vector3.new(50,0.2,50)
            emitter = Instance.new("ParticleEmitter")
            emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            emitter.EmissionDirection = Enum.NormalId.Bottom
            emitter.Speed = NumberRange.new(6,10)
            emitter.Lifetime = NumberRange.new(3,4)
            emitter.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0,0.04),
                NumberSequenceKeypoint.new(0.15,0.19,0.07),
                NumberSequenceKeypoint.new(0.8,0.16,0.05),
                NumberSequenceKeypoint.new(1,0),
            })
            emitter.SpreadAngle = Vector2.new(12,12)
            emitter.LightInfluence = 0.15
            emitter.Acceleration = Vector3.new(1,-0.4,0.5)
            emitter.Parent = snow
            local nextWind = 0
            local function track()
                local t = time()
                if t >= nextWind then
                    nextWind = t + 0.1
                    local breeze = cfg.SnowWind and 1 or 0
                    emitter.Acceleration = Vector3.new(breeze*1.5*math.sin(t*0.66),-0.4,breeze*math.cos(t*0.41))
                end
                local cam = scene.CurrentCamera
                emitter.Enabled = cam ~= nil
                if cam then snow.Position = cam.CFrame.Position + Vector3.new(0,17,0) end
            end
            track()
            snow.Parent = scene
            follow = api.Services.RunService.RenderStepped:Connect(track)
        end
        emitter.Rate = math.clamp(tonumber(cfg.SnowRate) or 100,10,240)
    end
    local weather = ui:CreateSection("WORLD",2,"SKYBOX & SNOW","LOCAL WEATHER")
    weather:AddDropdown("Skybox","SkyStyle",{"Original","Glacier","Sunset","Midnight"},"Original",skyChanged)
    weather:AddToggle("Snow","SnowEnabled",false,snowChanged)
    weather:AddToggle("Gentle wind","SnowWind",true)
    weather:AddSlider("Snow intensity","SnowRate",10,240,100,10,snowChanged)
    weather:AddButton("Restore weather","RESET",function()
        cfg.SnowWind = true
        cfg.SkyStyle,cfg.SnowEnabled,cfg.SnowRate = "Original",false,100
        restore()
        stopSnow()
        ui:RefreshControls()
    end)
    weather:Finish()
    table.insert(api.Refreshers,skyChanged)
    table.insert(api.Refreshers,snowChanged)
    table.insert(api.Cleanups,function() stopSnow() restore() end)
    skyChanged()
    snowChanged()

    local movement = ui:CreateSection("WORLD", 2, "MOVEMENT PRESET", "SAVED VALUES ONLY")
    movement:AddToggle("Custom speed preference", "CustomSpeed", false)
    movement:AddSlider("Walk speed value", "WalkSpeed", 16, 150, 32, 1)
    movement:AddToggle("Custom jump preference", "CustomJump", false)
    movement:AddSlider("Jump power value", "JumpPower", 50, 250, 80, 1)
    movement:Finish()
end
