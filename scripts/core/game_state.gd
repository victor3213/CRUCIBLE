class_name GameState
extends RefCounted

## Motorul complet CRUCIBLE: Classic / Daily / Blitz 90s, Contracte Live, First-Time Discovery, Teme & Setări.

enum GameMode { CLASSIC, DAILY, BLITZ }

const GRID_SIZE := 4
const HOTSPOT_ROTATE_TURNS := 5
const SAVE_PATH := "user://crucible_save.cfg"
const CATALYST_THRESHOLDS: Array[int] = [500, 1800, 4500, 10000, 22000, 45000]
const HAMMER_MAX_CHARGE := 10
const BLITZ_START_TIME := 90.0
const MAX_REVIVES_PER_RUN := 1

const CATALYST_POOL: Array[Dictionary] = [
	{
		"id": "twin_ember",
		"title": "JAR DUBLU",
		"desc": "2 Celule Incandescente active simultan pe tablă.",
		"accent": Color(1.0, 0.45, 0.12),
		"icon": "◈",
	},
	{
		"id": "heavy_inertia",
		"title": "INERȚIE GREA",
		"desc": "Impact Critic se declanșează de la 1 celulă și oferă ×2 scor.",
		"accent": Color(0.95, 0.76, 0.22),
		"icon": "⚡",
	},
	{
		"id": "alchemist_surge",
		"title": "VAL ALCHIMIC",
		"desc": "Fuziunile pe Celula Incandescentă au 35% șansă să sară +1 nivel.",
		"accent": Color(0.72, 0.30, 1.0),
		"icon": "✦",
	},
	{
		"id": "golden_edge",
		"title": "RAMĂ DE AUR",
		"desc": "Orice fuziune pe marginea tablei oferă +40% scor bonus.",
		"accent": Color(1.0, 0.84, 0.28),
		"icon": "❖",
	},
	{
		"id": "forge_hammer",
		"title": "CIOCANUL FORJEI",
		"desc": "Deblochează Ciocanul: apasă pe orice piesă sau Zgură ca să o spargi.",
		"accent": Color(0.25, 0.78, 1.0),
		"icon": "⚒",
	},
	{
		"id": "resonant_chain",
		"title": "REZONANȚĂ",
		"desc": "Fuziunile multiple în aceeași mutare adaugă +1 extra la multiplicator.",
		"accent": Color(0.18, 0.92, 0.58),
		"icon": "✺",
	},
	{
		"id": "mercury_vessel",
		"title": "VAS DE MERCUR",
		"desc": "Crește șansa pieselor Wildcard (Mercur) și creează unul imediat!",
		"accent": Color(0.55, 0.92, 1.0),
		"icon": "☿",
	},
	{
		"id": "fever_mastery",
		"title": "FURIA FORJEI",
		"desc": "Modul Incandescent (Fever) pornește după doar 2 ture consecutive cu fuziuni.",
		"accent": Color(1.0, 0.32, 0.24),
		"icon": "🔥",
	},
	{
		"id": "slag_breaker",
		"title": "SPĂRGĂTOR DE ZGURĂ",
		"desc": "Distrugerea unei Zgure oferă +450 scor bonus și +3 încărcare la Ciocan.",
		"accent": Color(0.95, 0.52, 0.26),
		"icon": "❖",
	},
	{
		"id": "time_talisman",
		"title": "TALISMANUL TIMPULUI",
		"desc": "Primești instant +2 utilizări de Undo pentru această rundă.",
		"accent": Color(0.84, 0.74, 1.0),
		"icon": "↶",
	},
]

const CONTRACT_TEMPLATES: Array[Dictionary] = [
	{"type": "overforge", "target": 2, "title": "Fă 2 Overforge-uri", "reward_score": 400, "reward_undo": 0, "reward_text": "+400 SCOR"},
	{"type": "impact", "target": 3, "title": "Fă 3 Impacturi Critice", "reward_score": 350, "reward_undo": 0, "reward_text": "+350 SCOR"},
	{"type": "fever", "target": 1, "title": "Intră în Mod Incandescent", "reward_score": 300, "reward_undo": 1, "reward_text": "+300 & +1 UNDO"},
	{"type": "combo", "target": 2, "title": "Fă 2 Combo-uri duble", "reward_score": 450, "reward_undo": 0, "reward_text": "+450 SCOR"},
	{"type": "merges", "target": 12, "title": "Forjează 12 fuziuni", "reward_score": 300, "reward_undo": 0, "reward_text": "+300 SCOR"},
]

var mode: GameMode = GameMode.CLASSIC
var grid: Array = []
var next_tile_id: int = 1
var score: int = 0
var best_score: int = 0
var daily_best_score: int = 0
var daily_best_date: String = ""
var blitz_best_score: int = 0
var blitz_time_left: float = BLITZ_START_TIME

var highest_tile: int = 2
var best_tile_ever: int = 2
var discovered_tiers: Array[int] = [2, 4]
var max_combo: int = 1
var turn_count: int = 0
var merge_streak: int = 0
var turns_until_hotspot_shift: int = HOTSPOT_ROTATE_TURNS
var turns_since_slag: int = 0
var hotspots: Array[Vector2i] = []

var active_catalysts: Array[String] = []
var next_threshold_index: int = 0
var pending_catalyst_choices: Array[Dictionary] = []

var current_contract: Dictionary = {}
var _last_contract_idx: int = -1

var undos_remaining: int = 2
var undo_snapshot: Dictionary = {}
var hammer_charge: int = 0
var revives_used: int = 0

# Setări persistente
var haptics_enabled: bool = true
var gyro_enabled: bool = true
var high_fps_enabled: bool = true
var selected_theme: String = "volcanic"
var tutorial_step: int = 0 # 0 = swipe, 1 = overforge/merge, 2 = completed

var rng := RandomNumberGenerator.new()


func _init() -> void:
	load_progress()
	reset(GameMode.CLASSIC)


func get_today_key() -> String:
	var dt := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]


func reset(p_mode: GameMode = GameMode.CLASSIC) -> void:
	mode = p_mode
	if mode == GameMode.DAILY:
		var dt := Time.get_date_dict_from_system()
		rng.seed = int(dt["year"]) * 10000 + int(dt["month"]) * 100 + int(dt["day"])
	else:
		rng.randomize()

	grid.clear()
	for y in range(GRID_SIZE):
		var row: Array = []
		row.resize(GRID_SIZE)
		for x in range(GRID_SIZE):
			row[x] = null
		grid.append(row)

	next_tile_id = 1
	score = 0
	highest_tile = 2
	max_combo = 1
	turn_count = 0
	merge_streak = 0
	turns_until_hotspot_shift = HOTSPOT_ROTATE_TURNS
	turns_since_slag = 0
	blitz_time_left = BLITZ_START_TIME
	active_catalysts.clear()
	next_threshold_index = 0
	pending_catalyst_choices.clear()
	undos_remaining = 2
	undo_snapshot.clear()
	hammer_charge = 0
	revives_used = 0
	_last_contract_idx = -1

	_roll_hotspots()
	_roll_next_contract()
	spawn_random_tile()
	spawn_random_tile()


func _roll_next_contract() -> void:
	var idx := rng.randi_range(0, CONTRACT_TEMPLATES.size() - 1)
	if idx == _last_contract_idx:
		idx = (idx + 1) % CONTRACT_TEMPLATES.size()
	_last_contract_idx = idx
	current_contract = CONTRACT_TEMPLATES[idx].duplicate()
	current_contract["progress"] = 0


func has_catalyst(cat_id: String) -> bool:
	return active_catalysts.has(cat_id)


func is_fever_active() -> bool:
	var req := 2 if has_catalyst("fever_mastery") else 3
	return merge_streak >= req


func get_fever_multiplier() -> float:
	if not is_fever_active():
		return 1.0
	var req := 2 if has_catalyst("fever_mastery") else 3
	return minf(2.5, 1.25 + 0.25 * float(merge_streak - req))


func is_hammer_ready() -> bool:
	return has_catalyst("forge_hammer") and hammer_charge >= HAMMER_MAX_CHARGE


func get_next_threshold() -> int:
	if next_threshold_index < CATALYST_THRESHOLDS.size():
		return CATALYST_THRESHOLDS[next_threshold_index]
	return CATALYST_THRESHOLDS[-1] + (next_threshold_index - CATALYST_THRESHOLDS.size() + 1) * 35000


func get_prev_threshold() -> int:
	if next_threshold_index == 0:
		return 0
	if next_threshold_index - 1 < CATALYST_THRESHOLDS.size():
		return CATALYST_THRESHOLDS[next_threshold_index - 1]
	return CATALYST_THRESHOLDS[-1] + (next_threshold_index - CATALYST_THRESHOLDS.size()) * 35000


func get_current_mode_best() -> int:
	if mode == GameMode.DAILY:
		return daily_best_score if daily_best_date == get_today_key() else 0
	if mode == GameMode.BLITZ:
		return blitz_best_score
	return best_score


func _record_discovery(val: int) -> bool:
	if val >= 2 and not discovered_tiers.has(val):
		discovered_tiers.append(val)
		discovered_tiers.sort()
		return val >= 8 # Celebrăm în UI de la Bronz (8) în sus
	return false


func _count_slag() -> int:
	var c := 0
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null and int(grid[y][x]["value"]) == MaterialCatalog.SLAG_VALUE:
				c += 1
	return c


func spawn_random_tile(force_value: int = -999) -> Dictionary:
	var empty_cells: Array[Vector2i] = []
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] == null:
				empty_cells.append(Vector2i(x, y))
	if empty_cells.is_empty():
		return {}

	var pos: Vector2i = empty_cells[rng.randi_range(0, empty_cells.size() - 1)]
	var val: int = force_value
	if val == -999:
		if score >= 900 and turns_since_slag >= 13 and _count_slag() < 2 and empty_cells.size() >= 4:
			val = MaterialCatalog.SLAG_VALUE
			turns_since_slag = 0
		else:
			var wild_chance := 0.08 if has_catalyst("mercury_vessel") else 0.032
			if score >= 400 and rng.randf() < wild_chance:
				val = MaterialCatalog.WILDCARD_VALUE
			else:
				val = 4 if rng.randf() < 0.14 else 2

	var tile := {"id": next_tile_id, "value": val}
	next_tile_id += 1
	grid[pos.y][pos.x] = tile
	if val > highest_tile:
		highest_tile = val
	_record_discovery(val)
	return {"id": tile["id"], "pos": pos, "value": val}


func _roll_hotspots() -> void:
	var count := 2 if has_catalyst("twin_ember") else 1
	var candidates: Array[Vector2i] = []
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var p := Vector2i(x, y)
			if not hotspots.has(p):
				candidates.append(p)
	hotspots.clear()
	for i in range(count):
		if candidates.is_empty():
			break
		var idx := rng.randi_range(0, candidates.size() - 1)
		hotspots.append(candidates[idx])
		candidates.remove_at(idx)


func _save_undo_snapshot() -> void:
	var grid_copy: Array = []
	for y in range(GRID_SIZE):
		var row: Array = []
		for x in range(GRID_SIZE):
			if grid[y][x] == null:
				row.append(null)
			else:
				row.append(grid[y][x].duplicate())
		grid_copy.append(row)

	undo_snapshot = {
		"grid": grid_copy,
		"score": score,
		"highest_tile": highest_tile,
		"turn_count": turn_count,
		"merge_streak": merge_streak,
		"turns_until_hotspot_shift": turns_until_hotspot_shift,
		"turns_since_slag": turns_since_slag,
		"hotspots": hotspots.duplicate(),
		"hammer_charge": hammer_charge,
	}


func can_revive() -> bool:
	return revives_used < MAX_REVIVES_PER_RUN


func perform_revive() -> Dictionary:
	if not can_revive():
		return {"revived": false}

	revives_used += 1
	var cleared: Array = []

	# Colectăm toate piesele de pe tablă și le eliminăm pe cele 4 cu valoarea cea mai mică (prioritizând Zgura)
	var candidates: Array = []
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null:
				candidates.append({"pos": Vector2i(x, y), "tile": grid[y][x]})

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var va: int = int(a["tile"]["value"])
		var vb: int = int(b["tile"]["value"])
		# Zgura (-1) are prioritate maximă la curățare, apoi 2, 4, 8...
		return va < vb
	)

	var to_clear := mini(4, maxi(0, candidates.size() - 2))
	if mode == GameMode.BLITZ and blitz_time_left <= 0.0:
		blitz_time_left = 30.0
		if has_valid_moves():
			to_clear = mini(2, maxi(0, candidates.size() - 2))

	for i in range(to_clear):
		var c: Dictionary = candidates[i]
		var p: Vector2i = c["pos"]
		cleared.append({"id": c["tile"]["id"], "pos": p, "value": c["tile"]["value"]})
		grid[p.y][p.x] = null

	undo_snapshot.clear()
	return {
		"revived": true,
		"cleared": cleared,
		"added_time": 30.0 if mode == GameMode.BLITZ else 0.0,
	}


func can_undo() -> bool:
	return undos_remaining > 0 and not undo_snapshot.is_empty()


func perform_undo() -> bool:
	if not can_undo():
		return false
	grid = undo_snapshot["grid"]
	score = undo_snapshot["score"]
	highest_tile = undo_snapshot["highest_tile"]
	turn_count = undo_snapshot["turn_count"]
	merge_streak = undo_snapshot["merge_streak"]
	turns_until_hotspot_shift = undo_snapshot["turns_until_hotspot_shift"]
	turns_since_slag = undo_snapshot["turns_since_slag"]
	hotspots = undo_snapshot["hotspots"]
	hammer_charge = undo_snapshot["hammer_charge"]
	undo_snapshot.clear()
	undos_remaining -= 1
	return true


func smash_tile_at(pos: Vector2i) -> Dictionary:
	if not is_hammer_ready():
		return {"smashed": false}
	if pos.x < 0 or pos.x >= GRID_SIZE or pos.y < 0 or pos.y >= GRID_SIZE:
		return {"smashed": false}
	if grid[pos.y][pos.x] == null:
		return {"smashed": false}

	var total_tiles := 0
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null:
				total_tiles += 1
	if total_tiles <= 1:
		return {"smashed": false}

	var removed: Dictionary = grid[pos.y][pos.x]
	grid[pos.y][pos.x] = null
	hammer_charge = 0
	var bonus := 0
	if int(removed["value"]) == MaterialCatalog.SLAG_VALUE:
		bonus = 450 if has_catalyst("slag_breaker") else 150
		score += bonus
	return {
		"smashed": true,
		"id": removed["id"],
		"value": removed["value"],
		"pos": pos,
		"bonus": bonus,
	}


func _can_pair_merge(val_a: int, val_b: int) -> bool:
	if val_a == MaterialCatalog.SLAG_VALUE or val_b == MaterialCatalog.SLAG_VALUE:
		return false
	if val_a == MaterialCatalog.WILDCARD_VALUE or val_b == MaterialCatalog.WILDCARD_VALUE:
		return true
	return val_a == val_b


func _merged_value(val_a: int, val_b: int) -> int:
	if val_a == MaterialCatalog.WILDCARD_VALUE and val_b == MaterialCatalog.WILDCARD_VALUE:
		return 16
	if val_a == MaterialCatalog.WILDCARD_VALUE:
		return val_b * 2
	if val_b == MaterialCatalog.WILDCARD_VALUE:
		return val_a * 2
	return val_a * 2


func apply_move(dir: Vector2i) -> Dictionary:
	var result := {
		"moved": false,
		"movements": [],
		"merges": [],
		"slags_broken": [],
		"spawned": {},
		"score_gained": 0,
		"combo_count": 0,
		"fever_active": false,
		"fever_mult": 1.0,
		"merge_streak": merge_streak,
		"blitz_time_added": 0.0,
		"newly_discovered": [],
		"contract_completed": {},
		"hotspots_moved": false,
		"hotspots": hotspots.duplicate(),
		"catalyst_triggered": false,
		"catalyst_choices": [],
		"game_over": false,
	}

	if not pending_catalyst_choices.is_empty():
		return result

	_save_undo_snapshot()

	var movements: Array = []
	var merges: Array = []
	var newly_discovered: Array[int] = []
	var moved := false

	for line_idx in range(GRID_SIZE):
		var coords: Array[Vector2i] = []
		for step in range(GRID_SIZE):
			if dir == Vector2i.LEFT:
				coords.append(Vector2i(step, line_idx))
			elif dir == Vector2i.RIGHT:
				coords.append(Vector2i(GRID_SIZE - 1 - step, line_idx))
			elif dir == Vector2i.UP:
				coords.append(Vector2i(line_idx, step))
			elif dir == Vector2i.DOWN:
				coords.append(Vector2i(line_idx, GRID_SIZE - 1 - step))

		var items: Array = []
		for c in coords:
			if grid[c.y][c.x] != null:
				items.append({"tile": grid[c.y][c.x], "from": c})
				grid[c.y][c.x] = null

		var write_idx := 0
		var i := 0
		while i < items.size():
			var curr: Dictionary = items[i]
			var target_pos: Vector2i = coords[write_idx]

			if i + 1 < items.size() and _can_pair_merge(int(curr["tile"]["value"]), int(items[i + 1]["tile"]["value"])):
				var nxt: Dictionary = items[i + 1]
				var dist_a: int = abs(target_pos.x - curr["from"].x) + abs(target_pos.y - curr["from"].y)
				var dist_b: int = abs(target_pos.x - nxt["from"].x) + abs(target_pos.y - nxt["from"].y)
				var max_dist: int = max(dist_a, dist_b)

				var impact_min := 1 if has_catalyst("heavy_inertia") else 2
				var is_impact: bool = max_dist >= impact_min
				var is_overforge: bool = hotspots.has(target_pos)
				var is_edge: bool = (target_pos.x == 0 or target_pos.x == GRID_SIZE - 1 or target_pos.y == 0 or target_pos.y == GRID_SIZE - 1)
				var is_wild: bool = (int(curr["tile"]["value"]) == MaterialCatalog.WILDCARD_VALUE or int(nxt["tile"]["value"]) == MaterialCatalog.WILDCARD_VALUE)

				var new_val: int = _merged_value(int(curr["tile"]["value"]), int(nxt["tile"]["value"]))
				var is_surge := false
				if is_overforge and has_catalyst("alchemist_surge") and rng.randf() < 0.35:
					new_val *= 2
					is_surge = true

				var new_tile := {"id": next_tile_id, "value": new_val}
				next_tile_id += 1
				grid[target_pos.y][target_pos.x] = new_tile

				movements.append({
					"id": curr["tile"]["id"],
					"from": curr["from"],
					"to": target_pos,
					"value": curr["tile"]["value"],
					"distance": dist_a,
					"consumed": true,
				})
				movements.append({
					"id": nxt["tile"]["id"],
					"from": nxt["from"],
					"to": target_pos,
					"value": nxt["tile"]["value"],
					"distance": dist_b,
					"consumed": true,
				})

				merges.append({
					"source_a_id": curr["tile"]["id"],
					"source_b_id": nxt["tile"]["id"],
					"new_id": new_tile["id"],
					"pos": target_pos,
					"new_value": new_val,
					"points": 0,
					"is_impact": is_impact,
					"is_overforge": is_overforge,
					"is_surge": is_surge,
					"is_edge": is_edge,
					"is_wild": is_wild,
				})

				if new_val > highest_tile:
					highest_tile = new_val
				if _record_discovery(new_val) and not newly_discovered.has(new_val):
					newly_discovered.append(new_val)
				moved = true
				i += 2
				write_idx += 1
			else:
				grid[target_pos.y][target_pos.x] = curr["tile"]
				var dist: int = abs(target_pos.x - curr["from"].x) + abs(target_pos.y - curr["from"].y)
				if dist > 0:
					moved = true
				movements.append({
					"id": curr["tile"]["id"],
					"from": curr["from"],
					"to": target_pos,
					"value": curr["tile"]["value"],
					"distance": dist,
					"consumed": false,
				})
				i += 1
				write_idx += 1

	if not moved:
		return result

	# Progres micro-tutorial
	if tutorial_step == 0:
		tutorial_step = 1
	elif tutorial_step == 1 and merges.size() > 0:
		tutorial_step = 2

	# Streak / Fever Mode
	var combo_count := merges.size()
	if combo_count > 0:
		merge_streak += 1
	else:
		merge_streak = 0

	var fever_mult := get_fever_multiplier()
	var combo_mult := 1.0
	if combo_count >= 2:
		var extra := 1 if has_catalyst("resonant_chain") else 0
		combo_mult = 1.0 + 0.35 * float(combo_count - 1 + extra)
		if combo_count + extra > max_combo:
			max_combo = combo_count + extra

	# Spargem Zgurele adiacente oricărei fuziuni
	var slags_broken: Array = []
	var checked_slags: Dictionary = {}
	var adj_dirs := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for m in merges:
		var mp: Vector2i = m["pos"]
		for ad in adj_dirs:
			var np: Vector2i = mp + ad
			if np.x >= 0 and np.x < GRID_SIZE and np.y >= 0 and np.y < GRID_SIZE:
				var cell = grid[np.y][np.x]
				if cell != null and int(cell["value"]) == MaterialCatalog.SLAG_VALUE and not checked_slags.has(cell["id"]):
					checked_slags[cell["id"]] = true
					var bonus := 450 if has_catalyst("slag_breaker") else 150
					slags_broken.append({"id": cell["id"], "pos": np, "bonus": bonus})
					grid[np.y][np.x] = null
					if has_catalyst("slag_breaker") and has_catalyst("forge_hammer"):
						hammer_charge = mini(HAMMER_MAX_CHARGE, hammer_charge + 3)

	var total_gained := 0
	var blitz_added := 0.0
	var overforge_hits := 0
	var impact_hits := 0

	for m in merges:
		var pts := float(m["new_value"]) * combo_mult * fever_mult
		if m["is_overforge"]:
			pts *= 2.0
			overforge_hits += 1
			if mode == GameMode.BLITZ:
				blitz_added += 4.0
		if m["is_impact"]:
			pts *= 2.0 if has_catalyst("heavy_inertia") else 1.5
			impact_hits += 1
			if mode == GameMode.BLITZ:
				blitz_added += 2.0
		if m["is_edge"] and has_catalyst("golden_edge"):
			pts *= 1.4
		var final_pts := int(round(pts))
		m["points"] = final_pts
		total_gained += final_pts

	if mode == GameMode.BLITZ and combo_count >= 2:
		blitz_added += 2.5

	if blitz_added > 0.0:
		blitz_time_left = minf(120.0, blitz_time_left + blitz_added)

	for sb in slags_broken:
		total_gained += int(sb["bonus"])

	# Evaluare Contract Alchimic Live
	var contract_done := {}
	if not current_contract.is_empty():
		var ctype: String = current_contract["type"]
		if ctype == "overforge":
			current_contract["progress"] = int(current_contract["progress"]) + overforge_hits
		elif ctype == "impact":
			current_contract["progress"] = int(current_contract["progress"]) + impact_hits
		elif ctype == "fever" and is_fever_active():
			current_contract["progress"] = int(current_contract["target"])
		elif ctype == "combo" and combo_count >= 2:
			current_contract["progress"] = int(current_contract["progress"]) + 1
		elif ctype == "merges":
			current_contract["progress"] = int(current_contract["progress"]) + combo_count

		if int(current_contract["progress"]) >= int(current_contract["target"]):
			contract_done = current_contract.duplicate()
			total_gained += int(contract_done["reward_score"])
			undos_remaining += int(contract_done["reward_undo"])
			_roll_next_contract()

	score += total_gained
	turn_count += 1
	turns_since_slag += 1

	if has_catalyst("forge_hammer") and hammer_charge < HAMMER_MAX_CHARGE:
		hammer_charge += 1

	if mode == GameMode.DAILY:
		var today := get_today_key()
		if daily_best_date != today:
			daily_best_date = today
			daily_best_score = score
		elif score > daily_best_score:
			daily_best_score = score
	elif mode == GameMode.BLITZ:
		if score > blitz_best_score:
			blitz_best_score = score
	if score > best_score:
		best_score = score
	if highest_tile > best_tile_ever:
		best_tile_ever = highest_tile
	save_progress()

	# Rotire Celulă Incandescentă
	turns_until_hotspot_shift -= 1
	var hotspots_moved := false
	if turns_until_hotspot_shift <= 0:
		_roll_hotspots()
		turns_until_hotspot_shift = HOTSPOT_ROTATE_TURNS
		hotspots_moved = true

	var spawned := spawn_random_tile()

	var catalyst_triggered := false
	if score >= get_next_threshold():
		var available := _get_available_catalysts()
		if not available.is_empty():
			next_threshold_index += 1
			pending_catalyst_choices = available
			catalyst_triggered = true

	result["moved"] = true
	result["movements"] = movements
	result["merges"] = merges
	result["slags_broken"] = slags_broken
	result["spawned"] = spawned
	result["score_gained"] = total_gained
	result["combo_count"] = combo_count
	result["fever_active"] = is_fever_active()
	result["fever_mult"] = fever_mult
	result["merge_streak"] = merge_streak
	result["blitz_time_added"] = blitz_added
	result["newly_discovered"] = newly_discovered
	result["contract_completed"] = contract_done
	result["hotspots_moved"] = hotspots_moved
	result["hotspots"] = hotspots.duplicate()
	result["catalyst_triggered"] = catalyst_triggered
	result["catalyst_choices"] = pending_catalyst_choices.duplicate()
	result["game_over"] = not has_valid_moves()
	return result


func _get_available_catalysts() -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for c in CATALYST_POOL:
		if not active_catalysts.has(c["id"]):
			pool.append(c)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var picked: Array[Dictionary] = []
	for i in range(min(3, pool.size())):
		picked.append(pool[i])
	return picked


func select_catalyst(cat_id: String) -> Dictionary:
	var extra_spawn := {}
	if not active_catalysts.has(cat_id):
		active_catalysts.append(cat_id)
	if cat_id == "twin_ember":
		_roll_hotspots()
	elif cat_id == "forge_hammer":
		hammer_charge = HAMMER_MAX_CHARGE
	elif cat_id == "time_talisman":
		undos_remaining += 2
	elif cat_id == "mercury_vessel":
		extra_spawn = spawn_random_tile(MaterialCatalog.WILDCARD_VALUE)
	pending_catalyst_choices.clear()
	return extra_spawn


func has_valid_moves() -> bool:
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] == null:
				return true
			var val: int = int(grid[y][x]["value"])
			if x + 1 < GRID_SIZE and grid[y][x + 1] != null and _can_pair_merge(val, int(grid[y][x + 1]["value"])):
				return true
			if y + 1 < GRID_SIZE and grid[y + 1][x] != null and _can_pair_merge(val, int(grid[y + 1][x]["value"])):
				return true
	return false


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "best_score", best_score)
	cfg.set_value("stats", "best_tile_ever", best_tile_ever)
	cfg.set_value("stats", "daily_best_score", daily_best_score)
	cfg.set_value("stats", "daily_best_date", daily_best_date)
	cfg.set_value("stats", "blitz_best_score", blitz_best_score)
	cfg.set_value("codex", "discovered", discovered_tiers)
	cfg.set_value("settings", "haptics_enabled", haptics_enabled)
	cfg.set_value("settings", "gyro_enabled", gyro_enabled)
	cfg.set_value("settings", "high_fps_enabled", high_fps_enabled)
	cfg.set_value("settings", "selected_theme", selected_theme)
	cfg.set_value("settings", "tutorial_step", tutorial_step)
	cfg.save(SAVE_PATH)


func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best_score = int(cfg.get_value("stats", "best_score", 0))
		best_tile_ever = int(cfg.get_value("stats", "best_tile_ever", 2))
		daily_best_score = int(cfg.get_value("stats", "daily_best_score", 0))
		daily_best_date = str(cfg.get_value("stats", "daily_best_date", ""))
		blitz_best_score = int(cfg.get_value("stats", "blitz_best_score", 0))
		haptics_enabled = bool(cfg.get_value("settings", "haptics_enabled", true))
		gyro_enabled = bool(cfg.get_value("settings", "gyro_enabled", true))
		high_fps_enabled = bool(cfg.get_value("settings", "high_fps_enabled", true))
		selected_theme = str(cfg.get_value("settings", "selected_theme", "volcanic"))
		tutorial_step = int(cfg.get_value("settings", "tutorial_step", 0))
		var loaded = cfg.get_value("codex", "discovered", [2, 4])
		discovered_tiers.clear()
		if loaded is Array:
			for v in loaded:
				discovered_tiers.append(int(v))
		if discovered_tiers.is_empty():
			discovered_tiers = [2, 4]
