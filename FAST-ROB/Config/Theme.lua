-- FAST ROB | theme manager
return function()
    local accents = {
        PURPLE = Color3.fromRGB(163, 105, 255),
        PINK = Color3.fromRGB(255, 105, 202),
        CYAN = Color3.fromRGB(91, 201, 255),
        RED = Color3.fromRGB(255, 88, 108),
    }

    local theme = {
        Background = Color3.fromRGB(12, 9, 19),
        Sidebar = Color3.fromRGB(15, 11, 24),
        Panel = Color3.fromRGB(22, 17, 34),
        Panel2 = Color3.fromRGB(33, 25, 50),
        Hover = Color3.fromRGB(48, 35, 70),
        Border = Color3.fromRGB(69, 53, 96),
        Text = Color3.fromRGB(249, 246, 255),
        Soft = Color3.fromRGB(191, 180, 214),
        Muted = Color3.fromRGB(132, 119, 158),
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
