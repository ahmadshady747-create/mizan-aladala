extends Node3D
## CrimeScene — مسرح الجريمة ثلاثي الأبعاد (الإصدار 1.4.3 — خمس بيئات مميزة للفصول الخمسة وأدلة مرئية تفاعلية)
## حتمي بالكامل (صفر عشوائية، صفر صوت).

signal spot_clicked(idx: int)

const MatLib = preload("res://scripts/material_lib.gd")

var camera: Camera3D
var env_root: Node3D
var cam_target_pos: Vector3 = Vector3(0.0, 2.8, 5.6)
var cam_target_look: Vector3 = Vector3(0.0, 1.0, -1.0)
var spot_markers: Array = []
var spot_rings: Array = []
var spot_mats: Array = []
var spot_base_positions: Array = []
var spot_visual_details: Array = []
var spot_labels: Array = []
var spot_inspected_flags: Array = [false, false, false]
var current_chapter: int = 1
var focused_spot: int = -1
var scene_prop_count: int = 0
var scene_light_count: int = 0
var time: float = 0.0

const CHAPTER_INFO := {
	1: {
		"theme": "المتجر المغلق وخزنة العرض",
		"desc": "أجواء ليلية هادئة داخل متجر ومخزن خزائن: واجهة عرض زجاجية، خزنة فولاذية مركزية، وباب خلفي مراقب بالكاميرا.",
		"cams": {
			-1: [Vector3(0.0, 2.85, 5.65), Vector3(0.0, 1.05, -1.1)],
			0: [Vector3(-1.15, 1.85, 1.35), Vector3(-2.6, 0.95, -1.6)],
			1: [Vector3(0.0, 1.95, 0.65), Vector3(0.0, 1.15, -2.75)],
			2: [Vector3(1.15, 1.95, 1.35), Vector3(2.6, 1.15, -1.6)],
		},
		"spots": [
			Vector3(-2.6, 1.48, -1.6),
			Vector3(0.0, 1.62, -2.75),
			Vector3(2.6, 1.56, -1.6),
		],
		"visuals": [
			"منضدة العرض الزجاجية وصندوق النقود المفتوح مع أثر خيط قماشي وعلبة مقتنيات.",
			"باب الخزنة الفولاذية بقرصها النحاسي ولوحة الإنذار والليزر.",
			"الباب الخلفي المعدني وكاميرا المراقبة العلوية مع أثر الغبار على العتبة.",
		],
	},
	2: {
		"theme": "مكتب العقود والمحاسبة",
		"desc": "مكتب إداري دافئ بإضاءة مصباح نحاسي: طاولة الطابعة الملونة، مكتب العقود المختومة، وخزانة الأرشيف.",
		"cams": {
			-1: [Vector3(0.0, 2.75, 5.55), Vector3(0.0, 1.05, -1.1)],
			0: [Vector3(-1.15, 1.82, 1.35), Vector3(-2.6, 0.95, -1.6)],
			1: [Vector3(0.0, 1.88, 0.85), Vector3(0.0, 0.96, -2.35)],
			2: [Vector3(1.15, 1.92, 1.35), Vector3(2.6, 1.15, -1.6)],
		},
		"spots": [
			Vector3(-2.6, 1.48, -1.6),
			Vector3(0.0, 1.46, -2.35),
			Vector3(2.6, 1.62, -1.6),
		],
		"visuals": [
			"طابعة المستندات الملونة ورزمة أوراق العلامة المائية ومسودات الفواتير.",
			"طاولة الاجتماعات وعليها صفحات العقد المفتوحة والختم النحاسي والعدسة المكبرة.",
			"خزانة الأرشيف الخشبية ذات الملفات المرقمة ودفتر الإيصالات وتقويم الحائط.",
		],
	},
	3: {
		"theme": "الزقاق الليلي المبلّل والجسر الحديدي",
		"desc": "شارع ليلي مبلّل بضوء عمود إنارة كهرماني وظلال زرقاء باردة: رصيف إسمنتي، جسر حديدي، ولوحة تحكم.",
		"cams": {
			-1: [Vector3(0.0, 2.95, 5.85), Vector3(0.0, 1.0, -1.2)],
			0: [Vector3(-1.15, 1.95, 1.45), Vector3(-2.6, 1.15, -1.6)],
			1: [Vector3(0.0, 1.75, 1.05), Vector3(0.0, 0.55, -2.2)],
			2: [Vector3(1.15, 1.95, 1.45), Vector3(2.6, 1.15, -1.6)],
		},
		"spots": [
			Vector3(-2.6, 1.62, -1.6),
			Vector3(0.0, 1.18, -2.2),
			Vector3(2.6, 1.60, -1.6),
		],
		"visuals": [
			"عمود الإنارة الحديدي وصندوق القواطع الكهربائية مع بقعة زيت ولافتة صيانة.",
			"رقعة الرصيف الإسمنتي المبلّل وبقايا العصا المكسورة وشظايا الزجاج.",
			"زاوية الجدار الحديدي للجسر وساعة الحائط المتوقفة وأثر ألياف القفاز.",
		],
	},
	4: {
		"theme": "برج الخوادم وبوابة الشحن الذكية",
		"desc": "بيئة تقنية ولوجستية حديثة بإضاءة زرقاء باردة: خزائن خوادم، بوابة بطاقات إلكترونية، ومحطة حاسوب.",
		"cams": {
			-1: [Vector3(0.0, 2.85, 5.65), Vector3(0.0, 1.1, -1.1)],
			0: [Vector3(-1.15, 1.92, 1.35), Vector3(-2.6, 1.15, -1.6)],
			1: [Vector3(0.0, 1.88, 0.85), Vector3(0.0, 1.02, -2.4)],
			2: [Vector3(1.15, 1.85, 1.35), Vector3(2.6, 0.98, -1.6)],
		},
		"spots": [
			Vector3(-2.6, 1.66, -1.6),
			Vector3(0.0, 1.54, -2.4),
			Vector3(2.6, 1.50, -1.6),
		],
		"visuals": [
			"خزانة الخوادم الفولاذية ومبدّل الشبكة مع كابل منفذ LAN ومؤشرات الجدار الناري.",
			"بوابة الدخول الإلكترونية وصندوق الشحن/العطاءات المختوم مع وحدة التتبع GPS.",
			"محطة الحاسوب الزجاجية وشاشة السجلات الزمنية المزامنة وقارئ البطاقة.",
		],
	},
	5: {
		"theme": "قاعة القصر الأثري والمختبر الغامض",
		"desc": "قاعة أثرية بأرضية رخامية وأعمدة كلاسيكية: مكتب المخطوطات، المرآة الكبرى وقارورة المختبر، والموقد الحجري.",
		"cams": {
			-1: [Vector3(0.0, 2.90, 5.75), Vector3(0.0, 1.15, -1.1)],
			0: [Vector3(-1.15, 1.85, 1.35), Vector3(-2.6, 0.98, -1.6)],
			1: [Vector3(0.0, 1.98, 0.75), Vector3(0.0, 1.18, -2.65)],
			2: [Vector3(1.15, 1.92, 1.35), Vector3(2.6, 1.10, -1.6)],
		},
		"spots": [
			Vector3(-2.6, 1.50, -1.6),
			Vector3(0.0, 1.68, -2.65),
			Vector3(2.6, 1.58, -1.6),
		],
		"visuals": [
			"مكتب المخطوطات الأثري وعليه الساعة الرملية الذهبية وكوب الخزف والمصباح الحراري.",
			"المرآة الكبرى ذات الإطار المذهب وأمامها قاعدة الرخام وقارورة الكاشف الزمردية.",
			"الموقد الحجري البارد والنافذة المثلّجة ووحدة تسجيل الأشرطة الصوتية.",
		],
	},
}


func _ready() -> void:
	position = Vector3(40.0, 0.0, 0.0)
	visible = false
	_build_camera()
	setup_scene(1, [])


func _process(delta: float) -> void:
	if not visible:
		return
	time += delta
	if camera != null:
		camera.position = camera.position.lerp(cam_target_pos, 0.09)
		camera.look_at(global_position + cam_target_look, Vector3.UP)
	for i in range(spot_markers.size()):
		var m: MeshInstance3D = spot_markers[i]
		var base_p: Vector3 = spot_base_positions[i] if i < spot_base_positions.size() else Vector3(0.0, 1.55, -2.0)
		m.position.y = base_p.y + sin(time * 2.8 + float(i) * 1.4) * 0.055
		m.rotation.y = time * 1.3 + float(i) * 0.8
		var pulse: float = 1.18 if focused_spot == i else 1.0
		m.scale = Vector3(pulse, pulse, pulse)
		if i < spot_rings.size():
			var ring: MeshInstance3D = spot_rings[i]
			ring.rotation.y = -time * 1.6


func _unhandled_input(event: InputEvent) -> void:
	if not visible or camera == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var best_idx: int = -1
			var best_dist: float = 68.0
			for i in range(spot_markers.size()):
				var m := spot_markers[i] as MeshInstance3D
				if m == null:
					continue
				var world_pos: Vector3 = m.global_position
				if camera.is_position_behind(world_pos):
					continue
				var screen_pt: Vector2 = camera.unproject_position(world_pos)
				var d: float = screen_pt.distance_to(mb.position)
				if d < best_dist:
					best_dist = d
					best_idx = i
			if best_idx != -1:
				spot_clicked.emit(best_idx)


func setup_scene(chapter_id: int, hotspot_data: Array = []) -> void:
	current_chapter = clampi(chapter_id, 1, 5)
	focused_spot = -1
	spot_inspected_flags = [false, false, false]
	spot_labels.clear()
	for i in range(3):
		if i < hotspot_data.size():
			var item: Variant = hotspot_data[i]
			if item is Dictionary:
				spot_labels.append(String((item as Dictionary).get("label", "نقطة %d" % (i + 1))))
			else:
				spot_labels.append(String(item))
		else:
			spot_labels.append("نقطة %d" % (i + 1))
	_rebuild_chapter_environment(current_chapter)
	for i in range(spot_mats.size()):
		set_spot_inspected(i, false)
	focus_spot(-1)


func set_spot_inspected(idx: int, done: bool) -> void:
	if idx < 0 or idx >= spot_mats.size():
		return
	spot_inspected_flags[idx] = done
	var mat: StandardMaterial3D = spot_mats[idx]
	if done:
		mat.albedo_color = Color(0.20, 0.82, 0.36)
		mat.emission = Color(0.20, 0.82, 0.36)
		mat.emission_energy_multiplier = 0.90
	else:
		mat.albedo_color = Color(0.96, 0.74, 0.18)
		mat.emission = Color(0.96, 0.74, 0.18)
		mat.emission_energy_multiplier = 0.75


func focus_spot(idx: int) -> void:
	focused_spot = idx
	var info: Dictionary = CHAPTER_INFO.get(current_chapter, CHAPTER_INFO[1])
	var cams: Dictionary = info["cams"]
	var p: Array = cams.get(idx, cams[-1])
	cam_target_pos = p[0]
	cam_target_look = p[1]


func activate_camera() -> void:
	visible = true
	if camera != null:
		camera.current = true


func set_portrait_mode(is_portrait: bool) -> void:
	if camera != null:
		camera.fov = 64.0 if is_portrait else 52.0


func get_current_chapter() -> int:
	return current_chapter


func get_chapter_theme_name(chapter_id: int = -1) -> String:
	var ch: int = current_chapter if chapter_id < 1 else clampi(chapter_id, 1, 5)
	return String(CHAPTER_INFO[ch]["theme"])


func get_chapter_atmosphere_desc(chapter_id: int = -1) -> String:
	var ch: int = current_chapter if chapter_id < 1 else clampi(chapter_id, 1, 5)
	return String(CHAPTER_INFO[ch]["desc"])


func get_spot_visual_detail(idx: int) -> String:
	if idx >= 0 and idx < spot_visual_details.size():
		return String(spot_visual_details[idx])
	return ""


func get_spot_count() -> int:
	return spot_markers.size()


func get_prop_count() -> int:
	return scene_prop_count


func is_spot_inspected(idx: int) -> bool:
	if idx >= 0 and idx < spot_inspected_flags.size():
		return bool(spot_inspected_flags[idx])
	return false


func get_scene_diagnostics() -> Dictionary:
	var done_cnt := 0
	for f in spot_inspected_flags:
		if f:
			done_cnt += 1
	return {
		"chapter": current_chapter,
		"theme_name": get_chapter_theme_name(current_chapter),
		"prop_count": scene_prop_count,
		"spot_count": spot_markers.size(),
		"light_count": scene_light_count,
		"inspected_count": done_cnt,
		"focused_spot": focused_spot,
	}


# ---------- بناء الكاميرا وإعادة توليد بيئة كل فصل ----------

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = cam_target_pos
	camera.fov = 52.0
	camera.current = false
	add_child(camera)
	camera.look_at(global_position + cam_target_look, Vector3.UP)


func _rebuild_chapter_environment(chapter_id: int) -> void:
	spot_markers.clear()
	spot_rings.clear()
	spot_mats.clear()
	spot_base_positions.clear()
	spot_visual_details.clear()
	scene_prop_count = 0
	scene_light_count = 0

	if env_root != null:
		env_root.queue_free()
		env_root = null

	env_root = Node3D.new()
	env_root.name = "ChapterEnv_%d" % chapter_id
	add_child(env_root)

	var info: Dictionary = CHAPTER_INFO.get(chapter_id, CHAPTER_INFO[1])
	var spots: Array = info["spots"]
	var visuals: Array = info["visuals"]
	for i in range(3):
		spot_base_positions.append(spots[i])
		spot_visual_details.append(visuals[i])

	match chapter_id:
		1:
			_build_chapter1_shop()
		2:
			_build_chapter2_office()
		3:
			_build_chapter3_night_alley()
		4:
			_build_chapter4_server_tower()
		5:
			_build_chapter5_mansion_lab()

	# بناء العلامات التفاعلية الثلاث وحلقاتها النحاسية فوق الأدلة المرئية
	var brass_ring_mat := MatLib.brass(Color(0.88, 0.70, 0.25))
	for i in range(3):
		var sp: Vector3 = spot_base_positions[i]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.96, 0.74, 0.18)
		mat.emission_enabled = true
		mat.emission = Color(0.96, 0.74, 0.18)
		mat.emission_energy_multiplier = 0.75
		mat.roughness = 0.25

		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.14
		sm.height = 0.28
		mi.mesh = sm
		mi.position = sp
		mi.material_override = mat
		env_root.add_child(mi)
		spot_markers.append(mi)
		spot_mats.append(mat)

		var ring := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.24
		cm.bottom_radius = 0.26
		cm.height = 0.02
		ring.mesh = cm
		ring.position = Vector3(sp.x, sp.y - 0.34, sp.z)
		ring.material_override = brass_ring_mat
		env_root.add_child(ring)
		spot_rings.append(ring)


# ---------- الفصل 1: المتجر المغلق وخزنة العرض ----------

func _build_chapter1_shop() -> void:
	_add_dir_light(Vector3(-46, -24, 0), Color(0.95, 0.88, 0.78), 1.05)
	_add_omni_light(Vector3(-2.4, 2.7, -1.4), Color(1.0, 0.86, 0.62), 1.15, 6.5)
	_add_omni_light(Vector3(0.0, 2.9, -2.4), Color(0.75, 0.86, 1.0), 0.85, 6.5)
	_add_omni_light(Vector3(2.5, 2.6, -1.5), Color(0.35, 0.92, 0.55), 0.55, 4.5)

	var floor_mat := MatLib.wood(Color(0.28, 0.21, 0.16), 0.36, 4.0)
	var wall_mat := MatLib.wood(Color(0.36, 0.29, 0.23), 0.48, 3.0)
	var counter_wood := MatLib.wood(Color(0.22, 0.13, 0.08), 0.32, 2.0)
	var steel_mat := _metal_mat(Color(0.22, 0.25, 0.29), 0.34, 0.82)
	var brass_mat := MatLib.brass()
	var velvet_mat := MatLib.fabric(Color(0.48, 0.09, 0.14), 0.92, 4.0)
	var glass_mat := _glass_mat(Color(0.62, 0.82, 0.90))

	_box(Vector3(10.5, 0.2, 8.5), Vector3(0, -0.1, -0.5), floor_mat)
	_box(Vector3(10.5, 4.2, 0.25), Vector3(0, 2.1, -4.4), wall_mat)
	_box(Vector3(0.25, 4.2, 8.5), Vector3(-5.1, 2.1, -0.5), wall_mat)
	_box(Vector3(0.25, 4.2, 8.5), Vector3(5.1, 2.1, -0.5), wall_mat)

	# Spot 0: منضدة العرض الزجاجية وصندوق النقود + خيط أحمر وخاتم
	_box(Vector3(2.2, 0.72, 1.05), Vector3(-2.6, 0.36, -1.6), counter_wood)
	_box(Vector3(2.15, 0.34, 1.0), Vector3(-2.6, 0.89, -1.6), glass_mat)
	_box(Vector3(1.85, 0.04, 0.78), Vector3(-2.6, 0.74, -1.6), velvet_mat)
	_box(Vector3(0.46, 0.16, 0.34), Vector3(-2.95, 1.14, -1.55), steel_mat)
	_cyl(0.065, 0.065, 0.025, Vector3(-2.35, 1.08, -1.55), brass_mat)
	_box(Vector3(0.22, 0.015, 0.03), Vector3(-2.15, 1.08, -1.62), _emissive_mat(Color(0.85, 0.14, 0.16), 0.25))

	# Spot 1: الخزنة الفولاذية المركزية بقرص النحاس ولوحة الإنذار والليزر
	_box(Vector3(1.65, 1.55, 1.15), Vector3(0.0, 0.775, -2.85), steel_mat)
	_cyl(0.18, 0.18, 0.07, Vector3(0.0, 0.92, -2.25), brass_mat).rotation_degrees = Vector3(90, 0, 0)
	_box(Vector3(0.26, 0.34, 0.06), Vector3(-0.48, 1.02, -2.26), _emissive_mat(Color(0.18, 0.68, 0.88), 0.45))
	_box(Vector3(0.03, 0.85, 0.03), Vector3(0.68, 0.85, -2.26), _emissive_mat(Color(0.95, 0.18, 0.18), 0.75))

	# Spot 2: الباب الخلفي المعدني وكاميرا المراقبة العلوية وعتبة الغبار
	_box(Vector3(1.45, 2.35, 0.22), Vector3(2.6, 1.175, -2.05), steel_mat)
	_box(Vector3(0.22, 0.05, 0.12), Vector3(2.15, 1.08, -1.90), brass_mat)
	_box(Vector3(0.26, 0.18, 0.34), Vector3(2.6, 2.55, -1.85), steel_mat)
	_sphere(0.045, Vector3(2.68, 2.55, -1.67), _emissive_mat(Color(0.20, 0.95, 0.42), 0.95))
	_box(Vector3(1.35, 0.03, 0.55), Vector3(2.6, 0.015, -1.55), MatLib.fabric(Color(0.42, 0.38, 0.32), 0.95, 4.0))


# ---------- الفصل 2: مكتب العقود والمحاسبة ----------

func _build_chapter2_office() -> void:
	_add_dir_light(Vector3(-44, -28, 0), Color(1.0, 0.90, 0.74), 1.15)
	_add_omni_light(Vector3(0.0, 2.6, -2.1), Color(1.0, 0.82, 0.50), 1.25, 7.0)
	_add_omni_light(Vector3(-2.5, 2.5, -1.5), Color(0.95, 0.88, 0.76), 0.85, 6.0)

	var floor_mat := MatLib.wood(Color(0.26, 0.16, 0.10), 0.30, 3.5)
	var wall_mat := MatLib.wood(Color(0.34, 0.22, 0.14), 0.40, 2.5)
	var desk_mat := MatLib.wood(Color(0.20, 0.11, 0.06), 0.28, 2.0)
	var rug_mat := MatLib.fabric(Color(0.46, 0.10, 0.14), 0.92, 6.0)
	var paper_mat := MatLib.fabric(Color(0.96, 0.93, 0.86), 0.78, 1.0)
	var brass_mat := MatLib.brass()
	var leather_mat := MatLib.leather(Color(0.24, 0.08, 0.08))

	_box(Vector3(10.5, 0.2, 8.5), Vector3(0, -0.1, -0.5), floor_mat)
	_box(Vector3(10.5, 4.2, 0.25), Vector3(0, 2.1, -4.4), wall_mat)
	_box(Vector3(0.25, 4.2, 8.5), Vector3(-5.1, 2.1, -0.5), wall_mat)
	_box(Vector3(0.25, 4.2, 8.5), Vector3(5.1, 2.1, -0.5), wall_mat)
	_box(Vector3(5.8, 0.03, 4.2), Vector3(0, 0.015, -1.0), rug_mat)

	# Spot 0: طاولة الطابعة الملونة ومسودات الفواتير
	_box(Vector3(1.95, 0.84, 1.0), Vector3(-2.6, 0.42, -1.6), desk_mat)
	_box(Vector3(0.68, 0.36, 0.54), Vector3(-2.75, 1.02, -1.6), _metal_mat(Color(0.84, 0.84, 0.86), 0.45, 0.25))
	_box(Vector3(0.42, 0.05, 0.30), Vector3(-2.15, 0.865, -1.55), paper_mat)
	_box(Vector3(0.36, 0.02, 0.26), Vector3(-2.15, 0.90, -1.55), _emissive_mat(Color(0.88, 0.72, 0.32), 0.20))

	# Spot 1: مكتب العقود المركزي والختم الرسمي والمصباح النحاسي
	_box(Vector3(2.4, 0.88, 1.2), Vector3(0.0, 0.44, -2.35), desk_mat)
	_box(Vector3(0.55, 0.03, 0.38), Vector3(-0.22, 0.895, -2.30), paper_mat)
	_box(Vector3(0.55, 0.03, 0.38), Vector3(0.38, 0.895, -2.30), paper_mat)
	_cyl(0.045, 0.055, 0.11, Vector3(0.08, 0.94, -2.18), brass_mat)
	_cyl(0.07, 0.09, 0.38, Vector3(-0.82, 1.07, -2.55), brass_mat)
	_sphere(0.15, Vector3(-0.82, 1.32, -2.55), _emissive_mat(Color(0.24, 0.68, 0.38), 0.65))

	# Spot 2: خزانة الأرشيف وسجلات الإيصالات والتقويم
	_box(Vector3(1.45, 2.15, 0.85), Vector3(2.6, 1.075, -1.65), desk_mat)
	for row_y in [0.55, 1.15, 1.75]:
		_box(Vector3(1.25, 0.44, 0.06), Vector3(2.6, row_y, -1.20), leather_mat)
		_box(Vector3(0.22, 0.04, 0.05), Vector3(2.6, row_y, -1.16), brass_mat)
	_box(Vector3(0.45, 0.55, 0.04), Vector3(2.6, 2.55, -1.55), paper_mat)


# ---------- الفصل 3: الزقاق الليلي المبلّل والجسر الحديدي ----------

func _build_chapter3_night_alley() -> void:
	_add_dir_light(Vector3(-40, 32, 0), Color(0.46, 0.58, 0.88), 0.72)
	_add_omni_light(Vector3(-2.4, 3.1, -1.5), Color(1.0, 0.74, 0.34), 1.45, 7.5)
	_add_omni_light(Vector3(2.4, 2.3, -1.5), Color(0.88, 0.24, 0.22), 0.65, 5.0)

	var asphalt_mat := _metal_mat(Color(0.14, 0.16, 0.20), 0.22, 0.18)
	var puddle_mat := _metal_mat(Color(0.18, 0.26, 0.36), 0.08, 0.65)
	var brick_mat := MatLib.fabric(Color(0.32, 0.17, 0.14), 0.92, 6.0)
	var iron_mat := _metal_mat(Color(0.18, 0.20, 0.24), 0.40, 0.78)
	var wood_stick_mat := MatLib.wood(Color(0.38, 0.24, 0.13), 0.55, 2.0)

	_box(Vector3(11.0, 0.2, 9.0), Vector3(0, -0.1, -0.5), asphalt_mat)
	_box(Vector3(3.2, 0.02, 2.2), Vector3(-0.3, 0.012, -1.8), puddle_mat)
	_box(Vector3(11.0, 4.4, 0.3), Vector3(0, 2.2, -4.5), brick_mat)
	_box(Vector3(0.3, 4.4, 9.0), Vector3(-5.2, 2.2, -0.5), brick_mat)
	_box(Vector3(0.3, 4.4, 9.0), Vector3(5.2, 2.2, -0.5), brick_mat)
	# عوارض الجسر الحديدي في الخلفية
	_box(Vector3(10.6, 0.26, 0.35), Vector3(0, 2.75, -4.15), iron_mat)
	for gx in [-4.0, -2.0, 0.0, 2.0, 4.0]:
		_box(Vector3(0.18, 1.35, 0.25), Vector3(gx, 3.35, -4.15), iron_mat)

	# Spot 0: عمود الإنارة الحديدي ولوحة القواطع الكهربائية
	_cyl(0.07, 0.10, 3.2, Vector3(-2.75, 1.6, -1.75), iron_mat)
	_sphere(0.18, Vector3(-2.75, 3.25, -1.75), _emissive_mat(Color(1.0, 0.78, 0.36), 1.15))
	_box(Vector3(0.52, 0.68, 0.24), Vector3(-2.35, 1.05, -1.55), iron_mat)
	_box(Vector3(0.28, 0.18, 0.03), Vector3(-2.35, 1.05, -1.42), _emissive_mat(Color(0.92, 0.62, 0.18), 0.45))

	# Spot 1: الرصيف الإسمنتي المبلّل والعصا المكسورة وشظايا الزجاج
	_box(Vector3(1.85, 0.05, 1.35), Vector3(0.0, 0.025, -2.2), _metal_mat(Color(0.34, 0.36, 0.38), 0.65, 0.10))
	var stick := _cyl(0.03, 0.035, 0.78, Vector3(-0.18, 0.08, -2.15), wood_stick_mat)
	stick.rotation_degrees = Vector3(0, 28, 90)
	_box(Vector3(0.16, 0.02, 0.14), Vector3(0.26, 0.06, -2.08), _glass_mat(Color(0.75, 0.90, 0.96)))

	# Spot 2: زاوية الجدار الحديدي وساعة الحائط المتوقفة وأثر القفاز
	_box(Vector3(1.35, 1.25, 0.22), Vector3(2.6, 0.625, -1.75), iron_mat)
	_cyl(0.26, 0.26, 0.07, Vector3(2.6, 1.75, -1.75), MatLib.fabric(Color(0.92, 0.90, 0.85), 0.5, 1.0)).rotation_degrees = Vector3(90, 0, 0)
	_box(Vector3(0.18, 0.04, 0.14), Vector3(2.55, 1.27, -1.72), MatLib.fabric(Color(0.24, 0.28, 0.34), 0.9, 2.0))


# ---------- الفصل 4: برج الخوادم وبوابة الشحن الذكية ----------

func _build_chapter4_server_tower() -> void:
	_add_dir_light(Vector3(-48, -20, 0), Color(0.74, 0.86, 1.0), 1.05)
	_add_omni_light(Vector3(-2.5, 2.6, -1.5), Color(0.28, 0.68, 1.0), 1.15, 6.5)
	_add_omni_light(Vector3(0.0, 2.7, -2.2), Color(0.86, 0.92, 1.0), 0.95, 6.5)
	_add_omni_light(Vector3(2.5, 2.4, -1.5), Color(0.32, 0.85, 0.72), 0.90, 6.0)

	var slate_floor := _metal_mat(Color(0.16, 0.19, 0.24), 0.28, 0.45)
	var glass_wall := _glass_mat(Color(0.34, 0.52, 0.72))
	var rack_metal := _metal_mat(Color(0.12, 0.14, 0.18), 0.32, 0.85)
	var cyan_led := _emissive_mat(Color(0.22, 0.78, 1.0), 0.95)
	var green_led := _emissive_mat(Color(0.22, 0.92, 0.52), 0.85)
	var cargo_mat := MatLib.fabric(Color(0.24, 0.32, 0.42), 0.62, 3.0)

	_box(Vector3(10.5, 0.2, 8.5), Vector3(0, -0.1, -0.5), slate_floor)
	_box(Vector3(10.5, 4.2, 0.22), Vector3(0, 2.1, -4.4), glass_wall)
	_box(Vector3(0.22, 4.2, 8.5), Vector3(-5.1, 2.1, -0.5), rack_metal)
	_box(Vector3(0.22, 4.2, 8.5), Vector3(5.1, 2.1, -0.5), rack_metal)

	# Spot 0: خزانة الخوادم ومنفذ الشبكة LAN
	_box(Vector3(1.25, 2.25, 0.95), Vector3(-2.6, 1.125, -1.65), rack_metal)
	for ly in [0.65, 1.05, 1.45, 1.85]:
		_box(Vector3(0.95, 0.05, 0.04), Vector3(-2.6, ly, -1.16), cyan_led)
	_box(Vector3(0.06, 0.42, 0.06), Vector3(-2.32, 1.15, -1.14), _emissive_mat(Color(0.96, 0.68, 0.18), 0.85))

	# Spot 1: بوابة الدخول وصندوق الشحن/العطاءات المختوم + GPS
	_box(Vector3(0.32, 1.15, 0.95), Vector3(-0.78, 0.575, -2.4), rack_metal)
	_box(Vector3(0.32, 1.15, 0.95), Vector3(0.78, 0.575, -2.4), rack_metal)
	_box(Vector3(0.14, 0.18, 0.06), Vector3(0.78, 1.05, -1.90), green_led)
	_box(Vector3(0.72, 0.54, 0.64), Vector3(0.0, 0.27, -2.4), cargo_mat)
	_box(Vector3(0.18, 0.06, 0.12), Vector3(0.0, 0.57, -2.35), cyan_led)

	# Spot 2: محطة الحاسوب الزجاجية وسجل البوابات
	_box(Vector3(1.95, 0.82, 0.98), Vector3(2.6, 0.41, -1.6), glass_wall)
	_box(Vector3(0.74, 0.46, 0.05), Vector3(2.6, 1.12, -1.72), rack_metal)
	_box(Vector3(0.68, 0.40, 0.06), Vector3(2.6, 1.12, -1.70), cyan_led)
	_box(Vector3(0.24, 0.04, 0.16), Vector3(2.25, 0.84, -1.45), green_led)


# ---------- الفصل 5: قاعة القصر الأثري والمختبر الغامض ----------

func _build_chapter5_mansion_lab() -> void:
	_add_dir_light(Vector3(-45, 26, 0), Color(0.72, 0.84, 0.98), 0.88)
	_add_omni_light(Vector3(-2.4, 2.5, -1.5), Color(1.0, 0.82, 0.52), 1.25, 6.5)
	_add_omni_light(Vector3(0.0, 2.8, -2.4), Color(0.45, 0.90, 0.78), 0.90, 6.5)

	var marble_floor := _metal_mat(Color(0.78, 0.77, 0.74), 0.24, 0.15)
	var emerald_carpet := MatLib.fabric(Color(0.10, 0.34, 0.30), 0.90, 6.0)
	var stone_wall := MatLib.fabric(Color(0.32, 0.30, 0.28), 0.86, 4.0)
	var antique_wood := MatLib.wood(Color(0.22, 0.12, 0.07), 0.30, 2.0)
	var brass_mat := MatLib.brass()
	var vial_glass := _emissive_mat(Color(0.22, 0.82, 0.64), 0.55)

	_box(Vector3(10.5, 0.2, 8.5), Vector3(0, -0.1, -0.5), marble_floor)
	_box(Vector3(4.6, 0.03, 4.4), Vector3(0, 0.015, -1.2), emerald_carpet)
	_box(Vector3(10.5, 4.4, 0.28), Vector3(0, 2.2, -4.4), stone_wall)
	_box(Vector3(0.28, 4.4, 8.5), Vector3(-5.1, 2.2, -0.5), stone_wall)
	_box(Vector3(0.28, 4.4, 8.5), Vector3(5.1, 2.2, -0.5), stone_wall)
	for cx in [-3.8, 3.8]:
		_cyl(0.24, 0.28, 4.1, Vector3(cx, 2.05, -3.95), marble_floor)

	# Spot 0: مكتب المخطوطات والساعة الرملية الذهبية وكوب الخزف
	_box(Vector3(2.05, 0.86, 1.05), Vector3(-2.6, 0.43, -1.6), antique_wood)
	_cyl(0.09, 0.09, 0.28, Vector3(-2.85, 1.02, -1.55), brass_mat)
	_sphere(0.075, Vector3(-2.85, 1.02, -1.55), _emissive_mat(Color(0.96, 0.78, 0.30), 0.65))
	_box(Vector3(0.48, 0.03, 0.34), Vector3(-2.35, 0.875, -1.55), MatLib.fabric(Color(0.94, 0.89, 0.78), 0.8, 1.0))
	_cyl(0.055, 0.045, 0.12, Vector3(-2.12, 0.92, -1.48), marble_floor)

	# Spot 1: المرآة الكبرى وقاعدة الرخام وقارورة المختبر الزمردية
	_box(Vector3(1.55, 2.35, 0.12), Vector3(0.0, 2.15, -4.18), brass_mat)
	_box(Vector3(1.32, 2.10, 0.14), Vector3(0.0, 2.15, -4.15), _metal_mat(Color(0.72, 0.82, 0.88), 0.06, 0.92))
	_box(Vector3(0.95, 1.02, 0.85), Vector3(0.0, 0.51, -2.65), marble_floor)
	_cyl(0.065, 0.065, 0.24, Vector3(0.0, 1.15, -2.65), vial_glass)

	# Spot 2: الموقد الحجري والنافذة المثلّجة ووحدة التسجيل الصوتي
	_box(Vector3(1.55, 1.35, 0.85), Vector3(2.6, 0.675, -1.75), stone_wall)
	_box(Vector3(0.85, 0.65, 0.55), Vector3(2.6, 0.38, -1.55), _metal_mat(Color(0.12, 0.12, 0.14), 0.85, 0.1))
	_box(Vector3(0.56, 0.24, 0.36), Vector3(2.6, 1.47, -1.68), brass_mat)
	_cyl(0.09, 0.09, 0.04, Vector3(2.46, 1.61, -1.68), _metal_mat(Color(0.16, 0.18, 0.22), 0.3, 0.8))
	_cyl(0.09, 0.09, 0.04, Vector3(2.74, 1.61, -1.68), _metal_mat(Color(0.16, 0.18, 0.22), 0.3, 0.8))


# ---------- أدوات البناء والإضاءة والخامات ----------

func _add_dir_light(rot_deg: Vector3, col: Color, energy: float) -> void:
	var dl := DirectionalLight3D.new()
	dl.rotation_degrees = rot_deg
	dl.light_color = col
	dl.light_energy = energy
	dl.shadow_enabled = false
	env_root.add_child(dl)
	scene_light_count += 1


func _add_omni_light(pos: Vector3, col: Color, energy: float, rng: float) -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	ol.light_color = col
	ol.light_energy = energy
	ol.omni_range = rng
	ol.shadow_enabled = false
	env_root.add_child(ol)
	scene_light_count += 1


func _metal_mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


func _glass_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.12
	m.metallic = 0.15
	return m


func _emissive_mat(col: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	env_root.add_child(mi)
	scene_prop_count += 1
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
	env_root.add_child(mi)
	scene_prop_count += 1
	return mi


func _sphere(radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	env_root.add_child(mi)
	scene_prop_count += 1
	return mi
