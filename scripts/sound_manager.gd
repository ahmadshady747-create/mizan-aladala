extends Node
## SoundManager — مولّد ومشغّل المؤثرات الصوتية لقاعة المحكمة بالكود فقط (بلا ملفات خارجية، بلا موسيقى، بلا عشوائية)
## الأصوات الستة: gavel (طرقة مطرقة)، paper (حفيف ورق)، footsteps (خطوات)، murmur (همهمة القاعة)، click (زر)، objection (نغمة اعتراض).

const SAMPLE_RATE := 22050
const SOUND_KEYS := ["gavel", "paper", "footsteps", "murmur", "click", "objection"]

var streams: Dictionary = {}
var players: Array = []
var muted: bool = false


func _ready() -> void:
	for i in range(4):
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	_build_all_sounds()


func set_muted(m: bool) -> void:
	muted = m
	if muted:
		for p_var in players:
			var p := p_var as AudioStreamPlayer
			if p != null and p.playing:
				p.stop()


func is_muted() -> bool:
	return muted


func has_all_sounds() -> bool:
	for k in SOUND_KEYS:
		if not streams.has(k):
			return false
		var st: AudioStreamWAV = streams[k]
		if st == null or st.data.size() < 200:
			return false
	return true


func play(key: String, vol_db: float = -6.0) -> void:
	if muted or not streams.has(key):
		return
	for p_var in players:
		var p := p_var as AudioStreamPlayer
		if p != null and not p.playing:
			p.stream = streams[key]
			p.volume_db = vol_db
			p.play()
			return
	if not players.is_empty():
		var p0 := players[0] as AudioStreamPlayer
		p0.stream = streams[key]
		p0.volume_db = vol_db
		p0.play()


func _build_all_sounds() -> void:
	streams["gavel"] = _synth_gavel()
	streams["paper"] = _synth_paper()
	streams["footsteps"] = _synth_footsteps()
	streams["murmur"] = _synth_murmur()
	streams["click"] = _synth_click()
	streams["objection"] = _synth_objection()


func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v: int = clampi(int(round(samples[i] * 32767.0)), -32767, 32767)
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


# ضوضاء حتمية بالكامل (بلا عشوائية) عبر توافقيات متداخلة
func _det_noise(idx: int) -> float:
	var t: float = float(idx)
	return (sin(t * 0.713) + sin(t * 1.931) + sin(t * 3.417) + sin(t * 5.873)) * 0.25


func _synth_gavel() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.28)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = exp(-t * 19.0)
		var wood: float = sin(TAU * 155.0 * t) * 0.55 + sin(TAU * 318.0 * t) * 0.30 + sin(TAU * 640.0 * t) * 0.15
		var crack: float = _det_noise(i) * exp(-t * 55.0) * 0.45
		out[i] = clampf((wood + crack) * env * 0.85, -1.0, 1.0)
	return _make_wav(out)


func _synth_paper() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.18)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = sin(clampf(t / 0.18, 0.0, 1.0) * PI)
		var rustle: float = _det_noise(i) * 0.6 + _det_noise(i * 3) * 0.4
		out[i] = clampf(rustle * env * 0.28, -1.0, 1.0)
	return _make_wav(out)


func _synth_footsteps() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.42)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var s: float = 0.0
		for step_t in [0.02, 0.22]:
			var dt: float = t - step_t
			if dt >= 0.0 and dt < 0.12:
				var env: float = exp(-dt * 32.0)
				s += (sin(TAU * 110.0 * dt) * 0.65 + _det_noise(i) * 0.35) * env
		out[i] = clampf(s * 0.55, -1.0, 1.0)
	return _make_wav(out)


func _synth_murmur() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.65)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = sin(clampf(t / 0.65, 0.0, 1.0) * PI)
		var voices: float = sin(TAU * 142.0 * t) * 0.25 + sin(TAU * 196.0 * t) * 0.22 + sin(TAU * 255.0 * t) * 0.18 + _det_noise(i) * 0.20
		var swell: float = 0.7 + 0.3 * sin(TAU * 4.5 * t)
		out[i] = clampf(voices * swell * env * 0.25, -1.0, 1.0)
	return _make_wav(out)


func _synth_click() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.055)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = exp(-t * 75.0)
		var tone: float = sin(TAU * 540.0 * t) * 0.6 + sin(TAU * 1080.0 * t) * 0.4
		out[i] = clampf(tone * env * 0.35, -1.0, 1.0)
	return _make_wav(out)


func _synth_objection() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.34)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = exp(-t * 8.5)
		var chime: float = sin(TAU * 523.25 * t) * 0.45 + sin(TAU * 659.25 * t) * 0.35 + sin(TAU * 783.99 * t) * 0.20
		out[i] = clampf(chime * env * 0.65, -1.0, 1.0)
	return _make_wav(out)
