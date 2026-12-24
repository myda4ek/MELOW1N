-- FAST ROB | passive outgoing remote-call inspector
-- Diagnostic only: observes outbound calls and forwards each call unchanged.
-- Enabled manually from COMBAT. Intended for inspecting a controlled test experience.
return function(api, ui)
    local Config = api.Config
    local env = _G
    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then env = value end
    end

    local previous = env.FASTROB_REMOTE_INSPECTOR
    if type(previous) == "table" and type(previous.Disable) == "function" then
        pcall(function() previous:Disable() end)
    end

    local state = {
        Active = false,
        Installed = false,
        OldNamecall = nil,
        Counts = {},
        Total = 0,
    }
    env.FASTROB_REMOTE_INSPECTOR = state

    local function getExecutorFunction(name)
        local value = env[name]
        if type(value) ~= "function" then value = _G[name] end
        return type(value) == "function" and value or nil
    end

    local function formatValue(value)
        local kind = typeof(value)
        if kind == "Vector3" then
            return string.format("Vector3(%.3f, %.3f, %.3f)", value.X, value.Y, value.Z)
        elseif kind == "Vector2" then
            return string.format("Vector2(%.3f, %.3f)", value.X, value.Y)
        elseif kind == "CFrame" then
            local p, look = value.Position, value.LookVector
            return string.format(
                "CFrame(pos=%.2f,%.2f,%.2f look=%.2f,%.2f,%.2f)",
                p.X, p.Y, p.Z, look.X, look.Y, look.Z
            )
        elseif kind == "Instance" then
            local ok, fullName = pcall(function() return value:GetFullName() end)
            return ok and (value.ClassName .. "<" .. fullName .. ">") or value.ClassName
        elseif kind == "string" then
            local short = #value > 96 and (value:sub(1, 96) .. "...") or value
            return string.format("%q", short)
        elseif kind == "number" then
            return string.format("%.6g", value)
        elseif kind == "boolean" or kind == "nil" then
            return tostring(value)
        elseif kind == "table" then
            local parts, count = {}, 0
            for key, entry in pairs(value) do
                count = count + 1
                if count > 8 then
                    parts[#parts + 1] = "..."
                    break
                end
                local entryKind = typeof(entry)
                local rendered
                if entryKind == "Vector3" or entryKind == "Vector2" or entryKind == "CFrame"
                    or entryKind == "Instance" or entryKind == "string"
                    or entryKind == "number" or entryKind == "boolean" then
                    rendered = formatValue(entry)
                else
                    rendered = "<" .. entryKind .. ">"
                end
                parts[#parts + 1] = tostring(key) .. "=" .. rendered
            end
            return "table{" .. table.concat(parts, ", ") .. "}"
        end
        return "<" .. kind .. ">"
    end

    local function logCall(remote, method, args)
        local ok, path = pcall(function() return remote:GetFullName() end)
        if not ok then path = remote.Name end

        local key = method .. "|" .. path
        local count = (state.Counts[key] or 0) + 1
        state.Counts[key] = count
        state.Total = state.Total + 1
        if count > 24 then
            if count == 25 then
                warn("[FAST ROB REMOTE] Further calls suppressed for " .. path)
            end
            return
        end

        local rendered = {}
        for index = 1, math.min(args.n or #args, 12) do
            rendered[#rendered + 1] = string.format("arg%d=%s", index, formatValue(args[index]))
        end

        warn(string.format(
            "[FAST ROB REMOTE #%d] %s %s | %s",
            state.Total,
            method,
            path,
            #rendered > 0 and table.concat(rendered, " | ") or "(no arguments)"
        ))
    end

    local function install()
        if state.Installed then
            state.Active = true
            return true
        end

        local hook = getExecutorFunction("hookmetamethod")
        local getMethod = getExecutorFunction("getnamecallmethod")
        if not hook or not getMethod then
            ui:Notify("Remote Inspector unavailable: executor hook API missing", api.Theme.Muted)
            return false
        end

        local newClosure = getExecutorFunction("newcclosure") or function(callback)
            return callback
        end
        local pack = table.pack or function(...)
            return { n = select("#", ...), ... }
        end

        local ok, original = pcall(function()
            return hook(game, "__namecall", newClosure(function(remote, ...)
                local method
                local methodOk, methodValue = pcall(getMethod)
                if methodOk then method = methodValue end

                if state.Active and api.Alive and (method == "FireServer" or method == "InvokeServer") then
                    local className
                    local classOk = pcall(function() className = remote.ClassName end)
                    if classOk and (className == "RemoteEvent" or className == "RemoteFunction") then
                        local args = pack(...)
                        pcall(logCall, remote, method, args)
                    end
                end

                return state.OldNamecall(remote, ...)
            end))
        end)

        if not ok or type(original) ~= "function" then
            ui:Notify("Remote Inspector hook failed: " .. tostring(original), api.Theme.Muted)
            return false
        end

        state.OldNamecall = original
        state.Installed = true
        state.Active = true
        return true
    end

    function state:Disable()
        self.Active = false
    end

    api.SetRemoteInspector = function(enabled)
        if api.Game.Key ~= "ROB_RUNNER" then
            Config.RemoteInspector = false
            ui:Notify("Remote Inspector is limited to ROB RUNNER profile", api.Theme.Muted)
            ui:RefreshControls()
            return false
        end

        if enabled then
            local ok = install()
            Config.RemoteInspector = ok
            if ok then
                ui:Notify("Remote Inspector enabled; fire once and check Xeno console", api.Theme.Accent)
            else
                ui:RefreshControls()
            end
            return ok
        end

        state:Disable()
        Config.RemoteInspector = false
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
        state:Disable()
        api.SetRemoteInspector = nil
        api.ClearRemoteInspector = nil
        if env.FASTROB_REMOTE_INSPECTOR == state then
            env.FASTROB_REMOTE_INSPECTOR = nil
        end
    end)
end
