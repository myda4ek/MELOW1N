-- FAST ROB | theme manager
return function()
    local accents = {
        PURPLE = Color3.fromRGB(166, 112, 255),
        PINK = Color3.fromRGB(255, 96, 190),
        CYAN = Color3.fromRGB(93, 205, 255),
        RED = Color3.fromRGB(255, 88, 108),
    }

    local theme = {
        Background = Color3.fromRGB(12, 11, 18),
        Sidebar = Color3.fromRGB(16, 14, 24),
        Panel = Color3.fromRGB(22, 19, 32),
        Panel2 = Color3.fromRGB(30, 25, 43),
        Hover = Color3.fromRGB(42, 34, 59),
        Border = Color3.fromRGB(57, 47, 77),
        Text = Color3.fromRGB(246, 242, 255),
        Soft = Color3.fromRGB(180, 170, 199),
        Muted = Color3.fromRGB(116, 106, 137),
        Good = Color3.fromRGB(105, 231, 158),
        Bad = Color3.fromRGB(255, 96, 116),
        AccentName = "PURPLE",
        Accent = accents.PURPLE,
    }
    local listeners = {}

    function theme:Subscribe(callback)
        table.insert(listeners, callback)
        return callback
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
        return { "PURPLE", "PINK", "CYAN", "RED" }
    end

    return theme
end
