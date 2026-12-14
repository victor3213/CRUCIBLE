class_name Tile3D
extends Node3D

## Reprezentarea 3D PBR a unei piese alchimice, Zgură (-1) sau Mercur Wildcard (0).

const TILE_SHADER: Shader = preload("res://shaders/tile_pbr.gdshader")

var tile_id: int = 0
var value: int = 2
var grid_pos: Vector2i = Vector2i.ZERO

var _visual_root: Node3D
var _main_mesh: MeshInstance3D
var _trim_mesh: MeshInstance3D
var _accent_mesh: MeshInstance3D
var _orbital_ring: MeshInstance3D
var _value_label: Label3D
var _name_label: Label3D
var _glyph_label: Label3D
var _light: OmniLight3D
var _shader_mat: ShaderMaterial

var _merge_flash: float = 0.0
var _hover_pulse: float = 0.0
var _time: float = 0.0
var _is_orbital: bool = false
var _is_gem: bool = false
var _is_wildcard: bool = false
var _is_slag: bool = false
var _hammer_highlighted: bool = false


func setup(p_id: int, p_value: int, p_pos: Vector2i) -> void:
	tile_id = p_id
	value = p_value
	grid_pos = p_pos
	_build_geometry()
	_apply_tier_visuals()


func _build_geometry() -> void:
	_visual_root = Node3D.new()
	add_child(_visual_root)

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = TILE_SHADER

	# Baza teșită a piesei
	_main_mesh = MeshInstance3D.new()
	var base_box := BoxMesh.new()
	base_box.size = Vector3(0.94, 0.22, 0.94)
	_main_mesh.mesh = base_box
	_main_mesh.position = Vector3(0.0, 0.12, 0.0)
	_main_mesh.material_override = _shader_mat
	_main_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_visual_root.add_child(_main_mesh)

	# Ramă mediană întunecată (efect de sculptură/bevel real)
	_trim_mesh = MeshInstance3D.new()
	var trim_box := BoxMesh.new()
	trim_box.size = Vector3(0.86, 0.05, 0.86)
	_trim_mesh.mesh = trim_box
	_trim_mesh.position = Vector3(0.0, 0.245, 0.0)
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.05, 0.05, 0.065)
	trim_mat.metallic = 0.82
	trim_mat.roughness = 0.28
	_trim_mesh.material_override = trim_mat
	_visual_root.add_child(_trim_mesh)

	# Strat superior (lingou / gemă / nucleu / sferă de mercur)
	_accent_mesh = MeshInstance3D.new()
	var top_box := BoxMesh.new()
	top_box.size = Vector3(0.78, 0.08, 0.78)
	_accent_mesh.mesh = top_box
	_accent_mesh.position = Vector3(0.0, 0.29, 0.0)
	_accent_mesh.material_override = _shader_mat
	_visual_root.add_child(_accent_mesh)

	# Inel orbital (1024+ și Wildcard)
	_orbital_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.43
	torus.outer_radius = 0.49
	torus.rings = 24
	torus.ring_segments = 12
	_orbital_ring.mesh = torus
	_orbital_ring.position = Vector3(0.0, 0.29, 0.0)
	_orbital_ring.visible = false
	_visual_root.add_child(_orbital_ring)

	# Glif alchimic discret în colțul de sus
	_glyph_label = Label3D.new()
	_glyph_label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_glyph_label.position = Vector3(0.0, 0.345, -0.26)
	_glyph_label.pixel_size = 0.0036
	_glyph_label.font_size = 24
	_glyph_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_glyph_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_visual_root.add_child(_glyph_label)

	# Numărul principal 3D
	_value_label = Label3D.new()
	_value_label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_value_label.position = Vector3(0.0, 0.348, -0.02)
	_value_label.pixel_size = 0.0052
	_value_label.font_size = 76
	_value_label.outline_size = 14
	_value_label.outline_modulate = Color(0.02, 0.02, 0.03, 0.88)
	_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_visual_root.add_child(_value_label)

	# Numele materialului
	_name_label = Label3D.new()
	_name_label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_name_label.position = Vector3(0.0, 0.348, 0.25)
	_name_label.pixel_size = 0.0039
	_name_label.font_size = 23
	_name_label.outline_size = 6
	_name_label.outline_modulate = Color(0.02, 0.02, 0.03, 0.82)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_visual_root.add_child(_name_label)

	# Lumină dinamică locală
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 0.65, 0.0)
	_light.omni_range = 2.6
	_light.omni_attenuation = 1.6
	_light.light_energy = 0.0
	_light.visible = false
	_visual_root.add_child(_light)


func _apply_tier_visuals() -> void:
	var tier: Dictionary = MaterialCatalog.get_tier(value)
	var shape: String = tier["shape"]
	_is_gem = (shape == "gem")
	_is_orbital = (shape == "orbital")
	_is_wildcard = (shape == "wildcard")
	_is_slag = (shape == "slag")

	_shader_mat.set_shader_parameter("albedo_color", tier["albedo"])
	_shader_mat.set_shader_parameter("emission_color", tier["emission"])
	_shader_mat.set_shader_parameter("rim_color", tier["rim_color"])
	_shader_mat.set_shader_parameter("metallic_val", float(tier["metallic"]))
	_shader_mat.set_shader_parameter("roughness_val", float(tier["roughness"]))
	_shader_mat.set_shader_parameter("emission_energy", float(tier["emission_energy"]))
	_shader_mat.set_shader_parameter("is_cracked", 1.0 if _is_slag else 0.0)
	_shader_mat.set_shader_parameter("is_wildcard", 1.0 if _is_wildcard else 0.0)

	if _is_slag:
		var rock := CylinderMesh.new()
		rock.top_radius = 0.38
		rock.bottom_radius = 0.46
		rock.height = 0.22
		rock.radial_segments = 7
		_accent_mesh.mesh = rock
		_accent_mesh.position = Vector3(0.0, 0.26, 0.0)
		_trim_mesh.visible = false
		_value_label.position.y = 0.39
		_name_label.position.y = 0.39
		_glyph_label.visible = false
	elif _is_wildcard:
		var orb := SphereMesh.new()
		orb.radius = 0.34
		orb.height = 0.46
		orb.radial_segments = 24
		orb.rings = 14
		_accent_mesh.mesh = orb
		_accent_mesh.position = Vector3(0.0, 0.34, 0.0)
		_value_label.position.y = 0.59
		_name_label.position.y = 0.59
		_glyph_label.visible = false

		_orbital_ring.visible = true
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color(0.70, 0.96, 1.0)
		wmat.emission_enabled = true
		wmat.emission = Color(0.45, 0.92, 1.0)
		wmat.emission_energy_multiplier = 2.6
		wmat.metallic = 0.95
		wmat.roughness = 0.10
		_orbital_ring.material_override = wmat
	elif _is_gem:
		var prism := CylinderMesh.new()
		prism.top_radius = 0.31
		prism.bottom_radius = 0.45
		prism.height = 0.16
		prism.radial_segments = 8
		_accent_mesh.mesh = prism
		_accent_mesh.position = Vector3(0.0, 0.31, 0.0)
		_value_label.position.y = 0.405
		_name_label.position.y = 0.405
		_glyph_label.position.y = 0.405
	elif _is_orbital:
		var core := CylinderMesh.new()
		core.top_radius = 0.36
		core.bottom_radius = 0.44
		core.height = 0.17
		core.radial_segments = 12
		_accent_mesh.mesh = core
		_accent_mesh.position = Vector3(0.0, 0.32, 0.0)
		_value_label.position.y = 0.42
		_name_label.position.y = 0.42
		_glyph_label.position.y = 0.42

		_orbital_ring.visible = true
		var ring_mat := StandardMaterial3D.new()
		ring_mat.albedo_color = tier["rim_color"]
		ring_mat.emission_enabled = true
		ring_mat.emission = tier["emission"]
		ring_mat.emission_energy_multiplier = 2.4
		ring_mat.metallic = 0.9
		ring_mat.roughness = 0.15
		_orbital_ring.material_override = ring_mat
	else:
		var top_box := BoxMesh.new()
		top_box.size = Vector3(0.78, 0.08, 0.78)
		_accent_mesh.mesh = top_box
		_accent_mesh.position = Vector3(0.0, 0.295, 0.0)
		_value_label.position.y = 0.35
		_name_label.position.y = 0.35
		_glyph_label.position.y = 0.35
		_orbital_ring.visible = false

	# Texte
	if _is_slag:
		_value_label.text = "✖"
		_value_label.font_size = 66
	elif _is_wildcard:
		_value_label.text = "☿"
		_value_label.font_size = 66
	else:
		_value_label.text = str(value)
		if value >= 1024:
			_value_label.font_size = 54
		elif value >= 128:
			_value_label.font_size = 64
		else:
			_value_label.font_size = 76

	_value_label.modulate = tier["label_color"]
	_name_label.text = str(tier["name"])
	_name_label.modulate = Color(tier["label_color"], 0.84)
	_glyph_label.text = str(tier.get("glyph", ""))
	_glyph_label.modulate = Color(tier["label_color"], 0.42)

	var light_e: float = float(tier["light_energy"])
	if light_e > 0.01:
		_light.visible = true
		_light.light_color = tier["emission"]
		_light.light_energy = light_e
	else:
		_light.visible = false


func animate_spawn() -> void:
	_visual_root.scale = Vector3(0.05, 0.05, 0.05)
	_visual_root.position.y = 0.38
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_visual_root, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_visual_root, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func animate_slide_to(target_local_pos: Vector3, dir: Vector2i, duration: float = 0.115) -> Tween:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "position", target_local_pos, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	var tilt := Vector3(float(dir.y) * 8.0, 0.0, float(-dir.x) * 8.0)
	tw.tween_property(_visual_root, "rotation_degrees", tilt, duration * 0.45).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(_visual_root, "rotation_degrees", Vector3.ZERO, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


func animate_merge_pop(is_overforge: bool, is_impact: bool) -> void:
	_merge_flash = 1.0
	var peak := 1.25 if (is_overforge or is_impact) else 1.15
	_visual_root.scale = Vector3(peak, 0.78, peak)
	var tw := create_tween()
	tw.tween_property(_visual_root, "scale", Vector3(0.95, 1.16, 0.95), 0.08).set_ease(Tween.EASE_OUT)
	tw.tween_property(_visual_root, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func set_hammer_highlight(enabled: bool) -> void:
	_hammer_highlighted = enabled


func _process(delta: float) -> void:
	_time += delta

	if _merge_flash > 0.0:
		_merge_flash = maxf(0.0, _merge_flash - delta * 3.4)
		_shader_mat.set_shader_parameter("merge_flash", _merge_flash)

	var target_hover := 1.0 if _hammer_highlighted else 0.0
	if absf(_hover_pulse - target_hover) > 0.005:
		_hover_pulse = lerpf(_hover_pulse, target_hover, minf(1.0, delta * 12.0))
		_shader_mat.set_shader_parameter("hover_pulse", _hover_pulse)

	if _hammer_highlighted:
		_visual_root.position.y = 0.09 + sin(_time * 8.0) * 0.03
	elif _is_orbital or _is_wildcard:
		_orbital_ring.rotation.y += delta * (2.2 if _is_wildcard else 1.4)
		_orbital_ring.rotation.x = sin(_time * 2.0) * 0.28
		_visual_root.position.y = 0.05 + sin(_time * 2.8) * 0.028
	else:
		_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, minf(1.0, delta * 10.0))
