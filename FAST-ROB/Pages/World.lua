-- Saved presets only; this page does not alter the game world or character.
return function(api, ui)
    local world = ui:CreateSection("WORLD", 1, "ENVIRONMENT PRESET", "SAVED VALUES ONLY")
    world:AddToggle("Fullbright preference", "Fullbright", false)
    world:AddToggle("Remove fog preference", "RemoveFog", false)
    world:AddToggle("Custom camera FOV preference", "CustomFOV", false)
    world:AddSlider("Camera FOV value", "CameraFOV", 40, 120, 90, 1)
    world:Finish()

    local movement = ui:CreateSection("WORLD", 2, "MOVEMENT PRESET", "SAVED VALUES ONLY")
    movement:AddToggle("Custom speed preference", "CustomSpeed", false)
    movement:AddSlider("Walk speed value", "WalkSpeed", 16, 150, 32, 1)
    movement:AddToggle("Custom jump preference", "CustomJump", false)
    movement:AddSlider("Jump power value", "JumpPower", 50, 250, 80, 1)
    movement:Finish()
end
