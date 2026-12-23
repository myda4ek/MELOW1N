# FAST ROB — Modular Purple UI

A modular Roblox client interface for an executor that supports `loadstring` and `game:HttpGet`.

## Included
- Purple premium window with animated tab marker, transitions, hover feedback, and notifications
- COMBAT, VISUALS, WORLD, and SETTINGS pages
- Reusable toggles, sliders, dropdowns, keybind capture, and action buttons
- Purple, Pink, Cyan, and Red accent themes
- Draggable window, scale control, Insert default menu key, unload, and reset
- Local crosshair preview and FPS watermark

## Scope
Combat and World toggles are saved UI preferences only. This package does not implement aim automation, automated firing, player ESP, movement changes, or anti-cheat bypasses. The crosshair and watermark are local presentation elements.

## Repository structure
```text
MELOW1N/
└── FAST-ROB/
    ├── Main.lua
    ├── Config/
    │   ├── Defaults.lua
    │   └── Theme.lua
    ├── Core/
    │   ├── Utils.lua
    │   └── Components.lua
    ├── UI/
    │   └── Window.lua
    └── Pages/
        ├── Combat.lua
        ├── Visuals.lua
        ├── World.lua
        └── Settings.lua
```

## Legacy archive\n`Legacy/fast_rob_hvh.lua` is the old standalone monolithic client. It is kept for reference and is not loaded by `Main.lua`. Use the modular launcher below.\n\n## Launch in Xeno
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/myda4ek/MELOW1N/main/FAST-ROB/Main.lua"))()
```

Press `INSERT` to hide or show the menu. Update individual modules in GitHub; increase `REVISION` in `Main.lua` after publishing changes to avoid stale raw-file caching.
