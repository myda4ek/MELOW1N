# FAST ROB — Modular Purple Client

Modular Roblox client UI and client-side features. Designed for controlled/private test experiences.

## Interface 1.3.2
- Larger 918×620 layout with a responsive UI scale.
- Refined sidebar, status panel, gradient cards and brighter purple accents.
- Smooth page transitions, hover states, notifications and slider motion.
- Purple slider track/fill/knob; the transparent hit target no longer covers the slider.
- Compact animated black-purple hotbar centered at the top when minimized.
- Larger animated hotbar with FPS, OPEN MENU, and Twitch/Telegram links integrated on its lower row.
- Hotbar and main window use eased, draggable movement.
- Menu cursor is continuously kept visible and unlocked while the menu is open, then the previous mouse state is restored.

## Features
- COMBAT: Aim Assist with configurable activation key, FOV, smoothness, target part, sticky target, team and visibility filters.
- RAGE: local spinbot with cleanup and a Silent Aim compatibility check (weapon-specific adapter and executor hooks required).
- WORLD: camera FOV is applied after Roblox's default camera update, with an Apply button and restoration when disabled or unloaded.
- Player ESP: boxes, names, distance, health bars and through-wall Highlight (Chams).
- Purple premium window, animated navigation, hover feedback and notifications.
- Crosshair, watermark, theme accents, UI scaling and unload.

## Repository structure
```text
MELOW1N/
└── FAST-ROB/
    ├── Main.lua
    ├── Config/
    │   ├── Defaults.lua
    │   └── Theme.lua
    ├── Core/
    │   ├── Components.lua
    │   └── Utils.lua
    ├── Features/
    │   ├── AimAssist.lua
    │   ├── CameraFOV.lua
    │   ├── Rage.lua
    │   ├── MoneyHUD.lua
    │   └── PlayerESP.lua
    ├── Legacy/
    │   └── fast_rob_hvh.lua
    ├── Pages/
    │   ├── Combat.lua
    │   ├── Rage.lua
    │   ├── Settings.lua
    │   ├── Visuals.lua
    │   └── World.lua
    └── UI/
        └── Window.lua
```

## Legacy archive
`Legacy/fast_rob_hvh.lua` is the previous standalone monolithic client. It is retained for reference and is not loaded by `Main.lua`.

## Launch
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/myda4ek/MELOW1N/main/FAST-ROB/Main.lua"))()
```

Menu key: `RIGHT SHIFT`. Opening the menu reveals the mouse cursor; minimizing restores the previous game mouse state. Aim activation key defaults to `RMB` (hold right mouse button). Change it using the Aim key control in COMBAT.
