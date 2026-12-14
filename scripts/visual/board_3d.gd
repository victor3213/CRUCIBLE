class_name Board3D
extends Node3D

## Scena 3D a creuzetului: podea vulcanică, giroscop real, trail-uri de impact, Fever glow, particule & showcase meniu.

const CELL_STEP := 1.18
const BASALT_SHADER: Shader = preload("res://shaders/board_basalt.gdshader")
const FLOOR_SHADER: Shader = preload("res://shaders/forge_floor.gdshader")
const HOTSPOT_SHADER: Shader = preload("res://shaders/hotspot_ember.gdshader")
const SHOCKWAVE_SHADER: Shader = preload("res://shaders/shockwave.gdshader")
const TRAIL_SHADER: Shader = preload("res://shaders/slide_trail.gdshader")

var _board_pivot: Node3D
var _tiles_root: Node3D
var _vfx_root: Node3D
var _hotspots_root: Node3D
var _basalt_mat: ShaderMaterial
var _floor_mat: ShaderMaterial
var _brass_mat: StandardMaterial3D
var _world_env: Environment
var _under_light: OmniLight3D
var _ember_draw_mat: StandardMaterial3D
var _camera: Camera3D
var _key_light: DirectionalLight3D

var _tiles_by_id: Dictionary = {}
var _hotspot_nodes: Array[Node3D] = []

# Fizică spring-damper pentru înclinarea tablei
var _tilt_current := Vector2.ZERO
var _tilt_velocity := Vector2.ZERO

# Giroscop Android (reflexii & parallax subtil)
var _gyro_enabled: bool = true
var _gyro_smooth := Vector2.ZERO

# Camera shake, heat & fever
var _camera_base_pos := Vector3(0.0, 9.6, 2.25)
var _shake_trauma: float = 0.0
var _board_heat: float = 0.18
var _fever_target: float = 0.0
var _fever_current: float = 0.0
var _menu_mode: bool = true
var _time: float = 0.0


func _ready() -> void:
	_build_environment_and_lights()
	_build_workshop_floor()
	_build_board_architecture()
	_build_ambient_embers()


func _build_environment_and_lights() -> void:
	_camera = Camera3D.new()
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.fov = 39.0
	_camera.position = _camera_base_pos
	_camera.look_at_from_position(_camera_base_pos, Vector3(0.0, 0.0, 0.08), Vector3.UP)
	add_child(_camera)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.018, 0.018, 0.026)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.18, 0.20, 0.28)
	env.ambient_light_energy = 0.78
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_strength = 0.92
	env.glow_bloom = 0.20
	env.glow_hdr_threshold = 0.95
	world_env.environment = env
	_world_env = env
	add_child(world_env)

	_key_light = DirectionalLight3D.new()
	_key_light.rotation_degrees = Vector3(-56.0, 28.0, 0.0)
	_key_light.light_color = Color(1.0, 0.93, 0.84)
	_key_light.light_energy = 1.72
	_key_light.shadow_enabled = true
	_key_light.shadow_blur = 1.6
	add_child(_key_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-34.0, -148.0, 0.0)
	rim_light.light_color = Color(0.55, 0.74, 1.0)
	rim_light.light_energy = 0.88
	add_child(rim_light)

	_under_light = OmniLight3D.new()
	_under_light.position = Vector3(0.0, -1.0, 0.3)
	_under_light.light_color = Color(1.0, 0.40, 0.10)
	_under_light.light_energy = 1.35
	_under_light.omni_range = 10.0
	add_child(_under_light)


func _build_workshop_floor() -> void:
	_floor_mat = ShaderMaterial.new()
	_floor_mat.shader = FLOOR_SHADER

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(22.0, 22.0)
	floor_mesh.mesh = plane
	floor_mesh.position = Vector3(0.0, -1.35, 0.0)
	floor_mesh.material_override = _floor_mat
	add_child(floor_mesh)


func _build_board_architecture() -> void:
	_board_pivot = Node3D.new()
	add_child(_board_pivot)

	_basalt_mat = ShaderMaterial.new()
	_basalt_mat.shader = BASALT_SHADER

	var slab := MeshInstance3D.new()
	var slab_mesh := BoxMesh.new()
	slab_mesh.size = Vector3(5.12, 0.36, 5.12)
	slab.mesh = slab_mesh
	slab.position = Vector3(0.0, -0.18, 0.0)
	slab.material_override = _basalt_mat
	_board_pivot.add_child(slab)

	_brass_mat = StandardMaterial3D.new()
	_brass_mat.albedo_color = Color(0.68, 0.50, 0.24)
	_brass_mat.metallic = 0.94
	_brass_mat.roughness = 0.24
	_brass_mat.emission_enabled = true
	_brass_mat.emission = Color(1.0, 0.46, 0.10)
	_brass_mat.emission_energy_multiplier = 0.0

	var rail_len := 5.36
	var rail_thick := 0.16
	var rail_h := 0.44
	var rail_offset := 2.62

	var rail_specs := [
		[Vector3(0.0, -0.08, -rail_offset), Vector3(rail_len, rail_h, rail_thick)],
		[Vector3(0.0, -0.08, rail_offset), Vector3(rail_len, rail_h, rail_thick)],
		[Vector3(-rail_offset, -0.08, 0.0), Vector3(rail_thick, rail_h, rail_len)],
		[Vector3(rail_offset, -0.08, 0.0), Vector3(rail_thick, rail_h, rail_len)],
	]
	for spec in rail_specs:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = spec[1]
		rail.mesh = rm
		rail.position = spec[0]
		rail.material_override = _brass_mat
		_board_pivot.add_child(rail)

	var corner_mat := StandardMaterial3D.new()
	corner_mat.albedo_color = Color(0.86, 0.66, 0.32)
	corner_mat.metallic = 0.96
	corner_mat.roughness = 0.18
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var cap := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.16
			cm.bottom_radius = 0.20
			cm.height = 0.50
			cm.radial_segments = 8
			cap.mesh = cm
			cap.position = Vector3(sx * rail_offset, -0.05, sz * rail_offset)
			cap.material_override = corner_mat
			_board_pivot.add_child(cap)

	var socket_mat := StandardMaterial3D.new()
	socket_mat.albedo_color = Color(0.032, 0.032, 0.042)
	socket_mat.metallic = 0.22
	socket_mat.roughness = 0.84

	var rim_mat := StandardMaterial3D.new()
	rim_mat.albedo_color = Color(0.32, 0.25, 0.16)
	rim_mat.metallic = 0.85
	rim_mat.roughness = 0.35

	for y in range(GameState.GRID_SIZE):
		for x in range(GameState.GRID_SIZE):
			var center := grid_to_local(Vector2i(x, y))
			var border := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(1.04, 0.025, 1.04)
			border.mesh = bm
			border.position = Vector3(center.x, 0.002, center.z)
			border.material_override = rim_mat
			_board_pivot.add_child(border)

			var socket := MeshInstance3D.new()
			var sm := BoxMesh.new()
			sm.size = Vector3(0.98, 0.032, 0.98)
			socket.mesh = sm
			socket.position = Vector3(center.x, 0.004, center.z)
			socket.material_override = socket_mat
			_board_pivot.add_child(socket)

	_hotspots_root = Node3D.new()
	_board_pivot.add_child(_hotspots_root)

	_tiles_root = Node3D.new()
	_board_pivot.add_child(_tiles_root)

	_vfx_root = Node3D.new()
	_board_pivot.add_child(_vfx_root)


func _build_ambient_embers() -> void:
	var embers := GPUParticles3D.new()
	embers.amount = 34
	embers.lifetime = 4.0
	embers.preprocess = 2.0
	embers.position = Vector3(0.0, -0.2, 0.0)

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(3.4, 0.2, 3.8)
	pmat.direction = Vector3(0.15, 1.0, -0.1)
	pmat.spread = 28.0
	pmat.initial_velocity_min = 0.25
	pmat.initial_velocity_max = 0.72
	pmat.gravity = Vector3(0.0, 0.08, 0.0)
	pmat.scale_min = 0.018
	pmat.scale_max = 0.044
	pmat.color = Color(1.0, 0.56, 0.18, 0.85)
	embers.process_material = pmat

	var draw_mesh := SphereMesh.new()
	draw_mesh.radius = 0.5
	draw_mesh.height = 1.0
	draw_mesh.radial_segments = 6
	draw_mesh.rings = 4
	_ember_draw_mat = StandardMaterial3D.new()
	_ember_draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ember_draw_mat.albedo_color = Color(1.0, 0.62, 0.22)
	_ember_draw_mat.emission_enabled = true
	_ember_draw_mat.emission = Color(1.0, 0.52, 0.12)
	_ember_draw_mat.emission_energy_multiplier = 2.6
	draw_mesh.material = _ember_draw_mat
	embers.draw_pass_1 = draw_mesh
	add_child(embers)


func set_gyro_enabled(enabled: bool) -> void:
	_gyro_enabled = enabled


func apply_theme(theme_id: String) -> void:
	var t := ThemeCatalog.get_theme(theme_id)
	if _world_env:
		_world_env.background_color = t["bg_color"]
	if _basalt_mat:
		_basalt_mat.set_shader_parameter("base_color", t["basalt_base"])
		_basalt_mat.set_shader_parameter("vein_color", t["vein_color"])
	if _floor_mat:
		_floor_mat.set_shader_parameter("stone_dark", t["floor_stone"])
		_floor_mat.set_shader_parameter("glow_color", t["floor_glow"])
		_floor_mat.set_shader_parameter("ring_color", t["floor_ring"])
	if _brass_mat:
		_brass_mat.albedo_color = t["brass_albedo"]
		_brass_mat.emission = t["brass_fever"]
	if _under_light:
		_under_light.light_color = t["under_light"]
	if _ember_draw_mat:
		_ember_draw_mat.albedo_color = t["ember_color"]
		_ember_draw_mat.emission = t["ember_color"]


func set_menu_mode(enabled: bool) -> void:
	_menu_mode = enabled


func set_fever_state(active: bool) -> void:
	_fever_target = 1.0 if active else 0.0


func grid_to_local(pos: Vector2i) -> Vector3:
	return Vector3(
		(float(pos.x) - 1.5) * CELL_STEP,
		0.01,
		(float(pos.y) - 1.5) * CELL_STEP
	)


func grid_to_screen(pos: Vector2i) -> Vector2:
	if _camera == null:
		return Vector2.ZERO
	var world_p := _board_pivot.to_global(grid_to_local(pos) + Vector3(0.0, 0.45, 0.0))
	return _camera.unproject_position(world_p)


func pick_cell_from_screen(screen_pos: Vector2) -> Vector2i:
	if _camera == null:
		return Vector2i(-1, -1)
	var ray_origin := _camera.project_ray_origin(screen_pos)
	var ray_dir := _camera.project_ray_normal(screen_pos)
	var plane := Plane(Vector3.UP, 0.15)
	var hit = plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		return Vector2i(-1, -1)
	var local_hit: Vector3 = _board_pivot.to_local(hit)
	var gx := int(round(local_hit.x / CELL_STEP + 1.5))
	var gy := int(round(local_hit.z / CELL_STEP + 1.5))
	if gx < 0 or gx >= GameState.GRID_SIZE or gy < 0 or gy >= GameState.GRID_SIZE:
		return Vector2i(-1, -1)
	return Vector2i(gx, gy)


func sync_full_board(state: GameState) -> void:
	for child in _tiles_root.get_children():
		child.queue_free()
	_tiles_by_id.clear()

	for y in range(GameState.GRID_SIZE):
		for x in range(GameState.GRID_SIZE):
			var cell = state.grid[y][x]
			if cell != null:
				spawn_tile_node(cell["id"], cell["value"], Vector2i(x, y), true)

	update_hotspots(state.hotspots)
	set_fever_state(state.is_fever_active())


func spawn_tile_node(p_id: int, p_value: int, p_pos: Vector2i, animate: bool) -> Tile3D:
	var tile := Tile3D.new()
	tile.setup(p_id, p_value, p_pos)
	tile.position = grid_to_local(p_pos)
	_tiles_root.add_child(tile)
	_tiles_by_id[p_id] = tile
	if animate:
		tile.animate_spawn()
	return tile


func update_hotspots(hotspots: Array[Vector2i]) -> void:
	for n in _hotspot_nodes:
		n.queue_free()
	_hotspot_nodes.clear()

	for hpos in hotspots:
		var holder := Node3D.new()
		holder.position = grid_to_local(hpos) + Vector3(0.0, 0.028, 0.0)

		var quad := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.06, 1.06)
		quad.mesh = qm
		quad.rotation_degrees.x = -90.0
		var smat := ShaderMaterial.new()
		smat.shader = HOTSPOT_SHADER
		quad.material_override = smat
		holder.add_child(quad)

		var ember_light := OmniLight3D.new()
		ember_light.position = Vector3(0.0, 0.45, 0.0)
		ember_light.light_color = Color(1.0, 0.42, 0.10)
		ember_light.light_energy = 1.65
		ember_light.omni_range = 2.4
		ember_light.omni_attenuation = 1.5
		holder.add_child(ember_light)

		_hotspots_root.add_child(holder)
		_hotspot_nodes.append(holder)


func set_hammer_mode(active: bool) -> void:
	for tid in _tiles_by_id:
		var t: Tile3D = _tiles_by_id[tid]
		if is_instance_valid(t):
			t.set_hammer_highlight(active)


func apply_tilt_impulse(dir: Vector2i, strength: float = 1.0) -> void:
	_tilt_velocity.x += float(dir.y) * 26.0 * strength
	_tilt_velocity.y += float(-dir.x) * 26.0 * strength


func add_camera_shake(amount: float) -> void:
	_shake_trauma = minf(1.0, _shake_trauma + amount)


func boost_board_heat(amount: float) -> void:
	_board_heat = minf(2.2, _board_heat + amount)


func spawn_slide_trail(from_cell: Vector2i, to_cell: Vector2i, color: Color) -> void:
	var p0 := grid_to_local(from_cell)
	var p1 := grid_to_local(to_cell)
	var diff := p1 - p0
	var dist := diff.length()
	if dist < 0.5:
		return

	var trail := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.62, dist)
	trail.mesh = qm
	trail.position = (p0 + p1) * 0.5 + Vector3(0.0, 0.14, 0.0)
	trail.rotation_degrees.x = -90.0
	trail.rotation.y = atan2(diff.x, diff.z)

	var mat := ShaderMaterial.new()
	mat.shader = TRAIL_SHADER
	mat.set_shader_parameter("trail_color", color)
	mat.set_shader_parameter("alpha_fade", 1.0)
	trail.material_override = mat
	_vfx_root.add_child(trail)

	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(trail):
			mat.set_shader_parameter("alpha_fade", v)
	, 1.0, 0.0, 0.24).set_ease(Tween.EASE_OUT)
	tw.tween_callback(trail.queue_free)


func animate_move_result(result: Dictionary, dir: Vector2i) -> void:
	var slide_dur := 0.115
	apply_tilt_impulse(dir, 1.0)
	set_fever_state(result["fever_active"])

	var consumed_nodes: Array[Tile3D] = []
	for mv in result["movements"]:
		var tid: int = mv["id"]
		if _tiles_by_id.has(tid):
			var node: Tile3D = _tiles_by_id[tid]
			var target_p := grid_to_local(mv["to"])
			node.grid_pos = mv["to"]
			node.animate_slide_to(target_p, dir, slide_dur)
			if int(mv["distance"]) >= 2:
				var tier := MaterialCatalog.get_tier(mv["value"])
				spawn_slide_trail(mv["from"], mv["to"], tier["rim_color"])
			if mv["consumed"]:
				consumed_nodes.append(node)
				_tiles_by_id.erase(tid)

	var timer := get_tree().create_timer(slide_dur)
	timer.timeout.connect(func() -> void:
		for old_node in consumed_nodes:
			if is_instance_valid(old_node):
				old_node.queue_free()

		var has_heavy_hit := false
		for m in result["merges"]:
			var new_tile := spawn_tile_node(m["new_id"], m["new_value"], m["pos"], false)
			new_tile.animate_merge_pop(m["is_overforge"], m["is_impact"])

			var tier: Dictionary = MaterialCatalog.get_tier(m["new_value"])
			var local_p := grid_to_local(m["pos"])
			var fx_color: Color = Color(1.0, 0.55, 0.15) if m["is_overforge"] else tier["emission"]

			spawn_shockwave(local_p, fx_color, 2.25 if m["is_overforge"] else 1.55)
			spawn_sparks(local_p, fx_color, 28 if (m["is_overforge"] or m["is_impact"]) else 14)

			if m["is_overforge"] or m["is_impact"]:
				has_heavy_hit = true
				add_camera_shake(0.38 if m["is_overforge"] else 0.26)
				boost_board_heat(0.65)
			else:
				add_camera_shake(0.10)
				boost_board_heat(0.22)

		# Spargere vizuală pentru Zgurele distruse adiacent
		for sb in result["slags_broken"]:
			var sid: int = sb["id"]
			if _tiles_by_id.has(sid):
				var snode: Tile3D = _tiles_by_id[sid]
				_tiles_by_id.erase(sid)
				if is_instance_valid(snode):
					snode.queue_free()
			var sp_local := grid_to_local(sb["pos"])
			spawn_shockwave(sp_local, Color(1.0, 0.36, 0.08), 1.9)
			spawn_sparks(sp_local, Color(1.0, 0.42, 0.12), 26)
			add_camera_shake(0.30)

		if has_heavy_hit:
			apply_tilt_impulse(dir, 0.55)

		var sp: Dictionary = result["spawned"]
		if not sp.is_empty():
			spawn_tile_node(sp["id"], sp["value"], sp["pos"], true)

		if result["hotspots_moved"]:
			update_hotspots(result["hotspots"])
	)


func animate_hammer_smash(smash_info: Dictionary) -> void:
	var tid: int = smash_info["id"]
	var pos: Vector2i = smash_info["pos"]
	var local_p := grid_to_local(pos)
	if _tiles_by_id.has(tid):
		var node: Tile3D = _tiles_by_id[tid]
		_tiles_by_id.erase(tid)
		if is_instance_valid(node):
			node.queue_free()

	spawn_shockwave(local_p, Color(0.32, 0.85, 1.0), 2.4)
	spawn_sparks(local_p, Color(0.42, 0.88, 1.0), 34)
	add_camera_shake(0.48)
	boost_board_heat(0.6)


func animate_revive_clear(cleared: Array) -> void:
	for item in cleared:
		var tid: int = int(item["id"])
		var pos: Vector2i = item["pos"]
		var local_p := grid_to_local(pos)
		if _tiles_by_id.has(tid):
			var node: Tile3D = _tiles_by_id[tid]
			_tiles_by_id.erase(tid)
			if is_instance_valid(node):
				node.queue_free()
		spawn_shockwave(local_p, Color(1.0, 0.82, 0.24), 2.3)
		spawn_sparks(local_p, Color(1.0, 0.78, 0.22), 26)
	add_camera_shake(0.45)
	boost_board_heat(0.95)


func spawn_shockwave(local_pos: Vector3, color: Color, max_scale: float = 1.8) -> void:
	var wave := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	wave.mesh = qm
	wave.rotation_degrees.x = -90.0
	wave.position = local_pos + Vector3(0.0, 0.12, 0.0)
	wave.scale = Vector3(max_scale, max_scale, 1.0)

	var mat := ShaderMaterial.new()
	mat.shader = SHOCKWAVE_SHADER
	mat.set_shader_parameter("ring_color", color)
	mat.set_shader_parameter("progress", 0.0)
	wave.material_override = mat
	_vfx_root.add_child(wave)

	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(wave):
			mat.set_shader_parameter("progress", v)
	, 0.0, 1.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(wave.queue_free)


func spawn_sparks(local_pos: Vector3, color: Color, count: int = 18) -> void:
	var burst := GPUParticles3D.new()
	burst.one_shot = true
	burst.explosiveness = 0.92
	burst.amount = count
	burst.lifetime = 0.55
	burst.position = local_pos + Vector3(0.0, 0.25, 0.0)

	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 72.0
	pmat.initial_velocity_min = 2.0
	pmat.initial_velocity_max = 4.6
	pmat.gravity = Vector3(0.0, -9.8, 0.0)
	pmat.scale_min = 0.028
	pmat.scale_max = 0.068
	pmat.color = color
	burst.process_material = pmat

	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.45, 0.45, 1.1)
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.albedo_color = color
	dmat.emission_enabled = true
	dmat.emission = color
	dmat.emission_energy_multiplier = 3.2
	mesh.material = dmat
	burst.draw_pass_1 = mesh

	_vfx_root.add_child(burst)
	burst.emitting = true
	get_tree().create_timer(0.85).timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)


func _process(delta: float) -> void:
	_time += delta

	# Giroscop / Gravity Parallax pe telefon (reflexii vii pe metale și geme!)
	var grav := Input.get_gravity() if _gyro_enabled else Vector3.ZERO
	if _gyro_enabled and grav.length() > 0.1:
		var gx := clampf(grav.x / 9.81, -0.6, 0.6)
		var gy := clampf((grav.y + 6.5) / 9.81, -0.5, 0.5)
		_gyro_smooth = _gyro_smooth.lerp(Vector2(gx, gy), minf(1.0, delta * 6.0))
	else:
		_gyro_smooth = _gyro_smooth.lerp(Vector2.ZERO, minf(1.0, delta * 4.0))

	_key_light.rotation_degrees = Vector3(
		-56.0 + _gyro_smooth.y * 16.0,
		28.0 + _gyro_smooth.x * 26.0,
		0.0
	)

	# Spring-damper pentru înclinarea tablei + rotație elegantă în Meniul Principal
	var stiffness := 135.0
	var damping := 14.5
	var force := -_tilt_current * stiffness - _tilt_velocity * damping
	_tilt_velocity += force * delta
	_tilt_current += _tilt_velocity * delta
	_tilt_current.x = clampf(_tilt_current.x, -5.5, 5.5)
	_tilt_current.y = clampf(_tilt_current.y, -5.5, 5.5)

	if _menu_mode:
		_board_pivot.rotation_degrees = Vector3(
			lerpf(_board_pivot.rotation_degrees.x, 4.0 + sin(_time * 0.8) * 2.5, minf(1.0, delta * 3.0)),
			lerpf(_board_pivot.rotation_degrees.y, sin(_time * 0.45) * 14.0, minf(1.0, delta * 3.0)),
			lerpf(_board_pivot.rotation_degrees.z, cos(_time * 0.65) * 2.5, minf(1.0, delta * 3.0))
		)
	else:
		_board_pivot.rotation_degrees = Vector3(
			_tilt_current.x + _gyro_smooth.y * 2.2,
			lerpf(_board_pivot.rotation_degrees.y, 0.0, minf(1.0, delta * 8.0)),
			_tilt_current.y - _gyro_smooth.x * 2.4
		)

	# Heat & Fever Glow
	_board_heat = lerpf(_board_heat, 0.18, minf(1.0, delta * 1.4))
	_fever_current = lerpf(_fever_current, _fever_target, minf(1.0, delta * 4.5))
	_basalt_mat.set_shader_parameter("heat_level", _board_heat)
	_basalt_mat.set_shader_parameter("fever_level", _fever_current)
	_floor_mat.set_shader_parameter("forge_intensity", 0.45 + _board_heat * 0.6 + _fever_current * 0.85)
	_brass_mat.emission_energy_multiplier = _fever_current * (0.65 + 0.25 * sin(_time * 5.0))

	# Micro-screen-shake
	if _shake_trauma > 0.001:
		_shake_trauma = maxf(0.0, _shake_trauma - delta * 2.8)
		var mag := _shake_trauma * _shake_trauma * 0.24
		var ox := sin(_time * 61.0) * mag
		var oy := cos(_time * 73.0) * mag
		_camera.position = _camera_base_pos + Vector3(ox, oy, 0.0)
	else:
		_camera.position = _camera_base_pos
