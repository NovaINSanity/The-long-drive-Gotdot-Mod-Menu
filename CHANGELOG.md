# Changelog

## v1.1.5

### Compatibility Update for Latest *The Long Drive* Godot 4.8 Patch
- **New `Things` (`World/Items`) Building & World Loot Compatibility (`_tick_world_runtime()`, `_is_building_loot_ready()`, `_spawn_bonus_loot_for_holder()`, `_maybe_spawn_nos_loot_in_building()`):**
  - Updated roadside building loot multipliers (`> 1.0×` bonus loot) and modded world loot spawning (NOS bottles, Solar Panels, Digital Dash, EV Batteries, Lights, Safes) for the new `tld_buildings.gd` + `tld_things.gd` item-streaming architecture, which replaced per-building `Loot` child holders with `Building.meta("up")` and `World.new_item()`.
  - Spawned modded world items now parent cleanly under the active world rather than streamable building subtrees, and per-building completion tracking (`tldmm_nos_done_j`, `tldmm_bonus_done_j`) prevents duplicate spawns when buildings unload and reload at distance.
- **Separated Vehicle & Walking Input Actions (`_apply_manual_pre()`, `_tick_nos_physics_pre()`):**
  - Updated Enhanced Manual Shifter and NOS forward thrust detection to read the game's new dedicated driving actions (`vehicle_throttle`, `vehicle_brake`, `vehicle_steer_left`, `vehicle_steer_right`, `vehicle_handbrake`) with clean fallback to walking actions.
- **Trailer Support & Spawner Search Keywords (`_is_seat_collision_shape()`, `_fill()`):**
  - Excluded hitchable trailers (`vclass == "trailer"` / `Trailer` node) from Interior No-Clip shape heuristics so trailer frames stay solid, and indexed the game's new `Menu.add_spawnable` alternate search `words` in the Mod Menu Spawner.

## v1.1.4

### Interior No-Clip Zero-Lag Fix & Inventory/Held Item Disappearance Fix
- **Fixed Severe FPS Lag from Interior No-Clip (`_apply_seat_noclip()`, `_is_seat_collision_shape()`, `_shape_local_aabb()`):**
  - Replaced per-frame `get_debug_mesh().get_aabb()` calls with direct primitive AABB math (`BoxShape3D`, `SphereShape3D`, `CapsuleShape3D`), cached both `true` and `false` shape classifications in `tldmm_is_seat_shape`, and cached each vehicle's matching `[src, ghost]` interior shape pairs so physics frames touch only those ~4–10 interior shapes when active and skip idle/disabled vehicles immediately.
- **Fixed Modded & Non-Modded Items Disappearing in Inventory or While Held (`_protect_inventory_and_held_items()`, `_tick_mod_item_collision_sanity()`, `_sync_attached_bodies()`):**
  - Fixed `_tick_mod_item_collision_sanity()` re-enabling active `collision_layer` bits on modded items while stowed in inventory pockets (`tld_slot_saved` / hidden).
  - Kept all pocketed items (both modded and vanilla) awake (`keep_physics`, clearing stale `range_off` / `PROCESS_MODE_DISABLED`) and co-located with the player so walking/driving far away from where you pocketed them never orphans or disables them.
  - Repaired any `[0, 0]` collision layer/mask entries captured inside `tld_slot_saved` during `CarryMode.FIXED` (`TAB`) -> pocket swaps so taking items back out never lets them fall through the ground, and immediately detached lingering `Attachable` components whenever an item is held or stowed so attached items are never yanked back out of your hand or pockets.

## v1.1.3

### Expanded Interior No-Clip (Steering Wheel & Center Beam)
- **Steering Wheel, Column & Center Metal Beam No-Clip (`_is_seat_collision_shape()`, `_seat_noclip_check`):**
  - Expanded **No-Clip Through Car Interior** (same saved toggle in **Attach & Tools**) to disable player-only (`Vehicle.ghost`) collision on the **steering wheel / steering column** (shapes near `SteeringPivot`, `"steer"`/`"kormany"`) and the **center metal beam / transmission tunnel** between the seats (`"tengely"`/`"tunnel"` plus unlabeled cabin centerline beams like `car01`'s `BodyShape37`) alongside seats and headrests—while keeping car floors, roofs, doors, outer body panels, and item collisions solid.

## v1.1.2

### Electric Motor Audio Fix, Glitch-Free EV Hum & Immediate Config Sync on Load
- **Stopped Combustion Engine Audio on Electric Vehicles (`_get_vehicle_sounds_node()`, `_silence_combustion_sounds()`):**
  - Fixed a node-path mismatch where TLD vehicles instantiate their sound controller under `"Sounds"` (rather than `"CarSounds"`), causing gas/diesel engine loops and starter/stop sounds to keep playing under an EV Motor.
  - Now silences `"Sounds"` (and `"CarSounds"` fallback) `_idle`, `_rev`, `_starter`, and `_layer` streams + any custom `_own`/`_streams` combustion one-shots in both pre- and post-physics ticks while preserving tires, skids, brakes, doors, and horn audio, and cleanly restores original combustion streams if swapping back to a gas engine.
- **Zero-Static Electric Motor Loop (`_get_ev_hum_stream()`, `_tick_ev_vehicle_audio()`):**
  - Rebuilt the procedural EV hum at **44100 Hz** over a 4-second periodic buffer with **256 wrapped guard frames** before `loop_begin` and after `loop_end` so Godot's resampler never hits a boundary discontinuity, replaced harsh upper harmonics with a warm EV motor tone, disabled 3D doppler pitch spikes on `TLDMMEvHum`, smoothed speed/pitch/volume transitions, and added hysteresis around the 30 km/h cutoff.
- **Immediate Settings Load, Sync & Persistence (`_sync_all_tabs_from_state()`, `_apply_persisted_runtime_prefs()`, `_set_pill_state()`):**
  - Synced all Mod Menu tabs, toggle pills (`ON`/`OFF` visual state), sliders, hotkeys, accent theme, UI scale, HUD widgets, Seat No-Clip, and Modded Items state right at startup (`_ready()`) and on every `open()`.
  - Hooked `Settings.defined` and world loads so non-persistent vanilla `DevTools` definitions (`dev/god_mode`, `dev/time_scale`) never overwrite your saved **God Mode** or **Game Speed** settings on boot, and ensured pending slider changes save automatically when closing the menu or quitting.

## v1.1.1

### Preview Scrolling, Seat No-Clip, EV Audio Fix & Solid Item Colliders
- **Scrollable Preview Panels & Smooth 3D Viewport Zoom (`_spawner_right_scroll`, `_mod_right_scroll`):**
  - Wrapped the right-side Preview & Storage panels in **Spawner** and **Modded Items** inside vertical `ScrollContainer`s so sliders, descriptions, `Qty`, and **Spawn** buttons are never clipped off the bottom edge and can be scrolled smoothly.
  - Marked 3D viewport wheel-zoom and drag events as handled (`set_input_as_handled()`) across **Spawner**, **Modded Items**, and **Garage** so zooming inside any 3D preview box doesn't fight outer panel scrolling.
- **No-Clip Through Car Seats Toggle (`_no_seat_collision`, Attach & Tools):**
  - Added a persistent **No-Clip Through Car Seats** pill toggle under Player Tools: when ON, disables player-only (`Vehicle.ghost`) collision on vehicle seat shapes while keeping car floors, body hulls, and item/cargo seat collision 100% solid so crouching in and out of cars is effortless.
- **Bulletproof Electric Motor Audio Silencing (`_silence_combustion_sounds()`, `_get_silent_wav()`):**
  - Eliminated combustion engine audio leaking or playing alongside the EV Motor by replacing `CarSounds` engine streams with a 0-amplitude silent `AudioStreamWAV`, clamping `max_db = -80.0` in both pre- and post-physics ticks, muting spawned engine one-shots (`starter.ogg`/`stop.ogg`/`alap.ogg`/`motorsound.ogg`), and cleanly restoring original engine streams if swapping back to a gas engine.
- **Solid Modded Item Collisions & Car Surface Stability:**
  - Thickened thin colliders across **Solar Panel** (`7.2 cm` vertical flush collider), **Digital Dash** (`8.8 cm`), **Bar Light**, **Circle Light**, **Light Bulb**, and **Armored Safes** (`4.6–5.6 cm` walls), bridged the **Spotlight** stem with a cylinder collider so it has zero hollow gap, pre-sized **Double EV Battery** & **Electric Motor** bounds before scene insertion so spawning places them cleanly above surfaces, and restored `loose_layers` (`VEHICLES`) on detach so detached modded items never fall through cars.

## v1.1.0

### Double Blue EV Battery, Electric Motor & Daytime Solar Panels
- **Double EV Battery (`ev_battery`, `mod/tldmm_parts.gd`):**
  - Added a longer, rugged blue-topped heavy battery (`Double EV Battery`) holding **2× capacity** that mounts cleanly into any vehicle's battery bay and swaps back out cleanly.
  - Normal accessories draw half the percentage per second (`2×` longevity), `[E]` terminal inspection shows `EV Battery (2x): X %`, and custom HUD icons show it in your pockets/inventory.
- **Electric Traction Motor (`ev_motor`, `mod/tldmm_parts.gd`):**
  - Added a TLD-styled finned aluminum & HV-orange **Electric Motor** that mounts directly into any vehicle's engine bay (`VehicleMount`).
  - Runs strictly on battery power (never burns tank fuel or stalls with empty/wrong fuel): runs ~**5 minutes** at max speed/RPM on a normal red battery and ~**15 minutes** on the Double Blue EV Battery (synergy efficiency bonus).
  - Completely silent at **30 km/h and above** (`>= 30 km/h`), with a soft low-speed EV hum strictly under **30 km/h**; full NOS bottle compatibility still applies.
- **Attachable Solar Panels (`solar_panel`):**
  - Added an attachable photovoltaic **Solar Panel** (`[G]` to mount on any car roof, hood, or body) that charges the vehicle's mounted battery automatically during daylight (`DayNight` sky awareness, stacks with multiple panels, live LED indicator + Digital Dash `SOL` status).
- **World Loot, Save/Load & Garage Support:**
  - Added Modded Items cards, 3D previews, pocket icons, building loot spawns, Garage attachment capture/respawn, and save/load support for all 3 new items.

## v1.0.1

### Surface-Flush Attachment, Safe Collision & Safe Cargo Fixes
- **Flush-on-Material Attachment (`_try_attach_to_opening_on_grab()`, `_refine_attach_surface_hit()`, `_attach_surface_extent()`):**
  - Removed `Layers.VEHICLE_CARGO` from the attachment aim raycast so invisible cargo bounding boxes no longer intercept mounts away from the vehicle body.
  - Refined attachment aim hits directly onto visible `MeshInstance3D` surface triangles (`_refine_attach_surface_hit`) and computed held item extents from visible `MeshInstance3D` geometry rather than oversized physics hulls, embedding items slightly (`5–12 mm`) right onto the struck material with zero visible floating gap.
- **Solid Armored Safe Walls & Attached Collision (`_create_mod_safe_node()`, `_sync_attached_bodies()`):**
  - Preserved `Layers.PROPS | Layers.INTERACT` collision layers on Safes when attached to vehicles (with a collision exception for the parent vehicle), fixing items passing straight through attached Safe walls and backs.
  - Increased Safe armored wall & door collider/mesh thickness (`3.6–4.8 cm`) so carried and dropped items no longer tunnel through Safe sides or backs.
- **Safe Pickup / Drop Freeze Timing (`_sync_safe_cargo()`, `_tick_safe_cargo()`):**
  - Increased the post-drop physlock settle delay from `0.25 s` to `1.25 s` (`SAFE_FREEZE_DELAY`) and removed the instant-freeze shortcut, while unparking immediately and resetting the timer whenever an item is picked up (`carried_by`), grabbed (`grabbed_by`), or held so items never freeze in your hand.
- **Safe Cargo Save/Load Persistence (`_collect_save_state()`, `_restore_save_state()`, `_tick_pending_safe_cargo()`):**
  - Fixed a bug where Safe cargo saved the item node reference instead of its `Transform3D` (`rel_xf`), also captured loose unfrozen items resting inside a Safe, restored unattached Safes using `FloatingOrigin`, and added multi-frame deferred resolution plus fallback respawning so items stored inside Safes reliably return intact across saves.

## v1.0.0

### New Game Update Compatibility & Enhanced Manual Shifting
- **New TLD Update Compatibility (`tld_gearshift.gd`, `tld_attachable.gd`):**
  - Updated **Enhanced Manual Shifting** (`Enhanced Shifter` tab) to cleanly coexist with the game's newly added built-in button shifting (`Settings -> Controls -> Gears -> Manual (clutch)`): enabling **Enhanced Manual Shifting** now takes clean control of `by_hand`, `pedals_apart`, and `shift` without triggering vanilla clutch auto-stalls, while disabling it leaves the game's native automatic and button-clutch shifting 100% untouched.
  - Updated rigid attachment interpolation tracking (`_sync_attached_bodies()`) to respect the game's new `own_interp` metadata so detaching items always restores physics interpolation cleanly.
- **Rebranded as "Enhanced Manual Shifting":** Clarified descriptions and status readouts across the tab and HUD to distinguish the mouse-guided H-pattern Shifter Ball UI (1–10 gears) from the game's default button shifting.

### Redesigned Menu UI & Layout Fixes
- **Zero Overflow / Crisp Layout:** Fixed right-edge horizontal clipping on `Attach & Tools` and other tabs (`clip_contents`, smart text wrapping across all section cards, buttons, and dropdowns).
- **Outgoing Toggle Cards & Action Buttons:** Replaced plain small checkboxes with modern rounded card sections, bright accent **ON/OFF** pill toggles, simplified concise descriptions, and styled rounded action buttons.
- **Modded Items Catalog Cleanup:** Removed the redundant `Nitrogen Can (20 L Refill)` card from **Modded Items** (any Jerrycan, Fuel Can, or Barrel spawned from **Spawner** already lets you select `Nitrogen (NOS)` fluid directly). Removed stray `saveable` group tags on procedural modded items so Godot's save system no longer logs warnings on autosave.

### Live Console Tab & Startup-Replaced Session Log
- **New `Console` Tab:** Displays live Godot engine, game, and mod errors, warnings, and diagnostic logs color-coded by severity with filter pills (`Errors`, `Warnings`, `Mod`, `Game/Info`), live search, error-count badge on the tab title, **Copy All**, **Clear**, and **Open Log Folder**.
- **Startup-Replaced Log File:** Writes session logs to `%APPDATA%\TLD\mods\tldmm_console.log` using Godot 4.8's `Logger` + `user://logs/godot.log` tailing, automatically replacing the file fresh on every new game startup.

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
