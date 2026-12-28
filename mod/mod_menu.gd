extends CanvasLayer
## TLD Mod Menu (Godot 4.8 build of The Long Drive)
## - Tab 1 (Spawner): Searchable grid of every item, car, part, weapon, and creature with
##   live 3D mini-preview + custom liquid type/amount & custom weapon/ammo box counts.
## - Tab 2 (Vehicle & Gearbox Tuner): Horsepower/torque, final drive, custom forward gear count
##   (1–10 speeds!), individual per-gear ratios, top speed, custom suspension, grip, presets, fluids.
## - Tab 3 (Manual Shift & Ignition): Dynamic physical H-pattern Shifter Ball UI (locks mouse so
##   mouse movement moves the shift stick & ball with gears engraved on top of the ball), locked
##   manual gears, realistic key ignition (no W/S auto-start), and customizable HUD widgets.
## - Tab 4 (Attach Anything & Tools): Universal attach (G on any held item), rebindable Delete-Aimed
##   hotkey, Fixed Battery Charge System, God Mode, Noclip, Teleport, and Game Speed.
## - Tab 5 (World Gen & Biomes): Pre-Start World Gen setup popup, Dynamic or single-biome lock
##   (Snow, Grass, Desert, Dried Forest, Flatlands), Building & Loot multipliers (0.5x - 5.0x).
## - Tab 6 (Menu & HUD Settings): UI Scale, custom open/close hotkey, GUI accent color, and
##   Interactive Drag-and-Resize HUD Editor for the Shifter UI & Shifter Status UI.
##
## Loaded via %APPDATA%\TLD\override.cfg autoload — zero original game files modified.

const VERSION := "1.1.5"
const CONFIG_PATH := "user://mods/mod_menu_config.cfg"
const CONSOLE_LOG_PATH := "user://mods/tldmm_console.log"
const WORLD_BIOMES_PATH := "user://mods/world_biomes.cfg"
const GARAGE_PATH := "user://mods/garage_builds.cfg"
const DEFAULT_ACCENT := Color("#FF942E")
const CELL := Vector2(112, 128)
const PANEL_SIZE := Vector2(1040, 650)
const PREVIEW_SIZE := Vector2(315, 220)
const FILL_BUDGET_US := 4000
const SHIFT_MOUSE_TOKEN := "tldmm_shift_gate"
const HUD_EDIT_TOKEN := "tldmm_hud_editor"
const NOS_DIAL_TOKEN := "tldmm_nos_dial"
const LIGHT_MODAL_TOKEN := "tldmm_light_ctrl"
const SILENT_ACTION := &"_tldmm_silent"

const ATTACHABLE_SCRIPT := "res://addons/tld_items/tld_attachable.gd"
const CAR01_STATIC_SCENE := "res://assets/items/cars/car01/car01.tscn"

const META_BASE := &"tldmm_base"
const META_MULT := &"tldmm_mult"
const META_GEAR_MULT := &"tldmm_gear_mult"
const META_GEAR_COUNT := &"tldmm_gear_count"
const META_CUSTOM_RATIOS := &"tldmm_custom_ratios"
const META_APPLIED := &"tldmm_applied"
const META_MANUAL_ACTIVE := &"tldmm_manual_active"
const META_MANUAL_GEAR := &"tldmm_manual_gear"
const META_ORIG_ACTIONS := &"tldmm_orig_actions"
const META_BLOCKED_AUTO := &"tldmm_blocked_auto"
const META_AUTO_ATTACH := &"tldmm_auto_attach"

const CAR01_DEFAULT_RATIOS := [3.80, 2.12, 1.41, 0.96]
const CAR01_DEFAULT_REV := 3.27
const CAR01_DEFAULT_DIFF := 4.44

const ALL_VEHICLE_NUM_FIELDS := [
	"engine_force", "engine_power", "_base_force", "_base_power",
	"top_speed", "max_speed", "reverse_power",
	"brake_force", "grip", "side_grip", "spring", "damping",
	"suspension_length", "max_steer", "base_mass"
]

const ACCENT_PRESETS := [
	["Desert Amber", Color("#FF942E")],
	["Rust Red", Color("#F24D3D")],
	["Radiation Green", Color("#4CE666")],
	["Cyber Cyan", Color("#33CCFF")],
	["Cobalt Blue", Color("#4D88FF")],
	["Neon Purple", Color("#B366FF")],
	["Hot Pink", Color("#FF59B3")],
	["Chrome Gold", Color("#FFD147")],
	["Ice White", Color("#E6ECF5")],
]

const KNOB_BALL_PRESETS := [
	["Classic Black", Color("#1C1E24")],
	["Cue-Ball Ivory", Color("#EAE6DC")],
	["Racing Red", Color("#B82025")],
	["Gunmetal Grey", Color("#424854")],
	["Mahogany Wood", Color("#6B341C")],
	["Match Accent", Color(0, 0, 0, 0)], # alpha 0 sentinel = use active shifter accent
]

const FLUID_CHOICES := [
	["fuel", "Gas / Petrol"],
	["diesel", "Diesel"],
	["twostroke", "2-Stroke Mix (97% Gas / 3% Oil)"],
	["oil", "Oil"],
	["water", "Water"],
	["alcohol", "Alcohol"],
	["blood", "Blood"],
	["milk", "Milk"],
	["nitrogen", "Nitrogen (NOS)"],
]

const NOS_BOTTLE_CAP := 10.0

const TANK_FLUID_CHOICES := [
	["fuel", "Gas / Petrol"],
	["diesel", "Diesel"],
	["twostroke", "2-Stroke Mix (97% Gas / 3% Oil)"],
]

const BIOME_MODES := [
	["dynamic", "Dynamic (Snow, Grass, Desert, Dried Forest, Flatlands)"],
	["snow", "Snow Only"],
	["grass", "Grass Only"],
	["desert", "Desert Only"],
	["dried_forest", "Dried Forest Only"],
	["flatlands", "Flatlands Only"],
	["vanilla", "Vanilla Game Default (Original Desert)"],
]

const SCATTER_PATHS := {
	"pine": "res://addons/alapok_terrain/Pinetree/pinetree_scatter.res",
	"maple": "res://addons/alapok_terrain/Mapletree/mapletree_scatter.res",
	"grass": "res://addons/alapok_terrain/grass/newGrass_grass.res",
	"cacti": "res://addons/tld_items/scatter/cacti.res",
	"fucsomo": "res://addons/tld_items/scatter/fucsomo.res",
	"ko01": "res://addons/tld_items/scatter/ko01.res",
	"ko02": "res://addons/tld_items/scatter/ko02.res",
	"big_rock_1": "res://addons/tld_items/scatter/big_rock_1.res",
	"big_rock_4": "res://addons/tld_items/scatter/big_rock_4.res",
	"bokor_s": "res://addons/tld_items/scatter/bokor_kicsi.res",
	"bokor_m": "res://addons/tld_items/scatter/bokor_kozepes.res",
	"bokor_l": "res://addons/tld_items/scatter/bokor_nagy.res",
	"dead_1": "res://addons/tld_items/scatter/halott_fa.res",
	"dead_2": "res://addons/tld_items/scatter/halott_fa2.res",
	"rot_1": "res://addons/tld_items/scatter/korhadt_agas.res",
	"rot_2": "res://addons/tld_items/scatter/korhadt_csonk.res",
	"rot_3": "res://addons/tld_items/scatter/korhadt_ferde.res",
	"rot_4": "res://addons/tld_items/scatter/korhadt_magas.res",
}

# [key, label, min, max, step, tooltip]
const TUNE := [
	["power", "Horsepower / Torque", 0.25, 12.0, 0.05,
		"Multiplies engine torque / pull force and kW power output."],
	["gear", "Final Drive (Overall Gearing)", 0.35, 3.5, 0.05,
		"Above 1.0 = shorter gearing (stronger acceleration/climbing, earlier shifts, lower top speed).\nBelow 1.0 = taller gearing (higher top speed per gear, lower RPM cruising)."],
	["speed", "Top Speed / Governor", 0.4, 6.0, 0.05,
		"Scales maximum speed limit / governor."],
	["reverse", "Reverse Power", 0.25, 5.0, 0.05,
		"Scales pull force in reverse."],
	["brakes", "Braking Force", 0.25, 6.0, 0.05,
		"Scales wheel brake stopping power."],
	["grip", "Tyre Forward Grip", 0.2, 5.0, 0.05,
		"Forward traction multiplier (launch & braking grip)."],
	["side_grip", "Tyre Cornering Grip", 0.2, 5.0, 0.05,
		"Lateral grip multiplier (lower = easy drifting, higher = rails)."],
	["steer", "Steering Angle Lock", 0.5, 2.2, 0.05,
		"Maximum front wheel steering angle."],
	["weight", "Vehicle Mass", 0.25, 4.0, 0.05,
		"Scales chassis mass."],
	["spring", "Suspension Stiffness", 0.2, 6.0, 0.05,
		"Spring rate. Increase when lifting suspension or carrying heavy loads."],
	["damping", "Suspension Damping", 0.2, 6.0, 0.05,
		"Shock absorber damping (lower = bouncy, higher = firm)."],
	["travel", "Suspension Height / Travel", 0.3, 4.5, 0.05,
		"Suspension length & ride height (below 1.0 = lowered/slammed, above 1.0 = lifted off-road)."],
]

const PRESETS := {
	"Stock (1.0x)": {},
	"Street Sport": {"power": 1.75, "speed": 1.35, "brakes": 1.5, "grip": 1.25, "side_grip": 1.2, "spring": 1.35, "damping": 1.35, "travel": 0.85},
	"Dragster": {"power": 4.5, "gear": 0.8, "speed": 2.8, "grip": 2.4, "side_grip": 1.1, "brakes": 2.0},
	"Rock Crawler": {"power": 2.4, "gear": 2.4, "speed": 0.75, "grip": 2.8, "side_grip": 2.0, "travel": 2.3, "spring": 1.1, "damping": 1.5, "steer": 1.35},
	"Lifted Rally / Off-Road": {"power": 2.1, "gear": 1.25, "speed": 1.3, "travel": 1.9, "spring": 1.65, "damping": 1.6, "grip": 1.6, "side_grip": 1.35},
	"Slammed Lowrider": {"travel": 0.42, "spring": 2.3, "damping": 1.7},
	"Drift Build": {"power": 2.8, "gear": 1.2, "side_grip": 0.52, "grip": 1.25, "steer": 1.5},
	"Highway Cruiser": {"power": 2.2, "gear": 0.65, "speed": 2.2, "grip": 1.35, "side_grip": 1.3, "damping": 1.3},
	"Monster": {"power": 7.0, "gear": 1.4, "speed": 2.5, "travel": 3.0, "spring": 3.0, "damping": 2.5, "grip": 3.0, "side_grip": 2.2, "brakes": 2.5},
}

const QUICK_GROUPS := [
	["All", ""],
	["Vehicles", "vehicles"],
	["Car Parts", "parts"],
	["Fuel & Cans", "cans"],
	["Weapons & Ammo", "weapons"],
	["Food", "food"],
	["Car Care", "care"],
	["Lights & Furniture", "decor"],
	["Creatures", "creatures"],
]


class NOSDialWidget extends Control:
	signal dial_changed(val: float)

	var dial_val := 0.60
	var accent_color := Color("#FF942E")

	const ARC_START := -deg_to_rad(120.0)
	const ARC_END := deg_to_rad(120.0)

	func _init() -> void:
		custom_minimum_size = Vector2(248, 238)
		size = Vector2(248, 238)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func set_dial(v: float) -> void:
		dial_val = clampf(snappedf(v, 0.10), 0.10, 1.00)
		queue_redraw()

	func _angle_for_val(v: float) -> float:
		var t := clampf(inverse_lerp(0.10, 1.00, v), 0.0, 1.0)
		return lerpf(ARC_START, ARC_END, t) - PI * 0.5

	func _apply_pointer_pos(mpos: Vector2) -> void:
		var c := size * 0.5 + Vector2(0.0, 8.0)
		var d := mpos - c
		if d.length() < 12.0:
			return
		var ang := atan2(d.y, d.x) + PI * 0.5
		while ang > PI:
			ang -= TAU
		while ang < -PI:
			ang += TAU
		var t := clampf(inverse_lerp(ARC_START, ARC_END, clampf(ang, ARC_START, ARC_END)), 0.0, 1.0)
		var next_v := clampf(snappedf(lerpf(0.10, 1.00, t), 0.10), 0.10, 1.00)
		if not is_equal_approx(next_v, dial_val):
			dial_val = next_v
			queue_redraw()
			dial_changed.emit(dial_val)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				_apply_pointer_pos(mb.position)
				accept_event()
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				var nv := clampf(snappedf(dial_val + 0.10, 0.10), 0.10, 1.00)
				if not is_equal_approx(nv, dial_val):
					dial_val = nv
					queue_redraw()
					dial_changed.emit(dial_val)
				accept_event()
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				var nv2 := clampf(snappedf(dial_val - 0.10, 0.10), 0.10, 1.00)
				if not is_equal_approx(nv2, dial_val):
					dial_val = nv2
					queue_redraw()
					dial_changed.emit(dial_val)
				accept_event()
		elif event is InputEventMouseMotion and ((event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_apply_pointer_pos((event as InputEventMouseMotion).position)
			accept_event()

	func _draw() -> void:
		var c := size * 0.5 + Vector2(0.0, 8.0)
		var r := 92.0
		# Bezel + face
		draw_circle(c, r + 10.0, Color(0.14, 0.16, 0.21, 0.98))
		draw_arc(c, r + 10.0, 0.0, TAU, 48, accent_color * Color(1, 1, 1, 0.55), 2.0, true)
		draw_circle(c, r + 3.0, Color(0.055, 0.062, 0.082, 1.0))

		# Track arc + active fill arc
		var a0 := ARC_START - PI * 0.5
		var a1 := ARC_END - PI * 0.5
		var av := _angle_for_val(dial_val)
		draw_arc(c, r - 12.0, a0, a1, 36, Color(1, 1, 1, 0.12), 10.0, true)
		var pct_norm := clampf(inverse_lerp(0.10, 1.00, dial_val), 0.0, 1.0)
		var fill_col := Color("#2CE6FF").lerp(Color("#FF942E"), clampf(pct_norm * 1.4 - 0.2, 0.0, 1.0))
		if pct_norm >= 0.85:
			fill_col = Color("#FF3B30")
		draw_arc(c, r - 12.0, a0, av, maxi(4, roundi(pct_norm * 32.0)), fill_col, 10.0, true)

		# 10% step ticks & labels (10 .. 100)
		var font := ThemeDB.fallback_font
		for step_i in range(1, 11):
			var sv := float(step_i) * 0.10
			var ang := _angle_for_val(sv)
			var dir := Vector2(cos(ang), sin(ang))
			var inner := c + dir * (r - 20.0)
			var outer := c + dir * (r - 6.0)
			var active_tick := sv <= dial_val + 0.001
			draw_line(inner, outer, fill_col if active_tick else Color(1, 1, 1, 0.35), 2.5 if step_i % 2 == 0 else 1.5, true)
			var tpos := c + dir * (r - 34.0)
			var lbl := "%d" % (step_i * 10)
			var fsz := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
			draw_string(font, tpos + Vector2(-fsz.x * 0.5, fsz.y * 0.35), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 11,
				Color.WHITE if is_equal_approx(sv, dial_val) else Color(1, 1, 1, 0.68))

		# Needle + center cap + % readout
		var ndir := Vector2(cos(av), sin(av))
		draw_line(c - ndir * 12.0, c + ndir * (r - 18.0), Color("#FF3B30"), 3.5, true)
		draw_circle(c, 10.0, Color(0.20, 0.22, 0.28, 1.0))
		draw_circle(c, 6.0, fill_col)

		var pct_txt := "%d%%" % roundi(dial_val * 100.0)
		var psz := font.get_string_size(pct_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 24)
		draw_string(font, c + Vector2(-psz.x * 0.5, 42.0), pct_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, fill_col)


class PhysicsStageHook extends Node:
	var owner_menu: Node
	var is_post := false
	var stage := 0 # 0=pre, 1=post, 2=attach-sync

	func _physics_process(dt: float) -> void:
		if owner_menu == null:
			return
		if stage == 2:
			owner_menu.call("_on_physics_attach_sync")
		elif is_post or stage == 1:
			owner_menu.call("_on_physics_post", dt)
		else:
			owner_menu.call("_on_physics_pre", dt)


## Custom-drawn physical H-pattern Shifter Boot + Chrome Shaft + Shift Knob Ball with gears engraved on top!
## Dynamically widens when a vehicle has more gears (1..10 speeds + Reverse) and moves smoothly with locked mouse delta.
class ShifterWidget extends Control:
	const RAIL_SPACING := 52.0
	const THROW_Y := 56.0
	const GATE_HALF_W := 7.0
	const NEUTRAL_BAND := 17.0
	const ENGAGE_Y := 27.0

	var fwd_count: int = 4
	var has_reverse: bool = true
	var active_gear: int = 0
	var accent_color: Color = Color("#FF942E")
	var knob_base_color: Color = Color("#1C1E24")
	var bg_alpha: float = 0.90
	var edit_highlight: bool = false

	# Normalized knob offset relative to gate center in pixel units:
	# x in [rail_x[0], rail_x[cols-1]], y in [-THROW_Y, +THROW_Y]
	var knob_offset := Vector2.ZERO
	var _cols: int = 3
	var _rail_x: PackedFloat32Array = PackedFloat32Array()
	var _top_gears: PackedInt32Array = PackedInt32Array() # gear id per rail (0 = none)
	var _bot_gears: PackedInt32Array = PackedInt32Array() # gear id per rail (0 = none, -1 = R)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rebuild_rails()

	func configure_gears(new_fwd_count: int, new_has_rev: bool, current_gear: int, snap_knob: bool = false) -> void:
		var fc := clampi(new_fwd_count, 1, 10)
		var changed: bool = (fc != fwd_count or new_has_rev != has_reverse or _rail_x.is_empty())
		fwd_count = fc
		has_reverse = new_has_rev
		active_gear = current_gear
		if changed:
			_rebuild_rails()
		if snap_knob or changed:
			knob_offset = _offset_for_gear(active_gear)
		queue_redraw()

	func snap_to_gear(g: int) -> void:
		active_gear = g
		knob_offset = _offset_for_gear(g)
		queue_redraw()

	func _rebuild_rails() -> void:
		var fwd_cols := maxi(ceili(float(fwd_count) / 2.0), 1)
		# Odd forward count leaves bottom-right slot open for Reverse (e.g. 5-speed: 1-3-5 / 2-4-R).
		# Even forward count adds a dedicated Reverse rail on the right (e.g. 4-speed: 1-3 / 2-4 + R; 6-speed: 1-3-5 / 2-4-6 + R).
		var rev_own_col: bool = has_reverse and (fwd_count % 2 == 0)
		_cols = maxi(fwd_cols + (1 if rev_own_col else 0), 2 if (fwd_count >= 3 or has_reverse) else 1)
		_rail_x.resize(_cols)
		_top_gears.resize(_cols)
		_bot_gears.resize(_cols)
		var span := float(_cols - 1) * RAIL_SPACING
		for c in _cols:
			_rail_x[c] = -span * 0.5 + float(c) * RAIL_SPACING
			var g_odd := c * 2 + 1
			var g_even := c * 2 + 2
			_top_gears[c] = g_odd if g_odd <= fwd_count else 0
			_bot_gears[c] = g_even if g_even <= fwd_count else 0
		if has_reverse:
			_bot_gears[_cols - 1] = -1

		var w := maxf(192.0, 118.0 + float(_cols - 1) * RAIL_SPACING)
		var h := 228.0
		custom_minimum_size = Vector2(w, h)
		size = Vector2(w, h)
		pivot_offset = size * 0.5

	func _offset_for_gear(g: int) -> Vector2:
		if g == 0 or _rail_x.is_empty():
			return Vector2.ZERO
		for c in _cols:
			if _top_gears[c] == g:
				return Vector2(_rail_x[c], -THROW_Y)
			if _bot_gears[c] == g:
				return Vector2(_rail_x[c], THROW_Y)
		return Vector2.ZERO

	## Feeds locked-mouse relative motion through the physical H-gate channels and returns the newly engaged gear.
	func push_mouse_delta(delta: Vector2) -> int:
		if _rail_x.is_empty():
			return active_gear
		var min_x := _rail_x[0]
		var max_x := _rail_x[_cols - 1]
		var nx := knob_offset.x + delta.x
		var ny := knob_offset.y + delta.y

		# If already deep inside a vertical gear slot, pulling toward neutral moves freely along the slot,
		# while sideways mouse pressure gently bevels toward the neutral cross-bar so diagonal shifts feel buttery!
		if absf(knob_offset.y) > NEUTRAL_BAND:
			var cur_col := _nearest_rail(knob_offset.x)
			var slot_x := _rail_x[cur_col]
			var side_push := absf(delta.x)
			if side_push > 1.5 and absf(ny) > NEUTRAL_BAND:
				# Gentle chamfer pulls stick slightly toward neutral when pushing hard sideways against gate wall
				ny = move_toward(ny, 0.0, side_push * 0.42)
			if absf(ny) > NEUTRAL_BAND:
				nx = lerpf(knob_offset.x, slot_x, 0.65)
				nx = clampf(nx, slot_x - 4.0, slot_x + 4.0)
			else:
				nx = clampf(nx, min_x, max_x)
		else:
			# Inside the central horizontal Neutral channel: free X travel across all rails!
			nx = clampf(nx, min_x, max_x)
			if absf(ny) > NEUTRAL_BAND:
				var want_top: bool = ny < 0.0
				var best_c := _nearest_valid_rail(nx, want_top)
				if best_c >= 0 and absf(nx - _rail_x[best_c]) <= RAIL_SPACING * 0.46:
					# Funnel into that gear's vertical slot
					nx = lerpf(nx, _rail_x[best_c], 0.55)
				else:
					# Blocked by gate plate shoulder (e.g. top-right above R where there's no 6th gear)
					ny = clampf(ny, -NEUTRAL_BAND, NEUTRAL_BAND)

		# Clamp vertical throw based on whether the active rail actually has a top/bottom slot
		var col := _nearest_rail(nx)
		var min_y := -THROW_Y if _top_gears[col] != 0 else -NEUTRAL_BAND * 0.65
		var max_y := THROW_Y if _bot_gears[col] != 0 else NEUTRAL_BAND * 0.65
		ny = clampf(ny, min_y, max_y)
		knob_offset = Vector2(nx, ny)

		if ny <= -ENGAGE_Y and _top_gears[col] != 0:
			active_gear = _top_gears[col]
		elif ny >= ENGAGE_Y and _bot_gears[col] != 0:
			active_gear = _bot_gears[col]
		elif absf(ny) < ENGAGE_Y * 0.82:
			active_gear = 0

		queue_redraw()
		return active_gear

	func _nearest_rail(x: float) -> int:
		var best := 0
		var bd := INF
		for c in _cols:
			var d := absf(x - _rail_x[c])
			if d < bd:
				bd = d
				best = c
		return best

	func _nearest_valid_rail(x: float, top: bool) -> int:
		var best := -1
		var bd := INF
		for c in _cols:
			var g := _top_gears[c] if top else _bot_gears[c]
			if g == 0:
				continue
			var d := absf(x - _rail_x[c])
			if d < bd:
				bd = d
				best = c
		return best

	static func _gtext(g: int) -> String:
		if g < 0:
			return "R"
		if g == 0:
			return "N"
		return str(g)

	func _draw() -> void:
		var font: Font = get_theme_default_font()
		var center := Vector2(size.x * 0.5, size.y * 0.54)

		# 1. Outer console bezel
		var housing := StyleBoxFlat.new()
		housing.bg_color = Color(0.05, 0.055, 0.068, bg_alpha)
		housing.border_color = Color(1.0, 0.9, 0.35, 0.95) if edit_highlight else (accent_color * Color(1, 1, 1, 0.72))
		housing.set_border_width_all(2)
		housing.set_corner_radius_all(16)
		draw_style_box(housing, Rect2(Vector2.ZERO, size))

		# Header caption on bezel
		var hdr := "DRAG TO MOVE  ·  SCROLL TO RESIZE" if edit_highlight else ("GEAR: %s" % _gtext(active_gear))
		draw_string(font, Vector2(0, 20), hdr, HORIZONTAL_ALIGNMENT_CENTER, size.x, 12,
			accent_color if not edit_highlight else Color(1.0, 0.92, 0.45))

		# 2. Recessed rubber shift boot rings in center
		var boot_w := maxf(size.x - 34.0, 120.0)
		var boot_h := 162.0
		for ring_i in 3:
			var inset := float(ring_i) * 9.0
			var ring := StyleBoxFlat.new()
			var shade := 0.085 - float(ring_i) * 0.016
			ring.bg_color = Color(shade, shade + 0.004, shade + 0.014, bg_alpha * 0.95)
			ring.border_color = Color(1, 1, 1, 0.06 + float(ring_i) * 0.02)
			ring.set_border_width_all(1)
			ring.set_corner_radius_all(maxi(22 - ring_i * 4, 10))
			draw_style_box(ring, Rect2(
				center - Vector2(boot_w * 0.5 - inset, boot_h * 0.5 - inset),
				Vector2(boot_w - inset * 2.0, boot_h - inset * 2.0)))

		# 3. Machined H-Gate channels cut into the gate plate
		var groove_col := Color(0.02, 0.022, 0.03, 0.95)
		var rim_col := Color(1, 1, 1, 0.14)
		if _cols >= 1:
			var x0 := center.x + _rail_x[0] - GATE_HALF_W
			var x1 := center.x + _rail_x[_cols - 1] + GATE_HALF_W
			var n_rect := Rect2(Vector2(x0, center.y - GATE_HALF_W), Vector2(maxf(x1 - x0, GATE_HALF_W * 2.0), GATE_HALF_W * 2.0))
			var groove_sb := StyleBoxFlat.new()
			groove_sb.bg_color = groove_col
			groove_sb.border_color = rim_col
			groove_sb.set_border_width_all(1)
			groove_sb.set_corner_radius_all(6)
			draw_style_box(groove_sb, n_rect)

			for c in _cols:
				var rx := center.x + _rail_x[c]
				var y_top := center.y - (THROW_Y + GATE_HALF_W if _top_gears[c] != 0 else GATE_HALF_W)
				var y_bot := center.y + (THROW_Y + GATE_HALF_W if _bot_gears[c] != 0 else GATE_HALF_W)
				var v_rect := Rect2(Vector2(rx - GATE_HALF_W, y_top), Vector2(GATE_HALF_W * 2.0, y_bot - y_top))
				draw_style_box(groove_sb, v_rect)

				# Subtle gate plate labels outside slot ends
				if _top_gears[c] != 0:
					var tg := _top_gears[c]
					var tc := accent_color if active_gear == tg else Color(1, 1, 1, 0.34)
					draw_string(font, Vector2(rx - 14.0, center.y - THROW_Y - 12.0), _gtext(tg),
						HORIZONTAL_ALIGNMENT_CENTER, 28.0, 11, tc)
				if _bot_gears[c] != 0:
					var bg := _bot_gears[c]
					var bc := (Color(0.98, 0.32, 0.26) if bg < 0 else accent_color) if active_gear == bg else Color(1, 1, 1, 0.34)
					draw_string(font, Vector2(rx - 14.0, center.y + THROW_Y + 21.0), _gtext(bg),
						HORIZONTAL_ALIGNMENT_CENTER, 28.0, 11, bc)

		# Boot pivot socket at center
		draw_circle(center, 11.0, Color(0.015, 0.015, 0.02, 0.95))
		draw_arc(center, 11.0, 0.0, TAU, 24, Color(1, 1, 1, 0.16), 1.5, true)

		# 4. Chrome Shifter Shaft from boot pivot to dynamic ball position
		var ball_pos := center + knob_offset
		draw_line(center + Vector2(3, 5), ball_pos + Vector2(4, 7), Color(0, 0, 0, 0.45), 11.0, true)
		draw_line(center, ball_pos, Color(0.52, 0.55, 0.62, 1.0), 9.0, true)
		draw_line(center + Vector2(-1.5, -1.5), ball_pos + Vector2(-1.5, -1.5), Color(0.88, 0.91, 0.96, 0.9), 3.2, true)

		# 5. The Shifter Ball (scales slightly wider when vehicle has 7–10 gears so top engraving fits cleanly!)
		var ball_r := clampf(33.0 + float(maxi(_cols - 3, 0)) * 4.5, 33.0, 48.0)
		var ball_col := accent_color.darkened(0.45) if knob_base_color.a < 0.1 else knob_base_color

		# Drop shadow under shifter ball
		draw_circle(ball_pos + Vector2(4.0, 6.0), ball_r + 1.5, Color(0, 0, 0, 0.52))
		# Outer sphere body + upper-left lighting gradient
		draw_circle(ball_pos, ball_r, ball_col.darkened(0.22))
		draw_circle(ball_pos + Vector2(-ball_r * 0.10, -ball_r * 0.10), ball_r * 0.88, ball_col)
		draw_circle(ball_pos + Vector2(-ball_r * 0.24, -ball_r * 0.26), ball_r * 0.52, ball_col.lightened(0.14))
		draw_arc(ball_pos, ball_r, 0.0, TAU, 48, Color(1, 1, 1, 0.26), 1.6, true)

		# Top engraved Shift-Pattern Medallion Cap on the Shifter Ball!
		var cap_r := ball_r * 0.77
		draw_circle(ball_pos, cap_r, Color(0.065, 0.07, 0.088, 0.94))
		var ring_tint := Color(0.98, 0.32, 0.26) if active_gear < 0 else (Color(0.38, 0.82, 1.0) if active_gear == 0 else accent_color)
		draw_arc(ball_pos, cap_r, 0.0, TAU, 40, ring_tint * Color(1, 1, 1, 0.88), 2.0, true)

		# Miniature H-pattern diagram & ALL gears drawn right on top of the Shifter Ball cap!
		var mini_span_x := cap_r * 1.18
		var mini_dx := (mini_span_x / float(maxi(_cols - 1, 1))) if _cols > 1 else 0.0
		var mini_x0 := -mini_span_x * 0.5 if _cols > 1 else 0.0
		var mini_throw_y := cap_r * 0.42
		var engrave_line := Color(1, 1, 1, 0.38)

		if _cols > 1:
			draw_line(
				ball_pos + Vector2(mini_x0, 0),
				ball_pos + Vector2(mini_x0 + mini_span_x, 0),
				Color(0.38, 0.82, 1.0, 0.85) if active_gear == 0 else engrave_line,
				1.6, true)

		var mini_fs := 11 if _cols <= 3 else (10 if _cols == 4 else 9)
		for c in _cols:
			var mx := ball_pos.x + (mini_x0 + float(c) * mini_dx)
			var tg := _top_gears[c]
			var bg := _bot_gears[c]
			if tg != 0:
				var is_act: bool = (active_gear == tg)
				draw_line(Vector2(mx, ball_pos.y), Vector2(mx, ball_pos.y - mini_throw_y * 0.58),
					accent_color if is_act else engrave_line, 2.0 if is_act else 1.4, true)
				if is_act:
					draw_circle(Vector2(mx, ball_pos.y - mini_throw_y), 7.5, accent_color * Color(1, 1, 1, 0.28))
				draw_string(font, Vector2(mx - 10.0, ball_pos.y - mini_throw_y + float(mini_fs) * 0.36),
					_gtext(tg), HORIZONTAL_ALIGNMENT_CENTER, 20.0, mini_fs + (1 if is_act else 0),
					accent_color if is_act else Color(0.9, 0.92, 0.96, 0.86))
			if bg != 0:
				var is_act_b: bool = (active_gear == bg)
				var b_tint := Color(0.98, 0.32, 0.26) if bg < 0 else accent_color
				draw_line(Vector2(mx, ball_pos.y), Vector2(mx, ball_pos.y + mini_throw_y * 0.58),
					b_tint if is_act_b else engrave_line, 2.0 if is_act_b else 1.4, true)
				if is_act_b:
					draw_circle(Vector2(mx, ball_pos.y + mini_throw_y), 7.5, b_tint * Color(1, 1, 1, 0.28))
				draw_string(font, Vector2(mx - 10.0, ball_pos.y + mini_throw_y + float(mini_fs) * 0.36),
					_gtext(bg), HORIZONTAL_ALIGNMENT_CENTER, 20.0, mini_fs + (1 if is_act_b else 0),
					b_tint if is_act_b else (Color(1.0, 0.55, 0.5, 0.88) if bg < 0 else Color(0.9, 0.92, 0.96, 0.86)))

		if active_gear == 0:
			draw_circle(ball_pos, 6.8, Color(0.2, 0.55, 0.8, 0.35))
			draw_string(font, Vector2(ball_pos.x - 9.0, ball_pos.y + 3.5), "N",
				HORIZONTAL_ALIGNMENT_CENTER, 18.0, 10, Color(0.45, 0.86, 1.0))

		# Glossy glass reflection arc across upper-left of cap
		draw_arc(ball_pos, cap_r * 0.88, deg_to_rad(200.0), deg_to_rad(260.0), 16, Color(1, 1, 1, 0.25), 2.2, true)


var _open := false
var _hud_editing := false
var _root: Control
var _panel: PanelContainer
var _title_lbl: Label
var _ver_lbl: Label
var _tabs: TabBar
var _pages: Array[Control] = []

# --- global UI & hotkey settings
var _accent: Color = DEFAULT_ACCENT
var _ui_scale := 1.0
var _menu_bind_kind := "key"
var _menu_bind_code: int = KEY_F10
var _menu_insert_backup := true
var _del_enabled := true
var _del_bind_kind := "key"
var _del_bind_code: int = KEY_DELETE
var _rebind_target := "" # "", "shift", "menu", or "delete"
var _accent_labels: Array[Label] = []
var _accent_sub_panels: Array[PanelContainer] = []

# --- customizable Shifter & Status HUD layout/colors
var _shifter_pos_norm := Vector2(0.50, 0.69)
var _shifter_scale := 1.0
var _shifter_sens := 0.95
var _shifter_always_show := false
var _shifter_custom_col := false
var _shifter_col := Color("#FF942E")
var _shifter_knob_col := Color("#1C1E24")
var _shifter_bg_alpha := 0.90

var _hud_pos_norm := Vector2(0.88, 0.91)
var _hud_scale := 1.0
var _hud_custom_col := false
var _hud_col := Color("#FF942E")
var _hud_bg_alpha := 0.86

# --- spawn tab & storage options
var _search: LineEdit
var _category: OptionButton
var _quick_group := ""
var _quick_bar: HFlowContainer
var _grid: GridContainer
var _grid_scroll: ScrollContainer
var _count_label: Label
var _card_group := ButtonGroup.new()
var _cards_by_key := {}
var _todo: Array = []
var _all: Array = []
var _known_count := -1
var _selected: Dictionary = {}
var _sel_name: Label
var _sel_cat: Label
var _qty: SpinBox
var _spawn_btn: Button
var _vp: SubViewport
var _vp_box: SubViewportContainer
var _pivot: Node3D
var _holder: Node3D
var _cam: Camera3D
var _preview_icon: TextureRect
var _preview_note: Label
var _spin := true
var _dragging := false
var _zoom := 1.0
var _base_dist := 3.0
var _base_height := 1.0
var _card_styles := {}

var _storage_panel: PanelContainer
var _storage_title: Label
var _fluid_row: HBoxContainer
var _fluid_opt: OptionButton
var _fluid_choices_cur: Array = []
var _amt_label: Label
var _amt_slider: HSlider
var _amt_spin: SpinBox
var _storage_spec: Dictionary = {}
var _storage_syncing := false

# --- vehicle tab
var _target: Node = null
var _target_label: Label
var _target_warn: Label
var _readout: Label
var _sliders := {}
var _value_labels := {}
var _gear_count_spin: SpinBox
var _gear_count_stock_lbl: Label
var _gear_count_syncing := false
var _gear_box_holder: VBoxContainer
var _gear_note: Label
var _fluids_toggle: CheckButton
var _preset: OptionButton
var _syncing := false
var _watch_t := 0.0

# --- manual shifting & realistic ignition tab + overlays
var _manual_shift := false
var _no_auto_start := false
var _show_shift_hud := true
var _shift_bind_kind := "key"
var _shift_bind_code: int = KEY_ALT

var _manual_check: Button
var _no_autostart_check: Button
var _hud_check: Button
var _always_shifter_check: Button
var _sens_slider: HSlider
var _sens_val_lbl: Label
var _rebind_btn: Button
var _manual_status_lbl: Label
var _manual_test_gears: HFlowContainer

var _shift_gate_open := false
var _shift_gate_vehicle: Node = null
var _hud_layer_root: Control
var _shifter_widget: ShifterWidget
var _hud_panel: PanelContainer
var _hud_gear_lbl: Label
var _hud_info_lbl: Label

# HUD interactive editor state
var _hud_editor_dock: PanelContainer
var _hud_drag_what := "" # "", "shifter", "hud"
var _hud_drag_offset := Vector2.ZERO
var _ed_shifter_scale: HSlider
var _ed_shifter_alpha: HSlider
var _ed_hud_scale: HSlider
var _ed_hud_alpha: HSlider

var _hook_pre: PhysicsStageHook
var _hook_post: PhysicsStageHook
var _hook_attach: PhysicsStageHook

# --- attach, battery & tools tab
var _attach_any := false
var _attach_mode := 1
var _force_held_attach_rot := true
var _held_rot_check: Button
var _god_mode_pref := false
var _game_speed := 1.0
var _fix_battery := true
var _attach_check: Button
var _attach_mode_opt: OptionButton
var _attach_status: Label
var _fix_bat_check: Button
var _bat_status_lbl: Label
var _no_seat_collision := false
var _seat_noclip_check: Button
var _del_check: Button
var _del_rebind_btn: Button
var _god_check: Button
var _noclip_btn: Button
var _speed_slider: HSlider
var _speed_val: Label
var _attach_script_cache: GDScript = null

# --- world generation tab & pre-start modal
var _world_biome_mode := "dynamic"
var _building_mult := 1.0
var _loot_mult := 1.0
var _show_start_popup := true
var _world_biome_opt: OptionButton
var _bldg_slider: HSlider
var _bldg_val_lbl: Label
var _loot_slider: HSlider
var _loot_val_lbl: Label
var _start_popup_check: Button
var _world_status_lbl: Label

var _start_modal_root: Control
var _start_biome_opt: OptionButton
var _start_bldg_slider: HSlider
var _start_bldg_lbl: Label
var _start_loot_slider: HSlider
var _start_loot_lbl: Label
var _menu_start_hooked := false

# --- per-save biome & full mod state persistence
var _save_biome_map: Dictionary = {}
var _seed_biome_map: Dictionary = {}
var _pending_load_biome := ""
var _pending_load_seed := 0
var _pending_load_state: Dictionary = {}
var _active_save_biome := ""
var _saves_hooked := false

# --- battery runtime tracking
var _loose_bat_cache: Dictionary = {} # instance_id -> [Vector3 world_pos, float charge, int msec]
var _bat_toast_cd := 0.0

# --- nitrous oxide (NOS) system
var _nos_dial_slider: HSlider
var _nos_dial_val_lbl: Label
var _nos_dial_syncing := false
var _nos_mouth_script: GDScript = null
var _nos_icon_cache: Texture2D = null
var _dash_icon_cache: Texture2D = null
var _nos_toast_cd := 0.0
var _nos_v_box: PanelContainer
var _nos_dial_modal: Control
var _nos_dial_widget: NOSDialWidget
var _nos_dial_modal_info: Label
var _nos_dial_target_id := 0

# --- modded items toggle & dedicated tab
var _modded_items_enabled := true
var _mod_items_check: Button
var _mod_status_lbl: Label
var _mod_items_body: Control
var _mod_disabled_panel: PanelContainer
var _mod_sel_key := "nos_bottle"
var _mod_cards: Dictionary = {}
var _mod_sel_title: Label
var _mod_sel_desc: Label
var _mod_vp: SubViewport
var _mod_cam: Camera3D
var _mod_pivot: Node3D
var _mod_holder: Node3D
var _mod_zoom := 1.0
var _mod_base_dist := 1.2
var _mod_base_h := 0.35
var _mod_dragging := false
var _mod_spin := true
var _mod_amt_row: Control
var _mod_amt_slider: HSlider
var _mod_amt_spin: SpinBox
var _mod_qty: SpinBox
var _mod_amt_syncing := false
var _mod_spawn_btn: Button
var _mod_diag_panel_sync := false
var _mod_right_scroll: ScrollContainer
var _spawner_right_scroll: ScrollContainer

# --- modded lights & control GUI
const DIGITAL_DASH_DRAIN := 0.0007
const MOD_LIGHT_DRAIN := 0.0010
const MOD_LIGHT_DEFS := {
	"spot_light": ["Spotlight (Stand)", 5.5, Color("#F5FAFF"), "Attachable high-beam spotlight on a tripod/pedestal stand. Press E for color/brightness/power, F to pick up, G to attach."],
	"bar_light": ["Fluorescent Bar Light", 3.6, Color("#F2FAFF"), "Long fluorescent tube bar light. Ideal for roofs, bumpers, cabins, or garages. Press E for color/brightness/power."],
	"circle_light": ["Small Circle Light", 4.2, Color("#FFF4E0"), "Compact round auxiliary light (~half headlight size). Press E for color/brightness/power, G to attach anywhere."],
	"light_bulb": ["Light Bulb", 2.4, Color("#FFE8B0"), "Aesthetic E27 glowing light bulb for cabins, hoods, trunks, or custom builds. Press E for color/brightness/power."],
}
const LIGHT_SWATCHES := [
	Color("#FFF4D6"), Color("#F5FAFF"), Color("#FFAA33"), Color("#FF3333"),
	Color("#55CCFF"), Color("#00FFD5"), Color("#C060FF"), Color("#66FF66"),
]
var _light_icon_cache: Dictionary = {}
var _light_modal: Control
var _light_target_id := 0
var _light_modal_title: Label
var _light_modal_status: Label
var _light_power_btn: Button
var _light_swatch_rect: ColorRect
var _light_hex_edit: LineEdit
var _light_rgb_sliders: Array[HSlider] = []
var _light_rgb_vals: Array[Label] = []
var _light_bright_slider: HSlider
var _light_bright_lbl: Label
var _light_ui_syncing := false
var _copied_light_values: Dictionary = {"color": Color("#FFF4D6"), "brightness": 1.0}

# --- vehicle garage & 7-part color customizer
const GARAGE_CATS := [
	["body", "Body"],
	["panels", "Panels"],
	["interior", "Interior"],
	["wheels", "Wheels"],
	["lights", "Lights"],
	["windows", "Windows"],
	["frame", "Frame"],
]
const GARAGE_SWATCHES := [
	Color("#D92323"), Color("#181A1E"), Color("#F2F4F8"), Color("#F5C428"),
	Color("#1D5FD6"), Color("#1CE6FF"), Color("#29A847"), Color("#FF7324"),
	Color("#8A3FFC"), Color("#9BA3AE"),
]
var _garage_catalog: Array[Dictionary] = []
var _garage_filtered: Array[Dictionary] = []
var _garage_builds: Array[Dictionary] = []
var _garage_sel_entry: Dictionary = {}
var _garage_sel_slot_id := ""
var _garage_colors: Dictionary = {}
var _garage_active_cat := "body"
var _garage_preview_attached: Array = []
var _garage_saved_tuning: Dictionary = {}
var _garage_saved_nos_dial := 0.60
var _garage_linked_veh_id := 0
var _garage_copied_color := Color("#D92323")
var _garage_ui_syncing := false
var _garage_clean_car := false

var _garage_search: LineEdit
var _garage_veh_list: ItemList
var _garage_slots_vbox: VBoxContainer
var _garage_save_name: LineEdit
var _garage_vp: SubViewport
var _garage_cam: Camera3D
var _garage_pivot: Node3D
var _garage_holder: Node3D
var _garage_zoom := 1.0
var _garage_base_dist := 5.5
var _garage_base_h := 1.4
var _garage_dragging := false
var _garage_spin := true
var _garage_model_lbl: Label
var _garage_status_lbl: Label
var _garage_cat_btns: Dictionary = {}
var _garage_swatch_rect: ColorRect
var _garage_hex_edit: LineEdit
var _garage_rgb_sliders: Array[HSlider] = []
var _garage_rgb_vals: Array[Label] = []
var _garage_alpha_slider: HSlider
var _garage_alpha_lbl: Label
var _garage_mat_cache: Dictionary = {}

# --- modded attachable safes & interior physlock
const MOD_SAFE_DEFS := {
	"safe_small": ["Small Safe", Vector3(0.36, 0.28, 0.30), 0.022, 9.0, Color("#3B424E"), "Compact armored safe box. Open door with E (or hold-drag), G to attach to a car, interior physlock secures items inside!"],
	"safe_medium": ["Medium Safe", Vector3(0.56, 0.56, 0.54), 0.028, 16.0, Color("#323842"), "Car-seat sized steel safe. Open door with E (or hold-drag), G to attach, interior physlock stops items flying out!"],
	"safe_large": ["Large Safe", Vector3(1.18, 0.52, 0.78), 0.032, 28.0, Color("#2A3038"), "Car-trunk sized vault chest. Open door with E (or hold-drag), G to attach, interior physlock locks cargo inside!"],
	"safe_huge": ["Huge Safe", Vector3(1.56, 0.58, 1.12), 0.036, 42.0, Color("#232830"), "Car-hood sized armored locker. Open door with E (or hold-drag), G to attach, interior physlock protects cargo at any speed!"],
}
const SAFE_FREEZE_DELAY := 1.25
const EV_BATTERY_SOURCE := "maker:user://mods/tldmm_parts.gd|make:ev_battery"
const EV_MOTOR_SOURCE := "maker:user://mods/tldmm_parts.gd|make:ev_motor"
const EV_MOTOR_KIND := "mod_electric:ev_motor"
const EV_NORMAL_BAT_DRAIN_FULL := 1.0 / 300.0
const EV_DOUBLE_BAT_DRAIN_FULL := 1.0 / 900.0
const EV_SILENT_KMH := 30.0
const SOLAR_PANEL_CHARGE_RATE := 0.0024
var _safe_icon_cache: Dictionary = {}
var _safe_riding: Dictionary = {} # safe_id -> { item_id -> [RigidBody3D, Transform3D] }
var _safe_resting: Dictionary = {} # safe_id -> { item_id -> float }
var _safe_scan_t := 0.0
var _pending_safe_cargo: Array[Dictionary] = []
var _fo_script_cache: Variant = null
var _ev_bat_icon_cache: Texture2D
var _ev_motor_icon_cache: Texture2D
var _solar_icon_cache: Texture2D
var _ev_hum_stream: AudioStreamWAV
var _silent_wav_stream: AudioStreamWAV
var _daynight_cache: Node = null
var _settings_hooked := false
var _config_dirty := false

# --- menu settings tab
var _menu_rebind_btn: Button
var _menu_backup_check: Button
var _del_rebind_btn2: Button
var _scale_slider: HSlider
var _scale_val_lbl: Label
var _scale_syncing := false
var _color_sliders: Array[HSlider] = []
var _color_vals: Array[Label] = []
var _hex_edit: LineEdit
var _color_swatch_preview: PanelContainer
var _color_syncing := false

# --- redesigned UI component registries
var _toggle_pills: Array[Button] = []
var _styled_buttons: Array[Button] = []
var _section_cards: Array[PanelContainer] = []

# --- live runtime console & session log file
var _console_mutex := Mutex.new()
var _console_file: FileAccess = null
var _console_logger: RefCounted = null
var _console_pending: Array[Dictionary] = []
var _console_entries: Array[Dictionary] = []
var _console_seen_raw: Dictionary = {}
var _console_godot_offset := 0
var _console_poll_t := 0.0
var _console_dirty := false
var _console_err_count := 0
var _console_warn_count := 0
var _console_filters: Dictionary = {"error": true, "warn": true, "mod": true, "info": true}
var _console_rich: RichTextLabel
var _console_stats_lbl: Label
var _console_search: LineEdit
var _console_filter_btns: Dictionary = {}
var _console_tab_err_last := -1


func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 500
	if not InputMap.has_action(SILENT_ACTION):
		InputMap.add_action(SILENT_ACTION)
	_init_console_logger()
	_load_config()
	_load_garage_builds()
	_register_custom_hud_icons()

	_hook_pre = PhysicsStageHook.new()
	_hook_pre.name = "PhysicsPreHook"
	_hook_pre.owner_menu = self
	_hook_pre.is_post = false
	_hook_pre.process_physics_priority = -50
	add_child(_hook_pre)

	_hook_post = PhysicsStageHook.new()
	_hook_post.name = "PhysicsPostHook"
	_hook_post.owner_menu = self
	_hook_post.is_post = true
	_hook_post.stage = 1
	_hook_post.process_physics_priority = 50
	add_child(_hook_post)

	_hook_attach = PhysicsStageHook.new()
	_hook_attach.name = "PhysicsAttachSyncHook"
	_hook_attach.owner_menu = self
	_hook_attach.stage = 2
	_hook_attach.process_physics_priority = 150
	add_child(_hook_attach)

	_build_hud_widgets()
	_build_ui()
	_build_hud_editor_dock()
	_build_start_world_modal()
	_build_nos_dial_modal()
	_build_light_modal()
	_sync_all_tabs_from_state()
	_root.visible = false
	get_viewport().size_changed.connect(_on_viewport_resized)
	get_tree().node_added.connect(_on_tree_node_added)
	if not _is_self_test():
		_apply_persisted_runtime_prefs()
		_apply_persisted_runtime_prefs.call_deferred()
		_hook_settings_defined.call_deferred()
	_load_world_biomes_registry()
	_hook_saves_signals.call_deferred()
	_hook_menu_start.call_deferred()
	print("[TLD Mod Menu] v%s loaded. Toggle hotkey: %s." % [VERSION, _menu_hotkey_summary()])
	if _is_self_test():
		_run_self_test.call_deferred()


func _run_self_test() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	open()
	var previewed_3d := 0
	for s: Dictionary in _all:
		_select(s)
		if _vp_box.visible:
			previewed_3d += 1
	var storage_hits := 0
	for fake: Dictionary in [
		{"label": "Fuel can", "category": "The Long Drive/Cans and barrels"},
		{"label": "Barrel", "category": "The Long Drive/Cans and barrels"},
		{"label": "Revolver ammo", "category": "The Long Drive/Weapons"},
		{"label": "Shotgun shells", "category": "The Long Drive/Weapons"},
		{"label": "Machine pistol ammo", "category": "The Long Drive/Weapons"},
		{"label": "Air rifle pellets", "category": "The Long Drive/Weapons"},
		{"label": "Revolver", "category": "The Long Drive/Weapons"},
	]:
		var sp := _detect_storage_spec(fake, null)
		if not sp.is_empty():
			storage_hits += 1
			_configure_storage_ui(sp)
			var dummy := RigidBody3D.new()
			_apply_spawn_storage(dummy)
			dummy.free()

	# Test vehicle tuning, dynamic gear count expansion (4 -> 7 speeds!), shifter ball physics & HUD editor
	var tested_cars := 0
	var was_ms := _manual_shift
	var was_na := _no_auto_start
	var was_bat := _fix_battery
	_manual_shift = true
	_no_auto_start = true
	_fix_battery = true
	for vp: String in ["res://addons/tld_items/car01_vehicle.tscn", "res://addons/tld_items/cars/car02_full.tscn"]:
		if ResourceLoader.exists(vp):
			var v := (load(vp) as PackedScene).instantiate()
			get_tree().root.add_child(v)
			_target = v
			_base_of(v)
			_set_vehicle_gear_count(v, 7)
			var lay7 := _vehicle_gear_layout(v)
			assert(int(lay7.get("count", 0)) == 7)
			_shifter_widget.configure_gears(int(lay7.get("count", 7)), bool(lay7.get("has_reverse", true)), 0, true)
			_shifter_widget.push_mouse_delta(Vector2(100.0, -70.0))
			_apply_preset("Dragster")
			_refill_fluids(v, true)
			# Test fixed battery system: real drain, Terminal Usable text update, radio/lights/interior cutout on battery removal
			_set_vehicle_battery_charge(v, 0.50)
			if "lights_on" in v:
				v.set("lights_on", true)
			_tick_battery_system(1.0)
			var bnode := v.get_node_or_null(^"Battery")
			if bnode != null:
				assert(_get_battery_charge(bnode) < 0.50)
				for cu in bnode.find_children("Usable", "Node", true, false):
					if cu.get_parent() and str(cu.get_parent().name).begins_with("Terminal"):
						assert(str(cu.get("text")) != "Battery: 30 %")
			var rnode := v.get_node_or_null(^"RadioSound")
			if rnode != null:
				rnode.set("volume", 5)
			if bnode != null:
				bnode.set("mounted", false)
			_enforce_battery_physics(v, false)
			if "lights_on" in v:
				assert(not bool(v.get("lights_on")))
			if rnode != null:
				assert(int(rnode.get("volume")) == 0)
			for il_u2 in _vehicle_interior_light_usables(v):
				assert(not bool(il_u2.get("on")))
			if bnode != null:
				bnode.set("mounted", true)
			_set_vehicle_battery_charge(v, 1.0)
			if bnode != null:
				assert(is_equal_approx(_get_battery_charge(bnode), 1.0))
			_set_manual_gear(v, 6)
			_apply_manual_pre(v, null, 0.016)
			_apply_manual_post(v, 0.016)
			_set_vehicle_gear_count(v, 0) # restore stock gears
			_restore_vehicle_auto_drive(v)
			_apply_preset("Stock (1.0x)")
			tested_cars += 1
			v.queue_free()
	_manual_shift = was_ms
	_no_auto_start = was_na
	_fix_battery = was_bat
	# Verify ignition stays ON when exiting a vehicle unless player explicitly toggles ignition OFF
	var ign_car := RigidBody3D.new()
	ign_car.add_to_group(&"vehicle")
	var ic_scr := GDScript.new()
	ic_scr.source_code = "extends RigidBody3D\nvar ignition := false\nvar engine_on := false\nvar starter := false\nvar has_drv := true\nfunc driver(): return self if has_drv else null\n"
	ic_scr.reload()
	ign_car.set_script(ic_scr)
	var ibat := Node3D.new()
	ibat.name = "Battery"
	var ib_scr := GDScript.new()
	ib_scr.source_code = "extends Node3D\nvar mounted := true\n"
	ib_scr.reload()
	ibat.set_script(ib_scr)
	ign_car.add_child(ibat)
	get_tree().root.add_child(ign_car)
	_set_vehicle_battery_charge(ign_car, 0.80)
	ign_car.set("ignition", true)
	_sync_vehicle_ignition_locks(null, true)
	assert(bool(ign_car.get_meta(&"tldmm_keep_ign", false)))
	# Simulate player exiting vehicle + vanilla resetting ignition = false
	ign_car.set("has_drv", false)
	ign_car.set("ignition", false)
	_sync_vehicle_ignition_locks(null, true)
	assert(bool(ign_car.get("ignition")))
	# Simulate player re-entering and explicitly turning ignition OFF
	ign_car.set("has_drv", true)
	ign_car.set("ignition", false)
	_sync_vehicle_ignition_locks(null, true)
	assert(not bool(ign_car.get_meta(&"tldmm_keep_ign", true)))
	ign_car.set("has_drv", false)
	_sync_vehicle_ignition_locks(null, true)
	assert(not bool(ign_car.get("ignition")))
	ign_car.free()
	await get_tree().process_frame
	_target = null

	# Test all 6 biome generator modes & Start popup UI
	var tested_biomes := 0
	for bm: Array in BIOME_MODES:
		var gen := _build_world_generator(str(bm[0]), 12345)
		if gen != null:
			var blist: Variant = gen.get("biomes")
			assert(blist is Array and (blist as Array).size() >= 1)
			tested_biomes += 1
	_open_start_world_modal()
	assert(is_instance_valid(_start_modal_root) and _start_modal_root.visible)
	_close_start_world_modal()

	# Test NOS bottle creation, Nitrogen liquid, G-attach compatibility, multi-bottle dial sync & drain
	var nos_b1 := _create_nos_bottle_node(10.0, 0.40)
	var nos_b2 := _create_nos_bottle_node(8.0, 0.60)
	assert(nos_b1 != null and nos_b2 != null)
	assert(nos_b1.get_node_or_null(^"Attachable") != null)
	var liq1: Dictionary = nos_b1.get_meta(&"liquid", {}) as Dictionary
	assert(str(liq1.get("kind", "")) == "nitrogen" and is_equal_approx(float(liq1.get("amount", 0.0)), 10.0))
	var mock_car := Vehicle.new() if ClassDB.class_exists(&"Vehicle") else RigidBody3D.new()
	mock_car.add_to_group(&"vehicle")
	get_tree().root.add_child(mock_car)
	get_tree().root.add_child(nos_b1)
	get_tree().root.add_child(nos_b2)
	nos_b1.set_meta(&"attached_to", mock_car)
	nos_b2.set_meta(&"attached_to", mock_car)
	(nos_b1.get_node(^"Attachable")).set("attached", true)
	(nos_b2.get_node(^"Attachable")).set("attached", true)
	var attached_nos := _nos_bottles_on_vehicle(mock_car)
	assert(attached_nos.size() == 2)
	_set_nos_bottle_dial(nos_b1, 0.80, false)
	assert(is_equal_approx(_get_nos_bottle_dial(nos_b2), 0.80))
	_open_nos_dial_modal(nos_b1)
	assert(is_instance_valid(_nos_dial_modal) and _nos_dial_modal.visible)
	_apply_nos_dial_from_modal(0.30)
	assert(is_equal_approx(_get_nos_bottle_dial(nos_b1), 0.30) and is_equal_approx(_get_nos_bottle_dial(nos_b2), 0.30))
	_close_nos_dial_modal()
	# Held-rotation attach check: unattached attachable must have sits=false, rigid=true
	var test_att := Node.new()
	test_att.add_to_group(&"tld_attachable")
	var ta_sc := GDScript.new()
	ta_sc.source_code = "extends Node\nvar attached := false\nvar rigid := false\nvar sits := true\n"
	ta_sc.reload()
	test_att.set_script(ta_sc)
	get_tree().root.add_child(test_att)
	_tick_attach_held_rotation()
	assert(bool(test_att.get("rigid")) and not bool(test_att.get("sits")))
	test_att.free()
	_consume_nos_bottles(attached_nos, 0.5)
	assert(float((nos_b1.get_meta(&"liquid") as Dictionary).get("amount", 10.0)) < 10.0)
	assert(float((nos_b2.get_meta(&"liquid") as Dictionary).get("amount", 8.0)) < 8.0)
	# Verify pocket inventory icon registration + door opening attachment resolver
	_register_custom_hud_icons()
	var icons_scr: Variant = load("res://addons/tld_items/icons/tld_icons.gd")
	assert(icons_scr is Script)
	assert(icons_scr.call("for_thing", nos_b1) is Texture2D)

	var mock_door := Node3D.new()
	var mock_open_scr := GDScript.new()
	mock_open_scr.source_code = "extends Node3D\nvar _shapes := []\n"
	mock_open_scr.reload()
	mock_door.set_script(mock_open_scr)
	var mock_cs := CollisionShape3D.new()
	var mock_box := BoxShape3D.new()
	mock_cs.shape = mock_box
	mock_door.set("_shapes", [[mock_cs, Transform3D.IDENTITY]])
	var mock_veh_scr := GDScript.new()
	mock_veh_scr.source_code = "extends RigidBody3D\nvar openings := []\n"
	mock_veh_scr.reload()
	var mock_veh := RigidBody3D.new()
	mock_veh.set_script(mock_veh_scr)
	mock_veh.add_to_group(&"vehicle")
	mock_veh.add_child(mock_door)
	mock_veh.set("openings", [mock_door])
	var own_id := mock_veh.create_shape_owner(mock_cs)
	mock_veh.shape_owner_add_shape(own_id, mock_box)
	get_tree().root.add_child(mock_veh)
	assert(_opening_for_ray_hit({"collider": mock_veh, "shape": 0}) == mock_door)
	mock_veh.free()
	mock_cs.free()

	nos_b1.free()
	nos_b2.free()
	mock_car.free()

	# Test Modded Items OFF gating: fluid list hides nitrogen & world loot skips modded spawns
	var was_mod_en := _modded_items_enabled
	_set_modded_items_enabled(false, false)
	_configure_storage_ui({"mode": "liquid", "title": "Can", "max": 20.0, "default": 20.0, "fluid": "fuel", "integer": false, "unit": "L"})
	var has_nitro := false
	for fp: Array in _fluid_choices_cur:
		if str(fp[0]) == "nitrogen":
			has_nitro = true
	assert(not has_nitro)
	assert(not _mod_items_body.visible and _mod_disabled_panel.visible)
	_set_modded_items_enabled(true, false)
	_configure_storage_ui({"mode": "liquid", "title": "Can", "max": 20.0, "default": 20.0, "fluid": "fuel", "integer": false, "unit": "L"})
	has_nitro = false
	for fp2: Array in _fluid_choices_cur:
		if str(fp2[0]) == "nitrogen":
			has_nitro = true
	assert(has_nitro and _mod_items_body.visible and not _mod_disabled_panel.visible)
	_modded_items_enabled = was_mod_en
	_refresh_modded_items_tab()

	# Test Digital Dashboard modded item creation, pocket icon, screen pickup collider & ignition/battery power gating
	var dd := _create_digital_dash_node()
	assert(dd != null and dd.get_node_or_null(^"Attachable") != null)
	assert(icons_scr.call("for_thing", dd) is Texture2D)
	var d_area := dd.get_node_or_null(^"DashPowerArea") as Area3D
	assert(d_area != null and d_area.position.x > 0.10)
	get_tree().root.add_child(dd)
	# Standalone (unattached): must remain OFF
	_refresh_digital_dash(dd)
	assert(not bool(dd.get_meta(&"tldmm_dash_active", true)))

	var d_car := RigidBody3D.new()
	d_car.add_to_group(&"vehicle")
	var dcar_scr := GDScript.new()
	dcar_scr.source_code = "extends RigidBody3D\nvar ignition := false\n"
	dcar_scr.reload()
	d_car.set_script(dcar_scr)
	var dbat := Node3D.new()
	dbat.name = "Battery"
	var dbat_scr := GDScript.new()
	dbat_scr.source_code = "extends Node3D\nvar mounted := false\n"
	dbat_scr.reload()
	dbat.set_script(dbat_scr)
	d_car.add_child(dbat)
	get_tree().root.add_child(d_car)
	_set_vehicle_battery_charge(d_car, 0.80)
	dd.set_meta(&"attached_to", d_car)
	(dd.get_node(^"Attachable")).set("attached", true)
	assert(_attached_vehicle_of_prop(dd) == d_car)
	# Missing battery & ignition OFF -> must be OFF and draw 0 battery
	_refresh_digital_dash(dd)
	assert(not bool(dd.get_meta(&"tldmm_dash_active", true)))
	assert(is_equal_approx(_attached_electrics_drain(d_car), 0.0))
	# Mounted battery, but ignition OFF -> must remain OFF
	dbat.set("mounted", true)
	_refresh_digital_dash(dd)
	assert(not bool(dd.get_meta(&"tldmm_dash_active", true)))
	assert(is_equal_approx(_attached_electrics_drain(d_car), 0.0))
	# Mounted battery AND ignition ON -> turns ON with reduced DIGITAL_DASH_DRAIN
	d_car.set("ignition", true)
	_tick_digital_dashboards()
	assert(bool(dd.get_meta(&"tldmm_dash_active", false)))
	assert(is_equal_approx(_attached_electrics_drain(d_car), DIGITAL_DASH_DRAIN))
	# Turn ignition OFF -> cuts display & drain immediately without clearing want_on; turning back ON wakes it up
	d_car.set("ignition", false)
	_tick_digital_dashboards()
	assert(not bool(dd.get_meta(&"tldmm_dash_active", true)))
	assert(is_equal_approx(_attached_electrics_drain(d_car), 0.0))
	dd.free()
	d_car.free()

	# Verify rigid attachment drift/interpolation lock on moving vehicles
	var drift_car := RigidBody3D.new()
	drift_car.add_to_group(&"vehicle")
	get_tree().root.add_child(drift_car)
	drift_car.global_transform = Transform3D(Basis(Vector3.UP, 0.7), Vector3(12.0, 2.0, -5.0))
	var drift_prop := _create_digital_dash_node()
	get_tree().root.add_child(drift_prop)
	var d_att := drift_prop.get_node(^"Attachable")
	d_att.set("rigid", true)
	d_att.set("attached", true)
	d_att.set("_target", drift_car)
	d_att.set("target_path", str(get_tree().root.get_path_to(drift_car)))
	d_att.set("point", Vector3(0.4, 0.3, -0.2))
	d_att.set("hang_at", Vector3.ZERO)
	d_att.set("_local_basis", Basis.IDENTITY)
	_sync_attached_bodies(true)
	assert(drift_prop.physics_interpolation_mode == Node.PHYSICS_INTERPOLATION_MODE_OFF)
	assert(drift_prop.global_position.is_equal_approx(drift_car.global_transform * Vector3(0.4, 0.3, -0.2)))
	d_att.set("attached", false)
	_sync_attached_bodies(false)
	assert(not drift_prop.has_meta(&"tldmm_saved_interp"))
	drift_prop.free()
	drift_car.free()

	# Test all 4 Modded Lights: icons, Control GUI (color/copy/paste/brightness), battery + ignition rules
	var light_car := RigidBody3D.new()
	light_car.add_to_group(&"vehicle")
	var lcar_scr := GDScript.new()
	lcar_scr.source_code = "extends RigidBody3D\nvar ignition := true\n"
	lcar_scr.reload()
	light_car.set_script(lcar_scr)
	var lbat := Node3D.new()
	lbat.name = "Battery"
	var lbat_scr := GDScript.new()
	lbat_scr.source_code = "extends Node3D\nvar mounted := true\n"
	lbat_scr.reload()
	lbat.set_script(lbat_scr)
	light_car.add_child(lbat)
	get_tree().root.add_child(light_car)
	_set_vehicle_battery_charge(light_car, 0.80)

	for lk: String in ["spot_light", "bar_light", "circle_light", "light_bulb"]:
		var ln := _create_mod_light_node(lk)
		assert(ln != null and ln.get_node_or_null(^"Attachable") != null and ln.get_node_or_null(^"Usable") != null)
		assert(icons_scr.call("for_thing", ln) is Texture2D)
		get_tree().root.add_child(ln)
		# Standalone (unattached): cannot power on and drains 0 from vehicle
		_set_mod_light_power(ln, true)
		assert(not bool(ln.get_meta(&"tldmm_light_active", true)))
		assert(is_equal_approx(_attached_electrics_drain(light_car), 0.0))
		# Open GUI, test color + brightness + copy/paste
		_open_light_modal(ln)
		assert(is_instance_valid(_light_modal) and _light_modal.visible)
		_apply_light_modal_color(Color("#33EE88"))
		_apply_light_modal_brightness(2.5)
		_copy_light_modal_values()
		_apply_light_modal_color(Color("#112233"))
		_apply_light_modal_brightness(0.4)
		_paste_light_modal_values()
		assert((ln.get_meta(&"tldmm_light_color") as Color).is_equal_approx(Color("#33EE88")))
		assert(is_equal_approx(float(ln.get_meta(&"tldmm_light_brightness")), 2.5))
		_close_light_modal()
		# Attached to car: OFF = 0 drain; ignition OFF = inactive & 0 drain; ignition ON = MOD_LIGHT_DRAIN regardless of brightness
		ln.set_meta(&"attached_to", light_car)
		(ln.get_node(^"Attachable")).set("attached", true)
		_set_mod_light_power(ln, false)
		assert(is_equal_approx(_attached_electrics_drain(light_car), 0.0))
		_set_mod_light_brightness(ln, 0.30)
		_set_mod_light_power(ln, true)
		assert(bool(ln.get_meta(&"tldmm_light_active", false)))
		assert(is_equal_approx(_attached_electrics_drain(light_car), MOD_LIGHT_DRAIN))
		light_car.set("ignition", false)
		_refresh_mod_light(ln)
		assert(not bool(ln.get_meta(&"tldmm_light_active", true)))
		assert(is_equal_approx(_attached_electrics_drain(light_car), 0.0))
		light_car.set("ignition", true)
		_set_mod_light_brightness(ln, 3.00)
		_refresh_mod_light(ln)
		assert(bool(ln.get_meta(&"tldmm_light_active", false)))
		assert(is_equal_approx(_attached_electrics_drain(light_car), MOD_LIGHT_DRAIN))
		# Unmounting battery cuts light power cleanly
		lbat.set("mounted", false)
		assert(_cutoff_attached_electrics(light_car))
		assert(not bool(ln.get_meta(&"tldmm_light_active", true)))
		lbat.set("mounted", true)
		ln.free()
	light_car.free()

	# Verify config persistence schema for [tools] and [world] without modifying user config
	var test_cfg := ConfigFile.new()
	test_cfg.set_value("tools", "attach_any", true)
	test_cfg.set_value("tools", "god_mode", true)
	test_cfg.set_value("tools", "fix_battery", true)
	test_cfg.set_value("world", "biome_mode", "snow")
	test_cfg.set_value("world", "building_mult", 3.5)
	test_cfg.set_value("world", "loot_mult", 5.0)
	var tmp_cfg_path := "user://mods/_selftest_cfg.tmp"
	DirAccess.make_dir_recursive_absolute("user://mods")
	assert(test_cfg.save(tmp_cfg_path) == OK)
	var read_cfg := ConfigFile.new()
	assert(read_cfg.load(tmp_cfg_path) == OK)
	assert(bool(read_cfg.get_value("tools", "attach_any", false)) == true)
	assert(str(read_cfg.get_value("world", "biome_mode", "")) == "snow")
	assert(is_equal_approx(float(read_cfg.get_value("world", "loot_mult", 1.0)), 5.0))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg_path))

	# Verify loot multiplier scaling preserves _cats and clamps chances cleanly
	var mock_bset := Node.new()
	var orig_spawns := {
		"_cats": {"food": {"items": [["a.tscn", 1.0]], "cats": []}},
		"house": {
			"SpotA": {"chance": 0.4, "entries": [[1.0, "s", "b.tscn"]]},
			"SpotB": ["c.tscn"],
		}
	}
	mock_bset.set_meta(&"tldmm_orig_spawns", orig_spawns)
	var mock_script := GDScript.new()
	mock_script.source_code = "extends Node\nvar _spawns: Dictionary = {}\n"
	mock_script.reload()
	mock_bset.set_script(mock_script)
	var old_lm := _loot_mult
	_loot_mult = 5.0
	_apply_loot_scaling_to_bset(mock_bset)
	var scaled_spawns: Dictionary = mock_bset.get("_spawns") as Dictionary
	assert(scaled_spawns.has("_cats"))
	var house_tbl: Dictionary = scaled_spawns["house"] as Dictionary
	assert(is_equal_approx(float((house_tbl["SpotA"] as Dictionary)["chance"]), 1.0))
	assert(is_equal_approx(float((house_tbl["SpotB"] as Dictionary)["chance"]), 1.0))
	_loot_mult = old_lm
	mock_bset.free()

	# Verify v1.1.5 new-update compatibility: Buildings meta "up" without "Loot" child & trailer no-clip exclusion
	var mock_b_up := Node3D.new()
	mock_b_up.name = "Building42"
	assert(not _is_building_loot_ready(mock_b_up))
	mock_b_up.set_meta(&"up", true)
	assert(_is_building_loot_ready(mock_b_up))
	mock_b_up.free()
	var mock_trailer := RigidBody3D.new()
	var mock_tr_scr := GDScript.new()
	mock_tr_scr.source_code = "extends RigidBody3D\nvar vclass := \"trailer\"\n"
	mock_tr_scr.reload()
	mock_trailer.set_script(mock_tr_scr)
	var mock_tr_cs := CollisionShape3D.new()
	var mock_tr_box := BoxShape3D.new()
	mock_tr_box.size = Vector3(0.20, 0.12, 1.40)
	mock_tr_cs.shape = mock_tr_box
	mock_trailer.add_child(mock_tr_cs)
	assert(not _is_seat_collision_shape(mock_trailer, mock_tr_cs))
	mock_trailer.free()

	for tab_i in _tabs.get_tab_count():
		_show_page(tab_i)
	assert(_tabs.get_tab_count() == 9)
	assert(_panel.clip_contents)
	# Verify no nitrogen_can card remains in Modded Items tab and procedural modded items omit saveable group
	assert(not _mod_cards.has("nitrogen_can"))
	for m_chk: RigidBody3D in [_create_nos_bottle_node(5.0, 0.5), _create_digital_dash_node(), _create_mod_light_node("spot_light"), _create_mod_safe_node("safe_small")]:
		assert(not m_chk.is_in_group(&"saveable"))
		m_chk.free()
	# Verify Enhanced Manual Shifter cleanly disables new vanilla tld_gearshift clutch/stall conflicts
	var gs_car := RigidBody3D.new()
	gs_car.add_to_group(&"vehicle")
	var gs_shift_scr := GDScript.new()
	gs_shift_scr.source_code = "extends RefCounted\nvar on := true\nvar _stall_t := 0.45\nvar off_called := false\nfunc off(_c) -> void:\n\ton = false\n\toff_called = true\n"
	gs_shift_scr.reload()
	var gs_car_scr := GDScript.new()
	gs_car_scr.source_code = "extends RigidBody3D\nvar gear := 3\nvar _gear_hold := 0.0\nvar by_hand := true\nvar pedals_apart := true\nvar engine_on := true\nvar ignition := true\nvar shift = null\n"
	gs_car_scr.reload()
	gs_car.set_script(gs_car_scr)
	var gs_obj: RefCounted = gs_shift_scr.new() as RefCounted
	gs_car.set("shift", gs_obj)
	get_tree().root.add_child(gs_car)
	var prev_ms := _manual_shift
	_manual_shift = true
	_set_manual_gear(gs_car, 2, false)
	_apply_manual_post(gs_car, 0.016)
	assert(bool(gs_obj.get("off_called")) and not bool(gs_car.get("by_hand")) and not bool(gs_car.get("pedals_apart")))
	assert(is_equal_approx(float(gs_obj.get("_stall_t")), 0.0) and int(gs_car.get("gear")) == 2)
	_manual_shift = prev_ms
	gs_car.free()
	# Verify Console tab + startup-replaced log capture
	_queue_console_entry("ERROR", "[SelfTest] Synthetic console error check")
	_flush_console_entries()
	assert(FileAccess.file_exists(CONSOLE_LOG_PATH))
	var clog_txt := FileAccess.get_file_as_string(CONSOLE_LOG_PATH)
	assert(clog_txt.contains("Synthetic console error check"))
	assert(_console_err_count >= 1 and is_instance_valid(_console_rich))
	# Verify Loot maker script, TldSeed, synchronous Terrain biome injection & extra Building layers
	assert(ResourceLoader.exists("res://addons/tld_items/tld_start_items.gd"))
	assert(ResourceLoader.exists("res://addons/tld_items/tld_seed.gd"))
	var old_bm := _world_biome_mode
	var old_bmult := _building_mult
	var old_active_bm := _active_save_biome
	_world_biome_mode = "snow"
	_building_mult = 5.0
	var mw_script := GDScript.new()
	mw_script.source_code = "extends Node\nvar world_seed := 4242\nvar menu_mode := false\n"
	mw_script.reload()
	var mock_world := Node.new()
	mock_world.set_script(mw_script)
	var mock_terrain := Node.new()
	mock_terrain.name = "Terrain"
	var mt_script := GDScript.new()
	mt_script.source_code = "extends Node\nvar generator = null\n"
	mt_script.reload()
	mock_terrain.set_script(mt_script)
	mock_world.add_child(mock_terrain)
	get_tree().root.add_child(mock_world)
	var mgen: Variant = mock_terrain.get("generator")
	assert(mgen is Resource and str((mgen as Resource).get_meta(&"tldmm_applied_mode", "")) == "snow")
	mock_world.free()
	# Verify per-save biome isolation: Save A ("snow") restores Snow even when global mode changed to "grass",
	# while Save Vanilla ("vanilla") preserves native terrain.generator untouched!
	_world_biome_mode = "grass"
	_saves_loading_override = true
	_on_saves_opening({"tld_seed": 4242, "tldmm": {"biome_mode": "snow"}})
	var load_world_a := Node.new()
	load_world_a.set_script(mw_script)
	var load_terrain_a := Node.new()
	load_terrain_a.name = "Terrain"
	load_terrain_a.set_script(mt_script)
	load_world_a.add_child(load_terrain_a)
	get_tree().root.add_child(load_world_a)
	var agen: Variant = load_terrain_a.get("generator")
	assert(agen is Resource and str((agen as Resource).get_meta(&"tldmm_applied_mode", "")) == "snow")
	assert(_world_biome_mode == "grass") # global new-world setting must stay untouched!
	load_world_a.free()

	_world_biome_mode = "snow"
	_on_saves_opening({"tld_seed": 9999, "tldmm": {"biome_mode": "vanilla"}})
	var load_world := Node.new()
	load_world.set_script(mw_script)
	var load_terrain := Node.new()
	load_terrain.name = "Terrain"
	load_terrain.set_script(mt_script)
	var sentinel_gen := Resource.new()
	load_terrain.set("generator", sentinel_gen)
	load_world.add_child(load_terrain)
	get_tree().root.add_child(load_world)
	assert(load_terrain.get("generator") == sentinel_gen)
	load_world.free()
	_saves_loading_override = false
	_pending_load_biome = ""
	_pending_load_state.clear()

	# Test save/load persistence for Battery charges, Modded Items (NOS, Dash, Lights, Safes) & Safe Cargo
	var sv_root := Node3D.new()
	sv_root.name = "MockSaveScene"
	get_tree().root.add_child(sv_root)
	var sv_car := RigidBody3D.new()
	sv_car.name = "SaveCar"
	sv_car.add_to_group(&"vehicle")
	var sv_cscr := GDScript.new()
	sv_cscr.source_code = "extends RigidBody3D\nvar ignition := true\n"
	sv_cscr.reload()
	sv_car.set_script(sv_cscr)
	var sv_bat := Node3D.new()
	sv_bat.name = "Battery"
	var sv_bscr := GDScript.new()
	sv_bscr.source_code = "extends Node3D\nvar mounted := true\n"
	sv_bscr.reload()
	sv_bat.set_script(sv_bscr)
	sv_car.add_child(sv_bat)
	sv_root.add_child(sv_car)
	_set_vehicle_battery_charge(sv_car, 0.87)

	var sv_loose := RigidBody3D.new()
	sv_loose.name = "LooseBat"
	sv_loose.add_to_group(&"vehicle_part")
	var sv_lscr := GDScript.new()
	sv_lscr.source_code = "extends RigidBody3D\nvar part_type := \"car01_battery\"\n"
	sv_lscr.reload()
	sv_loose.set_script(sv_lscr)
	sv_root.add_child(sv_loose)
	_set_battery_charge_value(sv_loose, 0.62)

	var sv_nos := _create_nos_bottle_node(6.5, 0.90)
	sv_nos.name = "TestNosSave"
	sv_root.add_child(sv_nos)
	sv_nos.get_node(^"Attachable").call("_attach", str(sv_root.get_path_to(sv_car)), Vector3(0.2, 0.3, 0.0), Basis.IDENTITY)

	var sv_lgt := _create_mod_light_node("circle_light")
	sv_lgt.name = "TestLightSave"
	sv_root.add_child(sv_lgt)
	sv_lgt.get_node(^"Attachable").call("_attach", str(sv_root.get_path_to(sv_car)), Vector3(-0.3, 0.4, 0.0), Basis.IDENTITY)
	_set_mod_light_color(sv_lgt, Color("#22DDFF"))
	_set_mod_light_brightness(sv_lgt, 2.1)
	_set_mod_light_power(sv_lgt, true)

	var sv_sf := _create_mod_safe_node("safe_medium")
	sv_sf.name = "TestSafeSave"
	sv_root.add_child(sv_sf)
	sv_sf.get_node(^"SafeLid").set("_target", 1.0)
	var sv_cargo := RigidBody3D.new()
	sv_cargo.name = "SafeCargoItem"
	sv_root.add_child(sv_cargo)
	_safe_park_item(sv_sf, sv_cargo, null)

	var saved_bundle := _collect_save_state(sv_root)
	# Simulate save reload: free all modded items & reset batteries to 30%
	sv_nos.free()
	sv_lgt.free()
	sv_sf.free()
	_set_vehicle_battery_charge(sv_car, 0.30)
	_set_battery_charge_value(sv_loose, 0.30)
	sv_cargo.remove_meta(&"tldmm_in_safe")
	sv_cargo.freeze = false
	_safe_riding.clear()

	_restore_save_state(saved_bundle, sv_root)
	assert(is_equal_approx(_get_battery_charge(sv_bat), 0.87))
	assert(is_equal_approx(_get_battery_charge(sv_loose), 0.62))
	var r_nos := sv_root.get_node_or_null(^"TestNosSave")
	assert(r_nos != null and is_equal_approx(_nos_bottle_nitrogen(r_nos), 6.5) and is_equal_approx(_get_nos_bottle_dial(r_nos), 0.90))
	assert(bool(r_nos.get_node(^"Attachable").get("attached")))
	var r_lgt := sv_root.get_node_or_null(^"TestLightSave")
	assert(r_lgt != null and bool(r_lgt.get_meta(&"tldmm_light_want_on", false)))
	assert((r_lgt.get_meta(&"tldmm_light_color") as Color).is_equal_approx(Color("#22DDFF")))
	assert(is_equal_approx(float(r_lgt.get_meta(&"tldmm_light_brightness", 0.0)), 2.1))
	var r_sf := sv_root.get_node_or_null(^"TestSafeSave")
	assert(r_sf != null and is_equal_approx(float(r_sf.get_node(^"SafeLid").get("_target")), 1.0))
	assert(sv_cargo.has_meta(&"tldmm_in_safe") and sv_cargo.freeze)
	sv_root.free()
	mock_world = Node.new()
	mock_world.set_script(mw_script)
	mock_terrain = Node.new()
	mock_terrain.name = "Terrain"
	mock_terrain.set_script(mt_script)
	mock_world.add_child(mock_terrain)
	get_tree().root.add_child(mock_world)
	var mock_main_b := Node3D.new()
	mock_main_b.name = "Buildings"
	var mb_script := GDScript.new()
	mb_script.source_code = "extends Node3D\nvar road: Node3D = null\nvar world_seed := 4242\nvar towers := false\nvar shacks := false\nvar only := []\nvar side := false\nvar _spawns := {\"_cats\": {}, \"house\": {\"Spot\": {\"chance\": 0.4, \"entries\": []}}}\nvar _built := {}\nvar _seg_of := {}\n"
	mb_script.reload()
	mock_main_b.set_script(mb_script)
	mock_world.add_child(mock_main_b)
	_setup_building_set(mock_main_b)
	assert(mock_world.get_node_or_null(^"ModExtraBuildings_1") != null)
	assert(mock_world.get_node_or_null(^"ModExtraBuildings_4") != null)
	mock_world.free()
	_world_biome_mode = old_bm
	_building_mult = old_bmult
	_active_save_biome = old_active_bm

	_enter_hud_editor()
	_exit_hud_editor(false)

	# Test Vehicle Garage: catalog, 7-channel coloring, attached-item capture, ConfigFile save/load & respawn
	_garage_refresh_catalog()
	assert(_garage_catalog.size() >= 10)
	var g_src := "res://addons/tld_items/cars/car02_full.tscn"
	if ResourceLoader.exists(g_src):
		var g_car := (load(g_src) as PackedScene).instantiate() as Node3D
		get_tree().root.add_child(g_car)
		var g_cols := {
			"body": Color("#D92323"),
			"panels": Color("#1D5FD6"),
			"interior": Color("#8A5A36"),
			"wheels": Color("#22252A"),
			"lights": Color("#FFDD55"),
			"windows": Color(0.15, 0.25, 0.35, 0.55),
			"frame": Color("#444952"),
		}
		_apply_garage_colors_to_vehicle(g_car, g_cols)
		assert(g_car.has_meta(&"tldmm_garage_colors"))
		var g_nos := _create_nos_bottle_node(7.5, 0.80)
		var g_lgt := _create_mod_light_node("circle_light")
		_set_mod_light_color(g_lgt, Color("#39F3FF"))
		_set_mod_light_brightness(g_lgt, 1.8)
		get_tree().root.add_child(g_nos)
		get_tree().root.add_child(g_lgt)
		g_nos.set_meta(&"attached_to", g_car)
		(g_nos.get_node(^"Attachable")).set("attached", true)
		(g_nos.get_node(^"Attachable")).set("_target", g_car)
		(g_nos.get_node(^"Attachable")).set("point", Vector3(0.2, 0.4, 0.3))
		(g_nos.get_node(^"Attachable")).set("_local_basis", Basis.IDENTITY)
		g_lgt.set_meta(&"attached_to", g_car)
		(g_lgt.get_node(^"Attachable")).set("attached", true)
		(g_lgt.get_node(^"Attachable")).set("_target", g_car)
		(g_lgt.get_node(^"Attachable")).set("point", Vector3(-0.4, 0.6, -1.8))
		(g_lgt.get_node(^"Attachable")).set("_local_basis", Basis.IDENTITY)
		var captured := _garage_capture_vehicle_build(g_car, "SelfTest Build", g_cols)
		assert((captured.get("attached", []) as Array).size() == 2)
		var g_tmp := "user://mods/_selftest_garage.tmp"
		var g_cfg := ConfigFile.new()
		g_cfg.set_value("slot_test", "build", captured)
		assert(g_cfg.save(g_tmp) == OK)
		var g_cfg2 := ConfigFile.new()
		assert(g_cfg2.load(g_tmp) == OK)
		var reloaded := g_cfg2.get_value("slot_test", "build", {}) as Dictionary
		assert(str(reloaded.get("name", "")) == "SelfTest Build")
		assert((reloaded.get("attached", []) as Array).size() == 2)
		assert(((reloaded.get("colors", {}) as Dictionary).get("panels") as Color).is_equal_approx(Color("#1D5FD6")))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(g_tmp))
		_garage_colors = g_cols.duplicate(true)
		_clean_vehicle_rust_and_dirt(g_car)
		var cst_clean: Variant = g_car.call(&"condition_state") if g_car.has_method(&"condition_state") else {}
		if cst_clean is Dictionary:
			for p_k: Variant in (cst_clean as Dictionary):
				var p_arr: Variant = (cst_clean as Dictionary)[p_k]
				if p_arr is PackedInt32Array:
					for lv: int in (p_arr as PackedInt32Array):
						assert(lv == 0)
		assert(bool(g_car.get_meta(&"tldmm_clean", false)))
		_apply_garage_colors_to_vehicle(g_car, g_cols)
		assert(g_car.has_meta(&"tldmm_garage_colors"))
		_garage_preview_attached = (reloaded.get("attached", []) as Array).duplicate(true)
		_garage_clean_car = true
		_garage_show_preview_entry({"label": "Car02", "scene": g_src, "what": load(g_src)})
		_garage_clean_car = false
		g_nos.free()
		g_lgt.free()
		g_car.free()

	# Test all 4 Modded Safes: sizes, hinged vault door (tld_lid.gd), pocket icons & interior physlock
	var s_car := RigidBody3D.new()
	s_car.add_to_group(&"vehicle")
	get_tree().root.add_child(s_car)
	s_car.global_transform = Transform3D(Basis(Vector3.UP, 0.4), Vector3(8.0, 1.0, -4.0))
	for sk: String in ["safe_small", "safe_medium", "safe_large", "safe_huge"]:
		var sf := _create_mod_safe_node(sk)
		assert(sf != null and sf.get_node_or_null(^"Attachable") != null and sf.get_node_or_null(^"SafeLid") != null and sf.get_node_or_null(^"SafeDoorRot/LidUse") != null)
		assert(icons_scr.call("for_thing", sf) is Texture2D)
		var lid_n := sf.get_node(^"SafeLid")
		assert(bool(lid_n.get("_door")))
		var ax_v: Variant = lid_n.get("_axis")
		assert(ax_v is Vector3 and (ax_v as Vector3).is_equal_approx(Vector3.UP))
		var open_xf: Transform3D = lid_n.call("_pose_xf", 1.0) as Transform3D
		var latch_open: Vector3 = open_xf * Vector3(0.20, 0.0, 0.0)
		assert(latch_open.z < open_xf.origin.z) # swings horizontally outward from side hinge around Y
		assert(is_equal_approx(latch_open.y, open_xf.origin.y))
		if sk == "safe_medium":
			var ext_back := _attach_surface_extent(sf, Basis.IDENTITY, Vector3.BACK)
			assert(ext_back >= 0.265 and ext_back <= 0.28)
			var ext_rot := _attach_surface_extent(sf, Basis(Vector3.UP, PI * 0.5), Vector3.LEFT)
			assert(ext_rot >= 0.265 and ext_rot <= 0.28)
		sf.free()
	var test_sf := _create_mod_safe_node("safe_medium")
	get_tree().root.add_child(test_sf)
	var sf_att := test_sf.get_node(^"Attachable")
	sf_att.set("rigid", true)
	sf_att.set("attached", true)
	sf_att.set("_target", s_car)
	sf_att.set("target_path", str(get_tree().root.get_path_to(s_car)))
	sf_att.set("point", Vector3(0.0, 0.7, 1.2))
	sf_att.set("_local_basis", Basis.IDENTITY)
	_sync_attached_bodies(true)
	var ls_chk: Variant = load("res://addons/alapok_core/layers.gd")
	var req_lay := (int(ls_chk.get("PROPS")) | int(ls_chk.get("INTERACT"))) if ls_chk else (2 | 8)
	assert((test_sf.collision_layer & req_lay) == req_lay)
	# Test mesh surface hit refinement + snug flush inset (never floating off car panels)
	var m_box := MeshInstance3D.new()
	var mbm := BoxMesh.new()
	mbm.size = Vector3(2.0, 2.0, 0.2)
	m_box.mesh = mbm
	s_car.add_child(m_box)
	m_box.position = Vector3(0.0, 0.0, -0.15)
	var ref_res := _refine_attach_surface_hit(s_car, false, s_car.to_global(Vector3(0.0, 0.0, -2.0)), (s_car.global_basis * Vector3.BACK).normalized(), s_car.to_global(Vector3(0.0, 0.0, -0.40)), (s_car.global_basis * Vector3.FORWARD).normalized())
	assert(absf((s_car.to_local(ref_res[0] as Vector3)).z - (-0.25)) < 0.02)
	assert(is_equal_approx(_attach_surface_inset(0.27), 0.012))
	assert(is_equal_approx(_attach_surface_inset(0.016), 0.0048))
	var cargo_item := RigidBody3D.new()
	get_tree().root.add_child(cargo_item)
	cargo_item.global_transform = test_sf.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.05, -0.05, 0.0))
	_safe_park_item(test_sf, cargo_item, s_car)
	s_car.global_transform = Transform3D(Basis(Vector3.UP, 1.1), Vector3(25.0, 3.0, -18.0))
	_sync_attached_bodies(true)
	_sync_safe_cargo(true)
	assert(cargo_item.freeze and cargo_item.has_meta(&"tldmm_in_safe"))
	assert(cargo_item.global_position.is_equal_approx(test_sf.global_transform * Vector3(0.05, -0.05, 0.0)))
	cargo_item.set_meta(&"carried_by", self)
	_sync_safe_cargo(false)
	assert(not cargo_item.has_meta(&"tldmm_in_safe"))
	cargo_item.remove_meta(&"carried_by")
	_safe_park_item(test_sf, cargo_item, s_car)
	assert(cargo_item.has_meta(&"tldmm_in_safe"))
	cargo_item.set_meta(&"grabbed_by", self)
	_sync_safe_cargo(false)
	assert(not cargo_item.has_meta(&"tldmm_in_safe") and not cargo_item.freeze)
	cargo_item.remove_meta(&"grabbed_by")
	cargo_item.free()
	test_sf.free()
	s_car.free()

	# Test deferred & fallback Safe cargo restoration across save reload
	var def_root := Node3D.new()
	def_root.name = "DefCargoSaveRoot"
	get_tree().root.add_child(def_root)
	var def_sf := _create_mod_safe_node("safe_small")
	def_sf.name = "DefSafe"
	def_root.add_child(def_sf)
	var def_cargo := _create_nos_bottle_node(4.2, 0.50)
	def_cargo.name = "DefNosInSafe"
	def_root.add_child(def_cargo)
	def_cargo.global_transform = def_sf.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.02, -0.03, 0.01))
	_safe_park_item(def_sf, def_cargo, null)
	var def_bundle := _collect_save_state(def_root)
	# Verify rel_xf was saved properly as Transform3D (not RigidBody3D object!)
	var saved_sf_rec: Dictionary = (def_bundle.get("items", []) as Array)[1] if ((def_bundle.get("items", []) as Array).size() >= 2 and str(((def_bundle.get("items", []) as Array)[1] as Dictionary).get("kind", "")) == "safe") else (def_bundle.get("items", []) as Array)[0] as Dictionary
	var sf_cargo_arr: Array = saved_sf_rec.get("cargo", []) as Array
	assert(sf_cargo_arr.size() == 1 and (sf_cargo_arr[0] as Dictionary).get("rel_xf") is Transform3D)
	def_sf.free()
	def_cargo.free()
	_safe_riding.clear()
	# Simulate vanilla item_keeper spawning item AFTER _restore_save_state via _pending_safe_cargo fallback
	_restore_save_state(def_bundle, def_root)
	var r_def_sf := def_root.get_node_or_null(^"DefSafe") as RigidBody3D
	assert(r_def_sf != null)
	_tick_pending_safe_cargo(true)
	var r_def_cargo := def_root.get_node_or_null(^"DefNosInSafe") as RigidBody3D
	assert(r_def_cargo != null and r_def_cargo.has_meta(&"tldmm_in_safe") and r_def_cargo.freeze)
	_pending_safe_cargo.clear()
	def_root.free()

	# Test Double Blue EV Battery, Electric Motor (5m normal / 15m 2x EV, <30 km/h audio, NOS), & Daytime Solar Panels
	var ev_root := Node3D.new()
	ev_root.name = "EVSelfTestRoot"
	get_tree().root.add_child(ev_root)
	var ev_bat_p := _create_ev_battery_node(1.0)
	var ev_mot_p := _create_ev_motor_node()
	var sol_p := _create_solar_panel_node()
	ev_root.add_child(ev_bat_p)
	ev_root.add_child(ev_mot_p)
	ev_root.add_child(sol_p)
	assert(_is_ev_battery(ev_bat_p) and is_equal_approx(_battery_capacity(ev_bat_p), 2.0))
	assert(_is_ev_motor_part(ev_mot_p))
	assert(icons_scr.call("for_thing", ev_bat_p) is Texture2D)
	assert(icons_scr.call("for_thing", ev_mot_p) is Texture2D)
	assert(icons_scr.call("for_thing", sol_p) is Texture2D)
	var ev_bat_aabb := AABB()
	var ev_bat_first := true
	for m in ev_bat_p.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh:
			var b := mi.transform * mi.mesh.get_aabb()
			ev_bat_aabb = b if ev_bat_first else ev_bat_aabb.merge(b)
			ev_bat_first = false
	assert(ev_bat_aabb.size.x >= 0.34) # noticeably longer than vanilla (~0.25m) battery
	var ev_car_s := GDScript.new()
	ev_car_s.source_code = "extends RigidBody3D\nvar engine_on := true\nvar ignition := true\nvar starter := false\nvar cranking := 0.0\nvar fuel := 0.0\nvar fuel_diesel := 0.0\nvar fuel_oil := 0.0\nvar tank_water := 0.0\nvar oil := 4.0\nvar oil_cap := 4.0\nvar engine_temp := 45.0\nvar lights_on := false\nvar light_mode := 0\nvar horn_on := false\nvar rpm := 5800.0\nvar throttle_input := 1.0\nvar engine_force := 2000.0\nvar engine_power := 60000.0\nvar _base_force := 2000.0\nvar _base_power := 60000.0\nvar max_speed := 35.0\nvar top_speed := 120.0\nvar gear := 4\nvar _kmh := 20.0\nfunc speed_kmh() -> float:\n\treturn _kmh\n"
	ev_car_s.reload()
	var ev_car := RigidBody3D.new()
	ev_car.set_script(ev_car_s)
	ev_car.add_to_group(&"vehicle")
	var ev_bn := Node3D.new()
	ev_bn.name = "Battery"
	var ev_bn_s := GDScript.new()
	ev_bn_s.source_code = "extends Node3D\nvar mounted := true\nvar look_src := \"\"\n"
	ev_bn_s.reload()
	ev_bn.set_script(ev_bn_s)
	ev_car.add_child(ev_bn)
	var ev_wk := Node3D.new()
	ev_wk.name = "Works"
	var ev_wk_s := GDScript.new()
	ev_wk_s.source_code = "extends Node3D\nvar engine_mount: Node3D = null\nvar engine_info := {\"max_rpm\": 5800.0}\n"
	ev_wk_s.reload()
	ev_wk.set_script(ev_wk_s)
	var ev_em := Node3D.new()
	ev_em.name = "Engine"
	var ev_em_s := GDScript.new()
	ev_em_s.source_code = "extends Node3D\nvar mounted := true\nvar look_src := \"\"\n"
	ev_em_s.reload()
	ev_em.set_script(ev_em_s)
	ev_em.set_meta(&"engine_kind", EV_MOTOR_KIND)
	ev_wk.set("engine_mount", ev_em)
	ev_car.add_child(ev_em)
	ev_car.add_child(ev_wk)
	ev_root.add_child(ev_car)
	assert(_vehicle_has_ev_motor(ev_car))
	# Check 5 min (normal battery) vs 15 min (double blue battery) EV drain math at max speed/RPM
	var was_fix := _fix_battery
	_fix_battery = false
	_set_vehicle_battery_charge(ev_car, 1.0)
	_tick_battery_system(30.0) # 30s at 100% throttle/RPM -> normal battery loses ~30/300 = 0.10
	assert(is_equal_approx(_get_battery_charge(ev_bn), 0.90))
	ev_bn.set("look_src", EV_BATTERY_SOURCE)
	assert(_is_ev_battery(ev_bn))
	_set_vehicle_battery_charge(ev_car, 1.0)
	_tick_battery_system(90.0) # 90s at 100% throttle/RPM -> double blue battery loses ~90/900 = 0.10
	assert(is_equal_approx(_get_battery_charge(ev_bn), 0.90))
	# Check audio threshold: audible under 30 km/h, silent at/above 30 km/h
	ev_car.set("_kmh", 20.0)
	_tick_ev_vehicle_audio(ev_car)
	var hum_p := ev_car.get_node_or_null(^"TLDMMEvHum") as AudioStreamPlayer3D
	assert(hum_p != null and hum_p.playing)
	ev_car.set("_kmh", 32.0)
	_tick_ev_vehicle_audio(ev_car)
	assert(not hum_p.playing)
	# Check Daytime Solar Panel charging (DayNight mock: day charges > 0, night adds 0)
	var dn_s := GDScript.new()
	dn_s.source_code = "extends Node\nvar daylight := 1.0\nvar overcast := 0.0\n"
	dn_s.reload()
	var dn_mock := Node.new()
	dn_mock.name = "DayNight"
	dn_mock.set_script(dn_s)
	ev_root.add_child(dn_mock)
	_daynight_cache = dn_mock
	sol_p.get_node(^"Attachable").call("_attach", str(get_tree().root.get_path_to(ev_car)), Vector3(0.0, 1.3, 0.0), Basis.IDENTITY)
	ev_car.set("engine_on", false)
	ev_car.set("ignition", false)
	_set_vehicle_battery_charge(ev_car, 0.40)
	_tick_battery_system(20.0)
	var after_day := _get_battery_charge(ev_bn)
	assert(after_day > 0.405)
	dn_mock.set("daylight", 0.0)
	_tick_battery_system(20.0)
	assert(is_equal_approx(_get_battery_charge(ev_bn), after_day))
	_daynight_cache = null
	# Test v1.1.1: scrollable preview panels, EV combustion audio stream silencing/restore, Seat No-Clip & solid modded colliders
	assert(_spawner_right_scroll != null and _spawner_right_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO)
	assert(_mod_right_scroll != null and _mod_right_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO)
	assert(sol_p.get_node(^"PanelCol").shape.size.y >= 0.07)
	var sp_lgt_test := _create_mod_light_node("spot_light")
	var sp_cols := sp_lgt_test.find_children("*", "CollisionShape3D", true, false)
	assert(sp_cols.size() >= 3) # base + stem + head -> zero hollow gap
	sp_lgt_test.free()
	var cs_mock := Node3D.new()
	cs_mock.name = "Sounds"
	var idle_p := AudioStreamPlayer3D.new()
	var dummy_wav := _get_ev_hum_stream()
	idle_p.stream = dummy_wav
	idle_p.max_db = 4.0
	var own_shot := AudioStreamPlayer3D.new()
	own_shot.stream = dummy_wav
	own_shot.max_db = 4.0
	var cs_s := GDScript.new()
	cs_s.source_code = "extends Node3D\nvar _idle: AudioStreamPlayer3D = null\nvar _rev: AudioStreamPlayer3D = null\nvar _starter: AudioStreamPlayer3D = null\nvar _layer: AudioStreamPlayer3D = null\nvar _reverse: AudioStreamPlayer3D = null\nvar _roll: AudioStreamPlayer3D = null\nvar _slide: AudioStreamPlayer3D = null\nvar _skid: AudioStreamPlayer3D = null\nvar _wet: AudioStreamPlayer3D = null\nvar _spray: AudioStreamPlayer3D = null\nvar _brake: AudioStreamPlayer3D = null\nvar _horn: AudioStreamPlayer3D = null\nvar _sunroof_slide: AudioStreamPlayer3D = null\nvar _own := {\"idle\": \"res://dummy_car12_idle.ogg\"}\nvar _streams := {}\nvar _engine_on := true\nvar _rev_s := 0.5\nvar _was_cranking := true\n"
	cs_s.reload()
	cs_mock.set_script(cs_s)
	cs_mock.add_child(idle_p)
	cs_mock.add_child(own_shot)
	cs_mock.set("_idle", idle_p)
	ev_car.add_child(cs_mock)
	_silence_combustion_sounds(ev_car)
	assert(idle_p.stream == _get_silent_wav() and idle_p.max_db <= -79.0)
	assert(bool(cs_mock.get("_engine_on")) == false and bool(cs_mock.get("_was_cranking")) == false)
	assert(hum_p.stream != null and (hum_p.stream as AudioStreamWAV).loop_begin > 0 and (hum_p.stream as AudioStreamWAV).loop_end < (hum_p.stream as AudioStreamWAV).data.size() / 2)
	_clear_ev_vehicle_state(ev_car)
	assert(idle_p.stream == dummy_wav and is_equal_approx(idle_p.max_db, 4.0))
	var gh_body := AnimatableBody3D.new()
	gh_body.name = "Ghost"
	var v_seat_col := CollisionShape3D.new()
	v_seat_col.name = "BodyShapeSeat0"
	v_seat_col.set_meta(&"tld", "Colliders/FrontSeat/Seat")
	var v_seat_box := BoxShape3D.new()
	v_seat_box.size = Vector3(0.5, 0.5, 0.5)
	v_seat_col.shape = v_seat_box
	var v_beam_col := CollisionShape3D.new()
	v_beam_col.name = "BodyShape37"
	var v_beam_box := BoxShape3D.new()
	v_beam_box.size = Vector3(0.16, 0.09, 1.73)
	v_beam_col.shape = v_beam_box
	var v_steer_col := CollisionShape3D.new()
	v_steer_col.name = "BodyShape30"
	var v_steer_box := BoxShape3D.new()
	v_steer_box.size = Vector3(0.20, 0.18, 0.29)
	v_steer_col.shape = v_steer_box
	v_steer_col.position = Vector3(-0.26, 0.18, -0.53)
	var v_floor_col := CollisionShape3D.new()
	v_floor_col.name = "BodyShapeFloor0"
	v_floor_col.set_meta(&"tld", "Colliders/Floor")
	var v_floor_box := BoxShape3D.new()
	v_floor_box.size = Vector3(1.6, 0.1, 2.2)
	v_floor_col.shape = v_floor_box
	var g_seat_col := CollisionShape3D.new()
	g_seat_col.shape = v_seat_box
	var g_beam_col := CollisionShape3D.new()
	g_beam_col.shape = v_beam_box
	var g_steer_col := CollisionShape3D.new()
	g_steer_col.shape = v_steer_box
	g_steer_col.position = Vector3(-0.26, 0.18, -0.53)
	var g_floor_col := CollisionShape3D.new()
	g_floor_col.shape = v_floor_box
	gh_body.add_child(v_seat_col.duplicate()) # ensure clean shapes in Ghost matching src order
	gh_body.free()
	var sc_car_s := GDScript.new()
	sc_car_s.source_code = "extends RigidBody3D\nvar ghost: AnimatableBody3D = null\n"
	sc_car_s.reload()
	var sc_car := RigidBody3D.new()
	sc_car.set_script(sc_car_s)
	sc_car.add_to_group(&"vehicle")
	var sc_sp := Node3D.new()
	sc_sp.name = "SteeringPivot"
	sc_sp.position = Vector3(-0.26, 0.26, -0.39)
	sc_car.add_child(sc_sp)
	var sc_gh := AnimatableBody3D.new()
	sc_gh.add_child(g_seat_col)
	sc_gh.add_child(g_beam_col)
	sc_gh.add_child(g_steer_col)
	sc_gh.add_child(g_floor_col)
	sc_car.add_child(v_seat_col)
	sc_car.add_child(v_beam_col)
	sc_car.add_child(v_steer_col)
	sc_car.add_child(v_floor_col)
	sc_car.add_child(sc_gh)
	sc_car.set("ghost", sc_gh)
	ev_root.add_child(sc_car)
	var old_nsc := _no_seat_collision
	_no_seat_collision = true
	_apply_seat_noclip()
	assert(g_seat_col.disabled and g_beam_col.disabled and g_steer_col.disabled and not g_floor_col.disabled)
	assert(v_floor_col.has_meta(&"tldmm_is_seat_shape") and not bool(v_floor_col.get_meta(&"tldmm_is_seat_shape")))
	assert(sc_car.has_meta(&"tldmm_noclip_pairs"))
	_no_seat_collision = false
	_apply_seat_noclip()
	assert(not g_seat_col.disabled and not g_beam_col.disabled and not g_steer_col.disabled and not g_floor_col.disabled)
	_no_seat_collision = old_nsc
	# Test v1.1.4: pocketed modded item preserves layer=0/mask=0, repairs [0,0] tld_slot_saved, clears range_off & detaches stale Attachable
	var pock_b := _create_nos_bottle_node(5.0, 0.50)
	pock_b.visible = false
	pock_b.freeze = true
	pock_b.collision_layer = 0
	pock_b.collision_mask = 0
	pock_b.set_meta(&"tld_slot_saved", [0, 0, RigidBody3D.FREEZE_MODE_STATIC])
	pock_b.set_meta(&"range_off", Node.PROCESS_MODE_INHERIT)
	pock_b.process_mode = Node.PROCESS_MODE_DISABLED
	ev_root.add_child(pock_b)
	_tick_mod_item_collision_sanity()
	assert(pock_b.collision_layer == 0 and pock_b.collision_mask == 0)
	var mock_hud_s := GDScript.new()
	mock_hud_s.source_code = "extends Node\nvar slots := []\nvar selected := 1\n"
	mock_hud_s.reload()
	var mock_hud := Node.new()
	mock_hud.set_script(mock_hud_s)
	mock_hud.set("slots", [pock_b, null, null, null])
	ev_root.add_child(mock_hud)
	var pock_pl := Node3D.new()
	pock_pl.global_position = Vector3(12.0, 4.0, -7.0)
	ev_root.add_child(pock_pl)
	_protect_hud_and_held(pock_pl, null, mock_hud)
	assert(not pock_b.has_meta(&"range_off") and pock_b.process_mode != Node.PROCESS_MODE_DISABLED)
	var fixed_slot := pock_b.get_meta(&"tld_slot_saved") as Array
	assert(int(fixed_slot[0]) != 0 and int(fixed_slot[1]) != 0)
	assert(pock_b.global_position.distance_to(pock_pl.global_position) < 2.5)
	_fix_battery = was_fix
	ev_root.free()

	var old_acc := _accent
	var old_sc := _ui_scale
	_set_accent_color(Color("#33CCFF"), false)
	_set_ui_scale(0.75, false)
	var s_75 := _panel.scale.x
	_set_ui_scale(1.00, false)
	var s_100 := _panel.scale.x
	_set_ui_scale(1.30, false)
	var s_130 := _panel.scale.x
	assert(s_75 < s_100 and s_100 <= s_130)
	var vp_r := get_viewport().get_visible_rect()
	assert(_panel.position.x >= 0.0 and _panel.position.y >= 0.0)
	assert(_panel.position.x + _panel.size.x * _panel.scale.x <= vp_r.size.x + 2.0)
	assert(_panel.position.y + _panel.size.y * _panel.scale.y <= vp_r.size.y + 2.0)
	_set_accent_color(old_acc, false)
	_set_ui_scale(old_sc, false)
	# Test v1.1.2: _sync_all_tabs_from_state updates all pills/sliders immediately without user clicking/closing
	var prev_nsc2 := _no_seat_collision
	var prev_spd2 := _game_speed
	_no_seat_collision = true
	_game_speed = 1.75
	_sync_all_tabs_from_state()
	assert(_seat_noclip_check.button_pressed and _seat_noclip_check.text == "ON")
	assert(is_equal_approx(_speed_slider.value, 1.75))
	_no_seat_collision = prev_nsc2
	_game_speed = prev_spd2
	_sync_all_tabs_from_state()
	close()
	print("[TLD Mod Menu] SELFTEST_PASS spawnables=%d previewed_3d=%d storage_hits=%d tested_cars=%d tested_biomes=%d" % [
		_all.size(), previewed_3d, storage_hits, tested_cars, tested_biomes])
	get_tree().quit(0)


# ------------------------------------------------------------------ persistent config

func _load_config() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	_manual_shift = bool(cfg.get_value("manual", "enabled", false))
	_no_auto_start = bool(cfg.get_value("manual", "no_auto_start", _manual_shift))
	_show_shift_hud = bool(cfg.get_value("manual", "show_hud", true))
	_shifter_always_show = bool(cfg.get_value("manual", "always_show_shifter", false))
	_shifter_sens = clampf(float(cfg.get_value("manual", "shifter_sens", 0.95)), 0.3, 2.5)
	_shift_bind_kind = str(cfg.get_value("manual", "bind_kind", "key"))
	_shift_bind_code = int(cfg.get_value("manual", "bind_code", KEY_ALT))

	_ui_scale = clampf(float(cfg.get_value("ui", "scale", 1.0)), 0.70, 1.40)
	_menu_bind_kind = str(cfg.get_value("ui", "menu_bind_kind", "key"))
	_menu_bind_code = int(cfg.get_value("ui", "menu_bind_code", KEY_F10))
	_menu_insert_backup = bool(cfg.get_value("ui", "insert_backup", true))
	_del_enabled = bool(cfg.get_value("ui", "del_enabled", true))
	_del_bind_kind = str(cfg.get_value("ui", "del_bind_kind", "key"))
	_del_bind_code = int(cfg.get_value("ui", "del_bind_code", KEY_DELETE))
	var hex := str(cfg.get_value("ui", "accent_hex", ""))
	if hex.is_valid_html_color():
		_accent = Color.html(hex)
		_accent.a = 1.0

	_shifter_pos_norm = Vector2(
		clampf(float(cfg.get_value("hud", "shifter_x", 0.50)), 0.05, 0.95),
		clampf(float(cfg.get_value("hud", "shifter_y", 0.69)), 0.08, 0.94))
	_shifter_scale = clampf(float(cfg.get_value("hud", "shifter_scale", 1.0)), 0.55, 1.85)
	_shifter_bg_alpha = clampf(float(cfg.get_value("hud", "shifter_alpha", 0.90)), 0.15, 1.0)
	_shifter_custom_col = bool(cfg.get_value("hud", "shifter_custom_col", false))
	var shex := str(cfg.get_value("hud", "shifter_col", ""))
	if shex.is_valid_html_color():
		_shifter_col = Color.html(shex)
	var khex := str(cfg.get_value("hud", "knob_col", ""))
	if khex == "ACCENT":
		_shifter_knob_col = Color(0, 0, 0, 0)
	elif khex.is_valid_html_color():
		_shifter_knob_col = Color.html(khex)

	_hud_pos_norm = Vector2(
		clampf(float(cfg.get_value("hud", "status_x", 0.88)), 0.05, 0.96),
		clampf(float(cfg.get_value("hud", "status_y", 0.91)), 0.05, 0.96))
	_hud_scale = clampf(float(cfg.get_value("hud", "status_scale", 1.0)), 0.55, 1.85)
	_hud_bg_alpha = clampf(float(cfg.get_value("hud", "status_alpha", 0.86)), 0.15, 1.0)
	_hud_custom_col = bool(cfg.get_value("hud", "status_custom_col", false))
	var hhex := str(cfg.get_value("hud", "status_col", ""))
	if hhex.is_valid_html_color():
		_hud_col = Color.html(hhex)

	_attach_any = bool(cfg.get_value("tools", "attach_any", false))
	_attach_mode = clampi(int(cfg.get_value("tools", "attach_mode", 1)), 0, 2)
	_force_held_attach_rot = bool(cfg.get_value("tools", "attach_held_rot", true))
	_god_mode_pref = bool(cfg.get_value("tools", "god_mode", false))
	_no_seat_collision = bool(cfg.get_value("tools", "no_seat_collision", false))
	_game_speed = clampf(float(cfg.get_value("tools", "game_speed", 1.0)), 0.1, 4.0)
	_fix_battery = bool(cfg.get_value("tools", "fix_battery", true))

	var saved_biome := str(cfg.get_value("world", "biome_mode", "dynamic"))
	var valid_biome := false
	for bm: Array in BIOME_MODES:
		if str(bm[0]) == saved_biome:
			valid_biome = true
			break
	_world_biome_mode = saved_biome if valid_biome else "dynamic"
	_building_mult = clampf(snappedf(float(cfg.get_value("world", "building_mult", 1.0)), 0.05), 0.5, 5.0)
	_loot_mult = clampf(snappedf(float(cfg.get_value("world", "loot_mult", 1.0)), 0.05), 0.5, 5.0)
	_show_start_popup = bool(cfg.get_value("world", "show_start_popup", true))
	_modded_items_enabled = bool(cfg.get_value("mods", "enabled", true))


func _is_self_test() -> bool:
	return OS.get_cmdline_args().has("--tldmm-self-test") or OS.get_cmdline_user_args().has("--tldmm-self-test")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not _is_self_test():
		_save_config()


func _exit_tree() -> void:
	if _config_dirty and not _is_self_test():
		_save_config()


func _save_config() -> void:
	if _is_self_test():
		return
	_config_dirty = false
	DirAccess.make_dir_recursive_absolute("user://mods")
	var cfg := ConfigFile.new()
	cfg.set_value("manual", "enabled", _manual_shift)
	cfg.set_value("manual", "no_auto_start", _no_auto_start)
	cfg.set_value("manual", "show_hud", _show_shift_hud)
	cfg.set_value("manual", "always_show_shifter", _shifter_always_show)
	cfg.set_value("manual", "shifter_sens", _shifter_sens)
	cfg.set_value("manual", "bind_kind", _shift_bind_kind)
	cfg.set_value("manual", "bind_code", _shift_bind_code)

	cfg.set_value("ui", "scale", _ui_scale)
	cfg.set_value("ui", "menu_bind_kind", _menu_bind_kind)
	cfg.set_value("ui", "menu_bind_code", _menu_bind_code)
	cfg.set_value("ui", "insert_backup", _menu_insert_backup)
	cfg.set_value("ui", "del_enabled", _del_enabled)
	cfg.set_value("ui", "del_bind_kind", _del_bind_kind)
	cfg.set_value("ui", "del_bind_code", _del_bind_code)
	cfg.set_value("ui", "accent_hex", "#" + _accent.to_html(false).to_upper())

	cfg.set_value("hud", "shifter_x", _shifter_pos_norm.x)
	cfg.set_value("hud", "shifter_y", _shifter_pos_norm.y)
	cfg.set_value("hud", "shifter_scale", _shifter_scale)
	cfg.set_value("hud", "shifter_alpha", _shifter_bg_alpha)
	cfg.set_value("hud", "shifter_custom_col", _shifter_custom_col)
	cfg.set_value("hud", "shifter_col", "#" + _shifter_col.to_html(false).to_upper())
	cfg.set_value("hud", "knob_col", "ACCENT" if _shifter_knob_col.a < 0.1 else ("#" + _shifter_knob_col.to_html(false).to_upper()))

	cfg.set_value("hud", "status_x", _hud_pos_norm.x)
	cfg.set_value("hud", "status_y", _hud_pos_norm.y)
	cfg.set_value("hud", "status_scale", _hud_scale)
	cfg.set_value("hud", "status_alpha", _hud_bg_alpha)
	cfg.set_value("hud", "status_custom_col", _hud_custom_col)
	cfg.set_value("hud", "status_col", "#" + _hud_col.to_html(false).to_upper())

	cfg.set_value("tools", "attach_any", _attach_any)
	cfg.set_value("tools", "attach_mode", _attach_mode)
	cfg.set_value("tools", "attach_held_rot", _force_held_attach_rot)
	cfg.set_value("tools", "god_mode", _god_mode_pref)
	cfg.set_value("tools", "no_seat_collision", _no_seat_collision)
	cfg.set_value("tools", "game_speed", _game_speed)
	cfg.set_value("tools", "fix_battery", _fix_battery)

	cfg.set_value("world", "biome_mode", _world_biome_mode)
	cfg.set_value("world", "building_mult", _building_mult)
	cfg.set_value("world", "loot_mult", _loot_mult)
	cfg.set_value("world", "show_start_popup", _show_start_popup)
	cfg.set_value("mods", "enabled", _modded_items_enabled)
	cfg.save(CONFIG_PATH)


func _apply_persisted_runtime_prefs() -> void:
	if _is_self_test():
		return
	var st := _settings()
	if st and st.has_method("set_value"):
		if _god_mode_pref:
			st.call("set_value", "dev/enabled", true)
			st.call("set_value", "dev/god_mode", true)
		if not is_equal_approx(_game_speed, 1.0):
			st.call("set_value", "dev/time_scale", clampf(_game_speed, 0.1, 4.0))
	if not is_equal_approx(_game_speed, 1.0):
		Engine.time_scale = clampf(_game_speed, 0.1, 4.0)
	_apply_seat_noclip()
	if _attach_any:
		_tick_universal_attach()
	if _force_held_attach_rot:
		_tick_attach_held_rotation()
	_tick_digital_dashboards()
	_tick_mod_lights()
	_tick_solar_panel_visuals()
	_refresh_tools_tab()


func _hook_settings_defined() -> void:
	if _settings_hooked or _is_self_test():
		return
	var st := _settings()
	if st and st.has_signal(&"defined"):
		_settings_hooked = true
		st.connect(&"defined", _on_game_setting_defined)
	_apply_persisted_runtime_prefs()


func _on_game_setting_defined(key: String) -> void:
	if _is_self_test():
		return
	if key in ["dev/enabled", "dev/god_mode", "dev/time_scale"]:
		_apply_persisted_runtime_prefs.call_deferred()


func _set_pill_state(pill: Button, pressed: bool) -> void:
	if not is_instance_valid(pill):
		return
	pill.set_pressed_no_signal(pressed)
	_style_pill(pill)


func _sync_all_tabs_from_state() -> void:
	_refresh_manual_tab()
	_refresh_tools_tab()
	_refresh_world_tab()
	_refresh_modded_items_tab()
	_refresh_settings_tab()
	_apply_accent_theme()
	_apply_ui_scale()
	_layout_hud_widgets()
	_refresh_header_text()


# ------------------------------------------------------------------ game hooks

func _menu() -> Node:
	return get_node_or_null(^"/root/Menu")


func _core() -> Node:
	return get_node_or_null(^"/root/Core")


func _settings() -> Node:
	return get_node_or_null(^"/root/Settings")


func _tools() -> Node:
	var m := _menu()
	return m.get("dev_tools") if m else null


func _toast(text: String) -> void:
	var c := _core()
	if c and c.has_method("toast"):
		c.call("toast", text)
	else:
		print("[TLD Mod Menu] ", text)


func _in_world() -> bool:
	var m := _menu()
	if m and m.has_method("is_main_menu") and bool(m.call("is_main_menu")):
		return false
	return get_tree().current_scene != null


func _game_menu_open() -> bool:
	var m := _menu()
	if m == null:
		return false
	if m.has_method("is_open") and bool(m.call("is_open")):
		return true
	var dm: Variant = m.get("dev_menu")
	if dm is Control and (dm as Control).visible:
		return true
	return false


func _is_typing() -> bool:
	var f := get_viewport().gui_get_focus_owner()
	return f is LineEdit or f is TextEdit


func _find_player() -> Node3D:
	var t := _tools()
	if t and t.has_method("find_player"):
		var p: Variant = t.call("find_player")
		if p is Node3D and is_instance_valid(p):
			return p as Node3D
	for p in get_tree().get_nodes_in_group(&"player"):
		if p is Node3D and is_instance_valid(p) and p.get("remote") != true:
			return p as Node3D
	return null


func _driven_vehicle_of(player: Node3D) -> Node:
	if player == null or not is_instance_valid(player):
		return null
	var seat: Variant = player.get("seat")
	if seat is Object and is_instance_valid(seat):
		var sv: Variant = (seat as Object).get("vehicle")
		if sv is Node and is_instance_valid(sv) and (sv as Node).has_method("driver") and (sv as Node).call("driver") == player:
			if str((sv as Node).get("vclass")) != "trailer":
				return sv as Node
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if is_instance_valid(v) and v.has_method("driver") and v.call("driver") == player:
			if str(v.get("vclass")) != "trailer":
				return v
	return null


# ------------------------------------------------------------------ input & main loop

func _input(event: InputEvent) -> void:
	# 0. Interactive HUD Editor drag / wheel-resize / Esc handling
	if _hud_editing:
		if _handle_hud_editor_input(event):
			return

	# 1. Rebinding capture ("shift", "menu", or "delete")
	if _rebind_target != "":
		if event is InputEventKey and event.pressed and not event.is_echo():
			var ek := event as InputEventKey
			var code := ek.keycode if ek.keycode != KEY_NONE else ek.physical_keycode
			if code == KEY_ESCAPE:
				_rebind_target = ""
				_refresh_all_bind_buttons()
				get_viewport().set_input_as_handled()
				return
			if code != KEY_NONE:
				_apply_rebind("key", code)
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventMouseButton and event.pressed:
			var emb := event as InputEventMouseButton
			if emb.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				if _rebind_target in ["menu", "delete"] and emb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
					_toast("Use a keyboard key, Middle Mouse, or Side Mouse 4/5")
					get_viewport().set_input_as_handled()
					return
				_apply_rebind("mouse", emb.button_index)
				get_viewport().set_input_as_handled()
				return

	if _nos_dial_modal and _nos_dial_modal.visible:
		if event is InputEventKey and event.pressed and not event.is_echo():
			var nk := (event as InputEventKey).keycode
			if nk == KEY_ESCAPE or nk == KEY_E:
				_close_nos_dial_modal()
				get_viewport().set_input_as_handled()
				return
			elif nk == KEY_LEFT or nk == KEY_A:
				_apply_nos_dial_from_modal(clampf(snappedf(_nos_dial_widget.dial_val - 0.10, 0.10), 0.10, 1.00))
				get_viewport().set_input_as_handled()
				return
			elif nk == KEY_RIGHT or nk == KEY_D:
				_apply_nos_dial_from_modal(clampf(snappedf(_nos_dial_widget.dial_val + 0.10, 0.10), 0.10, 1.00))
				get_viewport().set_input_as_handled()
				return

	if _light_modal and _light_modal.visible:
		if event is InputEventKey and event.pressed and not event.is_echo():
			var lk := (event as InputEventKey).keycode
			if lk == KEY_ESCAPE or (lk == KEY_E and not _is_typing()):
				_close_light_modal()
				get_viewport().set_input_as_handled()
				return

	# 2. Locked-mouse dynamic Shifter movement while holding Shift key!
	if _shift_gate_open and event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if is_instance_valid(_shift_gate_vehicle):
			var next_g := _shifter_widget.push_mouse_delta(mm.relative * _shifter_sens)
			if next_g != _get_manual_gear(_shift_gate_vehicle):
				_set_manual_gear(_shift_gate_vehicle, next_g, false)
		get_viewport().set_input_as_handled()
		return

	# 3. Mod Menu open/close hotkey + Esc to close
	if _matches_menu_bind(event) and event.is_pressed() and not event.is_echo():
		if _hud_editing:
			_exit_hud_editor(true)
		else:
			toggle()
		get_viewport().set_input_as_handled()
		return
	if _open and event is InputEventKey and event.pressed and not event.is_echo():
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			var focused := get_viewport().gui_get_focus_owner()
			if focused is LineEdit:
				focused.release_focus()
			else:
				close()
			get_viewport().set_input_as_handled()
			return

	# 4. Gameplay hotkeys (only when menus are closed and not typing)
	if not _open and not _hud_editing and not (_light_modal and _light_modal.visible) and not _game_menu_open() and not _is_typing():
		# Allow F pickup even if aiming right on the small Digital Dash power button
		if _try_pickup_digital_dash_button(event):
			get_viewport().set_input_as_handled()
			return

		# Allow G-attaching items directly onto animated car doors / hoods / trunks
		if _try_attach_to_opening_on_grab(event):
			get_viewport().set_input_as_handled()
			return

		# Delete-Aimed hotkey
		if _del_enabled and _matches_bind(event, _del_bind_kind, _del_bind_code) and event.is_pressed() and not event.is_echo():
			var t := _tools()
			if t and t.has_method("delete_aimed") and _in_world():
				if bool(t.call("delete_aimed")):
					_toast("Deleted aimed object (Undo in Spawner to restore)")
				get_viewport().set_input_as_handled()
				return

		# Hold-to-Shift H-Pattern Shifter activation (locks mouse!)
		if _manual_shift and _matches_bind(event, _shift_bind_kind, _shift_bind_code):
			if event.is_pressed() and not event.is_echo():
				var p := _find_player()
				var v := _driven_vehicle_of(p)
				if v != null:
					_open_shift_gate(v)
					get_viewport().set_input_as_handled()
			elif not event.is_pressed() and _shift_gate_open:
				_close_shift_gate()
				get_viewport().set_input_as_handled()
	elif _shift_gate_open and _matches_bind(event, _shift_bind_kind, _shift_bind_code) and not event.is_pressed():
		_close_shift_gate()


func _apply_rebind(kind: String, code: int) -> void:
	match _rebind_target:
		"shift":
			_shift_bind_kind = kind
			_shift_bind_code = code
			_toast("Shifter Hold Button bound to: %s" % _format_bind(kind, code))
		"menu":
			_menu_bind_kind = kind
			_menu_bind_code = code
			_refresh_header_text()
			_toast("Mod Menu hotkey bound to: %s" % _format_bind(kind, code))
		"delete":
			_del_bind_kind = kind
			_del_bind_code = code
			_toast("Delete-Aimed hotkey bound to: %s" % _format_bind(kind, code))
	_rebind_target = ""
	_save_config()
	_refresh_all_bind_buttons()


func _refresh_all_bind_buttons() -> void:
	_refresh_manual_tab()
	_refresh_tools_tab()
	_refresh_settings_tab()


func toggle() -> void:
	if _open:
		close()
	else:
		open()


func open() -> void:
	if _hud_editing:
		_exit_hud_editor(false)
	if _open:
		return
	if _shift_gate_open:
		_close_shift_gate()
	_open = true
	_root.visible = true
	_apply_ui_scale()
	_center_panel_scaled.call_deferred()
	var c := _core()
	if c:
		if c.has_method("request_free_mouse"):
			c.call("request_free_mouse", self)
		if c.has_method("block_look"):
			c.call("block_look", self, true)
		if c.has_method("block_moving"):
			c.call("block_moving", self, true)
	_refresh_spawnables()
	_detect_target()
	_sync_all_tabs_from_state()
	_show_page(_tabs.current_tab)
	_center_panel_scaled.call_deferred()


func close() -> void:
	if not _open:
		return
	if _config_dirty:
		_save_config()
	_rebind_target = ""
	_open = false
	_root.visible = false
	var c := _core()
	if c:
		if c.has_method("release_free_mouse"):
			c.call("release_free_mouse", self)
		if c.has_method("block_look"):
			c.call("block_look", self, false)
		if c.has_method("block_moving"):
			c.call("block_moving", self, false)
	var f := get_viewport().gui_get_focus_owner()
	if f and _root.is_ancestor_of(f):
		f.release_focus()


func _process(dt: float) -> void:
	if not _menu_start_hooked:
		_hook_menu_start()
	_protect_inventory_and_held_items()
	if _force_held_attach_rot:
		_tick_attach_held_rotation()
	_sync_attached_bodies(true)
	_sync_safe_cargo(true)
	if not _pending_safe_cargo.is_empty():
		_tick_pending_safe_cargo()
	if _attach_any:
		_tick_universal_attach()
	if _fix_battery or _modded_items_enabled:
		_tick_battery_system(dt)
	else:
		_tick_digital_dashboards()
		_tick_mod_lights()
		_tick_solar_panel_visuals()
	_tick_world_runtime(dt)
	_watch_t -= dt
	if _watch_t <= 0.0:
		_watch_t = 0.4
		_watch_vehicles()

	_tick_shift_gate_and_hud()
	_flush_console_entries()
	_console_poll_t -= dt
	if _console_poll_t <= 0.0:
		_console_poll_t = 0.45 if (_open and _tabs.current_tab == 7) else 1.5
		if _console_logger == null:
			_sync_godot_file_log()
		_flush_console_entries()
		if _console_err_count != _console_tab_err_last:
			_console_tab_err_last = _console_err_count
			if is_instance_valid(_tabs) and _tabs.get_tab_count() > 7:
				_tabs.set_tab_title(7, (" Console (%d!) " % _console_err_count) if _console_err_count > 0 else " Console ")

	if not _open:
		return
	if not _todo.is_empty():
		_fill_some()
	if _pivot and _spin and not _dragging and _tabs.current_tab == 0:
		_pivot.rotate_y(dt * 0.75)
	if _mod_pivot and _mod_spin and not _mod_dragging and _tabs.current_tab == 1 and _modded_items_enabled:
		_mod_pivot.rotate_y(dt * 0.75)
	if _tabs.current_tab == 2:
		_update_readout()
	elif _tabs.current_tab == 3:
		if _garage_pivot and _garage_spin and not _garage_dragging:
			_garage_pivot.rotate_y(dt * 0.45)
	elif _tabs.current_tab == 4:
		_update_manual_tab_live()
	elif _tabs.current_tab == 5:
		_update_attach_status()
	elif _tabs.current_tab == 6:
		_update_world_tab_status()
	elif _tabs.current_tab == 7 and _console_dirty:
		_render_console_view()


# ------------------------------------------------------------------ UI shell

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "ModMenuRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.42)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.clip_contents = true
	_panel.pivot_offset = Vector2.ZERO
	_panel.resized.connect(_center_panel_scaled)
	_panel.add_theme_stylebox_override("panel",
		_flat(Color(0.075, 0.08, 0.095, 0.97), _accent * Color(1, 1, 1, 0.55), 10, 1, 14))
	_root.add_child(_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	_panel.add_child(col)

	var top := HBoxContainer.new()
	col.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.text = "THE LONG DRIVE — MOD MENU"
	_title_lbl.add_theme_font_size_override("font_size", 20)
	_register_accent_label(_title_lbl)
	top.add_child(_title_lbl)
	_ver_lbl = Label.new()
	_ver_lbl.modulate = Color(1, 1, 1, 0.52)
	_ver_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_ver_lbl)
	var x := Button.new()
	x.text = "  ✕  "
	x.flat = true
	x.focus_mode = Control.FOCUS_NONE
	x.pressed.connect(close)
	top.add_child(x)

	_tabs = TabBar.new()
	_tabs.clip_tabs = true
	_tabs.scrolling_enabled = true
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.add_tab(" Spawner ")
	_tabs.add_tab(" Modded Items ")
	_tabs.add_tab(" Vehicle & Gears ")
	_tabs.add_tab(" Garage ")
	_tabs.add_tab(" Enhanced Shifter ")
	_tabs.add_tab(" Attach & Tools ")
	_tabs.add_tab(" World Gen ")
	_tabs.add_tab(" Console ")
	_tabs.add_tab(" Settings ")
	_tabs.tab_changed.connect(_show_page)
	col.add_child(_tabs)

	var pages := Control.new()
	pages.clip_contents = true
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(pages)
	_pages = [
		_build_spawn_page(),
		_build_modded_items_page(),
		_build_vehicle_page(),
		_build_garage_page(),
		_wrap_page_scroll(_build_manual_page()),
		_wrap_page_scroll(_build_tools_page()),
		_wrap_page_scroll(_build_world_page()),
		_build_console_page(),
		_wrap_page_scroll(_build_settings_page()),
	]
	for p in _pages:
		p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pages.add_child(p)


func _wrap_page_scroll(inner: Control) -> Control:
	var sc := ScrollContainer.new()
	sc.clip_contents = true
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.add_child(inner)
	return sc


func _show_page(i: int) -> void:
	_rebind_target = ""
	for k in _pages.size():
		_pages[k].visible = k == i
	match i:
		0: _refresh_spawnables()
		1: _refresh_modded_items_tab()
		2: _detect_target()
		3: _refresh_garage_tab()
		4: _refresh_manual_tab()
		5: _refresh_tools_tab()
		6: _refresh_world_tab()
		7: _refresh_console_tab()
		8: _refresh_settings_tab()


func _make_section_panel(parent: Control, title: String, subtitle: String = "") -> VBoxContainer:
	var p := PanelContainer.new()
	p.clip_contents = true
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel",
		_flat(Color(0.058, 0.064, 0.080, 0.98), Color(1, 1, 1, 0.10), 10, 1, 14))
	_section_cards.append(p)
	parent.add_child(p)
	var vc := VBoxContainer.new()
	vc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vc.add_theme_constant_override("separation", 10)
	p.add_child(vc)
	if title != "":
		var hl := Label.new()
		hl.text = title
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.add_theme_font_size_override("font_size", 17)
		_register_accent_label(hl)
		vc.add_child(hl)
	if subtitle != "":
		var sl := Label.new()
		sl.text = subtitle
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.modulate = Color(1, 1, 1, 0.70)
		sl.add_theme_font_size_override("font_size", 12)
		vc.add_child(sl)
	return vc


func _style_pill(pill: Button) -> void:
	if not is_instance_valid(pill):
		return
	var is_on := pill.button_pressed
	pill.text = "ON" if is_on else "OFF"
	var on_fg := Color.BLACK if _accent.get_luminance() > 0.45 else Color.WHITE
	pill.add_theme_stylebox_override("normal",
		_flat(_accent * Color(0.92, 0.92, 0.92, 1.0) if is_on else Color(0.14, 0.15, 0.19, 1.0),
			Color(1, 1, 1, 0.45) if is_on else Color(1, 1, 1, 0.18), 14, 1, 4))
	pill.add_theme_stylebox_override("hover",
		_flat(_accent.lightened(0.12) if is_on else Color(0.20, 0.22, 0.27, 1.0),
			Color(1, 1, 1, 0.65) if is_on else _accent * Color(1, 1, 1, 0.55), 14, 1, 4))
	pill.add_theme_stylebox_override("pressed",
		_flat(_accent if is_on else Color(0.12, 0.13, 0.16, 1.0),
			Color(1, 1, 1, 0.6) if is_on else Color(1, 1, 1, 0.22), 14, 1, 4))
	pill.add_theme_stylebox_override("hover_pressed",
		_flat(_accent.lightened(0.14) if is_on else Color(0.20, 0.22, 0.27, 1.0),
			Color(1, 1, 1, 0.7), 14, 1, 4))
	pill.add_theme_color_override("font_color", on_fg if is_on else Color(0.75, 0.78, 0.85))
	pill.add_theme_color_override("font_hover_color", on_fg if is_on else Color.WHITE)
	pill.add_theme_color_override("font_pressed_color", on_fg)
	pill.add_theme_color_override("font_hover_pressed_color", on_fg)
	if pill.has_meta(&"tldmm_card"):
		var card := pill.get_meta(&"tldmm_card") as PanelContainer
		if is_instance_valid(card):
			card.add_theme_stylebox_override("panel",
				_flat(Color(0.095, 0.105, 0.132, 0.96).lerp(_accent, 0.11 if is_on else 0.0),
					_accent * Color(1, 1, 1, 0.65) if is_on else Color(1, 1, 1, 0.12), 8, 1, 10))


func _style_action_btn(b: Button) -> void:
	if not is_instance_valid(b):
		return
	var primary := bool(b.get_meta(&"tldmm_primary", false))
	var fg := (Color.BLACK if _accent.get_luminance() > 0.45 else Color.WHITE) if primary else Color(0.92, 0.94, 0.98)
	b.add_theme_stylebox_override("normal",
		_flat(_accent * Color(0.84, 0.84, 0.84, 1.0) if primary else Color(0.145, 0.158, 0.198, 1.0),
			Color(1, 1, 1, 0.35) if primary else Color(1, 1, 1, 0.18), 7, 1, 8))
	b.add_theme_stylebox_override("hover",
		_flat(_accent if primary else Color(0.20, 0.22, 0.28, 1.0).lerp(_accent, 0.22),
			Color.WHITE * Color(1, 1, 1, 0.65) if primary else _accent * Color(1, 1, 1, 0.78), 7, 1, 8))
	b.add_theme_stylebox_override("pressed",
		_flat(_accent * Color(0.68, 0.68, 0.68, 1.0) if primary else Color(0.11, 0.12, 0.15, 1.0),
			Color.WHITE * Color(1, 1, 1, 0.5) if primary else _accent, 7, 1, 8))
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg if primary else Color.WHITE)
	b.add_theme_color_override("font_pressed_color", fg)


func _make_toggle_card(parent: Control, title: String, subtitle: String, cb: Callable) -> Button:
	var card := PanelContainer.new()
	card.clip_contents = true
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)

	var tcol := VBoxContainer.new()
	tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tcol.add_theme_constant_override("separation", 2)
	tcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(tcol)

	var tl := Label.new()
	tl.text = title
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.add_theme_font_size_override("font_size", 13)
	tl.add_theme_color_override("font_color", Color(0.95, 0.96, 0.99))
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tcol.add_child(tl)

	if subtitle != "":
		var sl := Label.new()
		sl.text = subtitle
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.add_theme_font_size_override("font_size", 11)
		sl.modulate = Color(1, 1, 1, 0.65)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tcol.add_child(sl)

	var pill := Button.new()
	pill.toggle_mode = true
	pill.custom_minimum_size = Vector2(60, 30)
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.focus_mode = Control.FOCUS_NONE
	pill.add_theme_font_size_override("font_size", 12)
	pill.set_meta(&"tldmm_card", card)
	row.add_child(pill)

	_toggle_pills.append(pill)
	_style_pill(pill)
	pill.toggled.connect(func(on: bool) -> void:
		_style_pill(pill)
		if cb.is_valid():
			cb.call(on))
	pill.draw.connect(func() -> void:
		var want_t := "ON" if pill.button_pressed else "OFF"
		if pill.text != want_t:
			_style_pill(pill))
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				pill.button_pressed = not pill.button_pressed
				card.accept_event())
	return pill


func _make_action_btn(parent: Control, text: String, cb: Callable, primary: bool = false, height: int = 34) -> Button:
	var b := Button.new()
	b.text = text
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = float(height)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	b.set_meta(&"tldmm_primary", primary)
	_styled_buttons.append(b)
	_style_action_btn(b)
	if cb.is_valid():
		b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _register_accent_label(lbl: Label) -> void:
	lbl.add_theme_color_override("font_color", _accent)
	_accent_labels.append(lbl)


func _register_accent_sub_panel(p: PanelContainer) -> void:
	p.add_theme_stylebox_override("panel",
		_flat(Color(0.095, 0.102, 0.128, 0.96), _accent * Color(1, 1, 1, 0.42), 7, 1, 9))
	_accent_sub_panels.append(p)


func _flat(bg: Color, border: Color = Color(0, 0, 0, 0), radius: int = 6, border_w: int = 0, pad: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s


# ==================================================================
# TAB 1 — SPAWN GRID + MINI 3D PREVIEW + LIQUID & AMMO STORAGE CONFIG
# ==================================================================

func _build_spawn_page() -> Control:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 12)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	page.add_child(left)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	left.add_child(bar)
	_search = LineEdit.new()
	_search.placeholder_text = "Search any item, car, engine, part, gas can, barrel, ammo, weapon..."
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(func(_t: String) -> void: _fill())
	bar.add_child(_search)
	_category = OptionButton.new()
	_category.custom_minimum_size.x = 215
	_category.item_selected.connect(func(_i: int) -> void: _fill())
	bar.add_child(_category)

	_quick_bar = HFlowContainer.new()
	_quick_bar.add_theme_constant_override("h_separation", 4)
	_quick_bar.add_theme_constant_override("v_separation", 4)
	left.add_child(_quick_bar)
	var qgroup := ButtonGroup.new()
	for pair: Array in QUICK_GROUPS:
		var qb := Button.new()
		qb.text = str(pair[0])
		qb.toggle_mode = true
		qb.button_group = qgroup
		qb.button_pressed = str(pair[1]) == _quick_group
		qb.add_theme_font_size_override("font_size", 12)
		var tag := str(pair[1])
		qb.pressed.connect(func() -> void:
			_quick_group = tag
			if _category.item_count > 0:
				_category.select(0)
			_fill())
		_quick_bar.add_child(qb)

	_count_label = Label.new()
	_count_label.modulate = Color(1, 1, 1, 0.58)
	_count_label.add_theme_font_size_override("font_size", 12)
	left.add_child(_count_label)

	_grid_scroll = ScrollContainer.new()
	_grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(_grid_scroll)
	_grid = GridContainer.new()
	_grid.columns = 6
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	_grid_scroll.add_child(_grid)
	_grid_scroll.resized.connect(func() -> void:
		_grid.columns = maxi(1, int((_grid_scroll.size.x - 14.0) / (CELL.x + 6.0))))

	var right_p := PanelContainer.new()
	right_p.clip_contents = true
	right_p.custom_minimum_size.x = 342
	right_p.add_theme_stylebox_override("panel",
		_flat(Color(0.055, 0.06, 0.072), Color(1, 1, 1, 0.09), 8, 1, 8))
	page.add_child(right_p)

	_spawner_right_scroll = ScrollContainer.new()
	_spawner_right_scroll.clip_contents = true
	_spawner_right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spawner_right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_spawner_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_spawner_right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	right_p.add_child(_spawner_right_scroll)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	_spawner_right_scroll.add_child(right)

	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel",
		_flat(Color(0.048, 0.052, 0.064), Color(1, 1, 1, 0.1), 8, 1, 2))
	right.add_child(frame)
	var stack := Control.new()
	stack.custom_minimum_size = Vector2(PREVIEW_SIZE.x - 16.0, 195.0)
	frame.add_child(stack)
	_build_preview(stack)

	_sel_name = Label.new()
	_sel_name.text = "Select an item to preview"
	_sel_name.add_theme_font_size_override("font_size", 16)
	_sel_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_sel_name)
	_sel_cat = Label.new()
	_sel_cat.modulate = Color(1, 1, 1, 0.55)
	_sel_cat.add_theme_font_size_override("font_size", 12)
	right.add_child(_sel_cat)

	_build_storage_card(right)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	right.add_child(row)
	var ql := Label.new()
	ql.text = "Qty:"
	row.add_child(ql)
	_qty = SpinBox.new()
	_qty.min_value = 1
	_qty.max_value = 25
	_qty.value = 1
	row.add_child(_qty)
	_spawn_btn = Button.new()
	_spawn_btn.text = "SPAWN AT CROSSHAIR"
	_spawn_btn.disabled = true
	_spawn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spawn_btn.custom_minimum_size.y = 38
	_style_spawn_button()
	_spawn_btn.pressed.connect(func() -> void: _spawn(_selected))
	row.add_child(_spawn_btn)

	var hint := Label.new()
	hint.text = "• Click a card to preview & configure liquid/ammo.\n• Double-click any card to spawn immediately.\n• Drag 3D preview to rotate, scroll to zoom."
	hint.modulate = Color(1, 1, 1, 0.46)
	hint.add_theme_font_size_override("font_size", 11)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(hint)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(spacer)

	var tools_row := HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 6)
	right.add_child(tools_row)
	_small_button(tools_row, "Undo Spawn", func() -> void:
		var t := _tools()
		if t and t.has_method("undo"):
			_toast(str(t.call("undo"))))
	_small_button(tools_row, "Delete Aimed", func() -> void:
		var t := _tools()
		if t and t.has_method("delete_aimed"):
			t.call("delete_aimed"))
	var armed := [false]
	var clear_btn := _small_button(tools_row, "Clear Spawned", Callable())
	clear_btn.pressed.connect(func() -> void:
		var t := _tools()
		if t == null or not t.has_method("clear_spawned"):
			return
		if not armed[0]:
			armed[0] = true
			clear_btn.text = "Confirm?"
			get_tree().create_timer(3.0, true).timeout.connect(func() -> void:
				armed[0] = false
				if is_instance_valid(clear_btn):
					clear_btn.text = "Clear Spawned")
			return
		armed[0] = false
		clear_btn.text = "Clear Spawned"
		_toast("Removed %d spawned items" % int(t.call("clear_spawned"))))
	return page


func _build_storage_card(parent: Control) -> void:
	_storage_panel = PanelContainer.new()
	_storage_panel.visible = false
	_register_accent_sub_panel(_storage_panel)
	parent.add_child(_storage_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	_storage_panel.add_child(box)

	_storage_title = Label.new()
	_storage_title.text = "Container Contents"
	_storage_title.add_theme_font_size_override("font_size", 13)
	_register_accent_label(_storage_title)
	box.add_child(_storage_title)

	_fluid_row = HBoxContainer.new()
	_fluid_row.add_theme_constant_override("separation", 6)
	box.add_child(_fluid_row)
	var fl := Label.new()
	fl.text = "Liquid:"
	fl.add_theme_font_size_override("font_size", 12)
	_fluid_row.add_child(fl)
	_fluid_opt = OptionButton.new()
	_fluid_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fluid_opt.add_theme_font_size_override("font_size", 12)
	_fluid_row.add_child(_fluid_opt)

	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 6)
	box.add_child(arow)
	_amt_label = Label.new()
	_amt_label.text = "Amount:"
	_amt_label.add_theme_font_size_override("font_size", 12)
	arow.add_child(_amt_label)
	_amt_slider = HSlider.new()
	_amt_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_amt_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arow.add_child(_amt_slider)
	_amt_spin = SpinBox.new()
	_amt_spin.custom_minimum_size.x = 86
	arow.add_child(_amt_spin)

	_amt_slider.value_changed.connect(func(v: float) -> void:
		if _storage_syncing:
			return
		_storage_syncing = true
		_amt_spin.value = v
		_storage_syncing = false)
	_amt_spin.value_changed.connect(func(v: float) -> void:
		if _storage_syncing:
			return
		_storage_syncing = true
		_amt_slider.value = clampf(v, _amt_slider.min_value, _amt_slider.max_value)
		_storage_syncing = false)

	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 4)
	box.add_child(qrow)
	for preset_pair: Array in [["Empty", 0.0], ["Half", 0.5], ["Full", 1.0]]:
		var frac := float(preset_pair[1])
		var pb := Button.new()
		pb.text = str(preset_pair[0])
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.add_theme_font_size_override("font_size", 11)
		pb.pressed.connect(func() -> void:
			var cap := float(_storage_spec.get("max", 1.0))
			var target_v := cap * frac
			if bool(_storage_spec.get("integer", false)):
				target_v = float(roundi(target_v))
			else:
				target_v = snappedf(target_v, 0.1)
			_amt_spin.value = target_v)
		qrow.add_child(pb)


func _detect_storage_spec(s: Dictionary, preview_node: Node) -> Dictionary:
	var lbl := str(s.get("label", "")).to_lower().strip_edges()
	var cat := str(s.get("category", "")).to_lower()
	var item_id := ""
	var child_paths: Array[String] = []
	if preview_node != null and is_instance_valid(preview_node):
		if str(preview_node.name).begins_with("NOS_Bottle") or preview_node.is_in_group(&"tldmm_nos_bottle"):
			return {"mode": "liquid", "title": "NOS Bottle — Nitrogen (10 L max)", "max": NOS_BOTTLE_CAP, "default": NOS_BOTTLE_CAP, "fluid": "nitrogen", "integer": false, "unit": "L"}
		if preview_node.has_meta(&"tld_made"):
			var tm: Variant = preview_node.get_meta(&"tld_made")
			if tm is Array and (tm as Array).size() >= 2:
				item_id = str((tm as Array)[1]).to_lower()
		for c in preview_node.get_children():
			if c.scene_file_path != "":
				child_paths.append(c.scene_file_path.to_lower())
		if preview_node.has_meta(&"as_part"):
			var ap: Variant = preview_node.get_meta(&"as_part")
			if ap is Dictionary:
				var ptype := str((ap as Dictionary).get("type", ""))
				if ptype == "tld_car03tank":
					return {"mode": "part_tank", "title": "Fuel Tank Contents (26 L max)", "max": 26.0, "default": 26.0, "fluid": "twostroke", "integer": false, "unit": "L"}
				elif ptype == "tld_car12tank":
					return {"mode": "part_tank", "title": "Fuel Tank Contents (50 L max)", "max": 50.0, "default": 50.0, "fluid": "fuel", "integer": false, "unit": "L"}
		if preview_node.has_meta(&"liquid"):
			var lq: Variant = preview_node.get_meta(&"liquid")
			if lq is Dictionary:
				var lqd := lq as Dictionary
				var sz := maxf(float(lqd.get("size", 20.0)), 0.5)
				var fk := str(lqd.get("kind", "fuel"))
				return {"mode": "liquid", "title": "Liquid Storage (%.1f L max)" % sz, "max": sz, "default": float(lqd.get("amount", sz)), "fluid": fk, "integer": false, "unit": "L"}

	if item_id == "barrel" or lbl == "barrel" or _any_ends(child_paths, "/barrel.tscn"):
		return {"mode": "liquid", "title": "Barrel Liquid (80 L max)", "max": 80.0, "default": 80.0, "fluid": "fuel", "integer": false, "unit": "L"}
	if item_id == "benzineskanna_diesel" or lbl == "diesel can":
		return {"mode": "liquid", "title": "Jerrycan Liquid (20 L max)", "max": 20.0, "default": 20.0, "fluid": "diesel", "integer": false, "unit": "L"}
	if item_id == "benzineskanna" or lbl == "fuel can" or _any_ends(child_paths, "/benzineskanna.tscn"):
		return {"mode": "liquid", "title": "Jerrycan Liquid (20 L max)", "max": 20.0, "default": 20.0, "fluid": "fuel", "integer": false, "unit": "L"}
	if item_id == "vodor" or lbl == "bucket" or _any_ends(child_paths, "/vodor.tscn"):
		return {"mode": "liquid", "title": "Bucket Liquid (10 L max)", "max": 10.0, "default": 10.0, "fluid": "water", "integer": false, "unit": "L"}
	if item_id == "oil_can" or item_id == "oilcan" or lbl == "oil can" or _any_ends(child_paths, "/oil_can.tscn"):
		return {"mode": "liquid", "title": "Oil Can Liquid (4 L max)", "max": 4.0, "default": 4.0, "fluid": "oil", "integer": false, "unit": "L"}
	if item_id.begins_with("palack") or lbl == "bottle" or _any_ends(child_paths, "/palack01.tscn"):
		return {"mode": "liquid", "title": "Bottle Liquid (1.5 L max)", "max": 1.5, "default": 1.5, "fluid": "water", "integer": false, "unit": "L"}
	if lbl == "nos bottle":
		return {"mode": "liquid", "title": "NOS Bottle — Nitrogen (10 L max)", "max": NOS_BOTTLE_CAP, "default": NOS_BOTTLE_CAP, "fluid": "nitrogen", "integer": false, "unit": "L"}
	if lbl.begins_with("nitrogen can"):
		return {"mode": "liquid", "title": "Nitrogen Jerrycan (20 L max)", "max": 20.0, "default": 20.0, "fluid": "nitrogen", "integer": false, "unit": "L"}
	if item_id == "beer" or lbl == "beer" or _any_ends(child_paths, "/beer.tscn"):
		return {"mode": "liquid", "title": "Bottle Liquid (0.5 L max)", "max": 0.5, "default": 0.5, "fluid": "alcohol", "integer": false, "unit": "L"}

	if item_id == "revolver_ammo" or lbl == "revolver ammo" or _any_ends(child_paths, "/revolver_ammo.tscn"):
		return {"mode": "ammo_box", "title": "Revolver Ammo Box (36 std max)", "max": 36.0, "spin_max": 999.0, "default": 36.0, "integer": true, "unit": "Rounds"}
	if item_id == "shotgun_ammo" or lbl == "shotgun shells" or _any_ends(child_paths, "/shotgun_ammo.tscn"):
		return {"mode": "ammo_box", "title": "Shotgun Shell Box (12 std max)", "max": 12.0, "spin_max": 999.0, "default": 12.0, "integer": true, "unit": "Shells"}
	if item_id == "geppityu_ammo" or lbl == "machine pistol ammo" or _any_ends(child_paths, "/geppityu_ammo.tscn"):
		return {"mode": "ammo_box", "title": "AK / Machine Pistol Magazine (30 std max)", "max": 30.0, "spin_max": 999.0, "default": 30.0, "integer": true, "unit": "Rounds"}
	if item_id == "bbgun_ammo" or lbl == "air rifle pellets" or _any_ends(child_paths, "/bbgun_ammo.tscn"):
		return {"mode": "pellets", "title": "Air Rifle Pellet Tin (70 std max)", "max": 70.0, "spin_max": 999.0, "default": 70.0, "integer": true, "unit": "Pellets"}

	if cat.contains("weapon") or not child_paths.is_empty():
		if item_id == "revolver" or lbl == "revolver" or _any_ends(child_paths, "/revolver.tscn"):
			return {"mode": "weapon", "weapon": "revolver", "title": "Pre-loaded Cylinder Ammo (0–6)", "max": 6.0, "spin_max": 6.0, "default": 6.0, "integer": true, "unit": "Rounds"}
		if item_id.begins_with("shotgun") or (lbl.begins_with("shotgun") and not lbl.contains("shell")) or _any_contains(child_paths, "/firearm/shotgun"):
			return {"mode": "weapon", "weapon": "shotgun", "title": "Pre-loaded Chamber Shells (0–2)", "max": 2.0, "spin_max": 2.0, "default": 2.0, "integer": true, "unit": "Shells"}
		if item_id == "geppityu" or lbl == "machine pistol" or _any_ends(child_paths, "/geppityu.tscn"):
			return {"mode": "weapon", "weapon": "geppityu", "title": "Inserted Magazine Ammo (0 = no mag, 1–30)", "max": 30.0, "spin_max": 999.0, "default": 30.0, "integer": true, "unit": "Rounds"}
		if item_id == "bbgun" or lbl == "air rifle" or _any_ends(child_paths, "/bbgun.tscn"):
			return {"mode": "weapon", "weapon": "bbgun", "title": "Chambered Pellet (0 or 1)", "max": 1.0, "spin_max": 1.0, "default": 1.0, "integer": true, "unit": "Pellet"}
		if item_id == "exhaustbow" or lbl.contains("crossbow") or _any_ends(child_paths, "/exhaustbow.tscn"):
			return {"mode": "weapon", "weapon": "exhaustbow", "title": "Loaded Bolt (0 or 1)", "max": 1.0, "spin_max": 1.0, "default": 1.0, "integer": true, "unit": "Bolt"}

	return {}


static func _any_ends(paths: Array[String], suffix: String) -> bool:
	for p in paths:
		if p.ends_with(suffix):
			return true
	return false


static func _any_contains(paths: Array[String], needle: String) -> bool:
	for p in paths:
		if p.contains(needle):
			return true
	return false


func _configure_storage_ui(spec: Dictionary) -> void:
	_storage_spec = spec
	if spec.is_empty():
		_storage_panel.visible = false
		return
	_storage_panel.visible = true
	_storage_syncing = true
	_storage_title.text = str(spec.get("title", "Storage Options"))
	var mode := str(spec.get("mode", ""))
	var is_liq := mode in ["liquid", "part_tank"]
	_fluid_row.visible = is_liq
	if is_liq:
		if mode == "part_tank":
			_fluid_choices_cur = TANK_FLUID_CHOICES
		elif _modded_items_enabled:
			_fluid_choices_cur = FLUID_CHOICES
		else:
			_fluid_choices_cur = FLUID_CHOICES.filter(func(p: Array) -> bool: return str(p[0]) != "nitrogen")
		_fluid_opt.clear()
		var want_f := str(spec.get("fluid", "fuel"))
		var sel_idx := 0
		for idx in _fluid_choices_cur.size():
			var pair: Array = _fluid_choices_cur[idx]
			_fluid_opt.add_item(str(pair[1]))
			if str(pair[0]) == want_f:
				sel_idx = idx
		_fluid_opt.select(sel_idx)

	var is_int := bool(spec.get("integer", false))
	var max_v := float(spec.get("max", 20.0))
	var spin_max := float(spec.get("spin_max", max_v))
	var def_v := float(spec.get("default", max_v))
	var step_v := 1.0 if is_int else (0.05 if max_v <= 2.0 else 0.5)
	_amt_label.text = "%s:" % str(spec.get("unit", "Amount"))
	_amt_slider.min_value = 0.0
	_amt_slider.max_value = max_v
	_amt_slider.step = step_v
	_amt_spin.min_value = 0.0
	_amt_spin.max_value = spin_max
	_amt_spin.step = 1.0 if is_int else 0.1
	_amt_slider.value = clampf(def_v, 0.0, max_v)
	_amt_spin.value = def_v
	_storage_syncing = false


func _apply_spawn_storage(node: Node) -> void:
	if node == null or not is_instance_valid(node) or _storage_spec.is_empty():
		return
	var mode := str(_storage_spec.get("mode", ""))
	var val := float(_amt_spin.value)
	match mode:
		"liquid":
			var cap := maxf(float(_storage_spec.get("max", 20.0)), 0.1)
			var amt := clampf(val, 0.0, cap)
			var fkey := "fuel"
			if _fluid_opt.selected >= 0 and _fluid_opt.selected < _fluid_choices_cur.size():
				fkey = str((_fluid_choices_cur[_fluid_opt.selected] as Array)[0])
			var liq := {}
			if fkey == "twostroke":
				liq = {"kind": "fuel", "amount": amt, "size": cap}
				if amt > 0.0:
					liq["mix"] = {"fuel": amt * 0.97, "oil": amt * 0.03}
			else:
				liq = {"kind": fkey, "amount": amt, "size": cap}
			node.set_meta(&"liquid", liq)
			_sync_spawned_liquid_deferred.call_deferred(node, liq)
		"part_tank":
			var cap2 := maxf(float(_storage_spec.get("max", 26.0)), 1.0)
			var amt2 := clampf(val, 0.0, cap2)
			var fkey2 := "fuel"
			if _fluid_opt.selected >= 0 and _fluid_opt.selected < _fluid_choices_cur.size():
				fkey2 = str((_fluid_choices_cur[_fluid_opt.selected] as Array)[0])
			var ap: Dictionary = (node.get_meta(&"as_part") as Dictionary).duplicate(true) if node.has_meta(&"as_part") else {}
			var el: Dictionary = (ap.get("engine_load", {}) as Dictionary).duplicate(true) if ap.get("engine_load") is Dictionary else {}
			el["fuel"] = amt2
			el["fuel_oil"] = amt2 * 0.03 if fkey2 == "twostroke" else 0.0
			el["fuel_diesel"] = amt2 if fkey2 == "diesel" else 0.0
			ap["engine_load"] = el
			node.set_meta(&"as_part", ap)
		"ammo_box":
			var rounds := clampi(roundi(val), 0, 999)
			node.set_meta(&"fa_rounds", rounds)
			_sync_spawned_ammo_deferred.call_deferred(node, true)
		"pellets":
			var pellets := clampi(roundi(val), 0, 999)
			node.set_meta(&"pellets", pellets)
		"weapon":
			var wkind := str(_storage_spec.get("weapon", ""))
			var cnt := maxi(roundi(val), 0)
			match wkind:
				"revolver":
					var rcnt := clampi(cnt, 0, 6)
					var ch: Array = [false, false, false, false, false, false]
					for idx in rcnt:
						ch[idx] = true
					node.set_meta(&"fa_chambers", ch)
					node.set_meta(&"fa_ammo", rcnt)
					_sync_spawned_ammo_deferred.call_deferred(node, false)
				"shotgun":
					node.set_meta(&"fa_ammo", clampi(cnt, 0, 2))
					_sync_spawned_ammo_deferred.call_deferred(node, false)
				"geppityu":
					node.set_meta(&"fa_mag", cnt > 0)
					node.set_meta(&"fa_ammo", clampi(cnt, 0, 999))
					_sync_spawned_ammo_deferred.call_deferred(node, false)
				"bbgun":
					node.set_meta(&"bb_loaded", cnt > 0)
				"exhaustbow":
					node.set_meta(&"bow_loaded", cnt > 0)


func _sync_spawned_liquid_deferred(node: Variant, liq: Dictionary) -> void:
	if not (node is Node) or not is_instance_valid(node) or not (node as Node).is_inside_tree():
		return
	var n := node as Node
	n.set_meta(&"liquid", liq)
	var scene := get_tree().current_scene
	var net := get_node_or_null(^"/root/Net")
	if scene and net and net.has_method("is_online") and bool(net.call("is_online")):
		var fl := scene.get_node_or_null(^"Fluids")
		if fl and fl.has_method("_amount_remote"):
			fl.rpc("_amount_remote", str(scene.get_path_to(n)), liq)


func _sync_spawned_ammo_deferred(node: Variant, is_box: bool) -> void:
	if not (node is Node) or not is_instance_valid(node) or not (node as Node).is_inside_tree():
		return
	var n := node as Node
	var scene := get_tree().current_scene
	if scene == null:
		return
	var fa := scene.get_node_or_null(^"Firearm")
	if fa == null:
		return
	if is_box and fa.has_method("_send_box"):
		fa.call("_send_box", n)
	elif not is_box and fa.has_method("_send_state"):
		fa.call("_send_state", n, true)


func _small_button(parent: Control, text: String, action: Callable) -> Button:
	return _make_action_btn(parent, text, action, false, 34)


func _build_preview(stack: Control) -> void:
	_vp_box = SubViewportContainer.new()
	_vp_box.stretch = true
	_vp_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vp_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_vp_box.gui_input.connect(_on_preview_input)
	stack.add_child(_vp_box)

	_vp = SubViewport.new()
	_vp.size = Vector2i(PREVIEW_SIZE)
	_vp.own_world_3d = true
	_vp.world_3d = World3D.new()
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_vp_box.add_child(_vp)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.065, 0.07, 0.088)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.68, 0.74)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	_vp.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -35, 0)
	sun.light_energy = 1.35
	_vp.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15, 145, 0)
	fill.light_energy = 0.55
	_vp.add_child(fill)

	_pivot = Node3D.new()
	_vp.add_child(_pivot)
	_holder = Node3D.new()
	_pivot.add_child(_holder)

	_cam = Camera3D.new()
	_cam.fov = 35.0
	_cam.current = true
	_vp.add_child(_cam)
	_cam.position = Vector3(0, 1, 3)

	_preview_icon = TextureRect.new()
	_preview_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_icon.visible = false
	stack.add_child(_preview_icon)

	_preview_note = Label.new()
	_preview_note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_preview_note.offset_top = -22
	_preview_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preview_note.modulate = Color(1, 1, 1, 0.5)
	_preview_note.add_theme_font_size_override("font_size", 11)
	_preview_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(_preview_note)


func _on_preview_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			if mb.pressed and mb.double_click:
				_spin = not _spin
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom = clampf(_zoom * 0.88, 0.25, 3.5)
			_place_camera()
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom = clampf(_zoom * 1.13, 0.25, 3.5)
			_place_camera()
			get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion and _dragging:
		var mm := e as InputEventMouseMotion
		_pivot.rotate_y(mm.relative.x * 0.01)
		_holder.rotation.x = clampf(_holder.rotation.x + mm.relative.y * 0.005, -1.25, 1.25)
		get_viewport().set_input_as_handled()


static func _matches_quick_group(s: Dictionary, tag: String) -> bool:
	if tag == "":
		return true
	var cat := str(s.get("category", "")).to_lower()
	var lbl := str(s.get("label", "")).to_lower()
	match tag:
		"vehicles":
			if cat.contains("part"):
				return false
			if cat.contains("vehicle") or lbl.begins_with("car0") or lbl.begins_with("bike") or lbl.begins_with("bus"):
				return true
			for w: String in ["bicycle", "trailer", "sled", "broom", "targonca"]:
				if lbl.contains(w):
					return true
			return false
		"parts":
			return cat.contains("part")
		"cans":
			return cat.contains("cans") or cat.contains("barrel") or lbl.contains("can") or lbl.contains("barrel") or lbl.contains("fuel") or lbl.contains("oil") or lbl == "bottle" or lbl == "bucket" or lbl == "beer"
		"weapons":
			return cat.contains("weapon")
		"food":
			return cat.contains("food")
		"care":
			return cat.contains("care")
		"decor":
			return cat.contains("light") or cat.contains("furniture") or cat.contains("troph") or cat.contains("valuab") or cat.contains("thing")
		"creatures":
			return cat.contains("creature") or cat.contains("npc") or cat.contains("animal")
	return true


func _refresh_spawnables() -> void:
	var t := _tools()
	if t == null or not t.has_method("all_spawnables"):
		_count_label.text = "Spawn catalog unavailable right now."
		return
	var list: Array = t.call("all_spawnables")
	if list.size() == _known_count:
		return
	_all = list
	_known_count = list.size()
	var cats := {}
	for s: Dictionary in _all:
		cats[str(s.get("category", ""))] = true
	var names := cats.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	var keep := _category.get_item_text(_category.selected) if _category.item_count > 0 and _category.selected >= 0 else "All categories"
	_category.clear()
	_category.add_item("All categories")
	for n: String in names:
		_category.add_item(n)
	for i in _category.item_count:
		if _category.get_item_text(i) == keep:
			_category.select(i)
	var icons: Variant = t.get("icons")
	if icons is Node and (icons as Node).has_signal(&"icon_ready") and not (icons as Node).is_connected(&"icon_ready", _on_icon_ready):
		(icons as Node).connect(&"icon_ready", _on_icon_ready)
	_fill()


func _fill() -> void:
	for c in _grid.get_children():
		c.queue_free()
	_cards_by_key.clear()
	_todo.clear()
	var words := _search.text.strip_edges().to_lower().split(" ", false)
	var cat := _category.get_item_text(_category.selected) if _category.selected >= 0 else "All categories"
	for s: Dictionary in _all:
		if cat != "All categories" and str(s.get("category", "")) != cat:
			continue
		if not _matches_quick_group(s, _quick_group):
			continue
		var text := ("%s %s %s" % [s.get("label", ""), s.get("category", ""), s.get("words", "")]).to_lower()
		var hit := true
		for w in words:
			hit = hit and text.contains(w)
		if hit:
			_todo.append(s)
	_todo.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("label", "")).naturalnocasecmp_to(str(b.get("label", ""))) < 0)
	var world_hint := "" if _in_world() else "  (enter a game world to unlock all ~300 pickupable items & creatures)"
	_count_label.text = "Showing %d / %d items%s" % [_todo.size(), _all.size(), world_hint]
	_grid_scroll.scroll_vertical = 0
	_fill_some()


func _fill_some() -> void:
	var until := Time.get_ticks_usec() + FILL_BUDGET_US
	var n := 0
	while n < _todo.size() and (n < 12 or Time.get_ticks_usec() < until):
		_add_card(_todo[n])
		n += 1
	_todo = _todo.slice(n)


func _card_style(state: String) -> StyleBoxFlat:
	if not _card_styles.has(state):
		match state:
			"hover":
				_card_styles[state] = _flat(Color(0.19, 0.2, 0.24), Color(1, 1, 1, 0.18), 8, 1, 5)
			"pressed":
				var tint := Color(0.08, 0.085, 0.1).lerp(_accent, 0.22)
				_card_styles[state] = _flat(tint, _accent, 8, 2, 5)
			_:
				_card_styles[state] = _flat(Color(0.125, 0.132, 0.158), Color(1, 1, 1, 0.06), 8, 1, 5)
	return _card_styles[state]


func _add_card(s: Dictionary) -> void:
	var b := Button.new()
	b.custom_minimum_size = CELL
	b.text = str(s.get("label", "?"))
	b.tooltip_text = "%s\n[%s]" % [s.get("label", "?"), s.get("category", "")]
	b.toggle_mode = true
	b.button_group = _card_group
	b.clip_text = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.expand_icon = true
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_stylebox_override("normal", _card_style("normal"))
	b.add_theme_stylebox_override("hover", _card_style("hover"))
	b.add_theme_stylebox_override("pressed", _card_style("pressed"))
	b.add_theme_stylebox_override("hover_pressed", _card_style("pressed"))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var t := _tools()
	var icons: Variant = t.get("icons") if t else null
	if icons is Node and (icons as Node).has_method("icon_for"):
		b.icon = (icons as Node).call("icon_for", s) as Texture2D
		var key := str((icons as Node).call("key_of", s))
		if not _cards_by_key.has(key):
			_cards_by_key[key] = []
		(_cards_by_key[key] as Array).append(b)
	b.pressed.connect(func() -> void: _select(s))
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.double_click and e.button_index == MOUSE_BUTTON_LEFT:
			_spawn(s))
	_grid.add_child(b)
	if not _selected.is_empty() and s == _selected:
		b.button_pressed = true


func _on_icon_ready(key: String, tex: Texture2D) -> void:
	for b in _cards_by_key.get(key, []):
		if is_instance_valid(b):
			(b as Button).icon = tex


func _select(s: Dictionary) -> void:
	var same_item: bool = (not _selected.is_empty()
		and str(_selected.get("label", "")) == str(s.get("label", ""))
		and str(_selected.get("category", "")) == str(s.get("category", "")))
	_selected = s
	_sel_name.text = str(s.get("label", "?"))
	_sel_cat.text = str(s.get("category", ""))
	_spawn_btn.disabled = false
	var preview_node := _show_preview(s)
	if not same_item:
		var spec := _detect_storage_spec(s, preview_node)
		_configure_storage_ui(spec)
	if preview_node and is_instance_valid(preview_node):
		if preview_node.is_inside_tree():
			preview_node.queue_free()
		else:
			preview_node.free()


func _spawn(s: Dictionary) -> void:
	if s.is_empty():
		return
	var t := _tools()
	if t == null or not t.has_method("spawn_thing"):
		_toast("Spawning is unavailable right now")
		return
	if not _in_world():
		_toast("Start or load a game world first!")
		return
	var n := int(_qty.value)
	for i in n:
		var node: Variant = t.call("spawn_thing", s.get("what"))
		if node is Node and is_instance_valid(node):
			_apply_spawn_storage(node as Node)
		if node is Node3D and is_instance_valid(node) and i > 0:
			(node as Node3D).global_position += Vector3(0, 0.9 * i, 0)
			if node is PhysicsBody3D or (node as Node).has_method("reset_physics_interpolation"):
				(node as Node3D).reset_physics_interpolation()
	var detail := _spawn_storage_summary()
	_toast("Spawned %s%s%s" % [("%d × " % n) if n > 1 else "", str(s.get("label", "?")), detail])


func _spawn_storage_summary() -> String:
	if _storage_spec.is_empty():
		return ""
	var mode := str(_storage_spec.get("mode", ""))
	var val := float(_amt_spin.value)
	if mode in ["liquid", "part_tank"]:
		var fname := _fluid_opt.get_item_text(_fluid_opt.selected) if _fluid_opt.selected >= 0 else "Liquid"
		return " (%.1f L %s)" % [val, fname]
	return " (%d %s)" % [roundi(val), str(_storage_spec.get("unit", "")).to_lower()]


func _show_preview(s: Dictionary) -> Node:
	for c in _holder.get_children():
		c.queue_free()
	_holder.rotation = Vector3.ZERO
	_pivot.rotation = Vector3(0, -0.55, 0)
	_zoom = 1.0
	var t := _tools()
	var icons: Variant = t.get("icons") if t else null
	var icon: Texture2D = (icons as Node).call("icon_for", s) as Texture2D if icons is Node and (icons as Node).has_method("icon_for") else null

	var node := _instantiate_preview_model(s.get("what"))
	var found: Array = []
	if node:
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			found.append([node, Transform3D.IDENTITY])
		_collect_meshes(node, Transform3D.IDENTITY, found)
		if found.is_empty() and node.has_method("_build"):
			node.process_mode = Node.PROCESS_MODE_DISABLED
			if node is RigidBody3D:
				(node as RigidBody3D).freeze = true
			_vp.add_child(node)
			_collect_meshes(node, Transform3D.IDENTITY, found)
			if found.is_empty():
				node.call("_build")
				_collect_meshes(node, Transform3D.IDENTITY, found)
			_vp.remove_child(node)
	var box := AABB()
	var first := true
	for pair: Array in found:
		var src := pair[0] as MeshInstance3D
		if src == null or src.mesh == null:
			continue
		var xf: Transform3D = pair[1]
		var mi := MeshInstance3D.new()
		mi.mesh = src.mesh
		mi.skeleton = NodePath("")
		mi.transform = xf
		mi.material_override = src.material_override
		mi.material_overlay = src.material_overlay
		for i in mini(src.get_surface_override_material_count(), mi.get_surface_override_material_count()):
			mi.set_surface_override_material(i, src.get_surface_override_material(i))
		_holder.add_child(mi)
		var b: AABB = xf * src.mesh.get_aabb()
		if b.size.length_squared() < 1e-08:
			continue
		box = b if first else box.merge(b)
		first = false

	if first:
		_vp_box.visible = false
		_preview_icon.texture = icon
		_preview_icon.visible = icon != null
		_preview_note.text = "No preview available" if icon == null else "2D icon preview"
		return node
	_vp_box.visible = true
	_preview_icon.visible = false
	_preview_note.text = "3D Preview  ·  %.2f × %.2f × %.2f m" % [box.size.x, box.size.y, box.size.z]
	_holder.position = -box.get_center()
	var r := maxf(box.size.length() * 0.5, 0.05)
	_base_dist = r / sin(deg_to_rad(_cam.fov * 0.5)) * 1.04
	_base_height = r * 0.42
	_place_camera()
	return node


func _place_camera() -> void:
	var d := _base_dist * _zoom
	_cam.near = maxf(d * 0.01, 0.005)
	_cam.far = d * 12.0 + 60.0
	_cam.look_at_from_position(Vector3(0, _base_height * _zoom, d), Vector3.ZERO)


func _instantiate_preview_model(what: Variant) -> Node:
	if what is Callable:
		var custom_node: Variant = (what as Callable).call()
		return custom_node as Node if custom_node is Node else null
	if what is Dictionary:
		var d := what as Dictionary
		var scene_path := str(d.get("scene", ""))
		var inner: Dictionary = d.get("data", {}) if d.get("data") is Dictionary else {}
		if scene_path.ends_with("car01_part.tscn") and ResourceLoader.exists("res://addons/tld_items/car01_parts.gd"):
			var parts_scr := load("res://addons/tld_items/car01_parts.gd") as GDScript
			if parts_scr:
				var holder := Node3D.new()
				parts_scr.call("add_models", holder, parts_scr.call("models_of", str(inner.get("type", ""))))
				return holder
		if scene_path == "" or not ResourceLoader.exists(scene_path):
			return null
		var ps := load(scene_path) as PackedScene
		if ps == null:
			return null
		var n := ps.instantiate()
		if n and n.has_method("setup"):
			n.call("setup", inner.duplicate(true))
		return n
	if what is PackedScene:
		var ps := what as PackedScene
		var p := ps.resource_path
		if (p.ends_with("car01_vehicle.tscn") or p.ends_with("car01e_vehicle.tscn") or p.ends_with("car01teszt_vehicle.tscn")) and ResourceLoader.exists(CAR01_STATIC_SCENE):
			var sps := load(CAR01_STATIC_SCENE) as PackedScene
			if sps:
				return sps.instantiate()
		var n := ps.instantiate()
		if n and "kind" in n and n.has_method("vehicle_info"):
			var info: Variant = n.call("vehicle_info", str(n.get("kind")))
			if info is Dictionary and ResourceLoader.exists(str((info as Dictionary).get("scene", ""))):
				var body_ps := load(str((info as Dictionary).get("scene", ""))) as PackedScene
				n.free()
				if body_ps:
					return body_ps.instantiate()
		return n
	if what is Callable:
		var c: Callable = what
		var obj := c.get_object()
		if not c.is_valid() or (obj != null and not is_instance_valid(obj)):
			return null
		return c.call() as Node
	return null


func _collect_meshes(n: Node, xf: Transform3D, out: Array) -> void:
	for c in n.get_children():
		var nm := str(c.name)
		if nm in ["PlusWheelToKeepAwake", "CarCanvas", "ReflectionProbe", "Canvas", "Trigger"]:
			continue
		var cxf := xf
		if c is Node3D:
			if not (c as Node3D).visible:
				continue
			cxf = xf * (c as Node3D).transform
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			out.append([c, cxf])
		if out.size() < 700:
			_collect_meshes(c, cxf, out)


# ==================================================================
# TAB 2 — VEHICLE, SUSPENSION, CUSTOM GEAR COUNT & GEARBOX TUNER
# ==================================================================

func _build_vehicle_page() -> Control:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 16)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	page.add_child(left)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	left.add_child(head)
	_target_label = Label.new()
	_target_label.add_theme_font_size_override("font_size", 18)
	_register_accent_label(_target_label)
	_target_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_target_label)
	_small_button(head, "Re-detect Vehicle", _detect_target).size_flags_horizontal = Control.SIZE_SHRINK_END

	_target_warn = Label.new()
	_target_warn.add_theme_color_override("font_color", Color(1.0, 0.75, 0.3))
	_target_warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(_target_warn)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(scroll)

	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 6)
	scroll.add_child(rows)

	var h1 := Label.new()
	h1.text = "Engine, Handling & Custom Suspension"
	h1.add_theme_color_override("font_color", Color(1, 1, 1, 0.78))
	h1.add_theme_font_size_override("font_size", 15)
	rows.add_child(h1)

	for def: Array in TUNE:
		_tune_row(rows, def)

	var sep := HSeparator.new()
	rows.add_child(sep)

	# Custom Forward Gear Count bar (1 to 10 forward speeds!)
	var gc_box := PanelContainer.new()
	_register_accent_sub_panel(gc_box)
	rows.add_child(gc_box)
	var gc_row := HBoxContainer.new()
	gc_row.add_theme_constant_override("separation", 8)
	gc_box.add_child(gc_row)
	var gc_lbl := Label.new()
	gc_lbl.text = "Forward Gear Count (1–10 speeds):"
	gc_lbl.add_theme_font_size_override("font_size", 14)
	gc_row.add_child(gc_lbl)

	var minus_btn := Button.new()
	minus_btn.text = " − "
	minus_btn.pressed.connect(func() -> void:
		if is_instance_valid(_target):
			_gear_count_spin.value = maxf(_gear_count_spin.value - 1.0, 1.0))
	gc_row.add_child(minus_btn)

	_gear_count_spin = SpinBox.new()
	_gear_count_spin.min_value = 1
	_gear_count_spin.max_value = 10
	_gear_count_spin.step = 1
	_gear_count_spin.value = 4
	_gear_count_spin.value_changed.connect(func(val: float) -> void:
		if _gear_count_syncing or not is_instance_valid(_target):
			return
		_set_vehicle_gear_count(_target, roundi(val)))
	gc_row.add_child(_gear_count_spin)

	var plus_btn := Button.new()
	plus_btn.text = " + "
	plus_btn.pressed.connect(func() -> void:
		if is_instance_valid(_target):
			_gear_count_spin.value = minf(_gear_count_spin.value + 1.0, 10.0))
	gc_row.add_child(plus_btn)

	_gear_count_stock_lbl = Label.new()
	_gear_count_stock_lbl.modulate = Color(1, 1, 1, 0.6)
	_gear_count_stock_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gear_count_stock_lbl.add_theme_font_size_override("font_size", 12)
	gc_row.add_child(_gear_count_stock_lbl)

	var stock_gc_btn := Button.new()
	stock_gc_btn.text = "Stock Count"
	stock_gc_btn.add_theme_font_size_override("font_size", 12)
	stock_gc_btn.pressed.connect(func() -> void:
		if is_instance_valid(_target):
			_set_vehicle_gear_count(_target, 0))
	gc_row.add_child(stock_gc_btn)

	var gear_head := HBoxContainer.new()
	rows.add_child(gear_head)
	var h2 := Label.new()
	h2.text = "Individual Transmission Gear Ratios"
	h2.add_theme_color_override("font_color", Color(1, 1, 1, 0.78))
	h2.add_theme_font_size_override("font_size", 15)
	h2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gear_head.add_child(h2)
	var reset_gears_btn := Button.new()
	reset_gears_btn.text = "Reset Ratios"
	reset_gears_btn.add_theme_font_size_override("font_size", 12)
	reset_gears_btn.pressed.connect(_reset_individual_gears)
	gear_head.add_child(reset_gears_btn)

	_gear_note = Label.new()
	_gear_note.modulate = Color(1, 1, 1, 0.55)
	_gear_note.add_theme_font_size_override("font_size", 12)
	_gear_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_gear_note)

	_gear_box_holder = VBoxContainer.new()
	_gear_box_holder.add_theme_constant_override("separation", 5)
	rows.add_child(_gear_box_holder)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 305
	right.add_theme_constant_override("separation", 8)
	page.add_child(right)

	var pl := Label.new()
	pl.text = "Quick Tuning Presets"
	pl.add_theme_font_size_override("font_size", 14)
	right.add_child(pl)
	_preset = OptionButton.new()
	for k: String in PRESETS:
		_preset.add_item(k)
	_preset.item_selected.connect(func(i: int) -> void: _apply_preset(_preset.get_item_text(i)))
	right.add_child(_preset)

	var act_row1 := HBoxContainer.new()
	act_row1.add_theme_constant_override("separation", 6)
	right.add_child(act_row1)
	_small_button(act_row1, "Reset to Stock", func() -> void: _apply_preset("Stock (1.0x)"))
	_small_button(act_row1, "Flip Upright", _flip_upright)

	_small_button(right, "Refill Fuel / Oil / Coolant & Cool Engine", func() -> void:
		if not is_instance_valid(_target):
			_toast("No vehicle selected")
			return
		_refill_fluids(_target, true)
		_toast("All fluids topped up & engine cooled!"))

	var brow_v := HBoxContainer.new()
	brow_v.add_theme_constant_override("separation", 8)
	right.add_child(brow_v)
	_small_button(brow_v, "Recharge Battery (100%)", func() -> void:
		if is_instance_valid(_target):
			_set_vehicle_battery_charge(_target, 1.0)
			_toast("Vehicle battery recharged to 100%")
			_update_readout())
	_fluids_toggle = CheckButton.new()
	_fluids_toggle.text = "Infinite Fluids & No Overheat"
	_fluids_toggle.toggled.connect(func(on: bool) -> void:
		if is_instance_valid(_target):
			_target.set_meta(&"tldmm_fluids", on)
			if on:
				_refill_fluids(_target, true))
	right.add_child(_fluids_toggle)

	var nos_box := PanelContainer.new()
	_nos_v_box = nos_box
	_register_accent_sub_panel(nos_box)
	right.add_child(nos_box)
	var nos_col := VBoxContainer.new()
	nos_col.add_theme_constant_override("separation", 4)
	nos_box.add_child(nos_col)
	var nos_hd := HBoxContainer.new()
	nos_col.add_child(nos_hd)
	var nos_hl := Label.new()
	nos_hl.text = "NOS Bottle Tune Dial"
	nos_hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nos_hl.add_theme_font_size_override("font_size", 13)
	nos_hd.add_child(nos_hl)
	_nos_dial_val_lbl = Label.new()
	_nos_dial_val_lbl.text = "60%"
	_nos_dial_val_lbl.add_theme_font_size_override("font_size", 13)
	nos_hd.add_child(_nos_dial_val_lbl)
	_nos_dial_slider = HSlider.new()
	_nos_dial_slider.min_value = 10.0
	_nos_dial_slider.max_value = 100.0
	_nos_dial_slider.step = 10.0
	_nos_dial_slider.value = 60.0
	_nos_dial_slider.value_changed.connect(func(val: float) -> void:
		_nos_dial_val_lbl.text = "%d%%" % roundi(val)
		if _nos_dial_syncing or not is_instance_valid(_target):
			return
		var d := clampf(snappedf(val / 100.0, 0.10), 0.10, 1.00)
		_set_vehicle_nos_dial(_target, d, false))
	nos_col.add_child(_nos_dial_slider)
	_small_button(nos_col, "Refill Attached NOS Bottles (Nitrogen 100%)", func() -> void:
		if is_instance_valid(_target):
			var cnt := _refill_vehicle_nos(_target)
			_toast("Refilled %d attached NOS bottle(s) with Nitrogen!" % cnt if cnt > 0 else "No NOS bottles attached to this vehicle (attach with G!)")
			_update_readout())

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",
		_flat(Color(0.05, 0.055, 0.065), Color(1, 1, 1, 0.09), 8, 1, 10))
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(panel)
	_readout = Label.new()
	_readout.add_theme_font_size_override("font_size", 13)
	_readout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_readout)

	var note := Label.new()
	note.text = "Adding gears automatically widens the H-pattern Shifter & Shifter Ball to fit every new gear!"
	note.modulate = Color(1, 1, 1, 0.48)
	note.add_theme_font_size_override("font_size", 12)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(note)
	return page


func _tune_row(parent: Control, def: Array) -> void:
	var key := str(def[0])
	var row := HBoxContainer.new()
	row.tooltip_text = str(def[5])
	parent.add_child(row)
	var l := Label.new()
	l.text = str(def[1])
	l.custom_minimum_size.x = 225
	l.tooltip_text = str(def[5])
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = float(def[2])
	s.max_value = float(def[3])
	s.step = float(def[4])
	s.value = 1.0
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.tooltip_text = str(def[5])
	row.add_child(s)
	var v := Label.new()
	v.custom_minimum_size.x = 56
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.text = "1.00×"
	row.add_child(v)
	var r := Button.new()
	r.text = "↺"
	r.flat = true
	r.tooltip_text = "Reset slider to 1.00×"
	r.focus_mode = Control.FOCUS_NONE
	r.pressed.connect(func() -> void: s.value = 1.0)
	row.add_child(r)
	_sliders[key] = s
	_value_labels[key] = v
	s.value_changed.connect(func(val: float) -> void:
		v.text = "%.2f×" % val
		if _syncing or not is_instance_valid(_target):
			return
		var m := _mult_of(_target)
		m[key] = val
		_apply_tuning(_target))


func _detect_target() -> void:
	var v := _find_vehicle()
	_target = v
	_syncing = true
	_gear_count_syncing = true
	if v == null:
		_target_label.text = "No vehicle — sit in a vehicle or look at one"
		_target_warn.text = ""
		for k: String in _sliders:
			(_sliders[k] as HSlider).value = 1.0
			(_sliders[k] as HSlider).editable = false
			(_value_labels[k] as Label).text = "1.00×"
		_gear_count_spin.editable = false
		_gear_count_stock_lbl.text = ""
		_fluids_toggle.disabled = true
		_rebuild_gear_rows(null)
	else:
		_target_label.text = "Active Vehicle: %s" % _pretty_name(v)
		var b := _base_of(v)
		var m := _mult_of(v)
		for k: String in _sliders:
			var val := float(m.get(k, 1.0))
			(_sliders[k] as HSlider).editable = true
			(_sliders[k] as HSlider).value = val
			(_value_labels[k] as Label).text = "%.2f×" % val
		var stock_cnt := int(b.get("stock_fwd_count", 4))
		var cur_layout := _vehicle_gear_layout(v)
		var cur_cnt := int(cur_layout.get("count", stock_cnt))
		_gear_count_spin.editable = true
		_gear_count_spin.value = float(cur_cnt)
		_gear_count_stock_lbl.text = "  (stock: %d-speed)" % stock_cnt
		_fluids_toggle.disabled = not ("fuel" in v)
		_fluids_toggle.set_pressed_no_signal(bool(v.get_meta(&"tldmm_fluids", false)))
		_target_warn.text = "Note: This vehicle is currently simulated by another multiplayer peer." \
			if bool(v.get("_remote")) else ""
		_rebuild_gear_rows(v)
	if is_instance_valid(_nos_v_box):
		_nos_v_box.visible = _modded_items_enabled
	_nos_dial_syncing = true
	if _nos_dial_slider:
		var nb := _nos_bottles_on_vehicle(v) if v != null else []
		_nos_dial_slider.editable = not nb.is_empty()
		var nd := _get_vehicle_nos_dial(v) if v != null else 0.60
		_nos_dial_slider.value = roundf(nd * 100.0)
		if _nos_dial_val_lbl:
			_nos_dial_val_lbl.text = "%d%%" % roundi(nd * 100.0)
	_nos_dial_syncing = false
	_gear_count_syncing = false
	_syncing = false


func _set_vehicle_gear_count(v: Node, new_count: int) -> void:
	if not is_instance_valid(v):
		return
	var b := _base_of(v)
	var stock_gears: Array = b.get("stock_gears", [])
	var stock_fwd: int = int(b.get("stock_fwd_count", 4))
	var target_cnt := stock_fwd if new_count <= 0 else clampi(new_count, 1, 10)

	if new_count <= 0 or target_cnt == stock_fwd:
		v.remove_meta(META_GEAR_COUNT)
		v.remove_meta(META_CUSTOM_RATIOS)
		b["gears"] = stock_gears.duplicate(true)
		b["overdrive_boost"] = 1.0
	else:
		v.set_meta(META_GEAR_COUNT, target_cnt)
		var r_first := float(b.get("stock_r1", 3.80))
		var r_stock_top := float(b.get("stock_rtop", 1.00))
		var extra_od := maxf(float(target_cnt - stock_fwd), 0.0)
		var r_end := r_stock_top * pow(0.88, minf(extra_od, 3.5)) if extra_od > 0.0 else r_stock_top
		var gen_fwd: Array = []
		for i in target_cnt:
			var t := float(i) / float(maxi(target_cnt - 1, 1)) if target_cnt > 1 else 1.0
			var ri := r_end if target_cnt == 1 else (r_first * pow(r_end / maxf(r_first, 0.05), t))
			gen_fwd.append(snappedf(ri, 0.001))
		v.set_meta(META_CUSTOM_RATIOS, gen_fwd)
		b["overdrive_boost"] = clampf(r_stock_top / maxf(r_end, 0.1), 1.0, 2.2)

		# Rebuild b["gears"] preserving Reverse & Neutral entries + existing 3D stick paths where available
		var rebuilt: Array = []
		var old_fwd_entries: Array = []
		for entry: Variant in stock_gears:
			if entry is Array and (entry as Array).size() > 0:
				var er := float((entry as Array)[0])
				if er <= 0.0:
					rebuilt.append((entry as Array).duplicate(true))
				else:
					old_fwd_entries.append(entry)
		for i in target_cnt:
			if i < old_fwd_entries.size():
				var cp: Array = (old_fwd_entries[i] as Array).duplicate(true)
				cp[0] = gen_fwd[i]
				rebuilt.append(cp)
			else:
				rebuilt.append([gen_fwd[i], "", ""])
		b["gears"] = rebuilt

	_gear_mult_of(v).clear()
	if v.has_meta(META_MANUAL_GEAR):
		var cg := int(v.get_meta(META_MANUAL_GEAR))
		if cg > target_cnt:
			v.set_meta(META_MANUAL_GEAR, target_cnt)
	_apply_tuning(v)
	_detect_target()
	_rebuild_manual_quick_buttons()
	var lay := _vehicle_gear_layout(v)
	_shifter_widget.configure_gears(int(lay.get("count", target_cnt)), bool(lay.get("has_reverse", true)), _get_manual_gear(v), true)
	_layout_hud_widgets()


func _rebuild_gear_rows(v: Node) -> void:
	for c in _gear_box_holder.get_children():
		c.queue_free()
	if v == null:
		_gear_note.text = "Select a vehicle to view and edit its gear count and individual gear ratios."
		return
	var b := _base_of(v)
	var stock_gears: Array = b.get("gears", [])
	if stock_gears.is_empty():
		_gear_note.text = "Adjust Forward Gear Count above or Final Drive."
		return
	_gear_note.text = "Tune each gear's ratio below (higher = stronger pull & quicker revs; lower = taller top speed in that gear)."
	var gmult: Dictionary = _gear_mult_of(v)
	var fwd_num := 0
	for idx in stock_gears.size():
		var entry: Variant = stock_gears[idx]
		if not (entry is Array) or (entry as Array).is_empty():
			continue
		var stock_r := float((entry as Array)[0])
		if is_zero_approx(stock_r):
			continue
		var label_txt := ""
		if stock_r < 0.0:
			label_txt = "Reverse"
		else:
			fwd_num += 1
			label_txt = "Gear %d" % fwd_num
		var mult := float(gmult.get(idx, 1.0))
		var row := HBoxContainer.new()
		_gear_box_holder.add_child(row)
		var l := Label.new()
		l.text = "%s (base %.2f)" % [label_txt, absf(stock_r)]
		l.custom_minimum_size.x = 185
		row.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.35
		s.max_value = 3.0
		s.step = 0.02
		s.value = mult
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(s)
		var val_lbl := Label.new()
		val_lbl.custom_minimum_size.x = 95
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.text = "%.2f (%.2f×)" % [absf(stock_r) * mult, mult]
		row.add_child(val_lbl)
		var rst := Button.new()
		rst.text = "↺"
		rst.flat = true
		rst.focus_mode = Control.FOCUS_NONE
		rst.pressed.connect(func() -> void: s.value = 1.0)
		row.add_child(rst)
		var gear_index := idx
		var sr := stock_r
		s.value_changed.connect(func(new_m: float) -> void:
			val_lbl.text = "%.2f (%.2f×)" % [absf(sr) * new_m, new_m]
			if not is_instance_valid(_target):
				return
			_gear_mult_of(_target)[gear_index] = new_m
			_apply_tuning(_target))


func _reset_individual_gears() -> void:
	if not is_instance_valid(_target):
		return
	_gear_mult_of(_target).clear()
	_apply_tuning(_target)
	_rebuild_gear_rows(_target)
	_toast("Individual gear ratios reset")


func _pretty_name(v: Node) -> String:
	var n := str(v.name)
	var p := v.scene_file_path.get_file().get_basename()
	return n if p == "" or n.to_lower().contains(p.to_lower()) else "%s (%s)" % [n, p]


func _find_vehicle() -> Node:
	var player := _find_player()
	if player:
		var seat: Variant = player.get("seat")
		if seat is Object and is_instance_valid(seat):
			var sv: Variant = (seat as Object).get("vehicle")
			if sv is Node and is_instance_valid(sv):
				return sv as Node
		for v in get_tree().get_nodes_in_group(&"vehicle"):
			if v.has_method("seat_of") and int(v.call("seat_of", player)) >= 0:
				return v
	var t := _tools()
	if t and t.has_method("aim"):
		var hit: Dictionary = t.call("aim")
		if not hit.is_empty():
			var col: Variant = hit.get("collider")
			for v in get_tree().get_nodes_in_group(&"vehicle"):
				if v == col or v.get("ghost") == col or v.get("cargo") == col:
					return v
			var n := col as Node if col is Node else null
			while n:
				if n.is_in_group(&"vehicle"):
					return n
				n = n.get_parent()
	return null


func _base_of(v: Node) -> Dictionary:
	if v.has_meta(META_BASE):
		return v.get_meta(META_BASE) as Dictionary
	var b := {"overdrive_boost": 1.0}
	for k: String in ALL_VEHICLE_NUM_FIELDS:
		if k in v:
			b[k] = float(v.get(k))
	var works: Variant = v.get("works") if "works" in v else null
	var has_works_gears := false
	if works is Node and is_instance_valid(works) and "base" in (works as Node):
		var wb: Variant = (works as Node).get("base")
		if wb is Dictionary and not (wb as Dictionary).is_empty():
			var dup := (wb as Dictionary).duplicate(true)
			(works as Node).set("base", dup)
			b["diff"] = float(dup.get("diff", 4.0))
			if dup.has("gears") and dup.get("gears") is Array and not (dup.get("gears") as Array).is_empty():
				var sg := (dup.get("gears") as Array).duplicate(true)
				b["gears"] = sg
				b["stock_gears"] = sg.duplicate(true)
				has_works_gears = true
	if not has_works_gears:
		# Synthesize editable 4-speed + Reverse table for Car01 / generic single-ratio vehicles
		var synth: Array = [[-CAR01_DEFAULT_REV, "", ""], [0.0, "", ""]]
		for r: float in CAR01_DEFAULT_RATIOS:
			synth.append([r, "", ""])
		b["diff"] = CAR01_DEFAULT_DIFF
		b["gears"] = synth
		b["stock_gears"] = synth.duplicate(true)

	var fwd_list: Array = []
	for entry: Variant in (b.get("stock_gears", []) as Array):
		if entry is Array and (entry as Array).size() > 0 and float((entry as Array)[0]) > 0.0:
			fwd_list.append(float((entry as Array)[0]))
	b["stock_fwd_count"] = maxi(fwd_list.size(), 1)
	b["stock_r1"] = float(fwd_list[0]) if not fwd_list.is_empty() else 3.80
	b["stock_rtop"] = float(fwd_list[fwd_list.size() - 1]) if not fwd_list.is_empty() else 1.00
	v.set_meta(META_BASE, b)
	return b


func _mult_of(v: Node) -> Dictionary:
	if not v.has_meta(META_MULT):
		var m := {}
		for def: Array in TUNE:
			m[str(def[0])] = 1.0
		v.set_meta(META_MULT, m)
	return v.get_meta(META_MULT) as Dictionary


func _gear_mult_of(v: Node) -> Dictionary:
	if not v.has_meta(META_GEAR_MULT):
		v.set_meta(META_GEAR_MULT, {})
	return v.get_meta(META_GEAR_MULT) as Dictionary


func _ensure_tuned_baseline(v: Node) -> Dictionary:
	if not v.has_meta(META_APPLIED):
		_apply_tuning(v)
	return v.get_meta(META_APPLIED) as Dictionary


func _apply_tuning(v: Node) -> void:
	if not is_instance_valid(v):
		return
	var b := _base_of(v)
	var m := _mult_of(v)
	var gmult := _gear_mult_of(v)
	var power := float(m.get("power", 1.0))
	var gear := maxf(float(m.get("gear", 1.0)), 0.05)
	var speed := float(m.get("speed", 1.0)) * float(b.get("overdrive_boost", 1.0))

	var first_gear_m := 1.0
	var base_gears: Array = b.get("gears", [])
	var new_gears: Array = base_gears.duplicate(true)
	var custom_fwd: Array = []
	var custom_rev := CAR01_DEFAULT_REV
	var saw_first := false
	for idx in new_gears.size():
		if new_gears[idx] is Array and (new_gears[idx] as Array).size() > 0:
			var sr := float((base_gears[idx] as Array)[0])
			var gm := float(gmult.get(idx, 1.0))
			var val_r := sr * gm
			(new_gears[idx] as Array)[0] = val_r
			if sr < 0.0:
				custom_rev = absf(val_r)
			elif sr > 0.0:
				custom_fwd.append(val_r)
				if not saw_first:
					saw_first = true
					first_gear_m = gm
	if not custom_fwd.is_empty():
		v.set_meta(META_CUSTOM_RATIOS, custom_fwd)
		v.set_meta(&"tldmm_custom_rev", custom_rev)

	var works: Variant = v.get("works") if "works" in v else null
	if works is Node and is_instance_valid(works) and b.has("gears"):
		var wb: Variant = (works as Node).get("base")
		if wb is Dictionary:
			var wbd := wb as Dictionary
			if b.has("diff"):
				wbd["diff"] = float(b.get("diff", 4.0)) * gear
			wbd["gears"] = new_gears

	var out := {}
	if b.has("_base_force"):
		out["_base_force"] = float(b.get("_base_force", 0.0)) * power * gear * first_gear_m
	if b.has("_base_power"):
		out["_base_power"] = float(b.get("_base_power", 0.0)) * power
	if b.has("engine_force"):
		out["engine_force"] = float(b.get("engine_force", 0.0)) * power * gear * first_gear_m
	if b.has("engine_power"):
		out["engine_power"] = float(b.get("engine_power", 0.0)) * power
	if b.has("top_speed"):
		out["top_speed"] = maxf(float(b.get("top_speed", 30.0)) * speed / gear, 1.0)
	if b.has("max_speed"):
		out["max_speed"] = float(b.get("max_speed", 0.0)) * speed / gear
	if b.has("reverse_power"):
		out["reverse_power"] = float(b.get("reverse_power", 0.6)) * float(m.get("reverse", 1.0))
	if b.has("brake_force"):
		out["brake_force"] = float(b.get("brake_force", 9000.0)) * float(m.get("brakes", 1.0))
	if b.has("grip"):
		out["grip"] = float(b.get("grip", 1.15)) * float(m.get("grip", 1.0))
	if b.has("side_grip"):
		out["side_grip"] = float(b.get("side_grip", 1.0)) * float(m.get("side_grip", 1.0))
	if b.has("spring"):
		out["spring"] = float(b.get("spring", 20000.0)) * float(m.get("spring", 1.0))
	if b.has("damping"):
		out["damping"] = float(b.get("damping", 2000.0)) * float(m.get("damping", 1.0))
	if b.has("suspension_length"):
		out["suspension_length"] = float(b.get("suspension_length", 0.3)) * float(m.get("travel", 1.0))
	if b.has("max_steer"):
		out["max_steer"] = float(b.get("max_steer", 0.6)) * float(m.get("steer", 1.0))
	if b.has("base_mass"):
		out["base_mass"] = float(b.get("base_mass", 900.0)) * float(m.get("weight", 1.0))

	for k: String in out:
		if k in v:
			v.set(k, out[k])

	var prev: Dictionary = v.get_meta(META_APPLIED, {}) as Dictionary
	var prev_w := float(prev.get("weight", 1.0))
	var cur_w := float(m.get("weight", 1.0))
	if v is RigidBody3D and not is_equal_approx(prev_w, cur_w):
		(v as RigidBody3D).mass = maxf((v as RigidBody3D).mass / maxf(prev_w, 0.05) * cur_w, 1.0)
	out["weight"] = cur_w
	v.set_meta(META_APPLIED, out)
	if v.has_meta(META_MANUAL_ACTIVE):
		v.remove_meta(META_MANUAL_ACTIVE)
	if v is RigidBody3D:
		(v as RigidBody3D).sleeping = false


func _apply_preset(name_: String) -> void:
	if not is_instance_valid(_target):
		_toast("No vehicle selected")
		return
	var p: Dictionary = PRESETS.get(name_, {})
	var m := _mult_of(_target)
	for def: Array in TUNE:
		var k := str(def[0])
		m[k] = float(p.get(k, 1.0))
	if name_.begins_with("Stock"):
		_set_vehicle_gear_count(_target, 0)
	_apply_tuning(_target)
	_detect_target()
	_toast("Applied preset: %s" % name_)


func _refill_fluids(v: Node, cool_down: bool) -> void:
	if not is_instance_valid(v):
		return
	if v.has_meta(&"engine_drowned"):
		v.remove_meta(&"engine_drowned")
	if "tank_water" in v:
		v.set("tank_water", 0.0)
	if "fuel" in v:
		var cap := 30.0
		if "fuel_cap" in v:
			cap = maxf(float(v.get("fuel_cap")), 1.0)
		elif v.get_script() != null:
			cap = float((v.get_script() as Script).get_script_constant_map().get("FUEL_CAP", 30.0))
		v.set("fuel", cap)
		var is_2s := v.has_method("two_stroke") and bool(v.call("two_stroke"))
		var is_diesel := (v.has_method("diesel_engine") and bool(v.call("diesel_engine"))) or bool(v.get("_burns_diesel"))
		if "fuel_oil" in v:
			v.set("fuel_oil", cap * 0.03 if is_2s else 0.0)
		if "fuel_diesel" in v:
			v.set("fuel_diesel", cap if is_diesel else 0.0)
		if "tank_diesel" in v:
			v.set("tank_diesel", cap if is_diesel else 0.0)
	if "oil" in v and "oil_cap" in v:
		var ocap := float(v.get("oil_cap"))
		if ocap > 0.0:
			v.set("oil", ocap)
	if "coolant" in v and "coolant_cap" in v:
		var ccap := float(v.get("coolant_cap"))
		if ccap > 0.0:
			v.set("coolant", ccap)
	if cool_down and "engine_temp" in v:
		v.set("engine_temp", 65.0)
	if cool_down and "boiling" in v:
		v.set("boiling", 0.0)


func _watch_vehicles() -> void:
	var player := _find_player()
	var driven := _driven_vehicle_of(player)
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(v):
			continue
		if v.has_meta(META_ORIG_ACTIONS) and (not _manual_shift or v != driven):
			_restore_vehicle_auto_drive(v)
		if v.has_meta(META_APPLIED) and not bool(v.get_meta(&"tldmm_nos_boosting", false)):
			var expected: Dictionary = (v.get_meta(META_MANUAL_ACTIVE) if v.has_meta(META_MANUAL_ACTIVE) else v.get_meta(META_APPLIED)) as Dictionary
			var watch_keys: Array = ["_base_force", "_base_power", "max_speed"] if "_base_force" in v \
				else ["engine_force", "max_speed", "reverse_power", "top_speed"]
			var changed := false
			for k: String in watch_keys:
				if k in v and expected.has(k) and not is_equal_approx(float(v.get(k)), float(expected.get(k, 0.0))):
					changed = true
					break
			if changed:
				var b := _base_of(v)
				for k: String in ["_base_force", "_base_power", "engine_force", "engine_power", "max_speed", "top_speed", "reverse_power"]:
					if k in v:
						b[k] = float(v.get(k))
				_apply_tuning(v)
		if bool(v.get_meta(&"tldmm_fluids", false)):
			_refill_fluids(v, "engine_temp" in v and float(v.get("engine_temp")) > 92.0)
	for nb in get_tree().get_nodes_in_group(&"tldmm_nos_bottle"):
		if is_instance_valid(nb):
			_refresh_nos_bottle_visuals(nb)


func _flip_upright() -> void:
	if not is_instance_valid(_target) or not (_target is Node3D):
		_toast("No vehicle selected")
		return
	var v := _target as Node3D
	var fwd := -v.global_basis.z
	fwd.y = 0.0
	if fwd.length() < 0.1:
		fwd = Vector3.FORWARD
	v.global_transform = Transform3D(Basis.looking_at(fwd.normalized(), Vector3.UP), v.global_position + Vector3.UP * 1.5)
	if v is RigidBody3D:
		(v as RigidBody3D).linear_velocity = Vector3.ZERO
		(v as RigidBody3D).angular_velocity = Vector3.ZERO
	v.reset_physics_interpolation()
	_toast("Vehicle flipped upright")


func _update_readout() -> void:
	if not is_instance_valid(_target):
		_readout.text = "Sit in a vehicle (or look at one and click Re-detect Vehicle) to see live telemetry."
		return
	var v := _target
	var lines: Array[String] = []
	if v is RigidBody3D:
		lines.append("Speed: %d km/h" % roundi((v as RigidBody3D).linear_velocity.length() * 3.6))
		lines.append("Mass: %d kg" % roundi((v as RigidBody3D).mass))
	var lay := _vehicle_gear_layout(v)
	lines.append("Gearbox: %d-Speed%s" % [int(lay.get("count", 4)), " + R" if bool(lay.get("has_reverse", true)) else ""])
	if "gear" in v and "rpm" in v:
		var g := int(v.get("gear"))
		lines.append("Active Gear: %s   ·   RPM: %d" % [_gear_text(g), roundi(float(v.get("rpm")))])
	if "_base_force" in v and float(v.get("_base_force")) > 0.0:
		lines.append("Base pull: %d N (live %d N)" % [roundi(float(v.get("_base_force"))), roundi(float(v.get("engine_force")))])
	elif "engine_force" in v:
		lines.append("Engine pull: %d N" % roundi(float(v.get("engine_force"))))
	if "engine_power" in v and float(v.get("engine_power")) > 0.0:
		var kw := float(v.get("engine_power")) / 1000.0
		lines.append("Power: %.1f kW (%d hp)" % [kw, roundi(kw * 1.341)])
	if "max_speed" in v and float(v.get("max_speed")) > 0.0:
		lines.append("Top speed: %d km/h" % roundi(float(v.get("max_speed")) * 3.6))
	elif "top_speed" in v:
		lines.append("Top speed: %d km/h" % roundi(float(v.get("top_speed")) * 3.6))
	if "spring" in v:
		lines.append("Spring: %d   ·   Damping: %d" % [roundi(float(v.get("spring"))), roundi(float(v.get("damping")))])
	if "suspension_length" in v:
		lines.append("Suspension travel: %.2f m" % float(v.get("suspension_length")))
	if "fuel" in v:
		lines.append("Fuel: %.1f L" % maxf(float(v.get("fuel")), 0.0))
	if "oil" in v and float(v.get("oil")) >= 0.0:
		lines.append("Oil: %.1f L   ·   Coolant: %.1f L" % [
			maxf(float(v.get("oil")), 0.0),
			maxf(float(v.get("coolant")) if "coolant" in v else 0.0, 0.0)])
	if "engine_temp" in v:
		lines.append("Engine temp: %d °C (%s)" % [
			roundi(float(v.get("engine_temp"))),
			"running" if bool(v.get("engine_on")) else "off"])
	var bat_node := v.get_node_or_null(^"Battery")
	if bat_node != null:
		if bool(bat_node.get("mounted")):
			var bpct := roundi(_get_battery_charge(bat_node) * 100.0)
			var bstate := "Charging (alternator)" if bool(v.get("engine_on")) else ("DEAD" if bpct <= 1 else "OK")
			lines.append("Battery: %d %% (%s)" % [bpct, bstate])
		else:
			lines.append("Battery: NOT MOUNTED")
	if _modded_items_enabled:
		var nbs := _nos_bottles_on_vehicle(v)
		if not nbs.is_empty():
			var ntot := 0.0
			var ncap := 0.0
			var nact := 0
			for nb in nbs:
				var nl := _nos_bottle_nitrogen(nb)
				var nc := _nos_bottle_cap(nb)
				ntot += nl
				ncap += nc
				if nl > 0.01:
					nact += 1
			var ndial := _get_vehicle_nos_dial(v)
			var stats := _nos_calc_stats(ndial, nact)
			lines.append("NOS (%d bottle%s): %.1f / %.1f L  ·  Dial %d%% (+%d%% thrust)" % [
				nbs.size(), "s" if nbs.size() != 1 else "", ntot, ncap, roundi(ndial * 100.0), roundi(float(stats["boost_k"]) * 100.0)])
	_readout.text = "\n".join(lines)


# ==================================================================
# TAB 3 — MANUAL SHIFTER BALL UI & REALISTIC KEY IGNITION
# ==================================================================

func _build_manual_page() -> Control:
	var page := HBoxContainer.new()
	page.clip_contents = true
	page.add_theme_constant_override("separation", 14)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.15
	left_col.add_theme_constant_override("separation", 10)
	page.add_child(left_col)

	var left := _make_section_panel(left_col,
		"Enhanced Manual Shifting (Mouse H-Pattern)",
		"The game's Settings -> Controls -> Gears offers basic button shifting. Enable Enhanced Manual Shifting here to lock look with a hotkey and physically guide the H-Pattern Shifter Ball with your mouse (supports 1–10 gears!).")

	_manual_check = _make_toggle_card(left,
		"Enable Enhanced Manual Shifting",
		"Hold shift key + move mouse through H-pattern gates (disables conflicting auto-stalls).",
		func(on: bool) -> void:
			_manual_shift = on
			if on and not _no_auto_start:
				_no_auto_start = true
				if _no_autostart_check:
					_no_autostart_check.set_pressed_no_signal(true)
			if not on:
				if _shift_gate_open:
					_close_shift_gate()
				for v in get_tree().get_nodes_in_group(&"vehicle"):
					if is_instance_valid(v):
						_restore_vehicle_auto_drive(v)
			_save_config()
			_refresh_manual_tab()
			_toast("Enhanced Manual Shifting ON — hold %s & move mouse to shift!" % _bind_name() if on else "Enhanced Manual Shifting OFF"))

	_no_autostart_check = _make_toggle_card(left,
		"Disable W/S Auto-Start",
		"Gas/brake won't crank the engine. Tap [I] for battery ON/OFF, hold [I] to start.",
		func(on: bool) -> void:
			_no_auto_start = on
			_save_config()
			_toast("W/S Auto-Start disabled — use I for ignition & starter!" if on else "Vanilla W/S Auto-Start restored"))

	_hud_check = _make_toggle_card(left,
		"Show Driving Status HUD",
		"Display your selected gear, engine/ignition state, RPM & speed overlay.",
		func(on: bool) -> void:
			_show_shift_hud = on
			_save_config())

	_always_shifter_check = _make_toggle_card(left,
		"Keep Shifter Ball Visible While Driving",
		"Show the H-Pattern shifter even when you aren't holding the shift key.",
		func(on: bool) -> void:
			_shifter_always_show = on
			_save_config())

	var bind_box := PanelContainer.new()
	_register_accent_sub_panel(bind_box)
	left.add_child(bind_box)
	var bind_col := VBoxContainer.new()
	bind_col.add_theme_constant_override("separation", 8)
	bind_box.add_child(bind_col)
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	bind_col.add_child(brow)
	_rebind_btn = _make_action_btn(brow, "", func() -> void:
		_rebind_target = "" if _rebind_target == "shift" else "shift"
		_refresh_all_bind_buttons(), false, 34)
	var def_btn := _make_action_btn(brow, "Reset Key", func() -> void:
		_rebind_target = ""
		_shift_bind_kind = "key"
		_shift_bind_code = KEY_ALT
		_save_config()
		_refresh_all_bind_buttons()
		_toast("Shifter hotkey reset to Left Alt"), false, 34)
	def_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	def_btn.custom_minimum_size.x = 110

	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	bind_col.add_child(srow)
	var sl := Label.new()
	sl.text = "Mouse Sensitivity:"
	sl.add_theme_font_size_override("font_size", 12)
	srow.add_child(sl)
	_sens_slider = HSlider.new()
	_sens_slider.min_value = 0.35
	_sens_slider.max_value = 2.2
	_sens_slider.step = 0.05
	_sens_slider.value = _shifter_sens
	_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sens_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	srow.add_child(_sens_slider)
	_sens_val_lbl = Label.new()
	_sens_val_lbl.custom_minimum_size.x = 46
	_sens_val_lbl.text = "%.2f×" % _shifter_sens
	srow.add_child(_sens_val_lbl)
	_sens_slider.value_changed.connect(func(v: float) -> void:
		_shifter_sens = v
		_sens_val_lbl.text = "%.2f×" % v
		_save_config())

	_make_action_btn(left, "Open Interactive HUD Editor (Move, Resize & Style)", _enter_hud_editor, true, 36)

	# Right card: Live Gearbox & Ignition Monitor
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 0.85
	page.add_child(right_col)

	var right := _make_section_panel(right_col,
		"Live Gearbox & Ignition Status",
		"Real-time overview of your vehicle's mode, gear ratios, and quick shift buttons.")

	_manual_status_lbl = Label.new()
	_manual_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_manual_status_lbl.add_theme_font_size_override("font_size", 13)
	right.add_child(_manual_status_lbl)

	right.add_child(HSeparator.new())

	var qh := Label.new()
	qh.text = "Quick Shift (Current Vehicle):"
	qh.modulate = Color(1, 1, 1, 0.72)
	qh.add_theme_font_size_override("font_size", 13)
	right.add_child(qh)

	_manual_test_gears = HFlowContainer.new()
	_manual_test_gears.add_theme_constant_override("h_separation", 6)
	_manual_test_gears.add_theme_constant_override("v_separation", 6)
	right.add_child(_manual_test_gears)

	var ign_help := Label.new()
	ign_help.text = "Tip: Open Vehicle & Gears -> Forward Gear Count to build 5–10 speed transmissions. Enhanced Shifter widens the ball & H-gate automatically!"
	ign_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ign_help.modulate = Color(1, 1, 1, 0.56)
	ign_help.add_theme_font_size_override("font_size", 12)
	right.add_child(ign_help)

	return page


func _refresh_manual_tab() -> void:
	if _manual_check:
		_set_pill_state(_manual_check, _manual_shift)
	if _no_autostart_check:
		_set_pill_state(_no_autostart_check, _no_auto_start)
	if _hud_check:
		_set_pill_state(_hud_check, _show_shift_hud)
	if _always_shifter_check:
		_set_pill_state(_always_shifter_check, _shifter_always_show)
	if _sens_slider:
		_sens_slider.set_value_no_signal(_shifter_sens)
	if _sens_val_lbl:
		_sens_val_lbl.text = "%.2f×" % _shifter_sens
	if _rebind_btn:
		if _rebind_target == "shift":
			_rebind_btn.text = "Press any key or mouse button... (Esc to cancel)"
			_rebind_btn.add_theme_color_override("font_color", _accent)
		else:
			_rebind_btn.text = "Shifter Hold Button:  %s   (click to change)" % _bind_name()
			_rebind_btn.remove_theme_color_override("font_color")
	_rebuild_manual_quick_buttons()
	_update_manual_tab_live()


func _rebuild_manual_quick_buttons() -> void:
	if _manual_test_gears == null:
		return
	for c in _manual_test_gears.get_children():
		c.queue_free()
	var v := _driven_vehicle_of(_find_player())
	if v == null:
		v = _find_vehicle()
	if v == null:
		return
	var layout := _vehicle_gear_layout(v)
	var gears: Array = []
	if bool(layout.get("has_reverse", true)):
		gears.append(-1)
	gears.append(0)
	var fwd_cnt := int(layout.get("count", 4))
	for g in range(1, fwd_cnt + 1):
		gears.append(g)
	for g: int in gears:
		var b := Button.new()
		b.text = " %s " % _gear_text(g)
		b.custom_minimum_size = Vector2(42, 32)
		var target_v := v
		var gear_num := g
		b.pressed.connect(func() -> void:
			if is_instance_valid(target_v):
				_set_manual_gear(target_v, gear_num, true)
				_update_manual_tab_live())
		_manual_test_gears.add_child(b)


func _update_manual_tab_live() -> void:
	if _manual_status_lbl == null:
		return
	var v := _driven_vehicle_of(_find_player())
	if v == null:
		v = _find_vehicle()
	if v == null:
		_manual_status_lbl.text = "Not currently in a vehicle.\nSit in any car, truck, bus, or bike to view its gearbox layout and ignition state."
		return
	var layout := _vehicle_gear_layout(v)
	var cur_g := _get_manual_gear(v)
	var ign := bool(v.get("ignition")) if "ignition" in v else true
	var eng := bool(v.get("engine_on")) if "engine_on" in v else true
	var crk := bool(v.get("starter")) if "starter" in v else false
	var state_str := "RUNNING" if eng else ("CRANKING STARTER..." if crk else ("BATTERY ON (Engine Off)" if ign else "OFF (Battery Off)"))
	var ratios: Array = layout.get("ratios", [])
	var r_strs: PackedStringArray = []
	for i in ratios.size():
		r_strs.append("G%d: %.2f" % [i + 1, float(ratios[i])])
	var game_hand := ("by_hand" in v) and bool(v.get("by_hand"))
	var mode_str := "ENHANCED MANUAL (Mouse Ball UI)" if _manual_shift else ("GAME BUTTON CLUTCH" if game_hand else "AUTOMATIC")
	_manual_status_lbl.text = "Vehicle: %s\nShift Mode: %s\nGearbox: %d-Speed%s\nSelected Gear: %s\nIgnition: %s\nForward Ratios: %s" % [
		_pretty_name(v),
		mode_str,
		int(layout.get("count", 4)),
		" + Reverse" if bool(layout.get("has_reverse", true)) else "",
		_gear_text(cur_g),
		state_str,
		", ".join(r_strs)
	]


func _bind_name() -> String:
	return _format_bind(_shift_bind_kind, _shift_bind_code)


static func _matches_bind(event: InputEvent, kind: String, code: int) -> bool:
	if kind == "mouse":
		return event is InputEventMouseButton and (event as InputEventMouseButton).button_index == code
	if event is InputEventKey:
		var ek := event as InputEventKey
		return ek.keycode == code or ek.physical_keycode == code
	return false


func _is_shift_bind_held() -> bool:
	if _shift_bind_kind == "mouse":
		return Input.is_mouse_button_pressed(_shift_bind_code as MouseButton)
	return Input.is_key_pressed(_shift_bind_code as Key) or Input.is_physical_key_pressed(_shift_bind_code as Key)


static func _gear_text(g: int) -> String:
	if g < 0:
		return "R"
	if g == 0:
		return "N"
	return str(g)


# ------------------------------------------------------------------ Shifter Widget, Status HUD & Interactive HUD Editor

func _build_hud_widgets() -> void:
	_hud_layer_root = Control.new()
	_hud_layer_root.name = "HUDLayerRoot"
	_hud_layer_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_layer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_layer_root)

	_shifter_widget = ShifterWidget.new()
	_shifter_widget.name = "ShifterWidget"
	_shifter_widget.visible = false
	_hud_layer_root.add_child(_shifter_widget)

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "ManualShiftHUD"
	_hud_panel.custom_minimum_size = Vector2(214, 68)
	_hud_panel.size = Vector2(214, 68)
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.visible = false
	_hud_panel.resized.connect(_layout_hud_widgets)
	_hud_layer_root.add_child(_hud_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_child(row)

	_hud_gear_lbl = Label.new()
	_hud_gear_lbl.text = "N"
	_hud_gear_lbl.custom_minimum_size.x = 46
	_hud_gear_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_gear_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hud_gear_lbl.add_theme_font_size_override("font_size", 30)
	row.add_child(_hud_gear_lbl)

	_hud_info_lbl = Label.new()
	_hud_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hud_info_lbl.add_theme_font_size_override("font_size", 12)
	_hud_info_lbl.modulate = Color(1, 1, 1, 0.85)
	row.add_child(_hud_info_lbl)


func _effective_shifter_color() -> Color:
	return _shifter_col if _shifter_custom_col else _accent


func _effective_hud_color() -> Color:
	return _hud_col if _hud_custom_col else _accent


func _layout_hud_widgets() -> void:
	var vs := get_viewport().get_visible_rect().size
	if vs.x < 64.0 or vs.y < 64.0:
		vs = Vector2(1280, 720)
	if is_instance_valid(_shifter_widget):
		_shifter_widget.accent_color = _effective_shifter_color()
		_shifter_widget.knob_base_color = _shifter_knob_col
		_shifter_widget.bg_alpha = _shifter_bg_alpha
		_shifter_widget.edit_highlight = _hud_editing
		var ss := clampf(_shifter_scale, 0.55, 1.85)
		_shifter_widget.pivot_offset = _shifter_widget.size * 0.5
		_shifter_widget.scale = Vector2(ss, ss)
		var scenter := Vector2(vs.x * _shifter_pos_norm.x, vs.y * _shifter_pos_norm.y)
		_shifter_widget.position = scenter - _shifter_widget.size * 0.5
		_shifter_widget.queue_redraw()

	if is_instance_valid(_hud_panel):
		var hc := _effective_hud_color()
		var bcol := Color(1.0, 0.9, 0.35, 0.95) if _hud_editing else (hc * Color(1, 1, 1, 0.52))
		_hud_panel.add_theme_stylebox_override("panel",
			_flat(Color(0.055, 0.06, 0.075, _hud_bg_alpha), bcol, 9, 2 if _hud_editing else 1, 8))
		var hs := clampf(_hud_scale, 0.55, 1.85)
		_hud_panel.pivot_offset = _hud_panel.size * 0.5
		_hud_panel.scale = Vector2(hs, hs)
		var hcenter := Vector2(vs.x * _hud_pos_norm.x, vs.y * _hud_pos_norm.y)
		_hud_panel.position = hcenter - _hud_panel.size * 0.5
	if is_instance_valid(_hud_editor_dock):
		var dock_w := minf(720.0, vs.x * 0.94)
		_hud_editor_dock.offset_left = -dock_w * 0.5
		_hud_editor_dock.offset_right = dock_w * 0.5


func _widget_screen_rect(ctrl: Control, sc: float) -> Rect2:
	var center := ctrl.position + ctrl.size * 0.5
	var scaled_sz := ctrl.size * sc
	return Rect2(center - scaled_sz * 0.5, scaled_sz)


func _open_shift_gate(v: Node) -> void:
	_shift_gate_vehicle = v
	_shift_gate_open = true
	var lay := _vehicle_gear_layout(v)
	var cur_g := _get_manual_gear(v)
	_shifter_widget.configure_gears(int(lay.get("count", 4)), bool(lay.get("has_reverse", true)), cur_g, true)
	_layout_hud_widgets()
	_shifter_widget.visible = true

	# Lock the mouse so cursor stays invisible and every mouse delta moves the Shifter Ball directly!
	var c := _core()
	if c and c.has_method("block_look"):
		c.call("block_look", SHIFT_MOUSE_TOKEN, true)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _close_shift_gate() -> void:
	if not _shift_gate_open:
		return
	_shift_gate_open = false
	if is_instance_valid(_shift_gate_vehicle):
		_shifter_widget.snap_to_gear(_get_manual_gear(_shift_gate_vehicle))
	_shift_gate_vehicle = null
	var c := _core()
	if c and c.has_method("block_look"):
		c.call("block_look", SHIFT_MOUSE_TOKEN, false)


func _tick_shift_gate_and_hud() -> void:
	if _hud_editing:
		_shifter_widget.visible = true
		_hud_panel.visible = true
		_hud_gear_lbl.text = _gear_text(_shifter_widget.active_gear)
		_hud_gear_lbl.add_theme_color_override("font_color", _effective_hud_color())
		_hud_info_lbl.text = "DRAG TO MOVE · SCROLL TO RESIZE\nENG ON · 3200 RPM · 68 km/h"
		return

	var p := _find_player()
	var v := _driven_vehicle_of(p)

	if _shift_gate_open:
		if not _manual_shift or _open or _game_menu_open() or v == null or not _is_shift_bind_held():
			_close_shift_gate()

	var show_always_shifter := _manual_shift and _shifter_always_show and not _open and not _game_menu_open() and v != null
	if _shifter_widget:
		var vis := _shift_gate_open or show_always_shifter
		_shifter_widget.visible = vis
		if show_always_shifter and not _shift_gate_open and v != null:
			var lay := _vehicle_gear_layout(v)
			_shifter_widget.configure_gears(int(lay.get("count", 4)), bool(lay.get("has_reverse", true)), _get_manual_gear(v), true)
			_layout_hud_widgets()

	var show_hud := (_manual_shift or _no_auto_start) and _show_shift_hud and not _open and not _game_menu_open() and v != null
	if _hud_panel:
		_hud_panel.visible = show_hud
		if show_hud:
			var g := _get_manual_gear(v) if _manual_shift else (int(v.get("gear")) if "gear" in v else 0)
			_hud_gear_lbl.text = _gear_text(g)
			var hc := _effective_hud_color()
			var gcol := Color(0.95, 0.3, 0.24) if g < 0 else (Color(0.35, 0.8, 1.0) if g == 0 else hc)
			_hud_gear_lbl.add_theme_color_override("font_color", gcol)
			var ign := bool(v.get("ignition")) if "ignition" in v else true
			var eng := bool(v.get("engine_on")) if "engine_on" in v else true
			var crk := bool(v.get("starter")) if "starter" in v else false
			var st := "ENG ON" if eng else ("START..." if crk else ("BAT ON" if ign else "IGN OFF"))
			var spd := roundi((v as RigidBody3D).linear_velocity.length() * 3.6) if v is RigidBody3D else 0
			var rpm_txt := (" · %d RPM" % roundi(float(v.get("rpm")))) if "rpm" in v else ""
			var hint_line := ("Hold %s: Shifter | I: Key" % _bind_name()) if _manual_shift else "Tap/Hold I: Ignition"
			_hud_info_lbl.text = "%s%s\n%d km/h   ·   %s" % [st, rpm_txt, spd, hint_line]


# ------------------------------------------------------------------ Interactive HUD Editor Dock

func _build_hud_editor_dock() -> void:
	_hud_editor_dock = PanelContainer.new()
	_hud_editor_dock.name = "HUDEditorDock"
	_hud_editor_dock.visible = false
	_hud_editor_dock.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_hud_editor_dock.offset_left = -360
	_hud_editor_dock.offset_right = 360
	_hud_editor_dock.offset_top = 14
	_hud_editor_dock.offset_bottom = 240
	_register_accent_sub_panel(_hud_editor_dock)
	add_child(_hud_editor_dock)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	_hud_editor_dock.add_child(col)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	col.add_child(top)
	var ttl := Label.new()
	ttl.text = "HUD LAYOUT & STYLE EDITOR — Drag Shifter or Status HUD anywhere (Scroll wheel over a widget to resize)"
	ttl.add_theme_font_size_override("font_size", 13)
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_register_accent_label(ttl)
	top.add_child(ttl)

	var rst := Button.new()
	rst.text = "Reset HUD Defaults"
	rst.add_theme_font_size_override("font_size", 12)
	rst.pressed.connect(_reset_hud_customization)
	top.add_child(rst)

	var done := Button.new()
	done.text = "Save & Return (Esc)"
	done.add_theme_font_size_override("font_size", 12)
	done.pressed.connect(func() -> void: _exit_hud_editor(true))
	top.add_child(done)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	col.add_child(cols)

	# Left half: Shifter UI styling
	var s_col := VBoxContainer.new()
	s_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_col.add_theme_constant_override("separation", 5)
	cols.add_child(s_col)

	var sh_lbl := Label.new()
	sh_lbl.text = "Shifter UI Size, Opacity & Colors"
	sh_lbl.add_theme_font_size_override("font_size", 13)
	s_col.add_child(sh_lbl)

	var s_sc_row := HBoxContainer.new()
	s_col.add_child(s_sc_row)
	var sl1 := Label.new()
	sl1.text = "Size:"
	sl1.custom_minimum_size.x = 58
	sl1.add_theme_font_size_override("font_size", 12)
	s_sc_row.add_child(sl1)
	_ed_shifter_scale = HSlider.new()
	_ed_shifter_scale.min_value = 0.55
	_ed_shifter_scale.max_value = 1.85
	_ed_shifter_scale.step = 0.05
	_ed_shifter_scale.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ed_shifter_scale.value_changed.connect(func(v: float) -> void:
		_shifter_scale = v
		_layout_hud_widgets()
		_save_config())
	s_sc_row.add_child(_ed_shifter_scale)

	var s_al_row := HBoxContainer.new()
	s_col.add_child(s_al_row)
	var sl2 := Label.new()
	sl2.text = "Opacity:"
	sl2.custom_minimum_size.x = 58
	sl2.add_theme_font_size_override("font_size", 12)
	s_al_row.add_child(sl2)
	_ed_shifter_alpha = HSlider.new()
	_ed_shifter_alpha.min_value = 0.20
	_ed_shifter_alpha.max_value = 1.00
	_ed_shifter_alpha.step = 0.05
	_ed_shifter_alpha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ed_shifter_alpha.value_changed.connect(func(v: float) -> void:
		_shifter_bg_alpha = v
		_layout_hud_widgets()
		_save_config())
	s_al_row.add_child(_ed_shifter_alpha)

	var s_trim_row := HBoxContainer.new()
	s_trim_row.add_theme_constant_override("separation", 3)
	s_col.add_child(s_trim_row)
	var tl := Label.new()
	tl.text = "Trim:"
	tl.custom_minimum_size.x = 42
	tl.add_theme_font_size_override("font_size", 11)
	s_trim_row.add_child(tl)
	var auto_sb := Button.new()
	auto_sb.text = "Accent"
	auto_sb.add_theme_font_size_override("font_size", 10)
	auto_sb.pressed.connect(func() -> void:
		_shifter_custom_col = false
		_layout_hud_widgets()
		_save_config())
	s_trim_row.add_child(auto_sb)
	for pair: Array in ACCENT_PRESETS.slice(0, 6):
		var pc: Color = pair[1]
		var cb := _mini_color_btn(pc, str(pair[0]))
		cb.pressed.connect(func() -> void:
			_shifter_custom_col = true
			_shifter_col = pc
			_layout_hud_widgets()
			_save_config())
		s_trim_row.add_child(cb)

	var s_ball_row := HBoxContainer.new()
	s_ball_row.add_theme_constant_override("separation", 3)
	s_col.add_child(s_ball_row)
	var bl := Label.new()
	bl.text = "Ball:"
	bl.custom_minimum_size.x = 42
	bl.add_theme_font_size_override("font_size", 11)
	s_ball_row.add_child(bl)
	for pair2: Array in KNOB_BALL_PRESETS:
		var kc: Color = pair2[1]
		var kb := Button.new()
		kb.text = str(pair2[0]).split(" ")[0]
		kb.tooltip_text = str(pair2[0])
		kb.add_theme_font_size_override("font_size", 10)
		kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kb.pressed.connect(func() -> void:
			_shifter_knob_col = kc
			_layout_hud_widgets()
			_save_config())
		s_ball_row.add_child(kb)

	# Right half: Shifter Status HUD styling
	var h_col := VBoxContainer.new()
	h_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_col.add_theme_constant_override("separation", 5)
	cols.add_child(h_col)

	var hh_lbl := Label.new()
	hh_lbl.text = "Shifter Status HUD Size, Opacity & Color"
	hh_lbl.add_theme_font_size_override("font_size", 13)
	h_col.add_child(hh_lbl)

	var h_sc_row := HBoxContainer.new()
	h_col.add_child(h_sc_row)
	var hl1 := Label.new()
	hl1.text = "Size:"
	hl1.custom_minimum_size.x = 58
	hl1.add_theme_font_size_override("font_size", 12)
	h_sc_row.add_child(hl1)
	_ed_hud_scale = HSlider.new()
	_ed_hud_scale.min_value = 0.55
	_ed_hud_scale.max_value = 1.85
	_ed_hud_scale.step = 0.05
	_ed_hud_scale.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ed_hud_scale.value_changed.connect(func(v: float) -> void:
		_hud_scale = v
		_layout_hud_widgets()
		_save_config())
	h_sc_row.add_child(_ed_hud_scale)

	var h_al_row := HBoxContainer.new()
	h_col.add_child(h_al_row)
	var hl2 := Label.new()
	hl2.text = "Opacity:"
	hl2.custom_minimum_size.x = 58
	hl2.add_theme_font_size_override("font_size", 12)
	h_al_row.add_child(hl2)
	_ed_hud_alpha = HSlider.new()
	_ed_hud_alpha.min_value = 0.15
	_ed_hud_alpha.max_value = 1.00
	_ed_hud_alpha.step = 0.05
	_ed_hud_alpha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ed_hud_alpha.value_changed.connect(func(v: float) -> void:
		_hud_bg_alpha = v
		_layout_hud_widgets()
		_save_config())
	h_al_row.add_child(_ed_hud_alpha)

	var h_trim_row := HBoxContainer.new()
	h_trim_row.add_theme_constant_override("separation", 3)
	h_col.add_child(h_trim_row)
	var htl := Label.new()
	htl.text = "Color:"
	htl.custom_minimum_size.x = 42
	htl.add_theme_font_size_override("font_size", 11)
	h_trim_row.add_child(htl)
	var auto_hb := Button.new()
	auto_hb.text = "Accent"
	auto_hb.add_theme_font_size_override("font_size", 10)
	auto_hb.pressed.connect(func() -> void:
		_hud_custom_col = false
		_layout_hud_widgets()
		_save_config())
	h_trim_row.add_child(auto_hb)
	for pair3: Array in ACCENT_PRESETS.slice(0, 6):
		var hc2: Color = pair3[1]
		var hcb := _mini_color_btn(hc2, str(pair3[0]))
		hcb.pressed.connect(func() -> void:
			_hud_custom_col = true
			_hud_col = hc2
			_layout_hud_widgets()
			_save_config())
		h_trim_row.add_child(hcb)


func _mini_color_btn(c: Color, tip: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(24, 22)
	b.tooltip_text = tip
	b.add_theme_stylebox_override("normal", _flat(c, Color(1, 1, 1, 0.35), 4, 1, 2))
	b.add_theme_stylebox_override("hover", _flat(c.lightened(0.15), Color.WHITE, 4, 1, 2))
	b.add_theme_stylebox_override("pressed", _flat(c.darkened(0.2), Color.WHITE, 4, 1, 2))
	return b


func _enter_hud_editor() -> void:
	if _open:
		close()
	_hud_editing = true
	_hud_drag_what = ""
	var v := _driven_vehicle_of(_find_player())
	if v == null:
		v = _find_vehicle()
	if v != null:
		var lay := _vehicle_gear_layout(v)
		_shifter_widget.configure_gears(int(lay.get("count", 4)), bool(lay.get("has_reverse", true)), _get_manual_gear(v), true)
	else:
		_shifter_widget.configure_gears(6, true, 3, true)
	_ed_shifter_scale.set_value_no_signal(_shifter_scale)
	_ed_shifter_alpha.set_value_no_signal(_shifter_bg_alpha)
	_ed_hud_scale.set_value_no_signal(_hud_scale)
	_ed_hud_alpha.set_value_no_signal(_hud_bg_alpha)
	_hud_editor_dock.visible = true
	_layout_hud_widgets()
	var c := _core()
	if c:
		if c.has_method("request_free_mouse"):
			c.call("request_free_mouse", HUD_EDIT_TOKEN)
		if c.has_method("block_look"):
			c.call("block_look", HUD_EDIT_TOKEN, true)
		if c.has_method("block_moving"):
			c.call("block_moving", HUD_EDIT_TOKEN, true)


func _exit_hud_editor(reopen_menu: bool) -> void:
	if not _hud_editing:
		return
	_hud_editing = false
	_hud_drag_what = ""
	_hud_editor_dock.visible = false
	_layout_hud_widgets()
	var c := _core()
	if c:
		if c.has_method("release_free_mouse"):
			c.call("release_free_mouse", HUD_EDIT_TOKEN)
		if c.has_method("block_look"):
			c.call("block_look", HUD_EDIT_TOKEN, false)
		if c.has_method("block_moving"):
			c.call("block_moving", HUD_EDIT_TOKEN, false)
	_save_config()
	if reopen_menu:
		open()


func _reset_hud_customization() -> void:
	_shifter_pos_norm = Vector2(0.50, 0.69)
	_shifter_scale = 1.0
	_shifter_bg_alpha = 0.90
	_shifter_custom_col = false
	_shifter_knob_col = Color("#1C1E24")
	_hud_pos_norm = Vector2(0.88, 0.91)
	_hud_scale = 1.0
	_hud_bg_alpha = 0.86
	_hud_custom_col = false
	if _ed_shifter_scale:
		_ed_shifter_scale.set_value_no_signal(_shifter_scale)
		_ed_shifter_alpha.set_value_no_signal(_shifter_bg_alpha)
		_ed_hud_scale.set_value_no_signal(_hud_scale)
		_ed_hud_alpha.set_value_no_signal(_hud_bg_alpha)
	_layout_hud_widgets()
	_save_config()
	_toast("HUD positions, sizes & colors reset to defaults")


func _handle_hud_editor_input(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.is_echo():
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			_exit_hud_editor(true)
			get_viewport().set_input_as_handled()
			return true
	var vs := get_viewport().get_visible_rect().size
	if vs.x < 64.0 or vs.y < 64.0:
		return false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var mpos := mb.position
		# Let clicks inside the top Editor Dock pass directly to its sliders & buttons!
		if _hud_editor_dock.visible and Rect2(_hud_editor_dock.global_position, _hud_editor_dock.size * _hud_editor_dock.scale).has_point(mpos):
			if not mb.pressed:
				_hud_drag_what = ""
			return false
		var s_rect := _widget_screen_rect(_shifter_widget, _shifter_scale)
		var h_rect := _widget_screen_rect(_hud_panel, _hud_scale)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if s_rect.has_point(mpos):
					_hud_drag_what = "shifter"
					_hud_drag_offset = Vector2(vs.x * _shifter_pos_norm.x, vs.y * _shifter_pos_norm.y) - mpos
					get_viewport().set_input_as_handled()
					return true
				elif h_rect.has_point(mpos):
					_hud_drag_what = "hud"
					_hud_drag_offset = Vector2(vs.x * _hud_pos_norm.x, vs.y * _hud_pos_norm.y) - mpos
					get_viewport().set_input_as_handled()
					return true
			else:
				if _hud_drag_what != "":
					_hud_drag_what = ""
					_save_config()
					get_viewport().set_input_as_handled()
					return true
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var step := 0.05 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -0.05
			if s_rect.has_point(mpos):
				_shifter_scale = clampf(_shifter_scale + step, 0.55, 1.85)
				_ed_shifter_scale.set_value_no_signal(_shifter_scale)
				_layout_hud_widgets()
				_save_config()
				get_viewport().set_input_as_handled()
				return true
			elif h_rect.has_point(mpos):
				_hud_scale = clampf(_hud_scale + step, 0.55, 1.85)
				_ed_hud_scale.set_value_no_signal(_hud_scale)
				_layout_hud_widgets()
				_save_config()
				get_viewport().set_input_as_handled()
				return true
	elif event is InputEventMouseMotion and _hud_drag_what != "":
		var mm := event as InputEventMouseMotion
		var new_c := mm.position + _hud_drag_offset
		var norm := Vector2(clampf(new_c.x / vs.x, 0.05, 0.95), clampf(new_c.y / vs.y, 0.06, 0.95))
		if _hud_drag_what == "shifter":
			_shifter_pos_norm = norm
		else:
			_hud_pos_norm = norm
		_layout_hud_widgets()
		get_viewport().set_input_as_handled()
		return true
	return false


# ------------------------------------------------------------------ Manual Transmission & Ignition Physics Engine

func _vehicle_gear_layout(v: Node) -> Dictionary:
	var works: Variant = v.get("works") if "works" in v else null
	if works is Node and is_instance_valid(works):
		var ratios: Array = (works as Node).call("forward_ratios") if (works as Node).has_method("forward_ratios") else []
		var wb: Variant = (works as Node).get("base")
		var has_rev := false
		var rev_ratio := 3.5
		var diff := 4.1
		if wb is Dictionary:
			diff = maxf(float((wb as Dictionary).get("diff", 4.1)), 0.1)
			for entry: Variant in (wb as Dictionary).get("gears", []):
				if entry is Array and (entry as Array).size() > 0 and float((entry as Array)[0]) < 0.0:
					has_rev = true
					rev_ratio = absf(float((entry as Array)[0]))
					break
		if not ratios.is_empty():
			return {"count": ratios.size(), "ratios": ratios, "has_reverse": has_rev, "rev_ratio": rev_ratio, "diff": diff}
	var custom_r: Array = (v.get_meta(META_CUSTOM_RATIOS) as Array).duplicate() if v.has_meta(META_CUSTOM_RATIOS) else CAR01_DEFAULT_RATIOS.duplicate()
	var crev := float(v.get_meta(&"tldmm_custom_rev", CAR01_DEFAULT_REV))
	var m := _mult_of(v)
	return {
		"count": maxi(custom_r.size(), 1),
		"ratios": custom_r,
		"has_reverse": true,
		"rev_ratio": crev,
		"diff": CAR01_DEFAULT_DIFF * float(m.get("gear", 1.0)),
	}


func _get_manual_gear(v: Node) -> int:
	if not v.has_meta(META_MANUAL_GEAR):
		var init_g := 0
		if v is RigidBody3D and (v as RigidBody3D).linear_velocity.length() > 2.0 and "gear" in v:
			init_g = int(v.get("gear"))
		v.set_meta(META_MANUAL_GEAR, init_g)
	return int(v.get_meta(META_MANUAL_GEAR))


func _set_manual_gear(v: Node, g: int, snap_widget: bool = true) -> void:
	var layout := _vehicle_gear_layout(v)
	var max_g := int(layout.get("count", 4))
	var min_g := -1 if bool(layout.get("has_reverse", true)) else 0
	var clamped := clampi(g, min_g, max_g)
	v.set_meta(META_MANUAL_GEAR, clamped)
	if "gear" in v:
		v.set("gear", clamped)
	if "_gear_hold" in v:
		v.set("_gear_hold", 999.0)
	if snap_widget and _shifter_widget:
		_shifter_widget.snap_to_gear(clamped)


func _restore_vehicle_auto_drive(v: Node) -> void:
	if not is_instance_valid(v):
		return
	if v.has_meta(META_ORIG_ACTIONS):
		var orig: Array = v.get_meta(META_ORIG_ACTIONS)
		if "action_throttle" in v:
			v.set("action_throttle", orig[0])
		if "action_brake" in v:
			v.set("action_brake", orig[1])
		v.remove_meta(META_ORIG_ACTIONS)
	if v.has_meta(META_MANUAL_ACTIVE):
		v.remove_meta(META_MANUAL_ACTIVE)
	if v.has_meta(META_APPLIED):
		var a: Dictionary = v.get_meta(META_APPLIED)
		for k: String in ["_base_force", "_base_power", "engine_force", "engine_power", "max_speed", "top_speed", "reverse_power"]:
			if k in v and a.has(k):
				v.set(k, a[k])
	if "_gear_hold" in v:
		v.set("_gear_hold", 0.0)


func _sync_vehicle_ignition_locks(driven_v: Node, is_post: bool) -> void:
	for veh in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(veh) or not ("ignition" in veh):
			continue
		var has_drv := (veh == driven_v) or (veh.has_method("driver") and veh.call("driver") != null)
		var ign_on := bool(veh.get("ignition"))
		if has_drv:
			if is_post:
				veh.set_meta(&"tldmm_keep_ign", ign_on)
			continue
		var can_pow := (not _fix_battery) or _vehicle_has_electric_power(veh) or ("engine_on" in veh and bool(veh.get("engine_on")))
		if not is_post:
			if bool(veh.get_meta(&"tldmm_keep_ign", false)) and not ign_on and can_pow:
				veh.set("ignition", true)
		else:
			if ign_on:
				veh.set_meta(&"tldmm_keep_ign", true)
			elif bool(veh.get_meta(&"tldmm_keep_ign", false)):
				if can_pow:
					veh.set("ignition", true)
				else:
					veh.set_meta(&"tldmm_keep_ign", false)


func _on_physics_pre(dt: float) -> void:
	for veh in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(veh):
			continue
		if _vehicle_has_ev_motor(veh):
			_tick_ev_vehicle_pre(veh, dt)
		elif bool(veh.get_meta(&"tldmm_ev_was_active", false)):
			_clear_ev_vehicle_state(veh)

	var p := _find_player()
	var v := _driven_vehicle_of(p)
	_sync_vehicle_ignition_locks(v, false)
	if v == null:
		return
	if _fix_battery:
		_enforce_battery_physics(v, false)

	if _no_auto_start and "engine_on" in v and "_auto_start" in v:
		if not bool(v.get("engine_on")) and not _vehicle_has_ev_motor(v):
			var key_cranking: bool = bool(v.get("_i_long")) or float(v.get("_starter_left")) > 0.0 \
				or (bool(v.get("starter")) and not bool(v.get_meta(META_BLOCKED_AUTO, false)))
			if key_cranking:
				v.set("_auto_start", false)
				v.set_meta(META_BLOCKED_AUTO, false)
			else:
				v.set("_auto_start", true)
				v.set_meta(META_BLOCKED_AUTO, true)
		else:
			v.set_meta(META_BLOCKED_AUTO, false)

	if _manual_shift:
		_apply_manual_pre(v, p, dt)
	else:
		_tick_nos_physics_pre(v, dt, false)


func _apply_manual_pre(v: Node, p: Node3D, dt: float) -> void:
	# Ensure Enhanced Manual Shifting cleanly supersedes vanilla button-clutch Gearshift when active
	var pre_shift: Variant = v.get("shift") if "shift" in v else null
	if pre_shift is Object and (pre_shift as Object).has_method(&"off"):
		(pre_shift as Object).call(&"off", v)
	if "by_hand" in v and bool(v.get("by_hand")):
		v.set("by_hand", false)
	if "pedals_apart" in v and bool(v.get("pedals_apart")):
		v.set("pedals_apart", false)

	var tuned := _ensure_tuned_baseline(v)
	var layout := _vehicle_gear_layout(v)
	var ratios: Array = layout.get("ratios", CAR01_DEFAULT_RATIOS)
	var fwd_cnt := maxi(ratios.size(), 1)
	var sel_gear := clampi(_get_manual_gear(v), -1 if bool(layout.get("has_reverse", true)) else 0, fwd_cnt)

	if not v.has_meta(META_ORIG_ACTIONS):
		v.set_meta(META_ORIG_ACTIONS, [v.get("action_throttle"), v.get("action_brake")])
	var orig_act: Array = v.get_meta(META_ORIG_ACTIONS)
	v.set("action_throttle", SILENT_ACTION)
	v.set("action_brake", SILENT_ACTION)

	var allow_controls: bool = not _open and not _hud_editing and not _game_menu_open() and not _is_typing()
	var gas := 0.0
	var brk := 0.0
	var steer_x := 0.0
	var handbrake := false
	if allow_controls and p != null:
		var use_drive := InputMap.has_action(&"vehicle_throttle") and InputMap.has_action(&"vehicle_brake")
		if use_drive:
			gas = clampf(Input.get_action_strength(orig_act[0]) if InputMap.has_action(orig_act[0]) else 0.0, 0.0, 1.0)
			brk = clampf(Input.get_action_strength(orig_act[1]) if InputMap.has_action(orig_act[1]) else 0.0, 0.0, 1.0)
		else:
			gas = clampf(
				(Input.get_action_strength(&"move_forward") if InputMap.has_action(&"move_forward") else 0.0)
				+ (Input.get_action_strength(orig_act[0]) if InputMap.has_action(orig_act[0]) else 0.0),
				0.0, 1.0)
			brk = clampf(
				(Input.get_action_strength(&"move_back") if InputMap.has_action(&"move_back") else 0.0)
				+ (Input.get_action_strength(orig_act[1]) if InputMap.has_action(orig_act[1]) else 0.0),
				0.0, 1.0)
		if InputMap.has_action(&"vehicle_steer_left") and InputMap.has_action(&"vehicle_steer_right"):
			steer_x = Input.get_axis(&"vehicle_steer_left", &"vehicle_steer_right")
		elif InputMap.has_action(&"move_left") and InputMap.has_action(&"move_right"):
			steer_x = Input.get_axis(&"move_left", &"move_right")
		if InputMap.has_action(&"vehicle_handbrake"):
			handbrake = Input.is_action_pressed(&"vehicle_handbrake")
		elif InputMap.has_action(&"jump"):
			handbrake = Input.is_action_pressed(&"jump")

	v.set_meta(&"tldmm_last_gas", gas)

	var r1 := maxf(float(ratios[0]), 0.05)
	var r_top := maxf(float(ratios[fwd_cnt - 1]), 0.05)
	var full_bf := float(tuned.get("_base_force", tuned.get("engine_force", 5000.0)))
	var full_ef := float(tuned.get("engine_force", full_bf))
	var full_bp := float(tuned.get("_base_power", tuned.get("engine_power", 0.0)))
	var full_ep := float(tuned.get("engine_power", full_bp))
	var full_ms := float(tuned.get("max_speed", 35.0))
	var full_ts := maxf(float(tuned.get("top_speed", 55.0)), 1.0)
	var full_rev := float(tuned.get("reverse_power", 0.6))

	var fwd_speed := 0.0
	if v is RigidBody3D:
		fwd_speed = (v as RigidBody3D).linear_velocity.dot(-(v as Node3D).global_basis.z)
	var eng_on := ("engine_on" not in v) or bool(v.get("engine_on"))

	var eff_bf := 0.0
	var eff_ef := 0.0
	var eff_bp := 0.0
	var eff_ep := 0.0
	var eff_ms := full_ms
	var eff_ts := full_ts
	var eff_rev := 0.0
	var pedal_y := 0.0

	if sel_gear == 0:
		eff_rev = 0.0
		if brk > 0.05:
			if fwd_speed > 0.8:
				pedal_y = -brk
			elif fwd_speed < -0.8:
				pedal_y = brk
			elif v is RigidBody3D:
				(v as RigidBody3D).linear_velocity = (v as RigidBody3D).linear_velocity.move_toward(Vector3.ZERO, 12.0 * brk * dt)
	elif sel_gear > 0:
		var rg := maxf(float(ratios[clampi(sel_gear - 1, 0, fwd_cnt - 1)]), 0.05)
		var speed_scale := r_top / rg
		var torque_scale := pow(clampf(rg / r1, 0.06, 2.5), 0.85)
		eff_ms = maxf(full_ms * speed_scale, 1.5) if full_ms > 0.0 else 0.0
		var base_govern := full_ms if full_ms > 0.0 else (full_ts * 0.65)
		eff_ts = maxf(full_ts * speed_scale, 2.0)
		var rpm_frac := clampf(maxf(fwd_speed, 0.0) / maxf(base_govern * speed_scale, 1.5), 0.0, 1.0)
		var lug_factor := lerpf(torque_scale, 1.0, rpm_frac * 0.65)
		eff_bf = full_bf * torque_scale
		eff_ef = full_ef * torque_scale
		eff_bp = full_bp * lug_factor
		eff_ep = full_ep * lug_factor
		eff_rev = 0.0

		if brk > 0.05:
			if fwd_speed > 0.8:
				pedal_y = -brk
			elif fwd_speed < -0.8 and eng_on:
				pedal_y = brk
			elif v is RigidBody3D:
				(v as RigidBody3D).linear_velocity = (v as RigidBody3D).linear_velocity.move_toward(Vector3.ZERO, 14.0 * brk * dt)
		elif gas > 0.05 and eng_on:
			pedal_y = gas
	else:
		var r_rev := maxf(float(layout.get("rev_ratio", CAR01_DEFAULT_REV)), 0.1)
		var rev_speed_scale := clampf(r_top / r_rev, 0.18, 0.65)
		eff_ms = maxf(full_ms * rev_speed_scale, 2.0) if full_ms > 0.0 else 0.0
		eff_ts = maxf(full_ts * rev_speed_scale, 3.0)
		eff_bf = full_bf
		eff_ef = full_ef
		eff_bp = full_bp
		eff_ep = full_ep
		eff_rev = maxf(full_rev, 0.55)

		if brk > 0.05:
			if fwd_speed < -0.8 and eng_on:
				pedal_y = brk
			elif fwd_speed > 0.8:
				pedal_y = -brk
			elif v is RigidBody3D:
				(v as RigidBody3D).linear_velocity = (v as RigidBody3D).linear_velocity.move_toward(Vector3.ZERO, 14.0 * brk * dt)
		elif gas > 0.05 and eng_on:
			pedal_y = -gas

	var written := {
		"engine_force": eff_ef,
		"engine_power": eff_ep,
		"max_speed": eff_ms,
		"top_speed": eff_ts,
		"reverse_power": eff_rev,
	}
	if "_base_force" in v:
		written["_base_force"] = eff_bf
	if "_base_power" in v:
		written["_base_power"] = eff_bp
	for k: String in written:
		if k in v:
			v.set(k, written[k])
	v.set_meta(META_MANUAL_ACTIVE, written)
	_tick_nos_physics_pre(v, dt, true)

	if "gear" in v:
		v.set("gear", sel_gear)
	if "_gear_hold" in v:
		v.set("_gear_hold", 999.0)

	if p != null:
		var intent: Variant = p.get("intent")
		if intent != null:
			var mv: Vector2 = intent.get("move")
			mv.y = pedal_y
			if _shift_gate_open and allow_controls:
				mv.x = steer_x
				intent.set("jump", handbrake)
			intent.set("move", mv)


func _on_physics_post(dt: float) -> void:
	for veh in get_tree().get_nodes_in_group(&"vehicle"):
		if is_instance_valid(veh) and _vehicle_has_ev_motor(veh):
			_tick_ev_vehicle_post(veh, dt)
	_apply_seat_noclip()
	_protect_inventory_and_held_items()

	var p := _find_player()
	var v := _driven_vehicle_of(p)
	_sync_vehicle_ignition_locks(v, true)
	if v == null:
		return
	if _fix_battery:
		_enforce_battery_physics(v, true)
	if not _manual_shift:
		return
	_apply_manual_post(v, dt)


func _apply_manual_post(v: Node, dt: float) -> void:
	var post_shift: Variant = v.get("shift") if "shift" in v else null
	if post_shift is Object:
		if (post_shift as Object).has_method(&"off"):
			(post_shift as Object).call(&"off", v)
		if "_stall_t" in (post_shift as Object):
			(post_shift as Object).set("_stall_t", 0.0)
	if "by_hand" in v:
		v.set("by_hand", false)
	if "pedals_apart" in v:
		v.set("pedals_apart", false)
	var sel_gear := _get_manual_gear(v)
	if "gear" in v:
		v.set("gear", sel_gear)
	if "_gear_hold" in v:
		v.set("_gear_hold", 999.0)

	if "rpm" in v and "engine_on" in v:
		var eng_on := bool(v.get("engine_on"))
		var max_rpm := 5800.0
		var idle_rpm := 800.0
		var works: Variant = v.get("works") if "works" in v else null
		if works is Node and is_instance_valid(works):
			var ei: Variant = (works as Node).get("engine_info")
			if ei is Dictionary:
				max_rpm = float((ei as Dictionary).get("max_rpm", max_rpm))
				idle_rpm = float((ei as Dictionary).get("idle_rpm", idle_rpm))
		var gas := float(v.get_meta(&"tldmm_last_gas", 0.0))
		if eng_on:
			var want := idle_rpm
			if sel_gear == 0:
				want = lerpf(idle_rpm, max_rpm * 0.93, gas)
			else:
				var layout := _vehicle_gear_layout(v)
				var ratios: Array = layout.get("ratios", CAR01_DEFAULT_RATIOS)
				var r := float(layout.get("rev_ratio", CAR01_DEFAULT_REV)) if sel_gear < 0 \
					else float(ratios[clampi(sel_gear - 1, 0, ratios.size() - 1)])
				var diff := float(layout.get("diff", 4.1))
				var wr := maxf(float(v.get("_wheel_r")) if "_wheel_r" in v else 0.3, 0.12)
				var spd := absf((v as RigidBody3D).linear_velocity.dot(-(v as Node3D).global_basis.z)) if v is RigidBody3D else 0.0
				var wheel_rpm := spd / (TAU * wr) * 60.0
				want = clampf(maxf(idle_rpm + gas * 1100.0 * clampf(1.0 - spd / 3.0, 0.0, 1.0), wheel_rpm * r * diff), idle_rpm, max_rpm * 1.02)
			var cur_rpm := float(v.get("rpm"))
			var rate := 4200.0 if want > cur_rpm else 2800.0
			var next_rpm := move_toward(cur_rpm, want, rate * dt)
			v.set("rpm", next_rpm)
			if "_rpm_want" in v:
				v.set("_rpm_want", next_rpm)


# ==================================================================
# TAB 4 — ATTACH ANYTHING, DELETE-AIMED HOTKEY & PLAYER TOOLS
# ==================================================================

func _build_tools_page() -> Control:
	var page := HBoxContainer.new()
	page.clip_contents = true
	page.add_theme_constant_override("separation", 14)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 10)
	page.add_child(left_col)

	var left := _make_section_panel(left_col,
		"Universal Attachment & Battery",
		"Attach any held item onto vehicles, doors, roofs, or walls with [G]. Pick it back up anytime with [F] to detach.")

	_attach_check = _make_toggle_card(left,
		"Attach Anything Anywhere [G]",
		"Mount barrels, lamps, engines, weapons, or props to any surface.",
		_on_attach_any_toggled)

	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 8)
	left.add_child(mrow)
	var ml := Label.new()
	ml.text = "Mount Style:"
	ml.add_theme_font_size_override("font_size", 12)
	mrow.add_child(ml)
	_attach_mode_opt = OptionButton.new()
	_attach_mode_opt.clip_text = true
	_attach_mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_attach_mode_opt.add_item("Rigid — Flush to surface")
	_attach_mode_opt.add_item("Rigid — Keep held rotation")
	_attach_mode_opt.add_item("Hanging — Swing with motion")
	_attach_mode_opt.item_selected.connect(func(i: int) -> void:
		_attach_mode = i
		_save_config()
		_tick_universal_attach())
	mrow.add_child(_attach_mode_opt)

	_held_rot_check = _make_toggle_card(left,
		"Keep Held Rotation",
		"Attach items at the exact angle you're holding them instead of matching surface tilt.",
		func(on: bool) -> void:
			_force_held_attach_rot = on
			_save_config()
			_tick_attach_held_rotation()
			_toast("Held-rotation attaching ON" if on else "Surface-normal attaching restored"))

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	left.add_child(brow)
	_make_action_btn(brow, "Detach Aimed", _detach_aimed, false, 34)
	_make_action_btn(brow, "Detach All Mounted", _detach_all, false, 34)

	_attach_status = Label.new()
	_attach_status.modulate = Color(1, 1, 1, 0.65)
	_attach_status.add_theme_font_size_override("font_size", 12)
	_attach_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(_attach_status)

	var bat_sec := _make_section_panel(left_col,
		"Vehicle Battery System",
		"Live 0–100% battery drain, alternator charging while running, and electrical shutoff at 0%.")
	_fix_bat_check = _make_toggle_card(bat_sec,
		"Realistic Battery System",
		"Replaces vanilla static 30% batteries with working charge, drain & cutoff.",
		func(on: bool) -> void:
			_fix_battery = on
			_save_config()
			_update_attach_status()
			_toast("Realistic Battery System ON" if on else "Battery System Fix OFF (vanilla 30%)"))
	_bat_status_lbl = Label.new()
	_bat_status_lbl.modulate = Color(1, 1, 1, 0.72)
	_bat_status_lbl.add_theme_font_size_override("font_size", 12)
	_bat_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bat_sec.add_child(_bat_status_lbl)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	page.add_child(right_col)

	var right := _make_section_panel(right_col,
		"Delete Hotkey & Player Tools",
		"Quick-delete aimed objects (restorable via Spawner Undo), toggle God Mode, fly, teleport, or adjust game speed.")

	_del_check = _make_toggle_card(right,
		"Delete-Aimed Hotkey",
		"Press your key to instantly remove the object, car, or creature you're looking at.",
		func(on: bool) -> void:
			_del_enabled = on
			_save_config()
			_refresh_all_bind_buttons())

	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 8)
	right.add_child(drow)
	_del_rebind_btn = _make_action_btn(drow, "", func() -> void:
		_rebind_target = "" if _rebind_target == "delete" else "delete"
		_refresh_all_bind_buttons(), false, 34)
	var drst := _make_action_btn(drow, "Reset Key", func() -> void:
		_rebind_target = ""
		_del_bind_kind = "key"
		_del_bind_code = KEY_DELETE
		_save_config()
		_refresh_all_bind_buttons()
		_toast("Delete-Aimed hotkey reset to Delete"), false, 34)
	drst.size_flags_horizontal = Control.SIZE_SHRINK_END
	drst.custom_minimum_size.x = 104

	_god_check = _make_toggle_card(right,
		"God Mode",
		"Disable fall/crash damage, hunger, and thirst.",
		_on_god_toggled)

	_seat_noclip_check = _make_toggle_card(right,
		"No-Clip Through Car Interior (Seats, Wheel & Beam)",
		"Disable player collision on car seats, steering wheel/column, and center beam so crouching & moving inside cars is effortless (car floor/body & item collisions stay solid).",
		func(on: bool) -> void:
			_no_seat_collision = on
			_save_config()
			_apply_seat_noclip()
			_toast("Interior No-Clip ON — crouch past seats, steering wheel & center beam!" if on else "Interior No-Clip OFF (vanilla collision)"))

	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 8)
	right.add_child(prow)
	_noclip_btn = _make_action_btn(prow, "Noclip / Fly: OFF", func() -> void:
		var t := _tools()
		if t and t.has_method("toggle_noclip"):
			t.call("toggle_noclip")
			_refresh_tools_tab(), true, 36)
	_make_action_btn(prow, "Teleport to Aim", func() -> void:
		var t := _tools()
		if t and t.has_method("teleport_to_aim"):
			t.call("teleport_to_aim"), false, 36)

	var sp_card := PanelContainer.new()
	_register_accent_sub_panel(sp_card)
	right.add_child(sp_card)
	var sp_col := VBoxContainer.new()
	sp_col.add_theme_constant_override("separation", 6)
	sp_card.add_child(sp_col)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	sp_col.add_child(srow)
	var sl := Label.new()
	sl.text = "Game Speed:"
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.add_theme_font_size_override("font_size", 13)
	srow.add_child(sl)
	_speed_val = Label.new()
	_speed_val.text = "1.00×"
	_speed_val.custom_minimum_size.x = 48
	_speed_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	srow.add_child(_speed_val)
	var srst := _make_action_btn(srow, "1.0×", func() -> void:
		_game_speed = 1.0
		Engine.time_scale = 1.0
		_speed_slider.value = 1.0
		_save_config(), false, 28)
	srst.size_flags_horizontal = Control.SIZE_SHRINK_END
	srst.custom_minimum_size.x = 56
	_speed_slider = HSlider.new()
	_speed_slider.min_value = 0.1
	_speed_slider.max_value = 4.0
	_speed_slider.step = 0.05
	_speed_slider.value = 1.0
	_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speed_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sp_col.add_child(_speed_slider)
	_speed_slider.value_changed.connect(func(val: float) -> void:
		_game_speed = val
		_speed_val.text = "%.2f×" % val
		Engine.time_scale = val
		var st := _settings()
		if st and st.has_method("set_value"):
			st.call("set_value", "dev/time_scale", val)
		_config_dirty = true)
	_speed_slider.drag_ended.connect(func(_changed: bool) -> void:
		_save_config())

	return page


func _refresh_tools_tab() -> void:
	if _attach_check:
		_set_pill_state(_attach_check, _attach_any)
	if _attach_mode_opt:
		_attach_mode_opt.select(_attach_mode)
	if _held_rot_check:
		_set_pill_state(_held_rot_check, _force_held_attach_rot)
	if _fix_bat_check:
		_set_pill_state(_fix_bat_check, _fix_battery)
	if _seat_noclip_check:
		_set_pill_state(_seat_noclip_check, _no_seat_collision)
	if _del_check:
		_set_pill_state(_del_check, _del_enabled)
	if _del_rebind_btn:
		if _rebind_target == "delete":
			_del_rebind_btn.text = "Press any key or mouse button... (Esc to cancel)"
			_del_rebind_btn.add_theme_color_override("font_color", _accent)
		else:
			_del_rebind_btn.text = "Delete Aimed Key:  %s   (click to change)" % _format_bind(_del_bind_kind, _del_bind_code)
			_del_rebind_btn.remove_theme_color_override("font_color")
	var st := _settings()
	if _god_check:
		if _god_mode_pref and st and st.has_method("set_value"):
			st.call("set_value", "dev/enabled", true)
			st.call("set_value", "dev/god_mode", true)
		_set_pill_state(_god_check, _god_mode_pref)
	var t := _tools()
	var p := _find_player()
	if _noclip_btn:
		var flying := t != null and p != null and t.has_method("is_noclip") and bool(t.call("is_noclip", p))
		_noclip_btn.text = "Noclip / Fly: ON" if flying else "Noclip / Fly: OFF"
	if _speed_slider:
		_speed_slider.set_value_no_signal(_game_speed)
		_speed_val.text = "%.2f×" % _game_speed
	_update_attach_status()


func _on_god_toggled(on: bool) -> void:
	_god_mode_pref = on
	_save_config()
	var st := _settings()
	if st == null or not st.has_method("set_value"):
		return
	if on:
		st.call("set_value", "dev/enabled", true)
	st.call("set_value", "dev/god_mode", on)
	_toast("God mode ON" if on else "God mode OFF")


func _on_attach_any_toggled(on: bool) -> void:
	_attach_any = on
	_save_config()
	if not on:
		for n in get_tree().get_nodes_in_group(&"tld_attachable"):
			if is_instance_valid(n) and bool(n.get_meta(META_AUTO_ATTACH, false)) and not bool(n.get("attached")):
				n.queue_free()
	else:
		_tick_universal_attach()
	_toast("Universal Attach ON — hold any item and press G!" if on else "Universal Attach OFF")


func _apply_attach_mode(att: Node) -> void:
	match _attach_mode:
		0:
			att.set("rigid", true)
			att.set("sits", not _force_held_attach_rot)
		1:
			att.set("rigid", true)
			att.set("sits", false)
		2:
			att.set("rigid", false)
			att.set("sits", false)


func _tick_attach_held_rotation() -> void:
	if not _force_held_attach_rot or (_attach_any and _attach_mode == 2):
		return
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if is_instance_valid(att) and not bool(att.get("attached")):
			if bool(att.get("sits")):
				att.set("sits", false)
			if not bool(att.get("rigid")):
				att.set("rigid", true)


func _tick_universal_attach() -> void:
	var p := _find_player()
	if p == null:
		return
	var it := p.get_node_or_null(^"Interactor")
	if it == null:
		return
	var h: Variant = it.get("held")
	if not (h is RigidBody3D) or not is_instance_valid(h):
		return
	var body := h as RigidBody3D
	var att := body.get_node_or_null(^"Attachable")
	if att == null:
		if _attach_script_cache == null and ResourceLoader.exists(ATTACHABLE_SCRIPT):
			_attach_script_cache = load(ATTACHABLE_SCRIPT) as GDScript
		if _attach_script_cache == null:
			return
		att = _attach_script_cache.new()
		att.set_meta(META_AUTO_ATTACH, true)
		_apply_attach_mode(att)
		body.add_child(att)
	elif bool(att.get_meta(META_AUTO_ATTACH, false)) and not bool(att.get("attached")):
		_apply_attach_mode(att)


func _detach_aimed() -> void:
	var t := _tools()
	if t == null or not t.has_method("aim"):
		return
	var hit: Dictionary = t.call("aim")
	if hit.is_empty():
		_toast("Nothing aimed at")
		return
	var n := hit.get("collider") as Node
	while n:
		var att := n.get_node_or_null(^"Attachable")
		if att and bool(att.get("attached")) and att.has_method("detach"):
			att.call("detach")
			_toast("Detached %s" % n.name)
			return
		n = n.get_parent()
	_toast("Aimed object is not attached")


func _detach_all() -> void:
	var cnt := 0
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if is_instance_valid(att) and bool(att.get("attached")) and att.has_method("detach"):
			att.call("detach")
			cnt += 1
	_toast("Detached %d item(s)" % cnt)


func _update_attach_status() -> void:
	if _attach_status == null:
		return
	var mounted := 0
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if is_instance_valid(att) and bool(att.get("attached")):
			mounted += 1
	var p := _find_player()
	var held_name := "none"
	if p:
		var it := p.get_node_or_null(^"Interactor")
		var h: Variant = it.get("held") if it else null
		if h is Node and is_instance_valid(h):
			held_name = str((h as Node).name)
	_attach_status.text = "Status: %s   ·   Currently holding: %s   ·   Mounted items in world: %d" % [
		"ENABLED" if _attach_any else "Disabled", held_name, mounted]
	if is_instance_valid(_bat_status_lbl):
		var v := _find_vehicle()
		if v == null:
			_bat_status_lbl.text = "Active Vehicle Battery: No vehicle nearby (%s)." % ("Fix ON" if _fix_battery else "Fix OFF")
		else:
			var bn := v.get_node_or_null(^"Battery")
			if bn == null:
				_bat_status_lbl.text = "Active Vehicle Battery: Vehicle has no battery slot."
			elif not bool(bn.get("mounted")):
				_bat_status_lbl.text = "Active Vehicle Battery: NOT MOUNTED (Install battery under hood)."
			else:
				var pct := roundi(_get_battery_charge(bn) * 100.0)
				_bat_status_lbl.text = "Active Vehicle Battery: %d%%   ·   Engine: %s   ·   Lights: %s" % [
					pct,
					"Running (charging)" if bool(v.get("engine_on")) else "Off",
					"ON" if bool(v.get("lights_on")) else "Off"]


# ==================================================================
# TAB 5 — MENU & HUD SETTINGS (SCALE, HOTKEYS, ACCENT & HUD EDITOR)
# ==================================================================

func _build_settings_page() -> Control:
	var page := HBoxContainer.new()
	page.clip_contents = true
	page.add_theme_constant_override("separation", 14)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 10)
	page.add_child(left_col)

	var left := _make_section_panel(left_col,
		"Menu Scale & Hotkeys",
		"Resize the menu cleanly, change your open/close or Delete hotkeys, and customize your driving HUD.")

	# UI Scale card
	var sc_box := PanelContainer.new()
	_register_accent_sub_panel(sc_box)
	left.add_child(sc_box)
	var sc_col := VBoxContainer.new()
	sc_col.add_theme_constant_override("separation", 6)
	sc_box.add_child(sc_col)

	var sc_head := HBoxContainer.new()
	sc_col.add_child(sc_head)
	var sc_lbl := Label.new()
	sc_lbl.text = "Menu Scale Size"
	sc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_lbl.add_theme_font_size_override("font_size", 13)
	sc_head.add_child(sc_lbl)
	_scale_val_lbl = Label.new()
	_scale_val_lbl.text = "100%"
	_scale_val_lbl.add_theme_font_size_override("font_size", 13)
	sc_head.add_child(_scale_val_lbl)

	_scale_slider = HSlider.new()
	_scale_slider.min_value = 0.70
	_scale_slider.max_value = 1.40
	_scale_slider.step = 0.05
	_scale_slider.value = _ui_scale
	_scale_slider.value_changed.connect(func(v: float) -> void:
		_scale_val_lbl.text = "%d%%" % roundi(v * 100.0)
		if not _scale_syncing:
			_set_ui_scale(v, false))
	_scale_slider.drag_ended.connect(func(_changed: bool) -> void:
		_set_ui_scale(_scale_slider.value, true))
	sc_col.add_child(_scale_slider)

	var sc_presets := HBoxContainer.new()
	sc_presets.add_theme_constant_override("separation", 5)
	sc_col.add_child(sc_presets)
	for pct: int in [75, 85, 100, 115, 125, 135]:
		var sv := float(pct) / 100.0
		_make_action_btn(sc_presets, "%d%%" % pct, func() -> void: _set_ui_scale(sv, true), false, 28)

	# Hotkeys card
	var hk_box := PanelContainer.new()
	_register_accent_sub_panel(hk_box)
	left.add_child(hk_box)
	var hk_col := VBoxContainer.new()
	hk_col.add_theme_constant_override("separation", 8)
	hk_box.add_child(hk_col)

	var hk_row := HBoxContainer.new()
	hk_row.add_theme_constant_override("separation", 8)
	hk_col.add_child(hk_row)
	_menu_rebind_btn = _make_action_btn(hk_row, "", func() -> void:
		_rebind_target = "" if _rebind_target == "menu" else "menu"
		_refresh_all_bind_buttons(), false, 34)
	var hk_rst := _make_action_btn(hk_row, "Reset F10", func() -> void:
		_rebind_target = ""
		_menu_bind_kind = "key"
		_menu_bind_code = KEY_F10
		_menu_insert_backup = true
		_save_config()
		_refresh_header_text()
		_refresh_all_bind_buttons()
		_toast("Menu hotkey reset to F10 (+ Insert)"), false, 34)
	hk_rst.size_flags_horizontal = Control.SIZE_SHRINK_END
	hk_rst.custom_minimum_size.x = 104

	_menu_backup_check = _make_toggle_card(hk_col,
		"Keep Insert Backup Hotkey",
		"Always allow pressing [Insert] alongside your primary menu key.",
		func(on: bool) -> void:
			_menu_insert_backup = on
			_save_config()
			_refresh_header_text())

	var del_row2 := HBoxContainer.new()
	del_row2.add_theme_constant_override("separation", 8)
	hk_col.add_child(del_row2)
	_del_rebind_btn2 = _make_action_btn(del_row2, "", func() -> void:
		_rebind_target = "" if _rebind_target == "delete" else "delete"
		_refresh_all_bind_buttons(), false, 34)
	var del_rst2 := _make_action_btn(del_row2, "Reset Del", func() -> void:
		_rebind_target = ""
		_del_bind_kind = "key"
		_del_bind_code = KEY_DELETE
		_del_enabled = true
		_save_config()
		_refresh_all_bind_buttons()
		_toast("Delete-Aimed hotkey reset to Delete"), false, 34)
	del_rst2.size_flags_horizontal = Control.SIZE_SHRINK_END
	del_rst2.custom_minimum_size.x = 104

	_make_action_btn(left, "Open Interactive HUD Editor", _enter_hud_editor, true, 36)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	page.add_child(right_col)

	var right := _make_section_panel(right_col,
		"GUI Accent Color",
		"Pick a preset color or tune exact RGB / Hex values for borders, toggles, and active HUD highlights.")

	var sw_lbl := Label.new()
	sw_lbl.text = "Preset Color Swatches:"
	sw_lbl.add_theme_font_size_override("font_size", 13)
	right.add_child(sw_lbl)

	var swatches := GridContainer.new()
	swatches.columns = 3
	swatches.add_theme_constant_override("h_separation", 6)
	swatches.add_theme_constant_override("v_separation", 6)
	right.add_child(swatches)
	for pair: Array in ACCENT_PRESETS:
		var pname := str(pair[0])
		var pcol: Color = pair[1]
		var sb := Button.new()
		sb.text = pname
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.custom_minimum_size.y = 32
		sb.add_theme_font_size_override("font_size", 12)
		var fg := Color.BLACK if pcol.get_luminance() > 0.52 else Color.WHITE
		sb.add_theme_stylebox_override("normal", _flat(pcol * Color(0.85, 0.85, 0.85, 1.0), Color(1, 1, 1, 0.25), 6, 1, 4))
		sb.add_theme_stylebox_override("hover", _flat(pcol, Color.WHITE, 6, 1, 4))
		sb.add_theme_stylebox_override("pressed", _flat(pcol * Color(0.65, 0.65, 0.65, 1.0), Color.WHITE, 6, 1, 4))
		sb.add_theme_color_override("font_color", fg)
		sb.add_theme_color_override("font_hover_color", fg)
		sb.add_theme_color_override("font_pressed_color", fg)
		sb.pressed.connect(func() -> void: _set_accent_color(pcol, true))
		swatches.add_child(sb)

	var sep := HSeparator.new()
	right.add_child(sep)

	var cust_lbl := Label.new()
	cust_lbl.text = "Custom RGB & Hex Color:"
	cust_lbl.add_theme_font_size_override("font_size", 13)
	right.add_child(cust_lbl)

	_color_sliders.clear()
	_color_vals.clear()
	var chan_names := ["Red", "Green", "Blue"]
	for ci in 3:
		var crow := HBoxContainer.new()
		crow.add_theme_constant_override("separation", 8)
		right.add_child(crow)
		var cl := Label.new()
		cl.text = chan_names[ci]
		cl.custom_minimum_size.x = 52
		crow.add_child(cl)
		var cs := HSlider.new()
		cs.min_value = 0.0
		cs.max_value = 255.0
		cs.step = 1.0
		cs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		crow.add_child(cs)
		var cv := Label.new()
		cv.custom_minimum_size.x = 36
		cv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		crow.add_child(cv)
		_color_sliders.append(cs)
		_color_vals.append(cv)
		cs.value_changed.connect(func(_v: float) -> void:
			if _color_syncing:
				return
			var nc := Color(
				_color_sliders[0].value / 255.0,
				_color_sliders[1].value / 255.0,
				_color_sliders[2].value / 255.0,
				1.0)
			_set_accent_color(nc, true))

	var hex_row := HBoxContainer.new()
	hex_row.add_theme_constant_override("separation", 8)
	right.add_child(hex_row)
	var hl := Label.new()
	hl.text = "Hex:"
	hl.custom_minimum_size.x = 52
	hex_row.add_child(hl)
	_hex_edit = LineEdit.new()
	_hex_edit.placeholder_text = "#FF942E"
	_hex_edit.custom_minimum_size.x = 110
	_hex_edit.text_submitted.connect(func(txt: String) -> void:
		var cleaned := txt.strip_edges()
		if not cleaned.begins_with("#"):
			cleaned = "#" + cleaned
		if cleaned.is_valid_html_color():
			var hc := Color.html(cleaned)
			hc.a = 1.0
			_set_accent_color(hc, true)
		else:
			_toast("Invalid hex color (example: #33CCFF)"))
	hex_row.add_child(_hex_edit)

	_color_swatch_preview = PanelContainer.new()
	_color_swatch_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_color_swatch_preview.custom_minimum_size.y = 32
	hex_row.add_child(_color_swatch_preview)

	var rst_col := Button.new()
	rst_col.text = "Reset Default"
	rst_col.pressed.connect(func() -> void: _set_accent_color(DEFAULT_ACCENT, true))
	hex_row.add_child(rst_col)

	return page


func _refresh_settings_tab() -> void:
	_scale_syncing = true
	if _scale_slider:
		_scale_slider.set_value_no_signal(_ui_scale)
	if _scale_val_lbl:
		_scale_val_lbl.text = "%d%%" % roundi(_ui_scale * 100.0)
	_scale_syncing = false
	if _menu_backup_check:
		_set_pill_state(_menu_backup_check, _menu_insert_backup)
	if _menu_rebind_btn:
		if _rebind_target == "menu":
			_menu_rebind_btn.text = "Press any key or mouse button... (Esc to cancel)"
			_menu_rebind_btn.add_theme_color_override("font_color", _accent)
		else:
			_menu_rebind_btn.text = "Menu Hotkey:  %s   (click to change)" % _format_bind(_menu_bind_kind, _menu_bind_code)
			_menu_rebind_btn.remove_theme_color_override("font_color")
	if _del_rebind_btn2:
		if _rebind_target == "delete":
			_del_rebind_btn2.text = "Press any key or mouse button... (Esc to cancel)"
			_del_rebind_btn2.add_theme_color_override("font_color", _accent)
		else:
			var d_stat := "" if _del_enabled else " [OFF]"
			_del_rebind_btn2.text = "Delete-Aimed Hotkey:  %s%s   (click to change)" % [_format_bind(_del_bind_kind, _del_bind_code), d_stat]
			_del_rebind_btn2.remove_theme_color_override("font_color")
	_sync_color_controls()


func _sync_color_controls() -> void:
	if _color_sliders.size() < 3:
		return
	_color_syncing = true
	var r8 := clampi(roundi(_accent.r * 255.0), 0, 255)
	var g8 := clampi(roundi(_accent.g * 255.0), 0, 255)
	var b8 := clampi(roundi(_accent.b * 255.0), 0, 255)
	var vals := [r8, g8, b8]
	for i in 3:
		_color_sliders[i].value = float(vals[i])
		_color_vals[i].text = str(vals[i])
	if _hex_edit and not _hex_edit.has_focus():
		_hex_edit.text = "#" + _accent.to_html(false).to_upper()
	if _color_swatch_preview:
		_color_swatch_preview.add_theme_stylebox_override("panel", _flat(_accent, Color.WHITE, 6, 1, 4))
	_color_syncing = false


func _on_viewport_resized() -> void:
	_layout_hud_widgets()
	_apply_ui_scale()


func _set_ui_scale(new_scale: float, persist: bool) -> void:
	_ui_scale = clampf(snappedf(new_scale, 0.05), 0.70, 1.40)
	_apply_ui_scale()
	_refresh_settings_tab()
	if persist:
		_save_config()


func _apply_ui_scale() -> void:
	if not is_instance_valid(_panel):
		return
	var vs := get_viewport().get_visible_rect().size
	if vs.x > 100.0 and vs.y > 100.0:
		var base_sz := Vector2(
			minf(PANEL_SIZE.x, maxf(vs.x * 0.94, 720.0)),
			minf(PANEL_SIZE.y, maxf(vs.y * 0.92, 460.0)))
		_panel.custom_minimum_size = base_sz
		_panel.size = _panel.get_combined_minimum_size().max(base_sz)
	_center_panel_scaled()


func _center_panel_scaled() -> void:
	if not is_instance_valid(_panel):
		return
	var vs := get_viewport().get_visible_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		return
	var want_s := clampf(_ui_scale, 0.70, 1.40)
	var p_sz := _panel.size
	if p_sz.x < 10.0 or p_sz.y < 10.0:
		p_sz = _panel.custom_minimum_size
	var max_fit := minf((vs.x * 0.97) / maxf(p_sz.x, 1.0), (vs.y * 0.95) / maxf(p_sz.y, 1.0))
	var eff_s := minf(want_s, maxf(max_fit, 0.45))
	_panel.pivot_offset = Vector2.ZERO
	_panel.scale = Vector2(eff_s, eff_s)
	var scaled_sz := p_sz * eff_s
	_panel.position = Vector2(
		maxf((vs.x - scaled_sz.x) * 0.5, 4.0),
		maxf((vs.y - scaled_sz.y) * 0.5, 4.0))


func _set_accent_color(new_col: Color, persist: bool) -> void:
	_accent = Color(clampf(new_col.r, 0.05, 1.0), clampf(new_col.g, 0.05, 1.0), clampf(new_col.b, 0.05, 1.0), 1.0)
	_apply_accent_theme()
	_sync_color_controls()
	if persist:
		_save_config()


func _style_spawn_button() -> void:
	var fg := Color.BLACK if _accent.get_luminance() > 0.45 else Color.WHITE
	for sb: Button in [_spawn_btn, _mod_spawn_btn]:
		if not is_instance_valid(sb):
			continue
		sb.add_theme_stylebox_override("normal", _flat(_accent * Color(0.84, 0.84, 0.84, 1.0)))
		sb.add_theme_stylebox_override("hover", _flat(_accent))
		sb.add_theme_stylebox_override("pressed", _flat(_accent * Color(0.62, 0.62, 0.62, 1.0)))
		sb.add_theme_color_override("font_color", fg)
		sb.add_theme_color_override("font_hover_color", fg)
		sb.add_theme_color_override("font_pressed_color", fg)


func _build_console_page() -> Control:
	var page := VBoxContainer.new()
	page.clip_contents = true
	page.add_theme_constant_override("separation", 10)

	var hdr := _make_section_panel(page,
		"Live Game & Mod Console",
		"Shows live Godot, game, and mod errors/warnings from this session. Saved cleanly to %APPDATA%\\TLD\\mods\\tldmm_console.log (replaced every startup).")

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	hdr.add_child(bar)

	_console_stats_lbl = Label.new()
	_console_stats_lbl.text = "0 Errors · 0 Warnings · 0 Lines"
	_console_stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_console_stats_lbl.add_theme_font_size_override("font_size", 13)
	bar.add_child(_console_stats_lbl)

	for fpair: Array in [["error", "Errors"], ["warn", "Warnings"], ["mod", "Mod"], ["info", "Game/Info"]]:
		var fk := str(fpair[0])
		var fb := Button.new()
		fb.text = str(fpair[1])
		fb.toggle_mode = true
		fb.button_pressed = bool(_console_filters.get(fk, true))
		fb.focus_mode = Control.FOCUS_NONE
		fb.custom_minimum_size = Vector2(76, 30)
		fb.add_theme_font_size_override("font_size", 12)
		fb.toggled.connect(func(on: bool) -> void:
			_console_filters[fk] = on
			_style_pill(fb)
			fb.text = str(fpair[1])
			_render_console_view())
		bar.add_child(fb)
		_console_filter_btns[fk] = fb
		_toggle_pills.append(fb)
		_style_pill(fb)
		fb.text = str(fpair[1])

	var tools_row := HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 8)
	hdr.add_child(tools_row)

	_console_search = LineEdit.new()
	_console_search.placeholder_text = "Filter console lines (e.g. ERROR, save, car01, mod_menu)..."
	_console_search.clear_button_enabled = true
	_console_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_console_search.text_changed.connect(func(_t: String) -> void: _render_console_view())
	tools_row.add_child(_console_search)

	var b_ref := _make_action_btn(tools_row, "Refresh Log", func() -> void:
		if _console_logger == null:
			_sync_godot_file_log()
		_flush_console_entries()
		_render_console_view(), false, 32)
	b_ref.size_flags_horizontal = Control.SIZE_SHRINK_END
	b_ref.custom_minimum_size.x = 100

	var b_cpy := _make_action_btn(tools_row, "Copy All", func() -> void:
		if is_instance_valid(_console_rich):
			DisplayServer.clipboard_set(_console_rich.get_parsed_text())
			_toast("Copied console log to clipboard!"), true, 32)
	b_cpy.size_flags_horizontal = Control.SIZE_SHRINK_END
	b_cpy.custom_minimum_size.x = 90

	var b_clr := _make_action_btn(tools_row, "Clear", func() -> void:
		_console_entries.clear()
		_console_err_count = 0
		_console_warn_count = 0
		_render_console_view(), false, 32)
	b_clr.size_flags_horizontal = Control.SIZE_SHRINK_END
	b_clr.custom_minimum_size.x = 70

	var b_open := _make_action_btn(tools_row, "Open Log Folder", func() -> void:
		var abs_dir := ProjectSettings.globalize_path("user://mods")
		DirAccess.make_dir_recursive_absolute(abs_dir)
		OS.shell_open(abs_dir), false, 32)
	b_open.size_flags_horizontal = Control.SIZE_SHRINK_END
	b_open.custom_minimum_size.x = 128

	var log_box := PanelContainer.new()
	log_box.clip_contents = true
	log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_box.add_theme_stylebox_override("panel",
		_flat(Color(0.035, 0.04, 0.052, 0.99), Color(1, 1, 1, 0.14), 8, 1, 10))
	page.add_child(log_box)

	_console_rich = RichTextLabel.new()
	_console_rich.bbcode_enabled = true
	_console_rich.selection_enabled = true
	_console_rich.scroll_following = true
	_console_rich.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_console_rich.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_console_rich.add_theme_font_size_override("normal_font_size", 12)
	log_box.add_child(_console_rich)

	return page


func _init_console_logger() -> void:
	DirAccess.make_dir_recursive_absolute("user://mods")
	_console_file = FileAccess.open(CONSOLE_LOG_PATH, FileAccess.WRITE)
	if _console_file != null:
		_console_file.store_line("=== TLD Mod Menu v%s Session Log | Started %s | Engine %s ===" % [
			VERSION,
			Time.get_datetime_string_from_system(false, true),
			str(Engine.get_version_info().get("string", "4.8"))])
		_console_file.flush()

	if ClassDB.class_exists(&"Logger") and OS.has_method("add_logger"):
		var l_scr := GDScript.new()
		l_scr.source_code = """extends Logger
var owner_menu: Object = null
func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array) -> void:
	if owner_menu == null or not is_instance_valid(owner_menu):
		return
	var lvl := "WARNING" if error_type == 1 else ("SCRIPT ERROR" if error_type == 2 else ("SHADER ERROR" if error_type == 3 else "ERROR"))
	var msg := rationale if rationale != "" else code
	if code != "" and rationale != "" and code != rationale:
		msg = "%s: %s" % [code, rationale]
	if file != "":
		msg += "  (%s:%d %s)" % [file, line, function]
	owner_menu.call("_queue_console_entry", lvl, msg)

func _log_message(message: String, error: bool) -> void:
	if owner_menu == null or not is_instance_valid(owner_menu):
		return
	var clean := message.strip_edges(false, true)
	if clean == "":
		return
	var lvl := "ERROR" if error else ("WARNING" if clean.begins_with("WARNING:") else ("MOD" if clean.contains("[TLD Mod Menu]") else "INFO"))
	owner_menu.call("_queue_console_entry", lvl, clean)
"""
		if l_scr.reload() == OK:
			var l_inst: Variant = l_scr.new()
			if l_inst is RefCounted:
				(l_inst as RefCounted).set("owner_menu", self)
				OS.call("add_logger", l_inst)
				_console_logger = l_inst as RefCounted
	_sync_godot_file_log()


func _queue_console_entry(lvl: String, text: String) -> void:
	var ts := Time.get_time_string_from_system(false)
	_console_mutex.lock()
	if _console_pending.size() < 400:
		_console_pending.append({"ts": ts, "lvl": lvl, "text": text})
	_console_mutex.unlock()


func _sync_godot_file_log() -> void:
	var gp := "user://logs/godot.log"
	if not FileAccess.file_exists(gp):
		return
	var f := FileAccess.open(gp, FileAccess.READ)
	if f == null:
		return
	var f_len := f.get_length()
	if f_len < _console_godot_offset:
		_console_godot_offset = 0
	if f_len == _console_godot_offset:
		f.close()
		return
	f.seek(_console_godot_offset)
	var chunk := f.get_as_text()
	_console_godot_offset = int(f.get_position())
	f.close()
	for raw_ln: String in chunk.split("\n", false):
		var ln := raw_ln.strip_edges(false, true)
		if ln == "":
			continue
		if _console_seen_raw.has(ln):
			continue
		_console_seen_raw[ln] = true
		var lvl := "INFO"
		if ln.begins_with("SCRIPT ERROR:") or ln.begins_with("ERROR:") or ln.begins_with("SHADER ERROR:"):
			lvl = "ERROR"
		elif ln.begins_with("WARNING:"):
			lvl = "WARNING"
		elif "[TLD Mod Menu]" in ln:
			lvl = "MOD"
		else:
			continue
		_queue_console_entry(lvl, ln)


func _flush_console_entries() -> void:
	_console_mutex.lock()
	if _console_pending.is_empty():
		_console_mutex.unlock()
		return
	var batch := _console_pending.duplicate()
	_console_pending.clear()
	_console_mutex.unlock()

	for rec: Dictionary in batch:
		var ts := str(rec.get("ts", ""))
		var lvl := str(rec.get("lvl", "INFO"))
		var msg := str(rec.get("text", ""))
		_console_seen_raw[msg] = true
		if "ERROR" in lvl:
			_console_err_count += 1
		elif lvl == "WARNING":
			_console_warn_count += 1
		_console_entries.append(rec)
		if _console_entries.size() > 800:
			_console_entries.remove_at(0)
		if _console_file != null:
			_console_file.store_line("[%s] [%s] %s" % [ts, lvl, msg])
		_console_dirty = true
	if _console_file != null:
		_console_file.flush()


func _refresh_console_tab() -> void:
	if _console_logger == null:
		_sync_godot_file_log()
	_flush_console_entries()
	_render_console_view()


func _render_console_view() -> void:
	_console_dirty = false
	if is_instance_valid(_console_stats_lbl):
		_console_stats_lbl.text = "%d Errors  ·  %d Warnings  ·  %d Total Captured" % [
			_console_err_count, _console_warn_count, _console_entries.size()]
		_console_stats_lbl.add_theme_color_override("font_color",
			Color("#FF6B7A") if _console_err_count > 0 else (Color("#FFC857") if _console_warn_count > 0 else Color(0.85, 0.90, 0.96)))
	if not is_instance_valid(_console_rich):
		return
	var q := _console_search.text.strip_edges().to_lower() if is_instance_valid(_console_search) else ""
	var lines: PackedStringArray = []
	for rec: Dictionary in _console_entries:
		var lvl := str(rec.get("lvl", "INFO"))
		var fk := "error" if "ERROR" in lvl else ("warn" if lvl == "WARNING" else ("mod" if lvl == "MOD" else "info"))
		if not bool(_console_filters.get(fk, true)):
			continue
		var txt := str(rec.get("text", ""))
		if q != "" and not txt.to_lower().contains(q) and not lvl.to_lower().contains(q):
			continue
		var esc := txt.replace("[", "[lb]").replace("]", "[rb]")
		var col_hex := "#FF5E6C" if fk == "error" else ("#FFC857" if fk == "warn" else ("#" + _accent.to_html(false).to_upper() if fk == "mod" else "#C6CEDB"))
		lines.append("[color=#7F8A9C][%s][/color] [color=%s][b][%s][/b] %s[/color]" % [str(rec.get("ts", "")), col_hex, lvl, esc])
	if lines.is_empty():
		_console_rich.text = "[color=#7F8A9C]No log entries match the current filter yet. Errors, warnings, and mod diagnostics will appear here automatically.[/color]"
	else:
		_console_rich.text = "\n".join(lines)


func _apply_accent_theme() -> void:
	if is_instance_valid(_panel):
		_panel.add_theme_stylebox_override("panel",
			_flat(Color(0.075, 0.08, 0.095, 0.97), _accent * Color(1, 1, 1, 0.58), 10, 1, 14))
	for lbl in _accent_labels:
		if is_instance_valid(lbl):
			lbl.add_theme_color_override("font_color", _accent)
	for sp in _accent_sub_panels:
		if is_instance_valid(sp):
			sp.add_theme_stylebox_override("panel",
				_flat(Color(0.095, 0.102, 0.128, 0.96), _accent * Color(1, 1, 1, 0.42), 7, 1, 9))
	for sc in _section_cards:
		if is_instance_valid(sc):
			sc.add_theme_stylebox_override("panel",
				_flat(Color(0.058, 0.064, 0.080, 0.98), Color(1, 1, 1, 0.10), 10, 1, 14))
	for pill in _toggle_pills:
		if is_instance_valid(pill):
			var prev_txt := pill.text
			_style_pill(pill)
			if pill.has_meta(&"tldmm_keep_lbl") or pill in _console_filter_btns.values():
				pill.text = prev_txt
	for sb in _styled_buttons:
		_style_action_btn(sb)
	_style_spawn_button()
	if is_instance_valid(_nos_dial_widget):
		_nos_dial_widget.accent_color = _accent
		_nos_dial_widget.queue_redraw()
	_card_styles.clear()
	for holder_cards in [_grid, _mod_cards]:
		if holder_cards is GridContainer and is_instance_valid(holder_cards):
			for c in (holder_cards as GridContainer).get_children():
				if c is Button:
					var cb := c as Button
					cb.add_theme_stylebox_override("normal", _card_style("normal"))
					cb.add_theme_stylebox_override("hover", _card_style("hover"))
					cb.add_theme_stylebox_override("pressed", _card_style("pressed"))
					cb.add_theme_stylebox_override("hover_pressed", _card_style("pressed"))
		elif holder_cards is Dictionary:
			for mk: Variant in (holder_cards as Dictionary):
				var mb: Variant = (holder_cards as Dictionary)[mk]
				if mb is Button and is_instance_valid(mb):
					var cb2 := mb as Button
					cb2.add_theme_stylebox_override("normal", _card_style("normal"))
					cb2.add_theme_stylebox_override("hover", _card_style("hover"))
					cb2.add_theme_stylebox_override("pressed", _card_style("pressed"))
					cb2.add_theme_stylebox_override("hover_pressed", _card_style("pressed"))
	_layout_hud_widgets()


static func _format_bind(kind: String, code: int) -> String:
	if kind == "mouse":
		match code:
			MOUSE_BUTTON_LEFT: return "Left Mouse"
			MOUSE_BUTTON_RIGHT: return "Right Mouse"
			MOUSE_BUTTON_MIDDLE: return "Middle Mouse"
			MOUSE_BUTTON_XBUTTON1: return "Mouse Button 4"
			MOUSE_BUTTON_XBUTTON2: return "Mouse Button 5"
			_: return "Mouse Button %d" % code
	var s := OS.get_keycode_string(code as Key)
	return s if s != "" else ("Key %d" % code)


func _menu_hotkey_summary() -> String:
	var pri := _format_bind(_menu_bind_kind, _menu_bind_code)
	if _menu_insert_backup and not (_menu_bind_kind == "key" and _menu_bind_code == KEY_INSERT):
		return "%s or Insert" % pri
	return pri


func _refresh_header_text() -> void:
	if is_instance_valid(_ver_lbl):
		_ver_lbl.text = "   v%s   ·   %s to toggle   ·   Esc to close" % [VERSION, _menu_hotkey_summary()]


func _matches_menu_bind(event: InputEvent) -> bool:
	if _menu_bind_kind == "mouse":
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == _menu_bind_code:
			return true
	elif event is InputEventKey:
		var ek := event as InputEventKey
		if ek.keycode == _menu_bind_code or ek.physical_keycode == _menu_bind_code:
			return true
	if _menu_insert_backup and event is InputEventKey:
		var ek2 := event as InputEventKey
		if ek2.keycode == KEY_INSERT or ek2.physical_keycode == KEY_INSERT:
			return true
	return false


# ==================================================================
# TAB 5 — WORLD GENERATION, BIOMES, BUILDINGS & LOOT SCALING
# ==================================================================

func _build_world_page() -> Control:
	var page := HBoxContainer.new()
	page.clip_contents = true
	page.add_theme_constant_override("separation", 14)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 10)
	page.add_child(left_col)

	var left := _make_section_panel(left_col,
		"Biome Mode & World Setup",
		"Choose dynamic shifting across Snow, Grass, Desert, Dried Forest, and Flatlands — or lock the map to one biome per save.")

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	left.add_child(brow)
	var bl := Label.new()
	bl.text = "Biome Mode:"
	bl.custom_minimum_size.x = 100
	brow.add_child(bl)
	_world_biome_opt = OptionButton.new()
	_world_biome_opt.clip_text = true
	_world_biome_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for bm: Array in BIOME_MODES:
		_world_biome_opt.add_item(str(bm[1]))
	_world_biome_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < BIOME_MODES.size():
			_world_biome_mode = str(BIOME_MODES[idx][0])
			_save_config()
			_update_world_tab_status())
	brow.add_child(_world_biome_opt)

	_start_popup_check = _make_toggle_card(left,
		"Pre-Start World Setup Screen",
		"Show the Biome & Loot Setup popup whenever clicking Start on the main menu.",
		func(on: bool) -> void:
			_show_start_popup = on
			_save_config())

	_make_action_btn(left, "Apply Selected Biome Live to Current World", func() -> void:
		if _apply_biome_live():
			_toast("Applied %s biome live!" % _biome_mode_label(_world_biome_mode))
		else:
			_toast("Enter a world first — your choice is saved for next Start!"), true, 36)

	_world_status_lbl = Label.new()
	_world_status_lbl.modulate = Color(1, 1, 1, 0.72)
	_world_status_lbl.add_theme_font_size_override("font_size", 12)
	_world_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(_world_status_lbl)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	page.add_child(right_col)

	var right := _make_section_panel(right_col,
		"Buildings & Loot Multipliers",
		"Adjust roadside building density and building loot spawn frequency (0.50× to 5.00×).")

	# Building multiplier box
	var bldg_box := PanelContainer.new()
	_register_accent_sub_panel(bldg_box)
	right.add_child(bldg_box)
	var bldg_col := VBoxContainer.new()
	bldg_col.add_theme_constant_override("separation", 6)
	bldg_box.add_child(bldg_col)
	var bldg_hd := HBoxContainer.new()
	bldg_col.add_child(bldg_hd)
	var bh_l := Label.new()
	bh_l.text = "Building Spawn Frequency"
	bh_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bldg_hd.add_child(bh_l)
	_bldg_val_lbl = Label.new()
	_bldg_val_lbl.text = "1.00×"
	bldg_hd.add_child(_bldg_val_lbl)
	var bh_r := Button.new()
	bh_r.text = "↺ 1.0×"
	bh_r.flat = true
	bh_r.pressed.connect(func() -> void:
		_building_mult = 1.0
		_bldg_slider.value = 1.0
		_save_config()
		_update_world_tab_status())
	bldg_hd.add_child(bh_r)
	_bldg_slider = HSlider.new()
	_bldg_slider.min_value = 0.5
	_bldg_slider.max_value = 5.0
	_bldg_slider.step = 0.05
	_bldg_slider.value = _building_mult
	_bldg_slider.value_changed.connect(func(val: float) -> void:
		_building_mult = snappedf(val, 0.05)
		_bldg_val_lbl.text = "%.2f×" % _building_mult)
	_bldg_slider.drag_ended.connect(func(_c: bool) -> void:
		_save_config()
		_refresh_active_world_spawners()
		_update_world_tab_status())
	bldg_col.add_child(_bldg_slider)

	# Loot multiplier box
	var loot_box := PanelContainer.new()
	_register_accent_sub_panel(loot_box)
	right.add_child(loot_box)
	var loot_col := VBoxContainer.new()
	loot_col.add_theme_constant_override("separation", 6)
	loot_box.add_child(loot_col)
	var loot_hd := HBoxContainer.new()
	loot_col.add_child(loot_hd)
	var lh_l := Label.new()
	lh_l.text = "Loot Spawn Frequency"
	lh_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loot_hd.add_child(lh_l)
	_loot_val_lbl = Label.new()
	_loot_val_lbl.text = "1.00×"
	loot_hd.add_child(_loot_val_lbl)
	var lh_r := Button.new()
	lh_r.text = "↺ 1.0×"
	lh_r.flat = true
	lh_r.pressed.connect(func() -> void:
		_loot_mult = 1.0
		_loot_slider.value = 1.0
		_save_config()
		_refresh_active_world_spawners()
		_update_world_tab_status())
	loot_hd.add_child(lh_r)
	_loot_slider = HSlider.new()
	_loot_slider.min_value = 0.5
	_loot_slider.max_value = 5.0
	_loot_slider.step = 0.05
	_loot_slider.value = _loot_mult
	_loot_slider.value_changed.connect(func(val: float) -> void:
		_loot_mult = snappedf(val, 0.05)
		_loot_val_lbl.text = "%.2f×" % _loot_mult)
	_loot_slider.drag_ended.connect(func(_c: bool) -> void:
		_save_config()
		_refresh_active_world_spawners()
		_update_world_tab_status())
	loot_col.add_child(_loot_slider)

	var pre_row := HBoxContainer.new()
	pre_row.add_theme_constant_override("separation", 6)
	right.add_child(pre_row)
	for x_mult: float in [0.5, 1.0, 2.0, 3.0, 5.0]:
		var mv := x_mult
		var b := Button.new()
		b.text = "Both %.1f×" % mv
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			_building_mult = mv
			_loot_mult = mv
			_save_config()
			_refresh_world_tab()
			_refresh_active_world_spawners()
			_toast("Buildings & Loot set to %.1f×" % mv))
		pre_row.add_child(b)

	return page


func _biome_mode_label(key: String) -> String:
	for bm: Array in BIOME_MODES:
		if str(bm[0]) == key:
			return str(bm[1])
	return "Dynamic"


func _refresh_world_tab() -> void:
	if _world_biome_opt:
		for idx in BIOME_MODES.size():
			if str(BIOME_MODES[idx][0]) == _world_biome_mode:
				_world_biome_opt.select(idx)
				break
	if _start_popup_check:
		_set_pill_state(_start_popup_check, _show_start_popup)
	if _bldg_slider:
		_bldg_slider.set_value_no_signal(_building_mult)
	if _bldg_val_lbl:
		_bldg_val_lbl.text = "%.2f×" % _building_mult
	if _loot_slider:
		_loot_slider.set_value_no_signal(_loot_mult)
	if _loot_val_lbl:
		_loot_val_lbl.text = "%.2f×" % _loot_mult
	_update_world_tab_status()


func _update_world_tab_status() -> void:
	if not is_instance_valid(_world_status_lbl):
		return
	var w := _active_game_world()
	var w_txt := "In Main Menu (New Worlds use Mod Menu Default below)"
	if w != null:
		var cur_bm := _current_world_biome_mode()
		w_txt = "Active World Biome: %s (Seed: %s · saved separately per save)" % [_biome_mode_label(cur_bm), str(w.get("world_seed"))]
	_world_status_lbl.text = "%s\nNew-World / Selected Biome: %s   ·   Buildings: %.2f×   ·   Loot: %.2f×" % [
		w_txt, _biome_mode_label(_world_biome_mode), _building_mult, _loot_mult]


# ==================================================================
# PRE-START WORLD GENERATION MODAL (INTERCEPTS MAIN MENU "START")
# ==================================================================

func _build_start_world_modal() -> void:
	_start_modal_root = Control.new()
	_start_modal_root.name = "StartWorldModal"
	_start_modal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_start_modal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_start_modal_root.visible = false
	add_child(_start_modal_root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_start_modal_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_start_modal_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 390)
	_register_accent_sub_panel(panel)
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)

	var title := Label.new()
	title.text = "WORLD GENERATION SETUP"
	title.add_theme_font_size_override("font_size", 21)
	_register_accent_label(title)
	col.add_child(title)

	var sub := Label.new()
	sub.text = "Configure your biomes, building frequency, and loot spawn rate before generating the world:"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.modulate = Color(1, 1, 1, 0.78)
	sub.add_theme_font_size_override("font_size", 13)
	col.add_child(sub)

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	col.add_child(brow)
	var bl := Label.new()
	bl.text = "Biome Mode:"
	bl.custom_minimum_size.x = 135
	brow.add_child(bl)
	_start_biome_opt = OptionButton.new()
	_start_biome_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for bm: Array in BIOME_MODES:
		_start_biome_opt.add_item(str(bm[1]))
	_start_biome_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < BIOME_MODES.size():
			_world_biome_mode = str(BIOME_MODES[idx][0]))
	brow.add_child(_start_biome_opt)

	# Buildings slider
	var bl_box := VBoxContainer.new()
	bl_box.add_theme_constant_override("separation", 4)
	col.add_child(bl_box)
	var bl_hd := HBoxContainer.new()
	bl_box.add_child(bl_hd)
	var btitle := Label.new()
	btitle.text = "Building Frequency (0.5× – 5.0×)"
	btitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bl_hd.add_child(btitle)
	_start_bldg_lbl = Label.new()
	_start_bldg_lbl.text = "1.00×"
	bl_hd.add_child(_start_bldg_lbl)
	_start_bldg_slider = HSlider.new()
	_start_bldg_slider.min_value = 0.5
	_start_bldg_slider.max_value = 5.0
	_start_bldg_slider.step = 0.05
	_start_bldg_slider.value = _building_mult
	_start_bldg_slider.value_changed.connect(func(v: float) -> void:
		_building_mult = snappedf(v, 0.05)
		_start_bldg_lbl.text = "%.2f×" % _building_mult)
	bl_box.add_child(_start_bldg_slider)

	# Loot slider
	var lt_box := VBoxContainer.new()
	lt_box.add_theme_constant_override("separation", 4)
	col.add_child(lt_box)
	var lt_hd := HBoxContainer.new()
	lt_box.add_child(lt_hd)
	var ltitle := Label.new()
	ltitle.text = "Loot Frequency in Buildings (0.5× – 5.0×)"
	ltitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt_hd.add_child(ltitle)
	_start_loot_lbl = Label.new()
	_start_loot_lbl.text = "1.00×"
	lt_hd.add_child(_start_loot_lbl)
	_start_loot_slider = HSlider.new()
	_start_loot_slider.min_value = 0.5
	_start_loot_slider.max_value = 5.0
	_start_loot_slider.step = 0.05
	_start_loot_slider.value = _loot_mult
	_start_loot_slider.value_changed.connect(func(v: float) -> void:
		_loot_mult = snappedf(v, 0.05)
		_start_loot_lbl.text = "%.2f×" % _loot_mult)
	lt_box.add_child(_start_loot_slider)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	col.add_child(btn_row)
	var cancel_btn := Button.new()
	cancel_btn.text = "Cancel"
	cancel_btn.custom_minimum_size = Vector2(120, 42)
	cancel_btn.pressed.connect(_close_start_world_modal)
	btn_row.add_child(cancel_btn)
	var rst_btn := Button.new()
	rst_btn.text = "Reset 1.0×"
	rst_btn.custom_minimum_size = Vector2(110, 42)
	rst_btn.pressed.connect(func() -> void:
		_world_biome_mode = "dynamic"
		_building_mult = 1.0
		_loot_mult = 1.0
		_sync_start_world_modal())
	btn_row.add_child(rst_btn)
	var go_btn := Button.new()
	go_btn.text = "Generate & Start Drive"
	go_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go_btn.custom_minimum_size.y = 42
	go_btn.add_theme_stylebox_override("normal", _flat(_accent * Color(0.84, 0.84, 0.84, 1.0)))
	go_btn.add_theme_stylebox_override("hover", _flat(_accent))
	go_btn.add_theme_color_override("font_color", Color.BLACK)
	go_btn.pressed.connect(_start_world_from_modal)
	btn_row.add_child(go_btn)


func _hook_menu_start() -> void:
	var m := _menu()
	if m == null or not m.has_method("add_button"):
		return
	var in_main := int(m.get("IN_MAIN")) if "IN_MAIN" in m else 2
	m.call("add_button", "start", "Start", _on_menu_start_clicked, -100, false, in_main)
	_menu_start_hooked = true


func _on_menu_start_clicked() -> void:
	if _show_start_popup:
		_open_start_world_modal()
	else:
		var m := _menu()
		if m and m.has_method("start_game"):
			m.call("start_game")


func _sync_start_world_modal() -> void:
	if _start_biome_opt:
		for idx in BIOME_MODES.size():
			if str(BIOME_MODES[idx][0]) == _world_biome_mode:
				_start_biome_opt.select(idx)
				break
	if _start_bldg_slider:
		_start_bldg_slider.set_value_no_signal(_building_mult)
	if _start_bldg_lbl:
		_start_bldg_lbl.text = "%.2f×" % _building_mult
	if _start_loot_slider:
		_start_loot_slider.set_value_no_signal(_loot_mult)
	if _start_loot_lbl:
		_start_loot_lbl.text = "%.2f×" % _loot_mult


func _open_start_world_modal() -> void:
	if _open:
		close()
	_sync_start_world_modal()
	if is_instance_valid(_start_modal_root):
		_start_modal_root.visible = true


func _close_start_world_modal() -> void:
	if is_instance_valid(_start_modal_root):
		_start_modal_root.visible = false


func _start_world_from_modal() -> void:
	_close_start_world_modal()
	_save_config()
	_refresh_world_tab()
	var m := _menu()
	if m and m.has_method("start_game"):
		m.call("start_game")


# ==================================================================
# WORLD NODE INTERCEPTION, BIOMES, BUILDING & LOOT SCALING
# ==================================================================

func _active_game_world() -> Node:
	var cs := get_tree().current_scene
	if is_instance_valid(cs) and "world_seed" in cs and "menu_mode" in cs and not bool(cs.get("menu_mode")):
		return cs
	for t in get_tree().get_nodes_in_group(&"alapok_terrain"):
		if is_instance_valid(t) and t.get_parent() != null:
			var p := t.get_parent()
			if "menu_mode" in p and not bool(p.get("menu_mode")):
				return p
	return null


var _saves_loading_override := false


func _load_world_biomes_registry() -> void:
	_save_biome_map.clear()
	_seed_biome_map.clear()
	var cfg := ConfigFile.new()
	if cfg.load(WORLD_BIOMES_PATH) != OK:
		return
	if cfg.has_section("saves"):
		for k: String in cfg.get_section_keys("saves"):
			_save_biome_map[k] = str(cfg.get_value("saves", k, ""))
	if cfg.has_section("seeds"):
		for k: String in cfg.get_section_keys("seeds"):
			_seed_biome_map[k] = str(cfg.get_value("seeds", k, ""))


func _save_world_biomes_registry() -> void:
	DirAccess.make_dir_recursive_absolute("user://mods")
	var cfg := ConfigFile.new()
	for k: Variant in _save_biome_map:
		cfg.set_value("saves", str(k), str(_save_biome_map[k]))
	for k: Variant in _seed_biome_map:
		cfg.set_value("seeds", str(k), str(_seed_biome_map[k]))
	cfg.save(WORLD_BIOMES_PATH)


func _is_valid_biome_key(k: String) -> bool:
	for bm: Array in BIOME_MODES:
		if str(bm[0]) == k:
			return true
	return false


func _current_world_biome_mode() -> String:
	var w := _active_game_world()
	if w != null:
		if w.has_meta(&"tldmm_world_biome"):
			return str(w.get_meta(&"tldmm_world_biome"))
		var terrain := w.get_node_or_null(^"Terrain")
		if terrain != null:
			var cur_gen: Variant = terrain.get("generator")
			if cur_gen is Resource and (cur_gen as Resource).has_meta(&"tldmm_applied_mode"):
				return str((cur_gen as Resource).get_meta(&"tldmm_applied_mode"))
		return "vanilla"
	return _active_save_biome if _active_save_biome != "" else _world_biome_mode


func _hook_saves_signals() -> void:
	if _saves_hooked:
		return
	var saves := get_node_or_null(^"/root/Saves")
	if saves == null:
		return
	_saves_hooked = true
	if saves.has_signal(&"collecting"):
		saves.connect(&"collecting", Callable(self, "_on_saves_collecting"))
	if saves.has_signal(&"opening"):
		saves.connect(&"opening", Callable(self, "_on_saves_opening"))
	if saves.has_signal(&"restoring"):
		saves.connect(&"restoring", Callable(self, "_on_saves_restoring"))
	if saves.has_signal(&"saved"):
		saves.connect(&"saved", Callable(self, "_on_saves_saved"))
	if saves.has_signal(&"loaded"):
		saves.connect(&"loaded", Callable(self, "_on_saves_loaded"))


func _on_saves_collecting(extra: Dictionary) -> void:
	var scene := get_tree().current_scene
	extra["tldmm"] = _collect_save_state(scene)


func _on_saves_saved(save_name: String) -> void:
	var cur_bm := _current_world_biome_mode()
	if save_name != "":
		_save_biome_map[save_name.to_lower()] = cur_bm
	var w := _active_game_world()
	if w != null and "world_seed" in w:
		var ws := int(w.get("world_seed"))
		if ws != 0:
			_seed_biome_map[str(ws)] = cur_bm
	_save_world_biomes_registry()


func _on_saves_opening(extra: Dictionary) -> void:
	_pending_load_state = (extra.get("tldmm", {}) as Dictionary).duplicate(true) if extra.get("tldmm") is Dictionary else {}
	_pending_load_seed = int(extra.get("tld_seed", 0))
	var bm := str(_pending_load_state.get("biome_mode", extra.get("tldmm_biome_mode", "")))
	if bm == "" and _pending_load_seed != 0 and _seed_biome_map.has(str(_pending_load_seed)):
		bm = str(_seed_biome_map[str(_pending_load_seed)])
	_pending_load_biome = bm if (bm != "" and _is_valid_biome_key(bm)) else ""


func _on_saves_restoring(extra: Dictionary) -> void:
	var st: Dictionary = _pending_load_state.duplicate(true)
	if st.is_empty() and extra.get("tldmm") is Dictionary:
		st = (extra["tldmm"] as Dictionary).duplicate(true)
	_pending_load_state.clear()
	var root := get_tree().current_scene
	if root != null and not st.is_empty():
		_restore_save_state(st, root)


func _on_saves_loaded(save_name: String) -> void:
	var cur_bm := _current_world_biome_mode()
	if save_name != "":
		_save_biome_map[save_name.to_lower()] = cur_bm
	var w := _active_game_world()
	if w != null and "world_seed" in w:
		var ws := int(w.get("world_seed"))
		if ws != 0:
			_seed_biome_map[str(ws)] = cur_bm
	_save_world_biomes_registry()
	_update_world_tab_status()


func _collect_save_state(scene: Node) -> Dictionary:
	var out: Dictionary = {
		"biome_mode": _current_world_biome_mode(),
		"building_mult": _building_mult,
		"loot_mult": _loot_mult,
		"vehicles": {},
		"batteries_mounted": {},
		"batteries_loose": {},
		"batteries_loose_pos": [],
		"liquids": {},
		"items": [],
		"attached_vanilla": [],
	}
	if not is_instance_valid(scene):
		return out

	var veh_dict: Dictionary = out["vehicles"] as Dictionary
	var mbat_dict: Dictionary = out["batteries_mounted"] as Dictionary
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(v) or not (v == scene or scene.is_ancestor_of(v)):
			continue
		var vp := str(scene.get_path_to(v))
		var vrec: Dictionary = {}
		if v.has_meta(&"tldmm_garage_colors"):
			vrec["colors"] = (v.get_meta(&"tldmm_garage_colors", {}) as Dictionary).duplicate(true)
		if bool(v.get_meta(&"tldmm_clean", false)):
			vrec["clean"] = true
		if v.has_meta(META_MULT) or v.has_meta(META_GEAR_MULT) or v.has_meta(META_GEAR_COUNT) or v.has_meta(META_CUSTOM_RATIOS):
			vrec["tuning"] = {
				"mult": (_mult_of(v) as Dictionary).duplicate(true) if v.has_meta(META_MULT) else {},
				"gear_mult": (_gear_mult_of(v) as Dictionary).duplicate(true) if v.has_meta(META_GEAR_MULT) else {},
				"gear_count": int(v.get_meta(META_GEAR_COUNT, 0)),
				"custom_ratios": (v.get_meta(META_CUSTOM_RATIOS, []) as Array).duplicate(true),
			}
		if v.has_meta(&"tldmm_nos_dial"):
			vrec["nos_dial"] = _get_vehicle_nos_dial(v)
		if ("ignition" in v and bool(v.get("ignition"))) or bool(v.get_meta(&"tldmm_keep_ign", false)):
			vrec["ignition"] = bool(v.get("ignition")) if "ignition" in v else false
			vrec["keep_ign"] = bool(v.get_meta(&"tldmm_keep_ign", false))
		if not vrec.is_empty():
			veh_dict[vp] = vrec
		var bn := v.get_node_or_null(^"Battery")
		if bn != null:
			mbat_dict[vp] = _get_battery_charge(bn)

	var lbat_dict: Dictionary = out["batteries_loose"] as Dictionary
	var lbat_pos: Array = out["batteries_loose_pos"] as Array
	for pt in get_tree().get_nodes_in_group(&"vehicle_part"):
		if not is_instance_valid(pt) or pt.is_queued_for_deletion() or not (pt == scene or scene.is_ancestor_of(pt)):
			continue
		if str(pt.get("part_type")) == "car01_battery":
			var ch := _get_battery_charge(pt)
			lbat_dict[str(scene.get_path_to(pt))] = ch
			if pt is Node3D:
				lbat_pos.append([(pt as Node3D).global_position, ch])

	var liq_dict: Dictionary = out["liquids"] as Dictionary
	for rb in scene.find_children("*", "RigidBody3D", true, false):
		if rb.has_meta(&"liquid") and not _is_modded_item_node(rb):
			var lq: Variant = rb.get_meta(&"liquid")
			if lq is Dictionary and (str((lq as Dictionary).get("kind", "")) == "nitrogen" or bool(rb.get_meta(&"tldmm_custom_liquid", false))):
				liq_dict[str(scene.get_path_to(rb))] = (lq as Dictionary).duplicate(true)

	# Save all modded procedural items (NOS Bottle, Digital Dash, Modded Lights, Armored Safes)
	var items_arr: Array = out["items"] as Array
	var mod_seen: Dictionary = {}
	for grp: StringName in [&"tldmm_nos_bottle", &"tldmm_digital_dash", &"tldmm_mod_light", &"tldmm_mod_safe", &"tldmm_solar_panel"]:
		for n in get_tree().get_nodes_in_group(grp):
			if not is_instance_valid(n) or n.is_queued_for_deletion() or not (n is Node3D) or not scene.is_ancestor_of(n):
				continue
			var nid := n.get_instance_id()
			if mod_seen.has(nid):
				continue
			mod_seen[nid] = true
			var par := n.get_parent()
			var p_path := str(scene.get_path_to(par)) if par != null and (par == scene or scene.is_ancestor_of(par)) else "."
			var rec: Dictionary = {
				"node_name": str(n.name),
				"parent_path": p_path,
				"node_path": str(scene.get_path_to(n)),
				"local_xf": (n as Node3D).transform,
				"freeze": (n as RigidBody3D).freeze if n is RigidBody3D else false,
			}
			if n.is_in_group(&"tldmm_nos_bottle"):
				rec["kind"] = "nos_bottle"
				rec["liquid"] = (n.get_meta(&"liquid", {"kind": "nitrogen", "amount": NOS_BOTTLE_CAP}) as Dictionary).duplicate(true)
				rec["nos_dial"] = _get_nos_bottle_dial(n)
			elif n.is_in_group(&"tldmm_digital_dash"):
				rec["kind"] = "digital_dash"
				rec["dash_want_on"] = bool(n.get_meta(&"tldmm_dash_want_on", true))
			elif n.is_in_group(&"tldmm_solar_panel"):
				rec["kind"] = "solar_panel"
			elif n.is_in_group(&"tldmm_mod_light"):
				rec["kind"] = "light"
				rec["subkind"] = str(n.get_meta(&"tldmm_light_kind", "spot_light"))
				rec["light_want_on"] = bool(n.get_meta(&"tldmm_light_want_on", false))
				rec["light_color"] = n.get_meta(&"tldmm_light_color", Color.WHITE)
				rec["light_brightness"] = float(n.get_meta(&"tldmm_light_brightness", 1.0))
			elif n.is_in_group(&"tldmm_mod_safe"):
				rec["kind"] = "safe"
				rec["subkind"] = str(n.get_meta(&"tldmm_safe_kind", "safe_medium"))
				var sl := n.get_node_or_null(^"SafeLid")
				rec["door_open"] = float(sl.get("_target")) if sl != null else 0.0
				var c_list: Array = []
				var seen_cargo: Dictionary = {}
				var fo_s: Variant = _floating_origin_script()
				var row_map: Variant = _safe_riding.get(nid, {})
				if row_map is Dictionary:
					for iid: Variant in row_map as Dictionary:
						var row: Array = (row_map as Dictionary)[iid] as Array
						var ci_obj := instance_from_id(int(iid))
						if ci_obj is RigidBody3D and is_instance_valid(ci_obj as Object) and scene.is_ancestor_of(ci_obj as Node):
							var ci_rb := ci_obj as RigidBody3D
							var rxf := row[1] as Transform3D if (row.size() >= 2 and row[1] is Transform3D) else (n as Node3D).global_transform.affine_inverse() * ci_rb.global_transform
							seen_cargo[ci_rb.get_instance_id()] = true
							c_list.append(_serialize_safe_cargo_entry(ci_rb, rxf, scene))
				# Also capture unfrozen/loose items physically sitting inside the safe cavity when saved
				var s_box: AABB = n.get_meta(&"tldmm_safe_box", AABB(Vector3(-0.2, -0.2, -0.2), Vector3(0.4, 0.4, 0.4))) as AABB
				for rb_v in scene.find_children("*", "RigidBody3D", true, false):
					var lrb := rb_v as RigidBody3D
					if not is_instance_valid(lrb) or lrb == n or seen_cargo.has(lrb.get_instance_id()):
						continue
					if lrb.is_class("Vehicle") or lrb.has_meta(&"attached_to") or lrb.mass > 150.0:
						continue
					var loc_p := (n as Node3D).to_local(lrb.global_position)
					if s_box.grow(0.06).has_point(loc_p):
						var lxf := (n as Node3D).global_transform.affine_inverse() * lrb.global_transform
						c_list.append(_serialize_safe_cargo_entry(lrb, lxf, scene))
				if fo_s != null and (fo_s as Object).has_method("to_world_of"):
					rec["world_origin"] = (fo_s as Object).call("to_world_of", n, (n as Node3D).global_transform.origin)
				rec["cargo"] = c_list
			var att := n.get_node_or_null(^"Attachable")
			if att != null:
				rec["attached"] = bool(att.get("attached"))
				if bool(rec["attached"]):
					rec["att_data"] = _serialize_attach_node(att, scene)
			items_arr.append(rec)

	# Save Universal-Attached non-modded items so dynamically added Attachable stays mounted on load
	var av_arr: Array = out["attached_vanilla"] as Array
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if not is_instance_valid(att) or not bool(att.get("attached")):
			continue
		var prop := att.get_parent()
		if prop == null or not is_instance_valid(prop) or _is_modded_item_node(prop) or not scene.is_ancestor_of(prop):
			continue
		var adata := _serialize_attach_node(att, scene)
		adata["prop_path"] = str(scene.get_path_to(prop))
		av_arr.append(adata)

	return out


func _is_modded_item_node(n: Node) -> bool:
	return n.is_in_group(&"tldmm_nos_bottle") or n.is_in_group(&"tldmm_digital_dash") or n.is_in_group(&"tldmm_mod_light") or n.is_in_group(&"tldmm_mod_safe") or n.is_in_group(&"tldmm_solar_panel") or _is_ev_battery(n) or _is_ev_motor_part(n)


func _serialize_attach_node(att: Node, scene: Node) -> Dictionary:
	var tgt_path := str(att.get("target_path"))
	var tgt_v: Variant = att.get("_target")
	if tgt_v is Node and is_instance_valid(tgt_v as Object) and scene.is_ancestor_of(tgt_v as Node):
		tgt_path = str(scene.get_path_to(tgt_v as Node))
	return {
		"target_path": tgt_path,
		"point": att.get("point") if att.get("point") is Vector3 else Vector3.ZERO,
		"basis": att.get("_basis") if att.get("_basis") is Basis else Basis.IDENTITY,
		"local_basis": att.get("_local_basis") if att.get("_local_basis") is Basis else Basis.IDENTITY,
		"rigid": bool(att.get("rigid")),
		"sits": bool(att.get("sits")),
		"hang_at": att.get("hang_at") if att.get("hang_at") is Vector3 else Vector3.ZERO,
	}


func _floating_origin_script() -> Variant:
	if _fo_script_cache == null and ResourceLoader.exists("res://addons/alapok_core/floating_origin.gd"):
		_fo_script_cache = load("res://addons/alapok_core/floating_origin.gd")
	return _fo_script_cache


func _serialize_safe_cargo_entry(item: RigidBody3D, rel_xf: Transform3D, scene: Node) -> Dictionary:
	var desc := _describe_prop_for_save(item)
	desc["node_name"] = str(item.name)
	if str(item.get("part_type")) == "car01_battery" or _is_ev_battery(item):
		desc["battery_charge"] = _get_battery_charge(item)
	return {
		"path": str(scene.get_path_to(item)),
		"node_name": str(item.name),
		"rel_xf": rel_xf,
		"is_modded": _is_modded_item_node(item),
		"world_pos": item.global_position,
		"desc": desc,
	}


func _describe_prop_for_save(prop: Node) -> Dictionary:
	var rec: Dictionary = {}
	if _is_ev_battery(prop):
		rec["kind"] = "mod:ev_battery"
		rec["battery_charge"] = _get_battery_charge(prop)
	elif _is_ev_motor_part(prop):
		rec["kind"] = "mod:ev_motor"
	elif prop.is_in_group(&"tldmm_solar_panel"):
		rec["kind"] = "mod:solar_panel"
	elif prop.is_in_group(&"tldmm_nos_bottle"):
		rec["kind"] = "mod:nos_bottle"
		rec["liquid"] = (prop.get_meta(&"liquid", {}) as Dictionary).duplicate(true)
		rec["nos_dial"] = _get_nos_bottle_dial(prop)
	elif prop.is_in_group(&"tldmm_digital_dash"):
		rec["kind"] = "mod:digital_dash"
		rec["dash_want_on"] = bool(prop.get_meta(&"tldmm_dash_want_on", true))
	elif prop.is_in_group(&"tldmm_mod_light"):
		rec["kind"] = "mod:light"
		rec["light_kind"] = str(prop.get_meta(&"tldmm_light_kind", "spot_light"))
		rec["light_want_on"] = bool(prop.get_meta(&"tldmm_light_want_on", false))
		rec["light_color"] = prop.get_meta(&"tldmm_light_color", Color.WHITE)
		rec["light_brightness"] = float(prop.get_meta(&"tldmm_light_brightness", 1.0))
	elif prop.is_in_group(&"tldmm_mod_safe"):
		rec["kind"] = "mod:safe"
		rec["safe_kind"] = str(prop.get_meta(&"tldmm_safe_kind", "safe_medium"))
	elif prop.is_class("VehiclePart") or ("part_type" in prop and str(prop.get("part_type")) != ""):
		rec["kind"] = "vanilla:part"
		rec["part_type"] = str(prop.get("part_type"))
		rec["part_color"] = prop.get("part_color") if "part_color" in prop and prop.get("part_color") is Color else Color.WHITE
	else:
		rec["kind"] = "vanilla:scene"
		var sp := str(prop.scene_file_path)
		if prop.has_meta(&"tld_made"):
			var tm: Variant = prop.get_meta(&"tld_made")
			if tm is Array and (tm as Array).size() >= 1:
				rec["tld_made"] = (tm as Array).duplicate(true)
				if sp == "":
					sp = str((tm as Array)[0])
		rec["scene"] = sp
		if prop.has_meta(&"liquid") and prop.get_meta(&"liquid") is Dictionary:
			rec["liquid"] = (prop.get_meta(&"liquid", {}) as Dictionary).duplicate(true)
		if prop.has_meta(&"fl_on"):
			rec["fl_on"] = bool(prop.get_meta(&"fl_on"))
	return rec


func _apply_serialized_attach(att: Node, adata: Dictionary, root: Node) -> void:
	if not is_instance_valid(att):
		return
	att.set("rigid", bool(adata.get("rigid", true)))
	att.set("sits", bool(adata.get("sits", false)))
	att.set("hang_at", adata.get("hang_at", Vector3.ZERO))
	var tp := str(adata.get("target_path", ""))
	var pt := adata.get("point", Vector3.ZERO) as Vector3
	var bs := adata.get("basis", Basis.IDENTITY) as Basis
	var lb := adata.get("local_basis", Basis.IDENTITY) as Basis
	if tp != "":
		var tgt := root.get_node_or_null(NodePath(tp))
		if tgt == null:
			# Normalize relative path if root != current_scene in tests
			att.set("_target", null)
		else:
			att.set("_target", tgt)
			att.set("target_path", tp)
			att.set("point", pt)
			att.set("attached", true)
			att.set("_basis", bs)
			att.set("_local_basis", lb)
			var body := att.get_parent() as RigidBody3D
			if body:
				body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
				body.freeze = true
				body.linear_velocity = Vector3.ZERO
				body.angular_velocity = Vector3.ZERO
				body.set_meta(&"carry_frozen", true)
				body.set_meta(&"attached_to", tgt)
				if body.is_in_group(&"tldmm_mod_safe"):
					var ls: Variant = load("res://addons/alapok_core/layers.gd")
					var sl := (int(ls.get("PROPS")) | int(ls.get("INTERACT"))) if ls else (2 | 8)
					body.collision_layer |= sl
					if tgt is PhysicsBody3D:
						body.add_collision_exception_with(tgt as PhysicsBody3D)
			return
	att.call("_attach", tp, pt, bs)
	if bool(att.get("rigid")):
		att.set("_local_basis", lb)
	var b_after := att.get_parent() as RigidBody3D
	if b_after != null and b_after.is_in_group(&"tldmm_mod_safe"):
		var ls2: Variant = load("res://addons/alapok_core/layers.gd")
		b_after.collision_layer |= (int(ls2.get("PROPS")) | int(ls2.get("INTERACT"))) if ls2 else (2 | 8)


func _restore_save_state(st: Dictionary, root: Node) -> void:
	if not is_instance_valid(root) or st.is_empty():
		return
	_safe_resting.clear()
	_pending_safe_cargo.clear()

	# 1. Vehicles (clean, garage colors, tuning, NOS dial)
	var veh_dict: Variant = st.get("vehicles", {})
	if veh_dict is Dictionary:
		for vp: Variant in veh_dict as Dictionary:
			var v := root.get_node_or_null(NodePath(str(vp)))
			var vrec_v: Variant = (veh_dict as Dictionary)[vp]
			if v == null or not (vrec_v is Dictionary):
				continue
			var vrec := vrec_v as Dictionary
			if bool(vrec.get("clean", false)):
				_clean_vehicle_rust_and_dirt(v)
			if vrec.get("colors") is Dictionary and not (vrec["colors"] as Dictionary).is_empty():
				_apply_garage_colors_to_vehicle(v, (vrec["colors"] as Dictionary).duplicate(true))
			var t_v: Variant = vrec.get("tuning", {})
			if t_v is Dictionary and not (t_v as Dictionary).is_empty():
				var td := t_v as Dictionary
				_base_of(v)
				if td.get("mult") is Dictionary and not (td["mult"] as Dictionary).is_empty():
					v.set_meta(META_MULT, (td["mult"] as Dictionary).duplicate(true))
				if td.get("gear_mult") is Dictionary and not (td["gear_mult"] as Dictionary).is_empty():
					v.set_meta(META_GEAR_MULT, (td["gear_mult"] as Dictionary).duplicate(true))
				var gc := int(td.get("gear_count", 0))
				if gc > 0:
					_set_vehicle_gear_count(v, gc)
				if td.get("custom_ratios") is Array and not (td["custom_ratios"] as Array).is_empty():
					v.set_meta(META_CUSTOM_RATIOS, (td["custom_ratios"] as Array).duplicate(true))
				_apply_tuning(v)
			if vrec.has("nos_dial"):
				v.set_meta(&"tldmm_nos_dial", float(vrec.get("nos_dial", 0.60)))
			if vrec.has("keep_ign"):
				v.set_meta(&"tldmm_keep_ign", bool(vrec.get("keep_ign", false)))
			if vrec.has("ignition") and "ignition" in v:
				v.set("ignition", bool(vrec.get("ignition", false)))

	# 2. Mounted & loose batteries
	var mbat: Variant = st.get("batteries_mounted", {})
	if mbat is Dictionary:
		for vp: Variant in mbat as Dictionary:
			var v := root.get_node_or_null(NodePath(str(vp)))
			if v != null:
				_set_vehicle_battery_charge(v, float((mbat as Dictionary)[vp]))
				var bn := v.get_node_or_null(^"Battery")
				if bn != null:
					v.set_meta(&"tldmm_bat_was_mounted", bool(bn.get("mounted")))

	var matched_loose: Dictionary = {}
	var lbat: Variant = st.get("batteries_loose", {})
	if lbat is Dictionary:
		for lp: Variant in lbat as Dictionary:
			var pt := root.get_node_or_null(NodePath(str(lp)))
			if pt != null:
				_set_battery_charge_value(pt, float((lbat as Dictionary)[lp]))
				matched_loose[pt.get_instance_id()] = true
	var lbat_pos: Variant = st.get("batteries_loose_pos", [])
	if lbat_pos is Array and not (lbat_pos as Array).is_empty():
		for row_v: Variant in lbat_pos as Array:
			if not (row_v is Array) or (row_v as Array).size() < 2:
				continue
			var pos := (row_v as Array)[0] as Vector3
			var ch := float((row_v as Array)[1])
			var best_pt: Node = null
			var best_d := 2.0
			for pt in get_tree().get_nodes_in_group(&"vehicle_part"):
				if not is_instance_valid(pt) or matched_loose.has(pt.get_instance_id()) or not (pt is Node3D):
					continue
				if str(pt.get("part_type")) == "car01_battery":
					var d := (pt as Node3D).global_position.distance_to(pos)
					if d < best_d:
						best_d = d
						best_pt = pt
			if best_pt != null:
				_set_battery_charge_value(best_pt, ch)
				matched_loose[best_pt.get_instance_id()] = true

	# 3. Custom liquids (Nitrogen jerrycans, etc.)
	var liq_d: Variant = st.get("liquids", {})
	if liq_d is Dictionary:
		for lp: Variant in liq_d as Dictionary:
			var rb := root.get_node_or_null(NodePath(str(lp)))
			var lv: Variant = (liq_d as Dictionary)[lp]
			if rb != null and lv is Dictionary:
				rb.set_meta(&"liquid", (lv as Dictionary).duplicate(true))
				rb.set_meta(&"tldmm_custom_liquid", true)

	# 4. Pass 1: Respawn all modded items (Safes, NOS Bottles, Digital Dash, Modded Lights)
	var items_v: Variant = st.get("items", [])
	var spawned_recs: Array[Array] = []
	if items_v is Array:
		for rv: Variant in items_v as Array:
			if not (rv is Dictionary):
				continue
			var rec := rv as Dictionary
			var npath := str(rec.get("node_path", ""))
			var node: RigidBody3D = root.get_node_or_null(NodePath(npath)) as RigidBody3D if npath != "" else null
			var kind := str(rec.get("kind", ""))
			if node == null:
				if kind == "nos_bottle":
					var lq: Variant = rec.get("liquid", {})
					var amt := float((lq as Dictionary).get("amount", NOS_BOTTLE_CAP)) if lq is Dictionary else NOS_BOTTLE_CAP
					node = _create_nos_bottle_node(amt, float(rec.get("nos_dial", 0.60)))
				elif kind == "digital_dash":
					node = _create_digital_dash_node()
				elif kind == "solar_panel":
					node = _create_solar_panel_node()
				elif kind == "light":
					node = _create_mod_light_node(str(rec.get("subkind", "spot_light")))
				elif kind == "safe":
					node = _create_mod_safe_node(str(rec.get("subkind", "safe_medium")))
				if node == null:
					continue
				node.name = str(rec.get("node_name", node.name))
				var p_path := str(rec.get("parent_path", "."))
				var par := root.get_node_or_null(NodePath(p_path)) if p_path != "." and p_path != "" else root
				if par == null:
					par = root
				par.add_child(node)
			if rec.get("local_xf") is Transform3D:
				node.transform = rec["local_xf"] as Transform3D
			if rec.has("world_origin") and rec["world_origin"] is Vector3 and not bool(rec.get("attached", false)):
				var fo_r: Variant = _floating_origin_script()
				if fo_r != null and (fo_r as Object).has_method("to_local_of"):
					node.global_position = (fo_r as Object).call("to_local_of", node, rec["world_origin"] as Vector3) as Vector3
			if kind == "nos_bottle":
				if rec.get("liquid") is Dictionary:
					node.set_meta(&"liquid", (rec["liquid"] as Dictionary).duplicate(true))
				_set_nos_bottle_dial(node, float(rec.get("nos_dial", 0.60)), false)
			elif kind == "digital_dash":
				node.set_meta(&"tldmm_dash_want_on", bool(rec.get("dash_want_on", true)))
			elif kind == "light":
				if rec.get("light_color") is Color:
					node.set_meta(&"tldmm_light_color", rec["light_color"])
				node.set_meta(&"tldmm_light_brightness", float(rec.get("light_brightness", 1.0)))
				node.set_meta(&"tldmm_light_want_on", bool(rec.get("light_want_on", false)))
			elif kind == "safe":
				var d_open := float(rec.get("door_open", 0.0))
				var sl := node.get_node_or_null(^"SafeLid")
				if sl != null:
					sl.set("_target", d_open)
					sl.set("_amount", d_open)
					sl.set("_posed", -1.0)
					var u := sl.get_node_or_null(^"Usable")
					if u != null:
						u.set("on", d_open > 0.5)
			spawned_recs.append([node, rec])

	# 5. Pass 2: Restore attachments first so Safes are at exact attached transforms, then place Safe cargo
	for pair: Array in spawned_recs:
		var node := pair[0] as RigidBody3D
		var rec := pair[1] as Dictionary
		if bool(rec.get("attached", false)) and rec.get("att_data") is Dictionary:
			var att := node.get_node_or_null(^"Attachable")
			if att != null:
				_apply_serialized_attach(att, rec["att_data"] as Dictionary, root)

	var av_v: Variant = st.get("attached_vanilla", [])
	if av_v is Array:
		for av_item: Variant in av_v as Array:
			if not (av_item is Dictionary):
				continue
			var adata := av_item as Dictionary
			var pp := str(adata.get("prop_path", ""))
			var prop := root.get_node_or_null(NodePath(pp)) as RigidBody3D
			if prop == null:
				continue
			var att := prop.get_node_or_null(^"Attachable")
			if att == null:
				if _attach_script_cache == null and ResourceLoader.exists(ATTACHABLE_SCRIPT):
					_attach_script_cache = load(ATTACHABLE_SCRIPT) as GDScript
				if _attach_script_cache != null:
					att = _attach_script_cache.new()
					att.set_meta(META_AUTO_ATTACH, true)
					prop.add_child(att)
			if att != null:
				_apply_serialized_attach(att, adata, root)

	_sync_attached_bodies(true)

	# 6. Restore items inside Safes (retrying deferred tld_item_keeper spawns + fallback respawn if missing)
	for pair: Array in spawned_recs:
		var snode := pair[0] as RigidBody3D
		var srec := pair[1] as Dictionary
		if str(srec.get("kind", "")) != "safe" or not (srec.get("cargo") is Array):
			continue
		for cv: Variant in srec["cargo"] as Array:
			if not (cv is Dictionary):
				continue
			var cdict := cv as Dictionary
			if not _try_restore_safe_cargo_item(snode, cdict, root, false):
				_pending_safe_cargo.append({
					"safe_id": snode.get_instance_id(),
					"root_id": root.get_instance_id(),
					"rec": cdict.duplicate(true),
					"tries": 0,
				})

	_sync_safe_cargo(true)
	_tick_digital_dashboards()
	_tick_mod_lights()
	_post_restore_sync.call_deferred(root.get_instance_id())


func _try_restore_safe_cargo_item(safe: RigidBody3D, cdict: Dictionary, root: Node, allow_fallback: bool) -> bool:
	if not is_instance_valid(safe) or not is_instance_valid(root):
		return true
	var cpath := str(cdict.get("path", ""))
	var cname := str(cdict.get("node_name", ""))
	var desc: Variant = cdict.get("desc", {})
	var ci: RigidBody3D = root.get_node_or_null(NodePath(cpath)) as RigidBody3D if cpath != "" else null
	if ci == null and cname != "":
		var by_name := root.find_child(cname, true, false)
		if by_name is RigidBody3D and not (by_name as Node).has_meta(&"tldmm_in_safe"):
			ci = by_name as RigidBody3D
	if ci == null and allow_fallback and desc is Dictionary and not (desc as Dictionary).is_empty():
		var spawned := _instantiate_garage_preview_attachment(desc as Dictionary)
		if spawned is RigidBody3D:
			ci = spawned as RigidBody3D
			if cname != "":
				ci.name = cname
			var dd := desc as Dictionary
			if dd.get("liquid") is Dictionary:
				ci.set_meta(&"liquid", (dd["liquid"] as Dictionary).duplicate(true))
				ci.set_meta(&"tldmm_custom_liquid", true)
			if dd.has("fl_on"):
				ci.set_meta(&"fl_on", bool(dd["fl_on"]))
			if dd.has("battery_charge"):
				_set_battery_charge_value(ci, float(dd["battery_charge"]))
			if dd.get("tld_made") is Array and (dd["tld_made"] as Array).size() >= 2:
				var tm := dd["tld_made"] as Array
				ci.add_to_group(&"tld_made_item")
				ci.set_meta(&"tld_made", tm.duplicate(true))
			root.add_child(ci)
	if ci == null:
		return false
	var rxf := cdict.get("rel_xf", Transform3D.IDENTITY) as Transform3D if cdict.get("rel_xf") is Transform3D else Transform3D.IDENTITY
	ci.global_transform = safe.global_transform * rxf
	ci.reset_physics_interpolation()
	_safe_park_item(safe, ci, _attached_vehicle_of_prop(safe))
	return true


func _tick_pending_safe_cargo(force_fallback: bool = false) -> void:
	if _pending_safe_cargo.is_empty():
		return
	var keep: Array[Dictionary] = []
	for job: Dictionary in _pending_safe_cargo:
		var s_obj := instance_from_id(int(job.get("safe_id", 0)))
		var r_obj := instance_from_id(int(job.get("root_id", 0)))
		if not (s_obj is RigidBody3D) or not is_instance_valid(s_obj as Object) or not (r_obj is Node) or not is_instance_valid(r_obj as Object):
			continue
		var tries := int(job.get("tries", 0)) + 1
		job["tries"] = tries
		var allow_fb := force_fallback or tries >= 15
		if _try_restore_safe_cargo_item(s_obj as RigidBody3D, job.get("rec", {}) as Dictionary, r_obj as Node, allow_fb):
			continue
		if tries < 20:
			keep.append(job)
	_pending_safe_cargo = keep


func _post_restore_sync(root_id: int) -> void:
	var obj := instance_from_id(root_id)
	if not (obj is Node) or not is_instance_valid(obj as Object):
		return
	_sync_attached_bodies(true)
	_tick_pending_safe_cargo(false)
	_sync_safe_cargo(true)
	_tick_digital_dashboards()
	_tick_mod_lights()


func _is_loading_save() -> bool:
	if _saves_loading_override:
		return true
	var saves := get_node_or_null(^"/root/Saves")
	if saves != null:
		if saves.has_method("is_loading") and bool(saves.call("is_loading")):
			return true
		if "_loading" in saves and bool(saves.get("_loading")):
			return true
	return false


func _on_tree_node_added(n: Node) -> void:
	if not is_instance_valid(n):
		return
	# When loading an existing save, restore ONLY that save's locked biome (never overwriting with another save/menu biome);
	# when creating a new world, apply _world_biome_mode unless Vanilla Game Default is selected.
	if n.name == &"Terrain" or n.is_in_group(&"alapok_terrain"):
		var parent := n.get_parent()
		if parent != null and "world_seed" in parent and not bool(parent.get("menu_mode")):
			_apply_persisted_runtime_prefs.call_deferred()
			var wseed := int(parent.get("world_seed"))
			var target_bm := _world_biome_mode
			if _is_loading_save():
				target_bm = _pending_load_biome
				if target_bm == "" and wseed != 0 and _seed_biome_map.has(str(wseed)):
					target_bm = str(_seed_biome_map[str(wseed)])
				if target_bm == "":
					target_bm = _world_biome_mode if (_world_biome_mode != "dynamic" and _world_biome_mode != "vanilla") else "vanilla"
				_pending_load_biome = ""
				_pending_load_seed = 0
			_active_save_biome = target_bm
			parent.set_meta(&"tldmm_world_biome", target_bm)
			if target_bm != "vanilla":
				_apply_world_biome_to_world(parent, false, target_bm)
			if wseed != 0 and not _is_loading_save():
				_seed_biome_map[str(wseed)] = target_bm
	elif not bool(n.get_meta(&"tldmm_extra_bset", false)) and (n.is_in_group(&"tld_building_sets") or n.name in [&"Buildings", &"Towers", &"WaterTowers", &"Shacks"]):
		var bp := n.get_parent()
		if bp != null and (not ("menu_mode" in bp) or not bool(bp.get("menu_mode"))):
			_setup_building_set_by_id.call_deferred(n.get_instance_id())


func _apply_world_biome_by_id(world_id: int) -> void:
	var obj := instance_from_id(world_id)
	if obj is Node and is_instance_valid(obj):
		_apply_world_biome_to_world(obj as Node)


func _setup_building_set_by_id(bset_id: int) -> void:
	var obj := instance_from_id(bset_id)
	if obj is Node and is_instance_valid(obj):
		_setup_building_set(obj as Node)


func _apply_biome_live() -> bool:
	var w := _active_game_world()
	if w == null:
		return false
	_active_save_biome = _world_biome_mode
	w.set_meta(&"tldmm_world_biome", _world_biome_mode)
	_apply_world_biome_to_world(w, true, _world_biome_mode)
	if "world_seed" in w:
		var ws := int(w.get("world_seed"))
		if ws != 0:
			_seed_biome_map[str(ws)] = _world_biome_mode
	var saves := get_node_or_null(^"/root/Saves")
	if saves != null and "current_save" in saves:
		var cs := str(saves.get("current_save"))
		if cs != "":
			_save_biome_map[cs.to_lower()] = _world_biome_mode
	_save_world_biomes_registry()
	_update_world_tab_status()
	return true


func _apply_world_biome_to_world(world: Node, force_rebuild: bool = false, mode_override: String = "") -> void:
	if not is_instance_valid(world) or bool(world.get("menu_mode")):
		return
	var terrain := world.get_node_or_null(^"Terrain")
	if terrain == null:
		return
	var mode_use := mode_override if mode_override != "" else _world_biome_mode
	var cur_gen: Variant = terrain.get("generator")
	if not force_rebuild and cur_gen is Resource and (cur_gen as Resource).get_meta(&"tldmm_applied_mode", "") == mode_use:
		return
	var wseed: int = int(world.get("world_seed")) if "world_seed" in world else 0
	if wseed == 0:
		var seed_scr: Variant = load("res://addons/tld_items/tld_seed.gd")
		if seed_scr != null and seed_scr.has_method("seed_now"):
			wseed = int(seed_scr.call("seed_now"))
	if wseed == 0:
		wseed = 12345
	var gen := _build_world_generator(mode_use, wseed)
	if gen != null:
		gen.set_meta(&"tldmm_applied_mode", mode_use)
		terrain.set("generator", gen)
		world.set_meta(&"tldmm_world_biome", mode_use)


func _make_scatter_layer(res_key: String, density: float, scale_range: Vector2, max_slope: float = 28.0) -> Resource:
	var path := str(SCATTER_PATHS.get(res_key, ""))
	if path == "" or not ResourceLoader.exists(path):
		return null
	var sc_script: Variant = load("res://addons/alapok_terrain/terrain_scatter_layer.gd")
	if sc_script == null:
		return null
	var res := load(path)
	if res == null:
		return null
	var sl: Resource = null
	if res is Resource and "mesh" in res:
		# Already a TerrainScatterLayer resource; duplicate cleanly so each biome tunes its own density
		sl = (res as Resource).duplicate()
		sl.set("density", density)
		sl.set("min_scale", scale_range.x)
		sl.set("max_scale", scale_range.y)
		sl.set("max_slope", max_slope)
		return sl
	if res is PackedScene and sc_script.has_method("make"):
		sl = sc_script.call("make", path.get_file().get_basename(), density, Vector2(scale_range.x, scale_range.y), max_slope, 100.0, 0)
		if sl:
			sl.set("scene", res)
			return sl
	return null


func _make_biome(b_name: String, climate: Vector2, shape: Array, surface: Array, ground_col: Color, rock_col: Color, snow_line: float, scatter_defs: Array) -> Resource:
	var b_script: Variant = load("res://addons/alapok_terrain/terrain_biome.gd")
	if b_script == null:
		return null
	var b: Resource = b_script.call("make", b_name, climate, shape, surface, ground_col, rock_col, snow_line)
	if b == null:
		return null
	var slist: Variant = b.get("scatter")
	if slist is Array:
		(slist as Array).clear()
		for sd: Array in scatter_defs:
			var layer := _make_scatter_layer(str(sd[0]), float(sd[1]), sd[2] as Vector2, float(sd[3]) if sd.size() > 3 else 28.0)
			if layer != null:
				(slist as Array).append(layer)
	return b


func _build_world_generator(mode_key: String, world_seed: int) -> Resource:
	var tg_script: Variant = load("res://addons/alapok_terrain/terrain_generator.gd")
	var ts_script: Variant = load("res://addons/alapok_terrain/terrain_texture_set.gd")
	if tg_script == null or ts_script == null:
		return null
	var gen: Resource = null
	var tw_script: Variant = load("res://addons/tld_items/tld_world.gd")
	if tw_script and tw_script.has_method("make_generator"):
		gen = tw_script.call("make_generator", world_seed)
	if mode_key == "vanilla":
		return gen if gen != null else tg_script.new()
	if gen == null:
		gen = tg_script.new()
	gen.set("seed", world_seed)

	var T_GRASS: int = int(ts_script.get("GRASS"))
	var T_DIRT: int = int(ts_script.get("DIRT"))
	var T_SAND: int = int(ts_script.get("SAND"))
	var T_GRAVEL: int = int(ts_script.get("GRAVEL"))
	var T_ROCK: int = int(ts_script.get("ROCK"))
	var T_SNOW: int = int(ts_script.get("SNOW"))
	var T_FOREST: int = int(ts_script.get("FOREST_FLOOR"))
	var T_RED: int = int(ts_script.get("RED_SAND"))
	var T_SANDSTONE: int = int(ts_script.get("SANDSTONE"))
	var T_BASALT: int = int(ts_script.get("BASALT"))

	var snow_b := _make_biome("Snow", Vector2(0.15, 0.72),
		[6.0, 26.0, 8.0, 140.0, 0.9],
		[T_SNOW, T_GRAVEL, 0.18, T_BASALT, T_SNOW],
		Color(0.95, 0.97, 1.0), Color(0.75, 0.78, 0.84), -1000.0,
		[["pine", 0.012, Vector2(0.85, 1.35), 32.0],
		 ["dead_1", 0.002, Vector2(0.85, 1.25), 25.0],
		 ["ko01", 0.008, Vector2(0.7, 1.4), 35.0],
		 ["big_rock_1", 0.0012, Vector2(0.8, 1.3), 38.0]])

	var grass_b := _make_biome("Grass", Vector2(0.42, 0.72),
		[4.0, 22.0, 6.0, 120.0, 0.75],
		[T_GRASS, T_DIRT, 0.24, T_ROCK, T_SNOW],
		Color(0.92, 0.98, 0.88), Color(0.88, 0.86, 0.82), 260.0,
		[["grass", 0.16, Vector2(0.8, 1.3), 26.0],
		 ["maple", 0.006, Vector2(0.85, 1.3), 28.0],
		 ["pine", 0.004, Vector2(0.85, 1.3), 28.0],
		 ["bokor_s", 0.012, Vector2(0.8, 1.25), 28.0],
		 ["bokor_m", 0.006, Vector2(0.8, 1.2), 28.0],
		 ["ko01", 0.005, Vector2(0.7, 1.2), 34.0]])

	var desert_b := _make_biome("Desert", Vector2(0.88, 0.15),
		[0.0, 18.0, 6.0, 120.0, 0.8],
		[T_SAND, T_RED, 0.30, T_SANDSTONE, T_SNOW],
		Color(1.0, 0.94, 0.82), Color(0.90, 0.78, 0.64), 450.0,
		[["cacti", 0.008, Vector2(0.8, 1.3), 24.0],
		 ["fucsomo", 0.014, Vector2(0.8, 1.2), 22.0],
		 ["bokor_s", 0.005, Vector2(0.7, 1.15), 24.0],
		 ["ko01", 0.007, Vector2(0.7, 1.3), 36.0],
		 ["big_rock_1", 0.001, Vector2(0.8, 1.3), 38.0]])

	var dried_b := _make_biome("Dried Forest", Vector2(0.62, 0.38),
		[4.0, 24.0, 7.0, 110.0, 0.9],
		[T_FOREST, T_DIRT, 0.40, T_ROCK, T_SNOW],
		Color(0.92, 0.84, 0.72), Color(0.82, 0.74, 0.66), 340.0,
		[["dead_1", 0.008, Vector2(0.85, 1.35), 28.0],
		 ["dead_2", 0.007, Vector2(0.85, 1.3), 28.0],
		 ["rot_1", 0.005, Vector2(0.8, 1.2), 25.0],
		 ["rot_2", 0.005, Vector2(0.8, 1.2), 25.0],
		 ["rot_3", 0.004, Vector2(0.8, 1.2), 25.0],
		 ["bokor_s", 0.008, Vector2(0.7, 1.1), 26.0],
		 ["fucsomo", 0.012, Vector2(0.75, 1.2), 24.0],
		 ["ko02", 0.006, Vector2(0.7, 1.2), 34.0]])

	var flat_b := _make_biome("Flatlands", Vector2(0.65, 0.55),
		[0.0, 2.5, 1.5, 8.0, 0.35],
		[T_GRASS, T_DIRT, 0.32, T_GRAVEL, T_SNOW],
		Color(0.94, 0.93, 0.82), Color(0.84, 0.80, 0.74), 600.0,
		[["grass", 0.07, Vector2(0.75, 1.15), 20.0],
		 ["fucsomo", 0.012, Vector2(0.8, 1.2), 20.0],
		 ["ko01", 0.002, Vector2(0.6, 1.0), 25.0]])

	var chosen: Array[Resource] = []
	match mode_key:
		"snow":
			chosen = [snow_b]
		"grass":
			chosen = [grass_b]
		"desert":
			chosen = [desert_b]
		"dried_forest":
			chosen = [dried_b]
		"flatlands":
			chosen = [flat_b]
			gen.set("flat_amount", 1.0)
			gen.set("mountain_coverage", 0.0)
			gen.set("giant_coverage", 0.0)
			gen.set("relief_amount", 0.12)
		_:
			chosen = [grass_b, desert_b, dried_b, snow_b, flat_b]
			gen.set("biome_size", 1800.0)
			gen.set("biome_blend", 0.25)

	var blist: Variant = gen.get("biomes")
	if blist is Array:
		(blist as Array).clear()
		for b in chosen:
			if b != null:
				(blist as Array).append(b)
	if gen.has_method("prepare"):
		gen.call("prepare")
	return gen


func _setup_building_set(bset: Node) -> void:
	if not is_instance_valid(bset):
		return
	var spawns_v: Variant = bset.get("_spawns")
	if spawns_v is Dictionary and not bset.has_meta(&"tldmm_orig_spawns"):
		bset.set_meta(&"tldmm_orig_spawns", (spawns_v as Dictionary).duplicate(true))
	_apply_loot_scaling_to_bset(bset)

	# Spawn up to 4 extra offset building layers on the main Buildings node when Building mult > 1.0
	if not bool(bset.get("towers")) and not bool(bset.get("shacks")) and (bset.get("only") is Array and (bset.get("only") as Array).is_empty()):
		_sync_extra_building_layers(bset)


func _refresh_active_world_spawners() -> void:
	for bset in get_tree().get_nodes_in_group(&"tld_building_sets"):
		if is_instance_valid(bset):
			_apply_loot_scaling_to_bset(bset)
			if not bool(bset.get_meta(&"tldmm_extra_bset", false)) and not bool(bset.get("towers")) and not bool(bset.get("shacks")) and (bset.get("only") is Array and (bset.get("only") as Array).is_empty()):
				_sync_extra_building_layers(bset)


func _apply_loot_scaling_to_bset(bset: Node) -> void:
	if not is_instance_valid(bset) or not bset.has_meta(&"tldmm_orig_spawns"):
		return
	var orig: Dictionary = bset.get_meta(&"tldmm_orig_spawns") as Dictionary
	var scaled: Dictionary = {}
	for kind_k: Variant in orig:
		var kind := str(kind_k)
		var val: Variant = orig[kind_k]
		if kind.begins_with("_") or not (val is Dictionary):
			scaled[kind_k] = (val as Dictionary).duplicate(true) if val is Dictionary else val
			continue
		var tbl := val as Dictionary
		var out_tbl: Dictionary = {}
		for spot_k: Variant in tbl:
			var sp: Variant = tbl[spot_k]
			if sp is Dictionary:
				var sd := (sp as Dictionary).duplicate(true)
				var base_ch := float(sd.get("chance", 0.5))
				sd["chance"] = clampf(base_ch * _loot_mult, 0.0, 1.0)
				out_tbl[spot_k] = sd
			elif sp is Array:
				var arr := sp as Array
				if is_equal_approx(_loot_mult, 1.0):
					out_tbl[spot_k] = arr.duplicate(true)
				else:
					var entries: Array = []
					for item_p: Variant in arr:
						entries.append([1.0, "s", str(item_p)])
					out_tbl[spot_k] = {
						"chance": clampf(0.5 * _loot_mult, 0.0, 1.0),
						"entries": entries,
					}
			else:
				out_tbl[spot_k] = sp
		scaled[kind_k] = out_tbl
	bset.set("_spawns", scaled)


func _sync_extra_building_layers(main_bset: Node) -> void:
	if not is_instance_valid(main_bset) or main_bset.get_parent() == null:
		return
	var parent := main_bset.get_parent()
	var needed := maxi(ceili(_building_mult) - 1, 0) if _building_mult > 1.01 else 0
	for k in range(1, 5):
		var ex_name := "ModExtraBuildings_%d" % k
		var ex := parent.get_node_or_null(NodePath(ex_name))
		if k > needed:
			if is_instance_valid(ex):
				ex.queue_free()
			continue
		if ex == null:
			var scr: Variant = main_bset.get_script()
			if scr is Script:
				ex = (scr as Script).new()
				ex.name = ex_name
				ex.set_meta(&"tldmm_extra_bset", true)
				ex.set_meta(&"tldmm_layer_idx", k)
				var ws := int(main_bset.get("world_seed")) if "world_seed" in main_bset else 12345
				ex.set("world_seed", ws + k * 7919)
				ex.set("road", main_bset.get("road"))
				ex.set("towers", false)
				ex.set("shacks", false)
				ex.set("only", [])
				ex.set("side", k % 2 == 1)
				parent.add_child(ex)
				ex.add_to_group(&"tld_building_sets")
				if main_bset.has_meta(&"tldmm_orig_spawns"):
					ex.set_meta(&"tldmm_orig_spawns", (main_bset.get_meta(&"tldmm_orig_spawns") as Dictionary).duplicate(true))
					_apply_loot_scaling_to_bset(ex)


func _tick_world_runtime(dt: float) -> void:
	if _bat_toast_cd > 0.0:
		_bat_toast_cd = maxf(_bat_toast_cd - dt, 0.0)
	if _nos_toast_cd > 0.0:
		_nos_toast_cd = maxf(_nos_toast_cd - dt, 0.0)
	var bsets := get_tree().get_nodes_in_group(&"tld_building_sets")
	if bsets.is_empty():
		return
	var p := _find_player()
	for bset in bsets:
		if not is_instance_valid(bset):
			continue
		if not bool(bset.get_meta(&"tldmm_extra_bset", false)) and not bset.has_meta(&"tldmm_orig_spawns"):
			var sp_check: Variant = bset.get("_spawns")
			if sp_check is Dictionary and not (sp_check as Dictionary).is_empty():
				_setup_building_set(bset)
		var road: Variant = bset.get("road")
		if road == null or not is_instance_valid(road as Object) or not bool((road as Node).get("_started")):
			continue
		var is_extra := bool(bset.get_meta(&"tldmm_extra_bset", false))
		var layer_idx := int(bset.get_meta(&"tldmm_layer_idx", 0))
		var built: Variant = bset.get("_built")
		var seg_of: Variant = bset.get("_seg_of")
		var k_center := 0
		if p != null and (road as Node).has_method("_nearest"):
			var wpos: Vector3 = p.global_position
			var fo_scr: Variant = load("res://addons/alapok_core/floating_origin.gd")
			if fo_scr and fo_scr.has_method("to_world_of"):
				wpos = fo_scr.call("to_world_of", bset, p.global_position) as Vector3
			k_center = int((road as Node).call("_nearest", p.get_instance_id() + 7, wpos))
		var j0 := roundi(float(k_center) / 90.0)
		var ws := int(bset.get("world_seed")) if "world_seed" in bset else 12345

		# Sub-1.0x skip on main bset OR evenly-spaced offset segments on extra layers (starting at j=1 -> 1.8km!)
		if not is_extra and _building_mult < 0.99 and built is Dictionary:
			var bd := built as Dictionary
			for j in range(j0 - 8, j0 + 9):
				if j == 0 or bd.has(j):
					continue
				var roll := float(abs(hash([ws, bset.name, j])) % 1000) / 1000.0
				if roll >= _building_mult:
					bd[j] = null
		elif is_extra and built is Dictionary and seg_of is Dictionary:
			var bd := built as Dictionary
			var sd := seg_of as Dictionary
			var keep_prob := clampf(_building_mult - float(layer_idx), 0.0, 1.0)
			for j in range(j0 - 8, j0 + 9):
				if j == 0:
					continue
				if not sd.has(j):
					var base_j := (j - 1) if j > 0 else j
					sd[j] = base_j * 90 + layer_idx * 18
				if not bd.has(j):
					var roll := float(abs(hash([ws, bset.name, j])) % 1000) / 1000.0
					if roll >= keep_prob:
						bd[j] = null

		# Building finished filling loot (supports both new `up` + Things system and legacy `Loot` node)
		var nos_done_map: Dictionary = bset.get_meta(&"tldmm_nos_done_j", {}) as Dictionary
		var bonus_done_map: Dictionary = bset.get_meta(&"tldmm_bonus_done_j", {}) as Dictionary
		for c in bset.get_children():
			if is_instance_valid(c) and c is Node3D and str(c.name).begins_with("Building"):
				var bnode := c as Node3D
				if not _is_building_loot_ready(bnode):
					continue
				var bj := int(str(bnode.name).replace("Building", ""))
				var holder := bnode.get_node_or_null(^"Loot") as Node3D
				var nos_flag_host: Node = holder if holder != null else bnode
				if not nos_done_map.has(bj) and not nos_flag_host.has_meta(&"tldmm_nos_loot_done"):
					nos_done_map[bj] = true
					bset.set_meta(&"tldmm_nos_done_j", nos_done_map)
					_maybe_spawn_nos_loot_in_building(bset, bnode, holder)
				if _loot_mult > 1.05 and not bonus_done_map.has(bj) and not nos_flag_host.has_meta(&"tldmm_bonus_loot"):
					bonus_done_map[bj] = true
					bset.set_meta(&"tldmm_bonus_done_j", bonus_done_map)
					_spawn_bonus_loot_for_holder(bset, bnode, holder)


static func _is_building_loot_ready(bnode: Node) -> bool:
	if not is_instance_valid(bnode):
		return false
	var holder := bnode.get_node_or_null(^"Loot")
	if holder != null:
		return not holder.has_meta(&"filling")
	return bool(bnode.get_meta(&"up", false))


func _spawn_bonus_loot_for_holder(bset: Node, building: Node3D, holder: Node3D) -> void:
	var flag_host: Node = holder if holder != null else building
	flag_host.set_meta(&"tldmm_bonus_loot", true)
	var kind := str(building.get_meta(&"kind", ""))
	if kind == "":
		return
	var orig_all: Variant = bset.get_meta(&"tldmm_orig_spawns", bset.get("_spawns"))
	if not (orig_all is Dictionary) or not (orig_all as Dictionary).has(kind):
		return
	var table: Dictionary = (orig_all as Dictionary)[kind] as Dictionary
	var j := int(str(building.name).replace("Building", ""))
	var extra_f := _loot_mult - 1.0
	if extra_f <= 0.02:
		return
	var world := _active_game_world()
	var can_new_item := world != null and world.has_method("new_item")
	var can_legacy_put := holder != null and bset.has_method("_put")
	if not can_new_item and not can_legacy_put:
		return
	var maker: GDScript = null
	if can_legacy_put and ResourceLoader.exists("res://addons/tld_items/tld_start_items.gd"):
		maker = load("res://addons/tld_items/tld_start_items.gd") as GDScript
	var keys := table.keys()
	keys.sort()
	var spawned := 0
	var max_passes := ceili(extra_f)
	for p_idx in max_passes:
		var k_i := 0
		for sp_k: Variant in keys:
			k_i += 1
			var sp_path := str(sp_k)
			var spot_node := building.get_node_or_null(NodePath(sp_path)) as Node3D
			if spot_node == null:
				continue
			var sp: Variant = table[sp_k]
			var base_ch := 0.5
			if sp is Dictionary:
				base_ch = float((sp as Dictionary).get("chance", 0.5))
			# Total expected = base_ch * _loot_mult; vanilla handled min(1.0, base_ch * _loot_mult).
			var excess := maxf(base_ch * _loot_mult - 1.0, base_ch * extra_f * 0.65)
			var pass_prob := clampf(excess - float(p_idx), 0.0, 0.92)
			var roll := float(abs(hash([j, p_idx, k_i, 313])) % 1000) / 1000.0
			if roll >= pass_prob:
				continue
			var item_path := ""
			var rule: Dictionary = {}
			if sp is Dictionary:
				var entries: Array = (sp as Dictionary).get("entries", [])
				if bset.has_method("_pick_entry") and not entries.is_empty():
					var picked: Variant = bset.call("_pick_entry", entries, j, 7000 + p_idx * 97 + k_i * 17)
					if picked is Array and (picked as Array).size() >= 3:
						item_path = str((picked as Array)[0])
						if (picked as Array)[2] is Dictionary:
							rule = (picked as Array)[2] as Dictionary
			elif sp is Array and not (sp as Array).is_empty():
				var arr := sp as Array
				item_path = str(arr[abs(hash([j, p_idx, k_i])) % arr.size()])
			if item_path == "" or not ResourceLoader.exists(item_path):
				continue
			var ang := float(p_idx) * 2.1 + float(k_i) * 1.3
			var jitter := Vector3(cos(ang) * 0.24, 0.05, sin(ang) * 0.24)
			if can_legacy_put and maker != null:
				var before_cnt := holder.get_child_count()
				bset.call("_put", building, holder, maker, sp_path, item_path, "b%d_%d" % [p_idx, k_i], rule)
				if holder.get_child_count() > before_cnt:
					var added := holder.get_child(holder.get_child_count() - 1)
					if added is Node3D:
						(added as Node3D).global_position += jitter
						if added.has_method("reset_physics_interpolation"):
							added.call("reset_physics_interpolation")
				spawned += 1
				if spawned >= 60:
					return
			elif can_new_item:
				var spawn_xf := Transform3D(spot_node.global_basis.orthonormalized(), spot_node.global_position + jitter)
				var base_nm := item_path.get_file().get_basename()
				var body: Variant = world.call("new_item", item_path, base_nm, spawn_xf)
				if body is Node and is_instance_valid(body as Object):
					if not rule.is_empty():
						(body as Node).set_meta(&"liquid_rule", rule)
					spawned += 1
					if spawned >= 60:
						return


# ==================================================================
# BROKEN BATTERY SYSTEM FIX (CHARGE, DRAIN, ALTERNATOR & CUTOUT)
# ==================================================================

func _is_ev_battery(bat_node: Node) -> bool:
	if not is_instance_valid(bat_node):
		return false
	if bool(bat_node.get_meta(&"tldmm_ev_battery", false)):
		return true
	if "look_src" in bat_node and str(bat_node.get("look_src")).contains("ev_battery"):
		return true
	if "data" in bat_node and bat_node.get("data") is Dictionary:
		var dt_s := str((bat_node.get("data") as Dictionary).get("source", ""))
		if dt_s.contains("ev_battery"):
			return true
	return false


func _is_ev_motor_part(part_node: Node) -> bool:
	if not is_instance_valid(part_node):
		return false
	if bool(part_node.get_meta(&"tldmm_ev_motor", false)):
		return true
	if "data" in part_node and part_node.get("data") is Dictionary:
		var d := part_node.get("data") as Dictionary
		if str(d.get("engine_kind", "")).contains("ev_motor") or str(d.get("source", "")).contains("ev_motor"):
			return true
	return false


func _battery_capacity(bat_node: Node) -> float:
	if _is_ev_battery(bat_node):
		return 2.0
	return 1.0


func _vehicle_has_ev_motor(v: Node) -> bool:
	if not is_instance_valid(v):
		return false
	if bool(v.get_meta(&"tldmm_has_ev_motor", false)):
		return true
	var wk := v.get_node_or_null(^"Works")
	if wk != null and "engine_mount" in wk:
		var em: Variant = wk.get("engine_mount")
		if em is Node and is_instance_valid(em as Object):
			var emn := em as Node
			if ("mounted" not in emn or bool(emn.get("mounted"))) and (str(emn.get_meta(&"engine_kind", "")).contains("ev_motor") or ("look_src" in emn and str(emn.get("look_src")).contains("ev_motor"))):
				return true
	var direct_e := v.get_node_or_null(^"Engine")
	if direct_e != null and ("mounted" not in direct_e or bool(direct_e.get("mounted"))):
		if str(direct_e.get_meta(&"engine_kind", "")).contains("ev_motor") or ("look_src" in direct_e and str(direct_e.get("look_src")).contains("ev_motor")):
			return true
	return false


func _get_battery_charge(bat_node: Node) -> float:
	if not is_instance_valid(bat_node):
		return 0.0
	if bat_node.has_meta(&"tldmm_bat_charge"):
		return clampf(float(bat_node.get_meta(&"tldmm_bat_charge")), 0.0, 1.0)
	# Seed initial charge from existing Terminal Usable text (e.g. "Battery: 30 %")
	var seed_charge := 1.0 if _is_ev_battery(bat_node) else 0.30
	for tn in ["Cylinder", "Cylinder_001"]:
		var m := bat_node.get_node_or_null(NodePath(tn))
		if m != null:
			var u := m.get_node_or_null(^"Terminal/Usable")
			if u != null:
				var txt := str(u.get("text"))
				var colon_idx := txt.find(":")
				var sub := txt.substr(colon_idx + 1) if colon_idx >= 0 else txt
				var digits := ""
				for ch in sub:
					if ch >= "0" and ch <= "9":
						digits += ch
				if digits != "":
					seed_charge = clampf(float(digits.to_int()) / 100.0, 0.0, 1.0)
					break
	bat_node.set_meta(&"tldmm_bat_charge", seed_charge)
	_update_battery_terminals(bat_node, seed_charge)
	return seed_charge


func _set_battery_charge_value(bat_node: Node, charge: float) -> void:
	if not is_instance_valid(bat_node):
		return
	var c := clampf(charge, 0.0, 1.0)
	bat_node.set_meta(&"tldmm_bat_charge", c)
	_update_battery_terminals(bat_node, c)


func _set_vehicle_battery_charge(v: Node, charge: float) -> void:
	if not is_instance_valid(v):
		return
	var bn := v.get_node_or_null(^"Battery")
	if bn != null:
		_set_battery_charge_value(bn, charge)
		v.set_meta(&"tldmm_last_bat_charge", clampf(charge, 0.0, 1.0))


func _update_battery_terminals(root: Node, charge: float) -> void:
	var pct := roundi(clampf(charge, 0.0, 1.0) * 100.0)
	var pref := "EV Battery (2x): " if _is_ev_battery(root) else "Battery: "
	var label_txt := pref + ("0 % (Dead)" if pct <= 1 else ("%d %%" % pct))
	var changed_usables: Array[Node] = []
	for m in root.find_children("*", "MeshInstance3D", true, false):
		var mn := str(m.name)
		if mn != "Cylinder" and mn != "Cylinder_001":
			continue
		var u := m.get_node_or_null(^"Terminal/Usable")
		if u != null and str(u.get("text")) != label_txt:
			u.set("text", label_txt)
			if u not in changed_usables:
				changed_usables.append(u)
	for child in root.find_children("Usable", "Node", true, false):
		var cp := child.get_parent()
		if cp != null and cp.name == "Terminal":
			if str(child.get("text")) != label_txt:
				child.set("text", label_txt)
				if child not in changed_usables:
					changed_usables.append(child)
	if not changed_usables.is_empty():
		var p := _find_player()
		var it := p.get_node_or_null(^"Interactor") if p != null else null
		if it != null and is_instance_valid(it):
			var cur_t: Variant = it.get("target")
			if cur_t is Node and (cur_t as Node) in changed_usables and it.has_method("_text_for"):
				it.emit_signal(&"target_changed", cur_t, str(it.call("_text_for", cur_t)))


func _update_battery_terminals_deferred(node_id: int) -> void:
	var obj := instance_from_id(node_id)
	if obj is Node and is_instance_valid(obj as Object):
		_update_battery_terminals(obj as Node, _get_battery_charge(obj as Node))


func _capture_loose_batteries() -> void:
	var now := Time.get_ticks_msec()
	for pt in get_tree().get_nodes_in_group(&"vehicle_part"):
		if is_instance_valid(pt) and not pt.is_queued_for_deletion() and pt is Node3D:
			var ptype := str(pt.get("part_type"))
			if ptype == "car01_battery":
				if _is_ev_battery(pt):
					if not pt.has_meta(&"tld_made"):
						pt.set_meta(&"tld_made", ["mod://ev_battery", "ev_battery"])
					if not pt.has_meta(&"display_name"):
						pt.set_meta(&"display_name", "Double EV Battery")
					pt.set_meta(&"tldmm_ev_battery", true)
				var ch := _get_battery_charge(pt)
				_loose_bat_cache[pt.get_instance_id()] = [(pt as Node3D).global_position, ch, now]
			elif _is_ev_motor_part(pt):
				if not pt.has_meta(&"tld_made"):
					pt.set_meta(&"tld_made", ["mod://ev_motor", "ev_motor"])
				if not pt.has_meta(&"display_name"):
					pt.set_meta(&"display_name", "Electric Motor")
				pt.set_meta(&"tldmm_ev_motor", true)


func _prune_loose_bat_cache() -> void:
	var now := Time.get_ticks_msec()
	for id: Variant in _loose_bat_cache.keys():
		var row: Array = _loose_bat_cache[id] as Array
		var obj := instance_from_id(int(id))
		if now - int(row[2]) > 4500 or (not is_instance_valid(obj) and now - int(row[2]) > 800):
			_loose_bat_cache.erase(id)


func _consume_nearest_loose_charge(world_pos: Vector3) -> float:
	var best_id: Variant = null
	var best_d := 6.0
	var best_ch := 0.30
	for id: Variant in _loose_bat_cache.keys():
		var obj := instance_from_id(int(id))
		var gone := (obj == null) or (not is_instance_valid(obj)) or (obj is Node and (obj as Node).is_queued_for_deletion())
		if gone:
			var row: Array = _loose_bat_cache[id] as Array
			var d := (row[0] as Vector3).distance_to(world_pos)
			if d < best_d:
				best_d = d
				best_id = id
				best_ch = float(row[1])
	if best_id != null:
		_loose_bat_cache.erase(best_id)
		return best_ch
	return -1.0


func _tick_battery_system(dt: float) -> void:
	if _is_loading_save():
		return
	# Snapshot existing loose batteries BEFORE checking mount transitions so just-mounted batteries aren't lost
	_capture_loose_batteries()

	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(v) or not (v is Node3D):
			continue
		var bn := v.get_node_or_null(^"Battery")
		if bn == null:
			continue
		var is_mounted := bool(bn.get("mounted"))
		var was_mounted := bool(v.get_meta(&"tldmm_bat_was_mounted", is_mounted))

		if is_mounted and not was_mounted:
			# Remounted from a loose battery
			var rem_ch := _consume_nearest_loose_charge((bn as Node3D).global_position)
			if rem_ch >= 0.0:
				_set_battery_charge_value(bn, rem_ch)
			elif v.has_meta(&"tldmm_last_bat_charge"):
				_set_battery_charge_value(bn, float(v.get_meta(&"tldmm_last_bat_charge")))
			else:
				_get_battery_charge(bn)
		elif not is_mounted and was_mounted:
			# Unmounted onto a newly spawned loose battery nearby
			var old_ch := float(v.get_meta(&"tldmm_last_bat_charge", _get_battery_charge(bn)))
			var vpos := (bn as Node3D).global_position
			for pt in get_tree().get_nodes_in_group(&"vehicle_part"):
				if is_instance_valid(pt) and not pt.is_queued_for_deletion() and pt is Node3D and str(pt.get("part_type")) == "car01_battery":
					if not pt.has_meta(&"tldmm_bat_charge") and (pt as Node3D).global_position.distance_to(vpos) < 6.0:
						_set_battery_charge_value(pt, old_ch)
						break

		v.set_meta(&"tldmm_bat_was_mounted", is_mounted)
		var il_usables := _vehicle_interior_light_usables(v)
		for il_u in il_usables:
			if not bool(il_u.get_meta(&"tldmm_il_hooked", false)):
				il_u.set_meta(&"tldmm_il_hooked", true)
				il_u.connect(&"toggled", Callable(self, "_on_interior_light_toggled").bind(v.get_instance_id(), il_u.get_instance_id()))
		if not is_mounted:
			_enforce_battery_physics(v, false)
			continue

		var charge := _get_battery_charge(bn)
		var bat_cap := _battery_capacity(bn)
		var is_ev := _vehicle_has_ev_motor(v)
		var eng_on := ("engine_on" in v) and bool(v.get("engine_on"))
		if eng_on and not is_ev:
			if _fix_battery:
				var rpm_v := float(v.get("rpm")) if "rpm" in v else 900.0
				var regen := (0.0080 if rpm_v >= 1200.0 else 0.0035) / bat_cap
				charge = clampf(charge + regen * dt, 0.0, 1.0)
		else:
			var drain := 0.0
			if eng_on and is_ev:
				var max_rpm := 5800.0
				var wk_v: Variant = v.get("works") if "works" in v else null
				if wk_v is Node and is_instance_valid(wk_v):
					var ei_v: Variant = (wk_v as Node).get("engine_info")
					if ei_v is Dictionary:
						max_rpm = maxf(float((ei_v as Dictionary).get("max_rpm", 5800.0)), 1000.0)
				var rpm_n := clampf((float(v.get("rpm")) if "rpm" in v else 0.0) / max_rpm, 0.0, 1.0)
				var kmh := absf(float(v.call("speed_kmh"))) if v.has_method("speed_kmh") else ((v as RigidBody3D).linear_velocity.length() * 3.6 if v is RigidBody3D else 0.0)
				var th_raw := absf(float(v.get("throttle_input"))) if "throttle_input" in v else 0.0
				var drv_gas := maxf(float(v.get_meta(&"tldmm_last_gas", 0.0)), th_raw) if _manual_shift else th_raw
				var load_f := 0.03 if (kmh < 2.0 and drv_gas < 0.05) else clampf(0.18 + 0.82 * maxf(drv_gas, rpm_n), 0.18, 1.0)
				# 5 min (300s) at max speed/RPM on Normal battery; 15 min (900s) on Double Blue EV battery!
				var full_rate := EV_DOUBLE_BAT_DRAIN_FULL if bat_cap >= 1.9 else EV_NORMAL_BAT_DRAIN_FULL
				drain += full_rate * load_f
			if _fix_battery:
				var acc_drain := 0.0
				var crank := (not is_ev) and (("starter" in v and bool(v.get("starter"))) or ("cranking" in v and float(v.get("cranking")) > 0.05))
				if crank:
					acc_drain += 0.0180
				if "ignition" in v and bool(v.get("ignition")):
					acc_drain += 0.0010
				if "lights_on" in v and bool(v.get("lights_on")):
					var full_beam := ("light_mode" in v) and int(v.get("light_mode")) >= 2
					acc_drain += 0.0055 if full_beam else 0.0035
				if "horn_on" in v and bool(v.get("horn_on")):
					acc_drain += 0.0070
				for il_u in il_usables:
					if bool(il_u.get("on")):
						acc_drain += 0.0018
				var rs := v.get_node_or_null(^"RadioSound")
				if rs != null and int(rs.get("volume")) > 0:
					acc_drain += 0.0018
				acc_drain += _attached_electrics_drain(v)
				drain += acc_drain / bat_cap
			if drain > 0.0:
				charge = clampf(charge - drain * dt, 0.0, 1.0)

		var solar_gain := _tick_solar_panels_on_vehicle(v, bat_cap, charge, dt)
		if solar_gain > 0.0:
			charge = clampf(charge + solar_gain, 0.0, 1.0)

		_set_battery_charge_value(bn, charge)
		v.set_meta(&"tldmm_last_bat_charge", charge)
		if charge <= 0.01:
			if _fix_battery:
				_enforce_battery_physics(v, false)
			elif is_ev:
				if "engine_on" in v:
					v.set("engine_on", false)
				if "ignition" in v:
					v.set("ignition", false)

	_prune_loose_bat_cache()
	_tick_solar_panel_visuals()
	_tick_digital_dashboards()
	_tick_mod_lights()
	_tick_mod_item_collision_sanity()


func _tick_mod_item_collision_sanity() -> void:
	var ls: Variant = load("res://addons/alapok_core/layers.gd")
	var p_layer: int = (int(ls.get("PROPS")) | int(ls.get("INTERACT"))) if ls else (2 | 8)
	var p_mask: int = (int(ls.get("WORLD")) | int(ls.get("PROPS")) | int(ls.get("CHARACTERS")) | int(ls.get("VEHICLES"))) if ls else (1 | 2 | 4 | 16)
	var props_bit: int = int(ls.get("PROPS")) if ls else 2
	for grp: StringName in [&"tldmm_nos_bottle", &"tldmm_digital_dash", &"tldmm_mod_light", &"tldmm_mod_safe", &"tldmm_solar_panel"]:
		for n in get_tree().get_nodes_in_group(grp):
			if not is_instance_valid(n) or not (n is RigidBody3D) or not (n as Node).is_inside_tree():
				continue
			var rb := n as RigidBody3D
			if not rb.continuous_cd:
				rb.continuous_cd = true
			if rb.has_meta(&"tld_slot_saved") or rb.has_meta(&"tld_worn") or not rb.visible or rb.has_meta(&"carried_by") or rb.has_meta(&"attached_to") or rb.has_meta(&"parked_in") or rb.has_meta(&"grabbed_by"):
				continue
			var ll: Variant = rb.get_meta(&"loose_layers", [p_layer, p_mask])
			var want_l := int((ll as Array)[0]) if (ll is Array and (ll as Array).size() >= 2 and int((ll as Array)[0]) != 0) else p_layer
			var want_m := int((ll as Array)[1]) if (ll as Array and (ll as Array).size() >= 2 and int((ll as Array)[1]) != 0) else p_mask
			if (rb.collision_layer & props_bit) == 0:
				rb.collision_layer = want_l
			if rb.collision_mask == 0 and not rb.freeze:
				rb.collision_mask = want_m


func _protect_inventory_and_held_items() -> void:
	var p := _find_player()
	if p == null or not is_instance_valid(p) or not p.is_inside_tree():
		return
	var it := p.get_node_or_null(^"Interactor")
	var sc := get_tree().current_scene
	var hud := sc.get_node_or_null(^"Hud") if sc else null
	_protect_hud_and_held(p, it, hud)


func _protect_hud_and_held(p: Node3D, it: Node, hud: Node) -> void:
	var ls: Variant = load("res://addons/alapok_core/layers.gd")
	var def_layer: int = (int(ls.get("PROPS")) | int(ls.get("INTERACT"))) if ls else (2 | 8)
	var def_mask: int = (int(ls.get("WORLD")) | int(ls.get("PROPS")) | int(ls.get("CHARACTERS")) | int(ls.get("VEHICLES"))) if ls else (1 | 2 | 4 | 16)

	var held_body: RigidBody3D = null
	if it != null and is_instance_valid(it):
		var hv: Variant = it.get("held")
		if hv is RigidBody3D and is_instance_valid(hv as Object):
			held_body = hv as RigidBody3D

	if held_body != null and held_body.is_inside_tree():
		if held_body.has_meta(&"range_off"):
			var rm := int(held_body.get_meta(&"range_off"))
			held_body.remove_meta(&"range_off")
			held_body.process_mode = rm as Node.ProcessMode
		elif held_body.process_mode == Node.PROCESS_MODE_DISABLED:
			held_body.process_mode = Node.PROCESS_MODE_INHERIT
		if not held_body.visible:
			held_body.visible = true
		var h_att := held_body.get_node_or_null(^"Attachable")
		if h_att != null and bool(h_att.get("attached")) and h_att.has_method(&"detach"):
			h_att.call(&"detach")
		if not held_body.has_meta(&"loose_layers") and held_body.collision_layer != 0 and held_body.collision_mask != 0:
			held_body.set_meta(&"loose_layers", [held_body.collision_layer, held_body.collision_mask])

	if hud != null and is_instance_valid(hud) and "slots" in hud and hud.get("slots") is Array:
		var slots_arr := hud.get("slots") as Array
		for s_v: Variant in slots_arr:
			if not (s_v is RigidBody3D) or not is_instance_valid(s_v as Object):
				continue
			var b := s_v as RigidBody3D
			if not b.is_inside_tree():
				continue
			if b.has_meta(&"range_off"):
				var rm2 := int(b.get_meta(&"range_off"))
				b.remove_meta(&"range_off")
				b.process_mode = rm2 as Node.ProcessMode
			elif b.process_mode == Node.PROCESS_MODE_DISABLED:
				b.process_mode = Node.PROCESS_MODE_INHERIT
			if b == held_body:
				continue
			if not b.has_meta(&"keep_physics"):
				b.set_meta(&"keep_physics", true)
			var s_att := b.get_node_or_null(^"Attachable")
			if s_att != null and bool(s_att.get("attached")) and s_att.has_method(&"detach"):
				s_att.call(&"detach")
			if not b.has_meta(&"loose_layers"):
				if b.has_meta(&"tld_slot_saved"):
					var ts_v: Variant = b.get_meta(&"tld_slot_saved")
					if ts_v is Array and (ts_v as Array).size() >= 2 and int((ts_v as Array)[0]) != 0 and int((ts_v as Array)[1]) != 0:
						b.set_meta(&"loose_layers", [int((ts_v as Array)[0]), int((ts_v as Array)[1])])
				if not b.has_meta(&"loose_layers"):
					b.set_meta(&"loose_layers", [def_layer, def_mask])
			if b.has_meta(&"tld_slot_saved"):
				# Repair corrupt [0, 0] layers saved during CarryMode.FIXED -> _put_away transitions
				var saved_v: Variant = b.get_meta(&"tld_slot_saved")
				if saved_v is Array and (saved_v as Array).size() >= 3:
					var s_arr := saved_v as Array
					var ll_v: Variant = b.get_meta(&"loose_layers", [def_layer, def_mask])
					var fix_l := int((ll_v as Array)[0]) if (ll_v is Array and (ll_v as Array).size() >= 2 and int((ll_v as Array)[0]) != 0) else def_layer
					var fix_m := int((ll_v as Array)[1]) if (ll_v is Array and (ll_v as Array).size() >= 2 and int((ll_v as Array)[1]) != 0) else def_mask
					if int(s_arr[0]) == 0 or int(s_arr[1]) == 0:
						b.set_meta(&"tld_slot_saved", [fix_l if int(s_arr[0]) == 0 else int(s_arr[0]), fix_m if int(s_arr[1]) == 0 else int(s_arr[1]), int(s_arr[2])])
				# Keep pocketed items co-located with the player so physics range & terrain streaming never orphan them
				if b.collision_layer != 0:
					b.collision_layer = 0
				if b.collision_mask != 0:
					b.collision_mask = 0
				if b.visible:
					b.visible = false
				if not b.freeze:
					b.freeze = true
				var p_keep := p.global_position + Vector3(0.0, 1.15, 0.0)
				if b.global_position.distance_squared_to(p_keep) > 9.0:
					b.global_position = p_keep
					b.reset_physics_interpolation()


static func _shape_local_aabb(sh: Shape3D) -> AABB:
	if sh is BoxShape3D:
		var sz := (sh as BoxShape3D).size
		return AABB(-sz * 0.5, sz)
	if sh is SphereShape3D:
		var r := (sh as SphereShape3D).radius
		return AABB(Vector3(-r, -r, -r), Vector3(r * 2.0, r * 2.0, r * 2.0))
	if sh is CapsuleShape3D:
		var cap := sh as CapsuleShape3D
		var r := cap.radius
		var h := cap.height
		return AABB(Vector3(-r, -h * 0.5, -r), Vector3(r * 2.0, h, r * 2.0))
	if sh.has_meta(&"tldmm_aabb_cache"):
		return sh.get_meta(&"tldmm_aabb_cache") as AABB
	var dm := sh.get_debug_mesh()
	var bb := dm.get_aabb() if dm != null else AABB()
	sh.set_meta(&"tldmm_aabb_cache", bb)
	return bb


func _is_seat_collision_shape(v: Node, cs: CollisionShape3D) -> bool:
	if not is_instance_valid(cs) or cs.shape == null:
		return false
	if ("vclass" in v and str(v.get("vclass")) == "trailer") or v.get_node_or_null(^"Trailer") != null:
		return false
	if cs.has_meta(&"tldmm_is_seat_shape"):
		return bool(cs.get_meta(&"tldmm_is_seat_shape"))
	var nm := str(cs.name).to_lower()
	if nm.begins_with("bodyshapeboot"):
		cs.set_meta(&"tldmm_is_seat_shape", false)
		return false
	var tld_p := str(cs.get_meta(&"tld", "")).to_lower()
	if not tld_p.contains("floor") and not tld_p.contains("roof") and not tld_p.contains("belt") and not tld_p.contains("talaj"):
		if tld_p.contains("seat") or tld_p.contains("ules") or tld_p.contains("fejtamla") or nm.contains("seat") \
				or tld_p.contains("tengely") or tld_p.contains("tunnel") or tld_p.contains("alagut") \
				or tld_p.contains("steer") or tld_p.contains("kormany") or tld_p.contains("handbrake") or tld_p.contains("kezifek"):
			cs.set_meta(&"tldmm_is_seat_shape", true)
			return true

	var sb := cs.transform * _shape_local_aabb(cs.shape)
	var ctr := sb.get_center()

	# Center metal beam / transmission tunnel along the cabin floor centerline (works on car01 BodyShape37 & car07+ unlabeled beams)
	if absf(ctr.x) <= 0.22 and sb.size.x <= 0.36 and sb.size.y <= 0.28 and sb.size.z >= 0.70:
		var beam_in_cabin := true
		if "seats" in v and v.get("seats") is Array and not (v.get("seats") as Array).is_empty():
			var min_z := 999.0
			var max_z := -999.0
			var max_y := -999.0
			for sv: Variant in v.get("seats") as Array:
				if sv is Node3D and is_instance_valid(sv as Object):
					var spos := (sv as Node3D).position
					min_z = minf(min_z, spos.z)
					max_z = maxf(max_z, spos.z)
					max_y = maxf(max_y, spos.y)
			beam_in_cabin = (ctr.z >= min_z - 0.85 and ctr.z <= max_z + 0.65 and ctr.y <= max_y + 0.15)
		else:
			beam_in_cabin = (absf(ctr.z) <= 1.35 and absf(ctr.y) <= 0.45)
		if beam_in_cabin:
			cs.set_meta(&"tldmm_is_seat_shape", true)
			return true

	# Steering wheel & steering column shapes near SteeringPivot (car01 BodyShape30, SideCol (4), HelpText, instrument pod)
	var sp := v.get_node_or_null(^"SteeringPivot") as Node3D
	if sp != null and is_instance_valid(sp):
		if sb.size.x <= 0.50 and sb.size.y <= 0.45 and sb.size.z <= 0.55:
			var steer_box := AABB(sp.position + Vector3(-0.22, -0.26, -0.40), Vector3(0.44, 0.44, 0.50))
			if steer_box.intersects(sb) or steer_box.has_point(ctr):
				cs.set_meta(&"tldmm_is_seat_shape", true)
				return true

	if "seats" in v and v.get("seats") is Array:
		if sb.size.x <= 1.25 and sb.size.y <= 1.15 and sb.size.z <= 1.25:
			for sv: Variant in v.get("seats") as Array:
				if not (sv is Node3D) or not is_instance_valid(sv as Object):
					continue
				var s := sv as Node3D
				var b := s.basis.orthonormalized()
				var c_off: Vector3 = s.get("cushion_offset") if "cushion_offset" in s else Vector3(0, -0.32, 0)
				var c_sz: Vector3 = s.get("cushion_size") if "cushion_size" in s else Vector3(0.5, 0.75, 0.55)
				var c_box := Transform3D(b, s.position + b * c_off) * AABB(-c_sz * 0.5, c_sz)
				if c_box.grow(0.18).has_point(ctr):
					cs.set_meta(&"tldmm_is_seat_shape", true)
					return true
				if "has_backrest" in s and bool(s.get("has_backrest")):
					var br_sz := Vector3(c_sz.x, 0.65, 0.28)
					var br_pos := s.position + b * (c_off + Vector3(0.0, c_sz.y * 0.45 + 0.25, c_sz.z * 0.42))
					var br_box := Transform3D(b, br_pos) * AABB(-br_sz * 0.5, br_sz)
					if br_box.grow(0.18).has_point(ctr):
						cs.set_meta(&"tldmm_is_seat_shape", true)
						return true
	cs.set_meta(&"tldmm_is_seat_shape", false)
	return false


func _apply_seat_noclip() -> void:
	var p := _find_player()
	if p != null and is_instance_valid(p):
		var want_prio := 60 if _no_seat_collision else 0
		if p.process_physics_priority != want_prio:
			p.process_physics_priority = want_prio
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(v) or not ("ghost" in v):
			continue
		if not _no_seat_collision and not bool(v.get_meta(&"tldmm_noclip_was_on", false)):
			continue
		var gh_v: Variant = v.get("ghost")
		if not (gh_v is CollisionObject3D) or not is_instance_valid(gh_v as Object):
			continue
		var gh := gh_v as Node
		var sig := [v.get_child_count(), gh.get_child_count()]
		var cached_sig: Variant = v.get_meta(&"tldmm_noclip_sig", [])
		var pairs: Array = v.get_meta(&"tldmm_noclip_pairs", []) as Array
		if not (cached_sig is Array) or (cached_sig as Array) != sig:
			pairs = []
			var src: Array[CollisionShape3D] = []
			for c in v.get_children():
				if c is CollisionShape3D:
					src.append(c as CollisionShape3D)
			var gc: Array[CollisionShape3D] = []
			for c in gh.get_children():
				if c is CollisionShape3D and not c.is_queued_for_deletion():
					gc.append(c as CollisionShape3D)
			var lim := mini(src.size(), gc.size())
			for i in lim:
				if _is_seat_collision_shape(v, src[i]):
					pairs.append([src[i], gc[i]])
			v.set_meta(&"tldmm_noclip_sig", sig)
			v.set_meta(&"tldmm_noclip_pairs", pairs)
		var still_valid := true
		for pair_v: Variant in pairs:
			var pair := pair_v as Array
			var s_col := pair[0] as CollisionShape3D
			var g_col := pair[1] as CollisionShape3D
			if not is_instance_valid(s_col) or not is_instance_valid(g_col):
				still_valid = false
				continue
			var want_dis := true if _no_seat_collision else s_col.disabled
			if g_col.disabled != want_dis:
				g_col.disabled = want_dis
		if not still_valid:
			v.remove_meta(&"tldmm_noclip_sig")
		v.set_meta(&"tldmm_noclip_was_on", _no_seat_collision)


func _scene_daylight_factor() -> float:
	if not is_instance_valid(_daynight_cache):
		_daynight_cache = get_tree().root.find_child("DayNight", true, false)
		if _daynight_cache == null:
			for n in get_tree().get_nodes_in_group(&"net_sync"):
				if is_instance_valid(n) and "daylight" in n and "overcast" in n:
					_daynight_cache = n
					break
	if is_instance_valid(_daynight_cache) and "daylight" in _daynight_cache:
		var day := clampf(float(_daynight_cache.get("daylight")), 0.0, 1.0)
		var ovc := clampf(float(_daynight_cache.get("overcast")), 0.0, 1.0) if "overcast" in _daynight_cache else 0.0
		return day * (1.0 - 0.55 * ovc)
	return 1.0


func _tick_solar_panels_on_vehicle(v: Node, bat_cap: float, charge: float, dt: float) -> float:
	if not _modded_items_enabled or charge >= 1.0:
		v.set_meta(&"tldmm_solar_rate", 0.0)
		return 0.0
	var count := 0
	for sp in get_tree().get_nodes_in_group(&"tldmm_solar_panel"):
		if is_instance_valid(sp) and _attached_vehicle_of_prop(sp) == v:
			count += 1
	if count <= 0:
		v.set_meta(&"tldmm_solar_rate", 0.0)
		return 0.0
	var day_k := _scene_daylight_factor()
	if day_k <= 0.04:
		v.set_meta(&"tldmm_solar_rate", 0.0)
		return 0.0
	var rate := SOLAR_PANEL_CHARGE_RATE * float(count) * day_k / bat_cap
	v.set_meta(&"tldmm_solar_rate", rate)
	return rate * dt


func _tick_solar_panel_visuals() -> void:
	var day_k := _scene_daylight_factor() if _modded_items_enabled else 0.0
	for sp in get_tree().get_nodes_in_group(&"tldmm_solar_panel"):
		if is_instance_valid(sp):
			_refresh_solar_panel_visual(sp, day_k)


func _tick_ev_vehicle_pre(v: Node, _dt: float) -> void:
	v.set_meta(&"tldmm_ev_was_active", true)
	_silence_combustion_sounds(v)
	var has_pwr := _vehicle_has_electric_power(v)
	var bn := v.get_node_or_null(^"Battery")
	var has_bat := bn != null and bool(bn.get("mounted")) and (_get_battery_charge(bn) > 0.01)

	# Apply electric motor torque & top-speed responsiveness once per mount
	if not bool(v.get_meta(&"tldmm_ev_tuned", false)):
		v.set_meta(&"tldmm_ev_tuned", true)
		for fk: String in ["engine_force", "_base_force"]:
			if fk in v:
				v.set(fk, float(v.get(fk)) * 1.22)
		for sk: String in ["top_speed", "max_speed"]:
			if sk in v and float(v.get(sk)) > 0.0:
				v.set(sk, float(v.get(sk)) * 1.12)

	var ign_now := ("ignition" in v) and bool(v.get("ignition"))
	var was_ign := bool(v.get_meta(&"tldmm_ev_was_ign", false))
	v.set_meta(&"tldmm_ev_was_ign", ign_now)

	if not has_bat or not has_pwr:
		if "engine_on" in v:
			v.set("engine_on", false)
		if "starter" in v:
			v.set("starter", false)
		if "ignition" in v:
			v.set("ignition", false)
		return

	# Stash real fuel & supply virtual clean conditions so Electric Motor never needs gas/oil or stalls with wrong fuel
	if "fuel" in v:
		v.set_meta(&"tldmm_ev_fuel_stash", [
			float(v.get("fuel")),
			float(v.get("fuel_diesel")) if "fuel_diesel" in v else 0.0,
			float(v.get("fuel_oil")) if "fuel_oil" in v else 0.0,
			float(v.get("tank_water")) if "tank_water" in v else 0.0,
		])
		v.set("fuel", maxf(float(v.get("fuel")), 2.0))
		if "fuel_diesel" in v:
			v.set("fuel_diesel", 0.0)
		if "fuel_oil" in v:
			v.set("fuel_oil", 0.0)
		if "tank_water" in v:
			v.set("tank_water", 0.0)
	if "oil" in v and "oil_cap" in v:
		v.set("oil", maxf(float(v.get("oil")), float(v.get("oil_cap"))))
	if "engine_temp" in v:
		v.set("engine_temp", clampf(float(v.get("engine_temp")), 20.0, 50.0))

	# Instant silent electric motor start when ignition is ON or driver engages
	if "starter" in v and bool(v.get("starter")):
		v.set("starter", false)
		if "cranking" in v:
			v.set("cranking", 0.0)
		if "ignition" in v:
			v.set("ignition", true)
		if "engine_on" in v:
			v.set("engine_on", true)
	elif ign_now and not was_ign and "engine_on" in v:
		v.set("engine_on", true)
	elif not _no_auto_start and not bool(v.get("engine_on")) and "throttle_input" in v and absf(float(v.get("throttle_input"))) > 0.05:
		if "ignition" in v:
			v.set("ignition", true)
		v.set("engine_on", true)


func _tick_ev_vehicle_post(v: Node, _dt: float) -> void:
	# Restore untouched fuel & fluid values so Electric Motor never consumes tank fuel
	if v.has_meta(&"tldmm_ev_fuel_stash"):
		var fs := v.get_meta(&"tldmm_ev_fuel_stash") as Array
		v.remove_meta(&"tldmm_ev_fuel_stash")
		if fs.size() >= 4 and "fuel" in v:
			v.set("fuel", float(fs[0]))
			if "fuel_diesel" in v:
				v.set("fuel_diesel", float(fs[1]))
			if "fuel_oil" in v:
				v.set("fuel_oil", float(fs[2]))
			if "tank_water" in v:
				v.set("tank_water", float(fs[3]))

	var bn := v.get_node_or_null(^"Battery")
	var has_bat := bn != null and bool(bn.get("mounted")) and (_get_battery_charge(bn) > 0.01)
	if not has_bat:
		if "engine_on" in v:
			v.set("engine_on", false)
		if "starter" in v:
			v.set("starter", false)
		if "ignition" in v:
			v.set("ignition", false)
	else:
		if "starter" in v and bool(v.get("starter")):
			v.set("starter", false)
		if "cranking" in v:
			v.set("cranking", 0.0)
		if "ignition" in v and bool(v.get("ignition")) and "engine_on" in v:
			v.set("engine_on", true)
	_tick_ev_vehicle_audio(v)


func _get_vehicle_sounds_node(v: Node) -> Node:
	if not is_instance_valid(v):
		return null
	var cs := v.get_node_or_null(^"Sounds")
	if cs == null:
		cs = v.get_node_or_null(^"CarSounds")
	return cs


func _clear_ev_vehicle_state(v: Node) -> void:
	v.remove_meta(&"tldmm_ev_was_active")
	v.remove_meta(&"tldmm_ev_was_ign")
	v.remove_meta(&"tldmm_ev_tuned")
	v.remove_meta(&"tldmm_ev_fuel_stash")
	v.remove_meta(&"tldmm_ev_smooth_kmh")
	v.remove_meta(&"tldmm_ev_smooth_vol")
	v.remove_meta(&"tldmm_ev_smooth_pitch")
	var hum := v.get_node_or_null(^"TLDMMEvHum") as AudioStreamPlayer3D
	if hum != null:
		hum.stop()
		hum.queue_free()
	var cs := _get_vehicle_sounds_node(v)
	if cs != null:
		for ch_name: String in ["_idle", "_rev", "_starter", "_layer"]:
			var ap: Variant = cs.get(ch_name)
			if ap is AudioStreamPlayer3D and is_instance_valid(ap as Object):
				var pl := ap as AudioStreamPlayer3D
				if pl.has_meta(&"tldmm_orig_audio"):
					var oa := pl.get_meta(&"tldmm_orig_audio") as Array
					pl.remove_meta(&"tldmm_orig_audio")
					if oa.size() >= 2:
						if oa[0] is AudioStream:
							pl.stream = oa[0] as AudioStream
						pl.max_db = float(oa[1])
				else:
					pl.max_db = 4.0
				pl.volume_db = 0.0
		if cs.has_method(&"engine_changed"):
			cs.call(&"engine_changed")


func _get_silent_wav() -> AudioStreamWAV:
	if _silent_wav_stream != null:
		return _silent_wav_stream
	var sr := 8000
	var count := 1600
	var data := PackedByteArray()
	data.resize(count * 2)
	data.fill(0)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	wav.data = data
	_silent_wav_stream = wav
	return wav


func _silence_combustion_sounds(v: Node) -> void:
	if not is_instance_valid(v):
		return
	var silent := _get_silent_wav()
	var cs := _get_vehicle_sounds_node(v)
	if cs != null:
		if "_engine_on" in cs:
			cs.set("_engine_on", false)
		if "_rev_s" in cs:
			cs.set("_rev_s", 0.0)
		if "_was_cranking" in cs:
			cs.set("_was_cranking", false)
		var blocked_paths: PackedStringArray = []
		for dkey: String in ["_own", "_streams"]:
			var dv: Variant = cs.get(dkey) if dkey in cs else null
			if dv is Dictionary:
				for sk: String in ["idle", "rev", "start", "stop", "layer"]:
					var sp_s := str((dv as Dictionary).get(sk, ""))
					if sp_s != "":
						blocked_paths.append(sp_s.to_lower())
		var keep_players: Array[Object] = []
		for kname: String in ["_reverse", "_roll", "_slide", "_skid", "_wet", "_spray", "_brake", "_horn", "_sunroof_slide"]:
			var kp: Variant = cs.get(kname) if kname in cs else null
			if kp is Object and is_instance_valid(kp as Object):
				keep_players.append(kp as Object)
		for ch_name: String in ["_idle", "_rev", "_starter", "_layer"]:
			var ap: Variant = cs.get(ch_name) if ch_name in cs else null
			if ap is AudioStreamPlayer3D and is_instance_valid(ap as Object):
				var pl := ap as AudioStreamPlayer3D
				if pl.stream != silent:
					if not pl.has_meta(&"tldmm_orig_audio"):
						pl.set_meta(&"tldmm_orig_audio", [pl.stream, pl.max_db])
					pl.stream = silent
				if pl.max_db > -80.0:
					pl.max_db = -80.0
				pl.volume_db = -80.0
				if pl.playing:
					pl.stop()
		for ch in cs.get_children():
			if ch is AudioStreamPlayer3D and not keep_players.has(ch):
				var sp := ch as AudioStreamPlayer3D
				if sp.stream != null and sp.stream != silent:
					var spath := str(sp.stream.resource_path).to_lower()
					var match_comb := spath in blocked_paths
					if not match_comb:
						match_comb = spath.contains("engine") or spath.contains("alap") or spath.contains("motorsound") or spath.contains("starter") or spath.contains("stop.ogg") or spath.contains("motor")
					if match_comb:
						sp.max_db = -80.0
						sp.volume_db = -80.0
						if sp.playing:
							sp.stop()


func _get_ev_hum_stream() -> AudioStreamWAV:
	if _ev_hum_stream != null:
		return _ev_hum_stream
	var sr := 44100
	var pad := 256 # wrapped guard frames before loop_begin & after loop_end eliminate resampler loop-seam static
	var period_frames := sr * 4
	var total_frames := pad + period_frames + pad
	var data := PackedByteArray()
	data.resize(total_frames * 2)
	for i in total_frames:
		var t := float(i - pad) / float(sr)
		# Clean, warm EV motor hum (integer Hz cycles: 96, 192, 288, 384 Hz -> 0 loop seam glitch)
		var w := 0.56 * sin(TAU * 96.0 * t) + 0.28 * sin(TAU * 192.0 * t) + 0.11 * sin(TAU * 288.0 * t) + 0.05 * sin(TAU * 384.0 * t)
		var s := clampi(roundi(w * 9800.0), -32767, 32767)
		data.encode_s16(i * 2, s)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = pad
	wav.loop_end = pad + period_frames
	wav.data = data
	_ev_hum_stream = wav
	return wav


func _tick_ev_vehicle_audio(v: Node) -> void:
	if not is_instance_valid(v):
		return
	_silence_combustion_sounds(v)
	var cs := _get_vehicle_sounds_node(v)

	var hum := v.get_node_or_null(^"TLDMMEvHum") as AudioStreamPlayer3D
	if hum == null:
		hum = AudioStreamPlayer3D.new()
		hum.name = "TLDMMEvHum"
		hum.stream = _get_ev_hum_stream()
		hum.unit_size = 7.0
		hum.max_db = 2.0
		hum.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		hum.bus = &"Effects" if AudioServer.get_bus_index(&"Effects") >= 0 else &"Master"
		v.add_child(hum)

	var eng_on := ("engine_on" in v) and bool(v.get("engine_on"))
	var raw_kmh := absf(float(v.call("speed_kmh"))) if v.has_method("speed_kmh") else ((v as RigidBody3D).linear_velocity.length() * 3.6 if v is RigidBody3D else 0.0)
	var prev_kmh := float(v.get_meta(&"tldmm_ev_smooth_kmh", raw_kmh))
	var smooth_kmh := lerpf(prev_kmh, raw_kmh, 0.22) if absf(raw_kmh - prev_kmh) < 5.0 else raw_kmh
	v.set_meta(&"tldmm_ev_smooth_kmh", smooth_kmh)

	# Strictly silent at >= 30 km/h with hysteresis to prevent loop restart clicks at boundary
	var stop_thresh := EV_SILENT_KMH + 0.35 if hum.playing else EV_SILENT_KMH - 0.35
	if not eng_on or smooth_kmh >= stop_thresh:
		v.set_meta(&"tldmm_ev_smooth_vol", -75.0)
		if hum.playing:
			hum.stop()
		return

	var spd_n := clampf(smooth_kmh / EV_SILENT_KMH, 0.0, 1.0)
	var fade := 1.0 if smooth_kmh <= 22.0 else clampf((EV_SILENT_KMH - smooth_kmh) / 8.0, 0.0, 1.0)
	var want_db := lerpf(-22.0, -10.5, clampf(smooth_kmh / 18.0, 0.0, 1.0)) + linear_to_db(maxf(fade, 0.001))
	if cs != null and cs.has_method(&"_inside_db"):
		want_db += float(cs.call(&"_inside_db")) * 0.55
	want_db = clampf(want_db, -75.0, 0.0)
	var want_pitch := lerpf(0.72, 1.44, spd_n)

	var prev_vol := float(v.get_meta(&"tldmm_ev_smooth_vol", want_db if hum.playing else -55.0))
	var prev_pitch := float(v.get_meta(&"tldmm_ev_smooth_pitch", want_pitch))
	var cur_vol := move_toward(prev_vol, want_db, 1.8)
	var cur_pitch := move_toward(prev_pitch, want_pitch, 0.03)
	v.set_meta(&"tldmm_ev_smooth_vol", cur_vol)
	v.set_meta(&"tldmm_ev_smooth_pitch", cur_pitch)
	hum.volume_db = cur_vol
	hum.pitch_scale = cur_pitch
	if not hum.playing and cur_vol > -65.0:
		hum.play()


func _vehicle_has_electric_power(v: Node) -> bool:
	if not is_instance_valid(v):
		return false
	var bn := v.get_node_or_null(^"Battery")
	if bn == null:
		return false
	var mounted := bool(bn.get("mounted"))
	if not mounted:
		return false
	if _vehicle_has_ev_motor(v):
		return _get_battery_charge(bn) > 0.01
	return _get_battery_charge(bn) > 0.01 or (("engine_on" in v) and bool(v.get("engine_on")))


func _vehicle_has_ignition_power(v: Node) -> bool:
	if not _vehicle_has_electric_power(v):
		return false
	return ("ignition" in v) and bool(v.get("ignition"))


func _attached_electrics_drain(v: Node) -> float:
	var drain := 0.0
	var ign_pwr := _vehicle_has_ignition_power(v)
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if not is_instance_valid(att) or not bool(att.get("attached")):
			continue
		var prop := att.get_parent()
		if prop == null or _attached_vehicle_of_prop(prop) != v:
			continue
		var fl := prop.get_node_or_null(^"FlashlightWorks")
		if fl != null and bool(fl.get("_on")):
			drain += 0.0020
		var tv := prop.get_node_or_null(^"TV")
		if tv != null and (bool(tv.get("on")) or bool(tv.get("playing"))):
			drain += 0.0030
		if ign_pwr and prop.is_in_group(&"tldmm_digital_dash") and bool(prop.get_meta(&"tldmm_dash_active", false)):
			drain += DIGITAL_DASH_DRAIN
		if ign_pwr and prop.is_in_group(&"tldmm_mod_light") and bool(prop.get_meta(&"tldmm_light_active", false)):
			drain += MOD_LIGHT_DRAIN
	return drain


func _cutoff_attached_electrics(v: Node) -> bool:
	var any := false
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if not is_instance_valid(att) or not bool(att.get("attached")):
			continue
		var prop := att.get_parent()
		if prop == null or _attached_vehicle_of_prop(prop) != v:
			continue
		var fl := prop.get_node_or_null(^"FlashlightWorks")
		if fl != null and bool(fl.get("_on")):
			any = true
			if fl.has_method("_set_on"):
				fl.call("_set_on", false)
			else:
				var sw := fl.get_node_or_null(^"Switch")
				if sw:
					sw.emit_signal(&"used", null)
		var tv := prop.get_node_or_null(^"TV")
		if tv != null and (bool(tv.get("on")) or bool(tv.get("playing"))):
			any = true
			if tv.has_method("set_on"):
				tv.call("set_on", false)
			elif "on" in tv:
				tv.set("on", false)
		if prop.is_in_group(&"tldmm_mod_light") and (bool(prop.get_meta(&"tldmm_light_active", false)) or bool(prop.get_meta(&"tldmm_light_want_on", false))):
			any = true
			prop.set_meta(&"tldmm_light_want_on", false)
			prop.set_meta(&"tldmm_light_active", false)
			_refresh_mod_light(prop)
	return any


func _vehicle_interior_light_usables(v: Node) -> Array[Node]:
	var out: Array[Node] = []
	if not is_instance_valid(v):
		return out
	for nm: String in ["Spot_interior_light", "Spot_interior_light_bus"]:
		var area := v.get_node_or_null(NodePath(nm))
		if area == null:
			continue
		for c in area.get_children():
			if "on" in c and c.has_signal(&"toggled"):
				out.append(c)
	return out


func _on_interior_light_toggled(on: bool, veh_id: int, usable_id: int) -> void:
	if not _fix_battery or not on:
		return
	var v_obj := instance_from_id(veh_id)
	var u_obj := instance_from_id(usable_id)
	if not (v_obj is Node) or not is_instance_valid(v_obj) or not (u_obj is Node) or not is_instance_valid(u_obj):
		return
	var v := v_obj as Node
	var bn := v.get_node_or_null(^"Battery")
	if bn == null:
		return
	var mounted := bool(bn.get("mounted"))
	var usable := mounted and (_get_battery_charge(bn) > 0.01 or (("engine_on" in v) and bool(v.get("engine_on"))))
	if not usable:
		var u := u_obj as Node
		u.set("on", false)
		u.emit_signal(&"toggled", false)
		if _bat_toast_cd <= 0.0:
			_bat_toast_cd = 2.0
			_toast("Battery missing! Mount a charged battery under the hood." if not mounted else "Battery dead (0%)! Recharge in Mod Menu or swap battery.")


func _enforce_battery_physics(v: Node, is_post: bool) -> void:
	if not is_instance_valid(v):
		return
	var bn := v.get_node_or_null(^"Battery")
	if bn == null:
		return
	var mounted := bool(bn.get("mounted"))
	var eng_on := ("engine_on" in v) and bool(v.get("engine_on"))
	var charge := _get_battery_charge(bn)
	# If battery is physically removed (not mounted), ALL electrics must shut off immediately!
	var usable := mounted and (charge > 0.01 or eng_on)
	if usable:
		return
	var tried_elec := false
	if not eng_on or not mounted:
		if "starter" in v and bool(v.get("starter")):
			tried_elec = true
			v.set("starter", false)
		if "cranking" in v and float(v.get("cranking")) > 0.0:
			v.set("cranking", 0.0)
		if "ignition" in v and bool(v.get("ignition")):
			tried_elec = true
			v.set("ignition", false)
		v.set_meta(&"tldmm_keep_ign", false)
	if "lights_on" in v and bool(v.get("lights_on")):
		tried_elec = true
		if v.has_method("set_lights"):
			v.call("set_lights", false)
		v.set("lights_on", false)
	if "light_mode" in v and int(v.get("light_mode")) != 0:
		v.set("light_mode", 0)
	if "horn_on" in v and bool(v.get("horn_on")):
		tried_elec = true
		v.set("horn_on", false)
	for il_u in _vehicle_interior_light_usables(v):
		if bool(il_u.get("on")):
			tried_elec = true
			il_u.set("on", false)
			il_u.emit_signal(&"toggled", false)
	var rs := v.get_node_or_null(^"RadioSound")
	if rs != null and int(rs.get("volume")) > 0:
		tried_elec = true
		rs.call("_apply", 0, bool(rs.get("fm")), float(rs.get("dial")))
	if _cutoff_attached_electrics(v):
		tried_elec = true
	if not is_post and tried_elec and _bat_toast_cd <= 0.0:
		var p := _find_player()
		var near_player := p != null and (v == _driven_vehicle_of(p) or (v is Node3D and p.global_position.distance_to((v as Node3D).global_position) < 6.0))
		if near_player:
			_bat_toast_cd = 2.0
			_toast("Battery missing! Mount a charged battery under the hood." if not mounted else "Battery dead (0%)! Recharge in Mod Menu or swap battery.")


# ==================================================================
# NITROUS OXIDE (NOS) SYSTEM — BOTTLES, NITROGEN, DIAL & SHIFT BOOST
# ==================================================================

func _make_nos_icon_tex() -> Texture2D:
	if _nos_icon_cache != null:
		return _nos_icon_cache
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(16, 54):
		for x in range(21, 43):
			var c := Color("#1673FF")
			if y >= 28 and y <= 38:
				c = Color("#E62E2D")
			elif y in [22, 46]:
				c = Color("#CFD6E2")
			if x < 25:
				c = c.lightened(0.22)
			elif x > 38:
				c = c.darkened(0.28)
			img.set_pixel(x, y, c)
	for y in range(8, 16):
		for x in range(27, 37):
			img.set_pixel(x, y, Color("#D4AF37"))
	_nos_icon_cache = ImageTexture.create_from_image(img)
	return _nos_icon_cache


func _get_nos_mouth_script() -> GDScript:
	if _nos_mouth_script == null:
		_nos_mouth_script = GDScript.new()
		_nos_mouth_script.source_code = "extends Node3D\nvar _rim: float = 0.255\nvar _r1: float = 0.085\n"
		_nos_mouth_script.reload()
	return _nos_mouth_script


func _create_nos_bottle_node(amount_l: float = NOS_BOTTLE_CAP, dial_pct: float = 0.60) -> RigidBody3D:
	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var p_layer: int = (int(lay_scr.get("PROPS")) | int(lay_scr.get("INTERACT"))) if lay_scr else (2 | 8)
	var p_mask: int = (int(lay_scr.get("WORLD")) | int(lay_scr.get("PROPS")) | int(lay_scr.get("CHARACTERS")) | int(lay_scr.get("VEHICLES"))) if lay_scr else (1 | 2 | 4 | 16)
	var i_layer: int = int(lay_scr.get("INTERACT")) if lay_scr else 8

	var body := RigidBody3D.new()
	body.name = "NOS_Bottle_%d" % Time.get_ticks_usec()
	body.mass = 8.5
	body.continuous_cd = true
	body.collision_layer = p_layer
	body.collision_mask = p_mask
	body.set_meta(&"loose_layers", [p_layer, p_mask])
	body.set_meta(&"tld_made", ["mod://nos_bottle", "nos_bottle"])
	body.set_meta(&"display_name", "NOS Bottle")
	body.set_meta(&"liquid", {
		"kind": "nitrogen",
		"amount": clampf(amount_l, 0.0, NOS_BOTTLE_CAP),
		"size": NOS_BOTTLE_CAP,
	})
	body.set_meta(&"tldmm_nos_dial", clampf(dial_pct, 0.20, 1.00))
	body.add_to_group(&"tldmm_nos_bottle")

	var cs := CollisionShape3D.new()
	cs.name = "BodyCol"
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.078
	cyl.height = 0.44
	cs.shape = cyl
	cs.position = Vector3(0.0, 0.02, 0.0)
	body.add_child(cs)

	var m_blue := StandardMaterial3D.new()
	m_blue.albedo_color = Color("#0F66FF")
	m_blue.metallic = 0.45
	m_blue.roughness = 0.22

	var m_red := StandardMaterial3D.new()
	m_red.albedo_color = Color("#E62E2D")
	m_red.metallic = 0.35
	m_red.roughness = 0.28

	var m_chrome := StandardMaterial3D.new()
	m_chrome.albedo_color = Color("#D8DEE9")
	m_chrome.metallic = 0.85
	m_chrome.roughness = 0.18

	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color("#D4AF37")
	m_brass.metallic = 0.82
	m_brass.roughness = 0.24

	var tank := MeshInstance3D.new()
	tank.name = "TankMesh"
	var tm := CylinderMesh.new()
	tm.top_radius = 0.075
	tm.bottom_radius = 0.075
	tm.height = 0.32
	tank.mesh = tm
	tank.material_override = m_blue
	tank.position = Vector3(0.0, -0.02, 0.0)
	body.add_child(tank)

	var shoulder := MeshInstance3D.new()
	shoulder.name = "ShoulderMesh"
	var shm := CylinderMesh.new()
	shm.top_radius = 0.032
	shm.bottom_radius = 0.075
	shm.height = 0.055
	shoulder.mesh = shm
	shoulder.material_override = m_blue
	shoulder.position = Vector3(0.0, 0.165, 0.0)
	body.add_child(shoulder)

	var band := MeshInstance3D.new()
	band.name = "LabelBand"
	var bm := CylinderMesh.new()
	bm.top_radius = 0.0765
	bm.bottom_radius = 0.0765
	bm.height = 0.10
	band.mesh = bm
	band.material_override = m_red
	band.position = Vector3(0.0, 0.0, 0.0)
	body.add_child(band)

	for sy: float in [-0.11, 0.09]:
		var strap := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.078
		sm.bottom_radius = 0.078
		sm.height = 0.016
		strap.mesh = sm
		strap.material_override = m_chrome
		strap.position = Vector3(0.0, sy, 0.0)
		body.add_child(strap)

	var valve := MeshInstance3D.new()
	valve.name = "ValveStem"
	var vm := CylinderMesh.new()
	vm.top_radius = 0.022
	vm.bottom_radius = 0.026
	vm.height = 0.065
	valve.mesh = vm
	valve.material_override = m_brass
	valve.position = Vector3(0.0, 0.22, 0.0)
	body.add_child(valve)

	var knob := MeshInstance3D.new()
	knob.name = "DialKnob"
	var km := CylinderMesh.new()
	km.top_radius = 0.030
	km.bottom_radius = 0.030
	km.height = 0.016
	knob.mesh = km
	knob.material_override = m_red
	knob.position = Vector3(0.0, 0.258, 0.0)
	body.add_child(knob)

	var gauge_bezel := MeshInstance3D.new()
	gauge_bezel.name = "GaugeBezel"
	var gbm := CylinderMesh.new()
	gbm.top_radius = 0.028
	gbm.bottom_radius = 0.028
	gbm.height = 0.014
	gauge_bezel.mesh = gbm
	gauge_bezel.material_override = m_chrome
	gauge_bezel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	gauge_bezel.position = Vector3(0.0, 0.225, 0.036)
	body.add_child(gauge_bezel)

	var gauge_face := MeshInstance3D.new()
	gauge_face.name = "GaugeFace"
	var gfm := CylinderMesh.new()
	gfm.top_radius = 0.024
	gfm.bottom_radius = 0.024
	gfm.height = 0.016
	gauge_face.mesh = gfm
	var m_white := StandardMaterial3D.new()
	m_white.albedo_color = Color("#F4F6FA")
	m_white.roughness = 0.4
	gauge_face.material_override = m_white
	gauge_face.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	gauge_face.position = Vector3(0.0, 0.225, 0.037)
	body.add_child(gauge_face)

	var needle_pivot := Node3D.new()
	needle_pivot.name = "DialNeedle"
	needle_pivot.position = Vector3(0.0, 0.225, 0.047)
	body.add_child(needle_pivot)
	var needle := MeshInstance3D.new()
	var nm := BoxMesh.new()
	nm.size = Vector3(0.004, 0.020, 0.003)
	needle.mesh = nm
	needle.position = Vector3(0.0, 0.008, 0.0)
	var m_ndl := StandardMaterial3D.new()
	m_ndl.albedo_color = Color("#FF2200")
	m_ndl.emission_enabled = true
	m_ndl.emission = Color("#FF3B00")
	m_ndl.emission_energy_multiplier = 1.4
	needle.material_override = m_ndl
	needle_pivot.add_child(needle)

	var mouth := Node3D.new()
	mouth.name = "Mouth"
	mouth.set_script(_get_nos_mouth_script())
	body.add_child(mouth)

	var att_scr: Variant = load(ATTACHABLE_SCRIPT)
	if att_scr is Script:
		var att: Node = (att_scr as Script).new() as Node
		if att != null:
			att.set("rigid", true)
			att.set("sits", false)
			body.add_child(att)

	var dial_area := Area3D.new()
	dial_area.name = "NOSDialArea"
	dial_area.collision_layer = i_layer
	dial_area.collision_mask = 0
	dial_area.monitoring = false
	var dcs := CollisionShape3D.new()
	var dsh := SphereShape3D.new()
	dsh.radius = 0.13
	dcs.shape = dsh
	dcs.position = Vector3(0.0, 0.225, 0.015)
	dial_area.add_child(dcs)
	var usable_scr: Variant = load("res://addons/alapok_character/usable.gd")
	if usable_scr is Script:
		var usable: Node = (usable_scr as Script).new() as Node
		if usable != null:
			usable.set("saveable", false)
			usable.set("cooldown", 0.15)
			usable.set("mode", 0)
			usable.connect(&"used", Callable(self, "_on_nos_dial_used").bind(body.get_instance_id()))
			dial_area.add_child(usable)
	body.add_child(dial_area)

	_refresh_nos_bottle_visuals(body)
	return body


func _get_nos_bottle_dial(b: Node) -> float:
	if not is_instance_valid(b):
		return 0.60
	return clampf(snappedf(float(b.get_meta(&"tldmm_nos_dial", 0.60)), 0.10), 0.10, 1.00)


func _nos_bottle_cap(b: Node) -> float:
	if not is_instance_valid(b):
		return NOS_BOTTLE_CAP
	var liq: Dictionary = b.get_meta(&"liquid", {}) as Dictionary
	return maxf(float(liq.get("size", NOS_BOTTLE_CAP)), 0.5)


func _nos_bottle_nitrogen(b: Node) -> float:
	if not is_instance_valid(b):
		return 0.0
	var liq: Variant = b.get_meta(&"liquid", null)
	if not (liq is Dictionary):
		return 0.0
	var ld := liq as Dictionary
	if ld.has("mix") and ld["mix"] is Dictionary:
		return maxf(float((ld["mix"] as Dictionary).get("nitrogen", 0.0)), 0.0)
	if str(ld.get("kind", "")) == "nitrogen":
		return maxf(float(ld.get("amount", 0.0)), 0.0)
	return 0.0


func _nos_calc_stats(dial: float, active_bottles: int) -> Dictionary:
	var d := clampf(dial, 0.10, 1.00)
	var n := maxi(active_bottles, 1)
	var per_boost := lerpf(0.20, 1.80, pow(d, 1.15))
	var multi := 1.0 + 0.55 * float(n - 1)
	return {
		"boost_k": per_boost * multi,
		"top_k": lerpf(0.10, 0.78, d) + 0.12 * float(n - 1),
		"drain_per_s": lerpf(0.12, 1.30, pow(d, 1.45)),
	}


func _refresh_nos_bottle_visuals(b: Node) -> void:
	if not is_instance_valid(b):
		return
	var dial := _get_nos_bottle_dial(b)
	var needle := b.get_node_or_null(^"DialNeedle") as Node3D
	if needle:
		var ang := lerpf(120.0, -120.0, inverse_lerp(0.10, 1.00, dial))
		needle.rotation_degrees = Vector3(0.0, 0.0, ang)
	var knob := b.get_node_or_null(^"DialKnob") as Node3D
	if knob:
		knob.rotation_degrees = Vector3(0.0, dial * 300.0, 0.0)
	var usable := b.get_node_or_null(^"NOSDialArea/Usable")
	if usable:
		var nitro := _nos_bottle_nitrogen(b)
		var cap := _nos_bottle_cap(b)
		var st := _nos_calc_stats(dial, 1)
		usable.set("text", "NOS Dial: %d%% (+%d%% Power | %.2f L/s)\nNitrogen: %.1f / %.1f L  —  [E] Open Dial UI  ·  [G] Attach" % [
			roundi(dial * 100.0), roundi(float(st["boost_k"]) * 100.0), float(st["drain_per_s"]), nitro, cap])


func _nos_vehicle_of_bottle(b: Node) -> Node:
	return _attached_vehicle_of_prop(b)


func _attached_vehicle_of_prop(prop: Node) -> Node:
	if not is_instance_valid(prop):
		return null
	var att := prop.get_node_or_null(^"Attachable")
	if att == null or not bool(att.get("attached")):
		return null
	if not prop.has_meta(&"attached_to"):
		return null
	var tgt: Variant = prop.get_meta(&"attached_to")
	if not (tgt is Node) or not is_instance_valid(tgt as Object):
		return null
	var tn := tgt as Node
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if is_instance_valid(v) and (v == tn or (v as Node).is_ancestor_of(tn)):
			return v
	return null


func _nos_bottles_on_vehicle(v: Node) -> Array[Node]:
	var out: Array[Node] = []
	if not is_instance_valid(v):
		return out
	for b in get_tree().get_nodes_in_group(&"tldmm_nos_bottle"):
		if is_instance_valid(b) and _nos_vehicle_of_bottle(b) == v:
			out.append(b)
	return out


func _get_vehicle_nos_dial(v: Node) -> float:
	if not is_instance_valid(v):
		return 0.60
	if v.has_meta(&"tldmm_nos_dial"):
		return clampf(snappedf(float(v.get_meta(&"tldmm_nos_dial")), 0.10), 0.10, 1.00)
	var list := _nos_bottles_on_vehicle(v)
	if not list.is_empty():
		return _get_nos_bottle_dial(list[0])
	return 0.60


func _set_nos_bottle_dial(b: Node, dial: float, notify: bool = true) -> void:
	if not is_instance_valid(b):
		return
	var d := clampf(snappedf(dial, 0.10), 0.10, 1.00)
	var veh := _nos_vehicle_of_bottle(b)
	if veh != null:
		_set_vehicle_nos_dial(veh, d, notify)
		return
	b.set_meta(&"tldmm_nos_dial", d)
	_refresh_nos_bottle_visuals(b)
	if notify:
		var st := _nos_calc_stats(d, 1)
		_toast("NOS Dial: %d%% (+%d%% Power, %.2f L/s)" % [roundi(d * 100.0), roundi(float(st["boost_k"]) * 100.0), float(st["drain_per_s"])])


func _set_vehicle_nos_dial(v: Node, dial: float, notify: bool = true) -> void:
	if not is_instance_valid(v):
		return
	var d := clampf(snappedf(dial, 0.10), 0.10, 1.00)
	v.set_meta(&"tldmm_nos_dial", d)
	var list := _nos_bottles_on_vehicle(v)
	for b in list:
		b.set_meta(&"tldmm_nos_dial", d)
		_refresh_nos_bottle_visuals(b)
	if v == _target and is_instance_valid(_nos_dial_slider):
		if is_instance_valid(_nos_v_box):
			_nos_v_box.visible = _modded_items_enabled
		_nos_dial_syncing = true
		_nos_dial_slider.value = roundf(d * 100.0)
		if is_instance_valid(_nos_dial_val_lbl):
			_nos_dial_val_lbl.text = "%d%%" % roundi(d * 100.0)
		_nos_dial_syncing = false
	if notify:
		var st := _nos_calc_stats(d, maxi(list.size(), 1))
		_toast("NOS Dial synced to %d%% across %d bottle(s) (+%d%% thrust)" % [
			roundi(d * 100.0), list.size(), roundi(float(st["boost_k"]) * 100.0)])


func _on_nos_dial_used(_by: Node, bottle_id: int) -> void:
	var obj := instance_from_id(bottle_id)
	if not (obj is Node) or not is_instance_valid(obj as Object):
		return
	_open_nos_dial_modal(obj as Node)


func _build_nos_dial_modal() -> void:
	_nos_dial_modal = Control.new()
	_nos_dial_modal.name = "NOSDialModal"
	_nos_dial_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nos_dial_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_nos_dial_modal.visible = false
	add_child(_nos_dial_modal)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.48)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close_nos_dial_modal())
	_nos_dial_modal.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nos_dial_modal.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(390, 420)
	_register_accent_sub_panel(panel)
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	var title := Label.new()
	title.text = "NOS BOTTLE PRESSURE DIAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	_register_accent_label(title)
	col.add_child(title)

	var dial_wrap := CenterContainer.new()
	col.add_child(dial_wrap)
	_nos_dial_widget = NOSDialWidget.new()
	_nos_dial_widget.accent_color = _accent
	_nos_dial_widget.dial_changed.connect(_apply_nos_dial_from_modal)
	dial_wrap.add_child(_nos_dial_widget)

	_nos_dial_modal_info = Label.new()
	_nos_dial_modal_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nos_dial_modal_info.add_theme_font_size_override("font_size", 13)
	col.add_child(_nos_dial_modal_info)

	var pm_row := HBoxContainer.new()
	pm_row.add_theme_constant_override("separation", 8)
	col.add_child(pm_row)
	var b_minus := Button.new()
	b_minus.text = "  − 10%  "
	b_minus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_minus.pressed.connect(func() -> void:
		_apply_nos_dial_from_modal(clampf(snappedf(_nos_dial_widget.dial_val - 0.10, 0.10), 0.10, 1.00)))
	pm_row.add_child(b_minus)
	var b_plus := Button.new()
	b_plus.text = "  + 10%  "
	b_plus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_plus.pressed.connect(func() -> void:
		_apply_nos_dial_from_modal(clampf(snappedf(_nos_dial_widget.dial_val + 0.10, 0.10), 0.10, 1.00)))
	pm_row.add_child(b_plus)

	var steps_row := HFlowContainer.new()
	steps_row.add_theme_constant_override("h_separation", 4)
	steps_row.add_theme_constant_override("v_separation", 4)
	col.add_child(steps_row)
	for step_p: int in [10, 20, 30, 40, 50, 60, 70, 80, 90, 100]:
		var sv := float(step_p) / 100.0
		var sb := Button.new()
		sb.text = "%d%%" % step_p
		sb.custom_minimum_size.x = 64
		sb.add_theme_font_size_override("font_size", 11)
		sb.pressed.connect(func() -> void:
			_apply_nos_dial_from_modal(sv))
		steps_row.add_child(sb)

	var hint := Label.new()
	hint.text = "Click/drag dial or scroll wheel (10% steps)  ·  Lower % = longer lasting, Higher % = max power"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate = Color(1, 1, 1, 0.58)
	hint.add_theme_font_size_override("font_size", 11)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(hint)

	var done_btn := Button.new()
	done_btn.text = "Done  (Esc / E)"
	done_btn.custom_minimum_size.y = 36
	done_btn.pressed.connect(_close_nos_dial_modal)
	col.add_child(done_btn)


func _open_nos_dial_modal(bottle: Node) -> void:
	if not is_instance_valid(bottle) or not is_instance_valid(_nos_dial_modal):
		return
	if _open:
		close()
	_nos_dial_target_id = bottle.get_instance_id()
	var d := _get_nos_bottle_dial(bottle)
	_nos_dial_widget.accent_color = _accent
	_nos_dial_widget.set_dial(d)
	_update_nos_dial_modal_info(bottle, d)
	_nos_dial_modal.visible = true
	var c := _core()
	if c:
		if c.has_method("request_free_mouse"):
			c.call("request_free_mouse", NOS_DIAL_TOKEN)
		if c.has_method("block_look"):
			c.call("block_look", NOS_DIAL_TOKEN, true)
		if c.has_method("block_moving"):
			c.call("block_moving", NOS_DIAL_TOKEN, true)


func _close_nos_dial_modal() -> void:
	if is_instance_valid(_nos_dial_modal) and _nos_dial_modal.visible:
		_nos_dial_modal.visible = false
		var c := _core()
		if c:
			if c.has_method("release_free_mouse"):
				c.call("release_free_mouse", NOS_DIAL_TOKEN)
			if c.has_method("block_look"):
				c.call("block_look", NOS_DIAL_TOKEN, false)
			if c.has_method("block_moving"):
				c.call("block_moving", NOS_DIAL_TOKEN, false)


func _apply_nos_dial_from_modal(val: float) -> void:
	var d := clampf(snappedf(val, 0.10), 0.10, 1.00)
	if is_instance_valid(_nos_dial_widget):
		_nos_dial_widget.set_dial(d)
	var obj := instance_from_id(_nos_dial_target_id)
	if obj is Node and is_instance_valid(obj as Object):
		var b := obj as Node
		_set_nos_bottle_dial(b, d, false)
		_update_nos_dial_modal_info(b, d)


func _update_nos_dial_modal_info(bottle: Node, dial: float) -> void:
	if not is_instance_valid(_nos_dial_modal_info):
		return
	var veh := _nos_vehicle_of_bottle(bottle)
	var bottles: Array[Node] = _nos_bottles_on_vehicle(veh) if veh != null else [bottle]
	var stats := _nos_calc_stats(dial, maxi(bottles.size(), 1))
	var tot_l := 0.0
	for nb in bottles:
		tot_l += _nos_bottle_nitrogen(nb)
	var drain_s := float(stats["drain_per_s"])
	var est_sec := tot_l / maxf(drain_s * float(maxi(bottles.size(), 1)), 0.01)
	_nos_dial_modal_info.text = "Power: +%d%%   ·   Drain: %.2f L/s%s   ·   %.1f L (~%.0fs)" % [
		roundi(float(stats["boost_k"]) * 100.0),
		drain_s,
		(" × %d bottles" % bottles.size()) if bottles.size() > 1 else "",
		tot_l,
		est_sec]


func _refill_vehicle_nos(v: Node) -> int:
	var list := _nos_bottles_on_vehicle(v)
	for b in list:
		var cap := _nos_bottle_cap(b)
		b.set_meta(&"liquid", {"kind": "nitrogen", "amount": cap, "size": cap})
		_refresh_nos_bottle_visuals(b)
	return list.size()


func _consume_nos_bottles(active_bottles: Array[Node], drain_l: float) -> void:
	for b in active_bottles:
		var liq: Dictionary = (b.get_meta(&"liquid", {}) as Dictionary).duplicate(true)
		if liq.is_empty():
			continue
		var cap := maxf(float(liq.get("size", NOS_BOTTLE_CAP)), 0.5)
		if liq.has("mix") and liq["mix"] is Dictionary:
			var mx := (liq["mix"] as Dictionary).duplicate()
			var n_amt := maxf(float(mx.get("nitrogen", 0.0)) - drain_l, 0.0)
			if n_amt <= 0.001:
				mx.erase("nitrogen")
			else:
				mx["nitrogen"] = n_amt
			var sum := 0.0
			var main := "nitrogen"
			var best_v := -1.0
			for mk: Variant in mx:
				var mv := float(mx[mk])
				sum += mv
				if mv > best_v:
					best_v = mv
					main = str(mk)
			liq["amount"] = sum
			liq["kind"] = main if not mx.is_empty() else "nitrogen"
			if mx.size() > 1:
				liq["mix"] = mx
			else:
				liq.erase("mix")
		else:
			liq["kind"] = "nitrogen"
			liq["amount"] = clampf(float(liq.get("amount", 0.0)) - drain_l, 0.0, cap)
		liq["size"] = cap
		b.set_meta(&"liquid", liq)
		_refresh_nos_bottle_visuals(b)


func _ensure_nos_flame_fx(v: Node, boosting: bool) -> void:
	if not (v is Node3D) or not is_instance_valid(v):
		return
	var fx := v.get_node_or_null(^"ModNOSFlame") as CPUParticles3D
	if not boosting and fx == null:
		return
	if fx == null:
		fx = CPUParticles3D.new()
		fx.name = "ModNOSFlame"
		fx.amount = 24
		fx.lifetime = 0.22
		fx.local_coords = false
		var sm := SphereMesh.new()
		sm.radius = 0.085
		sm.height = 0.22
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_color = Color("#2CE6FF")
		sm.material = mat
		fx.mesh = sm
		fx.direction = Vector3(0.0, 0.08, 1.0)
		fx.spread = 14.0
		fx.initial_velocity_min = 6.0
		fx.initial_velocity_max = 11.0
		fx.gravity = Vector3(0.0, 1.2, 0.0)
		fx.scale_amount_min = 0.4
		fx.scale_amount_max = 1.15
		fx.position = Vector3(-0.45, 0.30, 1.95)
		v.add_child(fx)
	if fx.emitting != boosting:
		fx.emitting = boosting


func _tick_nos_physics_pre(v: Node, dt: float, in_manual: bool) -> void:
	if not _modded_items_enabled:
		if bool(v.get_meta(&"tldmm_nos_boosting", false)):
			v.remove_meta(&"tldmm_nos_boosting")
			_ensure_nos_flame_fx(v, false)
			if not in_manual:
				_apply_tuning(v)
		return
	var bottles := _nos_bottles_on_vehicle(v)
	if bottles.is_empty():
		if bool(v.get_meta(&"tldmm_nos_boosting", false)):
			v.remove_meta(&"tldmm_nos_boosting")
			_ensure_nos_flame_fx(v, false)
			if not in_manual:
				_apply_tuning(v)
		return

	# Auto-sync any newly attached bottle onto vehicle's dial if vehicle already had one
	if v.has_meta(&"tldmm_nos_dial"):
		var vd := _get_vehicle_nos_dial(v)
		for b in bottles:
			if absf(_get_nos_bottle_dial(b) - vd) > 0.01:
				b.set_meta(&"tldmm_nos_dial", vd)
				_refresh_nos_bottle_visuals(b)
	else:
		v.set_meta(&"tldmm_nos_dial", _get_nos_bottle_dial(bottles[0]))

	var active: Array[Node] = []
	for b in bottles:
		if _nos_bottle_nitrogen(b) > 0.01:
			active.append(b)

	var want_shift := not _open and not _hud_editing and not _game_menu_open() and not _is_typing() and Input.is_key_pressed(KEY_SHIFT)
	var eng_on := ("engine_on" not in v) or bool(v.get("engine_on"))
	var gear_ok := true
	if in_manual:
		gear_ok = _get_manual_gear(v) > 0
	elif "gear" in v:
		gear_ok = int(v.get("gear")) >= 0

	if want_shift and active.is_empty() and _nos_toast_cd <= 0.0:
		_nos_toast_cd = 2.0
		_toast("NOS bottles empty! Refill with Nitrogen or use Mod Menu.")
	elif want_shift and not eng_on and _nos_toast_cd <= 0.0:
		_nos_toast_cd = 2.0
		_toast("Start the engine first to use NOS!")

	if want_shift and not active.is_empty() and eng_on and gear_ok:
		var dial := _get_vehicle_nos_dial(v)
		var stats := _nos_calc_stats(dial, active.size())
		var boost_k := float(stats["boost_k"])
		var top_k := float(stats["top_k"])
		_consume_nos_bottles(active, float(stats["drain_per_s"]) * dt)
		v.set_meta(&"tldmm_nos_boosting", true)

		var base_src: Dictionary = (v.get_meta(META_MANUAL_ACTIVE) as Dictionary) if (in_manual and v.has_meta(META_MANUAL_ACTIVE)) else _ensure_tuned_baseline(v)
		for fkey: String in ["engine_force", "engine_power", "_base_force", "_base_power"]:
			if fkey in v and base_src.has(fkey):
				v.set(fkey, float(base_src[fkey]) * (1.0 + boost_k))
		for skey: String in ["max_speed", "top_speed"]:
			if skey in v and base_src.has(skey) and float(base_src[skey]) > 0.0:
				v.set(skey, float(base_src[skey]) * (1.0 + top_k))
		if v is RigidBody3D:
			var rb := v as RigidBody3D
			var fwd := -rb.global_basis.z
			var gas_in := float(v.get_meta(&"tldmm_last_gas", 1.0)) if in_manual else maxf(
				Input.get_action_strength(&"vehicle_throttle") if InputMap.has_action(&"vehicle_throttle") else 0.0,
				Input.get_action_strength(&"move_forward") if InputMap.has_action(&"move_forward") else 0.0)
			if gas_in > 0.05 or rb.linear_velocity.dot(fwd) > 0.5:
				rb.apply_central_force(fwd * rb.mass * 3.4 * boost_k)
		_ensure_nos_flame_fx(v, true)
	else:
		if bool(v.get_meta(&"tldmm_nos_boosting", false)):
			v.remove_meta(&"tldmm_nos_boosting")
			_ensure_nos_flame_fx(v, false)
			if not in_manual:
				_apply_tuning(v)


func _maybe_spawn_nos_loot_in_building(bset: Node, building: Node3D, holder: Node3D) -> void:
	var flag_host: Node = holder if holder != null else building
	flag_host.set_meta(&"tldmm_nos_loot_done", true)
	if not _modded_items_enabled:
		return
	var j := int(str(building.name).replace("Building", ""))
	var ws := int(bset.get("world_seed")) if "world_seed" in bset else 12345
	var chance := clampf(0.24 * _loot_mult, 0.05, 0.85)
	var roll := float(abs(hash([ws, j, "nos_spawn"])) % 1000) / 1000.0
	if roll >= chance:
		return
	var spots: Array[Node3D] = []
	if holder != null:
		for child in holder.get_children():
			if child is Node3D:
				spots.append(child as Node3D)
	if spots.is_empty():
		var kind := str(building.get_meta(&"kind", ""))
		var orig_all: Variant = bset.get_meta(&"tldmm_orig_spawns", bset.get("_spawns"))
		if kind != "" and orig_all is Dictionary and (orig_all as Dictionary).has(kind):
			var tbl: Variant = (orig_all as Dictionary)[kind]
			if tbl is Dictionary:
				var s_keys := (tbl as Dictionary).keys()
				s_keys.sort()
				for sk: Variant in s_keys:
					var spn := building.get_node_or_null(NodePath(str(sk))) as Node3D
					if spn != null:
						spots.append(spn)
	var spawn_xf := building.global_transform
	if not spots.is_empty():
		var ref := spots[abs(hash([ws, j])) % spots.size()]
		spawn_xf = Transform3D(Basis(), ref.global_position + Vector3(0.25, 0.06, -0.20))
	else:
		spawn_xf = Transform3D(Basis(), building.global_position + Vector3(0.0, 0.9, 0.0))

	# Parent to active world when Things system is active so distant building unload doesn't orphan modded items
	var parent_target: Node = holder if holder != null else (_active_game_world() if _active_game_world() != null else get_tree().current_scene)
	if parent_target == null:
		parent_target = building

	# Alternate between NOS Bottle (~34%), Digital Dash (~14%), Solar Panel (~14%), EV Battery (~10%), Lights (~8%), and Safes (~20%)
	var pick_roll := float(abs(hash([ws, j, "nos_kind"])) % 100) / 100.0
	var fill_frac := 0.25 + float(abs(hash([ws, j, "nos_amt"])) % 75) / 100.0
	var created: RigidBody3D = null
	if pick_roll < 0.34:
		created = _create_nos_bottle_node(NOS_BOTTLE_CAP * fill_frac, 0.60)
		created.name = "NOS_World_%d_%d" % [j, abs(ws) % 997]
	elif pick_roll < 0.48:
		created = _create_digital_dash_node()
		created.name = "DigitalDash_World_%d_%d" % [j, abs(ws) % 997]
	elif pick_roll < 0.62:
		created = _create_solar_panel_node()
		created.name = "SolarPanel_World_%d_%d" % [j, abs(ws) % 997]
	elif pick_roll < 0.72:
		created = _create_ev_battery_node(0.65 + 0.35 * fill_frac)
		created.name = "EVBattery_World_%d_%d" % [j, abs(ws) % 997]
	elif pick_roll < 0.80:
		var lk_pool: Array[String] = ["spot_light", "bar_light", "circle_light", "light_bulb"]
		var lk := lk_pool[abs(hash([ws, j, "light_pick"])) % lk_pool.size()]
		created = _create_mod_light_node(lk)
		created.name = "ModLight_World_%d_%d" % [j, abs(ws) % 997]
	else:
		var sk_pool: Array[String] = ["safe_small", "safe_medium", "safe_large", "safe_huge"]
		var sk := sk_pool[abs(hash([ws, j, "safe_pick"])) % sk_pool.size()]
		created = _create_mod_safe_node(sk)
		created.name = "ModSafe_World_%d_%d" % [j, abs(ws) % 997]
	if created != null:
		parent_target.add_child(created)
		created.global_transform = spawn_xf
		created.reset_physics_interpolation()


# ==================================================================
# TAB 2 — DEDICATED MODDED ITEMS TAB + MASTER ON/OFF TOGGLE
# ==================================================================

func _build_modded_items_page() -> Control:
	var page := VBoxContainer.new()
	page.clip_contents = true
	page.add_theme_constant_override("separation", 10)

	# Top Master Toggle Card
	_mod_items_check = _make_toggle_card(page,
		"Enable Modded Items (NOS, Lights, Digital Dash & Safes)",
		"Disable to run pure vanilla (hides modded items, Nitrogen fluid & modded loot). Note: select Nitrogen liquid in the Spawner tab when spawning fuel cans or barrels.",
		func(on: bool) -> void:
			_set_modded_items_enabled(on, true))

	_mod_status_lbl = Label.new()
	_mod_status_lbl.modulate = Color(1, 1, 1, 0.68)
	_mod_status_lbl.add_theme_font_size_override("font_size", 11)
	_mod_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_mod_status_lbl)

	# Disabled placeholder message when Modded Items = OFF
	_mod_disabled_panel = PanelContainer.new()
	_mod_disabled_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mod_disabled_panel.add_theme_stylebox_override("panel",
		_flat(Color(0.055, 0.06, 0.072), Color(1, 1, 1, 0.09), 8, 1, 18))
	_mod_disabled_panel.visible = false
	page.add_child(_mod_disabled_panel)
	var d_center := CenterContainer.new()
	d_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mod_disabled_panel.add_child(d_center)
	var d_lbl := Label.new()
	d_lbl.text = "Modded Items are currently DISABLED.\n\nTurn ON 'Enable Modded Items' above whenever you want to spawn or find NOS Bottles, EV Motors, Blue 2× Batteries, Solar Panels, Lights, Digital Dash, or Safes."
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d_lbl.modulate = Color(1, 1, 1, 0.68)
	d_lbl.add_theme_font_size_override("font_size", 14)
	d_center.add_child(d_lbl)

	# Main Enabled Body: Grid of Modded Items (left) + 3D Preview & Spawner (right)
	_mod_items_body = HBoxContainer.new()
	_mod_items_body.clip_contents = true
	_mod_items_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mod_items_body.add_theme_constant_override("separation", 12)
	page.add_child(_mod_items_body)

	var left_panel := PanelContainer.new()
	left_panel.clip_contents = true
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.add_theme_stylebox_override("panel",
		_flat(Color(0.055, 0.06, 0.072), Color(1, 1, 1, 0.09), 8, 1, 10))
	_mod_items_body.add_child(left_panel)

	var left_col := VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_col)
	var ml_h := Label.new()
	ml_h.text = "Modded Items Catalog"
	ml_h.add_theme_font_size_override("font_size", 16)
	_register_accent_label(ml_h)
	left_col.add_child(ml_h)

	var cards_scroll := ScrollContainer.new()
	cards_scroll.clip_contents = true
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_col.add_child(cards_scroll)

	var m_cards_flow := HFlowContainer.new()
	m_cards_flow.add_theme_constant_override("h_separation", 10)
	m_cards_flow.add_theme_constant_override("v_separation", 10)
	m_cards_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_cards_flow.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.add_child(m_cards_flow)

	var mod_grp := ButtonGroup.new()
	for mdef: Array in [
		["nos_bottle", "NOS Bottle\n(10 L Nitrous)", "Nitrous cylinder with 3D valve dial, G-attach & Left Shift boost. Fill using any Nitrogen can from Spawner!", _make_nos_icon_tex()],
		["ev_battery", "Double EV Battery\n(2× Blue · 15m EV)", "Longer blue heavy battery holding 2× capacity. Fits any car's battery bay and powers the Electric Motor for ~15 min!", _make_ev_battery_icon_tex()],
		["ev_motor", "Electric Motor\n(Zero Fuel · Silent 30+)", "Fits any car's engine bay! Uses battery power only (~5m normal / ~15m EV battery), silent >= 30 km/h, NOS works!", _make_ev_motor_icon_tex()],
		["solar_panel", "Solar Panel\n(Daytime Charger)", "Press G to mount on any roof, hood, or trunk. Charges the vehicle's battery automatically during daylight!", _make_solar_panel_icon_tex()],
		["digital_dash", "Digital Dash\n(Live Screen)", "Attachable OLED cluster showing Speed, Gear, RPM, Fuel, Oil, Temp, Battery & NOS. Runs off car ignition & battery.", _make_dash_icon_tex()],
		["spot_light", "Spotlight\n(Stand)", "Attachable high-beam spotlight. Press E for Color/Copy/Paste/Brightness, G to attach (uses battery with Ignition ON).", _make_mod_light_icon_tex("spot_light")],
		["bar_light", "Bar Light\n(Fluorescent)", "Long fluorescent bar light. Press E for Color/Copy/Paste/Brightness, G to attach.", _make_mod_light_icon_tex("bar_light")],
		["circle_light", "Circle Light\n(Compact)", "Compact round auxiliary light (~half headlight size). Press E for Color/Power, G to attach.", _make_mod_light_icon_tex("circle_light")],
		["light_bulb", "Light Bulb\n(Aesthetic)", "Glowing E27 light bulb for interiors/exteriors. Press E for Color/Power, G to attach.", _make_mod_light_icon_tex("light_bulb")],
		["safe_small", "Small Safe\n(Cashbox)", "Compact steel safe box. Press E/drag door to open, G to attach, interior physlock keeps items inside!", _make_mod_safe_icon_tex("safe_small")],
		["safe_medium", "Medium Safe\n(Seat Size)", "Car-seat sized steel safe. Press E/drag door to open, G to attach, interior physlock secures items inside!", _make_mod_safe_icon_tex("safe_medium")],
		["safe_large", "Large Safe\n(Trunk Size)", "Car-trunk sized armored vault. Press E/drag door to open, G to attach, interior physlock secures items inside!", _make_mod_safe_icon_tex("safe_large")],
		["safe_huge", "Huge Safe\n(Hood Size)", "Car-hood sized cargo locker. Press E/drag door to open, G to attach, interior physlock keeps cargo locked!", _make_mod_safe_icon_tex("safe_huge")],
	]:
		var mk := str(mdef[0])
		var mb := Button.new()
		mb.custom_minimum_size = Vector2(148, 152)
		mb.text = str(mdef[1])
		mb.tooltip_text = str(mdef[2])
		mb.toggle_mode = true
		mb.button_group = mod_grp
		mb.clip_text = true
		mb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		mb.expand_icon = true
		mb.add_theme_font_size_override("font_size", 12)
		mb.add_theme_stylebox_override("normal", _card_style("normal"))
		mb.add_theme_stylebox_override("hover", _card_style("hover"))
		mb.add_theme_stylebox_override("pressed", _card_style("pressed"))
		mb.add_theme_stylebox_override("hover_pressed", _card_style("pressed"))
		mb.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		if mdef[3] is Texture2D:
			mb.icon = mdef[3] as Texture2D
		mb.pressed.connect(func() -> void: _select_mod_item(mk))
		m_cards_flow.add_child(mb)
		_mod_cards[mk] = mb

	# Right 3D Preview + Storage + Spawn panel (scrollable so sliders & Spawn button never clip!)
	var right_p := PanelContainer.new()
	right_p.clip_contents = true
	right_p.custom_minimum_size.x = 370
	right_p.add_theme_stylebox_override("panel",
		_flat(Color(0.06, 0.065, 0.078), Color(1, 1, 1, 0.09), 8, 1, 10))
	_mod_items_body.add_child(right_p)

	_mod_right_scroll = ScrollContainer.new()
	_mod_right_scroll.clip_contents = true
	_mod_right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mod_right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mod_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_mod_right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	right_p.add_child(_mod_right_scroll)

	var rcol := VBoxContainer.new()
	rcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rcol.add_theme_constant_override("separation", 8)
	_mod_right_scroll.add_child(rcol)

	var vp_box := PanelContainer.new()
	vp_box.custom_minimum_size = Vector2(335, 200)
	vp_box.mouse_filter = Control.MOUSE_FILTER_STOP
	vp_box.gui_input.connect(_on_mod_preview_input)
	rcol.add_child(vp_box)

	var vpc := SubViewportContainer.new()
	vpc.stretch = true
	vpc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp_box.add_child(vpc)
	_mod_vp = SubViewport.new()
	_mod_vp.own_world_3d = true
	_mod_vp.transparent_bg = false
	_mod_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	vpc.add_child(_mod_vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.115)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = env
	_mod_vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 42, 0)
	sun.light_energy = 1.65
	_mod_vp.add_child(sun)
	_mod_pivot = Node3D.new()
	_mod_vp.add_child(_mod_pivot)
	_mod_holder = Node3D.new()
	_mod_pivot.add_child(_mod_holder)
	_mod_cam = Camera3D.new()
	_mod_cam.fov = 35.0
	_mod_cam.current = true
	_mod_vp.add_child(_mod_cam)

	_mod_sel_title = Label.new()
	_mod_sel_title.text = "NOS Bottle (Nitrous Oxide)"
	_mod_sel_title.add_theme_font_size_override("font_size", 16)
	_register_accent_label(_mod_sel_title)
	rcol.add_child(_mod_sel_title)

	_mod_sel_desc = Label.new()
	_mod_sel_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mod_sel_desc.modulate = Color(1, 1, 1, 0.75)
	_mod_sel_desc.add_theme_font_size_override("font_size", 12)
	rcol.add_child(_mod_sel_desc)

	var amt_row := HBoxContainer.new()
	_mod_amt_row = amt_row
	amt_row.add_theme_constant_override("separation", 6)
	rcol.add_child(amt_row)
	var albl := Label.new()
	albl.text = "Nitrogen (L):"
	amt_row.add_child(albl)
	_mod_amt_slider = HSlider.new()
	_mod_amt_slider.min_value = 0.0
	_mod_amt_slider.max_value = 10.0
	_mod_amt_slider.step = 0.5
	_mod_amt_slider.value = 10.0
	_mod_amt_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mod_amt_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	amt_row.add_child(_mod_amt_slider)
	_mod_amt_spin = SpinBox.new()
	_mod_amt_spin.min_value = 0.0
	_mod_amt_spin.max_value = 10.0
	_mod_amt_spin.step = 0.5
	_mod_amt_spin.value = 10.0
	_mod_amt_spin.custom_minimum_size.x = 76
	amt_row.add_child(_mod_amt_spin)

	_mod_amt_slider.value_changed.connect(func(v: float) -> void:
		if _mod_amt_syncing:
			return
		_mod_amt_syncing = true
		_mod_amt_spin.value = v
		_mod_amt_syncing = false)
	_mod_amt_spin.value_changed.connect(func(v: float) -> void:
		if _mod_amt_syncing:
			return
		_mod_amt_syncing = true
		_mod_amt_slider.value = clampf(v, _mod_amt_slider.min_value, _mod_amt_slider.max_value)
		_mod_amt_syncing = false)

	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 8)
	rcol.add_child(qrow)
	var ql := Label.new()
	ql.text = "Qty:"
	qrow.add_child(ql)
	_mod_qty = SpinBox.new()
	_mod_qty.min_value = 1
	_mod_qty.max_value = 20
	_mod_qty.value = 1
	qrow.add_child(_mod_qty)
	_mod_spawn_btn = Button.new()
	_mod_spawn_btn.text = "Spawn Modded Item"
	_mod_spawn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mod_spawn_btn.custom_minimum_size.y = 38
	_mod_spawn_btn.pressed.connect(_spawn_selected_mod_item)
	qrow.add_child(_mod_spawn_btn)

	_select_mod_item("nos_bottle")
	return page


func _refresh_modded_items_tab() -> void:
	if _mod_items_check:
		_set_pill_state(_mod_items_check, _modded_items_enabled)
	if _mod_status_lbl:
		_mod_status_lbl.text = "ENABLED — Modded items are visible here, Nitrogen is available as a fluid, NOS boost & HUD are active, and modded items spawn inside buildings." \
			if _modded_items_enabled else "DISABLED — Vanilla items only. Modded items, Nitrogen fluid, NOS boost, and modded building loot are all turned off."
	if _mod_items_body:
		_mod_items_body.visible = _modded_items_enabled
	if _mod_disabled_panel:
		_mod_disabled_panel.visible = not _modded_items_enabled
	if _modded_items_enabled:
		if _mod_cards.has(_mod_sel_key) and is_instance_valid(_mod_cards[_mod_sel_key]):
			(_mod_cards[_mod_sel_key] as Button).button_pressed = true
		_select_mod_item(_mod_sel_key)


func _set_modded_items_enabled(on: bool, persist: bool) -> void:
	_modded_items_enabled = on
	if persist:
		_save_config()
	_refresh_modded_items_tab()
	_tick_digital_dashboards()
	_tick_mod_lights()
	if not _storage_spec.is_empty():
		_configure_storage_ui(_storage_spec)
	if persist:
		_toast("Modded Items ENABLED" if on else "Modded Items DISABLED (vanilla mode)")


func _select_mod_item(key: String) -> void:
	_mod_sel_key = key
	if is_instance_valid(_mod_right_scroll):
		_mod_right_scroll.scroll_vertical = 0
	if not is_instance_valid(_mod_holder):
		return
	for c in _mod_holder.get_children():
		c.queue_free()
	_mod_holder.rotation = Vector3.ZERO
	_mod_pivot.rotation = Vector3(0.0, -0.55, 0.0)
	_mod_zoom = 1.0

	var preview_n: Node3D = null
	var max_l := 10.0
	var needs_fluid := true
	if MOD_SAFE_DEFS.has(key):
		var sdef: Array = MOD_SAFE_DEFS[key] as Array
		_mod_sel_title.text = str(sdef[0])
		_mod_sel_desc.text = str(sdef[5])
		needs_fluid = false
		preview_n = _create_mod_safe_node(key)
		if preview_n != null:
			var sl_p := preview_n.get_node_or_null(^"SafeLid")
			if sl_p:
				sl_p.process_mode = Node.PROCESS_MODE_DISABLED
	elif MOD_LIGHT_DEFS.has(key):
		var ldef: Array = MOD_LIGHT_DEFS[key] as Array
		_mod_sel_title.text = str(ldef[0])
		_mod_sel_desc.text = str(ldef[3])
		needs_fluid = false
		preview_n = _create_mod_light_node(key)
		if preview_n != null:
			preview_n.set_meta(&"tldmm_in_preview", true)
			preview_n.set_meta(&"tldmm_light_want_on", true)
			_refresh_mod_light(preview_n)
	elif key == "ev_battery":
		_mod_sel_title.text = "Double EV Battery (2× Blue)"
		_mod_sel_desc.text = "Longer blue deep-cycle battery holding 2× electrical capacity. Mounts under the hood like a stock battery, lasts 2× longer for accessories, and runs the Electric Motor for ~15 min at full speed."
		needs_fluid = false
		preview_n = _create_ev_battery_node(1.0)
	elif key == "ev_motor":
		_mod_sel_title.text = "Electric Traction Motor"
		_mod_sel_desc.text = "Mounts into any vehicle's engine bay! Uses battery power instead of gasoline (~5 min max RPM on red battery, ~15 min on Double EV Battery), silent at 30+ km/h, and compatible with NOS."
		needs_fluid = false
		preview_n = _create_ev_motor_node()
	elif key == "solar_panel":
		_mod_sel_title.text = "Vehicle Solar Panel"
		_mod_sel_desc.text = "Hold & press G to attach onto any vehicle roof, hood, or body. Automatically charges the mounted vehicle battery during daytime (multiple panels stack!)."
		needs_fluid = false
		preview_n = _create_solar_panel_node()
		if preview_n != null:
			preview_n.set_meta(&"tldmm_in_preview", true)
			_refresh_solar_panel_visual(preview_n, 1.0)
	elif key == "digital_dash":
		_mod_sel_title.text = "Digital Telemetry Dashboard"
		_mod_sel_desc.text = "Hold & press G to mount anywhere on your dashboard or windshield. Press E on the screen button to turn ON/OFF — displays live Speed, Gear, RPM, Fuel, Oil, Temp, Battery & NOS (requires vehicle battery + Ignition ON)."
		needs_fluid = false
		preview_n = _create_digital_dash_node()
		if preview_n != null:
			preview_n.set_meta(&"tldmm_in_preview", true)
			_refresh_digital_dash(preview_n)
	else:
		_mod_sel_title.text = "NOS Bottle (Nitrous Oxide)"
		_mod_sel_desc.text = "Hold & press G to attach anywhere on a car. Press E on the gauge dial to tune boost power vs burn rate (syncs across all bottles!). Refill from any fuel can set to Nitrogen in the Spawner tab. Hold Left Shift while driving to boost."
		max_l = NOS_BOTTLE_CAP
		preview_n = _create_nos_bottle_node(NOS_BOTTLE_CAP, 0.60)

	if is_instance_valid(_mod_amt_row):
		_mod_amt_row.visible = needs_fluid
	_mod_amt_syncing = true
	if _mod_amt_slider:
		_mod_amt_slider.max_value = max_l
		_mod_amt_slider.value = max_l
	if _mod_amt_spin:
		_mod_amt_spin.max_value = max_l
		_mod_amt_spin.value = max_l
	_mod_amt_syncing = false

	if preview_n != null:
		# Freeze any RigidBody3D and strip world groups/scripts so preview items never fall or pollute world state
		for node_rb: Node in [preview_n] + preview_n.find_children("*", "RigidBody3D", true, false):
			if node_rb is RigidBody3D:
				var rb := node_rb as RigidBody3D
				rb.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
				rb.freeze = true
				rb.gravity_scale = 0.0
				rb.collision_layer = 0
				rb.collision_mask = 0
				rb.linear_velocity = Vector3.ZERO
				rb.angular_velocity = Vector3.ZERO
				rb.sleeping = true
			for grp: StringName in [&"saveable", &"tldmm_nos_bottle", &"tldmm_digital_dash", &"tldmm_mod_light", &"tldmm_mod_safe", &"tldmm_solar_panel", &"vehicle_part", &"tld_attachable"]:
				if node_rb.is_in_group(grp):
					node_rb.remove_from_group(grp)
		var att_p := preview_n.get_node_or_null(^"Attachable")
		if att_p:
			att_p.free()
		_mod_holder.add_child(preview_n)
		var box := AABB()
		var first := true
		for m in preview_n.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh == null:
				continue
			var bb := mi.get_aabb()
			var c_xf := Transform3D.IDENTITY
			var cur_p: Node = mi
			while cur_p != null and cur_p != preview_n:
				if cur_p is Node3D:
					c_xf = (cur_p as Node3D).transform * c_xf
				cur_p = cur_p.get_parent()
			bb = c_xf * bb
			box = bb if first else box.merge(bb)
			first = false
		if first:
			box = AABB(Vector3(-0.15, -0.25, -0.15), Vector3(0.3, 0.5, 0.3))
		_mod_holder.position = -box.get_center()
		var r := maxf(box.size.length() * 0.5, 0.08)
		_mod_base_dist = r / sin(deg_to_rad(_mod_cam.fov * 0.5)) * 1.15
		_mod_base_h = r * 0.40
		_mod_place_camera()


func _mod_place_camera() -> void:
	if not is_instance_valid(_mod_cam):
		return
	var d := _mod_base_dist * _mod_zoom
	_mod_cam.near = maxf(d * 0.01, 0.005)
	_mod_cam.far = d * 12.0 + 40.0
	_mod_cam.look_at_from_position(Vector3(0.0, _mod_base_h * _mod_zoom, d), Vector3.ZERO)


func _on_mod_preview_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_mod_dragging = mb.pressed
			if mb.pressed and mb.double_click:
				_mod_spin = not _mod_spin
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_mod_zoom = clampf(_mod_zoom * 0.88, 0.3, 3.0)
			_mod_place_camera()
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_mod_zoom = clampf(_mod_zoom * 1.13, 0.3, 3.0)
			_mod_place_camera()
			get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion and _mod_dragging:
		var mm := e as InputEventMouseMotion
		_mod_pivot.rotate_y(mm.relative.x * 0.01)
		_mod_holder.rotation.x = clampf(_mod_holder.rotation.x + mm.relative.y * 0.005, -1.25, 1.25)
		get_viewport().set_input_as_handled()


func _spawn_selected_mod_item() -> void:
	if not _modded_items_enabled:
		_toast("Enable Modded Items first!")
		return
	if not _in_world():
		_toast("Start or load a game world first!")
		return
	var t := _tools()
	if t == null or not t.has_method("spawn_thing"):
		_toast("Spawning is unavailable right now")
		return
	var qty := int(_mod_qty.value)
	var amt := float(_mod_amt_spin.value)
	for i in qty:
		var spawned: Node3D = null
		if MOD_SAFE_DEFS.has(_mod_sel_key):
			spawned = t.call("spawn_thing", Callable(self, "_create_mod_safe_node").bind(_mod_sel_key)) as Node3D
		elif MOD_LIGHT_DEFS.has(_mod_sel_key):
			spawned = t.call("spawn_thing", Callable(self, "_create_mod_light_node").bind(_mod_sel_key)) as Node3D
			if is_instance_valid(spawned):
				_refresh_mod_light(spawned)
		elif _mod_sel_key == "ev_battery":
			spawned = t.call("spawn_thing", Callable(self, "_create_ev_battery_node").bind(1.0)) as Node3D
		elif _mod_sel_key == "ev_motor":
			spawned = t.call("spawn_thing", Callable(self, "_create_ev_motor_node")) as Node3D
		elif _mod_sel_key == "solar_panel":
			spawned = t.call("spawn_thing", Callable(self, "_create_solar_panel_node")) as Node3D
		elif _mod_sel_key == "digital_dash":
			spawned = t.call("spawn_thing", Callable(self, "_create_digital_dash_node")) as Node3D
			if is_instance_valid(spawned):
				_refresh_digital_dash(spawned)
		else:
			spawned = t.call("spawn_thing", Callable(self, "_create_nos_bottle_node")) as Node3D
			if is_instance_valid(spawned):
				var liq2 := {"kind": "nitrogen", "amount": clampf(amt, 0.0, NOS_BOTTLE_CAP), "size": NOS_BOTTLE_CAP}
				spawned.set_meta(&"liquid", liq2)
				_refresh_nos_bottle_visuals(spawned)
		if is_instance_valid(spawned) and i > 0:
			spawned.global_position += Vector3(0.0, 0.7 * i, 0.0)
			if spawned is PhysicsBody3D or spawned.has_method("reset_physics_interpolation"):
				spawned.reset_physics_interpolation()
	if MOD_SAFE_DEFS.has(_mod_sel_key):
		var sname := str((MOD_SAFE_DEFS[_mod_sel_key] as Array)[0])
		_toast("Spawned %s%s ([E]/drag door to open · [G] Attach)" % [("%d × " % qty) if qty > 1 else "", sname])
	elif MOD_LIGHT_DEFS.has(_mod_sel_key):
		var lname := str((MOD_LIGHT_DEFS[_mod_sel_key] as Array)[0])
		_toast("Spawned %s%s ([E] Color/Power · [G] Attach)" % [("%d × " % qty) if qty > 1 else "", lname])
	elif _mod_sel_key == "ev_battery":
		_toast("Spawned %sDouble EV Battery (2× Blue, 100%% — mount under hood!)" % (("%d × " % qty) if qty > 1 else ""))
	elif _mod_sel_key == "ev_motor":
		_toast("Spawned %sElectric Motor (mount in engine bay — runs on battery + NOS!)" % (("%d × " % qty) if qty > 1 else ""))
	elif _mod_sel_key == "solar_panel":
		_toast("Spawned %sSolar Panel (hold & press G to attach to car — charges in daylight!)" % (("%d × " % qty) if qty > 1 else ""))
	elif _mod_sel_key == "digital_dash":
		_toast("Spawned %sDigital Telemetry Dashboard (hold & press G to attach!)" % (("%d × " % qty) if qty > 1 else ""))
	else:
		_toast("Spawned %sNOS Bottle (%.1f L Nitrogen)" % [("%d × " % qty) if qty > 1 else "", amt])


# ==================================================================
# MODDED ITEM: ATTACHABLE DIGITAL TELEMETRY DASHBOARD
# ==================================================================

func _make_dash_icon_tex() -> Texture2D:
	if _dash_icon_cache != null:
		return _dash_icon_cache
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(18, 46):
		for x in range(8, 56):
			var c := Color("#161A22")
			if x >= 12 and x <= 51 and y >= 22 and y <= 42:
				c = Color("#06263A")
				if (y == 26 and x in [16, 17, 20, 21, 24, 25]) or (y == 34 and x >= 15 and x <= 38) or (y == 38 and x >= 15 and x <= 30):
					c = Color("#39F3FF")
			elif x <= 10 or x >= 53 or y <= 20 or y >= 44:
				c = Color("#2C3442")
			img.set_pixel(x, y, c)
	_dash_icon_cache = ImageTexture.create_from_image(img)
	return _dash_icon_cache


func _create_digital_dash_node() -> RigidBody3D:
	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var p_layer: int = (int(lay_scr.get("PROPS")) | int(lay_scr.get("INTERACT"))) if lay_scr else (2 | 8)
	var p_mask: int = (int(lay_scr.get("WORLD")) | int(lay_scr.get("PROPS")) | int(lay_scr.get("CHARACTERS")) | int(lay_scr.get("VEHICLES"))) if lay_scr else (1 | 2 | 4 | 16)
	var i_layer: int = int(lay_scr.get("INTERACT")) if lay_scr else 8

	var body := RigidBody3D.new()
	body.name = "DigitalDash_%d" % Time.get_ticks_usec()
	body.mass = 1.6
	body.continuous_cd = true
	body.collision_layer = p_layer
	body.collision_mask = p_mask
	body.set_meta(&"loose_layers", [p_layer, p_mask])
	body.set_meta(&"tld_made", ["mod://digital_dash", "digital_dash"])
	body.set_meta(&"display_name", "Digital Dash")
	body.set_meta(&"tldmm_dash_want_on", true)
	body.set_meta(&"tldmm_dash_active", false)
	body.add_to_group(&"tldmm_digital_dash")

	var cs := CollisionShape3D.new()
	var bsh := BoxShape3D.new()
	bsh.size = Vector3(0.32, 0.13, 0.088)
	cs.shape = bsh
	cs.position = Vector3(0.0, 0.0, -0.010)
	body.add_child(cs)

	var m_case := StandardMaterial3D.new()
	m_case.albedo_color = Color("#181C24")
	m_case.metallic = 0.55
	m_case.roughness = 0.35

	var case_mesh := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.32, 0.125, 0.044)
	case_mesh.mesh = cm
	case_mesh.material_override = m_case
	body.add_child(case_mesh)

	# Sun-visor top hood
	var hood := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.325, 0.012, 0.072)
	hood.mesh = hm
	hood.material_override = m_case
	hood.position = Vector3(0.0, 0.062, 0.016)
	body.add_child(hood)

	# Screen glass pane
	var screen := MeshInstance3D.new()
	screen.name = "ScreenPane"
	var sm := BoxMesh.new()
	sm.size = Vector3(0.285, 0.098, 0.006)
	screen.mesh = sm
	var m_scr := StandardMaterial3D.new()
	m_scr.albedo_color = Color("#051724")
	m_scr.emission_enabled = true
	m_scr.emission = Color("#0A3652")
	m_scr.emission_energy_multiplier = 0.8
	m_scr.roughness = 0.15
	screen.material_override = m_scr
	screen.position = Vector3(0.0, -0.002, 0.023)
	body.add_child(screen)

	# Power button + status LED on right side of bezel
	var pbtn := MeshInstance3D.new()
	var pbm := CylinderMesh.new()
	pbm.top_radius = 0.008
	pbm.bottom_radius = 0.008
	pbm.height = 0.010
	pbtn.mesh = pbm
	pbtn.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	pbtn.position = Vector3(0.146, -0.042, 0.024)
	var m_led := StandardMaterial3D.new()
	m_led.albedo_color = Color("#2CE6FF")
	m_led.emission_enabled = true
	m_led.emission = Color("#2CE6FF")
	m_led.emission_energy_multiplier = 1.6
	pbtn.name = "PowerLED"
	pbtn.material_override = m_led
	body.add_child(pbtn)

	# 3D OLED text readout labels (left/center) + miniature NOS level dial (right)
	var lbl1 := Label3D.new()
	lbl1.name = "DashLine1"
	lbl1.pixel_size = 0.00050
	lbl1.font_size = 34
	lbl1.modulate = Color("#39F3FF")
	lbl1.outline_size = 4
	lbl1.outline_modulate = Color(0, 0, 0, 0.9)
	lbl1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl1.position = Vector3(-0.042, 0.026, 0.028)
	body.add_child(lbl1)

	var lbl2 := Label3D.new()
	lbl2.name = "DashLine2"
	lbl2.pixel_size = 0.00048
	lbl2.font_size = 22
	lbl2.modulate = Color("#7CFFB2")
	lbl2.outline_size = 3
	lbl2.outline_modulate = Color(0, 0, 0, 0.9)
	lbl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl2.position = Vector3(-0.042, -0.003, 0.028)
	body.add_child(lbl2)

	var lbl3 := Label3D.new()
	lbl3.name = "DashLine3"
	lbl3.pixel_size = 0.00048
	lbl3.font_size = 22
	lbl3.modulate = Color("#FFD166")
	lbl3.outline_size = 3
	lbl3.outline_modulate = Color(0, 0, 0, 0.9)
	lbl3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl3.position = Vector3(-0.042, -0.028, 0.028)
	body.add_child(lbl3)

	# Miniature radial value dial on the right side showing remaining NOS left (NO boost %)
	var nos_dial_grp := Node3D.new()
	nos_dial_grp.name = "NOSMiniDial"
	nos_dial_grp.position = Vector3(0.098, 0.0, 0.0265)
	body.add_child(nos_dial_grp)

	var nd_bezel := MeshInstance3D.new()
	var ndbm := CylinderMesh.new()
	ndbm.top_radius = 0.036
	ndbm.bottom_radius = 0.036
	ndbm.height = 0.004
	nd_bezel.mesh = ndbm
	nd_bezel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	var m_nd_bez := StandardMaterial3D.new()
	m_nd_bez.albedo_color = Color("#4B5668")
	m_nd_bez.metallic = 0.8
	m_nd_bez.roughness = 0.25
	nd_bezel.material_override = m_nd_bez
	nos_dial_grp.add_child(nd_bezel)

	var nd_face := MeshInstance3D.new()
	var ndfm := CylinderMesh.new()
	ndfm.top_radius = 0.031
	ndfm.bottom_radius = 0.031
	ndfm.height = 0.0045
	nd_face.mesh = ndfm
	nd_face.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	var m_nd_face := StandardMaterial3D.new()
	m_nd_face.albedo_color = Color("#04121C")
	m_nd_face.emission_enabled = true
	m_nd_face.emission = Color("#072233")
	m_nd_face.emission_energy_multiplier = 0.7
	nd_face.material_override = m_nd_face
	nos_dial_grp.add_child(nd_face)

	var nd_pivot := Node3D.new()
	nd_pivot.name = "NOSMiniNeedle"
	nd_pivot.position = Vector3(0.0, 0.0, 0.004)
	nos_dial_grp.add_child(nd_pivot)
	var nd_ptr := MeshInstance3D.new()
	var ndpm := BoxMesh.new()
	ndpm.size = Vector3(0.0032, 0.022, 0.002)
	nd_ptr.mesh = ndpm
	nd_ptr.position = Vector3(0.0, 0.010, 0.0)
	var m_nd_ptr := StandardMaterial3D.new()
	m_nd_ptr.albedo_color = Color("#39F3FF")
	m_nd_ptr.emission_enabled = true
	m_nd_ptr.emission = Color("#39F3FF")
	m_nd_ptr.emission_energy_multiplier = 1.6
	nd_ptr.material_override = m_nd_ptr
	nd_pivot.add_child(nd_ptr)

	var nd_lbl := Label3D.new()
	nd_lbl.name = "NOSMiniLabel"
	nd_lbl.text = "NOS"
	nd_lbl.pixel_size = 0.00038
	nd_lbl.font_size = 20
	nd_lbl.modulate = Color("#39F3FF")
	nd_lbl.outline_size = 3
	nd_lbl.outline_modulate = Color(0, 0, 0, 0.9)
	nd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nd_lbl.position = Vector3(0.0, -0.018, 0.0045)
	nos_dial_grp.add_child(nd_lbl)

	var nd_val := Label3D.new()
	nd_val.name = "NOSMiniVal"
	nd_val.text = "--"
	nd_val.pixel_size = 0.00036
	nd_val.font_size = 18
	nd_val.modulate = Color.WHITE
	nd_val.outline_size = 3
	nd_val.outline_modulate = Color(0, 0, 0, 0.9)
	nd_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nd_val.position = Vector3(0.0, -0.032, 0.0045)
	nos_dial_grp.add_child(nd_val)

	var att_scr: Variant = load(ATTACHABLE_SCRIPT)
	if att_scr is Script:
		var att: Node = (att_scr as Script).new() as Node
		if att != null:
			att.set("rigid", true)
			att.set("sits", false)
			body.add_child(att)

	var area := Area3D.new()
	area.name = "DashPowerArea"
	area.collision_layer = i_layer
	area.collision_mask = 0
	area.monitoring = false
	area.position = Vector3(0.146, -0.042, 0.024)
	var dcs := CollisionShape3D.new()
	var dsh := BoxShape3D.new()
	dsh.size = Vector3(0.038, 0.038, 0.044)
	dcs.shape = dsh
	area.add_child(dcs)
	var usable_scr: Variant = load("res://addons/alapok_character/usable.gd")
	if usable_scr is Script:
		var usable: Node = (usable_scr as Script).new() as Node
		if usable != null:
			usable.set("saveable", false)
			usable.set("cooldown", 0.2)
			usable.set("mode", 0)
			usable.connect(&"used", Callable(self, "_on_digital_dash_power_used").bind(body.get_instance_id()))
			area.add_child(usable)
	body.add_child(area)

	_refresh_digital_dash(body)
	return body


func _on_digital_dash_power_used(_by: Node, dash_id: int) -> void:
	var obj := instance_from_id(dash_id)
	if not (obj is Node) or not is_instance_valid(obj as Object):
		return
	var dash := obj as Node
	var want := not bool(dash.get_meta(&"tldmm_dash_want_on", true))
	var v := _attached_vehicle_of_prop(dash)
	if want and not _vehicle_has_ignition_power(v):
		_refresh_digital_dash(dash)
		if v == null:
			_toast("Attach Digital Dash [G] to a vehicle first!")
		elif not _vehicle_has_electric_power(v):
			_toast("Digital Dash needs a charged car battery!")
		else:
			_toast("Turn Ignition ON [I] to power the Digital Dash!")
		return
	dash.set_meta(&"tldmm_dash_want_on", want)
	_refresh_digital_dash(dash)
	_toast("Digital Dash turned ON" if want else "Digital Dash turned OFF")


func _tick_digital_dashboards() -> void:
	for dash in get_tree().get_nodes_in_group(&"tldmm_digital_dash"):
		if is_instance_valid(dash):
			_refresh_digital_dash(dash)


func _refresh_digital_dash(dash: Node) -> void:
	if not is_instance_valid(dash):
		return
	var want := bool(dash.get_meta(&"tldmm_dash_want_on", true))
	var in_prev := bool(dash.get_meta(&"tldmm_in_preview", false))
	var v := _attached_vehicle_of_prop(dash)
	var bat_pwr := true if in_prev else _vehicle_has_electric_power(v)
	var has_pwr := true if in_prev else _vehicle_has_ignition_power(v)
	var active := _modded_items_enabled and want and has_pwr
	dash.set_meta(&"tldmm_dash_active", active)

	var l1 := dash.get_node_or_null(^"DashLine1") as Label3D
	var l2 := dash.get_node_or_null(^"DashLine2") as Label3D
	var l3 := dash.get_node_or_null(^"DashLine3") as Label3D
	var scr := dash.get_node_or_null(^"ScreenPane") as MeshInstance3D
	var led := dash.get_node_or_null(^"PowerLED") as MeshInstance3D
	var u := dash.get_node_or_null(^"DashPowerArea/Usable")

	if scr and scr.material_override is StandardMaterial3D:
		var sm := scr.material_override as StandardMaterial3D
		sm.emission_energy_multiplier = 0.85 if active else 0.0
		sm.albedo_color = Color("#051724") if active else Color("#07090D")
	if led and led.material_override is StandardMaterial3D:
		var lm := led.material_override as StandardMaterial3D
		if active:
			lm.albedo_color = Color("#2CE6FF")
			lm.emission = lm.albedo_color
			lm.emission_energy_multiplier = 1.6
		elif has_pwr:
			lm.albedo_color = Color("#E64A4A")
			lm.emission = lm.albedo_color
			lm.emission_energy_multiplier = 0.45
		else:
			lm.albedo_color = Color("#1F242B")
			lm.emission = Color.BLACK
			lm.emission_energy_multiplier = 0.0

	if l1 and l2 and l3:
		l1.visible = active
		l2.visible = active
		l3.visible = active
		if active:
			if v == null:
				l1.text = "DIGITAL DASH"
				l2.text = "STANDBY · ATTACH [G]"
				l3.text = "[E] POWER TOGGLE"
			else:
				var kmh := roundi((v as RigidBody3D).linear_velocity.length() * 3.6) if v is RigidBody3D else 0
				var g_txt := _gear_text(int(v.get("gear"))) if "gear" in v else "-"
				var rpm_v := roundi(float(v.get("rpm"))) if "rpm" in v else 0
				l1.text = "%d KM/H  |  G:%s  |  %d RPM" % [kmh, g_txt, rpm_v]

				var fuel_v := maxf(float(v.get("fuel")), 0.0) if "fuel" in v else 0.0
				var oil_v := maxf(float(v.get("oil")), 0.0) if "oil" in v else 0.0
				var temp_v := roundi(float(v.get("engine_temp"))) if "engine_temp" in v else 0
				l2.text = "FUEL: %.1fL   OIL: %.1fL   %dC" % [fuel_v, oil_v, temp_v]

				var bn := v.get_node_or_null(^"Battery")
				var bat_s := "BATT: NONE"
				if bn != null and bool(bn.get("mounted")):
					var bp := roundi(_get_battery_charge(bn) * 100.0)
					var sol_r := float(v.get_meta(&"tldmm_solar_rate", 0.0))
					var chg_tag := " SOL" if sol_r > 0.0001 else (" CHG" if ("engine_on" in v and bool(v.get("engine_on")) and not _vehicle_has_ev_motor(v)) else (" EV" if _vehicle_has_ev_motor(v) else ""))
					var two_tag := " 2X" if _is_ev_battery(bn) else ""
					bat_s = "BATT: %d%%%s%s" % [bp, two_tag, chg_tag]
				l3.text = bat_s

	var nd_grp := dash.get_node_or_null(^"NOSMiniDial") as Node3D
	if nd_grp:
		nd_grp.visible = active
		if active:
			var nd_needle := nd_grp.get_node_or_null(^"NOSMiniNeedle") as Node3D
			var nd_val := nd_grp.get_node_or_null(^"NOSMiniVal") as Label3D
			var nd_lbl := nd_grp.get_node_or_null(^"NOSMiniLabel") as Label3D
			if v == null:
				if nd_needle:
					nd_needle.rotation_degrees = Vector3(0.0, 0.0, 0.0)
				if nd_val:
					nd_val.text = "--"
				if nd_lbl:
					nd_lbl.modulate = Color("#39F3FF")
			else:
				var nbs := _nos_bottles_on_vehicle(v)
				if nbs.is_empty():
					if nd_needle:
						nd_needle.rotation_degrees = Vector3(0.0, 0.0, 115.0)
					if nd_val:
						nd_val.text = "0.0L"
					if nd_lbl:
						nd_lbl.modulate = Color(0.6, 0.65, 0.72, 0.7)
				else:
					var nt := 0.0
					var ncap := 0.0
					for nb in nbs:
						nt += _nos_bottle_nitrogen(nb)
						ncap += _nos_bottle_cap(nb)
					var frac := clampf(nt / maxf(ncap, 0.1), 0.0, 1.0)
					if nd_needle:
						nd_needle.rotation_degrees = Vector3(0.0, 0.0, lerpf(115.0, -115.0, frac))
					if nd_val:
						nd_val.text = "%.1fL" % nt
					if nd_lbl:
						nd_lbl.modulate = Color("#FF4444") if frac <= 0.1 else Color("#39F3FF")

	if u:
		var state_s := "ON" if active else ("NO BATTERY" if not has_pwr else "OFF")
		u.set("text", "Digital Dash (%s) — [E] Power  ·  [F] Pick up  ·  [G] Attach" % state_s)


func _register_custom_hud_icons() -> void:
	var icons_scr: Variant = load("res://addons/tld_items/icons/tld_icons.gd")
	if not (icons_scr is Script):
		return
	icons_scr.call("_load")
	var pics_v: Variant = icons_scr.get("_pics")
	var made_v: Variant = icons_scr.get("_made")
	if not (pics_v is Dictionary) or not (made_v is Dictionary):
		return
	var pics := pics_v as Dictionary
	var made := made_v as Dictionary
	var keys_v: Variant = pics.get("keys")
	if not (keys_v is Dictionary):
		return
	var keys := keys_v as Dictionary
	keys["P:mod://nos_bottle"] = -9001
	made[-9001] = _make_nos_icon_tex()
	keys["P:mod://digital_dash"] = -9002
	made[-9002] = _make_dash_icon_tex()
	keys["P:mod://spot_light"] = -9003
	made[-9003] = _make_mod_light_icon_tex("spot_light")
	keys["P:mod://bar_light"] = -9004
	made[-9004] = _make_mod_light_icon_tex("bar_light")
	keys["P:mod://circle_light"] = -9005
	made[-9005] = _make_mod_light_icon_tex("circle_light")
	keys["P:mod://light_bulb"] = -9006
	made[-9006] = _make_mod_light_icon_tex("light_bulb")
	keys["P:mod://safe_small"] = -9007
	made[-9007] = _make_mod_safe_icon_tex("safe_small")
	keys["P:mod://safe_medium"] = -9008
	made[-9008] = _make_mod_safe_icon_tex("safe_medium")
	keys["P:mod://safe_large"] = -9009
	made[-9009] = _make_mod_safe_icon_tex("safe_large")
	keys["P:mod://safe_huge"] = -9010
	made[-9010] = _make_mod_safe_icon_tex("safe_huge")
	keys["P:mod://ev_battery"] = -9011
	made[-9011] = _make_ev_battery_icon_tex()
	keys["P:mod://ev_motor"] = -9012
	made[-9012] = _make_ev_motor_icon_tex()
	keys["P:mod://solar_panel"] = -9013
	made[-9013] = _make_solar_panel_icon_tex()


func _try_pickup_digital_dash_button(event: InputEvent) -> bool:
	if not _in_world() or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false
	var p := _find_player()
	var it := p.get_node_or_null(^"Interactor") if p != null else null
	if it == null or it.get("held") != null:
		return false
	var pu_v: Variant = it.get("action_pick_up")
	var pu_act: StringName = pu_v as StringName if pu_v is StringName else StringName(str(pu_v))
	if pu_act == &"" or not event.is_action_pressed(pu_act, false):
		return false
	var t_v: Variant = it.get("target")
	if not (t_v is Node) or not is_instance_valid(t_v as Object):
		return false
	var cur := t_v as Node
	while cur != null:
		if cur is RigidBody3D and (cur.is_in_group(&"tldmm_digital_dash") or cur.is_in_group(&"tldmm_mod_safe")):
			it.call("pick_up", cur)
			return true
		if cur is RigidBody3D:
			break
		cur = cur.get_parent()
	return false


func _opening_for_ray_hit(hit: Dictionary) -> Node3D:
	var col_v: Variant = hit.get("collider")
	if not (col_v is Object) or not is_instance_valid(col_v as Object):
		return null
	var owner_obj: Object = null
	var shape_idx := int(hit.get("shape", -1))
	if col_v is CollisionObject3D and shape_idx >= 0:
		var co := col_v as CollisionObject3D
		var oid := co.shape_find_owner(shape_idx)
		if oid >= 0:
			owner_obj = co.shape_owner_get_owner(oid)
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if not is_instance_valid(v):
			continue
		var matches_col: bool = (v == col_v)
		if not matches_col and "ghost" in v and v.get("ghost") == col_v:
			matches_col = true
		if not matches_col and "cargo" in v and v.get("cargo") == col_v:
			matches_col = true
		if not matches_col:
			continue
		if not ("openings" in v):
			continue
		var ops_v: Variant = v.get("openings")
		if not (ops_v is Array):
			continue
		for o_v: Variant in ops_v as Array:
			if not (o_v is Node3D) or not is_instance_valid(o_v as Object):
				continue
			var o := o_v as Node3D
			if col_v == o or (col_v is Node and o.is_ancestor_of(col_v as Node)):
				return o
			if owner_obj != null and "_shapes" in o:
				var shs_v: Variant = o.get("_shapes")
				if shs_v is Array:
					for pair_v: Variant in shs_v as Array:
						if pair_v is Array and (pair_v as Array).size() >= 1 and (pair_v as Array)[0] == owner_obj:
							return o
	return null


func _attach_surface_extent(body: RigidBody3D, world_basis: Basis, into_dir: Vector3) -> float:
	if not is_instance_valid(body):
		return 0.01
	var d_len := into_dir.length()
	if d_len < 0.0001:
		return 0.01
	var d_world := into_dir / d_len
	var found := false
	var max_ext := 0.0
	# Prefer actual visible MeshInstance3D geometry so attached items sit flush on real material (not inflated colliders)
	for m in body.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if not mi.visible or mi.mesh == null or mi.has_meta(&"cond_preview"):
			continue
		var rel := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != body:
			if cur is Node3D:
				rel = (cur as Node3D).transform * rel
			cur = cur.get_parent()
		var faces := mi.mesh.get_faces()
		if faces.size() > 0 and faces.size() <= 15000:
			for v: Vector3 in faces:
				var ext := (world_basis * (rel * v)).dot(d_world)
				if not found or ext > max_ext:
					max_ext = ext
					found = true
		else:
			var bb := mi.mesh.get_aabb()
			var b_m := (world_basis * rel.basis).orthonormalized()
			var d_loc := b_m.inverse() * d_world
			if d_loc.length() > 0.0001:
				d_loc = d_loc.normalized()
			var h := bb.size * 0.5
			var ext := (world_basis * (rel * bb.get_center())).dot(d_world) + absf(d_loc.x) * h.x + absf(d_loc.y) * h.y + absf(d_loc.z) * h.z
			if not found or ext > max_ext:
				max_ext = ext
				found = true
	if not found:
		for ch in body.get_children():
			if not (ch is CollisionShape3D):
				continue
			var cs := ch as CollisionShape3D
			if cs.shape == null or cs.disabled:
				continue
			var shp := cs.shape
			var b_shp := (world_basis * cs.transform.basis).orthonormalized()
			var d_loc := b_shp.inverse() * d_world
			if d_loc.length() > 0.0001:
				d_loc = d_loc.normalized()
			var c_off := (world_basis * cs.transform.origin).dot(d_world)
			var r_proj := 0.0
			if shp is BoxShape3D:
				var h := (shp as BoxShape3D).size * 0.5
				r_proj = absf(d_loc.x) * h.x + absf(d_loc.y) * h.y + absf(d_loc.z) * h.z
			elif shp is SphereShape3D:
				r_proj = (shp as SphereShape3D).radius
			elif shp is CylinderShape3D:
				var cy := shp as CylinderShape3D
				r_proj = absf(d_loc.y) * cy.height * 0.5 + Vector2(d_loc.x, d_loc.z).length() * cy.radius
			elif shp is CapsuleShape3D:
				var cp := shp as CapsuleShape3D
				r_proj = cp.radius + absf(d_loc.y) * maxf(cp.height * 0.5 - cp.radius, 0.0)
			else:
				var dbg := shp.get_debug_mesh()
				if dbg != null:
					var bb := dbg.get_aabb()
					var h := bb.size * 0.5
					c_off += (b_shp * bb.get_center()).dot(d_world)
					r_proj = absf(d_loc.x) * h.x + absf(d_loc.y) * h.y + absf(d_loc.z) * h.z
			if not found or (c_off + r_proj) > max_ext:
				max_ext = c_off + r_proj
				found = true
	return maxf(max_ext, 0.005)


func _attach_surface_inset(back_ext: float) -> float:
	return minf(clampf(back_ext * 0.10, 0.005, 0.012), back_ext * 0.30)


func _refine_attach_surface_hit(anchor: Node3D, is_opening: bool, ray_from: Vector3, ray_dir: Vector3, phys_pos: Vector3, phys_norm: Vector3) -> Array:
	if not is_instance_valid(anchor):
		return [phys_pos, phys_norm]
	var r_dir := ray_dir.normalized()
	var phys_dist := (phys_pos - ray_from).dot(r_dir)
	var min_d := maxf(0.08, phys_dist - 0.15)
	var max_d := phys_dist + 0.40
	var skip_nodes := {}
	if not is_opening and "openings" in anchor and anchor.get("openings") is Array:
		for ov: Variant in anchor.get("openings") as Array:
			if ov is Node and is_instance_valid(ov as Object):
				skip_nodes[(ov as Node).get_instance_id()] = true
	var best_d := INF
	var best_pos := phys_pos
	var best_norm := phys_norm
	for m in anchor.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if not mi.visible or mi.mesh == null or mi.has_meta(&"cond_preview"):
			continue
		var skip := false
		var cur: Node = mi
		while cur != null and cur != anchor:
			if skip_nodes.has(cur.get_instance_id()) or cur.has_meta(&"attached_to"):
				skip = true
				break
			cur = cur.get_parent()
		if skip:
			continue
		var inv := mi.global_transform.affine_inverse()
		var orig_l := inv * ray_from
		var dir_lv := inv.basis * r_dir
		var dir_llen := dir_lv.length()
		if dir_llen < 0.0001:
			continue
		var dir_l := dir_lv / dir_llen
		if mi.mesh.get_aabb().intersects_ray(orig_l, dir_l) == null:
			continue
		var faces := mi.mesh.get_faces()
		var xf_w := mi.global_transform
		var b_w := xf_w.basis
		for i in range(0, faces.size() - 2, 3):
			var v0 := faces[i]
			var v1 := faces[i + 1]
			var v2 := faces[i + 2]
			var th: Variant = Geometry3D.ray_intersects_triangle(orig_l, dir_l, v0, v1, v2)
			if th == null:
				th = Geometry3D.ray_intersects_triangle(orig_l, dir_l, v0, v2, v1)
			if not (th is Vector3):
				continue
			var pw := xf_w * (th as Vector3)
			var d_along := (pw - ray_from).dot(r_dir)
			if d_along < min_d or d_along > max_d or d_along >= best_d:
				continue
			var wn := b_w * (v1 - v0).cross(v2 - v0)
			if wn.length_squared() < 0.000001:
				continue
			wn = wn.normalized()
			if wn.dot(r_dir) > 0.0:
				wn = -wn
			best_d = d_along
			best_pos = pw
			best_norm = wn
	if best_d < INF:
		return [best_pos, best_norm]
	return [phys_pos, phys_norm]


func _attach_anchor_for_hit(hit: Dictionary) -> Array:
	var op := _opening_for_ray_hit(hit)
	if op != null:
		return [op, true]
	var col_v: Variant = hit.get("collider")
	for v in get_tree().get_nodes_in_group(&"vehicle"):
		if is_instance_valid(v) and (v == col_v or ("ghost" in v and v.get("ghost") == col_v) or ("cargo" in v and v.get("cargo") == col_v)):
			return [v as Node3D, false]
	var cur := col_v as Node if col_v is Node else null
	while cur != null:
		if cur is RigidBody3D or cur is AnimatableBody3D:
			return [cur as Node3D, false]
		cur = cur.get_parent()
	return [col_v as Node3D if col_v is Node3D else null, false]


func _try_attach_to_opening_on_grab(event: InputEvent) -> bool:
	if not event.is_action_pressed(&"tld_grab", false):
		return false
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or not _in_world():
		return false
	var p := _find_player()
	if p == null or not (p is Node3D):
		return false
	var it := p.get_node_or_null(^"Interactor")
	if it == null:
		return false
	var hv: Variant = it.get("held")
	if not (hv is RigidBody3D) or not is_instance_valid(hv as Object):
		return false
	var held := hv as RigidBody3D
	if _attach_any and held.get_node_or_null(^"Attachable") == null:
		_tick_universal_attach()
	var att := held.get_node_or_null(^"Attachable")
	if att == null:
		return false
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return false
	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var mask: int = (int(lay_scr.get("WORLD")) | int(lay_scr.get("VEHICLES")) | int(lay_scr.get("PROPS"))) if lay_scr else (1 | 2 | 16)
	var from := cam.global_position
	var ray_dir := -cam.global_basis.z.normalized()
	var q := PhysicsRayQueryParameters3D.create(from, from + ray_dir * 2.6)
	q.collision_mask = mask
	var ex: Array[RID] = [held.get_rid()]
	if p is CollisionObject3D:
		ex.append((p as CollisionObject3D).get_rid())
	q.exclude = ex
	var world_3d := (p as Node3D).get_world_3d()
	if world_3d == null:
		return false
	var hit: Dictionary = world_3d.direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	var anc_info := _attach_anchor_for_hit(hit)
	var anchor := anc_info[0] as Node3D
	var is_opening := bool(anc_info[1])
	if anchor == null:
		return false
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var raw_normal: Vector3 = hit.get("normal", Vector3.UP) as Vector3
	var raw_norm := raw_normal.normalized() if raw_normal.length() > 0.001 else Vector3.UP
	var raw_pos := hit.get("position", Vector3.ZERO) as Vector3
	var refined := _refine_attach_surface_hit(anchor, is_opening, from, ray_dir, raw_pos, raw_norm)
	var hit_pos := refined[0] as Vector3
	var n_norm := (refined[1] as Vector3).normalized() if (refined[1] as Vector3).length() > 0.001 else raw_norm
	var b := held.global_basis.orthonormalized()
	if bool(att.get("sits")) and n_norm.length() > 0.001:
		var up := n_norm
		var fwd := b.z - up * b.z.dot(up)
		if fwd.length() < 0.1:
			fwd = (b.x - up * b.x.dot(up)).cross(up)
		fwd = fwd.normalized()
		b = Basis(up.cross(fwd).normalized(), up, fwd).orthonormalized()
		if att.has_method("_underside"):
			att.set("hang_at", att.call("_underside"))
	var hang_v: Variant = att.get("hang_at")
	var hang := hang_v as Vector3 if hang_v is Vector3 else Vector3.ZERO
	var back_ext := _attach_surface_extent(held, b, -n_norm)
	var inset := _attach_surface_inset(back_ext)
	var pivot_offset := maxf(back_ext - inset + (b * hang).dot(n_norm), -inset)
	var at_pos := hit_pos + n_norm * pivot_offset
	it.call("drop")
	if is_opening:
		var path := str(scene.get_path_to(anchor))
		var local_pos := anchor.to_local(at_pos)
		att.call("_attach", path, local_pos, b)
		if att.has_method("_online") and bool(att.call("_online")):
			att.rpc(&"_attach_remote", path, local_pos, b)
	else:
		var off_v: Variant = att.get("OFFSET_BACK")
		var van_off := float(off_v) if off_v != null else 0.005
		att.call("attach_to", anchor, at_pos - n_norm * van_off, n_norm)
	if held.is_in_group(&"tldmm_mod_safe"):
		var safe_lay := (int(lay_scr.get("PROPS")) | int(lay_scr.get("INTERACT"))) if lay_scr else (2 | 8)
		held.collision_layer |= safe_lay
		if anchor is PhysicsBody3D:
			held.add_collision_exception_with(anchor as PhysicsBody3D)
	_sync_attached_bodies(true)
	return true


func _on_physics_attach_sync() -> void:
	_sync_attached_bodies(false)
	_tick_safe_cargo(get_physics_process_delta_time())


func _exact_attach_target_xf(tgt: Node3D, interpolated: bool) -> Transform3D:
	if not interpolated:
		return tgt.global_transform
	# Match VehicleSeat.seat_transform(): compose interpolated Vehicle transform with any
	# un-interpolated local chain (e.g. VehicleOpening / VehicleMount children).
	var cur: Node = tgt
	var rel := Transform3D.IDENTITY
	var root_scene := get_tree().current_scene
	while cur != null:
		if cur is RigidBody3D and cur.is_in_group(&"vehicle"):
			var v3d := cur as Node3D
			var vx: Transform3D = v3d.get_global_transform_interpolated() if v3d.is_physics_interpolated_and_enabled() else v3d.global_transform
			return vx * rel
		if cur == root_scene:
			break
		if cur is Node3D:
			rel = (cur as Node3D).transform * rel
		cur = cur.get_parent()
	return tgt.get_global_transform_interpolated() if tgt.is_physics_interpolated_and_enabled() else tgt.global_transform


func _sync_attached_bodies(interpolated: bool) -> void:
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if not is_instance_valid(att):
			continue
		var body_v: Node = att.get_parent()
		if not (body_v is RigidBody3D) or not is_instance_valid(body_v) or not body_v.is_inside_tree():
			continue
		var body := body_v as RigidBody3D
		var is_att := bool(att.get("attached"))
		if is_att and (body.has_meta(&"carried_by") or body.has_meta(&"tld_slot_saved") or not body.visible):
			if att.has_method(&"detach"):
				att.call(&"detach")
			continue
		if not is_att:
			if body.has_meta(&"tldmm_saved_interp"):
				var prev_mode := int(body.get_meta(&"tldmm_saved_interp"))
				body.remove_meta(&"tldmm_saved_interp")
				if not body.has_meta(&"carried_by"):
					body.physics_interpolation_mode = prev_mode as Node.PhysicsInterpolationMode
					body.reset_physics_interpolation()
					if body.has_meta(&"loose_layers"):
						var ll: Variant = body.get_meta(&"loose_layers")
						if ll is Array and (ll as Array).size() >= 2:
							body.collision_layer = int((ll as Array)[0])
							body.collision_mask = int((ll as Array)[1])
			continue
		if not bool(att.get("rigid")):
			continue
		var tp := str(att.get("target_path"))
		if tp == "":
			continue
		var tgt_v: Variant = att.get("_target")
		var tgt: Node3D = tgt_v as Node3D if tgt_v is Node3D else null
		if (tgt == null or not is_instance_valid(tgt)) and get_tree().current_scene != null:
			tgt = get_tree().current_scene.get_node_or_null(tp) as Node3D
		if tgt == null or not is_instance_valid(tgt) or not tgt.is_inside_tree():
			continue

		if not body.has_meta(&"tldmm_saved_interp"):
			var orig_interp := int(body.get_meta(&"own_interp")) if body.has_meta(&"own_interp") else int(body.physics_interpolation_mode)
			if orig_interp == Node.PHYSICS_INTERPOLATION_MODE_OFF:
				orig_interp = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
			body.set_meta(&"tldmm_saved_interp", orig_interp)
		if body.physics_interpolation_mode != Node.PHYSICS_INTERPOLATION_MODE_OFF:
			body.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

		var tgt_xf := _exact_attach_target_xf(tgt, interpolated)
		var pt_v: Variant = att.get("point")
		var hang_v: Variant = att.get("hang_at")
		var lb_v: Variant = att.get("_local_basis")
		var pt: Vector3 = pt_v as Vector3 if pt_v is Vector3 else Vector3.ZERO
		var hang: Vector3 = hang_v as Vector3 if hang_v is Vector3 else Vector3.ZERO
		var lb: Basis = lb_v as Basis if lb_v is Basis else Basis.IDENTITY
		var tb := tgt_xf.basis.orthonormalized() * lb
		var at := tgt_xf * pt
		body.global_transform = Transform3D(tb, at - tb * hang)
		if body.is_in_group(&"tldmm_mod_safe"):
			var ls_s: Variant = load("res://addons/alapok_core/layers.gd")
			var safe_lay := (int(ls_s.get("PROPS")) | int(ls_s.get("INTERACT"))) if ls_s else (2 | 8)
			if (body.collision_layer & safe_lay) != safe_lay:
				body.collision_layer |= safe_lay
			if tgt is PhysicsBody3D:
				body.add_collision_exception_with(tgt as PhysicsBody3D)


# ==================================================================
# MODDED ITEMS: 4 CUSTOM ATTACHABLE & COLORABLE VEHICLE LIGHTS
# ==================================================================

func _make_mod_light_icon_tex(kind: String) -> Texture2D:
	if _light_icon_cache.has(kind):
		return _light_icon_cache[kind] as Texture2D
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if kind == "spot_light":
		# Tripod stand + large glowing spotlight head
		for y in range(44, 56):
			for x in range(18, 46):
				if y >= 50 or (x >= 29 and x <= 35):
					img.set_pixel(x, y, Color("#2E3440"))
		for y in range(10, 44):
			for x in range(14, 50):
				var d := Vector2(x - 32, y - 26).length()
				if d <= 15.0:
					img.set_pixel(x, y, Color("#FFF7D6") if d <= 10.5 else Color("#525B6B"))
	elif kind == "bar_light":
		# Long glowing fluorescent bar fixture
		for y in range(22, 42):
			for x in range(5, 59):
				var rim := (x <= 9 or x >= 54 or y <= 25 or y >= 38)
				img.set_pixel(x, y, Color("#272D38") if rim else Color("#DDF7FF"))
	elif kind == "circle_light":
		# Compact round auxiliary pod (~half headlight size)
		for y in range(14, 50):
			for x in range(14, 50):
				var d := Vector2(x - 32, y - 32).length()
				if d <= 11.5:
					img.set_pixel(x, y, Color("#FFECC4") if d <= 8.0 else Color("#B8C2D0"))
	else:
		# Classic E27 light bulb
		for y in range(10, 42):
			for x in range(18, 46):
				var d := Vector2(x - 32, y - 24).length()
				if d <= 12.0 or (y >= 28 and y <= 40 and x >= 25 and x <= 39):
					img.set_pixel(x, y, Color("#FFE58F"))
		for y in range(40, 54):
			for x in range(26, 38):
				img.set_pixel(x, y, Color("#C99E38") if y % 3 != 0 else Color("#8F6E20"))
	var tex := ImageTexture.create_from_image(img)
	_light_icon_cache[kind] = tex
	return tex


func _create_mod_light_node(kind: String = "spot_light") -> RigidBody3D:
	if not MOD_LIGHT_DEFS.has(kind):
		kind = "spot_light"
	var ldef: Array = MOD_LIGHT_DEFS[kind] as Array
	var label_name := str(ldef[0])
	var def_col := ldef[2] as Color

	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var p_layer: int = (int(lay_scr.get("PROPS")) | int(lay_scr.get("INTERACT"))) if lay_scr else (2 | 8)
	var p_mask: int = (int(lay_scr.get("WORLD")) | int(lay_scr.get("PROPS")) | int(lay_scr.get("CHARACTERS")) | int(lay_scr.get("VEHICLES"))) if lay_scr else (1 | 2 | 4 | 16)

	var body := RigidBody3D.new()
	body.name = "ModLight_%s_%d" % [kind, Time.get_ticks_usec()]
	body.mass = 1.2 if kind != "light_bulb" else 0.35
	body.continuous_cd = true
	body.collision_layer = p_layer
	body.collision_mask = p_mask
	body.set_meta(&"loose_layers", [p_layer, p_mask])
	body.set_meta(&"tld_made", ["mod://" + kind, label_name])
	body.set_meta(&"display_name", label_name)
	body.set_meta(&"tldmm_light_kind", kind)
	body.set_meta(&"tldmm_light_want_on", false)
	body.set_meta(&"tldmm_light_active", false)
	body.set_meta(&"tldmm_light_color", def_col)
	body.set_meta(&"tldmm_light_brightness", 1.0)
	body.add_to_group(&"tldmm_mod_light")

	var m_dark := StandardMaterial3D.new()
	m_dark.albedo_color = Color("#1B1F27")
	m_dark.metallic = 0.55
	m_dark.roughness = 0.38

	var m_chrome := StandardMaterial3D.new()
	m_chrome.albedo_color = Color("#D6DCE6")
	m_chrome.metallic = 0.88
	m_chrome.roughness = 0.20

	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color("#C99E38")
	m_brass.metallic = 0.82
	m_brass.roughness = 0.26

	var m_emit := StandardMaterial3D.new()
	m_emit.albedo_color = Color("#454D59")
	m_emit.roughness = 0.18
	m_emit.metallic = 0.05

	if kind == "spot_light":
		# Colliders covering stand base + stem + housing (no hollow gaps!)
		var cs_base := CollisionShape3D.new()
		var b_base := BoxShape3D.new()
		b_base.size = Vector3(0.175, 0.048, 0.175)
		cs_base.shape = b_base
		cs_base.position = Vector3(0.0, -0.141, 0.0)
		body.add_child(cs_base)

		var cs_stem := CollisionShape3D.new()
		var b_stem := CylinderShape3D.new()
		b_stem.radius = 0.032
		b_stem.height = 0.11
		cs_stem.shape = b_stem
		cs_stem.position = Vector3(0.0, -0.085, 0.0)
		body.add_child(cs_stem)

		var cs_head := CollisionShape3D.new()
		var b_head := BoxShape3D.new()
		b_head.size = Vector3(0.175, 0.18, 0.155)
		cs_head.shape = b_head
		cs_head.position = Vector3(0.0, 0.02, 0.0)
		body.add_child(cs_head)

		# Heavy stand base + leg/neck + U-yoke
		var base_pl := MeshInstance3D.new()
		var bpm := CylinderMesh.new()
		bpm.top_radius = 0.082
		bpm.bottom_radius = 0.088
		bpm.height = 0.016
		base_pl.mesh = bpm
		base_pl.material_override = m_dark
		base_pl.position = Vector3(0.0, -0.156, 0.0)
		body.add_child(base_pl)

		var stem := MeshInstance3D.new()
		var stm := CylinderMesh.new()
		stm.top_radius = 0.013
		stm.bottom_radius = 0.018
		stm.height = 0.11
		stem.mesh = stm
		stem.material_override = m_chrome
		stem.position = Vector3(0.0, -0.095, 0.0)
		body.add_child(stem)

		var yoke_bot := MeshInstance3D.new()
		var ybm := BoxMesh.new()
		ybm.size = Vector3(0.185, 0.014, 0.024)
		yoke_bot.mesh = ybm
		yoke_bot.material_override = m_dark
		yoke_bot.position = Vector3(0.0, -0.048, 0.0)
		body.add_child(yoke_bot)

		for sx: float in [-0.086, 0.086]:
			var arm := MeshInstance3D.new()
			var am := BoxMesh.new()
			am.size = Vector3(0.013, 0.075, 0.024)
			arm.mesh = am
			arm.material_override = m_dark
			arm.position = Vector3(sx, -0.012, 0.0)
			body.add_child(arm)

		# Deep spotlight can + chrome rim + front emitter lens
		var can := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.076
		cm.bottom_radius = 0.062
		cm.height = 0.13
		can.mesh = cm
		can.material_override = m_dark
		can.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		can.position = Vector3(0.0, 0.02, 0.0)
		body.add_child(can)

		var rim := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.080
		rm.bottom_radius = 0.078
		rm.height = 0.014
		rim.mesh = rm
		rim.material_override = m_chrome
		rim.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		rim.position = Vector3(0.0, 0.02, -0.063)
		body.add_child(rim)

		var lens := MeshInstance3D.new()
		lens.name = "EmitterMesh"
		var lm := CylinderMesh.new()
		lm.top_radius = 0.070
		lm.bottom_radius = 0.070
		lm.height = 0.006
		lens.mesh = lm
		lens.material_override = m_emit
		lens.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		lens.position = Vector3(0.0, 0.02, -0.069)
		body.add_child(lens)

		var sl := SpotLight3D.new()
		sl.name = "MainLight"
		sl.position = Vector3(0.0, 0.02, -0.076)
		sl.spot_range = 34.0
		sl.spot_angle = 36.0
		sl.spot_attenuation = 1.05
		sl.light_specular = 0.5
		sl.visible = false
		body.add_child(sl)

	elif kind == "bar_light":
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.74, 0.084, 0.096)
		cs.shape = bs
		body.add_child(cs)

		var trough := MeshInstance3D.new()
		var tm := BoxMesh.new()
		tm.size = Vector3(0.74, 0.048, 0.046)
		trough.mesh = tm
		trough.material_override = m_dark
		trough.position = Vector3(0.0, 0.0, 0.012)
		body.add_child(trough)

		for ex: float in [-0.362, 0.362]:
			var cap := MeshInstance3D.new()
			var ecm := BoxMesh.new()
			ecm.size = Vector3(0.020, 0.056, 0.068)
			cap.mesh = ecm
			cap.material_override = m_dark
			cap.position = Vector3(ex, 0.0, -0.002)
			body.add_child(cap)

		var tube := MeshInstance3D.new()
		tube.name = "EmitterMesh"
		var tum := CylinderMesh.new()
		tum.top_radius = 0.018
		tum.bottom_radius = 0.018
		tum.height = 0.70
		tube.mesh = tum
		tube.material_override = m_emit
		tube.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		tube.position = Vector3(0.0, 0.0, -0.017)
		body.add_child(tube)

		var bl := SpotLight3D.new()
		bl.name = "MainLight"
		bl.position = Vector3(0.0, 0.0, -0.040)
		bl.spot_range = 24.0
		bl.spot_angle = 78.0
		bl.spot_attenuation = 1.15
		bl.light_specular = 0.45
		bl.visible = false
		body.add_child(bl)

		var fill := OmniLight3D.new()
		fill.name = "FillLight"
		fill.position = Vector3(0.0, 0.0, -0.055)
		fill.omni_range = 9.0
		fill.omni_attenuation = 1.3
		fill.visible = false
		body.add_child(fill)

	elif kind == "circle_light":
		# Half car-headlight size (~0.084m diameter = 0.042m radius)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.098, 0.108, 0.084)
		cs.shape = bs
		body.add_child(cs)

		var pod := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.042
		pm.bottom_radius = 0.036
		pm.height = 0.046
		pod.mesh = pm
		pod.material_override = m_dark
		pod.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		body.add_child(pod)

		var rim := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.044
		rm.bottom_radius = 0.043
		rm.height = 0.008
		rim.mesh = rm
		rim.material_override = m_chrome
		rim.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		rim.position = Vector3(0.0, 0.0, -0.021)
		body.add_child(rim)

		var peg := MeshInstance3D.new()
		var pgm := CylinderMesh.new()
		pgm.top_radius = 0.007
		pgm.bottom_radius = 0.009
		pgm.height = 0.018
		peg.mesh = pgm
		peg.material_override = m_chrome
		peg.position = Vector3(0.0, -0.046, 0.0)
		body.add_child(peg)

		var lens := MeshInstance3D.new()
		lens.name = "EmitterMesh"
		var lm := CylinderMesh.new()
		lm.top_radius = 0.038
		lm.bottom_radius = 0.038
		lm.height = 0.005
		lens.mesh = lm
		lens.material_override = m_emit
		lens.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		lens.position = Vector3(0.0, 0.0, -0.025)
		body.add_child(lens)

		var cl := SpotLight3D.new()
		cl.name = "MainLight"
		cl.position = Vector3(0.0, 0.0, -0.032)
		cl.spot_range = 26.0
		cl.spot_angle = 40.0
		cl.spot_attenuation = 1.1
		cl.light_specular = 0.45
		cl.visible = false
		body.add_child(cl)

	else:
		# Classic E27 light bulb
		var cs := CollisionShape3D.new()
		var cys := CylinderShape3D.new()
		cys.radius = 0.052
		cys.height = 0.142
		cs.shape = cys
		cs.position = Vector3(0.0, -0.005, 0.0)
		body.add_child(cs)

		var screw := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.016
		sm.bottom_radius = 0.015
		sm.height = 0.034
		screw.mesh = sm
		screw.material_override = m_brass
		screw.position = Vector3(0.0, -0.052, 0.0)
		body.add_child(screw)

		var neck := MeshInstance3D.new()
		var nm := CylinderMesh.new()
		nm.top_radius = 0.024
		nm.bottom_radius = 0.017
		nm.height = 0.024
		neck.mesh = nm
		neck.material_override = m_chrome
		neck.position = Vector3(0.0, -0.024, 0.0)
		body.add_child(neck)

		var globe := MeshInstance3D.new()
		globe.name = "EmitterMesh"
		var gm := SphereMesh.new()
		gm.radius = 0.039
		gm.height = 0.082
		globe.mesh = gm
		m_emit.albedo_color = Color(0.92, 0.90, 0.84, 0.95)
		globe.material_override = m_emit
		globe.position = Vector3(0.0, 0.014, 0.0)
		body.add_child(globe)

		var ol := OmniLight3D.new()
		ol.name = "MainLight"
		ol.position = Vector3(0.0, 0.014, 0.0)
		ol.omni_range = 12.0
		ol.omni_attenuation = 1.25
		ol.light_specular = 0.45
		ol.visible = false
		body.add_child(ol)

	var att_scr: Variant = load(ATTACHABLE_SCRIPT)
	if att_scr is Script:
		var att: Node = (att_scr as Script).new() as Node
		if att != null:
			att.set("rigid", true)
			att.set("sits", false)
			body.add_child(att)

	var usable_scr: Variant = load("res://addons/alapok_character/usable.gd")
	if usable_scr is Script:
		var usable: Node = (usable_scr as Script).new() as Node
		if usable != null:
			usable.set("saveable", false)
			usable.set("cooldown", 0.2)
			usable.set("mode", 0)
			usable.set_meta(&"pick_up_parent", true)
			usable.connect(&"used", Callable(self, "_on_mod_light_used").bind(body.get_instance_id()))
			body.add_child(usable)

	_refresh_mod_light(body)
	return body


func _on_mod_light_used(_by: Node, light_id: int) -> void:
	var obj := instance_from_id(light_id)
	if obj is Node and is_instance_valid(obj as Object):
		_open_light_modal(obj as Node)


func _tick_mod_lights() -> void:
	for ml in get_tree().get_nodes_in_group(&"tldmm_mod_light"):
		if is_instance_valid(ml):
			_refresh_mod_light(ml)


func _set_mod_light_power(light: Node, want_on: bool) -> void:
	if not is_instance_valid(light):
		return
	var v := _attached_vehicle_of_prop(light)
	if want_on and not _vehicle_has_ignition_power(v):
		light.set_meta(&"tldmm_light_want_on", false)
		_refresh_mod_light(light)
		if v == null:
			_toast("Attach light [G] to a vehicle with a battery & Ignition ON!")
		elif not _vehicle_has_electric_power(v):
			_toast("Light needs car battery power! Mount/charge battery first.")
		else:
			_toast("Turn car Ignition ON [I] to power attached lights!")
		return
	light.set_meta(&"tldmm_light_want_on", want_on)
	_refresh_mod_light(light)


func _set_mod_light_color(light: Node, col: Color) -> void:
	if not is_instance_valid(light):
		return
	light.set_meta(&"tldmm_light_color", col)
	_refresh_mod_light(light)


func _set_mod_light_brightness(light: Node, bright: float) -> void:
	if not is_instance_valid(light):
		return
	light.set_meta(&"tldmm_light_brightness", clampf(bright, 0.10, 3.00))
	_refresh_mod_light(light)


func _refresh_mod_light(light: Node) -> void:
	if not is_instance_valid(light):
		return
	var kind := str(light.get_meta(&"tldmm_light_kind", "spot_light"))
	var ldef: Array = MOD_LIGHT_DEFS.get(kind, MOD_LIGHT_DEFS["spot_light"]) as Array
	var label_name := str(ldef[0])
	var base_energy := float(ldef[1])
	var def_col := ldef[2] as Color

	var want := bool(light.get_meta(&"tldmm_light_want_on", false))
	var in_prev := bool(light.get_meta(&"tldmm_in_preview", false))
	var col_v: Variant = light.get_meta(&"tldmm_light_color", def_col)
	var col: Color = col_v as Color if col_v is Color else def_col
	var bright := clampf(float(light.get_meta(&"tldmm_light_brightness", 1.0)), 0.10, 3.00)

	var v := _attached_vehicle_of_prop(light)
	var bat_pwr := true if in_prev else _vehicle_has_electric_power(v)
	var has_pwr := true if in_prev else _vehicle_has_ignition_power(v)
	var active := _modded_items_enabled and want and has_pwr
	if not in_prev and want and not bat_pwr:
		light.set_meta(&"tldmm_light_want_on", false)
		active = false
	light.set_meta(&"tldmm_light_active", active)

	var main_l := light.get_node_or_null(^"MainLight") as Light3D
	if main_l:
		main_l.visible = active
		main_l.light_color = col
		main_l.light_energy = base_energy * bright

	var fill_l := light.get_node_or_null(^"FillLight") as Light3D
	if fill_l:
		fill_l.visible = active
		fill_l.light_color = col
		fill_l.light_energy = 1.15 * bright

	var emit_m := light.get_node_or_null(^"EmitterMesh") as MeshInstance3D
	if emit_m and emit_m.material_override is StandardMaterial3D:
		var mat := emit_m.material_override as StandardMaterial3D
		mat.emission_enabled = active
		mat.emission = col
		mat.emission_energy_multiplier = 2.4 * clampf(bright, 0.25, 3.00) if active else 0.0
		if active:
			mat.albedo_color = col.lightened(0.35)
		else:
			mat.albedo_color = Color(0.88, 0.88, 0.84, 0.95) if kind == "light_bulb" else Color("#454D59")

	var u := light.get_node_or_null(^"Usable")
	if u:
		var st_s := "ON" if active else ("NO BATTERY" if not has_pwr else "OFF")
		u.set("text", "%s (%s) — [E] Color & Power  ·  [F] Pick up  ·  [G] Attach" % [label_name, st_s])


func _build_light_modal() -> void:
	_light_modal = Control.new()
	_light_modal.name = "ModLightControlModal"
	_light_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_light_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_light_modal.visible = false
	add_child(_light_modal)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.46)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close_light_modal())
	_light_modal.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_light_modal.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(450, 470)
	_register_accent_sub_panel(panel)
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	_light_modal_title = Label.new()
	_light_modal_title.text = "LIGHT CONTROLS"
	_light_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_light_modal_title.add_theme_font_size_override("font_size", 18)
	_register_accent_label(_light_modal_title)
	col.add_child(_light_modal_title)

	_light_modal_status = Label.new()
	_light_modal_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_light_modal_status.modulate = Color(1, 1, 1, 0.72)
	_light_modal_status.add_theme_font_size_override("font_size", 12)
	col.add_child(_light_modal_status)

	_light_power_btn = Button.new()
	_light_power_btn.custom_minimum_size.y = 38
	_light_power_btn.pressed.connect(func() -> void:
		var obj := instance_from_id(_light_target_id)
		if obj is Node and is_instance_valid(obj as Object):
			var l := obj as Node
			_set_mod_light_power(l, not bool(l.get_meta(&"tldmm_light_want_on", false)))
			_sync_light_modal_from_node(l))
	col.add_child(_light_power_btn)

	# Color swatch + Hex input + Copy/Paste values
	var hex_row := HBoxContainer.new()
	hex_row.add_theme_constant_override("separation", 6)
	col.add_child(hex_row)

	var sw_panel := PanelContainer.new()
	sw_panel.custom_minimum_size = Vector2(36, 30)
	hex_row.add_child(sw_panel)
	_light_swatch_rect = ColorRect.new()
	_light_swatch_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sw_panel.add_child(_light_swatch_rect)

	_light_hex_edit = LineEdit.new()
	_light_hex_edit.placeholder_text = "#FFF4D6"
	_light_hex_edit.custom_minimum_size.x = 100
	_light_hex_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_light_hex_edit.text_submitted.connect(func(txt: String) -> void:
		var c_str := txt.strip_edges()
		if not c_str.begins_with("#"):
			c_str = "#" + c_str
		if c_str.is_valid_html_color():
			_apply_light_modal_color(Color.html(c_str)))
	hex_row.add_child(_light_hex_edit)

	var cp_btn := Button.new()
	cp_btn.text = "Copy Values"
	cp_btn.tooltip_text = "Copy Color + Brightness to clipboard"
	cp_btn.pressed.connect(_copy_light_modal_values)
	hex_row.add_child(cp_btn)

	var pa_btn := Button.new()
	pa_btn.text = "Paste Values"
	pa_btn.tooltip_text = "Paste Color (+ Brightness if included) from clipboard"
	pa_btn.pressed.connect(_paste_light_modal_values)
	hex_row.add_child(pa_btn)

	# RGB Sliders
	_light_rgb_sliders.clear()
	_light_rgb_vals.clear()
	for idx: int in 3:
		var cname: String = ["Red (R)", "Green (G)", "Blue (B)"][idx]
		var r_row := HBoxContainer.new()
		r_row.add_theme_constant_override("separation", 6)
		col.add_child(r_row)
		var cl := Label.new()
		cl.text = cname
		cl.custom_minimum_size.x = 76
		r_row.add_child(cl)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 255.0
		sl.step = 1.0
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sl.value_changed.connect(func(_v: float) -> void:
			if _light_ui_syncing:
				return
			_apply_light_modal_color(Color8(
				roundi(_light_rgb_sliders[0].value),
				roundi(_light_rgb_sliders[1].value),
				roundi(_light_rgb_sliders[2].value))))
		r_row.add_child(sl)
		var vl := Label.new()
		vl.custom_minimum_size.x = 34
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r_row.add_child(vl)
		_light_rgb_sliders.append(sl)
		_light_rgb_vals.append(vl)

	# Quick Preset Swatches
	var sw_flow := HFlowContainer.new()
	sw_flow.add_theme_constant_override("h_separation", 6)
	sw_flow.add_theme_constant_override("v_separation", 6)
	col.add_child(sw_flow)
	for sw_c: Color in LIGHT_SWATCHES:
		var sb := Button.new()
		sb.custom_minimum_size = Vector2(44, 24)
		sb.text = ""
		var st := StyleBoxFlat.new()
		st.bg_color = sw_c
		st.set_corner_radius_all(4)
		st.set_border_width_all(1)
		st.border_color = Color(1, 1, 1, 0.35)
		sb.add_theme_stylebox_override("normal", st)
		sb.add_theme_stylebox_override("hover", st)
		sb.add_theme_stylebox_override("pressed", st)
		sb.pressed.connect(func() -> void:
			_apply_light_modal_color(sw_c))
		sw_flow.add_child(sb)

	# Brightness slider (does not affect battery drain)
	var br_row := HBoxContainer.new()
	br_row.add_theme_constant_override("separation", 6)
	col.add_child(br_row)
	var bl := Label.new()
	bl.text = "Brightness"
	bl.custom_minimum_size.x = 76
	br_row.add_child(bl)
	_light_bright_slider = HSlider.new()
	_light_bright_slider.min_value = 10.0
	_light_bright_slider.max_value = 300.0
	_light_bright_slider.step = 5.0
	_light_bright_slider.value = 100.0
	_light_bright_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_light_bright_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_light_bright_slider.value_changed.connect(func(val: float) -> void:
		if _light_ui_syncing:
			return
		_apply_light_modal_brightness(val / 100.0))
	br_row.add_child(_light_bright_slider)
	_light_bright_lbl = Label.new()
	_light_bright_lbl.text = "100%"
	_light_bright_lbl.custom_minimum_size.x = 46
	_light_bright_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	br_row.add_child(_light_bright_lbl)

	var note := Label.new()
	note.text = "Attach to a vehicle with [G] to run on car battery (uses same power as interior light; Brightness doesn't increase drain)."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.modulate = Color(1, 1, 1, 0.60)
	note.add_theme_font_size_override("font_size", 11)
	col.add_child(note)

	var done := Button.new()
	done.text = "Done  (Esc)"
	done.custom_minimum_size.y = 34
	done.pressed.connect(_close_light_modal)
	col.add_child(done)


func _open_light_modal(light: Node) -> void:
	if not is_instance_valid(light) or not is_instance_valid(_light_modal):
		return
	if _open:
		close()
	_light_target_id = light.get_instance_id()
	_sync_light_modal_from_node(light)
	_light_modal.visible = true
	var c := _core()
	if c:
		if c.has_method("request_free_mouse"):
			c.call("request_free_mouse", LIGHT_MODAL_TOKEN)
		if c.has_method("block_look"):
			c.call("block_look", LIGHT_MODAL_TOKEN, true)
		if c.has_method("block_moving"):
			c.call("block_moving", LIGHT_MODAL_TOKEN, true)


func _close_light_modal() -> void:
	if is_instance_valid(_light_modal) and _light_modal.visible:
		var f := get_viewport().gui_get_focus_owner()
		if f and _light_modal.is_ancestor_of(f):
			f.release_focus()
		_light_modal.visible = false
		var c := _core()
		if c:
			if c.has_method("release_free_mouse"):
				c.call("release_free_mouse", LIGHT_MODAL_TOKEN)
			if c.has_method("block_look"):
				c.call("block_look", LIGHT_MODAL_TOKEN, false)
			if c.has_method("block_moving"):
				c.call("block_moving", LIGHT_MODAL_TOKEN, false)


func _sync_light_modal_from_node(light: Node) -> void:
	if not is_instance_valid(light):
		return
	_light_ui_syncing = true
	var kind := str(light.get_meta(&"tldmm_light_kind", "spot_light"))
	var ldef: Array = MOD_LIGHT_DEFS.get(kind, MOD_LIGHT_DEFS["spot_light"]) as Array
	var lname := str(ldef[0])
	var active := bool(light.get_meta(&"tldmm_light_active", false))
	var want := bool(light.get_meta(&"tldmm_light_want_on", false))
	var v := _attached_vehicle_of_prop(light)
	if _light_modal_title:
		_light_modal_title.text = lname.to_upper()
	if _light_modal_status:
		if v == null:
			_light_modal_status.text = "Standalone — Attach [G] to a vehicle (requires battery & Ignition ON)"
		elif _vehicle_has_ignition_power(v):
			_light_modal_status.text = "Attached to Vehicle — Car battery powered (Ignition ON)"
		elif _vehicle_has_electric_power(v):
			_light_modal_status.text = "Attached to Vehicle — IGNITION OFF (Press [I] in car to power!)"
		else:
			_light_modal_status.text = "Attached to Vehicle — NO BATTERY POWER!"
	if _light_power_btn:
		_light_power_btn.text = "POWER: ON" if (active or want) else "POWER: OFF"
		_light_power_btn.modulate = Color("#7CFFB2") if active else Color(1, 1, 1, 0.90)

	var def_col := ldef[2] as Color
	var col_v: Variant = light.get_meta(&"tldmm_light_color", def_col)
	var col: Color = col_v as Color if col_v is Color else def_col
	var bright := clampf(float(light.get_meta(&"tldmm_light_brightness", 1.0)), 0.10, 3.00)

	if _light_swatch_rect:
		_light_swatch_rect.color = col
	if _light_hex_edit:
		_light_hex_edit.text = "#" + col.to_html(false).to_upper()
	if _light_rgb_sliders.size() == 3:
		var comps: Array[int] = [col.r8, col.g8, col.b8]
		for i: int in 3:
			_light_rgb_sliders[i].value = float(comps[i])
			_light_rgb_vals[i].text = str(comps[i])
	if _light_bright_slider:
		_light_bright_slider.value = float(roundi(bright * 100.0))
	if _light_bright_lbl:
		_light_bright_lbl.text = "%d%%" % roundi(bright * 100.0)
	_light_ui_syncing = false


func _apply_light_modal_color(col: Color) -> void:
	var obj := instance_from_id(_light_target_id)
	if obj is Node and is_instance_valid(obj as Object):
		var l := obj as Node
		_set_mod_light_color(l, col)
		_sync_light_modal_from_node(l)


func _apply_light_modal_brightness(bright: float) -> void:
	var obj := instance_from_id(_light_target_id)
	if obj is Node and is_instance_valid(obj as Object):
		var l := obj as Node
		_set_mod_light_brightness(l, bright)
		_sync_light_modal_from_node(l)


func _copy_light_modal_values() -> void:
	var obj := instance_from_id(_light_target_id)
	if not (obj is Node) or not is_instance_valid(obj as Object):
		return
	var l := obj as Node
	var kind := str(l.get_meta(&"tldmm_light_kind", "spot_light"))
	var def_col := (MOD_LIGHT_DEFS.get(kind, MOD_LIGHT_DEFS["spot_light"]) as Array)[2] as Color
	var col_v: Variant = l.get_meta(&"tldmm_light_color", def_col)
	var col: Color = col_v as Color if col_v is Color else def_col
	var bright := clampf(float(l.get_meta(&"tldmm_light_brightness", 1.0)), 0.10, 3.00)
	_copied_light_values = {"color": col, "brightness": bright}
	var txt := "#%s | %d%%" % [col.to_html(false).to_upper(), roundi(bright * 100.0)]
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(txt)
	_toast("Copied light values: %s" % txt)


func _paste_light_modal_values() -> void:
	var obj := instance_from_id(_light_target_id)
	if not (obj is Node) or not is_instance_valid(obj as Object):
		return
	var l := obj as Node
	var clip := DisplayServer.clipboard_get().strip_edges() if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD) else ""
	var parsed_col: Variant = null
	var parsed_br: Variant = null

	if clip != "":
		var parts := clip.split("|", false)
		var cpart := parts[0].strip_edges()
		if not cpart.begins_with("#") and cpart.length() == 6 and ("#" + cpart).is_valid_html_color():
			cpart = "#" + cpart
		if cpart.is_valid_html_color():
			parsed_col = Color.html(cpart)
		elif cpart.contains(","):
			var rgb_p := cpart.split(",", false)
			if rgb_p.size() >= 3:
				parsed_col = Color8(
					clampi(int(rgb_p[0].strip_edges()), 0, 255),
					clampi(int(rgb_p[1].strip_edges()), 0, 255),
					clampi(int(rgb_p[2].strip_edges()), 0, 255))
		if parts.size() >= 2:
			var b_str := parts[1].strip_edges().replace("%", "")
			if b_str.is_valid_float():
				var bv := float(b_str)
				parsed_br = (bv / 100.0) if bv > 5.0 else bv

	if parsed_col == null and _copied_light_values.get("color") is Color:
		parsed_col = _copied_light_values["color"]
		parsed_br = float(_copied_light_values.get("brightness", 1.0))

	if parsed_col is Color:
		l.set_meta(&"tldmm_light_color", parsed_col as Color)
	if parsed_br != null:
		l.set_meta(&"tldmm_light_brightness", clampf(float(parsed_br), 0.10, 3.00))
	_refresh_mod_light(l)
	_sync_light_modal_from_node(l)
	_toast("Pasted light values!")


# ==================================================================
# TAB 3 — VEHICLE GARAGE (7-PART COLOR CUSTOMIZER & BUILD STORAGE)
# ==================================================================

func _build_garage_page() -> Control:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 12)

	# --- Left column: Vehicle Catalog + Saved Garage Slots
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 305
	left.add_theme_constant_override("separation", 8)
	page.add_child(left)

	var cat_panel := PanelContainer.new()
	cat_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_register_accent_sub_panel(cat_panel)
	left.add_child(cat_panel)
	var cat_col := VBoxContainer.new()
	cat_col.add_theme_constant_override("separation", 5)
	cat_panel.add_child(cat_col)

	var cat_hdr := HBoxContainer.new()
	cat_col.add_child(cat_hdr)
	var ch := Label.new()
	ch.text = "All Game Vehicles"
	ch.add_theme_font_size_override("font_size", 15)
	ch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_register_accent_label(ch)
	cat_hdr.add_child(ch)
	var imp_btn := Button.new()
	imp_btn.text = "Import Driven/Near"
	imp_btn.tooltip_text = "Load the car you are currently driving or nearest vehicle into the Garage editor (with attached items!)"
	imp_btn.add_theme_font_size_override("font_size", 11)
	imp_btn.pressed.connect(_garage_import_world_car)
	cat_hdr.add_child(imp_btn)

	_garage_search = LineEdit.new()
	_garage_search.placeholder_text = "Filter all vehicles..."
	_garage_search.clear_button_enabled = true
	_garage_search.text_changed.connect(func(_t: String) -> void: _garage_filter_catalog())
	cat_col.add_child(_garage_search)

	_garage_veh_list = ItemList.new()
	_garage_veh_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_garage_veh_list.allow_reselect = true
	_garage_veh_list.item_selected.connect(_on_garage_catalog_selected)
	cat_col.add_child(_garage_veh_list)

	# Saved Garage Storage Panel
	var save_panel := PanelContainer.new()
	save_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_register_accent_sub_panel(save_panel)
	left.add_child(save_panel)
	var scol := VBoxContainer.new()
	scol.add_theme_constant_override("separation", 5)
	save_panel.add_child(scol)

	var sh := Label.new()
	sh.text = "Saved Garage Builds"
	sh.add_theme_font_size_override("font_size", 15)
	_register_accent_label(sh)
	scol.add_child(sh)

	var s_in := HBoxContainer.new()
	s_in.add_theme_constant_override("separation", 5)
	scol.add_child(s_in)
	_garage_save_name = LineEdit.new()
	_garage_save_name.placeholder_text = "Build name (optional)..."
	_garage_save_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_in.add_child(_garage_save_name)
	var save_btn := Button.new()
	save_btn.text = "Save Build"
	save_btn.tooltip_text = "Save current colors, tuning, and any attached items to Garage"
	save_btn.pressed.connect(func() -> void: _garage_save_current_build(false))
	s_in.add_child(save_btn)

	var save_world_btn := Button.new()
	save_world_btn.text = "Save Driven/Active Car + Attached Items"
	save_world_btn.add_theme_font_size_override("font_size", 11)
	save_world_btn.pressed.connect(func() -> void: _garage_save_current_build(true))
	scol.add_child(save_world_btn)

	var s_scroll := ScrollContainer.new()
	s_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scol.add_child(s_scroll)
	_garage_slots_vbox = VBoxContainer.new()
	_garage_slots_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_garage_slots_vbox.add_theme_constant_override("separation", 5)
	s_scroll.add_child(_garage_slots_vbox)

	# --- Right column: 3D Showroom + 7-Part Color Customizer + Spawn/Apply Actions
	var right := PanelContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_stylebox_override("panel",
		_flat(Color(0.055, 0.06, 0.072), Color(1, 1, 1, 0.09), 8, 1, 10))
	page.add_child(right)

	var r_scroll := ScrollContainer.new()
	r_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(r_scroll)

	var rcol := VBoxContainer.new()
	rcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rcol.add_theme_constant_override("separation", 7)
	r_scroll.add_child(rcol)

	var mhdr := HBoxContainer.new()
	mhdr.add_theme_constant_override("separation", 8)
	rcol.add_child(mhdr)
	_garage_model_lbl = Label.new()
	_garage_model_lbl.text = "GARAGE SHOWROOM"
	_garage_model_lbl.add_theme_font_size_override("font_size", 17)
	_garage_model_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_register_accent_label(_garage_model_lbl)
	mhdr.add_child(_garage_model_lbl)
	_garage_status_lbl = Label.new()
	_garage_status_lbl.modulate = Color(1, 1, 1, 0.72)
	_garage_status_lbl.add_theme_font_size_override("font_size", 12)
	mhdr.add_child(_garage_status_lbl)

	# Interactive 3D Showroom Viewport
	var vp_box := PanelContainer.new()
	vp_box.custom_minimum_size = Vector2(340, 195)
	vp_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vp_box.mouse_filter = Control.MOUSE_FILTER_STOP
	vp_box.gui_input.connect(_on_garage_preview_input)
	rcol.add_child(vp_box)

	var vpc := SubViewportContainer.new()
	vpc.stretch = true
	vpc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp_box.add_child(vpc)
	_garage_vp = SubViewport.new()
	_garage_vp.own_world_3d = true
	_garage_vp.transparent_bg = false
	_garage_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	vpc.add_child(_garage_vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.085, 0.095, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.85
	var we := WorldEnvironment.new()
	we.environment = env
	_garage_vp.add_child(we)
	var sun1 := DirectionalLight3D.new()
	sun1.rotation_degrees = Vector3(-36, 40, 0)
	sun1.light_energy = 1.6
	_garage_vp.add_child(sun1)
	var sun2 := DirectionalLight3D.new()
	sun2.rotation_degrees = Vector3(-25, -135, 0)
	sun2.light_energy = 0.65
	_garage_vp.add_child(sun2)
	_garage_pivot = Node3D.new()
	_garage_vp.add_child(_garage_pivot)
	_garage_holder = Node3D.new()
	_garage_pivot.add_child(_garage_holder)
	_garage_cam = Camera3D.new()
	_garage_cam.fov = 38.0
	_garage_cam.current = true
	_garage_vp.add_child(_garage_cam)

	# 7 Category Selector Tabs
	var cats_row := HFlowContainer.new()
	cats_row.add_theme_constant_override("h_separation", 6)
	cats_row.add_theme_constant_override("v_separation", 4)
	rcol.add_child(cats_row)
	var cat_grp := ButtonGroup.new()
	_garage_cat_btns.clear()
	for cdef: Array in GARAGE_CATS:
		var ck := str(cdef[0])
		var cname := str(cdef[1])
		var cb := Button.new()
		cb.text = cname
		cb.toggle_mode = true
		cb.button_group = cat_grp
		cb.custom_minimum_size = Vector2(92, 30)
		cb.add_theme_font_size_override("font_size", 12)
		cb.pressed.connect(func() -> void: _select_garage_category(ck))
		cats_row.add_child(cb)
		_garage_cat_btns[ck] = cb

	# Color Controls Box
	var cbox := PanelContainer.new()
	_register_accent_sub_panel(cbox)
	rcol.add_child(cbox)
	var ccol := VBoxContainer.new()
	ccol.add_theme_constant_override("separation", 5)
	cbox.add_child(ccol)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 6)
	ccol.add_child(hrow)
	var swp := PanelContainer.new()
	swp.custom_minimum_size = Vector2(36, 28)
	hrow.add_child(swp)
	_garage_swatch_rect = ColorRect.new()
	_garage_swatch_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	swp.add_child(_garage_swatch_rect)

	_garage_hex_edit = LineEdit.new()
	_garage_hex_edit.placeholder_text = "#D92323"
	_garage_hex_edit.custom_minimum_size.x = 92
	_garage_hex_edit.text_submitted.connect(func(txt: String) -> void:
		var hs := txt.strip_edges()
		if not hs.begins_with("#"):
			hs = "#" + hs
		if hs.is_valid_html_color():
			var base := Color.html(hs)
			var cur_a := _garage_alpha_slider.value / 100.0 if _garage_alpha_slider else 1.0
			_set_garage_category_color(_garage_active_cat, Color(base.r, base.g, base.b, cur_a)))
	hrow.add_child(_garage_hex_edit)

	var gcp := Button.new()
	gcp.text = "Copy"
	gcp.pressed.connect(func() -> void:
		var c: Color = _garage_colors.get(_garage_active_cat, Color.WHITE) as Color
		_garage_copied_color = c
		var hs := "#" + c.to_html(false).to_upper()
		if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
			DisplayServer.clipboard_set(hs)
		_toast("Copied color %s" % hs))
	hrow.add_child(gcp)

	var gpa := Button.new()
	gpa.text = "Paste"
	gpa.pressed.connect(func() -> void:
		var col := _garage_copied_color
		if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
			var cl := DisplayServer.clipboard_get().strip_edges()
			if cl != "":
				var cand := cl if cl.begins_with("#") else ("#" + cl)
				if cand.is_valid_html_color():
					col = Color.html(cand)
		var cur_a := _garage_alpha_slider.value / 100.0 if _garage_alpha_slider else 1.0
		_set_garage_category_color(_garage_active_cat, Color(col.r, col.g, col.b, cur_a)))
	hrow.add_child(gpa)

	var grst := Button.new()
	grst.text = "Reset Part"
	grst.pressed.connect(_reset_garage_active_category)
	hrow.add_child(grst)

	var grstall := Button.new()
	grstall.text = "Reset All"
	grstall.pressed.connect(_reset_garage_all_categories)
	hrow.add_child(grstall)

	# RGB + Alpha Sliders
	_garage_rgb_sliders.clear()
	_garage_rgb_vals.clear()
	var rgb_grid := GridContainer.new()
	rgb_grid.columns = 4
	rgb_grid.add_theme_constant_override("h_separation", 8)
	rgb_grid.add_theme_constant_override("v_separation", 3)
	ccol.add_child(rgb_grid)
	for i: int in 3:
		var lbl := Label.new()
		lbl.text = ["R", "G", "B"][i]
		lbl.custom_minimum_size.x = 18
		rgb_grid.add_child(lbl)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 255.0
		sl.step = 1.0
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sl.value_changed.connect(func(_v: float) -> void:
			if _garage_ui_syncing:
				return
			var a_v := _garage_alpha_slider.value / 100.0 if _garage_alpha_slider else 1.0
			_set_garage_category_color(_garage_active_cat, Color(
				_garage_rgb_sliders[0].value / 255.0,
				_garage_rgb_sliders[1].value / 255.0,
				_garage_rgb_sliders[2].value / 255.0,
				a_v)))
		rgb_grid.add_child(sl)
		var vl := Label.new()
		vl.custom_minimum_size.x = 32
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rgb_grid.add_child(vl)
		var spacer := Control.new()
		spacer.custom_minimum_size.x = 2
		rgb_grid.add_child(spacer)
		_garage_rgb_sliders.append(sl)
		_garage_rgb_vals.append(vl)

	# Window Tint / Opacity slider row + Quick Swatches
	var a_row := HBoxContainer.new()
	a_row.add_theme_constant_override("separation", 6)
	ccol.add_child(a_row)
	var al := Label.new()
	al.text = "Window/Tint Alpha:"
	al.add_theme_font_size_override("font_size", 11)
	a_row.add_child(al)
	_garage_alpha_slider = HSlider.new()
	_garage_alpha_slider.min_value = 15.0
	_garage_alpha_slider.max_value = 100.0
	_garage_alpha_slider.step = 5.0
	_garage_alpha_slider.value = 100.0
	_garage_alpha_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_garage_alpha_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_garage_alpha_slider.value_changed.connect(func(v: float) -> void:
		if _garage_ui_syncing:
			return
		var cur_c := _garage_colors.get(_garage_active_cat, Color.WHITE) as Color if _garage_colors.has(_garage_active_cat) else Color(
			_garage_rgb_sliders[0].value / 255.0,
			_garage_rgb_sliders[1].value / 255.0,
			_garage_rgb_sliders[2].value / 255.0,
			1.0)
		_set_garage_category_color(_garage_active_cat, Color(cur_c.r, cur_c.g, cur_c.b, v / 100.0)))
	a_row.add_child(_garage_alpha_slider)
	_garage_alpha_lbl = Label.new()
	_garage_alpha_lbl.text = "100%"
	_garage_alpha_lbl.custom_minimum_size.x = 40
	a_row.add_child(_garage_alpha_lbl)

	var sw_row := HBoxContainer.new()
	sw_row.add_theme_constant_override("separation", 5)
	ccol.add_child(sw_row)
	for swc: Color in GARAGE_SWATCHES:
		var sb := Button.new()
		sb.custom_minimum_size = Vector2(28, 22)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var st := StyleBoxFlat.new()
		st.bg_color = swc
		st.set_corner_radius_all(4)
		st.set_border_width_all(1)
		st.border_color = Color(1, 1, 1, 0.35)
		sb.add_theme_stylebox_override("normal", st)
		sb.add_theme_stylebox_override("hover", st)
		sb.add_theme_stylebox_override("pressed", st)
		sb.pressed.connect(func() -> void:
			var cur_a := 0.50 if _garage_active_cat == "windows" else (_garage_alpha_slider.value / 100.0 if _garage_alpha_slider else 1.0)
			_set_garage_category_color(_garage_active_cat, Color(swc.r, swc.g, swc.b, cur_a)))
		sw_row.add_child(sb)

	# Bottom Spawn / Apply / Clean Action Row
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 6)
	rcol.add_child(act_row)
	var sp_btn := Button.new()
	sp_btn.text = "Spawn Customized Car"
	sp_btn.custom_minimum_size.y = 36
	sp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp_btn.pressed.connect(_garage_spawn_current_build)
	act_row.add_child(sp_btn)

	var ap_btn := Button.new()
	ap_btn.text = "Apply Colors to Car"
	ap_btn.custom_minimum_size.y = 36
	ap_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ap_btn.pressed.connect(_garage_apply_to_world_car)
	act_row.add_child(ap_btn)

	var cl_btn := Button.new()
	cl_btn.text = "Clean Car (No Rust/Dirt)"
	cl_btn.custom_minimum_size.y = 36
	cl_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cl_btn.pressed.connect(_garage_clean_current_car)
	act_row.add_child(cl_btn)

	_select_garage_category("body")
	_garage_rebuild_slots_ui()
	return page


func _refresh_garage_tab() -> void:
	_garage_refresh_catalog()
	_garage_rebuild_slots_ui()
	_sync_garage_color_controls()
	if _garage_sel_entry.is_empty() and not _garage_filtered.is_empty():
		_garage_veh_list.select(0)
		_on_garage_catalog_selected(0)


func _garage_refresh_catalog() -> void:
	var seen_scenes := {}
	_garage_catalog.clear()
	var t := _tools()
	var list: Array = _all
	if list.is_empty() and t != null and t.has_method("all_spawnables"):
		list = t.call("all_spawnables")
	for s: Dictionary in list:
		var cat := str(s.get("category", "")).to_lower()
		if not cat.contains("vehicle") or cat.contains("part"):
			continue
		var w: Variant = s.get("what")
		var spath := ""
		if w is PackedScene:
			spath = (w as PackedScene).resource_path
		elif w is Dictionary:
			spath = str((w as Dictionary).get("scene", ""))
		if spath != "":
			seen_scenes[spath] = true
		_garage_catalog.append({
			"label": str(s.get("label", "Vehicle")),
			"scene": spath,
			"what": w,
		})
	# Ensure all TldCarsData vehicles + core cars are always listed even before world init
	var cars_data_scr: Variant = load("res://addons/tld_items/tld_cars_data.gd")
	if cars_data_scr is Script:
		var vehs_v: Variant = cars_data_scr.get("VEHICLES")
		if vehs_v is Dictionary:
			var vehs := vehs_v as Dictionary
			for vk: Variant in vehs:
				var row_v: Variant = vehs[vk]
				if row_v is Dictionary:
					var sp := str((row_v as Dictionary).get("scene", ""))
					if sp != "" and not seen_scenes.has(sp) and ResourceLoader.exists(sp):
						seen_scenes[sp] = true
						var lbl := str(vk).replace("_full2", " b").trim_suffix("_full").trim_suffix("full").replace("_", " ").capitalize()
						_garage_catalog.append({"label": lbl, "scene": sp, "what": load(sp)})
	for extra: Array in [
		["Car01", "res://addons/tld_items/car01_vehicle.tscn"],
		["Car01 E", "res://addons/tld_items/car01e_vehicle.tscn"],
		["car01teszt", "res://addons/tld_items/car01teszt_vehicle.tscn"],
		["Old bicycle", "res://addons/tld_items/tld_bike.tscn"],
	]:
		var esp := str(extra[1])
		if not seen_scenes.has(esp) and ResourceLoader.exists(esp):
			seen_scenes[esp] = true
			_garage_catalog.append({"label": str(extra[0]), "scene": esp, "what": load(esp)})
	_garage_catalog.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("label", "")).naturalnocasecmp_to(str(b.get("label", ""))) < 0)
	_garage_filter_catalog()


func _garage_filter_catalog() -> void:
	if not is_instance_valid(_garage_veh_list):
		return
	var q := _garage_search.text.strip_edges().to_lower() if is_instance_valid(_garage_search) else ""
	_garage_veh_list.clear()
	_garage_filtered.clear()
	for entry: Dictionary in _garage_catalog:
		var lbl := str(entry.get("label", ""))
		if q == "" or lbl.to_lower().contains(q):
			_garage_filtered.append(entry)
			_garage_veh_list.add_item(lbl)


func _on_garage_catalog_selected(idx: int) -> void:
	if idx < 0 or idx >= _garage_filtered.size():
		return
	_garage_sel_slot_id = ""
	_garage_linked_veh_id = 0
	_garage_clean_car = false
	_garage_preview_attached.clear()
	_garage_saved_tuning.clear()
	var entry := _garage_filtered[idx]
	_garage_show_preview_entry(entry)


func _select_garage_category(ck: String) -> void:
	_garage_active_cat = ck
	_sync_garage_color_controls()


func _sync_garage_color_controls() -> void:
	for k: Variant in _garage_cat_btns:
		var b := _garage_cat_btns[k] as Button
		if not is_instance_valid(b):
			continue
		var ks := str(k)
		b.set_pressed_no_signal(ks == _garage_active_cat)
		var base_lbl := ks.capitalize()
		for cd: Array in GARAGE_CATS:
			if str(cd[0]) == ks:
				base_lbl = str(cd[1])
				break
		if _garage_colors.has(ks) and _garage_colors[ks] is Color:
			b.text = base_lbl + " ●"
			b.modulate = (_garage_colors[ks] as Color).lightened(0.35)
		else:
			b.text = base_lbl
			b.modulate = Color.WHITE

	_garage_ui_syncing = true
	var has_c := _garage_colors.has(_garage_active_cat) and _garage_colors[_garage_active_cat] is Color
	var col: Color = (_garage_colors[_garage_active_cat] as Color) if has_c else (Color(0.5, 0.7, 0.85, 0.45) if _garage_active_cat == "windows" else Color("#D92323"))
	if is_instance_valid(_garage_swatch_rect):
		_garage_swatch_rect.color = col if has_c else Color(0.22, 0.24, 0.28, 1.0)
	if is_instance_valid(_garage_hex_edit):
		_garage_hex_edit.text = ("#" + col.to_html(false).to_upper()) if has_c else "Stock"
	if _garage_rgb_sliders.size() == 3:
		var comps: Array[int] = [col.r8, col.g8, col.b8]
		for i: int in 3:
			_garage_rgb_sliders[i].value = float(comps[i])
			_garage_rgb_vals[i].text = str(comps[i])
	if is_instance_valid(_garage_alpha_slider):
		var ap := roundi(clampf(col.a, 0.15, 1.0) * 100.0) if has_c else (45 if _garage_active_cat == "windows" else 100)
		_garage_alpha_slider.value = float(ap)
		if is_instance_valid(_garage_alpha_lbl):
			_garage_alpha_lbl.text = "%d%%" % ap
	_garage_ui_syncing = false


func _set_garage_category_color(ck: String, col: Color) -> void:
	_garage_colors[ck] = col
	_sync_garage_color_controls()
	_garage_reapply_preview_colors()


func _reset_garage_active_category() -> void:
	_garage_colors.erase(_garage_active_cat)
	_sync_garage_color_controls()
	_garage_reapply_preview_colors()


func _reset_garage_all_categories() -> void:
	_garage_colors.clear()
	_sync_garage_color_controls()
	_garage_reapply_preview_colors()


func _garage_reapply_preview_colors() -> void:
	if not is_instance_valid(_garage_holder):
		return
	for ch in _garage_holder.get_children():
		if is_instance_valid(ch) and not ch.is_queued_for_deletion():
			_apply_garage_colors_to_vehicle(ch, _garage_colors)


func _freeze_garage_preview_node(root: Node) -> void:
	for n: Node in [root] + root.find_children("*", "Node", true, false):
		n.process_mode = Node.PROCESS_MODE_DISABLED
		if n is RigidBody3D:
			var rb := n as RigidBody3D
			rb.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
			rb.freeze = true
			rb.gravity_scale = 0.0
			rb.collision_layer = 0
			rb.collision_mask = 0
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
			rb.sleeping = true
		elif n is CollisionObject3D:
			var co := n as CollisionObject3D
			co.collision_layer = 0
			co.collision_mask = 0
		if n is SpotLight3D or n is OmniLight3D:
			(n as Light3D).visible = false
		if n is AudioStreamPlayer:
			(n as AudioStreamPlayer).stop()
			(n as AudioStreamPlayer).volume_db = -80.0
		if n is AudioStreamPlayer3D:
			(n as AudioStreamPlayer3D).stop()
			(n as AudioStreamPlayer3D).volume_db = -80.0
		for grp: StringName in [&"vehicle", &"tld_cars", &"saveable", &"origin_shift", &"vehicle_part", &"tld_attachable", &"tldmm_nos_bottle", &"tldmm_digital_dash", &"tldmm_mod_light", &"tldmm_mod_safe", &"tldmm_solar_panel"]:
			if n.is_in_group(grp):
				n.remove_from_group(grp)


func _garage_show_preview_entry(entry: Dictionary) -> void:
	_garage_sel_entry = entry
	if is_instance_valid(_garage_model_lbl):
		_garage_model_lbl.text = str(entry.get("label", "Vehicle")).to_upper()
	if is_instance_valid(_garage_status_lbl):
		var att_n := _garage_preview_attached.size()
		var base_s := "Saved Build" if _garage_sel_slot_id != "" else ("Linked World Car" if _garage_linked_veh_id != 0 else "Stock Catalog")
		var clean_s := "  ·  Clean" if _garage_clean_car else ""
		_garage_status_lbl.text = "%s%s%s" % [base_s, clean_s, ("  ·  %d attached item(s)" % att_n) if att_n > 0 else ""]
	if not is_instance_valid(_garage_holder):
		return
	for c in _garage_holder.get_children():
		c.queue_free()
	_garage_holder.rotation = Vector3.ZERO
	_garage_pivot.rotation = Vector3(0.0, -0.65, 0.0)
	_garage_zoom = 1.0

	var w: Variant = entry.get("what")
	if w == null:
		var sp := str(entry.get("scene", ""))
		if sp != "" and ResourceLoader.exists(sp):
			w = load(sp)
	var v_node: Node3D = null
	if w is PackedScene:
		v_node = (w as PackedScene).instantiate() as Node3D
	elif w is Dictionary:
		var ds := str((w as Dictionary).get("scene", ""))
		if ds != "" and ResourceLoader.exists(ds):
			v_node = (load(ds) as PackedScene).instantiate() as Node3D
	if v_node == null:
		return

	_garage_holder.add_child(v_node)
	if v_node.has_method("_build") and v_node.find_children("*", "MeshInstance3D", true, false).is_empty():
		v_node.call("_build")
	_freeze_garage_preview_node(v_node)
	if _garage_clean_car:
		_clean_vehicle_rust_and_dirt(v_node)
	_apply_garage_colors_to_vehicle(v_node, _garage_colors)

	# Show attached items on the showroom preview too!
	for item_d: Variant in _garage_preview_attached:
		if item_d is Dictionary:
			var p_item := _instantiate_garage_preview_attachment(item_d as Dictionary)
			if p_item != null:
				var rel_p := str((item_d as Dictionary).get("target_rel", "."))
				var host: Node3D = v_node.get_node_or_null(NodePath(rel_p)) as Node3D if rel_p != "." and rel_p != "" else v_node
				if host == null:
					host = v_node
				var pt_v: Variant = (item_d as Dictionary).get("point", Vector3.ZERO)
				var lb_v: Variant = (item_d as Dictionary).get("local_basis", Basis.IDENTITY)
				var pt: Vector3 = pt_v as Vector3 if pt_v is Vector3 else Vector3.ZERO
				var lb: Basis = lb_v as Basis if lb_v is Basis else Basis.IDENTITY
				host.add_child(p_item)
				_freeze_garage_preview_node(p_item)
				p_item.transform = Transform3D(lb, pt)

	var box := AABB()
	var first := true
	for m in v_node.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var bb := mi.get_aabb()
		var c_xf := Transform3D.IDENTITY
		var cur_p: Node = mi
		while cur_p != null and cur_p != v_node:
			if cur_p is Node3D:
				c_xf = (cur_p as Node3D).transform * c_xf
			cur_p = cur_p.get_parent()
		bb = c_xf * bb
		box = bb if first else box.merge(bb)
		first = false
	if first:
		box = AABB(Vector3(-1.2, -0.5, -2.2), Vector3(2.4, 1.8, 4.4))
	_garage_holder.position = -box.get_center()
	var r := maxf(box.size.length() * 0.5, 1.2)
	_garage_base_dist = r / sin(deg_to_rad(_garage_cam.fov * 0.5)) * 1.08
	_garage_base_h = r * 0.32
	_garage_place_camera()


func _garage_place_camera() -> void:
	if not is_instance_valid(_garage_cam):
		return
	var d := _garage_base_dist * _garage_zoom
	_garage_cam.near = maxf(d * 0.01, 0.02)
	_garage_cam.far = d * 12.0 + 60.0
	_garage_cam.look_at_from_position(Vector3(0.0, _garage_base_h * _garage_zoom, d), Vector3.ZERO)


func _on_garage_preview_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_garage_dragging = mb.pressed
			if mb.pressed and mb.double_click:
				_garage_spin = not _garage_spin
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_garage_zoom = clampf(_garage_zoom * 0.88, 0.35, 2.8)
			_garage_place_camera()
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_garage_zoom = clampf(_garage_zoom * 1.13, 0.35, 2.8)
			_garage_place_camera()
			get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion and _garage_dragging:
		var mm := e as InputEventMouseMotion
		_garage_pivot.rotate_y(mm.relative.x * 0.01)
		_garage_holder.rotation.x = clampf(_garage_holder.rotation.x + mm.relative.y * 0.005, -0.85, 0.85)
		get_viewport().set_input_as_handled()


func _is_see_through_mat(m: Material) -> bool:
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		return sh != null and str(sh.resource_path).ends_with("_transparent.gdshader")
	if m is BaseMaterial3D:
		return (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	return false


func _classify_car_surface(mi: MeshInstance3D, _si: int, orig_mat: Material, veh: Node) -> String:
	var mi_l := str(mi.name).to_lower()
	var mat_p := orig_mat.resource_path.to_lower() if orig_mat else ""
	var mat_f := mat_p.get_file()
	var mat_n := orig_mat.resource_name.to_lower() if orig_mat else ""

	var has_wheel := mi.has_meta(&"hub_of")
	var has_seat := false
	var has_opening := false
	var has_ext_mount := false
	var anc_names := ""
	var cur: Node = mi.get_parent()
	while cur != null and cur != veh:
		var cn := str(cur.name).to_lower()
		anc_names += " " + cn
		if cur.is_class("VehicleWheel"):
			has_wheel = true
		if cur.is_class("VehicleSeat"):
			has_seat = true
		if cur.is_class("VehicleOpening"):
			has_opening = true
		if "part_type" in cur:
			var pt := str(cur.get("part_type")).to_lower()
			if pt.contains("wheel") or pt.contains("tyre") or pt.contains("tire"):
				has_wheel = true
			elif pt.contains("door") or pt.contains("hood") or pt.contains("trunk") or pt.contains("bumper") or pt.contains("fender") or pt.contains("lid") or pt.contains("plate"):
				has_ext_mount = true
			elif pt.contains("visor") or pt.contains("glove") or pt.contains("radio") or pt.contains("speedo") or pt.contains("mirror"):
				has_seat = true
		cur = cur.get_parent()

	# 1. Lights
	if mat_f in ["red_lamp_off.tres", "index.tres", "lamp.tres", "lamp_off.tres", "lamp_off2.tres", "redlamp.tres"] \
		or mi_l.contains("lamp") or mi_l.contains("headlight") or mi_l.contains("taillight") or mi_l.contains("blinker") or mi_l.contains("fenyszoro") \
		or (anc_names.contains("lamps") and not mi_l.contains("rim")) or mat_n.contains("lamp"):
		return "lights"

	# 2. Windows / Glass
	if _is_see_through_mat(orig_mat) or mat_p.contains("glass") or mat_p.contains("uveg") or mat_n.contains("glass") or mat_n.contains("uveg") \
		or mi_l.contains("glass") or mi_l.contains("window") or mi_l.contains("windshield") or mi_l.contains("uveg") or mi_l.contains("ablak") or mi_l.contains("szelvedo"):
		return "windows"

	# 3. Wheels (tires & rims)
	if has_wheel or mat_p.contains("tire") or mat_p.contains("tyre") or mat_p.contains("gumi") or mat_p.contains("rim") or mat_p.contains("felni") \
		or ((mi_l.contains("wheel") or mi_l.contains("tyre") or mi_l.contains("tire") or mi_l.contains("gumi") or mi_l.contains("felni")) and not mi_l.contains("steering")) \
		or (mi_l.contains("rim") and not anc_names.contains("lamps")):
		return "wheels"

	# 4. Interior (seats, dash, steering wheel, carpets, visors, gauges)
	if has_seat or anc_names.contains("seat") or anc_names.contains("steering") or anc_names.contains("visor") or anc_names.contains("glove") \
		or anc_names.contains("speedo") or anc_names.contains("radio") or anc_names.contains("pedal") \
		or mi_l.contains("interior") or mi_l.contains("belso") or mi_l.contains("seat") or mi_l.contains("ules") or mi_l.contains("dash") \
		or mi_l.contains("muszer") or mi_l.contains("kormany") or mi_l.contains("karpit") or mi_l.contains("huzat") or mi_l.contains("carpet") \
		or mi_l.contains("szonyeg") or mi_l.contains("gear") or mi_l.contains("shift") \
		or mat_p.contains("karpit") or mat_p.contains("huzat") or mat_p.contains("leather") or mat_p.contains("szivacs") \
		or mat_n.contains("interior") or mat_n.contains("belso") or mat_n.contains("seat") or mat_n.contains("ules"):
		return "interior"

	# 5. Panels (doors, hood, trunk, bumpers, fenders)
	if has_opening or has_ext_mount or mi_l.contains("door") or mi_l.contains("ajto") or mi_l.contains("hood") or mi_l.contains("motorhaz") \
		or mi_l.contains("trunk") or mi_l.contains("csomag") or mi_l.contains("bumper") or mi_l.contains("lokharito") \
		or mi_l.contains("fender") or mi_l.contains("sarvedo") or mi_l.contains("tailgate") or mi_l.contains("panel") \
		or anc_names.contains("door") or anc_names.contains("hood") or anc_names.contains("trunk") or anc_names.contains("bumper"):
		return "panels"

	# 6. Frame (chassis underbody, engine/exhaust, axles, metal/chrome/dark structural parts)
	if mi_l.contains("frame") or mi_l.contains("alvaz") or mi_l.contains("chassis") or mi_l.contains("engine") or mi_l.contains("motor") \
		or mi_l.contains("exhaust") or mi_l.contains("kipufogo") or mi_l.contains("axle") or mi_l.contains("tengely") \
		or mi_l.contains("coolant") or mi_l.contains("radiator") or mi_l.contains("lepcso") or mi_l.contains("padlo") \
		or anc_names.contains("engine") or anc_names.contains("coolant") or anc_names.contains("battery") \
		or mat_p.contains("metal") or mat_p.contains("fem") or mat_p.contains("krom") or mat_p.contains("chrome") or mat_p.contains("alvaz") \
		or mat_n.contains("dark") or mat_n.contains("metal") or mat_n.contains("frame"):
		return "frame"

	# 7. Body (main shell, roof, quarter panels)
	return "body"


func _tint_vehicle_material(orig: Material, col: Color, cat: String) -> Material:
	if orig == null:
		var sm_new := StandardMaterial3D.new()
		sm_new.albedo_color = col
		if cat == "windows":
			sm_new.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sm_new.albedo_color.a = clampf(col.a, 0.15, 0.90)
		return sm_new
	var mat_k := "%d|%s|%s" % [orig.get_instance_id(), cat, col.to_html(true)]
	if _garage_mat_cache.has(mat_k) and is_instance_valid(_garage_mat_cache[mat_k] as Object):
		return _garage_mat_cache[mat_k] as Material
	var dup := orig.duplicate() as Material
	if dup is ShaderMaterial:
		var sm := dup as ShaderMaterial
		var prev_v: Variant = sm.get_shader_parameter(&"albedo_color")
		var orig_a := (prev_v as Color).a if prev_v is Color else 1.0
		var use_a := clampf(col.a, 0.15, 0.92) if cat == "windows" else orig_a
		sm.set_shader_parameter(&"albedo_color", Color(col.r, col.g, col.b, use_a))
		if cat == "lights":
			for u: Variant in sm.shader.get_shader_uniform_list() if sm.shader != null else []:
				var un := str((u as Dictionary).get("name", ""))
				if un == "emission" or un == "emission_color":
					sm.set_shader_parameter(StringName(un), Color(col.r, col.g, col.b, 1.0))
	elif dup is BaseMaterial3D:
		var bm := dup as BaseMaterial3D
		var use_a := clampf(col.a, 0.15, 0.92) if cat == "windows" else bm.albedo_color.a
		bm.albedo_color = Color(col.r, col.g, col.b, use_a)
		if cat == "windows" and bm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if cat == "lights" and bm.emission_enabled:
			bm.emission = Color(col.r, col.g, col.b)
	_garage_mat_cache[mat_k] = dup
	return dup


func _is_inside_attached_prop(n: Node, veh: Node) -> bool:
	var cur := n
	while cur != null and cur != veh:
		if cur is RigidBody3D and cur != veh and cur.has_meta(&"attached_to"):
			return true
		cur = cur.get_parent()
	return false


func _apply_garage_colors_to_vehicle(veh: Node, colors: Dictionary) -> void:
	if not is_instance_valid(veh):
		return
	veh.set_meta(&"tldmm_garage_colors", colors.duplicate(true))
	for n in veh.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.has_meta(&"cond_preview") or _is_inside_attached_prop(mi, veh):
			continue
		for si: int in mi.mesh.get_surface_count():
			var ok_k := StringName("tldmm_gorig_%d" % si)
			if not mi.has_meta(ok_k):
				mi.set_meta(ok_k, mi.get_active_material(si))
			var orig: Material = mi.get_meta(ok_k) as Material
			var cat := _classify_car_surface(mi, si, orig, veh)
			if colors.has(cat) and colors[cat] is Color:
				mi.set_surface_override_material(si, _tint_vehicle_material(orig, colors[cat] as Color, cat))
			else:
				# Restore original override/surface cleanly when category is reset
				var ov := mi.get_surface_override_material(si)
				if orig == null:
					mi.set_surface_override_material(si, null)
				elif ov != orig:
					mi.set_surface_override_material(si, orig)
	if colors.has("lights") and colors["lights"] is Color:
		var lc := colors["lights"] as Color
		for sl_n in veh.find_children("*", "SpotLight3D", true, false):
			if not _is_inside_attached_prop(sl_n, veh):
				(sl_n as SpotLight3D).light_color = Color(lc.r, lc.g, lc.b)
	for m_v: Variant in veh.get("mounts") if "mounts" in veh and veh.get("mounts") is Array else []:
		if m_v is Node and is_instance_valid(m_v as Object):
			var mn := m_v as Node
			var pt := str(mn.get("part_type")).to_lower() if "part_type" in mn else ""
			if (pt.contains("wheel") or pt.contains("tyre")) and colors.has("wheels"):
				mn.set("part_color", colors["wheels"])
			elif (mn.is_class("VehicleOpening") or pt.contains("door") or pt.contains("hood") or pt.contains("trunk") or pt.contains("bumper")) and colors.has("panels"):
				mn.set("part_color", colors["panels"])


func _identify_vehicle_scene_and_label(veh: Node) -> Array:
	var sp := str(veh.scene_file_path)
	var lbl := str(veh.name)
	if "kind" in veh and str(veh.get("kind")) != "":
		var kd := str(veh.get("kind"))
		var cars_data_scr: Variant = load("res://addons/tld_items/tld_cars_data.gd")
		if cars_data_scr is Script and cars_data_scr.get("VEHICLES") is Dictionary:
			var vehs := cars_data_scr.get("VEHICLES") as Dictionary
			if vehs.has(kd) and vehs[kd] is Dictionary:
				sp = str((vehs[kd] as Dictionary).get("scene", sp))
				lbl = kd.replace("_full2", " b").trim_suffix("_full").trim_suffix("full").replace("_", " ").capitalize()
	if sp == "" and "car01" in str(veh.name).to_lower():
		sp = CAR01_STATIC_SCENE if not ResourceLoader.exists("res://addons/tld_items/car01_vehicle.tscn") else "res://addons/tld_items/car01_vehicle.tscn"
		lbl = "Car01"
	for entry: Dictionary in _garage_catalog:
		if str(entry.get("scene", "")) == sp and sp != "":
			lbl = str(entry.get("label", lbl))
			break
	return [sp, lbl]


func _garage_active_world_vehicle() -> Node:
	var p := _find_player()
	var dv := _driven_vehicle_of(p)
	if is_instance_valid(dv):
		return dv
	if is_instance_valid(_target):
		return _target
	var best: Node = null
	var best_d := 22.0
	if p != null:
		for v in get_tree().get_nodes_in_group(&"vehicle"):
			if is_instance_valid(v) and v is Node3D:
				var d := (v as Node3D).global_position.distance_to(p.global_position)
				if d < best_d:
					best_d = d
					best = v
	return best


func _capture_attached_items_of_vehicle(veh: Node) -> Array:
	var out: Array = []
	if not is_instance_valid(veh):
		return out
	for att in get_tree().get_nodes_in_group(&"tld_attachable"):
		if not is_instance_valid(att) or not bool(att.get("attached")):
			continue
		var prop := att.get_parent()
		if prop == null or not is_instance_valid(prop) or _attached_vehicle_of_prop(prop) != veh:
			continue
		var tgt_v: Variant = att.get("_target")
		if not (tgt_v is Node) or not is_instance_valid(tgt_v as Object):
			var mv: Variant = prop.get_meta(&"attached_to", null)
			tgt_v = mv if mv is Node else veh
		var tgt := tgt_v as Node
		var target_rel := "."
		if tgt != veh and veh.is_ancestor_of(tgt):
			target_rel = str(veh.get_path_to(tgt))

		var rec := {
			"target_rel": target_rel,
			"point": att.get("point") if att.get("point") is Vector3 else Vector3.ZERO,
			"local_basis": att.get("_local_basis") if att.get("_local_basis") is Basis else Basis.IDENTITY,
			"rigid": bool(att.get("rigid")),
			"sits": bool(att.get("sits")),
			"hang_at": att.get("hang_at") if att.get("hang_at") is Vector3 else Vector3.ZERO,
		}
		if _is_ev_battery(prop):
			rec["kind"] = "mod:ev_battery"
			rec["label"] = "Double EV Battery"
			rec["battery_charge"] = _get_battery_charge(prop)
		elif _is_ev_motor_part(prop):
			rec["kind"] = "mod:ev_motor"
			rec["label"] = "Electric Motor"
		elif prop.is_in_group(&"tldmm_solar_panel"):
			rec["kind"] = "mod:solar_panel"
			rec["label"] = "Solar Panel"
		elif prop.is_in_group(&"tldmm_nos_bottle"):
			rec["kind"] = "mod:nos_bottle"
			rec["label"] = "NOS Bottle"
			rec["liquid"] = (prop.get_meta(&"liquid", {}) as Dictionary).duplicate(true)
			rec["nos_dial"] = _get_nos_bottle_dial(prop)
		elif prop.is_in_group(&"tldmm_digital_dash"):
			rec["kind"] = "mod:digital_dash"
			rec["label"] = "Digital Dash"
			rec["dash_want_on"] = bool(prop.get_meta(&"tldmm_dash_want_on", true))
		elif prop.is_in_group(&"tldmm_mod_light"):
			rec["kind"] = "mod:light"
			rec["light_kind"] = str(prop.get_meta(&"tldmm_light_kind", "spot_light"))
			rec["label"] = str(prop.get_meta(&"display_name", "Light"))
			rec["light_want_on"] = bool(prop.get_meta(&"tldmm_light_want_on", false))
			rec["light_color"] = prop.get_meta(&"tldmm_light_color", Color.WHITE)
			rec["light_brightness"] = float(prop.get_meta(&"tldmm_light_brightness", 1.0))
		elif prop.is_in_group(&"tldmm_mod_safe"):
			rec["kind"] = "mod:safe"
			rec["safe_kind"] = str(prop.get_meta(&"tldmm_safe_kind", "safe_medium"))
			rec["label"] = str(prop.get_meta(&"display_name", "Safe"))
		elif prop.is_class("VehiclePart") or ("part_type" in prop and str(prop.get("part_type")) != ""):
			rec["kind"] = "vanilla:part"
			rec["part_type"] = str(prop.get("part_type"))
			rec["part_color"] = prop.get("part_color") if "part_color" in prop and prop.get("part_color") is Color else Color.WHITE
			rec["label"] = str(prop.get_meta(&"display_name", rec["part_type"]))
		else:
			rec["kind"] = "vanilla:scene"
			var sp := str(prop.scene_file_path)
			var lb := str(prop.get_meta(&"display_name", prop.name))
			if prop.has_meta(&"tld_made"):
				var tm: Variant = prop.get_meta(&"tld_made")
				if tm is Array and (tm as Array).size() >= 1:
					if sp == "":
						sp = str((tm as Array)[0])
					if (tm as Array).size() >= 2:
						lb = str((tm as Array)[1])
			rec["scene"] = sp
			rec["label"] = lb
			if prop.has_meta(&"liquid"):
				rec["liquid"] = (prop.get_meta(&"liquid", {}) as Dictionary).duplicate(true)
			if prop.has_meta(&"fl_on"):
				rec["fl_on"] = bool(prop.get_meta(&"fl_on"))
		out.append(rec)
	return out


func _garage_capture_vehicle_build(veh: Node, build_name: String, colors_override: Dictionary = {}) -> Dictionary:
	var id_info := _identify_vehicle_scene_and_label(veh)
	var sp := str(id_info[0])
	var m_lbl := str(id_info[1])
	var cols: Dictionary = colors_override.duplicate(true) if not colors_override.is_empty() else (veh.get_meta(&"tldmm_garage_colors", {}) as Dictionary).duplicate(true)
	var m_cur := _mult_of(veh) if veh.has_meta(META_MULT) else {}
	var gm_cur := _gear_mult_of(veh) if veh.has_meta(META_GEAR_MULT) else {}
	var tuning := {
		"mult": m_cur.duplicate(true),
		"gear_mult": gm_cur.duplicate(true),
		"gear_count": int(veh.get_meta(META_GEAR_COUNT, 0)),
		"custom_ratios": (veh.get_meta(META_CUSTOM_RATIOS, []) as Array).duplicate(true),
	}
	return {
		"name": build_name if build_name != "" else m_lbl,
		"model_label": m_lbl,
		"scene": sp,
		"colors": cols,
		"clean": _garage_clean_car or bool(veh.get_meta(&"tldmm_clean", false)),
		"tuning": tuning,
		"nos_dial": _get_vehicle_nos_dial(veh),
		"attached": _capture_attached_items_of_vehicle(veh),
		"saved_at": Time.get_unix_time_from_system(),
	}


func _instantiate_garage_preview_attachment(rec: Dictionary) -> Node3D:
	var k := str(rec.get("kind", ""))
	if k == "mod:nos_bottle":
		var lq: Variant = rec.get("liquid", {})
		var amt := float((lq as Dictionary).get("amount", NOS_BOTTLE_CAP)) if lq is Dictionary else NOS_BOTTLE_CAP
		var nb := _create_nos_bottle_node(amt, float(rec.get("nos_dial", 0.60)))
		return nb
	elif k == "mod:ev_battery":
		return _create_ev_battery_node(float(rec.get("battery_charge", 1.0)))
	elif k == "mod:ev_motor":
		return _create_ev_motor_node()
	elif k == "mod:solar_panel":
		return _create_solar_panel_node()
	elif k == "mod:digital_dash":
		return _create_digital_dash_node()
	elif k == "mod:light":
		var lk := str(rec.get("light_kind", "spot_light"))
		var ml := _create_mod_light_node(lk)
		if rec.get("light_color") is Color:
			ml.set_meta(&"tldmm_light_color", rec["light_color"])
		ml.set_meta(&"tldmm_light_brightness", float(rec.get("light_brightness", 1.0)))
		ml.set_meta(&"tldmm_light_want_on", bool(rec.get("light_want_on", false)))
		_refresh_mod_light(ml)
		return ml
	elif k == "mod:safe":
		return _create_mod_safe_node(str(rec.get("safe_kind", "safe_medium")))
	elif k == "vanilla:part":
		var ps_path := "res://addons/tld_items/car01_part.tscn"
		if ResourceLoader.exists(ps_path):
			var pn := (load(ps_path) as PackedScene).instantiate() as Node3D
			if pn.has_method("setup"):
				pn.call("setup", {"type": str(rec.get("part_type", "")), "color": rec.get("part_color", Color.WHITE)})
			return pn
	else:
		var sp := str(rec.get("scene", ""))
		if sp != "" and ResourceLoader.exists(sp):
			var res: Variant = load(sp)
			if res is PackedScene:
				return (res as PackedScene).instantiate() as Node3D
	return null


func _garage_import_world_car() -> void:
	var v := _garage_active_world_vehicle()
	if v == null:
		_toast("Drive or stand near a vehicle in-world first!")
		return
	var captured := _garage_capture_vehicle_build(v, "")
	_garage_sel_slot_id = ""
	_garage_linked_veh_id = v.get_instance_id()
	_garage_colors = (captured.get("colors", {}) as Dictionary).duplicate(true)
	_garage_clean_car = bool(captured.get("clean", false))
	_garage_preview_attached = (captured.get("attached", []) as Array).duplicate(true)
	_garage_saved_tuning = (captured.get("tuning", {}) as Dictionary).duplicate(true)
	_garage_saved_nos_dial = float(captured.get("nos_dial", 0.60))
	var sp := str(captured.get("scene", ""))
	var lbl := str(captured.get("model_label", "Vehicle"))
	if is_instance_valid(_garage_save_name) and _garage_save_name.text.strip_edges() == "":
		_garage_save_name.text = lbl + " Custom"
	_sync_garage_color_controls()
	_garage_show_preview_entry({"label": lbl, "scene": sp, "what": load(sp) if sp != "" and ResourceLoader.exists(sp) else null})
	_toast("Imported %s (%d attached items)" % [lbl, _garage_preview_attached.size()])


func _clean_cond_node_wear(cn: Node) -> void:
	if not is_instance_valid(cn):
		return
	if cn.has_method(&"condition_state") and cn.has_method(&"set_condition"):
		var st_v: Variant = cn.call(&"condition_state")
		if st_v is Dictionary:
			var st := st_v as Dictionary
			for pkey: Variant in st:
				var arr_v: Variant = st[pkey]
				var n_slots := 1
				if arr_v is PackedInt32Array:
					n_slots = maxi((arr_v as PackedInt32Array).size(), 1)
				elif arr_v is Array:
					n_slots = maxi((arr_v as Array).size(), 1)
				var zeros := PackedInt32Array()
				zeros.resize(n_slots)
				zeros.fill(0)
				cn.call(&"set_condition", str(pkey), zeros)
	if "wear" in cn:
		cn.set(&"wear", 0)
	if "rub_progress" in cn:
		var rp: Variant = cn.get(&"rub_progress")
		if rp is Dictionary:
			(rp as Dictionary).clear()


func _clean_vehicle_rust_and_dirt(veh: Node) -> void:
	if not is_instance_valid(veh):
		return
	veh.set_meta(&"tldmm_clean", true)
	# Strip temporary cleaning preview overlays and Garage color overrides before restoring clean materials
	for n in veh.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.has_meta(&"cond_preview"):
			mi.queue_free()
			continue
		if mi.mesh == null or _is_inside_attached_prop(mi, veh):
			continue
		for si: int in mi.mesh.get_surface_count():
			var ok_k := StringName("tldmm_gorig_%d" % si)
			if mi.has_meta(ok_k):
				mi.set_surface_override_material(si, mi.get_meta(ok_k) as Material)
				mi.remove_meta(ok_k)
	# Clean condition_state() across the vehicle and any mounted parts / sub-components
	_clean_cond_node_wear(veh)
	for ch in veh.find_children("*", "Node", true, false):
		if _is_inside_attached_prop(ch, veh):
			continue
		if ch.has_method(&"condition_state") and ch.has_method(&"set_condition"):
			_clean_cond_node_wear(ch)
	for m_v: Variant in veh.get("mounts") if "mounts" in veh and veh.get("mounts") is Array else []:
		if m_v is Node and is_instance_valid(m_v as Object):
			_clean_cond_node_wear(m_v as Node)
	# Zero any dirt/dust/rust shader uniforms on per-instance ShaderMaterials
	for n in veh.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.has_meta(&"cond_preview") or _is_inside_attached_prop(mi, veh):
			continue
		for si: int in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(si)
			if mat is ShaderMaterial and mat.resource_path == "":
				var sm := mat as ShaderMaterial
				if sm.shader != null:
					for u: Variant in sm.shader.get_shader_uniform_list():
						var un := str((u as Dictionary).get("name", ""))
						if un in ["dirt", "dust", "rust", "mud", "grime", "wear", "dirt_amount", "rust_amount", "wear_amount", "dust_amount"]:
							sm.set_shader_parameter(StringName(un), 0.0)


func _garage_clean_current_car() -> void:
	_garage_clean_car = true
	if is_instance_valid(_garage_holder):
		for ch in _garage_holder.get_children():
			if is_instance_valid(ch) and not ch.is_queued_for_deletion():
				_clean_vehicle_rust_and_dirt(ch)
				if not _garage_colors.is_empty():
					_apply_garage_colors_to_vehicle(ch, _garage_colors)
	var v := _garage_active_world_vehicle()
	if v != null:
		var prev_cols: Dictionary = (v.get_meta(&"tldmm_garage_colors", {}) as Dictionary).duplicate(true)
		_clean_vehicle_rust_and_dirt(v)
		if not prev_cols.is_empty():
			_apply_garage_colors_to_vehicle(v, prev_cols)
	if is_instance_valid(_garage_status_lbl):
		var att_n := _garage_preview_attached.size()
		var base_s := "Saved Build" if _garage_sel_slot_id != "" else ("Linked World Car" if _garage_linked_veh_id != 0 else "Stock Catalog")
		_garage_status_lbl.text = "%s  ·  Clean%s" % [base_s, ("  ·  %d attached item(s)" % att_n) if att_n > 0 else ""]
	if v != null:
		_toast("Cleaned %s — all rust & dirt removed!" % str(v.name))
	else:
		_toast("Cleaned Garage car preview (and will spawn clean)!")


func _garage_apply_to_world_car() -> void:
	var v := _garage_active_world_vehicle()
	if v == null:
		_toast("Drive or stand near a vehicle in-world to apply colors!")
		return
	if _garage_clean_car:
		_clean_vehicle_rust_and_dirt(v)
	_apply_garage_colors_to_vehicle(v, _garage_colors)
	_toast("Applied Garage colors to %s!" % str(v.name))


func _garage_save_current_build(from_world_car: bool) -> void:
	var bname := _garage_save_name.text.strip_edges() if is_instance_valid(_garage_save_name) else ""
	var data: Dictionary = {}
	if from_world_car:
		var v := _garage_active_world_vehicle()
		if v == null:
			_toast("No active vehicle in world to save!")
			return
		data = _garage_capture_vehicle_build(v, bname, _garage_colors if not _garage_colors.is_empty() else {})
	else:
		var lv := instance_from_id(_garage_linked_veh_id) if _garage_linked_veh_id != 0 else null
		if lv is Node and is_instance_valid(lv as Object):
			data = _garage_capture_vehicle_build(lv as Node, bname, _garage_colors)
		else:
			if _garage_sel_entry.is_empty():
				_toast("Pick a vehicle or import a car first!")
				return
			var mlbl := str(_garage_sel_entry.get("label", "Vehicle"))
			data = {
				"name": bname if bname != "" else mlbl,
				"model_label": mlbl,
				"scene": str(_garage_sel_entry.get("scene", "")),
				"colors": _garage_colors.duplicate(true),
				"clean": _garage_clean_car,
				"tuning": _garage_saved_tuning.duplicate(true),
				"nos_dial": _garage_saved_nos_dial,
				"attached": _garage_preview_attached.duplicate(true),
				"saved_at": Time.get_unix_time_from_system(),
			}
	var slot_id := "slot_%d" % Time.get_ticks_usec()
	_garage_builds.append({"id": slot_id, "build": data})
	_save_garage_builds()
	_garage_sel_slot_id = slot_id
	_garage_rebuild_slots_ui()
	_toast("Saved '%s' (%d attached items) to Garage!" % [str(data.get("name", "Build")), (data.get("attached", []) as Array).size()])


func _load_garage_builds() -> void:
	_garage_builds.clear()
	var cfg := ConfigFile.new()
	if cfg.load(GARAGE_PATH) != OK:
		return
	for sec: String in cfg.get_sections():
		var bv: Variant = cfg.get_value(sec, "build", {})
		if bv is Dictionary and not (bv as Dictionary).is_empty():
			_garage_builds.append({"id": sec, "build": bv as Dictionary})


func _save_garage_builds() -> void:
	DirAccess.make_dir_recursive_absolute("user://mods")
	var cfg := ConfigFile.new()
	for row: Dictionary in _garage_builds:
		cfg.set_value(str(row.get("id", "slot")), "build", row.get("build", {}))
	cfg.save(GARAGE_PATH)


func _garage_rebuild_slots_ui() -> void:
	if not is_instance_valid(_garage_slots_vbox):
		return
	for c in _garage_slots_vbox.get_children():
		c.queue_free()
	if _garage_builds.is_empty():
		var empty_l := Label.new()
		empty_l.text = "No saved cars yet.\nPick a car or click 'Import Driven/Near', customize colors, and press Save Build!"
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_l.modulate = Color(1, 1, 1, 0.58)
		empty_l.add_theme_font_size_override("font_size", 11)
		_garage_slots_vbox.add_child(empty_l)
		return
	for row: Dictionary in _garage_builds:
		var sid := str(row.get("id", ""))
		var b: Dictionary = row.get("build", {}) as Dictionary
		var card := PanelContainer.new()
		var is_sel := (sid == _garage_sel_slot_id)
		card.add_theme_stylebox_override("panel",
			_flat(Color(0.11, 0.12, 0.15) if not is_sel else Color(0.12, 0.14, 0.18).lerp(_accent, 0.18),
				_accent if is_sel else Color(1, 1, 1, 0.12), 6, 1, 6))
		_garage_slots_vbox.add_child(card)
		var vc := VBoxContainer.new()
		vc.add_theme_constant_override("separation", 3)
		card.add_child(vc)
		var att_c := (b.get("attached", []) as Array).size()
		var title_l := Label.new()
		title_l.text = "%s (%s)%s" % [str(b.get("name", "Saved Car")), str(b.get("model_label", "?")), (" · %d att." % att_c) if att_c > 0 else ""]
		title_l.add_theme_font_size_override("font_size", 12)
		vc.add_child(title_l)

		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 4)
		vc.add_child(brow)
		var pv := Button.new()
		pv.text = "Load/Preview"
		pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pv.add_theme_font_size_override("font_size", 11)
		pv.pressed.connect(func() -> void: _garage_select_saved_slot(sid))
		brow.add_child(pv)

		var sp := Button.new()
		sp.text = "Spawn"
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.add_theme_font_size_override("font_size", 11)
		sp.pressed.connect(func() -> void:
			_garage_select_saved_slot(sid)
			_garage_spawn_current_build())
		brow.add_child(sp)

		var dl := Button.new()
		dl.text = "X"
		dl.add_theme_font_size_override("font_size", 11)
		dl.pressed.connect(func() -> void:
			for k: int in range(_garage_builds.size() - 1, -1, -1):
				if str(_garage_builds[k].get("id", "")) == sid:
					_garage_builds.remove_at(k)
			if _garage_sel_slot_id == sid:
				_garage_sel_slot_id = ""
			_save_garage_builds()
			_garage_rebuild_slots_ui())
		brow.add_child(dl)


func _garage_select_saved_slot(sid: String) -> void:
	for row: Dictionary in _garage_builds:
		if str(row.get("id", "")) == sid:
			var b: Dictionary = row.get("build", {}) as Dictionary
			_garage_sel_slot_id = sid
			_garage_linked_veh_id = 0
			_garage_colors = (b.get("colors", {}) as Dictionary).duplicate(true)
			_garage_clean_car = bool(b.get("clean", false))
			_garage_preview_attached = (b.get("attached", []) as Array).duplicate(true)
			_garage_saved_tuning = (b.get("tuning", {}) as Dictionary).duplicate(true)
			_garage_saved_nos_dial = float(b.get("nos_dial", 0.60))
			if is_instance_valid(_garage_save_name):
				_garage_save_name.text = str(b.get("name", ""))
			_sync_garage_color_controls()
			_garage_rebuild_slots_ui()
			var sp := str(b.get("scene", ""))
			var ml := str(b.get("model_label", "Vehicle"))
			_garage_show_preview_entry({"label": ml, "scene": sp, "what": load(sp) if sp != "" and ResourceLoader.exists(sp) else null})
			return


func _garage_spawn_current_build() -> void:
	if not _in_world():
		_toast("Start or load a game world first!")
		return
	if _garage_sel_entry.is_empty():
		_toast("Select a car or saved build first!")
		return
	var t := _tools()
	if t == null or not t.has_method("spawn_thing"):
		_toast("Spawning is unavailable right now")
		return
	var w: Variant = _garage_sel_entry.get("what")
	if w == null:
		var sp := str(_garage_sel_entry.get("scene", ""))
		if sp != "" and ResourceLoader.exists(sp):
			w = load(sp)
	if w == null:
		_toast("Could not load vehicle scene")
		return
	var spawned: Variant = t.call("spawn_thing", w)
	if not (spawned is Node) or not is_instance_valid(spawned as Object):
		_toast("Failed to spawn vehicle")
		return
	var new_v := spawned as Node
	var cols_copy := _garage_colors.duplicate(true)
	var clean_copy := _garage_clean_car
	var att_copy := _garage_preview_attached.duplicate(true)
	var tune_copy := _garage_saved_tuning.duplicate(true)
	var dial_copy := _garage_saved_nos_dial
	_garage_apply_spawned_build(new_v, cols_copy, tune_copy, dial_copy, att_copy, clean_copy)
	_target = new_v
	_toast("Spawned %s with %d attached item(s)!" % [str(_garage_sel_entry.get("label", "Vehicle")), att_copy.size()])


func _garage_apply_spawned_build(new_v: Node, cols: Dictionary, tune: Dictionary, nos_dial: float, attached_list: Array, clean_car: bool = false) -> void:
	if not is_instance_valid(new_v):
		return
	if clean_car:
		_clean_vehicle_rust_and_dirt(new_v)
	_apply_garage_colors_to_vehicle(new_v, cols)
	var _finish_visual := func() -> void:
		if is_instance_valid(new_v):
			if clean_car:
				_clean_vehicle_rust_and_dirt(new_v)
			_apply_garage_colors_to_vehicle(new_v, cols)
	_finish_visual.call_deferred()
	if not tune.is_empty():
		_base_of(new_v)
		if tune.get("mult") is Dictionary and not (tune["mult"] as Dictionary).is_empty():
			new_v.set_meta(META_MULT, (tune["mult"] as Dictionary).duplicate(true))
		if tune.get("gear_mult") is Dictionary and not (tune["gear_mult"] as Dictionary).is_empty():
			new_v.set_meta(META_GEAR_MULT, (tune["gear_mult"] as Dictionary).duplicate(true))
		var gc := int(tune.get("gear_count", 0))
		if gc > 0:
			_set_vehicle_gear_count(new_v, gc)
		if tune.get("custom_ratios") is Array and not (tune["custom_ratios"] as Array).is_empty():
			new_v.set_meta(META_CUSTOM_RATIOS, (tune["custom_ratios"] as Array).duplicate(true))
		_apply_tuning(new_v)
	var t := _tools()
	var scene := get_tree().current_scene
	if scene == null or t == null or not t.has_method("spawn_thing"):
		return
	for item_v: Variant in attached_list:
		if not (item_v is Dictionary):
			continue
		var rec := item_v as Dictionary
		var p: Node3D = null
		var kind := str(rec.get("kind", ""))
		if kind == "mod:nos_bottle":
			var lq: Variant = rec.get("liquid", {})
			var amt := float((lq as Dictionary).get("amount", NOS_BOTTLE_CAP)) if lq is Dictionary else NOS_BOTTLE_CAP
			p = t.call("spawn_thing", Callable(self, "_create_nos_bottle_node").bind(amt, float(rec.get("nos_dial", nos_dial)))) as Node3D
		elif kind == "mod:digital_dash":
			p = t.call("spawn_thing", Callable(self, "_create_digital_dash_node")) as Node3D
			if is_instance_valid(p):
				p.set_meta(&"tldmm_dash_want_on", bool(rec.get("dash_want_on", true)))
				_refresh_digital_dash(p)
		elif kind == "mod:light":
			var lk := str(rec.get("light_kind", "spot_light"))
			p = t.call("spawn_thing", Callable(self, "_create_mod_light_node").bind(lk)) as Node3D
			if is_instance_valid(p):
				if rec.get("light_color") is Color:
					p.set_meta(&"tldmm_light_color", rec["light_color"])
				p.set_meta(&"tldmm_light_brightness", float(rec.get("light_brightness", 1.0)))
				p.set_meta(&"tldmm_light_want_on", bool(rec.get("light_want_on", false)))
				_refresh_mod_light(p)
		elif kind == "mod:safe":
			p = t.call("spawn_thing", Callable(self, "_create_mod_safe_node").bind(str(rec.get("safe_kind", "safe_medium")))) as Node3D
		elif kind == "vanilla:part":
			var pt_type := str(rec.get("part_type", ""))
			if pt_type != "":
				p = t.call("spawn_thing", {"scene": "res://addons/tld_items/car01_part.tscn", "data": {"type": pt_type, "color": rec.get("part_color", Color.WHITE)}}) as Node3D
		else:
			var sp := str(rec.get("scene", ""))
			var lbl := str(rec.get("label", ""))
			var matched_what: Variant = null
			for s_e: Dictionary in _all:
				var sw: Variant = s_e.get("what")
				if sp != "" and sw is PackedScene and (sw as PackedScene).resource_path == sp:
					matched_what = sw
					break
				if sp != "" and sw is Dictionary and str((sw as Dictionary).get("scene", "")) == sp:
					matched_what = sw
					break
				if lbl != "" and str(s_e.get("label", "")) == lbl:
					matched_what = sw
					break
			if matched_what != null:
				p = t.call("spawn_thing", matched_what) as Node3D
			elif sp != "" and ResourceLoader.exists(sp):
				var res: Variant = load(sp)
				if res is PackedScene:
					var tmp_test := (res as PackedScene).instantiate()
					var is_rb := tmp_test is RigidBody3D
					tmp_test.free()
					if is_rb:
						p = t.call("spawn_thing", res) as Node3D
					else:
						var maker := load("res://addons/tld_items/tld_start_items.gd") as GDScript
						if maker:
							var raw := (res as PackedScene).instantiate() as Node3D
							scene.add_child(raw)
							var mp: Variant = maker.call("make_prop", scene, raw, lbl if lbl != "" else "GarageItem")
							if mp is Node3D:
								p = mp as Node3D
		if not is_instance_valid(p):
			continue
		if rec.has("liquid") and rec["liquid"] is Dictionary:
			var lqd := (rec["liquid"] as Dictionary).duplicate(true)
			p.set_meta(&"liquid", lqd)
			_sync_spawned_liquid_deferred.call_deferred(p, lqd)
		if rec.has("fl_on"):
			p.set_meta(&"fl_on", bool(rec["fl_on"]))
			var flw := p.get_node_or_null(^"FlashlightWorks")
			if flw and flw.has_method("_set_on"):
				flw.call("_set_on", bool(rec["fl_on"]))
		var att := p.get_node_or_null(^"Attachable")
		if att == null:
			if _attach_script_cache == null and ResourceLoader.exists(ATTACHABLE_SCRIPT):
				_attach_script_cache = load(ATTACHABLE_SCRIPT) as GDScript
			if _attach_script_cache != null:
				att = _attach_script_cache.new()
				p.add_child(att)
		if att != null:
			att.set("rigid", bool(rec.get("rigid", true)))
			att.set("sits", bool(rec.get("sits", false)))
			att.set("hang_at", rec.get("hang_at", Vector3.ZERO))
			var rel_p := str(rec.get("target_rel", "."))
			var tgt_n: Node3D = new_v.get_node_or_null(NodePath(rel_p)) as Node3D if rel_p != "." and rel_p != "" else new_v as Node3D
			if tgt_n == null or not is_instance_valid(tgt_n):
				tgt_n = new_v as Node3D
			var pt_v: Variant = rec.get("point", Vector3.ZERO)
			var lb_v: Variant = rec.get("local_basis", Basis.IDENTITY)
			var pt: Vector3 = pt_v as Vector3 if pt_v is Vector3 else Vector3.ZERO
			var lb: Basis = lb_v as Basis if lb_v is Basis else Basis.IDENTITY
			var tpath := str(scene.get_path_to(tgt_n))
			att.call("_attach", tpath, pt, tgt_n.global_basis.orthonormalized() * lb)
			att.set("_local_basis", lb)
	_sync_attached_bodies(true)
	_set_vehicle_nos_dial(new_v, nos_dial)


# ==================================================================
# MODDED ITEMS: 4 ATTACHABLE ARMORED SAFES WITH INTERIOR PHYSLOCK
# ==================================================================

func _make_mod_safe_icon_tex(kind: String) -> Texture2D:
	if _safe_icon_cache.has(kind):
		return _safe_icon_cache[kind] as Texture2D
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var sdef: Array = MOD_SAFE_DEFS.get(kind, MOD_SAFE_DEFS["safe_medium"]) as Array
	var base_c := (sdef[4] as Color).lightened(0.08)
	var x0 := 18
	var x1 := 46
	var y0 := 18
	var y1 := 46
	if kind == "safe_medium":
		x0 = 14; x1 = 50; y0 = 14; y1 = 50
	elif kind == "safe_large":
		x0 = 7; x1 = 57; y0 = 19; y1 = 47
	elif kind == "safe_huge":
		x0 = 5; x1 = 59; y0 = 15; y1 = 51
	for y in range(y0, y1):
		for x in range(x0, x1):
			var border := (x <= x0 + 2 or x >= x1 - 3 or y <= y0 + 2 or y >= y1 - 3)
			var inner_rim := (x == x0 + 5 or x == x1 - 6 or y == y0 + 5 or y == y1 - 6) and (x >= x0 + 5 and x <= x1 - 6 and y >= y0 + 5 and y <= y1 - 6)
			var col := base_c.darkened(0.35) if border else (base_c.darkened(0.18) if inner_rim else base_c)
			var cx := (x0 + x1) / 2 + 4
			var cy := (y0 + y1) / 2
			if Vector2(x - cx, y - cy).length() <= 5.5:
				col = Color("#D6DCE6")
			elif x <= x0 + 4 and (y in [y0 + 7, y0 + 8, y1 - 8, y1 - 9]):
				col = Color("#C99E38")
			img.set_pixel(x, y, col)
	var tex := ImageTexture.create_from_image(img)
	_safe_icon_cache[kind] = tex
	return tex


func _create_mod_safe_node(kind: String = "safe_medium") -> RigidBody3D:
	if not MOD_SAFE_DEFS.has(kind):
		kind = "safe_medium"
	var sdef: Array = MOD_SAFE_DEFS[kind] as Array
	var label_name := str(sdef[0])
	var sz := sdef[1] as Vector3
	var wt := float(sdef[2])
	var mass_kg := float(sdef[3])
	var body_col := sdef[4] as Color

	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var p_layer: int = (int(lay_scr.get("PROPS")) | int(lay_scr.get("INTERACT"))) if lay_scr else (2 | 8)
	var p_mask: int = (int(lay_scr.get("WORLD")) | int(lay_scr.get("PROPS")) | int(lay_scr.get("CHARACTERS")) | int(lay_scr.get("VEHICLES"))) if lay_scr else (1 | 2 | 4 | 16)

	var W := sz.x
	var H := sz.y
	var D := sz.z
	# Use thick armored wall dimensions (>= 4.6-5.6 cm) for both visuals & physics so carried/dropped items never tunnel through walls/back or car floors
	var w_eff := clampf(wt + 0.020, 0.046, 0.056)
	var inner_w := maxf(W - 2.0 * w_eff, 0.10)
	var inner_h := maxf(H - 2.0 * w_eff, 0.10)
	var inner_d := maxf(D - 2.0 * w_eff, 0.10)
	var inner_box := AABB(
		Vector3(-inner_w * 0.5 + 0.006, -inner_h * 0.5 + 0.006, -D * 0.5 + w_eff + 0.006),
		Vector3(maxf(inner_w - 0.012, 0.06), maxf(inner_h - 0.012, 0.06), maxf(inner_d - 0.012, 0.06)))

	var body := RigidBody3D.new()
	body.name = "ModSafe_%s_%d" % [kind, Time.get_ticks_usec()]
	body.mass = mass_kg
	body.continuous_cd = true
	body.collision_layer = p_layer
	body.collision_mask = p_mask
	body.set_meta(&"loose_layers", [p_layer, p_mask])
	body.set_meta(&"tld_made", ["mod://" + kind, label_name])
	body.set_meta(&"display_name", label_name)
	body.set_meta(&"tldmm_safe_kind", kind)
	body.set_meta(&"tldmm_safe_box", inner_box)
	body.add_to_group(&"tldmm_mod_safe")

	var m_steel := StandardMaterial3D.new()
	m_steel.albedo_color = body_col
	m_steel.metallic = 0.65
	m_steel.roughness = 0.36

	var m_trim := StandardMaterial3D.new()
	m_trim.albedo_color = body_col.darkened(0.32)
	m_trim.metallic = 0.72
	m_trim.roughness = 0.42

	var m_liner := StandardMaterial3D.new()
	m_liner.albedo_color = Color("#1A1E24")
	m_liner.roughness = 0.75
	m_liner.metallic = 0.15

	var m_chrome := StandardMaterial3D.new()
	m_chrome.albedo_color = Color("#D6DCE6")
	m_chrome.metallic = 0.90
	m_chrome.roughness = 0.18

	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color("#C99E38")
	m_brass.metallic = 0.85
	m_brass.roughness = 0.25

	# 5 solid armored walls (floor, ceiling, left, right, back) with physics shapes + meshes
	var walls: Array[Array] = [
		[Vector3(W, w_eff, D), Vector3(0.0, -H * 0.5 + w_eff * 0.5, 0.0), m_steel],
		[Vector3(W, w_eff, D), Vector3(0.0, H * 0.5 - w_eff * 0.5, 0.0), m_steel],
		[Vector3(w_eff, inner_h, D), Vector3(-W * 0.5 + w_eff * 0.5, 0.0, 0.0), m_steel],
		[Vector3(w_eff, inner_h, D), Vector3(W * 0.5 - w_eff * 0.5, 0.0, 0.0), m_steel],
		[Vector3(inner_w, inner_h, w_eff), Vector3(0.0, 0.0, D * 0.5 - w_eff * 0.5), m_steel],
	]
	for w_def: Array in walls:
		var wsz := w_def[0] as Vector3
		var wpos := w_def[1] as Vector3
		var wmat := w_def[2] as Material
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = wsz
		cs.shape = bs
		cs.position = wpos
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = wsz
		mi.mesh = bm
		mi.material_override = wmat
		mi.position = wpos
		body.add_child(mi)

	# Dark interior felt/liner pad inside the safe bottom
	var pad := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(inner_w - 0.008, 0.008, inner_d - 0.008)
	pad.mesh = pm
	pad.material_override = m_liner
	pad.position = Vector3(0.0, -H * 0.5 + w_eff + 0.004, 0.0)
	body.add_child(pad)

	# Hinged Steel Vault Door on -Z face (left side-hinge pivot "SafeDoorRot" so tld_lid treats it as a horizontal door!)
	var hinge_x := -W * 0.5 + w_eff
	var door_z := -D * 0.5 + w_eff * 0.5
	var door_rot := Node3D.new()
	door_rot.name = "SafeDoorRot"
	door_rot.position = Vector3(hinge_x, 0.0, door_z)
	body.add_child(door_rot)

	var door_slab := MeshInstance3D.new()
	var dsm := BoxMesh.new()
	dsm.size = Vector3(inner_w, inner_h, w_eff)
	door_slab.mesh = dsm
	door_slab.material_override = m_trim
	door_slab.position = Vector3(inner_w * 0.5, 0.0, 0.0)
	door_rot.add_child(door_slab)

	# Vault wheel handle + dial on front of door
	var dial_x := inner_w * 0.68
	var dial := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = clampf(minf(inner_w, inner_h) * 0.14, 0.018, 0.048)
	dm.bottom_radius = dm.top_radius
	dm.height = 0.016
	dial.mesh = dm
	dial.material_override = m_chrome
	dial.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	dial.position = Vector3(dial_x, clampf(inner_h * 0.16, 0.02, 0.07), -w_eff * 0.5 - 0.007)
	door_rot.add_child(dial)

	var wheel_hub := MeshInstance3D.new()
	var whm := CylinderMesh.new()
	whm.top_radius = dm.top_radius * 0.7
	whm.bottom_radius = dm.top_radius * 0.7
	whm.height = 0.024
	wheel_hub.mesh = whm
	wheel_hub.material_override = m_chrome
	wheel_hub.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	wheel_hub.position = Vector3(dial_x, -clampf(inner_h * 0.14, 0.02, 0.06), -w_eff * 0.5 - 0.012)
	door_rot.add_child(wheel_hub)

	var spoke_len := dm.top_radius * 2.6
	for ang_d: float in [0.0, 60.0, 120.0]:
		var spk := MeshInstance3D.new()
		var spkm := BoxMesh.new()
		spkm.size = Vector3(spoke_len, 0.007, 0.007)
		spk.mesh = spkm
		spk.material_override = m_chrome
		spk.rotation_degrees = Vector3(0.0, 0.0, ang_d)
		spk.position = Vector3(dial_x, wheel_hub.position.y, -w_eff * 0.5 - 0.021)
		door_rot.add_child(spk)

	for hy_k: float in [-0.30, 0.30]:
		var hng := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.009
		hm.bottom_radius = 0.009
		hm.height = clampf(inner_h * 0.18, 0.03, 0.08)
		hng.mesh = hm
		hng.material_override = m_brass
		hng.position = Vector3(0.0, inner_h * hy_k, -w_eff * 0.5 - 0.005)
		door_rot.add_child(hng)

	# Door CollisionShape3D tagged with &"lid" so tld_lid.gd opens/closes physics shape smoothly
	var door_cs := CollisionShape3D.new()
	door_cs.name = "SafeDoorCol"
	var door_bs := BoxShape3D.new()
	door_bs.size = Vector3(inner_w, inner_h, w_eff)
	door_cs.shape = door_bs
	door_cs.position = Vector3(0.0, 0.0, door_z)
	door_cs.set_meta(&"lid", "SafeDoorRot")
	body.add_child(door_cs)

	var att_scr: Variant = load(ATTACHABLE_SCRIPT)
	if att_scr is Script:
		var att: Node = (att_scr as Script).new() as Node
		if att != null:
			att.set("rigid", true)
			att.set("sits", false)
			body.add_child(att)

	var lid_scr: Variant = load("res://addons/tld_items/tld_lid.gd")
	if lid_scr is Script:
		var lid_n := Node3D.new()
		lid_n.name = "SafeLid"
		lid_n.set_script(lid_scr)
		body.add_child(lid_n)
		lid_n.call("setup", body, "SafeDoorRot")
		lid_n.set("_axis", Vector3.UP)

	return body


func _safe_park_item(safe: RigidBody3D, item: RigidBody3D, veh: Node = null) -> void:
	if not is_instance_valid(safe) or not is_instance_valid(item):
		return
	var sid := safe.get_instance_id()
	var iid := item.get_instance_id()
	if not _safe_riding.has(sid):
		_safe_riding[sid] = {}
	var map := _safe_riding[sid] as Dictionary
	var rel_xf := safe.global_transform.affine_inverse() * item.global_transform
	if not item.has_meta(&"tldmm_safe_interp"):
		item.set_meta(&"tldmm_safe_interp", int(item.physics_interpolation_mode))
	item.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	item.freeze = true
	item.set_meta(&"carry_frozen", true)
	item.set_meta(&"parked_in", safe)
	item.set_meta(&"tldmm_in_safe", sid)
	item.add_collision_exception_with(safe)
	if is_instance_valid(veh) and veh is PhysicsBody3D:
		item.add_collision_exception_with(veh as PhysicsBody3D)
		item.set_meta(&"tldmm_safe_veh", veh.get_instance_id())
	map[iid] = [item, rel_xf]


func _safe_unpark_item(safe: Node, item: RigidBody3D) -> void:
	var sid := safe.get_instance_id() if is_instance_valid(safe) else 0
	var iid := item.get_instance_id() if is_instance_valid(item) else 0
	if sid != 0 and _safe_riding.has(sid):
		(_safe_riding[sid] as Dictionary).erase(iid)
	if not is_instance_valid(item):
		return
	item.remove_meta(&"tldmm_in_safe")
	item.remove_meta(&"parked_in")
	item.remove_meta(&"carry_frozen")
	if is_instance_valid(safe) and safe is PhysicsBody3D:
		item.remove_collision_exception_with(safe as PhysicsBody3D)
	if item.has_meta(&"tldmm_safe_veh"):
		var vo := instance_from_id(int(item.get_meta(&"tldmm_safe_veh")))
		item.remove_meta(&"tldmm_safe_veh")
		if is_instance_valid(vo) and vo is PhysicsBody3D:
			item.remove_collision_exception_with(vo as PhysicsBody3D)
	if item.has_meta(&"tldmm_safe_interp"):
		var pm := int(item.get_meta(&"tldmm_safe_interp"))
		item.remove_meta(&"tldmm_safe_interp")
		if not item.has_meta(&"carried_by"):
			item.physics_interpolation_mode = pm as Node.PhysicsInterpolationMode
			item.reset_physics_interpolation()
	if not item.has_meta(&"carried_by") and not item.has_meta(&"grabbed_by") and not item.has_meta(&"attached_to") and not bool(item.get_meta(&"carried_fixed", false)):
		item.freeze = false
		item.sleeping = false


func _sync_safe_cargo(interpolated: bool) -> void:
	var safes_by_id := {}
	for s_v in get_tree().get_nodes_in_group(&"tldmm_mod_safe"):
		if is_instance_valid(s_v) and s_v is RigidBody3D:
			safes_by_id[(s_v as Node).get_instance_id()] = s_v

	for sid_v: Variant in _safe_riding.keys():
		var sid := int(sid_v)
		var map := _safe_riding[sid_v] as Dictionary
		var s_obj: Variant = safes_by_id.get(sid)
		if s_obj == null or not is_instance_valid(s_obj as Object) or not (s_obj as Node).is_inside_tree():
			for iid_v: Variant in map.keys():
				var row := map[iid_v] as Array
				if is_instance_valid(row[0] as Object) and row[0] is RigidBody3D:
					_safe_unpark_item(null, row[0] as RigidBody3D)
			_safe_riding.erase(sid_v)
			continue
		var safe := s_obj as RigidBody3D
		var safe_xf := safe.global_transform
		if interpolated and not safe.has_meta(&"attached_to") and safe.is_physics_interpolated_and_enabled():
			safe_xf = safe.get_global_transform_interpolated()
		var inner_box: AABB = safe.get_meta(&"tldmm_safe_box", AABB(Vector3(-0.2, -0.2, -0.2), Vector3(0.4, 0.4, 0.4))) as AABB
		for iid_v: Variant in map.keys():
			var row := map[iid_v] as Array
			var item_v: Variant = row[0]
			if not (item_v is RigidBody3D) or not is_instance_valid(item_v as Object) or not (item_v as Node).is_inside_tree():
				map.erase(iid_v)
				continue
			var item := item_v as RigidBody3D
			if item.has_meta(&"carried_by") or item.has_meta(&"grabbed_by") or item.has_meta(&"attached_to") or not item.freeze:
				_safe_unpark_item(safe, item)
				continue
			var rel_xf := row[1] as Transform3D
			if not inner_box.grow(0.18).has_point(rel_xf.origin):
				_safe_unpark_item(safe, item)
				continue
			item.global_transform = safe_xf * rel_xf


func _tick_safe_cargo(dt: float) -> void:
	_sync_safe_cargo(false)
	_safe_scan_t -= dt
	if _safe_scan_t > 0.0:
		return
	var step_dt := clampf(0.10 - _safe_scan_t, 0.05, 0.25)
	_safe_scan_t = 0.10

	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var props_mask: int = int(lay_scr.get("PROPS")) if lay_scr else 2

	for s_v in get_tree().get_nodes_in_group(&"tldmm_mod_safe"):
		if not is_instance_valid(s_v) or not (s_v is RigidBody3D) or not (s_v as Node).is_inside_tree():
			continue
		var safe := s_v as RigidBody3D
		if safe.has_meta(&"carried_by") or safe.has_meta(&"grabbed_by"):
			continue
		var w3d := safe.get_world_3d()
		if w3d == null:
			continue
		var sid := safe.get_instance_id()
		if not _safe_resting.has(sid):
			_safe_resting[sid] = {}
		var rest_map := _safe_resting[sid] as Dictionary
		var ride_map: Dictionary = _safe_riding.get(sid, {}) as Dictionary

		var inner_box: AABB = safe.get_meta(&"tldmm_safe_box", AABB(Vector3(-0.2, -0.2, -0.2), Vector3(0.4, 0.4, 0.4))) as AABB
		var q := PhysicsShapeQueryParameters3D.new()
		var bsh := BoxShape3D.new()
		bsh.size = inner_box.size
		q.shape = bsh
		q.transform = safe.global_transform * Transform3D(Basis(), inner_box.get_center())
		q.collision_mask = props_mask

		var veh := _attached_vehicle_of_prop(safe)
		var safe_vel := safe.linear_velocity
		if veh != null and veh.has_method("point_velocity"):
			safe_vel = veh.call("point_velocity", safe.global_position) as Vector3

		var seen := {}
		for r: Variant in w3d.direct_space_state.intersect_shape(q, 24):
			if not (r is Dictionary):
				continue
			var b_v: Variant = (r as Dictionary).get("collider")
			if not (b_v is RigidBody3D):
				continue
			var b := b_v as RigidBody3D
			if b == safe or b.is_class("Vehicle") or b.mass > 150.0:
				continue
			var bid := b.get_instance_id()
			# Never freeze while picked up, grabbed, held, or attached — and unpark immediately if grabbed
			if b.has_meta(&"carried_by") or b.has_meta(&"grabbed_by") or b.has_meta(&"attached_to"):
				if ride_map.has(bid):
					_safe_unpark_item(safe, b)
				rest_map.erase(bid)
				continue
			if b.freeze or b.has_meta(&"no_cargo") or b.has_meta(&"never_parked"):
				continue
			if not inner_box.grow(0.04).has_point(safe.to_local(b.global_position)):
				continue
			if ride_map.has(bid):
				continue
			seen[bid] = true
			var rel_spd := (b.linear_velocity - safe_vel).length()
			if rel_spd < 2.2:
				var acc := float(rest_map.get(bid, 0.0)) + step_dt
				rest_map[bid] = acc
				if acc >= SAFE_FREEZE_DELAY:
					_safe_park_item(safe, b, veh)
					rest_map.erase(bid)
			else:
				rest_map[bid] = 0.0

		for bid_v: Variant in rest_map.keys():
			if not seen.has(bid_v):
				rest_map.erase(bid_v)






# ==================================================================
# MODDED ITEMS: DOUBLE EV BATTERY, ELECTRIC MOTOR & SOLAR PANEL
# ==================================================================

func _make_ev_battery_icon_tex() -> Texture2D:
	if _ev_bat_icon_cache != null:
		return _ev_bat_icon_cache
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(20, 50):
		for x in range(8, 56):
			var c := Color("#1E232C")
			if y <= 27:
				c = Color("#166BFF")
			elif y in [33, 34] and x >= 13 and x <= 50:
				c = Color("#34D8FF")
			elif x < 12 or x > 51:
				c = c.darkened(0.20)
			img.set_pixel(x, y, c)
	for y in range(13, 20):
		for x in [15, 16, 17, 18, 45, 46, 47, 48]:
			img.set_pixel(x, y, Color("#C4CBD6"))
	_ev_bat_icon_cache = ImageTexture.create_from_image(img)
	return _ev_bat_icon_cache


func _make_ev_motor_icon_tex() -> Texture2D:
	if _ev_motor_icon_cache != null:
		return _ev_motor_icon_cache
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(20, 48):
		for x in range(12, 52):
			var c := Color("#7D8794")
			if x <= 17 or x >= 46:
				c = Color("#343A44")
			elif x in [21, 25, 29, 33, 37, 41]:
				c = Color("#545C68")
			img.set_pixel(x, y, c)
	for y in range(12, 20):
		for x in range(22, 42):
			var c := Color("#2B323D")
			if y <= 14 and x >= 25 and x <= 38:
				c = Color("#24A8FF")
			elif y >= 17 and x in [25, 26, 31, 32, 37, 38]:
				c = Color("#E86014")
			img.set_pixel(x, y, c)
	for y in range(29, 39):
		for x in range(6, 12):
			img.set_pixel(x, y, Color("#B0B9C6"))
	_ev_motor_icon_cache = ImageTexture.create_from_image(img)
	return _ev_motor_icon_cache


func _make_solar_panel_icon_tex() -> Texture2D:
	if _solar_icon_cache != null:
		return _solar_icon_cache
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(16, 48):
		for x in range(8, 56):
			var border := x <= 10 or x >= 53 or y <= 18 or y >= 45
			var c := Color("#B4C0CE") if border else Color("#0F244D")
			if not border and (x in [20, 32, 44] or y in [26, 37]):
				c = Color("#8BA4C2")
			img.set_pixel(x, y, c)
	_solar_icon_cache = ImageTexture.create_from_image(img)
	return _solar_icon_cache


func _create_ev_battery_node(charge: float = 1.0) -> RigidBody3D:
	var ps: PackedScene = load("res://addons/alapok_vehicle/vehicle_part.tscn") as PackedScene
	if ps == null:
		return null
	var part := ps.instantiate() as RigidBody3D
	part.name = "EVBattery_%d" % Time.get_ticks_usec()
	var d := {
		"type": "car01_battery",
		"title": "Double EV Battery",
		"mass": 24.0,
		"color": Color.WHITE,
		"built": false,
		"boxes": [[Vector3(0.35, 0.21, 0.18), Transform3D.IDENTITY]],
		"source": EV_BATTERY_SOURCE,
		"picker": 0,
	}
	part.call("setup", d)
	# Pre-attach rough CollisionShape3D before _ready() so spawner computes exact placement offset above cars/ground
	var pre_cs := CollisionShape3D.new()
	var pre_bs := BoxShape3D.new()
	pre_bs.size = Vector3(0.35, 0.21, 0.18)
	pre_cs.shape = pre_bs
	part.add_child(pre_cs)
	part.set_meta(&"tldmm_ev_battery", true)
	part.set_meta(&"tldmm_bat_capacity", 2.0)
	part.set_meta(&"tld_made", ["mod://ev_battery", "ev_battery"])
	part.set_meta(&"display_name", "Double EV Battery")
	_set_battery_charge_value(part, charge)
	_update_battery_terminals_deferred.call_deferred(part.get_instance_id())
	return part


func _create_ev_motor_node() -> RigidBody3D:
	var ps: PackedScene = load("res://addons/alapok_vehicle/vehicle_part.tscn") as PackedScene
	if ps == null:
		return null
	var part := ps.instantiate() as RigidBody3D
	part.name = "EVMotor_%d" % Time.get_ticks_usec()
	var d := {
		"type": "mod_ev_motor",
		"title": "Electric Motor",
		"mass": 52.0,
		"color": Color.WHITE,
		"built": false,
		"engine": true,
		"engine_kind": EV_MOTOR_KIND,
		"boxes": [[Vector3(0.36, 0.38, 0.48), Transform3D.IDENTITY]],
		"source": EV_MOTOR_SOURCE,
		"picker": 0,
	}
	part.call("setup", d)
	# Pre-attach rough CollisionShape3D before _ready() so spawner computes exact placement offset above cars/ground
	var pre_cs := CollisionShape3D.new()
	var pre_bs := BoxShape3D.new()
	pre_bs.size = Vector3(0.36, 0.38, 0.48)
	pre_cs.shape = pre_bs
	part.add_child(pre_cs)
	part.set_meta(&"tldmm_ev_motor", true)
	part.set_meta(&"tld_made", ["mod://ev_motor", "ev_motor"])
	part.set_meta(&"display_name", "Electric Motor")
	return part


func _create_solar_panel_node() -> RigidBody3D:
	var lay_scr: Variant = load("res://addons/alapok_core/layers.gd")
	var p_layer: int = (int(lay_scr.get("PROPS")) | int(lay_scr.get("INTERACT"))) if lay_scr else (2 | 8)
	var p_mask: int = (int(lay_scr.get("WORLD")) | int(lay_scr.get("PROPS")) | int(lay_scr.get("CHARACTERS")) | int(lay_scr.get("VEHICLES"))) if lay_scr else (1 | 2 | 4 | 16)

	var body := RigidBody3D.new()
	body.name = "SolarPanel_%d" % Time.get_ticks_usec()
	body.mass = 6.5
	body.continuous_cd = true
	body.collision_layer = p_layer
	body.collision_mask = p_mask
	body.set_meta(&"loose_layers", [p_layer, p_mask])
	body.set_meta(&"tld_made", ["mod://solar_panel", "solar_panel"])
	body.set_meta(&"display_name", "Solar Panel")
	body.add_to_group(&"tldmm_solar_panel")

	var cs := CollisionShape3D.new()
	cs.name = "PanelCol"
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.76, 0.072, 0.52)
	cs.shape = bs
	cs.position = Vector3(0.0, 0.014, 0.0)
	body.add_child(cs)

	var m_frame := StandardMaterial3D.new()
	m_frame.albedo_color = Color("#A8B4C2")
	m_frame.metallic = 0.78
	m_frame.roughness = 0.30

	var m_cells := StandardMaterial3D.new()
	m_cells.albedo_color = Color("#0B1F42")
	m_cells.metallic = 0.55
	m_cells.roughness = 0.14

	var m_grid := StandardMaterial3D.new()
	m_grid.albedo_color = Color("#8EA5C2")
	m_grid.metallic = 0.65
	m_grid.roughness = 0.28

	var m_jbox := StandardMaterial3D.new()
	m_jbox.albedo_color = Color("#1B1F26")
	m_jbox.roughness = 0.65

	var frame := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(0.76, 0.028, 0.52)
	frame.mesh = fm
	frame.material_override = m_frame
	body.add_child(frame)

	var cells := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.70, 0.006, 0.46)
	cells.mesh = cm
	cells.material_override = m_cells
	cells.position = Vector3(0.0, 0.015, 0.0)
	body.add_child(cells)

	for gx: float in [-0.175, 0.0, 0.175]:
		var bar := MeshInstance3D.new()
		var gbm := BoxMesh.new()
		gbm.size = Vector3(0.008, 0.008, 0.46)
		bar.mesh = gbm
		bar.material_override = m_grid
		bar.position = Vector3(gx, 0.0155, 0.0)
		body.add_child(bar)
	for gz: float in [-0.08, 0.08]:
		var hbar := MeshInstance3D.new()
		var hbm := BoxMesh.new()
		hbm.size = Vector3(0.70, 0.008, 0.008)
		hbar.mesh = hbm
		hbar.material_override = m_grid
		hbar.position = Vector3(0.0, 0.0155, gz)
		body.add_child(hbar)

	var jbox := MeshInstance3D.new()
	var jbm := BoxMesh.new()
	jbm.size = Vector3(0.14, 0.014, 0.10)
	jbox.mesh = jbm
	jbox.material_override = m_jbox
	jbox.position = Vector3(0.0, -0.018, 0.0)
	body.add_child(jbox)

	var led := MeshInstance3D.new()
	led.name = "SolarStatusLED"
	var lsm := SphereMesh.new()
	lsm.radius = 0.011
	lsm.height = 0.022
	led.mesh = lsm
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color("#2C3540")
	lmat.emission_enabled = true
	lmat.emission = Color.BLACK
	lmat.emission_energy_multiplier = 0.0
	led.material_override = lmat
	led.position = Vector3(0.34, 0.018, -0.22)
	body.add_child(led)

	var att_scr: Variant = load(ATTACHABLE_SCRIPT)
	if att_scr is Script:
		var att: Node = (att_scr as Script).new() as Node
		if att != null:
			att.set("rigid", true)
			att.set("sits", false)
			body.add_child(att)

	return body


func _refresh_solar_panel_visual(panel: Node, day_k: float) -> void:
	if not is_instance_valid(panel):
		return
	var led := panel.get_node_or_null(^"SolarStatusLED") as MeshInstance3D
	if led == null or not (led.material_override is StandardMaterial3D):
		return
	var lm := led.material_override as StandardMaterial3D
	var in_prev := bool(panel.get_meta(&"tldmm_in_preview", false))
	var v := _attached_vehicle_of_prop(panel)
	var bn := v.get_node_or_null(^"Battery") if v != null else null
	var has_bat := bn != null and bool(bn.get("mounted"))
	if in_prev or (has_bat and day_k > 0.04 and _get_battery_charge(bn) < 0.999):
		lm.albedo_color = Color("#2EFF74")
		lm.emission = Color("#2EFF74")
		lm.emission_energy_multiplier = 1.6
	elif has_bat and day_k > 0.04:
		lm.albedo_color = Color("#28C9D8")
		lm.emission = Color("#28C9D8")
		lm.emission_energy_multiplier = 0.8
	elif v != null:
		lm.albedo_color = Color("#C94A38")
		lm.emission = Color("#C94A38")
		lm.emission_energy_multiplier = 0.35
	else:
		lm.albedo_color = Color("#2C3540")
		lm.emission = Color.BLACK
		lm.emission_energy_multiplier = 0.0
