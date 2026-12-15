class_name HUDController
extends CanvasLayer

## Interfață comercială mobilă portrait: HUD, Contracte Live, Blitz 90s, Toast Descoperire, Tutorial, Meniu 3D, Teme, Codex & Setări.

signal play_classic_pressed
signal play_blitz_pressed
signal play_daily_pressed
signal open_menu_pressed
signal undo_pressed
signal hammer_toggled
signal restart_pressed
signal mute_toggled
signal catalyst_chosen(cat_id: String)
signal theme_selected(theme_id: String)
signal settings_changed(key: String, value: bool)
signal continue_with_ad_pressed
signal test_ad_finished(rewarded: bool)

var _hud_root: Control
var _score_label: Label
var _best_label: Label
var _mode_badge: Label
var _blitz_panel: PanelContainer
var _blitz_label: Label
var _progress_bar: ProgressBar
var _threshold_label: Label
var _hotspot_label: Label
var _contract_panel: PanelContainer
var _contract_label: Label
var _catalysts_row: HBoxContainer
var _fever_banner: PanelContainer
var _fever_label: Label
var _hammer_banner: PanelContainer
var _tutorial_banner: PanelContainer
var _tutorial_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label
var _popup_layer: Control

var _undo_btn: Button
var _hammer_btn: Button
var _mute_btn: Button

var _menu_overlay: Control
var _menu_stats_label: Label

var _codex_overlay: ColorRect
var _codex_list: VBoxContainer

var _themes_overlay: ColorRect
var _themes_list: VBoxContainer

var _settings_overlay: ColorRect
var _btn_haptics: Button
var _btn_gyro: Button
var _btn_fps: Button
var _btn_sound_set: Button

var _catalyst_overlay: ColorRect
var _catalyst_cards_box: VBoxContainer

var _gameover_overlay: ColorRect
var _gameover_title: Label
var _gameover_stats: Label
var _revive_ad_btn: Button
var _revive_note_label: Label

var _test_ad_overlay: ColorRect
var _test_ad_timer_lbl: Label
var _test_ad_claim_btn: Button
var _test_ad_unit_lbl: Label
var _test_ad_countdown: float = 0.0
var _test_ad_running: bool = false

var _displayed_score: float = 0.0
var _target_score: int = 0


func _ready() -> void:
	layer = 10
	_build_hud()
	_build_main_menu_overlay()
	_build_codex_overlay()
	_build_themes_overlay()
	_build_settings_overlay()
	_build_catalyst_overlay()
	_build_gameover_overlay()
	_build_test_ad_overlay()
	_build_top_toast()


func _make_panel_style(bg: Color, border: Color, radius: int = 18, border_w: int = 2) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(border_w)
	st.set_corner_radius_all(radius)
	st.content_margin_left = 18
	st.content_margin_right = 18
	st.content_margin_top = 12
	st.content_margin_bottom = 12
	return st


func _make_button(text: String, accent: Color, min_h: int = 86, font_sz: int = 26) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", Color(0.96, 0.94, 0.90))
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.44, 0.48))

	var normal := _make_panel_style(Color(0.08, 0.08, 0.11, 0.92), Color(accent, 0.70), 20, 2)
	var hover := _make_panel_style(Color(0.14, 0.13, 0.17, 0.96), accent, 20, 2)
	var pressed := _make_panel_style(Color(accent, 0.28), accent, 20, 2)
	var disabled := _make_panel_style(Color(0.05, 0.05, 0.07, 0.72), Color(0.24, 0.24, 0.28, 0.5), 20, 1)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.focus_mode = Control.FOCUS_NONE
	return btn


func _build_hud() -> void:
	_hud_root = Control.new()
	_hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_root)

	_popup_layer = Control.new()
	_popup_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_popup_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_popup_layer)

	# --- TOP HEADER ---
	var top_margin := MarginContainer.new()
	top_margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_margin.add_theme_constant_override("margin_left", 40)
	top_margin.add_theme_constant_override("margin_right", 40)
	top_margin.add_theme_constant_override("margin_top", 76)
	top_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(top_margin)

	var top_vbox := VBoxContainer.new()
	top_vbox.add_theme_constant_override("separation", 12)
	top_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_margin.add_child(top_vbox)

	var title_row := HBoxContainer.new()
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_vbox.add_child(title_row)

	var brand_box := VBoxContainer.new()
	brand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(brand_box)

	var title_lbl := Label.new()
	title_lbl.text = "CRUCIBLE"
	title_lbl.add_theme_font_size_override("font_size", 48)
	title_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.58))
	brand_box.add_child(title_lbl)

	_mode_badge = Label.new()
	_mode_badge.text = "FORJA ALCHIMICĂ"
	_mode_badge.add_theme_font_size_override("font_size", 19)
	_mode_badge.add_theme_color_override("font_color", Color(0.68, 0.62, 0.56))
	brand_box.add_child(_mode_badge)

	var score_row := HBoxContainer.new()
	score_row.add_theme_constant_override("separation", 12)
	title_row.add_child(score_row)

	# Cronometru Blitz 90s (vizibil doar în modul BLITZ)
	_blitz_panel = PanelContainer.new()
	_blitz_panel.visible = false
	_blitz_panel.custom_minimum_size = Vector2(150, 96)
	_blitz_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.16, 0.08, 0.06, 0.92), Color(1.0, 0.45, 0.22, 0.88), 18, 2))
	score_row.add_child(_blitz_panel)

	var btv := VBoxContainer.new()
	btv.alignment = BoxContainer.ALIGNMENT_CENTER
	_blitz_panel.add_child(btv)
	var bt_cap := Label.new()
	bt_cap.text = "TIMP"
	bt_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bt_cap.add_theme_font_size_override("font_size", 17)
	bt_cap.add_theme_color_override("font_color", Color(1.0, 0.65, 0.42))
	btv.add_child(bt_cap)
	_blitz_label = Label.new()
	_blitz_label.text = "1:30"
	_blitz_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_blitz_label.add_theme_font_size_override("font_size", 34)
	_blitz_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.86))
	btv.add_child(_blitz_label)

	var score_panel := PanelContainer.new()
	score_panel.custom_minimum_size = Vector2(195, 96)
	score_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.08, 0.11, 0.88), Color(0.82, 0.62, 0.28, 0.72), 18, 2))
	score_row.add_child(score_panel)

	var sv := VBoxContainer.new()
	sv.alignment = BoxContainer.ALIGNMENT_CENTER
	score_panel.add_child(sv)
	var sc_cap := Label.new()
	sc_cap.text = "SCOR"
	sc_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_cap.add_theme_font_size_override("font_size", 17)
	sc_cap.add_theme_color_override("font_color", Color(0.75, 0.66, 0.52))
	sv.add_child(sc_cap)
	_score_label = Label.new()
	_score_label.text = "0"
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_label.add_theme_font_size_override("font_size", 36)
	_score_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.90))
	sv.add_child(_score_label)

	var best_panel := PanelContainer.new()
	best_panel.custom_minimum_size = Vector2(165, 96)
	best_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.07, 0.10, 0.82), Color(0.36, 0.34, 0.42, 0.65), 18, 2))
	score_row.add_child(best_panel)

	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	best_panel.add_child(bv)
	var b_cap := Label.new()
	b_cap.text = "RECORD"
	b_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_cap.add_theme_font_size_override("font_size", 17)
	b_cap.add_theme_color_override("font_color", Color(0.60, 0.60, 0.68))
	bv.add_child(b_cap)
	_best_label = Label.new()
	_best_label.text = "0"
	_best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_best_label.add_theme_font_size_override("font_size", 32)
	_best_label.add_theme_color_override("font_color", Color(0.86, 0.84, 0.80))
	bv.add_child(_best_label)

	# Bară de progres spre Catalizator
	var prog_box := VBoxContainer.new()
	prog_box.add_theme_constant_override("separation", 6)
	top_vbox.add_child(prog_box)

	var prog_header := HBoxContainer.new()
	prog_box.add_child(prog_header)

	_threshold_label = Label.new()
	_threshold_label.text = "CATALIZATOR LA 500"
	_threshold_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_threshold_label.add_theme_font_size_override("font_size", 19)
	_threshold_label.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34))
	prog_header.add_child(_threshold_label)

	_hotspot_label = Label.new()
	_hotspot_label.text = "JARUL SE MUTĂ ÎN 5"
	_hotspot_label.add_theme_font_size_override("font_size", 19)
	_hotspot_label.add_theme_color_override("font_color", Color(1.0, 0.54, 0.24))
	prog_header.add_child(_hotspot_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 12)
	_progress_bar.show_percentage = false
	_progress_bar.max_value = 100.0
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Color(0.10, 0.10, 0.14, 0.9)
	pb_bg.set_corner_radius_all(8)
	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = Color(1.0, 0.56, 0.16)
	pb_fill.set_corner_radius_all(8)
	_progress_bar.add_theme_stylebox_override("background", pb_bg)
	_progress_bar.add_theme_stylebox_override("fill", pb_fill)
	prog_box.add_child(_progress_bar)

	# Bandă Contract Alchimic Live
	_contract_panel = PanelContainer.new()
	_contract_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.07, 0.10, 0.85), Color(0.75, 0.62, 0.34, 0.55), 14, 1))
	_contract_label = Label.new()
	_contract_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_contract_label.add_theme_font_size_override("font_size", 21)
	_contract_label.add_theme_color_override("font_color", Color(0.92, 0.86, 0.72))
	_contract_panel.add_child(_contract_label)
	top_vbox.add_child(_contract_panel)

	_catalysts_row = HBoxContainer.new()
	_catalysts_row.add_theme_constant_override("separation", 10)
	_catalysts_row.custom_minimum_size = Vector2(0, 38)
	top_vbox.add_child(_catalysts_row)

	# Banner Fever Mode
	_fever_banner = PanelContainer.new()
	_fever_banner.visible = false
	_fever_banner.add_theme_stylebox_override("panel", _make_panel_style(Color(0.28, 0.08, 0.04, 0.92), Color(1.0, 0.52, 0.14), 14, 2))
	_fever_label = Label.new()
	_fever_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fever_label.add_theme_font_size_override("font_size", 23)
	_fever_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	_fever_banner.add_child(_fever_label)
	top_vbox.add_child(_fever_banner)

	# Banner Ciocan
	_hammer_banner = PanelContainer.new()
	_hammer_banner.visible = false
	_hammer_banner.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.22, 0.32, 0.92), Color(0.32, 0.85, 1.0), 14, 2))
	var hb_lbl := Label.new()
	hb_lbl.text = "⚒ MOD CIOCAN ACTIV — APASĂ PE O PIESĂ CA SĂ O SPARGI"
	hb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hb_lbl.add_theme_font_size_override("font_size", 21)
	hb_lbl.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	_hammer_banner.add_child(hb_lbl)
	top_vbox.add_child(_hammer_banner)

	# Micro-Tutorial (dispare automat după primele 2 acțiuni)
	_tutorial_banner = PanelContainer.new()
	_tutorial_banner.visible = false
	_tutorial_banner.add_theme_stylebox_override("panel", _make_panel_style(Color(0.10, 0.14, 0.20, 0.92), Color(0.42, 0.86, 1.0, 0.85), 16, 2))
	_tutorial_label = Label.new()
	_tutorial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_label.add_theme_font_size_override("font_size", 22)
	_tutorial_label.add_theme_color_override("font_color", Color(0.86, 0.96, 1.0))
	_tutorial_banner.add_child(_tutorial_label)
	top_vbox.add_child(_tutorial_banner)

	# --- BOTTOM ONE-HANDED ACTION BAR ---
	var bot_margin := MarginContainer.new()
	bot_margin.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bot_margin.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bot_margin.add_theme_constant_override("margin_left", 40)
	bot_margin.add_theme_constant_override("margin_right", 40)
	bot_margin.add_theme_constant_override("margin_bottom", 86)
	bot_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(bot_margin)

	var bot_vbox := VBoxContainer.new()
	bot_vbox.add_theme_constant_override("separation", 14)
	bot_margin.add_child(bot_vbox)

	var hint_lbl := Label.new()
	hint_lbl.text = "FUZIUNE PE JAR = ×2 OVERFORGE  •  3+ TURE = MOD INCANDESCENT"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 18)
	hint_lbl.add_theme_color_override("font_color", Color(0.56, 0.54, 0.60))
	bot_vbox.add_child(hint_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	bot_vbox.add_child(btn_row)

	var menu_btn := _make_button("☰", Color(0.75, 0.64, 0.42), 86, 30)
	menu_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_btn.custom_minimum_size = Vector2(88, 86)
	menu_btn.pressed.connect(func() -> void: open_menu_pressed.emit())
	btn_row.add_child(menu_btn)

	_undo_btn = _make_button("↶ UNDO (2)", Color(0.88, 0.72, 0.36), 86, 25)
	_undo_btn.pressed.connect(func() -> void: undo_pressed.emit())
	btn_row.add_child(_undo_btn)

	_hammer_btn = _make_button("⚒ CIOCAN", Color(0.28, 0.80, 1.0), 86, 25)
	_hammer_btn.disabled = true
	_hammer_btn.pressed.connect(func() -> void: hammer_toggled.emit())
	btn_row.add_child(_hammer_btn)

	_mute_btn = _make_button("🔊", Color(0.65, 0.65, 0.75), 86, 28)
	_mute_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_mute_btn.custom_minimum_size = Vector2(88, 86)
	_mute_btn.pressed.connect(func() -> void: mute_toggled.emit())
	btn_row.add_child(_mute_btn)

	var restart_btn := _make_button("↻", Color(0.95, 0.42, 0.24), 86, 30)
	restart_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	restart_btn.custom_minimum_size = Vector2(88, 86)
	restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	btn_row.add_child(restart_btn)


func _build_main_menu_overlay() -> void:
	_menu_overlay = Control.new()
	_menu_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_menu_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.015, 0.015, 0.028, 0.52)
	_menu_overlay.add_child(bg)

	var top_m := MarginContainer.new()
	top_m.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_m.add_theme_constant_override("margin_top", 140)
	top_m.add_theme_constant_override("margin_left", 56)
	top_m.add_theme_constant_override("margin_right", 56)
	_menu_overlay.add_child(top_m)

	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 12)
	top_m.add_child(tv)

	var logo := Label.new()
	logo.text = "CRUCIBLE"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 94)
	logo.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	logo.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.01, 0.9))
	logo.add_theme_constant_override("outline_size", 10)
	tv.add_child(logo)

	var tag := Label.new()
	tag.text = "FORJA ALCHIMICĂ 3D"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 26)
	tag.add_theme_color_override("font_color", Color(0.86, 0.72, 0.52))
	tv.add_child(tag)

	_menu_stats_label = Label.new()
	_menu_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_menu_stats_label.add_theme_font_size_override("font_size", 22)
	_menu_stats_label.add_theme_color_override("font_color", Color(0.75, 0.74, 0.80))
	tv.add_child(_menu_stats_label)

	var bot_m := MarginContainer.new()
	bot_m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bot_m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bot_m.add_theme_constant_override("margin_left", 64)
	bot_m.add_theme_constant_override("margin_right", 64)
	bot_m.add_theme_constant_override("margin_bottom", 112)
	_menu_overlay.add_child(bot_m)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 16)
	bot_m.add_child(bv)

	var play_btn := _make_button("▶  JOACĂ FORJA", Color(1.0, 0.65, 0.20), 104, 34)
	play_btn.pressed.connect(func() -> void: play_classic_pressed.emit())
	bv.add_child(play_btn)

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 14)
	bv.add_child(mode_row)

	var blitz_btn := _make_button("⚡ BLITZ 90s", Color(1.0, 0.36, 0.24), 92, 27)
	blitz_btn.pressed.connect(func() -> void: play_blitz_pressed.emit())
	mode_row.add_child(blitz_btn)

	var daily_btn := _make_button("☀ ZILNIC", Color(0.32, 0.84, 1.0), 92, 27)
	daily_btn.pressed.connect(func() -> void: play_daily_pressed.emit())
	mode_row.add_child(daily_btn)

	var util_row := HBoxContainer.new()
	util_row.add_theme_constant_override("separation", 14)
	bv.add_child(util_row)

	var codex_btn := _make_button("◈ CODEX", Color(0.76, 0.45, 1.0), 86, 24)
	codex_btn.pressed.connect(func() -> void: _codex_overlay.visible = true)
	util_row.add_child(codex_btn)

	var themes_btn := _make_button("❖ TEME", Color(0.18, 0.92, 0.58), 86, 24)
	themes_btn.pressed.connect(func() -> void: _themes_overlay.visible = true)
	util_row.add_child(themes_btn)

	var set_btn := _make_button("⚙ SETĂRI", Color(0.72, 0.74, 0.84), 86, 24)
	set_btn.pressed.connect(func() -> void: _settings_overlay.visible = true)
	util_row.add_child(set_btn)


func _build_codex_overlay() -> void:
	_codex_overlay = ColorRect.new()
	_codex_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_codex_overlay.color = Color(0.02, 0.02, 0.035, 0.94)
	_codex_overlay.visible = false
	add_child(_codex_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 96)
	margin.add_theme_constant_override("margin_bottom", 96)
	_codex_overlay.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 22)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "CODEX ALCHIMIC"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.46))
	vbox.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_codex_list = VBoxContainer.new()
	_codex_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_list.add_theme_constant_override("separation", 14)
	scroll.add_child(_codex_list)

	var close_btn := _make_button("ÎNAPOI", Color(0.95, 0.65, 0.24), 92, 30)
	close_btn.pressed.connect(func() -> void: _codex_overlay.visible = false)
	vbox.add_child(close_btn)


func _build_themes_overlay() -> void:
	_themes_overlay = ColorRect.new()
	_themes_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_themes_overlay.color = Color(0.015, 0.015, 0.028, 0.72)
	_themes_overlay.visible = false
	add_child(_themes_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_themes_overlay.add_child(center)

	var wrap := VBoxContainer.new()
	wrap.custom_minimum_size = Vector2(920, 0)
	wrap.add_theme_constant_override("separation", 22)
	center.add_child(wrap)

	var head := Label.new()
	head.text = "TEME DE CREUZET"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_font_size_override("font_size", 46)
	head.add_theme_color_override("font_color", Color(1.0, 0.84, 0.46))
	wrap.add_child(head)

	_themes_list = VBoxContainer.new()
	_themes_list.add_theme_constant_override("separation", 18)
	wrap.add_child(_themes_list)

	var close_btn := _make_button("ÎNAPOI", Color(0.95, 0.65, 0.24), 92, 30)
	close_btn.pressed.connect(func() -> void: _themes_overlay.visible = false)
	wrap.add_child(close_btn)


func _build_settings_overlay() -> void:
	_settings_overlay = ColorRect.new()
	_settings_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_overlay.color = Color(0.02, 0.02, 0.035, 0.88)
	_settings_overlay.visible = false
	add_child(_settings_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(880, 0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.07, 0.10, 0.96), Color(0.75, 0.64, 0.42, 0.78), 26, 2))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 20)
	card.add_child(vb)

	var head := Label.new()
	head.text = "SETĂRI"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_font_size_override("font_size", 46)
	head.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	vb.add_child(head)

	_btn_fps = _make_button("PERFORMANȚĂ: 120 FPS (ULTRA)", Color(0.32, 0.88, 1.0), 92, 28)
	_btn_fps.pressed.connect(func() -> void: settings_changed.emit("high_fps", true))
	vb.add_child(_btn_fps)

	_btn_gyro = _make_button("GIROSCOP 3D: PORNIT", Color(0.18, 0.92, 0.58), 92, 28)
	_btn_gyro.pressed.connect(func() -> void: settings_changed.emit("gyro", true))
	vb.add_child(_btn_gyro)

	_btn_haptics = _make_button("VIBRAȚII HAPTICE: PORNITE", Color(1.0, 0.65, 0.22), 92, 28)
	_btn_haptics.pressed.connect(func() -> void: settings_changed.emit("haptics", true))
	vb.add_child(_btn_haptics)

	_btn_sound_set = _make_button("SUNET PROCEDURAL: PORNIT", Color(0.76, 0.48, 1.0), 92, 28)
	_btn_sound_set.pressed.connect(func() -> void: mute_toggled.emit())
	vb.add_child(_btn_sound_set)

	var close_btn := _make_button("ÎNAPOI", Color(0.82, 0.72, 0.48), 90, 28)
	close_btn.pressed.connect(func() -> void: _settings_overlay.visible = false)
	vb.add_child(close_btn)


func _build_catalyst_overlay() -> void:
	_catalyst_overlay = ColorRect.new()
	_catalyst_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_catalyst_overlay.color = Color(0.02, 0.02, 0.04, 0.86)
	_catalyst_overlay.visible = false
	add_child(_catalyst_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_catalyst_overlay.add_child(center)

	var wrap := VBoxContainer.new()
	wrap.custom_minimum_size = Vector2(920, 0)
	wrap.add_theme_constant_override("separation", 24)
	center.add_child(wrap)

	var head := Label.new()
	head.text = "ALEGE UN CATALIZATOR"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_font_size_override("font_size", 46)
	head.add_theme_color_override("font_color", Color(1.0, 0.84, 0.44))
	wrap.add_child(head)

	var sub := Label.new()
	sub.text = "Modifică permanent regulile creuzetului pentru această rundă"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 24)
	sub.add_theme_color_override("font_color", Color(0.76, 0.74, 0.80))
	wrap.add_child(sub)

	_catalyst_cards_box = VBoxContainer.new()
	_catalyst_cards_box.add_theme_constant_override("separation", 18)
	wrap.add_child(_catalyst_cards_box)


func _build_gameover_overlay() -> void:
	_gameover_overlay = ColorRect.new()
	_gameover_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gameover_overlay.color = Color(0.02, 0.015, 0.03, 0.86)
	_gameover_overlay.visible = false
	add_child(_gameover_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gameover_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(840, 0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.07, 0.10, 0.96), Color(0.95, 0.48, 0.22, 0.85), 28, 3))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 26)
	card.add_child(vbox)

	_gameover_title = Label.new()
	_gameover_title.text = "FORJA S-A RĂCIT"
	_gameover_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gameover_title.add_theme_font_size_override("font_size", 50)
	_gameover_title.add_theme_color_override("font_color", Color(1.0, 0.62, 0.30))
	vbox.add_child(_gameover_title)

	_gameover_stats = Label.new()
	_gameover_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gameover_stats.add_theme_font_size_override("font_size", 30)
	_gameover_stats.add_theme_color_override("font_color", Color(0.92, 0.90, 0.88))
	vbox.add_child(_gameover_stats)

	_revive_ad_btn = _make_button("▶  CONTINUĂ (RECLAMĂ GOOGLE)", Color(0.18, 0.92, 0.54), 104, 30)
	_revive_ad_btn.pressed.connect(func() -> void: continue_with_ad_pressed.emit())
	vbox.add_child(_revive_ad_btn)

	_revive_note_label = Label.new()
	_revive_note_label.text = "Vizionează reclama până la final pentru a elibera 4 celule"
	_revive_note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_revive_note_label.add_theme_font_size_override("font_size", 20)
	_revive_note_label.add_theme_color_override("font_color", Color(0.62, 0.88, 0.72))
	vbox.add_child(_revive_note_label)

	var retry := _make_button("FORJEAZĂ DIN NOU", Color(1.0, 0.65, 0.22), 94, 30)
	retry.pressed.connect(func() -> void:
		_gameover_overlay.visible = false
		restart_pressed.emit()
	)
	vbox.add_child(retry)

	var back_menu := _make_button("MENIU PRINCIPAL", Color(0.55, 0.55, 0.68), 86, 26)
	back_menu.pressed.connect(func() -> void:
		_gameover_overlay.visible = false
		open_menu_pressed.emit()
	)
	vbox.add_child(back_menu)


func _build_test_ad_overlay() -> void:
	_test_ad_overlay = ColorRect.new()
	_test_ad_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_test_ad_overlay.color = Color(0.03, 0.04, 0.06, 0.98)
	_test_ad_overlay.visible = false
	add_child(_test_ad_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_test_ad_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(880, 0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.09, 0.11, 0.16, 0.98), Color(0.26, 0.56, 0.96), 28, 3))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 26)
	card.add_child(vb)

	var badge := Label.new()
	badge.text = "GOOGLE ADMOB  •  REWARDED VIDEO (TEST)"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 24)
	badge.add_theme_color_override("font_color", Color(0.45, 0.74, 1.0))
	vb.add_child(badge)

	_test_ad_timer_lbl = Label.new()
	_test_ad_timer_lbl.text = "Recompensa se deblochează în 5s..."
	_test_ad_timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_test_ad_timer_lbl.add_theme_font_size_override("font_size", 38)
	_test_ad_timer_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	vb.add_child(_test_ad_timer_lbl)

	_test_ad_unit_lbl = Label.new()
	_test_ad_unit_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_test_ad_unit_lbl.add_theme_font_size_override("font_size", 18)
	_test_ad_unit_lbl.add_theme_color_override("font_color", Color(0.55, 0.60, 0.70))
	vb.add_child(_test_ad_unit_lbl)

	_test_ad_claim_btn = _make_button("AȘTEAPTĂ FINALUL RECLAMEI...", Color(0.18, 0.92, 0.54), 102, 30)
	_test_ad_claim_btn.disabled = true
	_test_ad_claim_btn.pressed.connect(func() -> void:
		_test_ad_running = false
		_test_ad_overlay.visible = false
		test_ad_finished.emit(true)
	)
	vb.add_child(_test_ad_claim_btn)

	var cancel_btn := _make_button("✕ RENUNȚĂ (FĂRĂ CONTINUARE)", Color(0.85, 0.34, 0.30), 82, 24)
	cancel_btn.pressed.connect(func() -> void:
		_test_ad_running = false
		_test_ad_overlay.visible = false
		test_ad_finished.emit(false)
	)
	vb.add_child(cancel_btn)


func show_test_ad_overlay(ad_unit_id: String) -> void:
	_test_ad_countdown = 5.0
	_test_ad_running = true
	_test_ad_claim_btn.disabled = true
	_test_ad_claim_btn.text = "AȘTEAPTĂ FINALUL RECLAMEI..."
	_test_ad_timer_lbl.text = "Recompensa se deblochează în 5s..."
	_test_ad_unit_lbl.text = "Unit ID: %s\n(Simulare locală până la instalarea pluginului Gradle AdMob)" % ad_unit_id
	_test_ad_overlay.visible = true


func _build_top_toast() -> void:
	# Adăugat ultimul în CanvasLayer ca să apară mereu DEASUPRA Game Over și a oricărui overlay!
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_toast_panel.offset_left = 64
	_toast_panel.offset_right = -64
	_toast_panel.offset_top = 120
	_toast_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.14, 0.10, 0.04, 0.96), Color(1.0, 0.82, 0.30), 20, 3))
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_font_size_override("font_size", 26)
	_toast_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.62))
	_toast_panel.add_child(_toast_label)
	add_child(_toast_panel)


func set_revive_ad_loading(is_loading: bool) -> void:
	if _revive_ad_btn == null:
		return
	_revive_ad_btn.disabled = is_loading
	_revive_ad_btn.text = "⏳ SE ÎNCARCĂ RECLAMA GOOGLE..." if is_loading else "▶  CONTINUĂ (RECLAMĂ GOOGLE)"


func populate_codex(state: GameState) -> void:
	for child in _codex_list.get_children():
		child.queue_free()

	var all_vals: Array[int] = MaterialCatalog.ORDERED_VALUES.duplicate()
	all_vals.append(MaterialCatalog.WILDCARD_VALUE)
	all_vals.append(MaterialCatalog.SLAG_VALUE)

	for val in all_vals:
		var tier := MaterialCatalog.get_tier(val)
		var unlocked := (val <= 0) or state.discovered_tiers.has(val)
		var accent: Color = tier["rim_color"] if unlocked else Color(0.28, 0.28, 0.34)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.08, 0.11, 0.94), Color(accent, 0.65), 18, 2))
		_codex_list.add_child(card)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 20)
		card.add_child(hb)

		var badge := Label.new()
		badge.custom_minimum_size = Vector2(130, 0)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 36)
		if unlocked:
			if val == MaterialCatalog.WILDCARD_VALUE:
				badge.text = "☿"
			elif val == MaterialCatalog.SLAG_VALUE:
				badge.text = "✖"
			else:
				badge.text = str(val)
			badge.add_theme_color_override("font_color", accent)
		else:
			badge.text = "???"
			badge.add_theme_color_override("font_color", Color(0.40, 0.40, 0.46))
		hb.add_child(badge)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(info)

		var n := Label.new()
		n.text = ("%s  %s" % [tier.get("glyph", ""), tier["name"]]) if unlocked else "MATERIAL NEDESCOPERIT"
		n.add_theme_font_size_override("font_size", 26)
		n.add_theme_color_override("font_color", accent if unlocked else Color(0.45, 0.45, 0.52))
		info.add_child(n)

		var lore := Label.new()
		lore.text = str(tier.get("lore", "")) if unlocked else "Forjează materiale superioare pentru a-l debloca."
		lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lore.add_theme_font_size_override("font_size", 20)
		lore.add_theme_color_override("font_color", Color(0.78, 0.78, 0.84) if unlocked else Color(0.38, 0.38, 0.44))
		info.add_child(lore)


func populate_themes(state: GameState) -> void:
	for child in _themes_list.get_children():
		child.queue_free()

	for tid in ThemeCatalog.ORDERED_IDS:
		var t := ThemeCatalog.get_theme(tid)
		var unlocked := ThemeCatalog.is_unlocked(tid, state.discovered_tiers)
		var active := (state.selected_theme == tid)
		var accent: Color = t["accent"] if unlocked else Color(0.34, 0.34, 0.40)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 152)
		btn.disabled = not unlocked
		btn.focus_mode = Control.FOCUS_NONE
		var border_w := 4 if active else 2
		btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.08, 0.08, 0.12, 0.94), accent, 22, border_w))
		btn.add_theme_stylebox_override("hover", _make_panel_style(Color(0.13, 0.13, 0.18, 0.96), accent, 22, border_w))
		btn.add_theme_stylebox_override("disabled", _make_panel_style(Color(0.05, 0.05, 0.07, 0.85), Color(0.24, 0.24, 0.28), 22, 1))

		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)

		var title := Label.new()
		title.text = ("%s  [ACTIV]" % t["name"]) if active else str(t["name"])
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 32)
		title.add_theme_color_override("font_color", accent)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(title)

		var desc := Label.new()
		desc.text = str(t["desc"]) if unlocked else ("🔒 " + str(t["unlock_label"]))
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.add_theme_font_size_override("font_size", 22)
		desc.add_theme_color_override("font_color", Color(0.86, 0.86, 0.90) if unlocked else Color(0.54, 0.54, 0.60))
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(desc)

		var chosen_id := tid
		btn.pressed.connect(func() -> void: theme_selected.emit(chosen_id))
		_themes_list.add_child(btn)


func update_settings_ui(state: GameState, is_muted: bool) -> void:
	_btn_fps.text = "PERFORMANȚĂ: 120 FPS (ULTRA)" if state.high_fps_enabled else "PERFORMANȚĂ: 60 FPS (ECOLOGIC)"
	_btn_gyro.text = "GIROSCOP 3D: PORNIT" if state.gyro_enabled else "GIROSCOP 3D: OPRIT"
	_btn_haptics.text = "VIBRAȚII HAPTICE: PORNITE" if state.haptics_enabled else "VIBRAȚII HAPTICE: OPRITE"
	_btn_sound_set.text = "SUNET PROCEDURAL: OPRIT" if is_muted else "SUNET PROCEDURAL: PORNIT"
	_mute_btn.text = "🔇" if is_muted else "🔊"


func show_main_menu(state: GameState, is_muted: bool) -> void:
	_hud_root.visible = false
	_catalyst_overlay.visible = false
	_gameover_overlay.visible = false
	_codex_overlay.visible = false
	_themes_overlay.visible = false
	_settings_overlay.visible = false
	_menu_overlay.visible = true

	var daily_txt := "—"
	if state.daily_best_date == state.get_today_key() and state.daily_best_score > 0:
		daily_txt = str(state.daily_best_score)
	_menu_stats_label.text = "RECORD: %d  •  BLITZ: %d  •  CODEX: %d/%d  •  AZI: %s" % [
		state.best_score,
		state.blitz_best_score,
		state.discovered_tiers.size(),
		MaterialCatalog.ORDERED_VALUES.size(),
		daily_txt,
	]
	populate_codex(state)
	populate_themes(state)
	update_settings_ui(state, is_muted)


func show_gameplay() -> void:
	_menu_overlay.visible = false
	_codex_overlay.visible = false
	_themes_overlay.visible = false
	_settings_overlay.visible = false
	_hud_root.visible = true


func update_blitz_timer(seconds_left: float) -> void:
	var s := maxi(0, int(ceil(seconds_left)))
	var mins := s / 60
	var secs := s % 60
	_blitz_label.text = "%d:%02d" % [mins, secs]
	if seconds_left <= 15.0:
		_blitz_label.add_theme_color_override("font_color", Color(1.0, 0.34, 0.24))
	else:
		_blitz_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.86))


func update_state(state: GameState, hammer_active: bool) -> void:
	_target_score = state.score
	_best_label.text = str(state.get_current_mode_best())

	if state.mode == GameState.GameMode.DAILY:
		_mode_badge.text = "PROVOCAREA ZILNICĂ  •  %s" % state.get_today_key()
		_blitz_panel.visible = false
	elif state.mode == GameState.GameMode.BLITZ:
		_mode_badge.text = "BLITZ 90s  •  OVERFORGE +4s"
		_blitz_panel.visible = true
		update_blitz_timer(state.blitz_time_left)
	else:
		_mode_badge.text = "FORJA ALCHIMICĂ"
		_blitz_panel.visible = false

	var prev_t := state.get_prev_threshold()
	var next_t := state.get_next_threshold()
	var span := maxf(1.0, float(next_t - prev_t))
	var pct := clampf((float(state.score - prev_t) / span) * 100.0, 0.0, 100.0)
	_progress_bar.value = pct
	_threshold_label.text = "CATALIZATOR LA %d" % next_t
	_hotspot_label.text = "JARUL SE MUTĂ ÎN %d" % state.turns_until_hotspot_shift

	if not state.current_contract.is_empty():
		var c := state.current_contract
		_contract_panel.visible = true
		_contract_label.text = "📜 %s (%d/%d)  →  %s" % [c["title"], c["progress"], c["target"], c["reward_text"]]
	else:
		_contract_panel.visible = false

	# Micro-tutorial
	if state.tutorial_step == 0:
		_tutorial_banner.visible = true
		_tutorial_label.text = "👆 Glisează în orice direcție pentru a îmbina materialele identice"
	elif state.tutorial_step == 1:
		_tutorial_banner.visible = true
		_tutorial_label.text = "🔥 Fuzionează 2 piese pe inelul de Jar pentru ×2 OVERFORGE!"
	else:
		_tutorial_banner.visible = false

	_undo_btn.text = "↶ UNDO (%d)" % state.undos_remaining
	_undo_btn.disabled = not state.can_undo()

	if not state.has_catalyst("forge_hammer"):
		_hammer_btn.text = "⚒ CIOCAN"
		_hammer_btn.disabled = true
	elif state.is_hammer_ready():
		_hammer_btn.text = "⚒ ANULEAZĂ" if hammer_active else "⚒ GATA!"
		_hammer_btn.disabled = false
	else:
		_hammer_btn.text = "⚒ %d/%d" % [state.hammer_charge, GameState.HAMMER_MAX_CHARGE]
		_hammer_btn.disabled = true

	_hammer_banner.visible = hammer_active

	if state.is_fever_active():
		_fever_banner.visible = true
		_fever_label.text = "🔥 MOD INCANDESCENT ×%.2f  (SERIE %d)" % [state.get_fever_multiplier(), state.merge_streak]
	else:
		_fever_banner.visible = false

	for child in _catalysts_row.get_children():
		child.queue_free()

	for cat_id in state.active_catalysts:
		for c in GameState.CATALYST_POOL:
			if c["id"] == cat_id:
				var pill := PanelContainer.new()
				pill.add_theme_stylebox_override("panel", _make_panel_style(Color(0.10, 0.10, 0.14, 0.9), c["accent"], 12, 2))
				var pl := Label.new()
				pl.text = "%s %s" % [c["icon"], c["title"]]
				pl.add_theme_font_size_override("font_size", 18)
				pl.add_theme_color_override("font_color", c["accent"])
				pill.add_child(pl)
				_catalysts_row.add_child(pill)
				break


func show_toast(text: String, border_color: Color = Color(1.0, 0.82, 0.30)) -> void:
	_toast_label.text = text
	_toast_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.10, 0.08, 0.04, 0.96), border_color, 20, 3))
	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_toast_panel, "modulate:a", 1.0, 0.18)
	tw.tween_interval(1.8)
	tw.tween_property(_toast_panel, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func() -> void: _toast_panel.visible = false)


func show_catalyst_choices(choices: Array) -> void:
	for child in _catalyst_cards_box.get_children():
		child.queue_free()

	for c in choices:
		var accent: Color = c["accent"]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 170)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.09, 0.09, 0.13, 0.96), Color(accent, 0.78), 24, 3))
		btn.add_theme_stylebox_override("hover", _make_panel_style(Color(0.14, 0.13, 0.19, 0.98), accent, 24, 3))
		btn.add_theme_stylebox_override("pressed", _make_panel_style(Color(accent, 0.25), accent, 24, 3))

		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)

		var t := Label.new()
		t.text = "%s  %s" % [c["icon"], c["title"]]
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.add_theme_font_size_override("font_size", 34)
		t.add_theme_color_override("font_color", accent)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(t)

		var d := Label.new()
		d.text = c["desc"]
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.add_theme_font_size_override("font_size", 24)
		d.add_theme_color_override("font_color", Color(0.90, 0.89, 0.92))
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(d)

		var cid: String = c["id"]
		btn.pressed.connect(func() -> void:
			_catalyst_overlay.visible = false
			catalyst_chosen.emit(cid)
		)
		_catalyst_cards_box.add_child(btn)

	_catalyst_overlay.visible = true


func show_gameover(state: GameState, reason: String = "FORJA S-A RĂCIT") -> void:
	_gameover_title.text = reason
	var tier := MaterialCatalog.get_tier(state.highest_tile)
	_gameover_stats.text = "SCOR FINAL: %d\nRECORD MOD: %d\nCEL MAI ÎNALT MATERIAL: %s (%d)\nCOMBO MAXIM: ×%d" % [
		state.score,
		state.get_current_mode_best(),
		tier["name"],
		state.highest_tile,
		state.max_combo,
	]
	var can_rev := state.can_revive()
	_revive_ad_btn.visible = can_rev
	_revive_note_label.visible = can_rev
	if can_rev:
		if state.mode == GameState.GameMode.BLITZ:
			_revive_note_label.text = "Vizionează reclama Google pentru +30 secunde bonus"
		else:
			_revive_note_label.text = "Vizionează reclama Google pentru a elibera 4 celule"
	_gameover_overlay.visible = true


func hide_overlays() -> void:
	_catalyst_overlay.visible = false
	_gameover_overlay.visible = false
	_test_ad_overlay.visible = false
	_test_ad_running = false


func spawn_floating_popup(screen_pos: Vector2, text: String, color: Color, font_size: int = 34) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03, 0.92))
	lbl.add_theme_constant_override("outline_size", 8)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.position = screen_pos - Vector2(200, 30)
	lbl.custom_minimum_size = Vector2(400, 60)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_popup_layer.add_child(lbl)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 115.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.55).set_delay(0.32)
	tw.chain().tween_callback(lbl.queue_free)


func _process(delta: float) -> void:
	if _test_ad_running:
		_test_ad_countdown = maxf(0.0, _test_ad_countdown - delta)
		if _test_ad_countdown > 0.0:
			_test_ad_timer_lbl.text = "Recompensa se deblochează în %ds..." % int(ceil(_test_ad_countdown))
		else:
			_test_ad_running = false
			_test_ad_timer_lbl.text = "Reclamă finalizată! Recompensa este gata."
			_test_ad_claim_btn.disabled = false
			_test_ad_claim_btn.text = "✓ CONTINUĂ JOCUL ACUM"

	if absf(_displayed_score - float(_target_score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(_target_score), minf(1.0, delta * 14.0))
		_score_label.text = str(int(round(_displayed_score)))
	else:
		_displayed_score = float(_target_score)
		_score_label.text = str(_target_score)
