-- FAST ROB | reversible local Redux color effects
-- Never edits the game's existing Lighting effects or world geometry.
return function(api)
    local Lighting = game:GetService("Lighting")
    local Config = api.Config

    local grading = Instance.new("ColorCorrectionEffect")
    grading.Name = "FASTROB_Redux_Grading"
    grading.Enabled = false
    grading.Parent = Lighting

    local bloom = Instance.new("BloomEffect")
    bloom.Name = "FASTROB_Redux_Bloom"
    bloom.Enabled = false
    bloom.Parent = Lighting

    local rays = Instance.new("SunRaysEffect")
    rays.Name = "FASTROB_Redux_Rays"
    rays.Enabled = false
    rays.Parent = Lighting

    local tint = Color3.fromRGB
    local presets = {
        Clean = {
            brightness = 0.025, contrast = 0.06, saturation = 0.04,
            color = tint(255, 255, 255), bloom = 0.10,
        },
        Vibrant = {
            brightness = 0.035, contrast = 0.12, saturation = 0.28,
            color = tint(255, 244, 255), bloom = 0.20,
        },
        Cinematic = {
            brightness = -0.035, contrast = 0.22, saturation = -0.12,
            color = tint(217, 235, 255), bloom = 0.17,
        },
        Noir = {
            brightness = -0.02, contrast = 0.23, saturation = -1,
            color = tint(247, 247, 255), bloom = 0.04,
        },
        Frost = {
            brightness = 0.015, contrast = 0.11, saturation = -0.16,
            color = tint(191, 224, 255), bloom = 0.15,
        },
        Sunset = {
            brightness = 0.045, contrast = 0.12, saturation = 0.16,
            color = tint(255, 216, 184), bloom = 0.22,
        },
    }

    local function apply()
        if not api.Alive or not grading.Parent then return end
        local enabled = Config.ReduxEnabled == true
        grading.Enabled = enabled
        bloom.Enabled = enabled and Config.ReduxBloom == true
        rays.Enabled = enabled and Config.ReduxSunRays == true
        if not enabled then return end

        local preset = presets[Config.ReduxPreset] or presets.Clean
        local strength = math.clamp(tonumber(Config.ReduxIntensity) or 65, 0, 100) / 100
        grading.Brightness = preset.brightness * strength
        grading.Contrast = preset.contrast * strength
        grading.Saturation = preset.saturation * strength
        grading.TintColor = Color3.new(1, 1, 1):Lerp(preset.color, strength)

        bloom.Intensity = preset.bloom * strength
        bloom.Size = 24
        bloom.Threshold = 1.1

        rays.Intensity = 0.06 * strength
        rays.Spread = 0.8
    end

    api.ApplyRedux = apply
    table.insert(api.Refreshers, apply)
    table.insert(api.Cleanups, function()
        api.ApplyRedux = nil
        grading:Destroy()
        bloom:Destroy()
        rays:Destroy()
    end)
    apply()
end
