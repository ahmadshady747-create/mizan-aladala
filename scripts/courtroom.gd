extends Node3D
## Courtroom — قاعة المحكمة ثلاثية الأبعاد (الإصدار 1.4.9 — استدعاء الشاهد الثاني والمقابلة المباشرة بين شهادتين)
## صفر عشوائية، صفر صوت.

const HumanChar = preload("res://scripts/human_character.gd")
const MatLib = preload("res://scripts/material_lib.gd")

var camera: Camera3D
var characters: Dictionary = {}
var cam_target_pos: Vector3 = Vector3(0, 2.35, 6.8)
var cam_target_look: Vector3 = Vector3(0, 1.35, -2.6)
var speaking: String = ""
var shake_timer: float = 0.0
var shake_amp: float = 0.0
var scale_beam_pivot: Node3D = null
var cam_sequence: Array = []
var cam_seq_timer: float = 0.0
var cam_final_preset: String = "wide"
var speaker_spot: OmniLight3D = null
var speaker_spot_target: Vector3 = Vector3(0.0, 2.3, -4.5)
var exhibit_anchor: Node3D = null
var exhibit_prop_node: Node3D = null
var exhibit_spot: SpotLight3D = null
var exhibit_rim_light: OmniLight3D = null
var active_exhibit_title: String = ""
var active_exhibit_desc: String = ""
var exhibit_spin_acc: float = 0.0
var judge_standing: bool = false
var verdict_ceremony_active: bool = false
const JUDGE_BASE_Y := 0.42
const JUDGE_STAND_Y := 0.66
var judge_disposition: int = 0
var prosecutor_pressure: int = 0
var jury_lean: int = 0
var active_lawyer_tone: String = "calm"
var second_witness_active: bool = false

const PRESETS := {
	"wide": [Vector3(0.0, 2.45, 6.8), Vector3(0.0, 1.35, -2.4)],
	"judge": [Vector3(0.0, 2.02, -3.25), Vector3(0.0, 1.82, -4.9)],
	"witness": [Vector3(2.55, 1.82, -2.05), Vector3(3.55, 1.66, -3.35)],
	"witness_closeup": [Vector3(2.90, 1.78, -2.42), Vector3(3.55, 1.68, -3.35)],
	"lawyer": [Vector3(-1.95, 1.76, 1.45), Vector3(-2.95, 1.56, 0.05)],
	"lawyer_objection": [Vector3(-2.05, 1.72, 1.25), Vector3(-2.95, 1.54, 0.05)],
	"prosecutor": [Vector3(1.95, 1.76, 1.45), Vector3(2.95, 1.56, 0.05)],
	"defendant": [Vector3(0.0, 1.78, 3.85), Vector3(0.0, 1.56, 2.4)],
	"bailiff": [Vector3(1.45, 1.88, -2.85), Vector3(2.15, 1.65, -4.45)],
	"exhibit": [Vector3(-0.35, 2.04, -2.65), Vector3(-0.35, 1.70, -3.85)],
	"jury": [Vector3(-1.85, 2.15, 2.25), Vector3(-6.20, 1.25, 1.40)],
	"confrontation": [Vector3(1.65, 1.92, -1.25), Vector3(3.05, 1.56, -3.15)],
	"verdict_ceremony": [Vector3(0.0, 2.28, -2.55), Vector3(0.0, 2.08, -4.92)],
}

const CAST_ORDER := [
	{"key": "judge", "role_ar": "القاضي", "default_name": "رئيس المحكمة"},
	{"key": "prosecutor", "role_ar": "المدعي العام", "default_name": "النيابة العامة"},
	{"key": "lawyer", "role_ar": "محامي الدفاع", "default_name": "الدفاع"},
	{"key": "witness", "role_ar": "الشاهد", "default_name": "الشاهد"},
	{"key": "defendant", "role_ar": "الموكّل", "default_name": "المتهم"},
	{"key": "bailiff", "role_ar": "حاجب المحكمة", "default_name": "حاجب المحكمة"},
]

const FEMALE_KEYWORDS := ["سلمى", "ليلى", "سارة", "ندى", "مريم", "دلال", "نورة", "رنا", "سحر", "سلوى", "هدى", "رغد", "ميسم", "عبير", "لينا", "موظفة", "سكرتيرة", "خادمة", "جارة", "مرمّمة", "منظّمة", "خبيرة", "مديرة"]


func _ready() -> void:
	_build()


func _process(delta: float) -> void:
	if exhibit_prop_node != null and visible:
		exhibit_spin_acc += delta
		exhibit_prop_node.rotation.y = exhibit_spin_acc * 0.85
		exhibit_prop_node.position.y = 0.08 + sin(exhibit_spin_acc * 2.4) * 0.014

	if speaker_spot != null and visible:
		speaker_spot.position = speaker_spot.position.lerp(speaker_spot_target, 0.14)
	if characters.has("judge") and visible:
		var j_node: Node3D = characters["judge"]
		var target_y: float = JUDGE_STAND_Y if judge_standing else JUDGE_BASE_Y
		j_node.position.y = lerpf(j_node.position.y, target_y, clampf(delta * 5.0, 0.0, 1.0))

	if not cam_sequence.is_empty():
		cam_seq_timer -= delta
		if cam_seq_timer <= 0.0:
			cam_sequence.remove_at(0)
			if cam_sequence.is_empty():
				_apply_camera_preset(cam_final_preset)
			else:
				var nxt: Dictionary = cam_sequence[0]
				cam_seq_timer = float(nxt.get("dur", 0.55))
				_apply_camera_preset(String(nxt.get("preset", "wide")))

	if camera != null and visible:
		var desired_pos: Vector3 = cam_target_pos
		if shake_timer > 0.0:
			shake_timer = maxf(0.0, shake_timer - delta)
			var decay: float = shake_timer / 0.35
			desired_pos.x += sin(shake_timer * 42.0) * shake_amp * decay
			desired_pos.y += cos(shake_timer * 35.0) * shake_amp * 0.6 * decay
		var lerp_spd: float = 0.18 if not cam_sequence.is_empty() else 0.09
		camera.position = camera.position.lerp(desired_pos, lerp_spd)
		camera.look_at(cam_target_look, Vector3.UP)


func _apply_camera_preset(who: String) -> void:
	var p: Array = PRESETS.get(who, PRESETS["wide"])
	cam_target_pos = p[0]
	cam_target_look = p[1]


func focus_on(who: String, force: bool = false) -> void:
	cam_final_preset = who
	if force:
		cam_sequence.clear()
		cam_seq_timer = 0.0
	if cam_sequence.is_empty():
		_apply_camera_preset(who)


func queue_camera_sequence(steps: Array, final_preset: String = "") -> void:
	if steps.is_empty():
		return
	cam_sequence = steps.duplicate(true)
	cam_final_preset = final_preset if not final_preset.is_empty() else String(steps[steps.size() - 1].get("preset", "wide"))
	var first: Dictionary = cam_sequence[0]
	cam_seq_timer = float(first.get("dur", 0.60))
	_apply_camera_preset(String(first.get("preset", "wide")))


func has_active_camera_sequence() -> bool:
	return not cam_sequence.is_empty()


func trigger_camera_shake(intensity: float = 0.07) -> void:
	shake_timer = 0.35
	shake_amp = intensity


func set_momentum_tilt(momentum: float) -> void:
	if scale_beam_pivot != null:
		var norm: float = clampf((momentum - 50.0) / 50.0, -1.0, 1.0)
		scale_beam_pivot.rotation_degrees.z = norm * 11.0


func set_speaking(who: String) -> void:
	speaking = who
	for key in characters.keys():
		var ch: Node3D = characters[key]
		ch.set_speaking(key == who)
	if characters.has(who):
		var ch_active: Node3D = characters[who]
		speaker_spot_target = ch_active.position + Vector3(0.0, 2.25, 0.55)


func set_expression(who: String, expr: String) -> void:
	if characters.has(who):
		characters[who].set_expression(expr)


func trigger_objection(who: String = "lawyer") -> void:
	if characters.has(who):
		characters[who].trigger_objection_gesture()
	trigger_camera_shake(0.085)
	if who == "lawyer":
		queue_camera_sequence([
			{"preset": "lawyer_objection", "dur": 0.65},
			{"preset": "judge", "dur": 0.50},
			{"preset": "prosecutor", "dur": 0.45},
			{"preset": "witness_closeup", "dur": 0.65},
		], "witness_closeup")
	elif who == "prosecutor":
		queue_camera_sequence([
			{"preset": "prosecutor", "dur": 0.65},
			{"preset": "judge", "dur": 0.50},
			{"preset": "lawyer", "dur": 0.55},
		], "lawyer")


func reset_trial_mood() -> void:
	judge_disposition = 0
	prosecutor_pressure = 0
	jury_lean = 0
	active_lawyer_tone = "calm"
	hide_second_witness()
	if speaker_spot != null:
		speaker_spot.light_color = Color(1.0, 0.92, 0.74)


func set_lawyer_tone(tone: String) -> void:
	if tone in ["calm", "firm", "dramatic"]:
		active_lawyer_tone = tone
	else:
		active_lawyer_tone = "calm"
	if speaker_spot != null:
		if active_lawyer_tone == "calm":
			speaker_spot.light_color = Color(0.92, 0.96, 1.0)
		elif active_lawyer_tone == "firm":
			speaker_spot.light_color = Color(1.0, 0.90, 0.68)
		else:
			speaker_spot.light_color = Color(1.0, 0.80, 0.56)


func get_lawyer_tone_ar() -> String:
	if active_lawyer_tone == "firm":
		return "حازم"
	elif active_lawyer_tone == "dramatic":
		return "مسرحي"
	return "هادئ"


func adjust_courtroom_mood(judge_delta: int, prosecutor_delta: int) -> void:
	judge_disposition = clampi(judge_disposition + judge_delta, -20, 20)
	prosecutor_pressure = clampi(prosecutor_pressure + prosecutor_delta, 0, 100)


func adjust_jury_lean(delta: int) -> void:
	jury_lean = clampi(jury_lean + delta, -20, 20)


func get_jury_mood_ar() -> String:
	if jury_lean >= 10:
		return "مقتنعة بالبراءة"
	elif jury_lean >= 2:
		return "تميل للدفاع"
	elif jury_lean <= -10:
		return "متشددة ضد الدفاع"
	elif jury_lean <= -3:
		return "تميل للاتهام"
	return "مترددة"


func get_judge_mood_ar() -> String:
	if judge_disposition >= 10:
		return "مقتنع"
	elif judge_disposition >= 2:
		return "منصت"
	elif judge_disposition <= -10:
		return "متحفظ"
	elif judge_disposition <= -3:
		return "حذر"
	return "محايد"


func get_prosecutor_mood_ar() -> String:
	if prosecutor_pressure >= 75:
		return "محاصَر"
	elif prosecutor_pressure >= 45:
		return "مرتبك"
	elif prosecutor_pressure >= 20:
		return "متحفّز"
	return "متماسك"


func get_courtroom_mood() -> Dictionary:
	return {
		"judge_disposition": judge_disposition,
		"judge_mood_ar": get_judge_mood_ar(),
		"prosecutor_pressure": prosecutor_pressure,
		"prosecutor_mood_ar": get_prosecutor_mood_ar(),
		"jury_lean": jury_lean,
		"jury_mood_ar": get_jury_mood_ar(),
		"lawyer_tone": active_lawyer_tone,
		"lawyer_tone_ar": get_lawyer_tone_ar(),
	}


func is_second_witness_active() -> bool:
	return second_witness_active


func hide_second_witness() -> void:
	second_witness_active = false
	if characters.has("witness2"):
		characters["witness2"].visible = false


func summon_second_witness(w_name: String, w_role: String) -> void:
	var w_txt: String = w_name + " " + w_role
	var w_fem: bool = _is_female_name(w_txt)
	var prof: Dictionary = classify_witness_profession(w_txt)
	var w_suit: Color = prof["suit"]
	if String(prof["tag"]) == "civilian":
		var palette := [Color(0.26, 0.32, 0.24), Color(0.34, 0.24, 0.28), Color(0.22, 0.28, 0.36), Color(0.36, 0.30, 0.20)]
		w_suit = palette[(w_name.length() + 1) % palette.size()]
	if characters.has("witness2"):
		characters["witness2"].configure({
			"model_id": "casual_female" if w_fem else "lis",
			"role": "witness",
			"display_name": w_name if not w_name.is_empty() else "الشاهد الثاني",
			"wardrobe_tag": String(prof["tag"]),
			"wardrobe_label_ar": String(prof["label_ar"]),
			"skin": Color(0.79, 0.61, 0.47) if (w_name.length() % 2 == 0) else Color(0.84, 0.67, 0.52),
			"hair": Color(0.42, 0.41, 0.40) if ("عم" in w_txt or "جد" in w_txt or "مستشار" in w_txt) else Color(0.15, 0.12, 0.10),
			"suit": w_suit,
			"shirt": prof["shirt"],
			"tie": prof["tie"],
			"outfit": String(prof["outfit"]),
			"hairstyle": "bun" if w_fem else "parted",
			"hijab": w_fem and (w_name.length() % 2 == 0),
			"hijab_color": Color(0.26, 0.24, 0.34),
			"female": w_fem,
		}, 1.9)
		characters["witness2"].visible = true
		characters["witness2"].set_expression("neutral")
	second_witness_active = true
	queue_camera_sequence([
		{"preset": "judge", "dur": 0.45},
		{"preset": "confrontation", "dur": 0.70},
	], "confrontation")


func trigger_confrontation_sequence(success: bool, tone: String) -> void:
	set_lawyer_tone(tone)
	if success:
		if characters.has("lawyer"):
			characters["lawyer"].trigger_objection_gesture()
		set_expression("lawyer", "confident")
		set_expression("witness", "scared")
		if characters.has("witness2"):
			set_expression("witness2", "nervous")
		set_expression("prosecutor", "angry")
		set_expression("judge", "confident")
		set_expression("defendant", "confident")
		trigger_nod("judge")
		trigger_reaction("witness")
		trigger_camera_shake(0.075)
		queue_camera_sequence([
			{"preset": "lawyer_objection", "dur": 0.50},
			{"preset": "confrontation", "dur": 0.75},
			{"preset": "judge", "dur": 0.50},
			{"preset": "prosecutor", "dur": 0.45},
		], "confrontation")
	else:
		set_expression("lawyer", "nervous")
		set_expression("witness", "confident")
		if characters.has("witness2"):
			set_expression("witness2", "neutral")
		set_expression("prosecutor", "confident")
		set_expression("judge", "angry")
		set_expression("defendant", "scared")
		trigger_reaction("lawyer")
		trigger_camera_shake(0.05)
		queue_camera_sequence([
			{"preset": "judge", "dur": 0.55},
			{"preset": "confrontation", "dur": 0.60},
			{"preset": "lawyer", "dur": 0.50},
		], "judge")


func trigger_closing_showcase(success: bool, tone: String) -> void:
	set_lawyer_tone(tone)
	if success:
		if characters.has("lawyer"):
			characters["lawyer"].trigger_objection_gesture()
		set_expression("lawyer", "confident")
		set_expression("judge", "confident")
		set_expression("prosecutor", "nervous")
		set_expression("defendant", "confident")
		trigger_nod("judge")
		trigger_reaction("prosecutor")
		trigger_camera_shake(0.06)
		queue_camera_sequence([
			{"preset": "lawyer", "dur": 0.55},
			{"preset": "jury", "dur": 0.65},
			{"preset": "judge", "dur": 0.55},
			{"preset": "prosecutor", "dur": 0.45},
		], "judge")
	else:
		set_expression("lawyer", "nervous")
		set_expression("judge", "angry")
		set_expression("prosecutor", "confident")
		set_expression("defendant", "scared")
		trigger_reaction("lawyer")
		trigger_camera_shake(0.05)
		queue_camera_sequence([
			{"preset": "judge", "dur": 0.60},
			{"preset": "jury", "dur": 0.55},
			{"preset": "lawyer", "dur": 0.55},
		], "judge")


func trigger_tone_reaction(tone: String, interrupter: String, positive_outcome: bool) -> void:
	set_lawyer_tone(tone)
	if tone == "calm":
		set_expression("lawyer", "confident")
		set_expression("judge", "confident" if positive_outcome else "neutral")
		set_expression("prosecutor", "neutral" if positive_outcome else "confident")
		trigger_nod("judge")
		queue_camera_sequence([
			{"preset": "lawyer", "dur": 0.55},
			{"preset": "judge", "dur": 0.55},
		], "judge" if interrupter == "judge" else "lawyer")
	elif tone == "firm":
		if characters.has("lawyer"):
			characters["lawyer"].trigger_objection_gesture()
		set_expression("lawyer", "confident")
		set_expression("prosecutor", "nervous" if positive_outcome else "angry")
		set_expression("judge", "confident" if positive_outcome else "neutral")
		trigger_reaction("prosecutor")
		if positive_outcome:
			trigger_nod("judge")
		trigger_camera_shake(0.055)
		queue_camera_sequence([
			{"preset": "lawyer_objection", "dur": 0.55},
			{"preset": "prosecutor", "dur": 0.50},
			{"preset": "judge", "dur": 0.50},
		], "prosecutor" if interrupter == "prosecutor" else "judge")
	else:
		if characters.has("lawyer"):
			characters["lawyer"].trigger_objection_gesture()
		set_expression("lawyer", "confident" if positive_outcome else "nervous")
		set_expression("judge", "confident" if positive_outcome else "angry")
		set_expression("prosecutor", "angry" if positive_outcome else "confident")
		trigger_reaction("prosecutor" if positive_outcome else "lawyer")
		trigger_camera_shake(0.08)
		queue_camera_sequence([
			{"preset": "lawyer_objection", "dur": 0.50},
			{"preset": "wide", "dur": 0.45},
			{"preset": "judge", "dur": 0.55},
			{"preset": "prosecutor", "dur": 0.45},
		], "judge")


static func classify_exhibit_kind(ev_title: String, ev_desc: String = "") -> String:
	var txt: String = ev_title + " " + ev_desc
	if "كاميرا" in txt or "هاتف" in txt or "تسجيل" in txt or "حاسوب" in txt or "قرص" in txt or "رسالة" in txt or "بريد" in txt:
		return "digital"
	elif "مفتاح" in txt or "خاتم" in txt or "شارة" in txt or "ساعة" in txt or "أداة" in txt or "مقبض" in txt or "قفل" in txt:
		return "metal"
	elif "عينة" in txt or "مختبر" in txt or "سم" in txt or "دواء" in txt or "تحليل" in txt or "بصمات" in txt or "قارورة" in txt:
		return "forensic"
	return "document"


static func build_exhibit_mesh(ev_title: String, ev_desc: String, parent_node: Node3D) -> String:
	var kind: String = classify_exhibit_kind(ev_title, ev_desc)
	var gold_mat := MatLib.brass(Color(0.92, 0.74, 0.28))
	var dark_mat := MatLib.leather(Color(0.14, 0.12, 0.14))
	var paper_mat := MatLib.fabric(Color(0.95, 0.92, 0.84), 0.72, 1.0)
	var accent_mat := MatLib.silk(Color(0.62, 0.14, 0.16))
	if kind == "digital":
		var body := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.16, 0.025, 0.24)
		body.mesh = bm
		body.material_override = dark_mat
		parent_node.add_child(body)
		var screen := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.13, 0.028, 0.19)
		screen.mesh = sm
		var scr_mat := StandardMaterial3D.new()
		scr_mat.albedo_color = Color(0.22, 0.48, 0.68)
		scr_mat.emission_enabled = true
		scr_mat.emission = Color(0.25, 0.55, 0.78)
		scr_mat.emission_energy_multiplier = 0.45
		screen.material_override = scr_mat
		parent_node.add_child(screen)
		var bezel := MeshInstance3D.new()
		var bzm := CylinderMesh.new()
		bzm.top_radius = 0.014
		bzm.bottom_radius = 0.014
		bzm.height = 0.030
		bezel.mesh = bzm
		bezel.position = Vector3(0.0, 0.002, -0.105)
		bezel.material_override = gold_mat
		parent_node.add_child(bezel)
	elif kind == "metal":
		var ring := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.065
		rm.bottom_radius = 0.065
		rm.height = 0.024
		ring.mesh = rm
		ring.material_override = gold_mat
		parent_node.add_child(ring)
		var shaft := MeshInstance3D.new()
		var shm := BoxMesh.new()
		shm.size = Vector3(0.03, 0.022, 0.18)
		shaft.mesh = shm
		shaft.position = Vector3(0.0, 0.0, 0.11)
		shaft.material_override = gold_mat
		parent_node.add_child(shaft)
		var tooth := MeshInstance3D.new()
		var tm := BoxMesh.new()
		tm.size = Vector3(0.045, 0.020, 0.035)
		tooth.mesh = tm
		tooth.position = Vector3(0.022, 0.0, 0.17)
		tooth.material_override = gold_mat
		parent_node.add_child(tooth)
	elif kind == "forensic":
		var vial := MeshInstance3D.new()
		var vm := CylinderMesh.new()
		vm.top_radius = 0.045
		vm.bottom_radius = 0.045
		vm.height = 0.18
		vial.mesh = vm
		var glass_mat := StandardMaterial3D.new()
		glass_mat.albedo_color = Color(0.28, 0.66, 0.58)
		glass_mat.roughness = 0.18
		vial.material_override = glass_mat
		parent_node.add_child(vial)
		var cap := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.048
		cm.bottom_radius = 0.048
		cm.height = 0.035
		cap.mesh = cm
		cap.position = Vector3(0.0, 0.105, 0.0)
		cap.material_override = accent_mat
		parent_node.add_child(cap)
		var tag_band := MeshInstance3D.new()
		var tbm := CylinderMesh.new()
		tbm.top_radius = 0.047
		tbm.bottom_radius = 0.047
		tbm.height = 0.045
		tag_band.mesh = tbm
		tag_band.material_override = paper_mat
		parent_node.add_child(tag_band)
	else:
		var folder := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(0.24, 0.028, 0.30)
		folder.mesh = fm
		folder.material_override = accent_mat
		parent_node.add_child(folder)
		var sheet := MeshInstance3D.new()
		var shm := BoxMesh.new()
		shm.size = Vector3(0.21, 0.032, 0.27)
		sheet.mesh = shm
		sheet.material_override = paper_mat
		parent_node.add_child(sheet)
		var seal := MeshInstance3D.new()
		var slm := CylinderMesh.new()
		slm.top_radius = 0.032
		slm.bottom_radius = 0.032
		slm.height = 0.038
		seal.mesh = slm
		seal.position = Vector3(0.05, 0.005, 0.07)
		seal.material_override = gold_mat
		parent_node.add_child(seal)
	return kind


func show_exhibit_prop(ev_title: String, ev_desc: String = "") -> void:
	clear_exhibit_prop()
	if exhibit_anchor == null:
		return
	active_exhibit_title = ev_title
	active_exhibit_desc = ev_desc
	exhibit_spin_acc = 0.0
	exhibit_prop_node = Node3D.new()
	exhibit_prop_node.position = Vector3(0.0, 0.08, 0.0)
	exhibit_anchor.add_child(exhibit_prop_node)
	build_exhibit_mesh(ev_title, ev_desc, exhibit_prop_node)
	if exhibit_spot != null:
		exhibit_spot.visible = true
	if exhibit_rim_light != null:
		exhibit_rim_light.visible = true
	speaker_spot_target = Vector3(-0.35, 2.45, -3.55)


func clear_exhibit_prop() -> void:
	active_exhibit_title = ""
	active_exhibit_desc = ""
	if exhibit_spot != null:
		exhibit_spot.visible = false
	if exhibit_rim_light != null:
		exhibit_rim_light.visible = false
	if exhibit_prop_node != null:
		exhibit_prop_node.queue_free()
		exhibit_prop_node = null


func get_active_exhibit_title() -> String:
	return active_exhibit_title


func get_active_exhibit_info() -> Dictionary:
	return {
		"title": active_exhibit_title,
		"desc": active_exhibit_desc,
		"lit": exhibit_spot != null and exhibit_spot.visible and exhibit_rim_light != null and exhibit_rim_light.visible,
	}


func start_verdict_ceremony(won: bool) -> void:
	verdict_ceremony_active = true
	judge_standing = true
	clear_exhibit_prop()
	if characters.has("judge"):
		characters["judge"].position.y = JUDGE_STAND_Y
		characters["judge"].set_expression("confident" if won else "angry")
		characters["judge"].trigger_nod_gesture()
	speaker_spot_target = Vector3(0.0, 2.85, -4.45)
	focus_on("verdict_ceremony", true)


func reset_verdict_ceremony() -> void:
	verdict_ceremony_active = false
	judge_standing = false
	if characters.has("judge"):
		characters["judge"].position.y = JUDGE_BASE_Y


func is_verdict_ceremony_active() -> bool:
	return verdict_ceremony_active


func trigger_nod(who: String = "judge") -> void:
	if characters.has(who):
		characters[who].trigger_nod_gesture()


func trigger_reaction(who: String = "witness") -> void:
	if characters.has(who):
		characters[who].trigger_react_gesture()


func set_witness_stressed(stressed: bool) -> void:
	if characters.has("witness"):
		characters["witness"].set_stressed(stressed)


func get_character(who: String) -> Node3D:
	return characters.get(who, null)


func get_session_parties() -> Array:
	var out: Array = []
	for item in CAST_ORDER:
		var k: String = String(item["key"])
		var ch: Node3D = characters.get(k, null)
		var dname: String = String(item["default_name"])
		var expr_ar: String = "هادئ"
		var w_ar: String = "الزي الرسمي"
		if ch != null:
			if not String(ch.display_name).is_empty():
				dname = String(ch.display_name)
			expr_ar = ch.get_expression_ar()
			w_ar = ch.get_wardrobe_label_ar()
		var mood_ar: String = ""
		if k == "judge":
			mood_ar = get_judge_mood_ar()
		elif k == "prosecutor":
			mood_ar = get_prosecutor_mood_ar()
		elif k == "lawyer":
			mood_ar = "نبرة " + get_lawyer_tone_ar()
		out.append({
			"key": k,
			"role_ar": String(item["role_ar"]),
			"name": dname,
			"expression_ar": expr_ar,
			"wardrobe_ar": w_ar,
			"mood_ar": mood_ar,
			"active": k == speaking,
		})
	if second_witness_active and characters.has("witness2"):
		var w2: Node3D = characters["witness2"]
		var w2_name: String = String(w2.display_name) if not String(w2.display_name).is_empty() else "الشاهد الثاني"
		out.append({
			"key": "witness2",
			"role_ar": "الشاهد الثاني",
			"name": w2_name,
			"expression_ar": w2.get_expression_ar(),
			"wardrobe_ar": w2.get_wardrobe_label_ar(),
			"mood_ar": "في المقابلة",
			"active": speaking == "witness2",
		})
	return out


func activate_camera() -> void:
	visible = true
	if camera != null:
		camera.current = true


func set_portrait_mode(is_portrait: bool) -> void:
	if camera != null:
		camera.fov = 58.0 if is_portrait else 46.0


func _is_female_name(txt: String) -> bool:
	for kw in FEMALE_KEYWORDS:
		if kw in txt:
			return true
	return false


func classify_witness_profession(w_txt: String) -> Dictionary:
	if "حارس" in w_txt or "خفير" in w_txt or "أمن" in w_txt or "ضابط" in w_txt or "مفتش" in w_txt:
		return {"tag": "security", "label_ar": "زي الحراسة والأمن", "outfit": "civilian", "suit": Color(0.14, 0.20, 0.32), "shirt": Color(0.76, 0.84, 0.92), "tie": Color(0.86, 0.68, 0.24)}
	elif "طبيب" in w_txt or "مختبر" in w_txt or "كيميائي" in w_txt or "فاحص" in w_txt or "عالم" in w_txt:
		return {"tag": "lab_medical", "label_ar": "معطف المختبر والفحص", "outfit": "civilian", "suit": Color(0.92, 0.93, 0.95), "shirt": Color(0.22, 0.42, 0.54), "tie": Color(0.20, 0.58, 0.52)}
	elif "مدير" in w_txt or "محاسب" in w_txt or "محقق" in w_txt or "محامي" in w_txt or "وكيل" in w_txt or "أمين" in w_txt or "رئيس" in w_txt or "نائب" in w_txt or "موثق" in w_txt or "مسؤول" in w_txt or "سكرتير" in w_txt or "مقيّم" in w_txt or "منظّم" in w_txt:
		return {"tag": "corporate", "label_ar": "بدلة إدارية رسمية", "outfit": "suit", "suit": Color(0.22, 0.20, 0.24), "shirt": Color(0.92, 0.90, 0.86), "tie": Color(0.56, 0.16, 0.20)}
	elif "مهندس" in w_txt or "فني" in w_txt or "كهربائي" in w_txt or "عامل" in w_txt or "مشرف" in w_txt or "ورشة" in w_txt:
		return {"tag": "technical", "label_ar": "سترة العمل الفنية", "outfit": "civilian", "suit": Color(0.20, 0.28, 0.34), "shirt": Color(0.86, 0.84, 0.78), "tie": Color(0.92, 0.68, 0.18)}
	return {"tag": "civilian", "label_ar": "ملابس مدنية", "outfit": "civilian", "suit": Color(0.32, 0.26, 0.22), "shirt": Color(0.90, 0.88, 0.82), "tie": Color(0.45, 0.32, 0.24)}


func configure_trial_cast(chapter_id: int, witness_name: String, witness_role: String, defendant_name: String, is_major: bool = false, is_appeal: bool = false, player_wins: int = 0) -> void:
	# 1) تطوّر أزياء القاضي ومحامي الدفاع وحاجب المحكمة مع الفصول والقضايا الكبرى والاستئناف
	var grand_session: bool = is_major or is_appeal or chapter_id >= 4
	if characters.has("judge"):
		characters["judge"].configure({
			"model_id": "shaun", "role": "judge", "display_name": "رئيس المحكمة",
			"wardrobe_tag": "judge_grand" if grand_session else "judge_standard",
			"wardrobe_label_ar": "روب المحكمة العليا المذهب" if grand_session else "روب القضاء الرسمي",
			"skin": Color(0.84, 0.67, 0.54), "hair": Color(0.86, 0.86, 0.88),
			"suit": Color(0.06, 0.06, 0.08) if grand_session else Color(0.09, 0.09, 0.11),
			"tie": Color(0.66, 0.10, 0.14),
			"trim": Color(0.94, 0.76, 0.28),
			"outfit": "judge_robe", "hairstyle": "judge_silver", "beard": true, "glasses": true, "seated": true,
		}, 0.0)
		characters["judge"].set_expression("neutral")

	var lawyer_tag: String = "lawyer_junior"
	var lawyer_label: String = "بدلة المحامي الصاعد"
	var lawyer_suit := Color(0.10, 0.18, 0.36)
	var lawyer_tie := Color(0.64, 0.14, 0.18)
	if is_major or is_appeal or chapter_id >= 4 or player_wins >= 16:
		lawyer_tag = "lawyer_grand"
		lawyer_label = "بدلة القضايا الكبرى والاستئناف" if is_appeal else "بدلة القضايا الكبرى المذهبة"
		lawyer_suit = Color(0.09, 0.11, 0.16)
		lawyer_tie = Color(0.88, 0.68, 0.24)
	elif chapter_id == 3 or player_wins >= 8:
		lawyer_tag = "lawyer_senior"
		lawyer_label = "بدلة المرافعات الجنائية"
		lawyer_suit = Color(0.16, 0.18, 0.22)
		lawyer_tie = Color(0.76, 0.56, 0.22)
	if characters.has("lawyer"):
		characters["lawyer"].configure({
			"model_id": "sam", "role": "lawyer", "display_name": "محامي الدفاع",
			"wardrobe_tag": lawyer_tag,
			"wardrobe_label_ar": lawyer_label,
			"skin": Color(0.86, 0.68, 0.53), "hair": Color(0.11, 0.09, 0.08),
			"suit": lawyer_suit, "tie": lawyer_tie,
			"outfit": "suit", "hairstyle": "parted", "beard": false,
		}, 2.1)
		characters["lawyer"].set_expression("confident")

	if characters.has("bailiff"):
		characters["bailiff"].configure({
			"model_id": "character", "role": "bailiff", "display_name": "حاجب المحكمة",
			"wardrobe_tag": "bailiff_elite" if grand_session else "bailiff_standard",
			"wardrobe_label_ar": "زي حرس المحكمة العليا" if grand_session else "زي حاجب المحكمة",
			"skin": Color(0.82, 0.64, 0.50), "hair": Color(0.12, 0.10, 0.09),
			"suit": Color(0.18, 0.24, 0.34), "tie": Color(0.72, 0.16, 0.18),
			"outfit": "suit", "hairstyle": "parted",
		}, 4.2)
		characters["bailiff"].set_expression("neutral")

	# 2) أزياء منافسي النيابة العامة حسب الفصل والقضايا الكبرى
	var rival_names := {
		1: "زياد الحربي",
		2: "سلمى المنصوري",
		3: "طلال السويدي",
		4: "نور الدين العابد",
		5: "منذر الكيلاني",
	}
	var pros_profiles := {
		1: {"model_id": "matt", "role": "prosecutor", "display_name": rival_names[1], "wardrobe_tag": "pros_rookie", "wardrobe_label_ar": "بدلة النيابة الصاعدة", "skin": Color(0.84, 0.66, 0.52), "hair": Color(0.14, 0.10, 0.08), "suit": Color(0.40, 0.10, 0.14), "tie": Color(0.86, 0.68, 0.25), "outfit": "prosecutor_suit", "hairstyle": "slick", "beard": false, "female": false},
		2: {"model_id": "casual_female", "role": "prosecutor", "display_name": rival_names[2], "wardrobe_tag": "pros_forensic", "wardrobe_label_ar": "شارة خبيرة التزوير", "skin": Color(0.88, 0.72, 0.58), "hair": Color(0.16, 0.10, 0.08), "suit": Color(0.46, 0.12, 0.20), "tie": Color(0.74, 0.16, 0.22), "outfit": "prosecutor_suit", "hairstyle": "bun", "beard": false, "female": true},
		3: {"model_id": "matt", "role": "prosecutor", "display_name": rival_names[3], "wardrobe_tag": "pros_criminal", "wardrobe_label_ar": "بدلة مدعي الجنايات", "skin": Color(0.76, 0.58, 0.44), "hair": Color(0.10, 0.09, 0.09), "suit": Color(0.16, 0.15, 0.19), "tie": Color(0.72, 0.14, 0.14), "outfit": "prosecutor_suit", "hairstyle": "slick", "beard": true, "female": false},
		4: {"model_id": "matt", "role": "prosecutor", "display_name": rival_names[4], "wardrobe_tag": "pros_chief", "wardrobe_label_ar": "زي رئيس النيابة", "skin": Color(0.82, 0.64, 0.50), "hair": Color(0.32, 0.30, 0.29), "suit": Color(0.12, 0.24, 0.22), "tie": Color(0.88, 0.68, 0.24), "outfit": "prosecutor_suit", "hairstyle": "parted", "beard": true, "glasses": true, "female": false},
		5: {"model_id": "matt", "role": "prosecutor", "display_name": rival_names[5], "wardrobe_tag": "pros_supreme", "wardrobe_label_ar": "عباءة المستشار الأعلى", "skin": Color(0.86, 0.69, 0.55), "hair": Color(0.82, 0.82, 0.84), "suit": Color(0.14, 0.08, 0.14), "tie": Color(0.90, 0.72, 0.26), "outfit": "prosecutor_suit", "hairstyle": "judge_silver", "beard": true, "glasses": true, "female": false},
	}
	var p_cfg: Dictionary = (pros_profiles.get(chapter_id, pros_profiles[1]) as Dictionary).duplicate(true)
	if is_major and chapter_id < 5:
		p_cfg["wardrobe_tag"] = "pros_supreme"
		p_cfg["wardrobe_label_ar"] = "زي الادعاء للقضايا الكبرى"
	if characters.has("prosecutor"):
		characters["prosecutor"].configure(p_cfg, 2.4)
		characters["prosecutor"].set_expression("confident")

	# 3) أزياء الشهود المخصصة حسب المهنة والدور في القصة
	var w_txt: String = witness_name + " " + witness_role
	var w_fem: bool = _is_female_name(w_txt)
	var prof: Dictionary = classify_witness_profession(w_txt)
	var w_suit: Color = prof["suit"]
	if String(prof["tag"]) == "civilian":
		var palette := [Color(0.32, 0.26, 0.20), Color(0.22, 0.34, 0.28), Color(0.36, 0.22, 0.24), Color(0.24, 0.28, 0.38)]
		w_suit = palette[witness_name.length() % palette.size()]

	if characters.has("witness"):
		characters["witness"].configure({
			"model_id": "casual_female" if w_fem else "lis",
			"role": "witness",
			"display_name": witness_name if not witness_name.is_empty() else "الشاهد",
			"wardrobe_tag": String(prof["tag"]),
			"wardrobe_label_ar": String(prof["label_ar"]),
			"skin": Color(0.82, 0.64, 0.49) if (witness_name.length() % 2 == 0) else Color(0.76, 0.57, 0.43),
			"hair": Color(0.45, 0.44, 0.43) if ("عم" in w_txt or "جد" in w_txt or "مستشار" in w_txt) else Color(0.14, 0.11, 0.09),
			"suit": w_suit,
			"shirt": prof["shirt"],
			"tie": prof["tie"],
			"outfit": String(prof["outfit"]),
			"hairstyle": "bun" if w_fem else "parted",
			"hijab": w_fem and (witness_name.length() % 2 == 1),
			"hijab_color": Color(0.22, 0.26, 0.36),
			"female": w_fem,
		}, 1.3)
		characters["witness"].set_expression("neutral")

	# 4) أزياء الموكّل (المتهم) حسب نوع القضية وجلسة الاستئناف
	var d_fem: bool = _is_female_name(defendant_name)
	var def_tag: String = "defendant_appeal" if is_appeal else ("defendant_major" if is_major else "defendant_regular")
	var def_label: String = "هندام الاستئناف الرسمي" if is_appeal else ("سترة القضايا الكبرى" if is_major else "ملابس الموكّل")
	if characters.has("defendant"):
		characters["defendant"].configure({
			"model_id": "casual_female" if d_fem else "lis",
			"role": "defendant",
			"display_name": defendant_name if not defendant_name.is_empty() else "الموكّل",
			"wardrobe_tag": def_tag,
			"wardrobe_label_ar": def_label,
			"skin": Color(0.85, 0.67, 0.52),
			"hair": Color(0.12, 0.10, 0.09),
			"suit": Color(0.22, 0.26, 0.34) if is_appeal else (Color(0.26, 0.24, 0.28) if is_major else Color(0.34, 0.36, 0.40)),
			"shirt": Color(0.95, 0.94, 0.90) if is_appeal else Color(0.88, 0.86, 0.82),
			"tie": Color(0.26, 0.42, 0.62),
			"outfit": "suit" if (is_major or is_appeal) else "civilian",
			"hairstyle": "bun" if d_fem else "tousled",
			"hijab": d_fem,
			"hijab_color": Color(0.28, 0.22, 0.26),
			"female": d_fem,
		}, 3.5)
		characters["defendant"].set_expression("nervous")

	reset_trial_mood()
	set_momentum_tilt(50.0)


func _build() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.09, 0.07)
	sky_mat.sky_horizon_color = Color(0.26, 0.19, 0.14)
	sky_mat.ground_bottom_color = Color(0.10, 0.07, 0.05)
	sky_mat.ground_horizon_color = Color(0.20, 0.15, 0.11)
	sky.sky_material = sky_mat
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.45, 0.38, 0.30)
	e.ambient_light_energy = 0.65
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -26, 0)
	key_light.light_color = Color(1.0, 0.93, 0.80)
	key_light.light_energy = 1.25
	key_light.shadow_enabled = true
	key_light.shadow_opacity = 0.55
	key_light.shadow_blur = 2.2
	key_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(key_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-26, 152, 0)
	rim_light.light_color = Color(0.84, 0.88, 1.0)
	rim_light.light_energy = 0.48
	rim_light.shadow_enabled = false
	add_child(rim_light)

	for lp in [Vector3(0, 4.2, -3.5), Vector3(-2.8, 3.8, 0.5), Vector3(2.8, 3.8, 0.5)]:
		var lamp := OmniLight3D.new()
		lamp.position = lp
		lamp.light_color = Color(1.0, 0.88, 0.68)
		lamp.light_energy = 0.85
		lamp.omni_range = 9.0
		lamp.shadow_enabled = false
		add_child(lamp)

	speaker_spot = OmniLight3D.new()
	speaker_spot.position = speaker_spot_target
	speaker_spot.light_color = Color(1.0, 0.92, 0.74)
	speaker_spot.light_energy = 0.95
	speaker_spot.omni_range = 4.2
	speaker_spot.shadow_enabled = false
	add_child(speaker_spot)

	var floor_wood := MatLib.wood(Color(0.32, 0.21, 0.13), 0.34, 4.0)
	var wall_panel := MatLib.wood(Color(0.38, 0.25, 0.15), 0.42, 3.0)
	var wall_upper := MatLib.fabric(Color(0.48, 0.42, 0.34), 0.92, 4.0)
	var desk_wood := MatLib.wood(Color(0.24, 0.14, 0.08), 0.30, 2.5)
	var trim_gold := MatLib.brass(Color(0.86, 0.68, 0.26))
	var carpet_mat := MatLib.fabric(Color(0.46, 0.09, 0.12), 0.94, 8.0)
	var leather_mat := MatLib.leather(Color(0.24, 0.08, 0.08))

	_box(Vector3(18, 0.2, 14), Vector3(0, -0.1, 0), floor_wood)
	_box(Vector3(3.4, 0.03, 10.2), Vector3(0, 0.015, 0.5), carpet_mat)
	_box(Vector3(3.56, 0.02, 10.3), Vector3(0, 0.01, 0.5), trim_gold)

	_box(Vector3(18, 5.2, 0.3), Vector3(0, 2.6, -6.1), wall_upper)
	_box(Vector3(17.8, 2.4, 0.35), Vector3(0, 1.2, -5.98), wall_panel)
	_box(Vector3(17.8, 0.10, 0.42), Vector3(0, 2.42, -5.94), trim_gold)
	for i in range(-4, 5):
		_box(Vector3(0.26, 4.8, 0.22), Vector3(float(i) * 2.0, 2.4, -5.85), desk_wood)

	for sx in [-1.0, 1.0]:
		_box(Vector3(0.3, 5.2, 14), Vector3(sx * 9.0, 2.6, 0), wall_upper)
		_box(Vector3(0.36, 2.4, 13.8), Vector3(sx * 8.88, 1.2, 0), wall_panel)
		_box(Vector3(0.42, 0.10, 13.8), Vector3(sx * 8.84, 2.42, 0), trim_gold)

	# شعار العدالة الذهبي ثلاثي الأبعاد خلف القاضي مع عارضة قابلة للميلان حسب زخم الدفاع
	var emblem := _cyl(0.82, 0.82, 0.06, Vector3(0, 3.45, -5.82), trim_gold)
	emblem.rotation_degrees = Vector3(90, 0, 0)
	var emblem_in := _cyl(0.62, 0.62, 0.08, Vector3(0, 3.45, -5.80), leather_mat)
	emblem_in.rotation_degrees = Vector3(90, 0, 0)
	_box(Vector3(0.06, 0.75, 0.08), Vector3(0, 3.42, -5.74), trim_gold)
	scale_beam_pivot = Node3D.new()
	scale_beam_pivot.position = Vector3(0, 3.55, -5.74)
	add_child(scale_beam_pivot)
	var beam := MeshInstance3D.new()
	var beam_m := BoxMesh.new()
	beam_m.size = Vector3(0.85, 0.06, 0.08)
	beam.mesh = beam_m
	beam.material_override = trim_gold
	scale_beam_pivot.add_child(beam)

	_box(Vector3(7.4, 0.42, 2.4), Vector3(0, 0.21, -4.8), desk_wood)
	_box(Vector3(6.8, 1.15, 1.1), Vector3(0, 0.99, -4.15), desk_wood)
	_box(Vector3(6.95, 0.10, 1.28), Vector3(0, 1.60, -4.15), wall_panel)
	_box(Vector3(6.95, 0.06, 0.06), Vector3(0, 1.56, -3.50), trim_gold)
	_cyl(0.11, 0.12, 0.04, Vector3(0.65, 1.67, -3.85), desk_wood)
	_cyl(0.035, 0.035, 0.14, Vector3(0.65, 1.72, -3.85), desk_wood).rotation_degrees = Vector3(0, 0, 90)
	# قاعدة عرض الأدلة النحاسية على منصة القاضي + بقعة ضوء وإضاءة حافة للمعروض المادي
	_cyl(0.18, 0.21, 0.03, Vector3(-0.35, 1.665, -3.85), trim_gold)
	exhibit_anchor = Node3D.new()
	exhibit_anchor.position = Vector3(-0.35, 1.68, -3.85)
	add_child(exhibit_anchor)
	exhibit_spot = SpotLight3D.new()
	exhibit_spot.position = Vector3(-0.35, 3.05, -3.55)
	exhibit_spot.rotation_degrees = Vector3(-76.0, 0.0, 0.0)
	exhibit_spot.light_color = Color(1.0, 0.92, 0.72)
	exhibit_spot.light_energy = 2.6
	exhibit_spot.spot_range = 4.5
	exhibit_spot.spot_angle = 26.0
	exhibit_spot.visible = false
	add_child(exhibit_spot)
	exhibit_rim_light = OmniLight3D.new()
	exhibit_rim_light.position = Vector3(-0.35, 1.98, -4.18)
	exhibit_rim_light.light_color = Color(0.88, 0.76, 0.42)
	exhibit_rim_light.light_energy = 1.6
	exhibit_rim_light.omni_range = 1.8
	exhibit_rim_light.visible = false
	add_child(exhibit_rim_light)
	_box(Vector3(0.82, 1.18, 0.14), Vector3(0, 1.38, -5.32), leather_mat)
	_box(Vector3(0.86, 0.10, 0.16), Vector3(0, 1.98, -5.32), trim_gold)

	_box(Vector3(1.9, 0.24, 1.5), Vector3(3.55, 0.12, -3.25), desk_wood)
	_box(Vector3(1.9, 1.02, 0.24), Vector3(3.55, 0.66, -2.58), desk_wood)
	_box(Vector3(1.98, 0.07, 0.34), Vector3(3.55, 1.18, -2.58), wall_panel)

	for sx in [-1.0, 1.0]:
		_box(Vector3(2.7, 0.98, 1.05), Vector3(sx * 2.95, 0.49, 0.65), desk_wood)
		_box(Vector3(2.8, 0.08, 1.18), Vector3(sx * 2.95, 1.01, 0.65), wall_panel)
		_box(Vector3(0.45, 0.03, 0.32), Vector3(sx * 2.75, 1.07, 0.62), leather_mat)
		_cyl(0.08, 0.10, 0.26, Vector3(sx * 3.85, 1.17, 0.72), trim_gold)

	_box(Vector3(2.2, 0.16, 1.3), Vector3(0, 0.08, 2.4), desk_wood)
	_box(Vector3(2.2, 0.96, 0.12), Vector3(0, 0.60, 2.98), desk_wood)
	for i in range(5):
		_cyl(0.022, 0.022, 1.35, Vector3(-0.8 + float(i) * 0.4, 0.72, 2.98), trim_gold)

	for sx in [-1.0, 1.0]:
		_box(Vector3(1.5, 0.46, 4.4), Vector3(sx * 6.3, 0.23, 1.4), desk_wood)
		_box(Vector3(0.14, 0.65, 4.4), Vector3(sx * 6.98, 0.68, 1.4), wall_panel)

	# الشخصيات البشرية الست بنماذج .glb الحقيقية
	_spawn_char("judge", Vector3(0, 0.42, -4.92), 0.0, {
		"model_id": "shaun", "role": "judge", "display_name": "رئيس المحكمة",
		"skin": Color(0.84, 0.67, 0.54), "hair": Color(0.86, 0.86, 0.88),
		"suit": Color(0.08, 0.08, 0.10), "tie": Color(0.58, 0.10, 0.14),
		"outfit": "judge_robe", "hairstyle": "judge_silver", "beard": true, "glasses": true, "seated": true,
	}, 0.0)

	_spawn_char("witness", Vector3(3.55, 0.24, -3.35), -24.0, {
		"model_id": "lis", "role": "witness", "display_name": "الشاهد",
		"skin": Color(0.82, 0.64, 0.49), "hair": Color(0.14, 0.11, 0.09),
		"suit": Color(0.24, 0.34, 0.30), "outfit": "civilian", "hairstyle": "parted",
	}, 1.3)

	_spawn_char("witness2", Vector3(2.45, 0.24, -2.95), -18.0, {
		"model_id": "lis", "role": "witness", "display_name": "الشاهد الثاني",
		"skin": Color(0.80, 0.62, 0.48), "hair": Color(0.15, 0.12, 0.10),
		"suit": Color(0.28, 0.26, 0.34), "outfit": "civilian", "hairstyle": "parted",
	}, 1.9)
	characters["witness2"].visible = false

	_spawn_char("lawyer", Vector3(-2.95, 0.0, 0.05), 18.0, {
		"model_id": "sam", "role": "lawyer", "display_name": "محامي الدفاع",
		"skin": Color(0.86, 0.68, 0.53), "hair": Color(0.11, 0.09, 0.08),
		"suit": Color(0.10, 0.16, 0.34), "tie": Color(0.62, 0.14, 0.16),
		"outfit": "suit", "hairstyle": "parted", "beard": false,
	}, 2.1)

	_spawn_char("prosecutor", Vector3(2.95, 0.0, 0.05), -18.0, {
		"model_id": "matt", "role": "prosecutor", "display_name": "المدعي العام",
		"skin": Color(0.84, 0.66, 0.52), "hair": Color(0.14, 0.10, 0.08),
		"suit": Color(0.40, 0.10, 0.14), "tie": Color(0.86, 0.68, 0.25),
		"outfit": "prosecutor_suit", "hairstyle": "slick",
	}, 2.9)

	_spawn_char("defendant", Vector3(0, 0.16, 2.4), 180.0, {
		"model_id": "lis", "role": "defendant", "display_name": "الموكّل",
		"skin": Color(0.85, 0.67, 0.52), "hair": Color(0.12, 0.10, 0.09),
		"suit": Color(0.36, 0.38, 0.42), "outfit": "civilian", "hairstyle": "tousled",
	}, 3.7)

	_spawn_char("bailiff", Vector3(2.15, 0.0, -4.45), -14.0, {
		"model_id": "character", "role": "bailiff", "display_name": "حاجب المحكمة",
		"skin": Color(0.82, 0.64, 0.50), "hair": Color(0.12, 0.10, 0.09),
		"suit": Color(0.18, 0.24, 0.34), "outfit": "suit", "hairstyle": "parted",
	}, 4.2)

	_spawn_audience(Vector3(-6.2, 0.0, 0.5), 90.0, Color(0.22, 0.26, 0.38), false, 0.5)
	_spawn_audience(Vector3(-6.2, 0.0, 2.3), 90.0, Color(0.38, 0.22, 0.24), true, 1.7)
	_spawn_audience(Vector3(6.2, 0.0, 0.5), -90.0, Color(0.24, 0.34, 0.26), false, 2.6)
	_spawn_audience(Vector3(6.2, 0.0, 2.3), -90.0, Color(0.36, 0.30, 0.22), true, 3.4)

	camera = Camera3D.new()
	camera.position = cam_target_pos
	camera.fov = 46.0
	camera.current = true
	add_child(camera)
	camera.look_at(cam_target_look, Vector3.UP)


func _spawn_char(key: String, pos: Vector3, rot_y: float, cfg: Dictionary, phase: float) -> void:
	var ch := HumanChar.new()
	ch.position = pos
	ch.rotation_degrees = Vector3(0, rot_y, 0)
	add_child(ch)
	ch.configure(cfg, phase)
	characters[key] = ch


func _spawn_audience(pos: Vector3, rot_y: float, suit: Color, fem: bool, phase: float) -> void:
	var ch := HumanChar.new()
	ch.position = pos
	ch.rotation_degrees = Vector3(0, rot_y, 0)
	add_child(ch)
	ch.configure({
		"skin": Color(0.82, 0.64, 0.50),
		"hair": Color(0.14, 0.11, 0.09),
		"suit": suit,
		"outfit": "civilian",
		"hairstyle": "bun" if fem else "parted",
		"hijab": fem,
		"female": fem,
		"seated": true,
	}, phase)


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi


func _cyl(top: float, bottom: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi
