# TLD Mod Menu v1.1.0 (Godot 4.8 Update)

In-game mod menu for the Godot 4.8 rewrite of **The Long Drive**.
Uses Godot's built-in `user://override.cfg` (`%APPDATA%\TLD\override.cfg`) autoload override, so **zero original Steam game files are modified**.

See [CHANGELOG.md](CHANGELOG.md) for version history and detailed release notes.

## Default Hotkeys *(All Rebindable in Menu Settings)*
- **`F10`** *(+ optional **`Insert`**)* — Open / close the Mod Menu (`Esc` closes)
- **Hold `Left Alt`** + **Move Mouse** — Dynamic H-Pattern Shifter Ball (locks mouse while held so moving your mouse physically shifts gears!)
- **`Delete`** — Delete the loose object, vehicle, car part, or creature you are looking at (can be undone via **Undo Spawn**)
- **`I`** *(game's Ignition key)* — **Tap** to toggle battery/ignition power ON/OFF; **Hold** to crank the starter motor

## Tabs & Features

### 1. Spawner (Vanilla Items + Custom Liquid & Ammo Storage)
- Searchable, filterable grid of **every vanilla spawnable in the game** with thumbnails + an **interactive 3D mini-preview** (drag to rotate, scroll to zoom).
- **Custom Liquid & Ammo Storage:** Choose exact liquid type (*Gas*, *Diesel*, *2-Stroke 97/3 Mix*, *Oil*, *Water*, *Alcohol*, *Blood*, *Milk* — plus *Nitrogen (NOS)* when Modded Items are enabled) and liters when spawning cans/barrels/bottles/tanks, and exact round/pellet counts when spawning ammo boxes, magazines, or weapons.

### 2. Modded Items (Dedicated Tab & ON/OFF Toggle)
- **Master ON/OFF Toggle:** Enable or disable modded items anytime (persists across restarts). When **OFF**, modded items, Nitrogen fluid options, NOS boost/HUD, and modded building loot are completely hidden and inactive.
- **Double Blue EV Battery (`2×` Capacity):** Longer, blue-topped deep-cycle heavy battery (`car01_battery` bay compatible) holding double capacity — halves normal accessory drain and powers the Electric Motor ~3× longer (~15 min at full throttle/RPM).
- **Electric Traction Motor:** TLD-styled finned aluminum & HV-orange motor that mounts natively into any vehicle's engine bay. Runs purely on battery power (~5 min full-RPM on a standard red battery, ~15 min on a Double Blue EV Battery), completely silent at `30+ km/h` with a subtle EV hum below `30 km/h`, and works with **NOS**.
- **Daytime Solar Panels:** Attachable photovoltaic panels (`G` to mount onto any car roof, hood, or body) with status LEDs that charge the mounted battery during daylight (stacks linearly across multiple panels).
- **Nitrous Oxide (NOS) Bottles:** Spawn right from this tab with 3D preview & custom Nitrogen liters (or find in roadside buildings when enabled). Attach to any vehicle with **`G`**, press **`E`** on the valve to tune boost power (`10%–100%`, synced across all attached bottles), refill from any Nitrogen canister spawned in **Spawner**, and hold **`Left Shift`** while driving for instant thrust & flame exhaust!
- **Digital Telemetry Dashboard:** Attachable OLED cluster (`G` to mount anywhere, `E` on the power LED button to turn ON/OFF, `F` to pick up) showing Speed, Gear, RPM, Fuel, Oil, Engine Temp, Battery (`%`, `2X`, `EV`/`CHG`/`SOL`), and a miniature **NOS Level Dial**. Requires battery + Ignition ON.
- **4 Attachable & Colorable Vehicle Lights:** *Spotlight (Stand)*, *Bar Light (Fluorescent)*, *Circle Light (Compact)*, and *Light Bulb (Aesthetic)* — press **`E`** to configure color/Copy/Paste/brightness/power, **`G`** to attach. Powered by attached vehicle battery + Ignition ON.
- **4 Attachable Armored Safes (`Small`, `Medium`, `Large`, `Huge`):** Solid armored cargo safes with realistic side-hinged vault doors (`E` / drag door to open), **`G`** to attach, interior **physlock** (~1.25 s after drop; never freezes while picked up/grabbed/held), and full cargo save/load persistence.

### 3. Vehicle & Gears Tuner
- Live multipliers for Horsepower / Torque, Final Drive, Top Speed / Governor, Reverse Power, Brakes, Custom Suspension (Stiffness, Damping, Ride Height / Travel), Tyre & Cornering Grip, Steering Lock, and Mass.
- **Custom Forward Gear Count (`1`–`10` Speeds!):** Add or remove gears on any vehicle and fine-tune every individual gear ratio; the Shifter & Shifter Ball widen dynamically to match.
- Quick tuning presets, **Flip Upright**, **Refill All Fluids & Cool Engine**, **Recharge Battery (100%)**, and **Infinite Fluids & No Overheat**.

### 4. Vehicle Garage (Custom Builds, Paint & Rust/Dirt Cleaning)
- Browse every vehicle in the game, customize **7 paint/material channels** (*Body*, *Panels*, *Interior*, *Wheels*, *Lights*, *Windows*, *Frame* including transparency & hex/RGB/swatches), **Clean All Rust & Dirt**, capture attached items (`NOS`, `Lights`, `Solar Panels`, `Safes`, `Dash`, etc.), and save/load/respawn full custom builds across restarts.

### 5. Enhanced Manual Shifter & Realistic Ignition
- **Enhanced Manual Shifting (`tld_gearshift.gd` compatible):** Cleanly supersedes the game's built-in button shifting when enabled (leaving native shifting untouched when OFF).
- **Dynamic Physical Shifter Ball UI (Locked Mouse):** Hold your Shifter key to lock camera look and physically move the shift stick & **Shifter Ball** (with the vehicle's gears engraved on top!) through the H-gate slots with your mouse. Release to keep that gear locked (`W` = Gas, `S` = Brake).
- **No W/S Auto-Start & Ignition Persistence:** Tap `I` for battery/ignition power ON/OFF and hold `I` to crank the starter; ignition state persists even when stepping out/in of the vehicle.

### 6. Attach & Tools (Flush Mounting & Fixed Battery System)
- **Universal Attachment (`[G]`):** Mounts any held item flush onto actual visible vehicle/panel meshes (`MeshInstance3D` surface refinement), moving synchronously with doors/hoods/trunks without drift, lag, or air gaps.
- **Fixed Vehicle Battery System:** `0%–100%` charge tracking across mounted/loose batteries, real-time `[E]` terminal updates, alternator charging on gas engines, dead/removed battery electrical cutoff, and full save/load persistence.
- **Delete-Aimed Hotkey**, **God Mode**, **Noclip / Fly**, **Teleport to Crosshair**, and **Game Speed**.

### 7. World Gen & Biomes (Per-Save Isolated Pre-Start Setup)
- Pre-Start **World Generation Setup** modal intercepts **Start** before world generation:
  - **Biome Mode:** **Dynamic** or single-biome lock (**Snow**, **Grass**, **Desert**, **Dried Forest**, **Flatlands**, or **Vanilla Default**) isolated per save file (`user://mods/world_biomes.cfg`).
  - **Building & Loot Frequency Sliders (`0.5×` – `5.0×`).**

### 8. Live Console Tab & Settings / HUD Editor
- **`Console` Tab:** Live viewer for engine, game, and mod errors/warnings/logs (`Error`/`Warn`/`Mod`/`Info` filters, search, Copy All, and startup-replaced `user://mods/tldmm_console.log`).
- **Menu & HUD Settings:** UI Scale (`70%–140%`), rebindable hotkeys, accent color presets/RGB/Hex, and **Interactive Drag-and-Resize HUD Editor** for the Shifter & Shifter Status widgets.

## Install / Uninstall *(Windows + Python 3)*
1. Download the latest release ZIP from **Releases** (or clone this repo) and extract it anywhere.
2. **Install / Update:** Double-click `install.bat` (or run `python install.py install`). This installs `mod_menu.gd` and `tldmm_parts.gd` to `%APPDATA%\TLD\mods\` and registers `override.cfg`.
3. **Launch** *The Long Drive* from Steam as normal, then press **`F10`** *(or `Insert`)* in-game.
4. **Uninstall (100% vanilla):** Double-click `uninstall.bat` (or run `python install.py uninstall`).

## Support Me
If you enjoy this mod and want to support development, feel free to buy me a coffee:

- **Ko-fi:** https://ko-fi.com/novainsanity
