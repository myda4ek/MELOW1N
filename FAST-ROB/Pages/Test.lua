-- FAST ROB | temporary diagnostics page
return function(api, ui)
    local logSection = ui:CreateSection("TEST", 1, "SESSION LOG", "LOCAL CLIENT DIAGNOSTICS")
    local viewer = logSection:AddLogViewer("RECENT EVENTS / LAST 100", 220)
    api.TestLogViewer = viewer
    viewer:SetText(table.concat(api.TestLogs or {}, "\n"))
    logSection:AddButton("Copy all log entries", "COPY ALL", function()
        local content = table.concat(api.TestLogs or {}, "\n")
        if content == "" then ui:Notify("Log is empty", api.Theme.Muted) return end
        local copy = type(setclipboard) == "function" and setclipboard
            or (type(toclipboard) == "function" and toclipboard or nil)
        if not copy then
            ui:Notify("Executor clipboard API unavailable", api.Theme.Muted)
            return
        end
        local ok = pcall(copy, content)
        ui:Notify(ok and "Logs copied to clipboard" or "Clipboard access failed", ok and api.Theme.Accent or api.Theme.Muted)
    end)
    logSection:AddButton("Clear log entries", "CLEAR", function()
        table.clear(api.TestLogs)
        viewer:SetText("")
        ui:Notify("Test log cleared", api.Theme.Accent)
    end)
    logSection:AddButton("Add diagnostic test", "TEST", function()
        api.LogTest("Manual diagnostic test")
    end)
    logSection:Finish()

    local info = ui:CreateSection("TEST", 2, "TEMPORARY MODULE", "SAFE LOCAL DIAGNOSTICS")
    info:AddButton("Log current version", "VERSION", function()
        api.LogTest("FAST ROB version 1.3.20")
    end)
    info:AddButton("Check clipboard API", "CHECK", function()
        local available = type(setclipboard) == "function" or type(toclipboard) == "function"
        api.LogTest("Clipboard API: " .. (available and "available" or "not available"))
        ui:Notify(available and "Clipboard API detected" or "Clipboard API not detected", api.Theme.Muted)
    end)
    info:Finish()
end
