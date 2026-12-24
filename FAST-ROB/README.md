# FAST ROB — Modular Purple Client

Modular Roblox client UI and client-side features. Designed for controlled/private test experiences.

## Recognized game profiles
- Fast Rob — Place ID `111106904841845`.
- ROB RUNNER — Place ID `139717965046492`.

The loader recognizes these Place IDs and exposes the detected experience as `api.Game` to client modules. Existing UI, camera FOV, player ESP, and camera-aim code remains shared and has not yet been live-tested in ROB RUNNER. Weapon firing logic and Silent Aim are not implemented.

## Interface 1.3.10
- Premium dark-purple interface with responsive scaling, animated navigation, hover states and notifications.
- Compact animated black-purple hotbar centered at the top when minimized.
- Hotbar FPS display, OPEN MENU, and Twitch/Telegram links.
- Eased draggable movement for the hotbar and main window.
- Right Shift opens the menu and reveals the cursor; minimizing restores the previous game mouse state.
- Animated startup splash with module progress.

## Features
- COMBAT: camera Aimbot with activation key, FOV, 0–100 smoothness, target part, sticky target and visibility check. No Team Check in Aimbot.
- COMBAT diagnostics: optional passive Remote Inspector for ROB RUNNER. It logs outgoing RemoteEvent/RemoteFunction calls and forwards them unchanged; it is not a Silent Aim implementation.
- RAGE: local spinbot.
- VISUALS: player ESP for all players, with viewport-aligned boxes, names, replicated player cash labels (20-second refresh), distance, health bars and Chams.
- WORLD: live camera FOV control. Original camera FOV is restored when disabled or unloaded.
- CONFIG: named JSON profiles with Save, Load and Delete actions; last-used settings are automatically saved and restored at startup.
- Money HUD scans for your balance on enable and then every 20 seconds; manual rescan remains available.
- Crosshair, watermark, dollar HUD, theme accents, UI scaling and unload.

## Repository structure
```text
MELOW1N/
└── FAST-ROB/
    ├── Main.lua
    ├── Config/
    │   ├── Defaults.lua
    │   ├── Store.lua
    │   └── Theme.lua
    ├── Core/
    │   ├── Components.lua
    │   └── Utils.lua
    ├── Features/
    │   ├── RemoteInspector.lua
    │   ├── Aimbot.lua
    │   ├── CameraFOV.lua
    │   ├── Rage.lua
    │   ├── MoneyHUD.lua
    │   └── PlayerESP.lua
    ├── Legacy/
    │   └── fast_rob_hvh.lua
    ├── Pages/
    │   ├── Combat.lua
    │   ├── Config.lua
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

Menu key: `RIGHT SHIFT`. Aim activation key defaults to `RMB` (hold right mouse button). Change it using the Aim key control in COMBAT.
