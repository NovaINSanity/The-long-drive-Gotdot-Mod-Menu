# Changelog

## v0.9.7

### Persistent Ignition State When Exiting / Entering Vehicles
- **Keep Ignition State on Exit/Entry (`_sync_vehicle_ignition_locks()`):** Overrode vanilla's automatic `driver() == null` ignition shutoff (`tld_car.gd` / `car01_vehicle.gd`), so turning Ignition ON (`[I]`) and stepping out of the car keeps Ignition **ON** (along with your Digital Dash, gauges, and attached Modded Lights), and getting back in or out preserves whatever state the ignition is in until you explicitly toggle/turn it off or the battery dies/is removed.
- **Save/Load Preservation:** Vehicles saved with Ignition ON (`tldmm_keep_ign`) restore their ignition lock state cleanly on save reload even when parked outside.

## v0.9.6

### Per-Save Biome Isolation, Battery Charge Saving & Modded Item Persistence
- **Per-Save Biome State (`Saves` `collecting`/`opening`/`loaded` + `user://mods/world_biomes.cfg`):** Each save file now stores its own `tldmm.biome_mode` (`Dynamic`, `Snow`, `Grass`, `Desert`, `Dried Forest`, `Flatlands`, or `Vanilla Game Default`). Reloading or continuing a save restores **that specific save's biome** synchronously using its saved `world_seed` (zero terrain regeneration/shifting), without mixing or overwriting other saves' biomes or your New World settings unless you change it via **World Gen -> Apply Selected Biome Live** and save.
- **Persistent Battery Charge (`mounted` & loose `car01_battery`):** Batteries now keep their exact saved percentage (`0%–100%`) across save/load instead of resetting back to `30%`, and `_tick_battery_system()` skips load-transition frames so saved charges aren't overwritten during scene swap.
- **Full Modded Item & Vehicle State Persistence:** Saving and loading now preserves **all NOS Bottles** (liquid/amount + boost dial), **Digital Dash** (power switch), **4 Modded Lights** (power, color, brightness), **4 Armored Safes** (door open/shut state + cargo items locked inside), **Universal Attach** mounts, **Nitrogen jerrycans**, **Garage colors/Clean Car state**, and **Gearbox/Vehicle tuning** across saves (including pocket/worn items).

## v0.9.5

### Digital Dash & Modded Lights Power Fix
- **Strict Car Battery + Ignition Gating:** Fixed Digital Dash and all 4 Modded Lights (`Spotlight`, `Bar Light`, `Small Circle Light`, `Light Bulb`) powering on while unattached, missing/unmounted a battery, or with Ignition OFF (`[I]`). Both now require being **attached (`[G]`) to a vehicle with a mounted, charged battery AND Ignition turned ON**, shutting completely dark with zero battery drain whenever Ignition is OFF, the battery is removed/dead, or the item is detached.
- **Reduced Battery Power Draw:** Lowered battery consumption for the **Digital Dash** (`0.0015/s -> 0.0007/s`) and **Modded Lights** (`0.0018/s -> 0.0010/s`).

## v0.9.4

### Surface-Flush Item Attaching & Side-Hinged Safe Doors
- **Fixed Items Attaching *Into* Vehicles Instead of *On* Surfaces:** Upgraded `[G]` attach placement (`_try_attach_to_opening_on_grab()` + `_attach_surface_extent()`) to project the held item's actual collision/mesh shape onto the hit surface normal (`-normal`) and offset placement outward (`+ 0.004 m`), so safes, NOS bottles, lights, digital dashes, and all universal-attached items rest cleanly **on** the vehicle body, roof, trunk, doors, or walls instead of sinking halfway inside them.
- **Fixed Safe Vault Doors Spinning Instead of Swinging Sideways:** Renamed the safe hinge pivot to `"SafeDoorRot"` and forced the hinge axis to `Vector3.UP` (`tld_lid.gd` previously treated `"DoorRot"` as a top-opening lid and rotated around Z like a pinwheel), so all 4 Safe doors now swing horizontally outward (`100°`) from the brass side hinges cleanly.

## v0.9.3

### Garage Clean Car Button
- **Clean Car (No Rust/Dirt) Button:** Added a **Clean Car (No Rust/Dirt)** button to the **Garage** tab action bar (`_garage_clean_current_car()`) that strips all rust, weathered wear states, temporary cleaning overlays, and dirt/dust shader grime across the vehicle body, doors/hood/trunk panels, mounted parts, and wheels (`condition_state()` -> level `0`).
- **Custom Paint Preservation & Saved Builds:** Cleaning a car cleanly refreshes Garage material caches (`tldmm_gorig_*`) before re-applying any custom 7-part colors on top, works on both the 3D Showroom preview and the driven/nearby in-world car, and saves `"clean"` state inside Garage build slots and spawned cars.

## v0.9.2

### Menu Scaling & Layout Clipping Fix
- **Fixed Inverted Scaling Direction:** `_apply_ui_scale()` no longer divides `_panel.custom_minimum_size` inversely by `_ui_scale` (`max_unscaled / s`), so dragging Scale **up** (`100% -> 140%`) visually enlarges the menu and dragging **down** (`100% -> 70%`) shrinks it smoothly in real time.
- **Prevented UI Elements Cutting Off Screen:** Replaced `CenterContainer`-based unscaled layout with viewport-clamped centering (`pivot_offset = ZERO`), enabled scrolling/clipping on the 8-tab `TabBar` (`clip_tabs`, `scrolling_enabled`), wrapped scrollable settings/shifter/tools/world/garage forms in `ScrollContainer`s, and tightened base panel & dock widths (`1040 × 650`) so every button and edge fits inside any screen size.

## v0.9.1

### Save-Load Terrain Fix
- **Never Override Terrain on Save Load / Continue:** `_on_tree_node_added()` now skips custom biome injection whenever `Saves.is_loading()` is active (`Load Game` / `Continue` / `Quick Load`) or when Biome Mode is `Dynamic`, so custom biomes only apply once when creating a new world.
- **Fixed World Seed Consumption Bug:** Removed the duplicate `TldSeed.seed_for_world()` call and deferred generator rebuild inside `_apply_world_biome_to_world()` (reads `world.world_seed` directly after `tld_world._enter_tree()`), preventing seed mismatch and broken/re-generated terrain around saved houses, roads, and vehicles.

## v0.9.0

### Attachable Armored Safes With Interior Physlock
- **4 Modded Safes (Modded Items Tab + Random Building Loot):**
  - **Small Safe (`0.36 × 0.28 × 0.30 m`):** Compact armored cashbox/sidearm safe.
  - **Medium Safe (`0.56 × 0.56 × 0.54 m`):** Sized like a car seat.
  - **Large Safe (`1.18 × 0.52 × 0.78 m`):** Nearly the size of a car trunk.
  - **Huge Safe (`1.56 × 0.58 × 1.12 m`):** Sized like a car hood.
- **Working Hinged Vault Door (`[E]` / Drag):** Press `E` or hold-and-drag the safe door to swing it open/closed (`tld_lid.gd`), while pressing `F` anywhere picks up the safe and `G` attaches it to any vehicle, roof, trunk, or door.
- **Interior Physlock:** Items placed inside any safe automatically lock cleanly to the safe's interior cavity (standing still OR attached to a moving vehicle) so cargo stays put and never flies out while driving; pick items back up with `F` anytime to release them.
- **Pocket Icons & Garage Storage:** Added custom HUD pocket icons for all 4 safes and full Garage save/load/preview support when attached to vehicles.

## v0.8.0

### Vehicle Garage Tab (7-Part Color Customizer & Build Storage)
- **Dedicated Garage Tab (`user://mods/garage_builds.cfg`):** Browse and preview every vehicle in the game on an interactive 3D showroom turntable (drag to orbit, scroll to zoom, double-click to toggle spin).
- **7-Category Vehicle Colorizer:** Independently color **Body**, **Panels** *(doors, hood, trunk, bumpers, fenders)*, **Interior** *(seats, dash, steering wheel, carpets, trim)*, **Wheels** *(rims & tyres)*, **Lights** *(headlights/taillights/indicators + beam tint)*, **Windows** *(transparent tint + alpha slider)*, and **Frame** *(chassis/engine bay/exhaust/axles/chrome)* via `#RRGGBB` Hex, RGB sliders, Window/Tint Alpha, quick swatches, Copy/Paste Color, and per-part or full reset.
- **Save & Load Builds Including Attached Items:** Save custom catalog builds or click **Import Driven/Near** / **Save Driven/Active Car + Attached Items** to store your real car's paint, tuning, custom gear count/ratios, NOS dial, and **every attached item** (NOS Bottles, Digital Dash, Modded Lights, fuel/nitrogen cans, flashlights, car parts, and props — including items mounted on doors/hoods/trunks). Selecting or spawning a saved build previews/re-spawns the car with all saved colors and attached items intact.

## v0.7.0

### Custom Attachable Lights & Control GUI
- **4 Modded Lights (Modded Items Tab + World Loot):**
  - **Spotlight (Stand):** High-beam spotlight mounted on a tripod/pedestal stand.
  - **Bar Light (Fluorescent):** Long fluorescent tube bar light with wide beam + fill illumination.
  - **Small Circle Light:** Compact round auxiliary light (~half the size of car headlights).
  - **Light Bulb:** Aesthetic glowing E27 light bulb.
- **`[E]` Color, Brightness & Power Control GUI:** Press `E` on any modded light to toggle Power ON/OFF, adjust RGB sliders, hex `#RRGGBB`, or 8 color swatches, slide Brightness (`10%–300%`), and **Copy / Paste Values** (color + brightness) cleanly between lights.
- **Vehicle Battery Integration:** Modded lights only consume car battery when **attached (`G`) to a vehicle AND powered ON** (at `0.0018/s`, matching the stock interior light). Turning them OFF drains `0`, standalone/unattached lights drain `0` battery, Brightness does not change battery usage, and unmounting/killing the battery shuts attached lights off.
- **Pocket Icons & `[F]` Pickup:** Registered custom inventory pocket icons for all 4 lights and enabled direct `[F]` pickup anywhere on each fixture.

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
