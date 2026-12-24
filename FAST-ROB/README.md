# FAST ROB — Modular Purple Client

Modular Roblox client UI and client-side features. Designed for controlled/private test experiences.

## Recognized game profiles
- Fast Rob — Place ID `111106904841845`.
- ROB RUNNER — Place ID `139717965046492`.

The loader recognizes these Place IDs and exposes the detected experience as `api.Game` to client modules. Existing UI, camera FOV, player ESP, and camera-aim code remains shared and has not yet been live-tested in ROB RUNNER. The executor client does not implement weapon firing logic or Silent Aim. A separate server-authoritative example for a private experience is provided at `Examples/PrivateGame/ShotHandler.server.lua`; it is not loaded by `Main.lua` and does not integrate with third-party game remotes.

## Interface 1.3.10
- Premium dark-purple interface with responsive scaling, animated navigation, hover states and notifications.
- Compact animated black-purple hotbar centered at the top when minimized.
- Hotbar FPS display, OPEN MENU, and Twitch/Telegram links.
- Eased draggable movement for the hotbar and main window.
- Right Shift opens the menu and reveals the cursor; minimizing restores the previous game mouse state.
- Animated startup splash with module progress.

## Features
- COMBAT: camera Aimbot with activation key, FOV, 0–100 smoothness, target part, sticky target and visibility check. No Team Check in Aimbot.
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
