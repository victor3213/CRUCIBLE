extends Node

## Orchestratorul principal CRUCIBLE — Classic/Blitz/Daily, 120Hz, Teme 3D, Contracte, Descoperiri & Setări.

const SWIPE_THRESHOLD := 46.0

var _state: GameState
var _board: Board3D
var _hud: HUDController
var _sound: SoundForge
var _ads: AdManager

var _in_menu: bool = true
var _is_game_over: bool = false
var _input_locked: bool = false
var _buffered_dir: Vector2i = Vector2i.ZERO
var _hammer_mode: bool = false

var _dragging: bool = false
var _drag_start: Vector2 = Vector2.ZERO


func _ready() -> void:
	_state = GameState.new()

	_board = Board3D.new()
	add_child(_board)

	_sound = SoundForge.new()
	add_child(_sound)

	_hud = HUDController.new()
	add_child(_hud)

	_ads = AdManager.new()
	add_child(_ads)

	_hud.play_classic_pressed.connect(func() -> void: _start_run(GameState.GameMode.CLASSIC))
	_hud.play_blitz_pressed.connect(func() -> void: _start_run(GameState.GameMode.BLITZ))
	_hud.play_daily_pressed.connect(func() -> void: _start_run(GameState.GameMode.DAILY))
	_hud.open_menu_pressed.connect(_open_main_menu)
	_hud.undo_pressed.connect(_on_undo_pressed)
	_hud.hammer_toggled.connect(_on_hammer_toggled)
	_hud.restart_pressed.connect(_on_restart_pressed)
	_hud.mute_toggled.connect(_on_mute_toggled)
	_hud.catalyst_chosen.connect(_on_catalyst_chosen)
	_hud.theme_selected.connect(_on_theme_selected)
	_hud.settings_changed.connect(_on_settings_changed)
	_hud.continue_with_ad_pressed.connect(_on_continue_with_ad_pressed)
	_hud.test_ad_finished.connect(func(ok: bool) -> void: _ads.finish_test_ad(ok))

	_ads.test_ad_requested.connect(func(unit_id: String) -> void: _hud.show_test_ad_overlay(unit_id))
	_ads.ad_status_message.connect(func(msg: String) -> void: _hud.show_toast(msg, Color(0.45, 0.74, 1.0)))
	_ads.ad_loading_changed.connect(func(loading: bool) -> void: _hud.set_revive_ad_loading(loading))
	_ads.rewarded_ad_completed.connect(_on_rewarded_ad_completed)

	_apply_runtime_settings()
	_board.apply_theme(_state.selected_theme)
	_board.sync_full_board(_state)
	_open_main_menu()


func _apply_runtime_settings() -> void:
	Engine.max_fps = 120 if _state.high_fps_enabled else 60
	_board.set_gyro_enabled(_state.gyro_enabled)


func _vibrate(ms: int) -> void:
	if _state.haptics_enabled and ms > 0:
		Input.vibrate_handheld(ms)


func _open_main_menu() -> void:
	_in_menu = true
	_is_game_over = false
	_set_hammer_mode(false)
	_board.set_menu_mode(true)
	_sound.set_ambient_intensity(0.32)
	_hud.show_main_menu(_state, _sound.muted)


func _start_run(p_mode: GameState.GameMode) -> void:
	_in_menu = false
	_is_game_over = false
	_input_locked = false
	_buffered_dir = Vector2i.ZERO
	_hammer_mode = false
	_state.reset(p_mode)
	_board.set_menu_mode(false)
	_board.sync_full_board(_state)
	_hud.hide_overlays()
	_hud.show_gameplay()
	_hud.update_state(_state, _hammer_mode)
	_sound.set_ambient_intensity(0.45)
	_sound.play_catalyst_pick()


func _trigger_hit_stop(duration_sec: float = 0.032) -> void:
	Engine.time_scale = 0.16
	get_tree().create_timer(duration_sec, true, false, true).timeout.connect(func() -> void:
		Engine.time_scale = 1.0
	)


func _process(delta: float) -> void:
	if _in_menu or _is_game_over or not _state.pending_catalyst_choices.is_empty():
		return
	if _state.mode == GameState.GameMode.BLITZ:
		_state.blitz_time_left = maxf(0.0, _state.blitz_time_left - delta)
		_hud.update_blitz_timer(_state.blitz_time_left)
		if _state.blitz_time_left <= 0.0:
			_is_game_over = true
			_state.save_progress()
			_sound.play_gameover()
			_hud.show_gameover(_state, "TIMPUL A EXPIRAT!")


func _unhandled_input(event: InputEvent) -> void:
	if _in_menu or _is_game_over or not _state.pending_catalyst_choices.is_empty():
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_LEFT or k == KEY_A:
			_request_move(Vector2i.LEFT)
		elif k == KEY_RIGHT or k == KEY_D:
			_request_move(Vector2i.RIGHT)
		elif k == KEY_UP or k == KEY_W:
			_request_move(Vector2i.UP)
		elif k == KEY_DOWN or k == KEY_S:
			_request_move(Vector2i.DOWN)
		elif k == KEY_R:
			_on_restart_pressed()
		return

	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			if _hammer_mode:
				_try_hammer_at_screen(te.position)
				return
			_dragging = true
			_drag_start = te.position
		else:
			if _dragging:
				_dragging = false
				_resolve_swipe(te.position - _drag_start)
	elif event is InputEventScreenDrag and _dragging and not _hammer_mode:
		var de := event as InputEventScreenDrag
		var delta := de.position - _drag_start
		if delta.length() >= SWIPE_THRESHOLD:
			_dragging = false
			_resolve_swipe(delta)


func _resolve_swipe(delta: Vector2) -> void:
	if delta.length() < SWIPE_THRESHOLD:
		return
	if absf(delta.x) > absf(delta.y):
		_request_move(Vector2i.RIGHT if delta.x > 0.0 else Vector2i.LEFT)
	else:
		_request_move(Vector2i.DOWN if delta.y > 0.0 else Vector2i.UP)


func _request_move(dir: Vector2i) -> void:
	if _hammer_mode:
		_set_hammer_mode(false)

	if _input_locked:
		_buffered_dir = dir
		return

	var result := _state.apply_move(dir)
	if not result["moved"]:
		_board.apply_tilt_impulse(dir, 0.35)
		return

	_input_locked = true
	_sound.play_slide()
	_board.animate_move_result(result, dir)

	get_tree().create_timer(0.115).timeout.connect(func() -> void:
		var merges: Array = result["merges"]
		var slags: Array = result["slags_broken"]
		var max_vibrate := 0
		var do_hit_stop := false

		for idx in range(merges.size()):
			var m: Dictionary = merges[idx]
			var tier_idx := MaterialCatalog.get_tier_index(m["new_value"])
			var tier_info := MaterialCatalog.get_tier(m["new_value"])
			_sound.play_merge(tier_idx, idx, m["is_overforge"], m["is_impact"], str(tier_info.get("sound", "metal")))

			var screen_p := _board.grid_to_screen(m["pos"])
			var tag := "+%d" % m["points"]
			var col := Color(1.0, 0.94, 0.78)
			var fsize := 34

			if m["is_surge"]:
				tag = "VAL ALCHIMIC! +%d" % m["points"]
				col = Color(0.86, 0.56, 1.0)
				fsize = 40
				max_vibrate = maxi(max_vibrate, 46)
				do_hit_stop = true
			elif m["is_wild"]:
				tag = "MERCUR! +%d" % m["points"]
				col = Color(0.50, 0.96, 1.0)
				fsize = 40
				max_vibrate = maxi(max_vibrate, 36)
				do_hit_stop = true
			elif m["is_overforge"]:
				tag = "OVERFORGE ×2  +%d" % m["points"]
				col = Color(1.0, 0.58, 0.18)
				fsize = 40
				max_vibrate = maxi(max_vibrate, 40)
				do_hit_stop = true
			elif m["is_impact"]:
				tag = "IMPACT! +%d" % m["points"]
				col = Color(1.0, 0.84, 0.28)
				fsize = 38
				max_vibrate = maxi(max_vibrate, 28)
				do_hit_stop = true
			else:
				max_vibrate = maxi(max_vibrate, 14)

			_hud.spawn_floating_popup(screen_p, tag, col, fsize)

		if float(result["blitz_time_added"]) > 0.1:
			var top_p := _board.grid_to_screen(Vector2i(2, 0)) + Vector2(0, -110)
			_hud.spawn_floating_popup(top_p, "+%.1fs!" % float(result["blitz_time_added"]), Color(0.32, 1.0, 0.58), 40)

		for sb in slags:
			_sound.play_slag_shatter()
			_hud.spawn_floating_popup(_board.grid_to_screen(sb["pos"]), "ZGURĂ SPARTĂ! +%d" % sb["bonus"], Color(1.0, 0.54, 0.24), 38)
			max_vibrate = maxi(max_vibrate, 38)
			do_hit_stop = true

		if result["combo_count"] >= 2:
			var center_p := _board.grid_to_screen(Vector2i(1, 1)) + Vector2(60, -90)
			_hud.spawn_floating_popup(center_p, "COMBO ×%d!" % result["combo_count"], Color(0.32, 0.96, 0.72), 44)

		# Celebrare Material Nou Descoperit în Codex
		var disc: Array = result["newly_discovered"]
		if not disc.is_empty():
			var dval: int = int(disc[-1])
			var dtier := MaterialCatalog.get_tier(dval)
			_sound.play_discovery_fanfare()
			_hud.show_toast("✦ DESCOPERIT ÎN CODEX: %s (%d)" % [dtier["name"], dval], dtier["rim_color"])
		elif not result["contract_completed"].is_empty():
			var cd: Dictionary = result["contract_completed"]
			_sound.play_contract_complete()
			_hud.show_toast("📜 CONTRACT COMPLET! %s" % cd["reward_text"], Color(0.32, 0.96, 0.62))

		if do_hit_stop:
			_trigger_hit_stop(0.032)

		_vibrate(max_vibrate)

		var tier_prog := clampf(float(MaterialCatalog.get_tier_index(_state.highest_tile)) / 10.0, 0.2, 0.85)
		_sound.set_ambient_intensity(1.0 if result["fever_active"] else tier_prog)

		_hud.update_state(_state, _hammer_mode)

		if result["catalyst_triggered"]:
			_sound.play_catalyst_open()
			_hud.show_catalyst_choices(result["catalyst_choices"])
		elif result["game_over"]:
			_is_game_over = true
			_sound.play_gameover()
			_hud.show_gameover(_state)
	)

	get_tree().create_timer(0.165, true, false, true).timeout.connect(func() -> void:
		_input_locked = false
		if _buffered_dir != Vector2i.ZERO and _state.pending_catalyst_choices.is_empty() and not _in_menu and not _is_game_over:
			var next_d := _buffered_dir
			_buffered_dir = Vector2i.ZERO
			_request_move(next_d)
		else:
			_buffered_dir = Vector2i.ZERO
	)


func _try_hammer_at_screen(screen_pos: Vector2) -> void:
	var cell := _board.pick_cell_from_screen(screen_pos)
	if cell == Vector2i(-1, -1):
		return
	var smash := _state.smash_tile_at(cell)
	if smash["smashed"]:
		_sound.play_hammer_smash()
		_trigger_hit_stop(0.036)
		_vibrate(50)
		_board.animate_hammer_smash(smash)
		var msg := ("ZGURĂ PULVERIZATĂ! +%d" % smash["bonus"]) if int(smash["bonus"]) > 0 else "PULVERIZAT!"
		_hud.spawn_floating_popup(_board.grid_to_screen(cell), msg, Color(0.35, 0.88, 1.0), 40)
		_set_hammer_mode(false)
		_hud.update_state(_state, _hammer_mode)


func _set_hammer_mode(active: bool) -> void:
	_hammer_mode = active
	_board.set_hammer_mode(active)
	_hud.update_state(_state, _hammer_mode)


func _on_undo_pressed() -> void:
	if _input_locked:
		return
	if _state.perform_undo():
		_set_hammer_mode(false)
		_board.sync_full_board(_state)
		_hud.update_state(_state, _hammer_mode)
		_sound.play_slide()


func _on_hammer_toggled() -> void:
	if not _state.is_hammer_ready():
		return
	_set_hammer_mode(not _hammer_mode)


func _on_catalyst_chosen(cat_id: String) -> void:
	var extra_spawn := _state.select_catalyst(cat_id)
	_sound.play_catalyst_pick()
	_vibrate(30)
	_board.update_hotspots(_state.hotspots)
	if not extra_spawn.is_empty():
		_board.spawn_tile_node(extra_spawn["id"], extra_spawn["value"], extra_spawn["pos"], true)
	_hud.update_state(_state, _hammer_mode)


func _on_theme_selected(theme_id: String) -> void:
	if not ThemeCatalog.is_unlocked(theme_id, _state.discovered_tiers):
		return
	_state.selected_theme = theme_id
	_state.save_progress()
	_board.apply_theme(theme_id)
	_sound.play_catalyst_pick()
	_hud.populate_themes(_state)


func _on_settings_changed(key: String, _val: bool) -> void:
	if key == "high_fps":
		_state.high_fps_enabled = not _state.high_fps_enabled
	elif key == "gyro":
		_state.gyro_enabled = not _state.gyro_enabled
	elif key == "haptics":
		_state.haptics_enabled = not _state.haptics_enabled
	_state.save_progress()
	_apply_runtime_settings()
	_hud.update_settings_ui(_state, _sound.muted)


func _on_mute_toggled() -> void:
	_sound.toggle_mute()
	_hud.update_settings_ui(_state, _sound.muted)


func _on_continue_with_ad_pressed() -> void:
	if not _is_game_over or not _state.can_revive():
		return
	_ads.show_rewarded_ad()


func _on_rewarded_ad_completed(rewarded: bool) -> void:
	if not rewarded:
		_hud.show_toast("Vizionează reclama până la final pentru a continua", Color(1.0, 0.42, 0.30))
		return

	var rev := _state.perform_revive()
	if not rev["revived"]:
		return

	_is_game_over = false
	_input_locked = false
	_buffered_dir = Vector2i.ZERO
	_hud.hide_overlays()
	_board.animate_revive_clear(rev["cleared"])
	_sound.play_discovery_fanfare()
	_vibrate(55)
	_hud.update_state(_state, _hammer_mode)

	if float(rev["added_time"]) > 0.0:
		_hud.show_toast("✦ A DOUA ȘANSĂ! +30 SECUNDE BONUS", Color(0.24, 0.96, 0.58))
	else:
		_hud.show_toast("✦ A DOUA ȘANSĂ! 4 CELULE ELIBERATE", Color(1.0, 0.84, 0.30))


func _on_restart_pressed() -> void:
	_start_run(_state.mode)
