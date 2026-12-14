class_name SoundForge
extends Node

## Sintetizator audio procedural PCM: sunete per material (piatră/metal/cristal/aether) + pad ambiental cald.

const MIX_RATE := 44100.0
const PENTATONIC_HZ: Array[float] = [
	261.63, 293.66, 329.63, 392.00, 440.00,
	523.25, 587.33, 659.25, 783.99, 880.00,
	1046.50, 1174.66, 1318.51, 1567.98
]

var muted: bool = false
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _voices: Array[Dictionary] = []
var _noise_seed: int = 1337

# Pad ambiental procedural subtil
var _amb_phase_a: float = 0.0
var _amb_phase_b: float = 0.0
var _amb_phase_c: float = 0.0
var _amb_lfo: float = 0.0
var _ambient_energy: float = 0.0
var _ambient_target: float = 0.35


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = MIX_RATE
	stream.buffer_length = 0.12
	_player.stream = stream
	_player.volume_db = -5.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func toggle_mute() -> bool:
	muted = not muted
	if _player:
		_player.volume_db = -80.0 if muted else -5.0
	return muted


func set_ambient_intensity(level: float) -> void:
	_ambient_target = clampf(level, 0.15, 1.0)


func play_slide() -> void:
	if muted:
		return
	_add_voice({
		"type": "noise",
		"freq": 230.0,
		"freq_end": 115.0,
		"dur": 0.062,
		"amp": 0.10,
		"t": 0.0,
		"phase": 0.0,
	})


func play_merge(tier_index: int, combo_index: int, is_overforge: bool, is_impact: bool, sound_kind: String = "metal") -> void:
	if muted:
		return
	var note_idx: int = clampi(tier_index + combo_index, 0, PENTATONIC_HZ.size() - 1)
	var base_hz: float = PENTATONIC_HZ[note_idx]

	if sound_kind == "stone":
		_add_voice({"type": "sine", "freq": base_hz * 0.5, "freq_end": base_hz * 0.38, "dur": 0.18, "amp": 0.28, "t": 0.0, "phase": 0.0})
		_add_voice({"type": "noise", "freq": 420.0, "freq_end": 140.0, "dur": 0.09, "amp": 0.14, "t": 0.0, "phase": 0.0})
	elif sound_kind == "gem":
		_add_voice({"type": "crystal", "freq": base_hz * 1.5, "freq_end": base_hz * 1.504, "dur": 0.56, "amp": 0.22, "t": 0.0, "phase": 0.0})
		_add_voice({"type": "sine", "freq": base_hz * 3.0, "freq_end": base_hz * 3.0, "dur": 0.30, "amp": 0.09, "t": 0.0, "phase": 0.0})
	elif sound_kind == "aether":
		_add_voice({"type": "crystal", "freq": base_hz, "freq_end": base_hz * 1.005, "dur": 0.72, "amp": 0.22, "t": 0.0, "phase": 0.0})
		_add_voice({"type": "bell", "freq": base_hz * 1.5, "freq_end": base_hz * 1.5, "dur": 0.65, "amp": 0.15, "t": -0.025, "phase": 0.0})
		_add_voice({"type": "sine", "freq": base_hz * 2.0, "freq_end": base_hz * 2.0, "dur": 0.55, "amp": 0.11, "t": -0.05, "phase": 0.0})
	else:
		# metal
		_add_voice({"type": "bell", "freq": base_hz, "freq_end": base_hz * 1.003, "dur": 0.44 if not is_overforge else 0.65, "amp": 0.24, "t": 0.0, "phase": 0.0})
		_add_voice({"type": "sine", "freq": base_hz * 2.0, "freq_end": base_hz * 2.0, "dur": 0.22, "amp": 0.10, "t": 0.0, "phase": 0.0})

	if is_impact:
		_add_voice({"type": "sine", "freq": 135.0, "freq_end": 46.0, "dur": 0.19, "amp": 0.34, "t": 0.0, "phase": 0.0})

	if is_overforge:
		_add_voice({"type": "bell", "freq": base_hz * 1.5, "freq_end": base_hz * 1.5, "dur": 0.58, "amp": 0.16, "t": 0.0, "phase": 0.0})


func play_slag_shatter() -> void:
	if muted:
		return
	_add_voice({"type": "sine", "freq": 165.0, "freq_end": 42.0, "dur": 0.24, "amp": 0.34, "t": 0.0, "phase": 0.0})
	_add_voice({"type": "noise", "freq": 780.0, "freq_end": 150.0, "dur": 0.18, "amp": 0.22, "t": 0.0, "phase": 0.0})


func play_catalyst_open() -> void:
	if muted:
		return
	var chord := [392.0, 493.88, 587.33, 783.99]
	for i in range(chord.size()):
		_add_voice({
			"type": "crystal",
			"freq": chord[i],
			"freq_end": chord[i],
			"dur": 0.72,
			"amp": 0.14,
			"t": -float(i) * 0.055,
			"phase": 0.0,
		})


func play_catalyst_pick() -> void:
	if muted:
		return
	_add_voice({"type": "bell", "freq": 523.25, "freq_end": 523.25, "dur": 0.45, "amp": 0.20, "t": 0.0, "phase": 0.0})
	_add_voice({"type": "bell", "freq": 783.99, "freq_end": 783.99, "dur": 0.55, "amp": 0.18, "t": -0.06, "phase": 0.0})
	_add_voice({"type": "crystal", "freq": 1046.50, "freq_end": 1046.50, "dur": 0.65, "amp": 0.15, "t": -0.12, "phase": 0.0})


func play_discovery_fanfare() -> void:
	if muted:
		return
	var notes := [523.25, 659.25, 783.99, 1046.50, 1318.51]
	for i in range(notes.size()):
		_add_voice({
			"type": "crystal",
			"freq": notes[i],
			"freq_end": notes[i] * 1.003,
			"dur": 0.72,
			"amp": 0.15,
			"t": -float(i) * 0.055,
			"phase": 0.0,
		})


func play_contract_complete() -> void:
	if muted:
		return
	_add_voice({"type": "bell", "freq": 659.25, "freq_end": 659.25, "dur": 0.36, "amp": 0.20, "t": 0.0, "phase": 0.0})
	_add_voice({"type": "crystal", "freq": 987.77, "freq_end": 987.77, "dur": 0.52, "amp": 0.18, "t": -0.07, "phase": 0.0})


func play_hammer_smash() -> void:
	if muted:
		return
	_add_voice({"type": "sine", "freq": 180.0, "freq_end": 38.0, "dur": 0.28, "amp": 0.38, "t": 0.0, "phase": 0.0})
	_add_voice({"type": "noise", "freq": 900.0, "freq_end": 180.0, "dur": 0.22, "amp": 0.22, "t": 0.0, "phase": 0.0})


func play_gameover() -> void:
	if muted:
		return
	var notes := [392.0, 349.23, 293.66, 220.0]
	for i in range(notes.size()):
		_add_voice({
			"type": "bell",
			"freq": notes[i],
			"freq_end": notes[i] * 0.98,
			"dur": 0.65,
			"amp": 0.18,
			"t": -float(i) * 0.12,
			"phase": 0.0,
		})


func _add_voice(v: Dictionary) -> void:
	if _voices.size() > 26:
		_voices.pop_front()
	_voices.append(v)


func _next_noise() -> float:
	_noise_seed = (_noise_seed * 1664525 + 1013904223) & 0x7FFFFFFF
	return (float(_noise_seed) / 1073741824.0) - 1.0


func _process(delta: float) -> void:
	_ambient_energy = lerpf(_ambient_energy, _ambient_target, minf(1.0, delta * 1.5))

	if _playback == null:
		return
	var frames_available := _playback.get_frames_available()
	if frames_available <= 0:
		return

	var dt := 1.0 / MIX_RATE
	var frames_to_fill := mini(frames_available, 1024)

	for _f in range(frames_to_fill):
		var sample := 0.0

		# Pad ambiental cald și discret (C2 + G2 + D3 care respiră lent)
		if not muted:
			_amb_lfo += 0.18 * TAU * dt
			_amb_phase_a += 65.41 * TAU * dt
			_amb_phase_b += 98.00 * TAU * dt
			_amb_phase_c += 146.83 * TAU * dt
			if _amb_phase_a > TAU:
				_amb_phase_a -= TAU
			if _amb_phase_b > TAU:
				_amb_phase_b -= TAU
			if _amb_phase_c > TAU:
				_amb_phase_c -= TAU
			var breathe := 0.65 + 0.35 * sin(_amb_lfo)
			var pad := (sin(_amb_phase_a) * 0.55 + sin(_amb_phase_b) * 0.30 + sin(_amb_phase_c) * 0.15 * _ambient_energy)
			sample += pad * 0.028 * breathe * (0.6 + 0.4 * _ambient_energy)

		var i := _voices.size() - 1
		while i >= 0:
			var v: Dictionary = _voices[i]
			var t: float = v["t"]
			var dur: float = v["dur"]
			v["t"] = t + dt
			if t < 0.0:
				i -= 1
				continue
			if t >= dur:
				_voices.remove_at(i)
				i -= 1
				continue

			var p := t / dur
			var env := minf(t / 0.006, 1.0) * pow(1.0 - p, 2.1)
			var freq: float = lerpf(v["freq"], v["freq_end"], p)
			var phase: float = v["phase"] + freq * TAU * dt
			v["phase"] = phase

			var s := 0.0
			var vtype: String = v["type"]
			if vtype == "sine":
				s = sin(phase)
			elif vtype == "bell":
				s = sin(phase) * 0.72 + sin(phase * 2.0) * 0.20 + sin(phase * 2.756) * 0.08 * (1.0 - p)
			elif vtype == "crystal":
				s = sin(phase) * 0.64 + sin(phase * 2.0) * 0.24 + sin(phase * 3.0) * 0.12 * (1.0 - p)
			elif vtype == "noise":
				s = _next_noise() * sin(phase) * 0.85

			sample += s * env * float(v["amp"])
			i -= 1

		sample = clampf(tanh(sample), -0.95, 0.95)
		_playback.push_frame(Vector2(sample, sample))
