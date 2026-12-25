-- FAST ROB | optional reversible client-side FPS Boost
-- Work is spread over frames. Character cosmetics and Redux effects are preserved.
return function(api)
    local Workspace = api.Services.Workspace
    local Lighting = game:GetService("Lighting")
    local Players = api.Services.Players
    local cfg = api.Config

    local saved = setmetatable({}, {__mode = "k"})
    local revision = 0
    local running = false
    local lastEnabled, lastPreset

    local function change(obj, property, value)
        if not obj or not obj.Parent then return end
        local ok, current = pcall(function() return obj[property] end)
        if not ok or current == value then return end
        local props = saved[obj]
        if not props then
            props = {}
            saved[obj] = props
        end
        if not props[property] then
            props[property] = {old = current, applied = value}
        else
            props[property].applied = value
        end
        pcall(function() obj[property] = value end)
    end

    local function restoreAll()
        for object, props in pairs(saved) do
            if object and object.Parent then
                for property, state in pairs(props) do
                    pcall(function()
                        -- Do not undo an unrelated game's subsequent change.
                        if object[property] == state.applied then
                            object[property] = state.old
                        end
                    end)
                end
            end
            saved[object] = nil
        end
    end

    local function isPlayerCharacterPart(object)
        local parent = object
        while parent and parent ~= Workspace do
            if parent:IsA("Model") and Players:GetPlayerFromCharacter(parent) then
                return true
            end
            parent = parent.Parent
        end
        return false
    end

    local function optimise(object, preset)
        if not object.Parent or isPlayerCharacterPart(object) then return end
        if object:IsA("ParticleEmitter") or object:IsA("Smoke")
            or object:IsA("Fire") or object:IsA("Sparkles") then
            change(object, "Enabled", false)
        end

        if preset == "Balanced" or preset == "Maximum" then
            if object:IsA("Trail") or object:IsA("Beam") then
                change(object, "Enabled", false)
            elseif object:IsA("BasePart") then
                change(object, "CastShadow", false)
            elseif object:IsA("PointLight") or object:IsA("SpotLight")
                or object:IsA("SurfaceLight") then
                change(object, "Shadows", false)
            end
        end

        if preset == "Maximum" then
            if object:IsA("Texture") or object:IsA("Decal") then
                change(object, "Transparency", 1)
            elseif object:IsA("PointLight") or object:IsA("SpotLight")
                or object:IsA("SurfaceLight") then
                change(object, "Enabled", false)
            end
        end
    end

    local function scan(version, preset)
        local instances = Workspace:GetDescendants()
        for index, object in ipairs(instances) do
            if version ~= revision or not api.Alive then return end
            optimise(object, preset)
            if index % 200 == 0 then task.wait() end
        end
    end

    local function apply()
        local enabled = cfg.FPSBoost == true
        local preset = cfg.FPSBoostPreset
        if preset ~= "Light" and preset ~= "Balanced" and preset ~= "Maximum" then
            preset = "Balanced"
        end
        if lastEnabled == enabled and lastPreset == preset then return end
        lastEnabled, lastPreset = enabled, preset
        revision = revision + 1
        restoreAll()
        if not enabled or not api.Alive then return end

        if preset ~= "Light" then
            change(Lighting, "GlobalShadows", false)
        end
        if preset == "Maximum" then
            local terrain = Workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                change(terrain, "WaterWaveSize", 0)
                change(terrain, "WaterWaveSpeed", 0)
                change(terrain, "WaterReflectance", 0)
            end
        end
        local thisVersion = revision
        task.spawn(function() scan(thisVersion, preset) end)
    end

    local descendantAdded = Workspace.DescendantAdded:Connect(function(object)
        if not api.Alive or cfg.FPSBoost ~= true then return end
        local preset = cfg.FPSBoostPreset
        if preset ~= "Light" and preset ~= "Maximum" then preset = "Balanced" end
        optimise(object, preset)
    end)

    api.ApplyFPSBoost = apply
    table.insert(api.Refreshers, apply)
    table.insert(api.Cleanups, function()
        revision = revision + 1
        descendantAdded:Disconnect()
        restoreAll()
        api.ApplyFPSBoost = nil
    end)
    apply()
end
