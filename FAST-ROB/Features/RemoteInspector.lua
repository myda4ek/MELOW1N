-- FAST ROB | passive RemoteEvent / RemoteFunction inspector
-- Observes outgoing calls and forwards every call unchanged.
-- Restricted to Fast Rob PlaceId 111106904841845.
return function(api, ui)
    local FAST_ROB_PLACE_ID = 111106904841845
    local Config = api.Config

    local env = _G
    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then
            env = value
        end
    end

    local state = env.FASTROB_REMOTE_INSPECTOR
    if type(state) ~= "table" then
        state = {
            Installed = false,
            Active = false,
            OldNamecall = nil,
            Counts = {},
            Total = 0,
        }
        env.FASTROB_REMOTE_INSPECTOR = state
    end

    -- Reuse one hook across script reloads instead of stacking hooks.
    state.Active = false
    state.Api = api
    state.Ui = ui
    state.Counts = state.Counts or {}
    state.Total = state.Total or 0

    local function getExecutorFunction(name)
        local value = env[name]
        if type(value) ~= "function" then
            value = _G[name]
        end
        return type(value) == "function" and value or nil
    end

    local function shortString(value)
        if #value > 100 then
            return string.format("%q", value:sub(1, 100) .. "...")
        end
        return string.format("%q", value)
    end

    local function describe(value, depth)
        local kind = typeof(value)
        if kind == "Vector3" then
            return string.format("Vector3(%.2f, %.2f, %.2f)", value.X, value.Y, value.Z)
        elseif kind == "Vector2" then
            return string.format("Vector2(%.2f, %.2f)", value.X, value.Y)
        elseif kind == "CFrame" then
            local p = value.Position
            local look = value.LookVector
            return string.format(
                "CFrame(pos=%.2f,%.2f,%.2f dir=%.2f,%.2f,%.2f)",
                p.X, p.Y, p.Z, look.X, look.Y, look.Z
            )
        elseif kind == "Instance" then
            local ok, path = pcall(function() return value:GetFullName() end)
            return ok and (value.ClassName .. "<" .. path .. ">") or value.ClassName
        elseif kind == "string" then
            return shortString(value)
        elseif kind == "number" then
            return string.format("%.6g", value)
        elseif kind == "boolean" or kind == "nil" then
            return tostring(value)
        elseif kind == "table" then
            if (depth or 0) >= 1 then
                return "<table>"
            end
            local parts, count = {}, 0
            for key, entry in pairs(value) do
                count = count + 1
                if count > 10 then
                    parts[#parts + 1] = "..."
                    break
                end
                parts[#parts + 1] = tostring(key) .. "=" .. describe(entry, (depth or 0) + 1)
            end
            return "table{" .. table.concat(parts, ", ") .. "}"
        end
        return "<" .. kind .. ">"
    end

    local function logCall(remote, method, args)
        local ok, path = pcall(function()
            return remote:GetFullName()
        end)
        if not ok then
            path = remote.Name
        end

        local key = method .. "|" .. path
        local count = (state.Counts[key] or 0) + 1
        state.Counts[key] = count
        state.Total = state.Total + 1

        if count > 30 then
            if count == 31 then
                warn("[FAST ROB REMOTE] Further calls suppressed for " .. path)
            end
            return
        end

        local values = {}
        for index = 1, math.min(args.n or #args, 12) do
            values[#values + 1] = "arg" .. index .. "=" .. describe(args[index], 0)
        end

        local message = string.format(
            "[FAST ROB REMOTE #%d] %s %s | %s",
            state.Total,
            method,
            path,
            #values > 0 and table.concat(values, " | ") or "(no arguments)"
        )
        warn(message)
        if state.Api and type(state.Api.LogTest) == "function" then
            state.Api.LogTest(message)
        end
    end

    local function install()
        if state.Installed then
            state.Active = true
            if state.Api and state.Api.LogTest then
                state.Api.LogTest("Remote Inspector: reusing existing hook")
            end
            return true
        end

        local hook = getExecutorFunction("hookmetamethod")
        local getMethod = getExecutorFunction("getnamecallmethod")
        if not hook or not getMethod then
            local message = "Remote Inspector unavailable: hook API missing"
            if api.LogTest then
                api.LogTest(message .. " | hookmetamethod=" .. tostring(hook ~= nil)
                    .. " | getnamecallmethod=" .. tostring(getMethod ~= nil))
            end
            ui:Notify(message, api.Theme.Muted)
            return false
        end

        local newClosure = getExecutorFunction("newcclosure") or function(callback)
            return callback
        end
        local pack = table.pack or function(...)
            return { n = select("#", ...), ... }
        end

        local callback = newClosure(function(remote, ...)
            local method
            local methodOk, methodValue = pcall(getMethod)
            if methodOk then
                method = methodValue
            end

            if state.Active and state.Api and state.Api.Alive
                and (method == "FireServer" or method == "InvokeServer") then
                local className
                local classOk = pcall(function()
                    className = remote.ClassName
                end)
                if classOk and (className == "RemoteEvent" or className == "RemoteFunction") then
                    local args = pack(...)
                    pcall(logCall, remote, method, args)
                end
            end

            return state.OldNamecall(remote, ...)
        end)

        local ok, previous = pcall(function()
            return hook(game, "__namecall", callback)
        end)
        if not ok or type(previous) ~= "function" then
            local message = "Remote Inspector hook failed: " .. tostring(previous)
            if api.LogTest then api.LogTest(message) end
            ui:Notify(message, api.Theme.Muted)
            return false
        end

        state.OldNamecall = previous
        state.Installed = true
        state.Active = true
        if api.LogTest then
            api.LogTest("Remote Inspector hook installed successfully")
        end
        return true
    end

    api.SetRemoteInspector = function(enabled)
        if game.PlaceId ~= FAST_ROB_PLACE_ID then
            state.Active = false
            Config.RemoteInspector = false
            if api.LogTest then
                api.LogTest("Remote Inspector blocked: PlaceId=" .. tostring(game.PlaceId)
                    .. " expected=" .. tostring(FAST_ROB_PLACE_ID))
            end
            ui:Notify("Remote Inspector is available only in Fast Rob", api.Theme.Muted)
            ui:RefreshControls()
            return false
        end

        if enabled then
            if api.LogTest then
                api.LogTest("Remote Inspector enable requested | PlaceId=" .. tostring(game.PlaceId))
            end
            local ok = install()
            Config.RemoteInspector = ok
            if ok then
                if api.LogTest then api.LogTest("Remote Inspector active; fire once to capture remote calls") end
                ui:Notify("Remote Inspector enabled — fire once to capture calls", api.Theme.Accent)
            else
                ui:RefreshControls()
            end
            return ok
        end

        state.Active = false
        Config.RemoteInspector = false
        if api.LogTest then api.LogTest("Remote Inspector disabled") end
        ui:Notify("Remote Inspector disabled", api.Theme.Muted)
        return true
    end

    api.ClearRemoteInspector = function()
        state.Counts = {}
        state.Total = 0
        ui:Notify("Remote log counters cleared", api.Theme.Accent)
    end

    if Config.RemoteInspector then
        api.SetRemoteInspector(true)
    end

    table.insert(api.Cleanups, function()
        state.Active = false
        api.SetRemoteInspector = nil
        api.ClearRemoteInspector = nil
        state.Api = nil
        state.Ui = nil
    end)
end
