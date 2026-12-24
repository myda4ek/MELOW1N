-- FAST ROB | theme manager
return function()
    local accents = {
        PURPLE = Color3.fromRGB(213, 143, 255),
        PINK = Color3.fromRGB(255, 105, 202),
        CYAN = Color3.fromRGB(91, 201, 255),
        RED = Color3.fromRGB(255, 88, 108),
    }

    local theme = {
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
