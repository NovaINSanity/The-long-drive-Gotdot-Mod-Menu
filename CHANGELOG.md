# Changelog

## v0.6.0

### Modded Items & World Gen
- **Modded Items Toggle & Tab:** Added a dedicated **Modded Items** tab with a persistent ON/OFF toggle (`[mods] enabled`). Disabling it hides modded items, Nitrogen fluid options, NOS boost, Digital Dash effects, and modded roadside loot.
- **NOS Bottle & Nitrogen System:** Added attachable **NOS Bottles** (`G`), `Nitrogen (20 L)` jerrycan spawning, interactive radial `10%–100%` boost dial UI (`E`, synced across all attached bottles on a car), `Left Shift` nitrous boost + exhaust flame visuals, and pouring refills.
- **Digital Telemetry Dashboard:** Added an attachable 3D OLED **Digital Dash** displaying Speed, Gear, RPM, Fuel, Oil, Engine Temp, Battery %, and a miniature NOS level dial (remaining Nitrogen only), with `[E]` bezel power toggle, `[F]` pickup from anywhere on the unit, and battery power drain/cutout.
- **Pre-Start World Generation & Biomes:** Added a World Generation setup screen when clicking **Start** in the main menu to select **Dynamic** or lock strictly to **Snow**, **Grass**, **Desert**, **Dried Forest**, or **Flatlands**, plus **Building (`0.5×–5.0×`)** and **Loot (`0.5×–5.0×`)** frequency multipliers.

### Vehicles, Battery & Attachment Fixes
- **Zero-Drift Rigid Attachment:** Replaced `predicted_xf(dt)` physics-step lag on rigidly attached items with interpolated vehicle/opening transform sync (`get_global_transform_interpolated()`), eliminating speed- and bump-induced drift.
- **Car Door / Hood / Trunk Attaching:** Pressing `G` while aiming at a vehicle opening (`VehicleOpening`) mounts the item directly onto that door, hood, or trunk so it moves and rotates with it.
- **Held-Rotation Attaching:** Rigid attach mode mounts items at the exact rotation held by the player (`sits = false`, `rigid = true`).
- **Inventory Pocket Icons:** Registered custom HUD pocket icons for **NOS Bottle** and **Digital Dash**.
- **Fixed Battery System:** Replaced static 30% readings with `0%–100%` tracking, slower realistic alternator charging and electrical drains (headlights, interior lights, radio, horn, starter, ignition, flashlights, TVs, Digital Dash), full electrical cutout when dead/unmounted, charge persistence across unmounting/remounting, and real-time `[E] Battery: XX %` HUD prompt updates while looking at the battery.
- **Full Config Persistence:** All tool toggles, vehicle settings, world generation options, HUD layouts, accent color, scale, and rebinds save automatically to `%APPDATA%\TLD\mods\mod_menu_config.cfg`.
