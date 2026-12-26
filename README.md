# TLD Mod Menu v0.9.7 (Godot 4.8 Update)

In-game mod menu for the Godot 4.8 rewrite of **The Long Drive**.
Uses Godot's built-in `user://override.cfg` (`%APPDATA%\TLD\override.cfg`) autoload override, so **zero original Steam game files are modified**.

See [CHANGELOG.md](CHANGELOG.md) for version history and recent changes.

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
- **Nitrous Oxide (NOS) Bottles & Nitrogen Cans:** Spawn right from this tab with 3D preview & custom Nitrogen liters (or find them in roadside buildings when enabled). Attach any number of **NOS Bottles** to a vehicle with **`G`**, aim at the valve and press **`E`** to open the **Interactive NOS Dial UI** (`10%–100%` in `10%` steps — synced across all attached bottles! Lower = longer lasting, higher = maximum power + faster burn), refill by pouring **Nitrogen** cans, and hold **`Left Shift`** while driving for instant nitrous thrust & flame exhaust!
- **Digital Telemetry Dashboard:** Attachable OLED cluster (`G` to mount on any dashboard/windshield/door, `E` on the power LED button to toggle power ON/OFF, `F` anywhere on the unit to pick up) displaying live Speed, Gear, RPM, Fuel, Oil, Engine Temp, Battery %, plus a miniature **NOS Level Dial** showing remaining Nitrogen left (without revealing bottle boost %) while powered by the car battery. Includes custom player pocket/hotbar icons for both **NOS Bottle** and **Digital Dash**.

### 3. Vehicle & Gears Tuner
- Live multipliers for Horsepower / Torque, Final Drive, Top Speed / Governor, Reverse Power, Brakes, Custom Suspension (Stiffness, Damping, Ride Height / Travel), Tyre & Cornering Grip, Steering Lock, and Mass.
- **Custom Forward Gear Count (`1`–`10` Speeds!):** Add or remove gears on any vehicle (e.g., convert a 4-speed car into a 6-, 7-, or 8-speed!) and fine-tune every individual gear ratio. Adding gears automatically widens the Shifter & Shifter Ball engraving to fit!
- Quick tuning presets, **Flip Upright**, **Refill All Fluids & Cool Engine**, and **Infinite Fluids & No Overheat**.

### 4. Manual Shifter & Realistic Ignition
- **Dynamic Physical Shifter Ball UI (Locked Mouse):** Hold your Shifter key to lock camera look and physically move the shift stick & **Shifter Ball** (with the vehicle's H-pattern gears engraved right on top of the ball!) through the H-gate slots with your mouse. Release the key to keep that gear locked in (`W` = Gas, `S` = Brake).
- **No W/S Auto-Start:** Sitting in a car or pressing `W`/`S` will not auto-start the engine; tap `I` for battery on/off and hold `I` to crank the starter.

### 5. Attach & Tools (Persistent Toggles + Fixed Battery System)
- **Universal Attachment:** Hold **any** loose item and press **`G`** while aiming at any vehicle chassis, car door/hood/trunk (moves cleanly with the opening without drift or lag!), interior, prop, or wall to mount it there at your **exact held rotation** (configurable between rigid held rotation, flush-to-surface, or hanging ornament).
- **Fixed Vehicle Battery System:** Replaces the static 30% battery with realistic `0%–100%` charge tracking, starter/lights/interior-light/radio/horn/ignition/accessory drain, alternator recharging while the engine runs, dead/missing battery electrical cutout, charge retention across unmounting & remounting, and real-time `"Battery: XX %"` HUD updates while looking at the terminal (plus **Recharge Battery (100%)** in Vehicle & Gears).
- **Delete-Aimed Hotkey** toggle & keybinder, **God Mode**, **Noclip / Fly**, **Teleport to Crosshair**, and **Game Speed**.
- **Full Persistence:** Every toggle, multiplier, world setting, HUD layout, color, and hotkey saves automatically across restarts in `%APPDATA%\TLD\mods\mod_menu_config.cfg`.

### 6. World Gen & Biomes (Pre-Start Setup Screen)
- Clicking **Start** in the Main Menu opens the **World Generation Setup** screen before the map loads:
  - **Biome Mode:** Choose **Dynamic** *(drives smoothly through Snow, Grass, Desert, Dried Forest, and Flatlands)* or lock the world strictly to **Snow**, **Grass**, **Desert**, **Dried Forest**, or **Flatlands**.
  - **Building Spawn Frequency (`0.5×` – `5.0×`):** Fewer or up to 5× denser roadside buildings (default `1.0×`).
  - **Loot Spawn Frequency (`0.5×` – `5.0×`):** Scale how often items spawn inside buildings from `0.5×` up to `5.0×` (default `1.0×`).

### 7. Menu & HUD Settings
- **Mod Menu Scale Size (`70%`–`140%`)**, **Custom Open/Close Hotkey**, and **GUI Accent Color** (9 preset swatches + RGB sliders + `#RRGGBB` hex input).
- **Interactive HUD Layout & Style Editor:** Freely drag the **Shifter UI** and **Shifter Status HUD** anywhere on screen, scroll wheel over either widget to resize it independently, and customize trim color, shifter ball material (*Classic Black*, *Cue-Ball Ivory*, *Racing Red*, *Gunmetal*, *Mahogany Wood*, *Match Accent*), and opacity.

## Install / Uninstall *(Windows + Python 3)*
1. Download the latest release ZIP from **Releases** (or clone this repo) and extract it anywhere.
2. **Install / Update:** Double-click `install.bat` (or run `python install.py install`).
3. **Launch** *The Long Drive* from Steam as normal, then press **`F10`** *(or `Insert`)* in-game.
4. **Uninstall (100% vanilla):** Double-click `uninstall.bat` (or run `python install.py uninstall`).

## Support Me
If you enjoy this mod and want to support development, feel free to buy me a coffee:

- **Ko-fi:** https://ko-fi.com/novainsanity
