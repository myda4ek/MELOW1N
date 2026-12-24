-- FAST ROB | theme manager
return function()
    local accents = {
        PURPLE = Color3.fromRGB(213, 143, 255),
        PINK = Color3.fromRGB(255, 105, 202),
        CYAN = Color3.fromRGB(91, 201, 255),
        RED = Color3.fromRGB(255, 88, 108),
    }

    local rgb = Color3.fromRGB
    accents.MINT = rgb(104,243,193)
    accents.GOLD = rgb(255,194,106)
    accents.ICE = rgb(219,231,247)
    local palettes = {
        -- name, accent, base, middle, highlight, left edge
        {"Velvet","PURPLE",rgb(13,14,31),rgb(31,19,56),rgb(94,15,109),rgb(36,17,34)},
        {"Glacier","CYAN",rgb(7,17,33),rgb(13,39,68),rgb(12,89,131),rgb(16,35,65)},
        {"Jade","MINT",rgb(6,20,22),rgb(11,45,43),rgb(4,92,74),rgb(14,44,36)},
        {"Sakura","PINK",rgb(26,12,25),rgb(59,24,47),rgb(123,39,78),rgb(53,20,38)},
        {"Amber","GOLD",rgb(24,16,13),rgb(54,33,20),rgb(129,61,19),rgb(49,25,15)},
        {"Carbon","ICE",rgb(13,15,19),rgb(31,35,42),rgb(67,76,91),rgb(29,33,39)},
    }
    local theme = {
        Palettes = palettes, Accents = accents,
        Background = Color3.fromRGB(11, 10, 23),
        Sidebar = Color3.fromRGB(16, 14, 32),
        Panel = Color3.fromRGB(25, 21, 42),
        Panel2 = Color3.fromRGB(45, 36, 67),
        Hover = Color3.fromRGB(75, 46, 103),
        Border = Color3.fromRGB(107, 87, 138),
        Text = Color3.fromRGB(249, 246, 255),
        Soft = Color3.fromRGB(220, 213, 239),
        Muted = Color3.fromRGB(174, 163, 199),
        Good = Color3.fromRGB(111, 231, 170),
        Bad = Color3.fromRGB(255, 96, 116),
        AccentName = "PURPLE",
        Accent = accents.PURPLE,
    }
    local listeners = {}

    function theme:Subscribe(callback)
        table.insert(listeners, callback)
        return callback
    end

    function theme:UsePalette(name, accent)
        local p = palettes[1]
        for _,candidate in ipairs(palettes) do
            if candidate[1] == name then p = candidate break end
        end
        self.Palette = p[1]
        self.Background, self.Middle, self.Highlight = p[3], p[4], p[5]
        self.Sidebar = p[3]:Lerp(p[4],0.24)
        self.Panel2 = p[4]:Lerp(rgb(110,115,138),0.18)
        self.Hover = p[4]:Lerp(p[5],0.55)
        self.Border = p[4]:Lerp(accents[p[2]],0.36)
        self.Band = ColorSequence.new({
            ColorSequenceKeypoint.new(0,p[6]),ColorSequenceKeypoint.new(0.39,p[3]),
            ColorSequenceKeypoint.new(0.7,p[4]),ColorSequenceKeypoint.new(1,p[5]),
        })
        self:SetAccent(accents[accent] and accent or p[2])
    end

    function theme:SetAccent(name)
        if not accents[name] then name = "PURPLE" end
        self.AccentName = name
        self.Accent = accents[name]
        for _, callback in ipairs(listeners) do
            pcall(callback, self)
        end
    end

    function theme:GetAccentNames()
        return { "PURPLE", "PINK", "CYAN", "RED", "MINT", "GOLD", "ICE" }
    end

    theme:UsePalette('Velvet')
    return theme
end
