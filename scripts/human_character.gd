extends Node3D
## HumanCharacter — استيراد نماذج Quaternius البشرية (.glb) بهياكلها العظمية وحركاتها وتخصيص الملابس والتعبيرات
## متوافق بالكامل مع واجهة الإصدار 1.4.0 مع احتياطي برمجي متناسب (1:7.5) وصفر عشوائية وصفر صوت.

const MatLib = preload("res://scripts/material_lib.gd")

const TOTAL_HEIGHT := 1.76
const HEAD_HEIGHT := 0.234
const VALID_EXPRESSIONS := ["neutral", "confident", "angry", "nervous", "scared"]

const MODEL_SPECS: Dictionary = {
	"shaun": {"path": "res://models/Characters_Shaun.glb", "scale": 1.08, "anims": 20, "shared_atlas": true},
	"matt": {"path": "res://models/Characters_Matt.glb", "scale": 1.02, "anims": 20, "shared_atlas": true},
	"sam": {"path": "res://models/Characters_Sam.glb", "scale": 0.98, "anims": 20, "shared_atlas": true},
	"lis": {"path": "res://models/Characters_Lis.glb", "scale": 0.93, "anims": 20, "shared_atlas": true},
	"casual_female": {"path": "res://models/Casual_Female.glb", "scale": 0.95, "anims": 17, "shared_atlas": false},
	"character": {"path": "res://models/Character.glb", "scale": 1.00, "anims": 22, "shared_atlas": false},
}

const HIDDEN_PROPS := [
	"axe", "guitar", "knife", "pistol", "rifle",
	"shotgun", "smg", "spear", "woodenbat_barbed", "woodenbat_saw", "sword",
]

var profile: Dictionary = {}
var model_id: String = "shaun"
var courtroom_role: String = "judge"
var display_name: String = ""
var wardrobe_tag: String = "default"
var wardrobe_label_ar: String = "الزي الرسمي"
var anim_phase: float = 0.0
var time_acc: float = 0.0
var is_speaking: bool = false
var is_stressed: bool = false
var expression: String = "neutral"
var objection_timer: float = 0.0

var body_root: Node3D
var torso_pivot: Node3D
var head_pivot: Node3D
var right_arm_pivot: Node3D
var left_arm_pivot: Node3D
var right_forearm_pivot: Node3D
var brow_l: Node3D
var brow_r: Node3D
var lid_l: MeshInstance3D
var lid_r: MeshInstance3D
var mouth_pivot: Node3D
var mouth_upper: MeshInstance3D
var mouth_lower: MeshInstance3D
var mouth_inner: MeshInstance3D
var eye_l_node: Node3D
var eye_r_node: Node3D
var nose_node: Node3D
var accent_mats: Array = []

var glb_instance: Node3D = null
var glb_anim_player: AnimationPlayer = null
var glb_skeleton: Skeleton3D = null
var glb_wardrobe_nodes: Array = []


func configure(cfg: Dictionary, phase: float = 0.0) -> void:
	profile = cfg.duplicate(true)
	anim_phase = phase
	if profile.has("model_id"):
		model_id = String(profile["model_id"]).to_lower()
	if profile.has("role"):
		courtroom_role = String(profile["role"]).to_lower()
	if profile.has("display_name"):
		display_name = String(profile["display_name"])
	wardrobe_tag = String(profile.get("wardrobe_tag", "default"))
	wardrobe_label_ar = String(profile.get("wardrobe_label_ar", "الزي الرسمي"))
	_rebuild()
	var target_model: String = String(profile.get("model_id", ""))
	if not target_model.is_empty():
		load_glb_by_id(target_model, courtroom_role)


func load_glb_by_id(p_model_id: String, p_role: String = "") -> bool:
	model_id = p_model_id.to_lower()
	if not p_role.is_empty():
		courtroom_role = p_role.to_lower()
	if not MODEL_SPECS.has(model_id):
		return false
	var spec: Dictionary = MODEL_SPECS[model_id]
	var ok: bool = load_glb_model(String(spec["path"]))
	if ok:
		_customize_glb_wardrobe(courtroom_role, bool(spec["shared_atlas"]))
		_attach_glb_facial_rig()
		set_expression(expression)
		play_glb_anim("Idle")
	return ok


func load_glb_model(res_path: String) -> bool:
	if not ResourceLoader.exists(res_path):
		return false
	var packed: Variant = load(res_path)
	if not (packed is PackedScene):
		return false
	_clear_glb()
	glb_instance = (packed as PackedScene).instantiate() as Node3D
	if glb_instance == null:
		return false
	add_child(glb_instance)
	if body_root != null:
		body_root.visible = false
	_hide_weapon_nodes(glb_instance)
	glb_anim_player = _find_anim_player(glb_instance)
	glb_skeleton = _find_skeleton(glb_instance)
	return true


func play_glb_anim(anim_name: String) -> void:
	if glb_anim_player == null:
		return
	var resolved: StringName = _resolve_glb_anim(anim_name)
	if resolved == StringName():
		return
	var anim_res: Animation = glb_anim_player.get_animation(resolved)
	if anim_res != null and anim_name.to_lower() in ["idle", "walk", "run", "talk"]:
		anim_res.loop_mode = Animation.LOOP_LINEAR
	if glb_anim_player.current_animation != resolved:
		glb_anim_player.play(resolved, 0.18)


func get_diagnostics() -> Dictionary:
	var arm: Node3D = _find_node_named(glb_instance, "CharacterArmature") as Node3D
	var arm_scale: float = arm.scale.y if arm != null else 1.0
	var anim_count: int = glb_anim_player.get_animation_list().size() if glb_anim_player != null else 0
	var visible_weapons: Array = []
	if glb_instance != null:
		_collect_visible_weapons(glb_instance, visible_weapons)
	return {
		"model_id": model_id,
		"role": courtroom_role,
		"wardrobe_tag": wardrobe_tag,
		"wardrobe_label_ar": wardrobe_label_ar,
		"glb_loaded": glb_instance != null,
		"armature_scale": arm_scale,
		"anim_count": anim_count,
		"visible_weapons": visible_weapons,
	}


func get_wardrobe_tag() -> String:
	return wardrobe_tag


func get_wardrobe_label_ar() -> String:
	return wardrobe_label_ar


func get_head_to_body_ratio() -> float:
	return TOTAL_HEIGHT / HEAD_HEIGHT


func has_facial_rig() -> bool:
	return (
		head_pivot != null
		and brow_l != null
		and brow_r != null
		and mouth_pivot != null
		and (glb_instance != null or (eye_l_node != null and eye_r_node != null and right_arm_pivot != null))
	)


func get_expression() -> String:
	return expression


func get_expression_ar() -> String:
	match expression:
		"confident":
			return "واثق"
		"angry":
			return "حازم"
		"nervous":
			return "متوتر"
		"scared":
			return "مرتبك"
		_:
			return "هادئ"


func set_expression(expr: String) -> void:
	if expr in VALID_EXPRESSIONS:
		expression = expr
	else:
		expression = "neutral"
	_apply_expression(1.0)


func set_speaking(active: bool) -> void:
	is_speaking = active
	if glb_instance != null and objection_timer <= 0.0:
		if active:
			play_glb_anim("Talk")
		else:
			play_glb_anim("Idle")
	for m_var in accent_mats:
		var m := m_var as StandardMaterial3D
		if m != null:
			m.emission_enabled = active or is_stressed
			if is_stressed:
				m.emission = Color(0.75, 0.22, 0.18)
				m.emission_energy_multiplier = 0.22
			elif active:
				m.emission = Color(0.95, 0.78, 0.42)
				m.emission_energy_multiplier = 0.16


func set_stressed(stressed: bool) -> void:
	is_stressed = stressed
	if stressed:
		set_expression("scared")
		if glb_instance != null:
			play_glb_anim("React")
	set_speaking(is_speaking)


func trigger_objection_gesture() -> void:
	objection_timer = 1.9
	set_expression("confident")
	if glb_instance != null:
		play_glb_anim("Objection")


func trigger_nod_gesture() -> void:
	set_expression("confident")
	if glb_instance != null:
		play_glb_anim("Nod")


func trigger_react_gesture() -> void:
	set_expression("nervous")
	if glb_instance != null:
		play_glb_anim("React")


func _process(delta: float) -> void:
	time_acc += delta
	if objection_timer > 0.0:
		objection_timer = maxf(0.0, objection_timer - delta)
		if objection_timer <= 0.0 and glb_instance != null:
			play_glb_anim("Talk" if is_speaking else "Idle")

	# تحديث تعبيرات الوجه وحركة الفم للنموذج المستورد والاحتياطي على حد سواء
	_apply_expression(0.18)

	if body_root == null or not body_root.visible:
		return

	# 1) تنفس هادئ طبيعي للاحتياطي البرمجي
	var breath: float = sin(time_acc * 1.45 + anim_phase)
	if torso_pivot != null:
		torso_pivot.position.y = 0.92 + breath * 0.007
		torso_pivot.scale = Vector3(1.0 + breath * 0.006, 1.0, 1.0 + breath * 0.008)

	# 2) إيماءات رأس صغيرة وحياة هادئة
	if head_pivot != null:
		var target_rx: float = 0.0
		var target_ry: float = sin(time_acc * 0.55 + anim_phase) * 0.045
		var target_rz: float = 0.0
		if is_speaking:
			target_rx = sin(time_acc * 4.2 + anim_phase) * 0.045 - 0.02
			target_ry = sin(time_acc * 1.4 + anim_phase) * 0.06
		if expression == "angry":
			target_rx += 0.06
		elif expression == "scared" or is_stressed:
			target_ry += sin(time_acc * 9.0 + anim_phase) * 0.022
			target_rx -= 0.03
		elif expression == "nervous":
			target_rz = 0.04
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, target_rx, 0.12)
		head_pivot.rotation.y = lerpf(head_pivot.rotation.y, target_ry, 0.10)
		head_pivot.rotation.z = lerpf(head_pivot.rotation.z, target_rz, 0.10)

	# 3) رمشة عين دورية حتمية
	var blink_cycle: float = fmod(time_acc + anim_phase * 0.73, 4.2)
	var blink_close: float = 0.0
	if blink_cycle > 4.06:
		var t_b: float = (blink_cycle - 4.06) / 0.14
		blink_close = sin(t_b * PI)
	_apply_eyelids(blink_close)

	# 4) إشارة اليد عند الاعتراض
	if right_arm_pivot != null and right_forearm_pivot != null:
		var arm_rx: float = 0.08
		var arm_rz: float = -0.06
		var fore_rx: float = -0.35
		if objection_timer > 0.0:
			arm_rx = -1.28
			arm_rz = 0.10
			fore_rx = -0.18
		elif is_speaking:
			arm_rx = -0.18 + sin(time_acc * 2.6 + anim_phase) * 0.07
			fore_rx = -0.52
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, arm_rx, 0.16)
		right_arm_pivot.rotation.z = lerpf(right_arm_pivot.rotation.z, arm_rz, 0.16)
		right_forearm_pivot.rotation.x = lerpf(right_forearm_pivot.rotation.x, fore_rx, 0.16)


func _apply_eyelids(blink_close: float) -> void:
	if lid_l == null or lid_r == null:
		return
	var base_open: float = 0.011
	if expression == "angry":
		base_open = 0.007
	elif expression == "scared":
		base_open = 0.014
	var y_pos: float = lerpf(base_open, 0.0, blink_close)
	var sy: float = lerpf(0.55, 1.18, blink_close)
	lid_l.position.y = y_pos
	lid_r.position.y = y_pos
	lid_l.scale.y = sy
	lid_r.scale.y = sy


func _apply_expression(weight: float) -> void:
	if brow_l == null or brow_r == null or mouth_pivot == null:
		return
	var is_glb: bool = glb_instance != null
	var brow_y: float = 0.115 if is_glb else 0.036
	var brow_tilt: float = 0.04
	var mouth_open: float = 0.15
	var mouth_width: float = 1.0
	var mouth_curve: float = 0.0

	match expression:
		"confident":
			brow_y = 0.120 if is_glb else 0.039
			brow_tilt = -0.08
			mouth_open = 0.22
			mouth_width = 1.12
			mouth_curve = 0.08
		"angry":
			brow_y = 0.104 if is_glb else 0.029
			brow_tilt = 0.30
			mouth_open = 0.28
			mouth_width = 0.92
			mouth_curve = -0.10
		"nervous":
			brow_y = 0.124 if is_glb else 0.042
			brow_tilt = -0.22
			mouth_open = 0.20
			mouth_width = 0.84
			mouth_curve = -0.05
		"scared":
			brow_y = 0.130 if is_glb else 0.046
			brow_tilt = -0.32
			mouth_open = 0.68
			mouth_width = 0.78
			mouth_curve = -0.08

	if is_speaking:
		mouth_open = clampf(mouth_open + absf(sin(time_acc * 9.5 + anim_phase)) * 0.42, 0.15, 0.95)

	brow_l.position.y = lerpf(brow_l.position.y, brow_y, weight)
	brow_r.position.y = lerpf(brow_r.position.y, brow_y, weight)
	brow_l.rotation.z = lerpf(brow_l.rotation.z, -brow_tilt, weight)
	brow_r.rotation.z = lerpf(brow_r.rotation.z, brow_tilt, weight)

	if mouth_lower != null and mouth_inner != null:
		mouth_pivot.scale.x = lerpf(mouth_pivot.scale.x, mouth_width, weight)
		var lip_step: float = 0.016 if is_glb else 0.011
		mouth_lower.position.y = lerpf(mouth_lower.position.y, -0.004 - mouth_open * lip_step, weight)
		mouth_inner.scale.y = lerpf(mouth_inner.scale.y, maxf(0.12, mouth_open), weight)
		if mouth_upper != null:
			mouth_upper.rotation.z = lerpf(mouth_upper.rotation.z, mouth_curve * 0.4, weight)


# ---------- تخصيص الملابس وملامح التعبير على نماذج .glb الحقيقية ----------

func _customize_glb_wardrobe(role: String, is_shared_atlas: bool) -> void:
	if glb_skeleton == null:
		return
	var suit_col: Color = profile.get("suit", Color(0.12, 0.17, 0.30))
	var shirt_col: Color = profile.get("shirt", Color(0.94, 0.93, 0.90))
	var tie_col: Color = profile.get("tie", Color(0.58, 0.14, 0.16))
	var trim_col: Color = profile.get("trim", Color(0.86, 0.68, 0.25))
	var w_tag: String = String(profile.get("wardrobe_tag", "default"))

	if not is_shared_atlas:
		# الحفاظ الكامل على ألوان وخامات Casual_Female.glb و Character.glb المعدّلة مع إضافة شارة مهنية/رسمية خفيفة
		var badge_att := _make_bone_att("Torso")
		if badge_att != null:
			var b_mat := MatLib.brass(trim_col)
			accent_mats.append(b_mat)
			if role in ["bailiff", "consultant", "prosecutor"] or w_tag in ["pros_forensic", "bailiff_elite"]:
				_box(badge_att, Vector3(0.040, 0.026, 0.012), Vector3(-0.062, 0.115, 0.112), b_mat)
				if w_tag in ["pros_forensic", "bailiff_elite"]:
					_box(badge_att, Vector3(0.022, 0.095, 0.010), Vector3(-0.062, 0.065, 0.110), MatLib.silk(tie_col))
			elif w_tag in ["security", "lab_medical", "corporate", "technical"]:
				var tag_col := Color(0.20, 0.48, 0.78) if w_tag == "security" else (Color(0.94, 0.95, 0.97) if w_tag == "lab_medical" else trim_col)
				_box(badge_att, Vector3(0.034, 0.022, 0.011), Vector3(-0.058, 0.115, 0.110), MatLib.silk(tag_col))
		return

	var torso_att := _make_bone_att("Torso")
	if torso_att == null:
		return

	var robe_mat := MatLib.fabric(suit_col, 0.84)
	var shirt_mat := MatLib.fabric(shirt_col, 0.76)
	var tie_mat := MatLib.silk(tie_col)
	var trim_mat := MatLib.brass(trim_col)
	accent_mats.append(robe_mat)

	match role:
		"judge":
			var upper_robe := _cyl(torso_att, 0.165, 0.205, 0.31, Vector3(0.0, 0.11, 0.0), robe_mat)
			upper_robe.scale = Vector3(1.16, 1.0, 0.78)
			_box(torso_att, Vector3(0.085, 0.11, 0.026), Vector3(0.0, 0.21, 0.135), shirt_mat)
			for sx in [-1.0, 1.0]:
				var sash := _box(torso_att, Vector3(0.044, 0.28, 0.028), Vector3(sx * 0.062, 0.12, 0.132), tie_mat)
				sash.rotation_degrees = Vector3(0, 0, sx * -9.0)
				var piping := _box(torso_att, Vector3(0.012, 0.28, 0.032), Vector3(sx * 0.082, 0.12, 0.134), trim_mat)
				piping.rotation_degrees = Vector3(0, 0, sx * -9.0)
				if w_tag == "judge_grand":
					# شريط ذهبي ثانٍ وميدالية رئاسة المحكمة في القضايا الكبرى والفصلين 4–5
					var outer_gold := _box(torso_att, Vector3(0.010, 0.28, 0.032), Vector3(sx * 0.042, 0.12, 0.134), trim_mat)
					outer_gold.rotation_degrees = Vector3(0, 0, sx * -9.0)
			if w_tag == "judge_grand":
				_cyl(torso_att, 0.022, 0.022, 0.010, Vector3(0.0, 0.13, 0.142), trim_mat).rotation_degrees = Vector3(90, 0, 0)
			var abd_att := _make_bone_att("Abdomen")
			if abd_att != null:
				var lower_robe := _cyl(abd_att, 0.195, 0.245, 0.32, Vector3(0.0, 0.02, 0.0), robe_mat)
				lower_robe.scale = Vector3(1.18, 1.0, 0.82)
		"prosecutor", "lawyer", "defense":
			var jacket := _cyl(torso_att, 0.155, 0.175, 0.29, Vector3(0.0, 0.11, 0.0), robe_mat)
			jacket.scale = Vector3(1.15, 1.0, 0.75)
			_box(torso_att, Vector3(0.072, 0.18, 0.022), Vector3(0.0, 0.16, 0.124), shirt_mat)
			_box(torso_att, Vector3(0.024, 0.17, 0.028), Vector3(0.0, 0.15, 0.130), tie_mat)
			_cyl(torso_att, 0.013, 0.013, 0.008, Vector3(-0.075, 0.18, 0.128), trim_mat).rotation_degrees = Vector3(90, 0, 0)
			if w_tag in ["lawyer_senior", "lawyer_grand", "pros_chief", "pros_supreme"]:
				# طيتا ياقة رسميتان وشارة ذهبية مزدوجة للمحامي المتمرس والقضايا الكبرى
				for sx in [-1.0, 1.0]:
					var lapel := _box(torso_att, Vector3(0.032, 0.19, 0.020), Vector3(sx * 0.048, 0.16, 0.124), trim_mat if w_tag in ["lawyer_grand", "pros_supreme"] else robe_mat)
					lapel.rotation_degrees = Vector3(0, 0, sx * 14.0)
				_cyl(torso_att, 0.013, 0.013, 0.008, Vector3(-0.075, 0.15, 0.128), trim_mat).rotation_degrees = Vector3(90, 0, 0)
			if w_tag in ["lawyer_grand", "pros_supreme"]:
				# وشاح مرافعة رسمي على الكتف في القضايا الكبرى والاستئناف والفصل الخامس
				var grand_sash := _box(torso_att, Vector3(0.034, 0.27, 0.024), Vector3(0.072, 0.12, 0.126), trim_mat)
				grand_sash.rotation_degrees = Vector3(0, 0, -12.0)
		_:
			# أزياء الشهود والموكلين المتنوعة حسب المهنة والقصة
			var vest := _cyl(torso_att, 0.150, 0.168, 0.27, Vector3(0.0, 0.11, 0.0), robe_mat)
			vest.scale = Vector3(1.14, 1.0, 0.74)
			_box(torso_att, Vector3(0.068, 0.20, 0.020), Vector3(0.0, 0.14, 0.120), shirt_mat)
			if w_tag == "security":
				# شارة حارس الأمن وأحزمة الكتف
				_box(torso_att, Vector3(0.034, 0.026, 0.012), Vector3(-0.068, 0.18, 0.124), trim_mat)
				for sx in [-1.0, 1.0]:
					_box(torso_att, Vector3(0.024, 0.24, 0.018), Vector3(sx * 0.068, 0.13, 0.122), MatLib.leather(Color(0.10, 0.12, 0.16)))
			elif w_tag == "lab_medical":
				# معطف المختبر الطبي الأبيض الطويل
				var lab_abd := _make_bone_att("Abdomen")
				if lab_abd != null:
					var coat_skirt := _cyl(lab_abd, 0.175, 0.205, 0.26, Vector3(0.0, 0.02, 0.0), robe_mat)
					coat_skirt.scale = Vector3(1.15, 1.0, 0.76)
				_box(torso_att, Vector3(0.036, 0.044, 0.012), Vector3(-0.066, 0.17, 0.123), shirt_mat)
			elif w_tag == "corporate" or w_tag == "defendant_major":
				# ربطة عنق رسمية ومنديل جيب
				_box(torso_att, Vector3(0.022, 0.16, 0.024), Vector3(0.0, 0.15, 0.126), tie_mat)
				_box(torso_att, Vector3(0.032, 0.014, 0.012), Vector3(-0.066, 0.18, 0.123), trim_mat)
			elif w_tag == "technical":
				# شريط عاكس أفقي للعمال والفنيين والمهندسين
				_box(torso_att, Vector3(0.24, 0.024, 0.19), Vector3(0.0, 0.09, 0.0), trim_mat)


func _attach_glb_facial_rig() -> void:
	var head_att := _make_bone_att("Head")
	if head_att == null:
		return
	var hair_col: Color = profile.get("hair", Color(0.11, 0.09, 0.08))
	var skin_col: Color = profile.get("skin", Color(0.84, 0.66, 0.52))
	var brow_mat := MatLib.hair(hair_col)
	var lip_mat := MatLib.skin(skin_col.lerp(Color(0.58, 0.22, 0.22), 0.50))
	var dark_mouth := StandardMaterial3D.new()
	dark_mouth.albedo_color = Color(0.16, 0.05, 0.05)

	for sx in [-1.0, 1.0]:
		var bp := Node3D.new()
		bp.position = Vector3(sx * 0.044, 0.115, 0.118)
		head_att.add_child(bp)
		_box(bp, Vector3(0.036, 0.008, 0.010), Vector3.ZERO, brow_mat)
		if sx < 0.0:
			brow_l = bp
		else:
			brow_r = bp

	mouth_pivot = Node3D.new()
	mouth_pivot.position = Vector3(0.0, 0.048, 0.116)
	head_att.add_child(mouth_pivot)
	mouth_upper = _box(mouth_pivot, Vector3(0.042, 0.006, 0.010), Vector3(0.0, 0.004, 0.002), lip_mat)
	mouth_lower = _box(mouth_pivot, Vector3(0.038, 0.007, 0.010), Vector3(0.0, -0.006, 0.001), lip_mat)
	mouth_inner = _box(mouth_pivot, Vector3(0.030, 0.013, 0.007), Vector3(0.0, -0.002, -0.001), dark_mouth)


func _make_bone_att(bone_name: String) -> BoneAttachment3D:
	if glb_skeleton == null:
		return null
	var b_idx: int = glb_skeleton.find_bone(bone_name)
	if b_idx == -1:
		return null
	var att := BoneAttachment3D.new()
	att.bone_name = bone_name
	glb_skeleton.add_child(att)
	glb_wardrobe_nodes.append(att)
	return att


func _hide_weapon_nodes(node: Node) -> void:
	var lower_n: String = node.name.to_lower()
	for key in HIDDEN_PROPS:
		if lower_n == key or lower_n.begins_with(key + "_"):
			if node is Node3D:
				var n3d := node as Node3D
				n3d.visible = false
				n3d.scale = Vector3(0.001, 0.001, 0.001)
	for child in node.get_children():
		_hide_weapon_nodes(child)


func _collect_visible_weapons(node: Node, out_list: Array) -> void:
	var lower_n: String = node.name.to_lower()
	for key in HIDDEN_PROPS:
		if lower_n == key or lower_n.begins_with(key + "_"):
			if node is Node3D:
				var n3d := node as Node3D
				if n3d.visible and n3d.scale.x > 0.01:
					out_list.append(node.name)
	for child in node.get_children():
		_collect_visible_weapons(child, out_list)


func _resolve_glb_anim(query: String) -> StringName:
	if glb_anim_player == null:
		return StringName()
	var anims: PackedStringArray = glb_anim_player.get_animation_list()
	if anims.is_empty():
		return StringName()
	var q: String = query.to_lower()
	for a in anims:
		var short_n: String = a.get_slice("/", a.get_slice_count("/") - 1).to_lower()
		if short_n == q or a.to_lower() == q:
			return StringName(a)
	var aliases: Dictionary = {
		"idle": ["idle", "idle_neutral", "stand"],
		"talk": ["wave", "interact", "yes", "idle_neutral", "idle"],
		"objection": ["wave", "interact", "punch", "punch_right", "victory"],
		"nod": ["yes", "victory", "interact", "idle"],
		"react": ["hitreact", "recievehit", "hitrecieve", "no", "defeat"],
		"sit": ["sitdown", "idle"],
		"walk": ["walk", "run"],
	}
	var kws: Array = aliases.get(q, [q])
	for kw in kws:
		for a in anims:
			if a.to_lower().contains(kw):
				return StringName(a)
	return StringName(anims[0])


func _clear_glb() -> void:
	glb_wardrobe_nodes.clear()
	glb_skeleton = null
	glb_anim_player = null
	if glb_instance != null:
		glb_instance.queue_free()
		glb_instance = null


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null


func _find_node_named(node: Node, target: String) -> Node:
	if node == null:
		return null
	if node.name == target:
		return node
	for child in node.get_children():
		var found := _find_node_named(child, target)
		if found != null:
			return found
	return null


# ---------- بناء المجسم البشري الاحتياطي المتناسب (1:7.5) ----------

func _rebuild() -> void:
	_clear_glb()
	for child in get_children():
		child.queue_free()
	accent_mats.clear()

	body_root = Node3D.new()
	add_child(body_root)

	var skin_col: Color = profile.get("skin", Color(0.84, 0.65, 0.50))
	var hair_col: Color = profile.get("hair", Color(0.12, 0.10, 0.09))
	var eye_col: Color = profile.get("eye", Color(0.22, 0.14, 0.09))
	var suit_col: Color = profile.get("suit", Color(0.12, 0.17, 0.30))
	var shirt_col: Color = profile.get("shirt", Color(0.94, 0.93, 0.90))
	var tie_col: Color = profile.get("tie", Color(0.58, 0.14, 0.16))
	var trim_col: Color = profile.get("trim", Color(0.86, 0.68, 0.25))
	var outfit: String = String(profile.get("outfit", "suit"))
	var hairstyle: String = String(profile.get("hairstyle", "parted"))
	var has_beard: bool = bool(profile.get("beard", false))
	var has_glasses: bool = bool(profile.get("glasses", false))
	var is_female: bool = bool(profile.get("female", false))
	var is_seated: bool = bool(profile.get("seated", false))
	var hijab: bool = bool(profile.get("hijab", false))
	var hijab_col: Color = profile.get("hijab_color", Color(0.18, 0.24, 0.34))

	var skin_mat := MatLib.skin(skin_col)
	var hair_mat := MatLib.hair(hair_col)
	var suit_mat := MatLib.fabric(suit_col, 0.86)
	var shirt_mat := MatLib.fabric(shirt_col, 0.80)
	var tie_mat := MatLib.silk(tie_col)
	var trim_mat := MatLib.brass(trim_col)
	var pants_mat := MatLib.fabric(suit_col.darkened(0.22), 0.90)
	accent_mats.append(suit_mat)

	var shoulder_w: float = 0.215 if not is_female else 0.185
	var chest_w: float = 0.185 if not is_female else 0.16
	var waist_w: float = 0.155 if not is_female else 0.135

	var pelvis := _capsule(body_root, waist_w, 0.26, Vector3(0, 0.82, 0), pants_mat)
	pelvis.scale = Vector3(1.08, 1.0, 0.72)

	if not is_seated:
		for sx in [-1.0, 1.0]:
			_capsule(body_root, 0.072, 0.44, Vector3(sx * 0.095, 0.56, 0.0), pants_mat)
			_capsule(body_root, 0.056, 0.42, Vector3(sx * 0.095, 0.22, 0.0), pants_mat)
			var shoe := _sphere(body_root, 0.055, Vector3(sx * 0.095, 0.035, 0.05), MatLib.leather(Color(0.10, 0.07, 0.05)))
			shoe.scale = Vector3(0.9, 0.55, 1.85)
	else:
		for sx in [-1.0, 1.0]:
			var thigh := _capsule(body_root, 0.072, 0.40, Vector3(sx * 0.10, 0.76, 0.18), pants_mat)
			thigh.rotation_degrees = Vector3(88, 0, 0)
			_capsule(body_root, 0.054, 0.40, Vector3(sx * 0.10, 0.54, 0.34), pants_mat)
		body_root.position.y = -0.34

	torso_pivot = Node3D.new()
	torso_pivot.position = Vector3(0, 0.92, 0)
	body_root.add_child(torso_pivot)

	var chest := _cyl(torso_pivot, chest_w, waist_w, 0.46, Vector3(0, 0.25, 0), suit_mat)
	chest.scale = Vector3(1.12, 1.0, 0.68)

	var upper_chest := _sphere(torso_pivot, 0.16, Vector3(0, 0.44, 0), suit_mat)
	upper_chest.scale = Vector3(shoulder_w / 0.14, 0.52, 0.78)

	if outfit == "judge_robe":
		var robe_skirt := _cyl(torso_pivot, waist_w * 1.15, 0.30, 0.52, Vector3(0, -0.18, 0), suit_mat)
		robe_skirt.scale = Vector3(1.15, 1.0, 0.85)
		var sash_mat := MatLib.silk(tie_col)
		for sx in [-1.0, 1.0]:
			var lapel := _box(torso_pivot, Vector3(0.055, 0.44, 0.04), Vector3(sx * 0.075, 0.28, 0.118), sash_mat)
			lapel.rotation_degrees = Vector3(0, 0, sx * -10)
			var gold_piping := _box(torso_pivot, Vector3(0.014, 0.44, 0.044), Vector3(sx * 0.098, 0.28, 0.12), trim_mat)
			gold_piping.rotation_degrees = Vector3(0, 0, sx * -10)
		var cravat := _box(torso_pivot, Vector3(0.085, 0.14, 0.03), Vector3(0, 0.41, 0.122), shirt_mat)
		cravat.rotation_degrees = Vector3(-8, 0, 0)
	elif outfit == "suit" or outfit == "prosecutor_suit":
		var shirt_v := _cyl(torso_pivot, 0.075, 0.025, 0.22, Vector3(0, 0.37, 0.105), shirt_mat)
		shirt_v.scale = Vector3(1.1, 1.0, 0.35)
		var tie := _cyl(torso_pivot, 0.016, 0.028, 0.26, Vector3(0, 0.31, 0.125), tie_mat)
		tie.scale = Vector3(1.1, 1.0, 0.32)
		_sphere(torso_pivot, 0.022, Vector3(0, 0.445, 0.126), tie_mat)
		for sx in [-1.0, 1.0]:
			var lapel := _box(torso_pivot, Vector3(0.052, 0.26, 0.025), Vector3(sx * 0.068, 0.35, 0.116), suit_mat)
			lapel.rotation_degrees = Vector3(0, 0, sx * 16)
		_cyl(torso_pivot, 0.014, 0.014, 0.008, Vector3(-0.085, 0.38, 0.132), trim_mat).rotation_degrees = Vector3(90, 0, 0)
	else:
		var collar := _cyl(torso_pivot, 0.082, 0.075, 0.06, Vector3(0, 0.47, 0.01), shirt_mat)
		collar.scale = Vector3(1.0, 1.0, 0.9)
		_box(torso_pivot, Vector3(0.09, 0.38, 0.025), Vector3(0, 0.27, 0.116), shirt_mat)

	for sx in [-1.0, 1.0]:
		var arm_p := Node3D.new()
		arm_p.position = Vector3(sx * shoulder_w, 0.43, 0.0)
		torso_pivot.add_child(arm_p)
		_sphere(arm_p, 0.062, Vector3.ZERO, suit_mat)
		_capsule(arm_p, 0.048, 0.28, Vector3(0, -0.15, 0), suit_mat)

		var fore_p := Node3D.new()
		fore_p.position = Vector3(0, -0.29, 0)
		arm_p.add_child(fore_p)
		_capsule(fore_p, 0.041, 0.25, Vector3(0, -0.13, 0), suit_mat)
		_cyl(fore_p, 0.040, 0.038, 0.035, Vector3(0, -0.25, 0), shirt_mat)
		var hand := _sphere(fore_p, 0.038, Vector3(0, -0.295, 0.01), skin_mat)
		hand.scale = Vector3(0.75, 1.25, 0.65)
		var fingers := _capsule(fore_p, 0.018, 0.065, Vector3(0, -0.34, 0.015), skin_mat)
		fingers.scale = Vector3(1.3, 1.0, 0.55)

		if sx > 0.0:
			right_arm_pivot = arm_p
			right_forearm_pivot = fore_p
		else:
			left_arm_pivot = arm_p
			arm_p.rotation_degrees = Vector3(6, 0, 5)
			fore_p.rotation_degrees = Vector3(-22, 0, 0)

	_cyl(torso_pivot, 0.052, 0.058, 0.11, Vector3(0, 0.52, 0.005), skin_mat)

	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 0.64, 0.012)
	torso_pivot.add_child(head_pivot)

	var cranium := _sphere(head_pivot, 0.098, Vector3(0, 0.025, -0.005), skin_mat)
	cranium.scale = Vector3(0.92, 1.05, 1.02)
	var jaw := _sphere(head_pivot, 0.082, Vector3(0, -0.042, 0.012), skin_mat)
	jaw.scale = Vector3(0.84, 0.94, 0.92)

	for sx in [-1.0, 1.0]:
		var ear := _sphere(head_pivot, 0.024, Vector3(sx * 0.090, 0.0, -0.008), skin_mat)
		ear.scale = Vector3(0.45, 1.15, 0.72)

	var sclera_mat := StandardMaterial3D.new()
	sclera_mat.albedo_color = Color(0.96, 0.96, 0.95)
	sclera_mat.roughness = 0.25
	var iris_mat := StandardMaterial3D.new()
	iris_mat.albedo_color = eye_col
	iris_mat.roughness = 0.20
	var pupil_mat := StandardMaterial3D.new()
	pupil_mat.albedo_color = Color(0.03, 0.03, 0.04)
	pupil_mat.roughness = 0.15

	for sx in [-1.0, 1.0]:
		var eye_root := Node3D.new()
		eye_root.position = Vector3(sx * 0.033, 0.014, 0.084)
		head_pivot.add_child(eye_root)
		var sclera := _sphere(eye_root, 0.0145, Vector3.ZERO, sclera_mat)
		sclera.scale = Vector3(1.22, 0.85, 0.65)
		var iris := _sphere(eye_root, 0.0082, Vector3(0, 0, 0.0075), iris_mat)
		iris.scale = Vector3(1.0, 1.0, 0.45)
		var pupil := _sphere(eye_root, 0.0044, Vector3(0, 0, 0.0102), pupil_mat)
		pupil.scale = Vector3(1.0, 1.0, 0.35)
		var lid := _sphere(eye_root, 0.0158, Vector3(0, 0.011, 0.002), skin_mat)
		lid.scale = Vector3(1.28, 0.55, 0.80)
		if sx < 0.0:
			eye_l_node = eye_root
			lid_l = lid
		else:
			eye_r_node = eye_root
			lid_r = lid

	for sx in [-1.0, 1.0]:
		var bp := Node3D.new()
		bp.position = Vector3(sx * 0.034, 0.036, 0.089)
		head_pivot.add_child(bp)
		var b_mesh := _box(bp, Vector3(0.032, 0.0068, 0.008), Vector3.ZERO, hair_mat)
		b_mesh.rotation_degrees = Vector3(0, sx * -10, 0)
		if sx < 0.0:
			brow_l = bp
		else:
			brow_r = bp

	nose_node = Node3D.new()
	nose_node.position = Vector3(0, -0.006, 0.094)
	head_pivot.add_child(nose_node)
	var bridge := _box(nose_node, Vector3(0.013, 0.032, 0.018), Vector3(0, 0.007, -0.003), skin_mat)
	bridge.rotation_degrees = Vector3(14, 0, 0)
	var tip := _sphere(nose_node, 0.011, Vector3(0, -0.010, 0.004), skin_mat)
	tip.scale = Vector3(1.15, 0.82, 0.95)

	mouth_pivot = Node3D.new()
	mouth_pivot.position = Vector3(0, -0.048, 0.086)
	head_pivot.add_child(mouth_pivot)
	var lip_mat := MatLib.skin(skin_col.lerp(Color(0.62, 0.28, 0.26), 0.45))
	var dark_mouth := StandardMaterial3D.new()
	dark_mouth.albedo_color = Color(0.18, 0.06, 0.06)
	mouth_upper = _box(mouth_pivot, Vector3(0.038, 0.0055, 0.009), Vector3(0, 0.003, 0.002), lip_mat)
	mouth_lower = _box(mouth_pivot, Vector3(0.034, 0.0062, 0.009), Vector3(0, -0.005, 0.001), lip_mat)
	mouth_inner = _box(mouth_pivot, Vector3(0.028, 0.012, 0.006), Vector3(0, -0.002, -0.001), dark_mouth)

	if has_beard:
		var beard := _sphere(head_pivot, 0.084, Vector3(0, -0.056, 0.018), hair_mat)
		beard.scale = Vector3(0.86, 0.68, 0.88)
		_box(head_pivot, Vector3(0.046, 0.011, 0.014), Vector3(0, -0.036, 0.091), hair_mat)

	if has_glasses:
		var frame_mat := MatLib.brass(Color(0.22, 0.19, 0.16))
		for sx in [-1.0, 1.0]:
			var rim := _cyl(head_pivot, 0.019, 0.019, 0.005, Vector3(sx * 0.034, 0.014, 0.100), frame_mat)
			rim.rotation_degrees = Vector3(90, 0, 0)
		_box(head_pivot, Vector3(0.016, 0.004, 0.004), Vector3(0, 0.016, 0.101), frame_mat)

	if hijab:
		var hmat := MatLib.fabric(hijab_col, 0.85)
		var hood := _sphere(head_pivot, 0.112, Vector3(0, 0.016, -0.018), hmat)
		hood.scale = Vector3(0.98, 1.10, 1.06)
		var drape := _cyl(head_pivot, 0.10, 0.135, 0.16, Vector3(0, -0.09, -0.015), hmat)
		drape.scale = Vector3(1.02, 1.0, 0.90)
	else:
		_build_hairstyle(hairstyle, hair_mat)

	_apply_expression(1.0)


func _build_hairstyle(style: String, hair_mat: StandardMaterial3D) -> void:
	var crown := _sphere(head_pivot, 0.103, Vector3(0, 0.042, -0.016), hair_mat)
	crown.scale = Vector3(0.95, 0.96, 1.04)
	match style:
		"judge_silver":
			var swept := _sphere(head_pivot, 0.088, Vector3(0, 0.056, -0.025), hair_mat)
			swept.scale = Vector3(0.96, 0.72, 1.08)
		"slick":
			var crest := _box(head_pivot, Vector3(0.11, 0.045, 0.14), Vector3(0, 0.095, -0.01), hair_mat)
			crest.rotation_degrees = Vector3(-12, 0, 0)
		"bun":
			_sphere(head_pivot, 0.048, Vector3(0, 0.035, -0.125), hair_mat)
			var bang := _sphere(head_pivot, 0.068, Vector3(0.025, 0.082, 0.045), hair_mat)
			bang.scale = Vector3(1.1, 0.45, 0.75)
		"tousled":
			for i in range(3):
				var tuft := _sphere(head_pivot, 0.038, Vector3(-0.04 + float(i) * 0.04, 0.098, 0.03), hair_mat)
				tuft.scale = Vector3(1.1, 0.65, 1.1)
		_:
			var part := _sphere(head_pivot, 0.075, Vector3(0.022, 0.085, 0.025), hair_mat)
			part.scale = Vector3(1.18, 0.50, 0.95)
	for sx in [-1.0, 1.0]:
		_box(head_pivot, Vector3(0.014, 0.055, 0.026), Vector3(sx * 0.089, 0.025, 0.012), hair_mat)


func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _cyl(parent: Node3D, top: float, bottom: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	m.radial_segments = 16
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _capsule(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = 14
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 16
	m.rings = 10
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi
