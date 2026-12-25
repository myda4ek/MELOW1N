# FAST ROB — Modular Purple Client

Modular Roblox client UI and client-side features. Designed for controlled/private test experiences.

## Client 1.3.44
- Added FPS Boost to Redux: Light, Balanced and Maximum graphics optimisation.
- Particle/shadow/texture adjustments are applied gradually, do not change player character cosmetics and are restored when disabled or unloaded. Exact FPS gains vary by device and scene.

## Client 1.3.43
- Removed bullet tracer UI, hit rings, listeners, and obsolete tracer defaults.
- Added Redux tab with Clean, Vibrant, Cinematic, Noir, Frost, Sunset, intensity, bloom, and sun rays. Effects are removed on unload.
- Wallet ESP now reads only identifiable replicated carried/inventory money, supports Backpack/tool values and change signals, and shows `$ --` rather than inventing money if data is private.

## Client 1.3.42
- Nunito font with rounded glyphs and consistent medium/bold weights throughout the client and startup.
- New four-stroke crystal X icon for the sidebar, dashboard, top dock, and splash.
- Global settings search in the menu header, searching all feature tabs and opening the matching control.
- Existing pages and settings remain compatible.

## Client 1.3.19
- Premium dark-purple interface with responsive scaling, animated navigation, hover states and notifications.
- Compact animated black-purple hotbar centered at the top when minimized.
- Hotbar FPS display, OPEN MENU, and Twitch/Telegram links.
- Eased draggable movement for the hotbar and main window.
- Right Shift opens the menu and reveals the cursor; minimizing restores the previous game mouse state.
- Animated startup splash with module progress.

## Features
- COMBAT: camera Aimbot with activation key, FOV, 0–100 smoothness, target part, sticky target and visibility check. No Team Check in Aimbot.
- RAGE: Noclip and Fly controls.
- VISUALS: player ESP for all players, with viewport-aligned boxes, names, available replicated carried-cash labels (20-second rescan and live value updates), distance, health bars and Chams.
- REDUX: reversible client-side post-processing presets and FPS Boost with three modes.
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
    │   ├── FPSBoost.lua
    │   ├── MoneyHUD.lua
    │   ├── PlayerESP.lua
    │   └── Redux.lua
    ├── Legacy/
    │   └── fast_rob_hvh.lua
    ├── Pages/
    │   ├── Combat.lua
    │   ├── Config.lua
    │   ├── Rage.lua
    │   ├── Redux.lua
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

### Wallet ESP data visibility
Other players\' PlayerGui and private server-side wallet totals are not readable by a client. For exact values, the place itself must replicate a dedicated inventory-cash number or attribute. Unknown balances display `$ --` (not `$0`).
