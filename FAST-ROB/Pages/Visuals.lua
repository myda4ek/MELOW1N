-- FAST ROB | player ESP, chams and local HUD
return function(api, ui)
    local esp = ui:CreateSection("VISUALS", 1, "PLAYER ESP", "CLIENT-SIDE PLAYER VISUALS")
    esp:AddToggle("Enable player ESP", "PlayerESP", false)
    esp:AddToggle("Bounding boxes", "Boxes", true)
    esp:AddToggle("Player names", "Names", true)
    esp:AddToggle("Player dollar amount", "PlayerMoneyESP", true)
    esp:AddToggle("Distance", "Distance", true)
    esp:AddToggle("Health bar", "HealthBar", true)
    esp:AddToggle("Chams / through-wall highlight", "Chams", false)
    esp:AddSlider("Max distance", "MaxDistance", 100, 5000, 1500, 50)
    esp:Finish()

    local hud = ui:CreateSection("VISUALS", 2, "SCREEN HUD", "LOCAL DISPLAY ELEMENTS")
    hud:AddToggle("Center crosshair", "CrosshairEnabled", true, function(value)
        ui:SetCrosshairEnabled(value)
    end)
    hud:AddSlider("Crosshair length", "CrosshairLength", 2, 24, 8, 1, function()
        ui:SetCrosshairEnabled(api.Config.CrosshairEnabled)
    end)
    hud:AddSlider("Crosshair gap", "CrosshairGap", 0, 24, 5, 1, function()
        ui:SetCrosshairEnabled(api.Config.CrosshairEnabled)
    end)
    hud:AddToggle("Watermark", "WatermarkEnabled", true, function(value)
        ui:SetWatermarkEnabled(value)
    end)
    hud:Finish()

    local cfg,U,S = api.Config,api.Utils,api.Services
    local colors = api.Theme:GetAccentNames()
    table.insert(colors,1,"Theme")
    local function color(name) return api.Theme.Accents[name] or api.Theme.Accent end
    local traces = ui:CreateSection("VISUALS",2,"BULLET TRACERS","LOCAL EFFECTS")
    traces:AddToggle("My shots","OwnTraces",false,function() api.SyncTraces() end)
    traces:AddDropdown("My color","OwnColor",colors,"Theme")
    traces:AddToggle("Enemy shots","EnemyTraces",false,function() api.SyncTraces() end)
    traces:AddDropdown("Enemy color","EnemyColor",colors,"RED")
    traces:AddSlider("Trail time (s)","TraceTime",0.1,1,0.35,0.05)
    traces:AddToggle("Hit rings","HitRings",false,function() api.SyncTraces() end)
    traces:AddDropdown("Ring color","RingColor",colors,"GOLD")
    traces:AddSlider("Ring time (s)","RingTime",0.2,3,1.2,0.1)
    local sample = traces:AddPreview("Bullet tracers preview",64)
    local function ring(parent,position)
        local circle = U.New("Frame",parent,{AnchorPoint=Vector2.new(0.5,0.5),Position=position,
            Size=UDim2.fromOffset(7,7),BackgroundTransparency=1})
        U.Corner(circle,30)
        local stroke = U.Stroke(circle,color(cfg.RingColor),0,2)
        U.Tween(S.TweenService,circle,cfg.RingTime,{Size=UDim2.fromOffset(28,28)})
        U.Tween(S.TweenService,stroke,cfg.RingTime,{Transparency=1})
        game:GetService("Debris"):AddItem(circle,cfg.RingTime+0.1)
    end
    local function demo()
        for i,key in ipairs({"OwnColor","EnemyColor"}) do
            local line = U.New("Frame",sample,{Position=UDim2.fromOffset(10,i*30-16),
                Size=UDim2.fromOffset(1,3),BackgroundColor3=color(cfg[key]),BorderSizePixel=0})
            U.Corner(line,2)
            U.Tween(S.TweenService,line,0.16,{Size=UDim2.new(1,-36,0,3)})
            task.delay(0.16,function()
                if not line.Parent then return end
                ring(sample,UDim2.new(1,-26,0,i*30-15))
                U.Tween(S.TweenService,line,cfg.TraceTime,{BackgroundTransparency=1})
                game:GetService("Debris"):AddItem(line,cfg.TraceTime+0.1)
            end)
        end
    end
    traces:AddButton("Preview colors","PLAY",demo)
    traces:Finish()

    local effects = U.New("Folder",S.Workspace,{Name="MelonShotEffects"})
    local function draw(shooter,a,b,hitPlayer)
        if not shooter or typeof(a)~="Vector3" or typeof(b)~="Vector3" then return end
        local me = S.LocalPlayer
        local mine = shooter == me
        if not mine and me.Team and shooter.Team==me.Team and not me.Neutral and not shooter.Neutral then return end
        local trail = (mine and cfg.OwnTraces) or (not mine and cfg.EnemyTraces)
        local mark = cfg.HitRings and hitPlayer and hitPlayer ~= shooter
        if not trail and not mark then return end
        local holder = U.New("Part",effects,{Anchored=true,Transparency=1,CanCollide=false,
            CanTouch=false,CanQuery=false,CastShadow=false,Size=Vector3.new(0.05,0.05,0.05),Position=b})
        game:GetService("Debris"):AddItem(holder,math.max(cfg.TraceTime,cfg.RingTime)+0.1)
        if trail then
            local beam = U.New("Beam",holder,{
                Attachment0=U.New("Attachment",holder,{Position=a-b}),
                Attachment1=U.New("Attachment",holder,{}),FaceCamera=true,
                Color=ColorSequence.new(color(mine and cfg.OwnColor or cfg.EnemyColor)),
                Width0=0.055,Width1=0.025,LightEmission=0.8,LightInfluence=0})
            U.Tween(S.TweenService,beam,cfg.TraceTime,{Width0=0,Width1=0})
            game:GetService("Debris"):AddItem(beam,cfg.TraceTime)
        end
        if mark then
            local bill = U.New("BillboardGui",holder,{Adornee=holder,AlwaysOnTop=false,Size=UDim2.fromOffset(36,36)})
            ring(bill,UDim2.fromScale(0.5,0.5))
        end
    end
    -- Only use published visual data. Never infer a hit from proximity.
    api.ShowShotEffect = draw
    local listener
    local function observe(item)
        if not item:IsA("Beam") or item:IsDescendantOf(effects) then return end
        local name = item.Name:lower()
        if name ~= "bullettracer" and name ~= "tracer" and name ~= "bulletbeam" then return end
        local a,b = item.Attachment0,item.Attachment1
        if not item.Enabled or not a or not b then return end
        local id = tonumber(item:GetAttribute("ShooterUserId"))
        local shooter = id and S.Players:GetPlayerByUserId(id)
        if not shooter then
            local model = a:FindFirstAncestorOfClass("Model")
            if model then shooter = S.Players:GetPlayerFromCharacter(model) end
        end
        if not shooter then return end
        local hit = tonumber(item:GetAttribute("HitUserId"))
        draw(shooter,a.WorldPosition,b.WorldPosition,hit and S.Players:GetPlayerByUserId(hit))
    end
    local function sync()
        if cfg.OwnTraces or cfg.EnemyTraces or cfg.HitRings then
            if not listener then listener = S.Workspace.DescendantAdded:Connect(observe) end
        elseif listener then
            listener:Disconnect()
            listener = nil
            effects:ClearAllChildren()
        end
    end
    api.SyncTraces = sync
    table.insert(api.Refreshers,sync)
    table.insert(api.Cleanups,function()
        if listener then listener:Disconnect() end
        effects:Destroy()
        api.ShowShotEffect,api.SyncTraces = nil,nil
    end)
    sync()

    local wallet = ui:CreateSection("VISUALS", 1, "WALLET DISPLAY", "YOUR IN-GAME DOLLAR BALANCE")
    wallet:AddToggle("Dollar counter", "MoneyHUD", false, function(value)
        if api.SetMoneyHUD then api.SetMoneyHUD(value) end
    end)
    wallet:AddButton("Rescan money source", "SCAN", function()
        if api.RefreshMoneyHUD then
            api.RefreshMoneyHUD()
        else
            ui:Notify("Money HUD is not ready", api.Theme.Muted)
        end
    end)
    wallet:Finish()

    local preview = ui:CreateSection("VISUALS", 2, "PREVIEW", "LOCAL HUD")
    preview:AddButton("Show crosshair", "SHOW", function()
        api.Config.CrosshairEnabled = true
        ui:SetCrosshairEnabled(true)
        ui:RefreshControls()
    end)
    preview:AddButton("Hide crosshair", "HIDE", function()
        api.Config.CrosshairEnabled = false
        ui:SetCrosshairEnabled(false)
        ui:RefreshControls()
    end)
    preview:Finish()
end
