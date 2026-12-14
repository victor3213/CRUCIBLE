class_name ThemeCatalog
extends RefCounted

## Cele 3 teme 3D de creuzet — deblocabile gratuit prin progres în Codex.

const ORDERED_IDS: Array[String] = ["volcanic", "jade", "astral"]

const THEMES: Dictionary = {
	"volcanic": {
		"id": "volcanic",
		"name": "FORJA VULCANICĂ",
		"desc": "Bazalt încins, alamă periată și jar primordial.",
		"unlock_tile": 0,
		"unlock_label": "Deblocat implicit",
		"accent": Color(1.0, 0.56, 0.18),
		"bg_color": Color(0.018, 0.018, 0.026),
		"basalt_base": Color(0.055, 0.055, 0.068),
		"vein_color": Color(1.0, 0.34, 0.06),
		"floor_stone": Color(0.014, 0.014, 0.022),
		"floor_glow": Color(1.0, 0.34, 0.06),
		"floor_ring": Color(0.86, 0.62, 0.26),
		"brass_albedo": Color(0.68, 0.50, 0.24),
		"brass_fever": Color(1.0, 0.46, 0.10),
		"ember_color": Color(1.0, 0.56, 0.18),
		"under_light": Color(1.0, 0.40, 0.10),
	},
	"jade": {
		"id": "jade",
		"name": "TEMPLUL DE JAD",
		"desc": "Piatră imperială de jad, aur antic și energie smarald.",
		"unlock_tile": 128,
		"unlock_label": "Forjează 128 (RUBIN) pentru a debloca",
		"accent": Color(0.18, 0.94, 0.58),
		"bg_color": Color(0.012, 0.024, 0.022),
		"basalt_base": Color(0.042, 0.072, 0.062),
		"vein_color": Color(0.12, 0.95, 0.52),
		"floor_stone": Color(0.010, 0.022, 0.020),
		"floor_glow": Color(0.10, 0.88, 0.48),
		"floor_ring": Color(0.88, 0.74, 0.32),
		"brass_albedo": Color(0.82, 0.68, 0.26),
		"brass_fever": Color(0.20, 1.0, 0.62),
		"ember_color": Color(0.22, 1.0, 0.64),
		"under_light": Color(0.12, 0.88, 0.48),
	},
	"astral": {
		"id": "astral",
		"name": "OBSERVATORUL ASTRAL",
		"desc": "Obsidian stelar, argint lunar și nebuloasă violet.",
		"unlock_tile": 256,
		"unlock_label": "Forjează 256 (SAFIR) pentru a debloca",
		"accent": Color(0.66, 0.44, 1.0),
		"bg_color": Color(0.016, 0.014, 0.032),
		"basalt_base": Color(0.048, 0.046, 0.082),
		"vein_color": Color(0.58, 0.32, 1.0),
		"floor_stone": Color(0.014, 0.012, 0.028),
		"floor_glow": Color(0.48, 0.26, 0.98),
		"floor_ring": Color(0.68, 0.78, 0.96),
		"brass_albedo": Color(0.72, 0.78, 0.88),
		"brass_fever": Color(0.68, 0.42, 1.0),
		"ember_color": Color(0.62, 0.78, 1.0),
		"under_light": Color(0.46, 0.28, 1.0),
	},
}


static func get_theme(theme_id: String) -> Dictionary:
	if THEMES.has(theme_id):
		return THEMES[theme_id]
	return THEMES["volcanic"]


static func is_unlocked(theme_id: String, discovered_tiers: Array[int]) -> bool:
	var t := get_theme(theme_id)
	var req: int = int(t["unlock_tile"])
	if req <= 0:
		return true
	for v in discovered_tiers:
		if v >= req:
			return true
	return false
