-- FAST ROB | local config persistence
return function(HttpService, executorEnv)
    local env = executorEnv or _G
    local folder = "FASTROB"
    local configFolder = folder .. "/configs"
    local memory = env.FASTROB_CONFIG_CACHE
    if type(memory) ~= "table" then
        memory = { named = {} }
        env.FASTROB_CONFIG_CACHE = memory
    end
    memory.named = type(memory.named) == "table" and memory.named or {}

    local function getFunction(name)
        local value = env[name]
        if type(value) ~= "function" then value = _G[name] end
        return type(value) == "function" and value or nil
    end

    local function cleanName(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        name = name:gsub("[^%w_%-]", "_"):sub(1, 32)
        return name
    end

    local function enumRecord(value)
        local enumType = tostring(value.EnumType):match("^Enum%.(.+)$")
        if not enumType then return nil end
        return { __fastrobEnum = enumType, name = value.Name }
    end

    local function pack(config)
        local result = { noclipKeyVersion = 2 }
        for key, value in pairs(config) do
            local kind = typeof(value)
            if kind == "EnumItem" then
                result[key] = enumRecord(value)
            elseif kind == "boolean" or kind == "number" or kind == "string" then
                result[key] = value
            end
        end
        return result
    end

    local function unpackInto(config, defaults, data)
        if type(data) ~= "table" then return false end
        local count = 0
        for key, defaultValue in pairs(defaults) do
            local value = data[key]
            if type(value) == "table" and value.__fastrobEnum then
                local enumType = Enum[value.__fastrobEnum]
                local enumValue = enumType and enumType[value.name]
                if typeof(defaultValue) == "EnumItem" and enumValue and typeof(enumValue) == "EnumItem"
                    and enumValue.EnumType == defaultValue.EnumType then
                    if key == "NoclipKey" and data.noclipKeyVersion == nil and enumValue == Enum.KeyCode.N then
                        enumValue = defaultValue
                    end
                    config[key] = enumValue
                    count = count + 1
                end
            elseif type(defaultValue) == "boolean" and type(value) == "boolean" then
                config[key] = value
                count = count + 1
            elseif type(defaultValue) == "number" and type(value) == "number" then
                config[key] = value
                count = count + 1
            elseif type(defaultValue) == "string" and type(value) == "string" then
                config[key] = value
                count = count + 1
            end
        end
        return count > 0
    end

    local function ensureFolders()
        local makefolder = getFunction("makefolder")
        local isfolder = getFunction("isfolder")
        if not makefolder then return false end
        if isfolder then
            local ok, exists = pcall(isfolder, folder)
            if not ok or not exists then pcall(makefolder, folder) end
            local ok2, exists2 = pcall(isfolder, configFolder)
            if not ok2 or not exists2 then pcall(makefolder, configFolder) end
        else
            pcall(makefolder, folder)
            pcall(makefolder, configFolder)
        end
        return true
    end

    local function readText(path, memoryKey)
        local readfile = getFunction("readfile")
        local isfile = getFunction("isfile")
        if readfile then
            local allowed = true
            if isfile then
                local ok, exists = pcall(isfile, path)
                allowed = ok and exists == true
            end
            if allowed then
                local ok, value = pcall(readfile, path)
                if ok and type(value) == "string" then return value, "FILE" end
            end
        end
        local value = memory[memoryKey]
        if type(value) == "string" then return value, "SESSION" end
        return nil, "EMPTY"
    end

    local function writeText(path, memoryKey, value)
        local writefile = getFunction("writefile")
        if writefile then
            ensureFolders()
            local ok, result = pcall(writefile, path, value)
            if ok and result ~= false then
                memory[memoryKey] = value
                return true, "FILE"
            end
        end
        memory[memoryKey] = value
        return true, "SESSION"
    end

    local Store = {
        FileStorageAvailable = type(getFunction("writefile")) == "function"
            and type(getFunction("readfile")) == "function",
        LastSource = "DEFAULTS",
        SelectedName = "default",
    }

    function Store:Fingerprint(config)
        local snapshot = pack(config)
        local keys = {}
        for key in pairs(snapshot) do table.insert(keys, key) end
        table.sort(keys)
        local parts = {}
        for _, key in ipairs(keys) do
            local value = snapshot[key]
            if type(value) == "table" and value.__fastrobEnum then
                parts[#parts + 1] = key .. "=Enum." .. value.__fastrobEnum .. "." .. value.name
            else
                parts[#parts + 1] = key .. "=" .. tostring(value)
            end
        end
        return table.concat(parts, "|")
    end

    function Store:SaveLast(config)
        local payload = HttpService:JSONEncode({
            version = 1,
            settings = pack(config),
        })
        local ok, mode = writeText(folder .. "/last.json", "last", payload)
        self.FileStorageAvailable = mode == "FILE"
        return ok, mode
    end

    function Store:LoadLast(config, defaults)
        local raw, source = readText(folder .. "/last.json", "last")
        if not raw then return false end
        local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
        if not ok or type(decoded) ~= "table" or type(decoded.settings) ~= "table" then
            return false
        end
        local loaded = unpackInto(config, defaults, decoded.settings)
        if loaded then self.LastSource = source end
        return loaded
    end

    function Store:SaveNamed(config, name)
        name = cleanName(name)
        if name == "" then return false, "Enter a config name" end
        local payload = HttpService:JSONEncode({
            version = 1,
            settings = pack(config),
        })
        local ok, mode = writeText(configFolder .. "/" .. name .. ".json", "named:" .. name, payload)
        self.SelectedName = name
        self.FileStorageAvailable = mode == "FILE"
        self:SaveLast(config)
        return ok, mode
    end

    function Store:LoadNamed(config, defaults, name)
        name = cleanName(name)
        if name == "" then return false, "Enter a config name" end
        local raw, source = readText(configFolder .. "/" .. name .. ".json", "named:" .. name)
        if not raw then return false, "Config not found" end
        local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
        if not ok or type(decoded) ~= "table" or type(decoded.settings) ~= "table" then
            return false, "Config file is damaged"
        end
        if not unpackInto(config, defaults, decoded.settings) then
            return false, "No compatible settings found"
        end
        self.SelectedName = name
        self.LastSource = source
        self:SaveLast(config)
        return true, source
    end

    function Store:DeleteNamed(name)
        name = cleanName(name)
        if name == "" then return false, "Enter a config name" end
        local path = configFolder .. "/" .. name .. ".json"
        local isfile = getFunction("isfile")
        local delfile = getFunction("delfile")
        if delfile then
            local exists = true
            if isfile then
                local ok, value = pcall(isfile, path)
                exists = ok and value == true
            end
            if exists then
                local ok, result = pcall(delfile, path)
                if not ok or result == false then return false, "Could not delete config file" end
            end
            memory["named:" .. name] = nil
            return true, "FILE"
        end
        if memory["named:" .. name] then
            memory["named:" .. name] = nil
            return true, "SESSION"
        end
        return false, "This executor does not support deleting saved files"
    end

    function Store:Start(api)
        self:SaveLast(api.Config)
        local previous = self:Fingerprint(api.Config)
        local running = true
        task.spawn(function()
            while running and api.Alive do
                task.wait(0.75)
                if not running or not api.Alive then break end
                local current = self:Fingerprint(api.Config)
                if current ~= previous then
                    self:SaveLast(api.Config)
                    previous = current
                end
            end
        end)
        table.insert(api.Cleanups, function()
            running = false
            self:SaveLast(api.Config)
        end)
    end

    return Store
end
