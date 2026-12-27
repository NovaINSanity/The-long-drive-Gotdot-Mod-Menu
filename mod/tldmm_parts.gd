extends Node
## TLD Mod Menu Companion Part Geometry Builder (`user://mods/tldmm_parts.gd`)
## Called natively by VehicleMount.dress_maker() and VehiclePart._build() via
## "maker:user://mods/tldmm_parts.gd|make:<key>" so custom modded batteries and
## electric motors mount, dismount, save, and load inside any vehicle bay seamlessly.

const EV_BAT_TOOL_PATH := "res://addons/tld_items/tld_battery.gd"


static func home_frame(_key: String) -> Transform3D:
	return Transform3D.IDENTITY


static func make(into: Node3D, key: String) -> void:
	if key == "ev_battery":
		_build_ev_battery(into)
	elif key == "ev_motor":
		_build_ev_motor(into)


static func _build_ev_battery(into: Node3D) -> void:
	# Slightly longer (~0.35m vs ~0.25m standard) heavy-duty cobalt blue top EV battery
	var m_case := StandardMaterial3D.new()
	m_case.albedo_color = Color("#1B1F26")
	m_case.roughness = 0.62
	m_case.metallic = 0.12

	var m_blue := StandardMaterial3D.new()
	m_blue.albedo_color = Color("#1468F0")
	m_blue.roughness = 0.34
	m_blue.metallic = 0.18

	var m_cap := StandardMaterial3D.new()
	m_cap.albedo_color = Color("#0C43A8")
	m_cap.roughness = 0.42
	m_cap.metallic = 0.10

	var m_strip := StandardMaterial3D.new()
	m_strip.albedo_color = Color("#34D8FF")
	m_strip.emission_enabled = true
	m_strip.emission = Color("#1EA8FF")
	m_strip.emission_energy_multiplier = 0.35
	m_strip.roughness = 0.25

	var m_lead := StandardMaterial3D.new()
	m_lead.albedo_color = Color("#C2C9D4")
	m_lead.metallic = 0.85
	m_lead.roughness = 0.28

	# Main black lower battery case (0.35 x 0.16 x 0.175)
	var base := MeshInstance3D.new()
	base.name = "EVBatCase"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.35, 0.16, 0.175)
	base.mesh = bm
	base.material_override = m_case
	base.position = Vector3(0.0, -0.015, 0.0)
	into.add_child(base)

	# Bottom mounting lip
	var lip := MeshInstance3D.new()
	lip.name = "EVBatFoot"
	var lm := BoxMesh.new()
	lm.size = Vector3(0.368, 0.018, 0.188)
	lip.mesh = lm
	lip.material_override = m_case
	lip.position = Vector3(0.0, -0.088, 0.0)
	into.add_child(lip)

	# Subtle side ribs so it looks rugged like vanilla TLD props
	for rx: float in [-0.12, -0.04, 0.04, 0.12]:
		var rib := MeshInstance3D.new()
		rib.name = "Rib_%d" % roundi(rx * 100.0)
		var rm := BoxMesh.new()
		rm.size = Vector3(0.016, 0.145, 0.184)
		rib.mesh = rm
		rib.material_override = m_case
		rib.position = Vector3(rx, -0.018, 0.0)
		into.add_child(rib)

	# Distinctive blue molded lid replacing vanilla red cover
	var lid := MeshInstance3D.new()
	lid.name = "EVBatBlueTop"
	var tm := BoxMesh.new()
	tm.size = Vector3(0.356, 0.038, 0.182)
	lid.mesh = tm
	lid.material_override = m_blue
	lid.position = Vector3(0.0, 0.082, 0.0)
	into.add_child(lid)

	# Blue high-capacity badge strip along front/back walls
	for sz_s: float in [-1.0, 1.0]:
		var badge := MeshInstance3D.new()
		badge.name = "EVBatStripe_%d" % int(sz_s)
		var sbm := BoxMesh.new()
		sbm.size = Vector3(0.28, 0.022, 0.006)
		badge.mesh = sbm
		badge.material_override = m_strip
		badge.position = Vector3(0.0, 0.025, sz_s * 0.090)
		into.add_child(badge)

	# 6 cell vent caps across top
	for i in 6:
		var cap := MeshInstance3D.new()
		cap.name = "CellCap_%d" % i
		var cm := CylinderMesh.new()
		cm.top_radius = 0.013
		cm.bottom_radius = 0.014
		cm.height = 0.010
		cap.mesh = cm
		cap.material_override = m_cap
		cap.position = Vector3(-0.10 + float(i) * 0.04, 0.104, 0.018)
		into.add_child(cap)

	# Lead battery terminals named EXACTLY "Cylinder" & "Cylinder_001" for tld_battery.add_terminals()
	var term_meshes: Array[MeshInstance3D] = []
	for t_def: Array in [["Cylinder", Vector3(-0.125, 0.114, -0.048)], ["Cylinder_001", Vector3(0.125, 0.114, -0.048)]]:
		var t_mi := MeshInstance3D.new()
		t_mi.name = str(t_def[0])
		var cy := CylinderMesh.new()
		cy.top_radius = 0.011
		cy.bottom_radius = 0.013
		cy.height = 0.028
		t_mi.mesh = cy
		t_mi.material_override = m_lead
		t_mi.position = t_def[1] as Vector3
		into.add_child(t_mi)
		term_meshes.append(t_mi)

	if ResourceLoader.exists(EV_BAT_TOOL_PATH):
		var bscr: Variant = load(EV_BAT_TOOL_PATH)
		if bscr != null and (bscr as Object).has_method("add_terminals"):
			(bscr as Object).call("add_terminals", term_meshes, 1.0)


static func _build_ev_motor(into: Node3D) -> void:
	# TLD-styled industrial electric traction drive motor (fits car engine bays cleanly)
	var m_alu := StandardMaterial3D.new()
	m_alu.albedo_color = Color("#7A8390")
	m_alu.metallic = 0.72
	m_alu.roughness = 0.44

	var m_iron := StandardMaterial3D.new()
	m_iron.albedo_color = Color("#343A44")
	m_iron.metallic = 0.60
	m_iron.roughness = 0.56

	var m_copper := StandardMaterial3D.new()
	m_copper.albedo_color = Color("#B86B34")
	m_copper.metallic = 0.86
	m_copper.roughness = 0.30

	var m_hv := StandardMaterial3D.new()
	m_hv.albedo_color = Color("#E86014")
	m_hv.roughness = 0.36
	m_hv.metallic = 0.12

	var m_blue := StandardMaterial3D.new()
	m_blue.albedo_color = Color("#24A8FF")
	m_blue.emission_enabled = true
	m_blue.emission = Color("#1880E8")
	m_blue.emission_energy_multiplier = 0.45
	m_blue.roughness = 0.25

	var m_steel := StandardMaterial3D.new()
	m_steel.albedo_color = Color("#A2ABB8")
	m_steel.metallic = 0.88
	m_steel.roughness = 0.26

	# Main finned cylindrical motor barrel along Z axis
	var stator := MeshInstance3D.new()
	stator.name = "EVStator"
	var sm := CylinderMesh.new()
	sm.top_radius = 0.142
	sm.bottom_radius = 0.142
	sm.height = 0.32
	stator.mesh = sm
	stator.material_override = m_alu
	stator.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	stator.position = Vector3(0.0, 0.02, 0.0)
	into.add_child(stator)

	# 10 Radial cooling fins around the stator drum
	for i in 10:
		var fin := MeshInstance3D.new()
		fin.name = "CoolingFin_%d" % i
		var fm := CylinderMesh.new()
		fm.top_radius = 0.158
		fm.bottom_radius = 0.158
		fm.height = 0.011
		fin.mesh = fm
		fin.material_override = m_alu
		fin.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		fin.position = Vector3(0.0, 0.02, -0.135 + float(i) * 0.030)
		into.add_child(fin)

	# Bolted cast-iron front & rear endbells + copper core ring visible between
	for ez: float in [-0.17, 0.17]:
		var bell := MeshInstance3D.new()
		bell.name = "EndBell_%d" % roundi(ez * 100.0)
		var ebm := CylinderMesh.new()
		ebm.top_radius = 0.148 if ez > 0.0 else 0.138
		ebm.bottom_radius = 0.154
		ebm.height = 0.055
		bell.mesh = ebm
		bell.material_override = m_iron
		bell.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		bell.position = Vector3(0.0, 0.02, ez)
		into.add_child(bell)

		var ring := MeshInstance3D.new()
		ring.name = "CopperWinding_%d" % roundi(ez * 100.0)
		var rcm := CylinderMesh.new()
		rcm.top_radius = 0.146
		rcm.bottom_radius = 0.146
		rcm.height = 0.016
		ring.mesh = rcm
		ring.material_override = m_copper
		ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		ring.position = Vector3(0.0, 0.02, ez * 0.86)
		into.add_child(ring)

	# Front output shaft & drive coupler pulley (tarcsa-style)
	var shaft := MeshInstance3D.new()
	shaft.name = "DriveShaft"
	var shm := CylinderMesh.new()
	shm.top_radius = 0.028
	shm.bottom_radius = 0.028
	shm.height = 0.08
	shaft.mesh = shm
	shaft.material_override = m_steel
	shaft.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	shaft.position = Vector3(0.0, 0.02, -0.215)
	into.add_child(shaft)

	var pulley := MeshInstance3D.new()
	pulley.name = "DrivePulley"
	var pm := CylinderMesh.new()
	pm.top_radius = 0.068
	pm.bottom_radius = 0.068
	pm.height = 0.026
	pulley.mesh = pm
	pulley.material_override = m_iron
	pulley.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	pulley.position = Vector3(0.0, 0.02, -0.232)
	into.add_child(pulley)

	# Heavy steel lower mounting cradle / feet
	var cradle := MeshInstance3D.new()
	cradle.name = "MountCradle"
	var crm := BoxMesh.new()
	crm.size = Vector3(0.32, 0.036, 0.24)
	cradle.mesh = crm
	cradle.material_override = m_iron
	cradle.position = Vector3(0.0, -0.14, 0.0)
	into.add_child(cradle)

	# Top HV Inverter Controller Module + cyan coil bar + orange HV conduit busbars
	var inv := MeshInstance3D.new()
	inv.name = "HVInverterBox"
	var ivm := BoxMesh.new()
	ivm.size = Vector3(0.22, 0.075, 0.20)
	inv.mesh = ivm
	inv.material_override = m_iron
	inv.position = Vector3(0.0, 0.195, 0.01)
	into.add_child(inv)

	var led_bar := MeshInstance3D.new()
	led_bar.name = "EVPowerStrip"
	var lbm := BoxMesh.new()
	lbm.size = Vector3(0.18, 0.014, 0.016)
	led_bar.mesh = lbm
	led_bar.material_override = m_blue
	led_bar.position = Vector3(0.0, 0.235, -0.072)
	into.add_child(led_bar)

	for hx: float in [-0.055, 0.0, 0.055]:
		var cab := MeshInstance3D.new()
		cab.name = "HVCable_%d" % roundi(hx * 1000.0)
		var cbm := CylinderMesh.new()
		cbm.top_radius = 0.013
		cbm.bottom_radius = 0.013
		cbm.height = 0.095
		cab.mesh = cbm
		cab.material_override = m_hv
		cab.position = Vector3(hx, 0.145, 0.115)
		cab.rotation_degrees = Vector3(28.0, 0.0, 0.0)
		into.add_child(cab)

		var lug := MeshInstance3D.new()
		lug.name = "HVLug_%d" % roundi(hx * 1000.0)
		var lgm := BoxMesh.new()
		lgm.size = Vector3(0.030, 0.028, 0.032)
		lug.mesh = lgm
		lug.material_override = m_hv
		lug.position = Vector3(hx, 0.192, 0.112)
		into.add_child(lug)
