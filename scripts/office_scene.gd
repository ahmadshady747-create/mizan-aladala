extends Node3D
## OfficeScene — مكتب المحامي ثلاثي الأبعاد التفاعلي (الإصدار 1.4.23 — «العالم هو القائمة»: 5 أشياء تفاعلية في الغرفة)

signal object_clicked(obj_id: String)

const HumanChar = preload("res://scripts/human_character.gd")
const MatLib = preload("res://scripts/material_lib.gd")

const OFFICE_INTERACTIVE_OBJECTS: Array = [
	{"id": "case_files", "label_ar": "ملفات القضايا على الطاولة", "pos": Vector3(-0.78, 1.00, -1.32), "cam_pos": Vector3(-0.9, 1.85, 1.6), "cam_look": Vector3(-0.75, 1.00, -1.35)},
	{"id": "tasks_board", "label_ar": "لوحة مهام المكتب على الحائط", "pos": Vector3(-2.15, 2.25, -4.20), "cam_pos": Vector3(-1.8, 2.25, 0.8), "cam_look": Vector3(-2.15, 2.20, -4.20)},
	{"id": "relationships_board", "label_ar": "لوحة العلاقات على الحائط", "pos": Vector3(2.15, 2.25, -4.20), "cam_pos": Vector3(1.8, 2.25, 0.8), "cam_look": Vector3(2.15, 2.20, -4.20)},
	{"id": "medals_shelf", "label_ar": "رف الأوسمة والإنجازات", "pos": Vector3(0.0, 2.85, -4.16), "cam_pos": Vector3(0.0, 2.65, 1.1), "cam_look": Vector3(0.0, 2.80, -4.16)},
	{"id": "desk_phone", "label_ar": "الهاتف على الطاولة (المحضر)", "pos": Vector3(0.82, 0.99, -1.30), "cam_pos": Vector3(0.95, 1.85, 1.6), "cam_look": Vector3(0.80, 0.98, -1.30)},
]

var camera: Camera3D
var tier2_nodes: Array = []
var tier3_nodes: Array = []
var lead_node: Node3D
var junior_node: Node3D
var consultant_node: Node3D
var wall_mat: StandardMaterial3D
var floor_mat: StandardMaterial3D
var office_objects: Dictionary = {}
var focused_object_id: String = "overview"
var cam_target_pos: Vector3 = Vector3(0.0, 2.2, 4.6)
var cam_target_look: Vector3 = Vector3(0.0, 1.3, -1.8)
var cam_current_look: Vector3 = Vector3(0.0, 1.3, -1.8)


func _ready() -> void:
	position = Vector3(-40.0, 0.0, 0.0)
	visible = false
	_build()


func _process(delta: float) -> void:
	if not visible or camera == null:
		return
	var t: float = clampf(delta * 4.2, 0.0, 1.0)
	camera.position = camera.position.lerp(cam_target_pos, t)
	cam_current_look = cam_current_look.lerp(cam_target_look, t)
	camera.look_at(global_position + cam_current_look, Vector3.UP)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or camera == null or not camera.current:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var hit_id: String = pick_object_at_screen_pos(mb.position)
			if not hit_id.is_empty():
				focus_object(hit_id)
				object_clicked.emit(hit_id)


func pick_object_at_screen_pos(screen_pos: Vector2) -> String:
	if camera == null or get_world_3d() == null:
		return ""
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return ""
	var origin: Vector3 = camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera.project_ray_normal(screen_pos)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 24.0)
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return ""
	var col: Object = hit.get("collider", null)
	if col != null and col.has_meta("office_obj_id"):
		return String(col.get_meta("office_obj_id"))
	return ""


func focus_object(obj_id: String) -> void:
	focused_object_id = obj_id
	if obj_id == "overview" or obj_id.is_empty():
		cam_target_pos = Vector3(0.0, 2.2, 4.6)
		cam_target_look = Vector3(0.0, 1.3, -1.8)
		return
	for item in OFFICE_INTERACTIVE_OBJECTS:
		if String(item["id"]) == obj_id:
			cam_target_pos = item["cam_pos"]
			cam_target_look = item["cam_look"]
			return


func get_interactive_objects() -> Array:
	return OFFICE_INTERACTIVE_OBJECTS.duplicate(true)


func update_office(level: int, junior_hired: bool, consultant_hired: bool, wins: int = 0) -> void:
	for n in tier2_nodes:
		n.visible = level >= 2
	for n in tier3_nodes:
		n.visible = level >= 3
	if lead_node != null:
		var l_tag: String = "lawyer_grand" if (level >= 3 or wins >= 16) else ("lawyer_senior" if (level >= 2 or wins >= 8) else "lawyer_junior")
		var l_label: String = "بدلة المكتب الفخم" if level >= 3 else ("بدلة المحامي المتمرس" if level >= 2 else "بدلة المحامي الصاعد")
		var l_suit := Color(0.09, 0.11, 0.16) if level >= 3 else (Color(0.16, 0.18, 0.22) if level >= 2 else Color(0.10, 0.16, 0.34))
		var l_tie := Color(0.88, 0.68, 0.24) if level >= 2 else Color(0.62, 0.14, 0.16)
		if lead_node.get_wardrobe_tag() != l_tag:
			lead_node.configure({
				"model_id": "sam", "role": "lawyer", "display_name": "المحامي الرئيسي",
				"wardrobe_tag": l_tag, "wardrobe_label_ar": l_label,
				"skin": Color(0.86, 0.68, 0.53), "hair": Color(0.11, 0.09, 0.08),
				"suit": l_suit, "tie": l_tie,
				"outfit": "suit", "hairstyle": "parted",
			}, 0.2)
	if junior_node != null:
		junior_node.visible = junior_hired
	if consultant_node != null:
		consultant_node.visible = consultant_hired
	if wall_mat != null and floor_mat != null:
		if level == 1:
			wall_mat.albedo_color = Color(0.12, 0.16, 0.24)
			floor_mat.albedo_color = Color(0.24, 0.18, 0.13)
		elif level == 2:
			wall_mat.albedo_color = Color(0.09, 0.13, 0.21)
			floor_mat.albedo_color = Color(0.20, 0.14, 0.10)
		else:
			wall_mat.albedo_color = Color(0.06, 0.09, 0.16)
			floor_mat.albedo_color = Color(0.17, 0.11, 0.08)


func activate_camera() -> void:
	visible = true
	if camera != null:
		camera.current = true


func set_portrait_mode(is_portrait: bool) -> void:
	if camera != null:
		camera.fov = 62.0 if is_portrait else 50.0


func _build() -> void:
	floor_mat = MatLib.wood(Color(0.24, 0.18, 0.13), 0.34, 3.0)
	wall_mat = MatLib.wood(Color(0.12, 0.16, 0.24), 0.45, 2.5)
	var desk_mat := MatLib.wood(Color(0.20, 0.13, 0.08), 0.30, 2.0)
	var brass_mat := MatLib.brass()
	var navy_mat := MatLib.fabric(Color(0.08, 0.13, 0.24), 0.85, 4.0)
	var paper_mat := MatLib.fabric(Color(0.95, 0.91, 0.83), 0.88, 2.0)
	var leather_mat := MatLib.leather(Color(0.10, 0.15, 0.26))

	_box_m(Vector3(10, 0.2, 8), Vector3(0, -0.1, -0.5), floor_mat)
	_box_m(Vector3(10, 4.2, 0.25), Vector3(0, 2.1, -4.4), wall_mat)
	_box_m(Vector3(0.25, 4.2, 8), Vector3(-5.0, 2.1, -0.5), wall_mat)
	_box_m(Vector3(0.25, 4.2, 8), Vector3(5.0, 2.1, -0.5), wall_mat)

	# طاولة المكتب الرئيسية
	_box_m(Vector3(2.6, 0.9, 1.15), Vector3(0, 0.45, -1.4), desk_mat)
	_box_m(Vector3(0.55, 0.03, 0.38), Vector3(0.0, 0.915, -1.4), leather_mat)

	# الأشياء الخمسة التفاعلية في غرفة المكتب (بلا نصوص ثلاثية عائمة — النقر ثلاثي الأبعاد + أزرار العالم)
	# 1) رزمة ملفات القضايا على الطاولة
	var cf_root := _make_interactive_prop("case_files", Vector3(-0.78, 0.96, -1.32), Vector3(0.58, 0.28, 0.44))
	_box_child(cf_root, Vector3(0.46, 0.05, 0.34), Vector3(0.0, -0.02, 0.0), leather_mat)
	_box_child(cf_root, Vector3(0.42, 0.04, 0.30), Vector3(0.02, 0.03, -0.01), paper_mat)
	_box_child(cf_root, Vector3(0.44, 0.04, 0.32), Vector3(-0.01, 0.08, 0.01), brass_mat)

	# 2) لوحة مهام المكتب على الحائط (يسار)
	var tb_root := _make_interactive_prop("tasks_board", Vector3(-2.15, 2.25, -4.20), Vector3(1.55, 1.05, 0.18))
	_box_child(tb_root, Vector3(1.50, 0.98, 0.06), Vector3.ZERO, brass_mat)
	_box_child(tb_root, Vector3(1.38, 0.86, 0.08), Vector3(0.0, 0.0, 0.02), navy_mat)
	_box_child(tb_root, Vector3(0.32, 0.24, 0.03), Vector3(-0.36, 0.16, 0.07), paper_mat)
	_box_child(tb_root, Vector3(0.32, 0.24, 0.03), Vector3(0.04, 0.16, 0.07), paper_mat)
	_box_child(tb_root, Vector3(0.32, 0.24, 0.03), Vector3(0.38, -0.14, 0.07), paper_mat)

	# 3) لوحة العلاقات على الحائط (يمين)
	var rb_root := _make_interactive_prop("relationships_board", Vector3(2.15, 2.25, -4.20), Vector3(1.55, 1.05, 0.18))
	_box_child(rb_root, Vector3(1.50, 0.98, 0.06), Vector3.ZERO, brass_mat)
	_box_child(rb_root, Vector3(1.38, 0.86, 0.08), Vector3(0.0, 0.0, 0.02), navy_mat)
	_box_child(rb_root, Vector3(0.28, 0.28, 0.03), Vector3(-0.34, 0.14, 0.07), paper_mat)
	_box_child(rb_root, Vector3(0.28, 0.28, 0.03), Vector3(0.32, 0.14, 0.07), paper_mat)
	_box_child(rb_root, Vector3(0.68, 0.04, 0.03), Vector3(0.0, 0.14, 0.075), brass_mat)

	# 4) رف الأوسمة والإنجازات (وسط الحائط العلوي)
	var ms_root := _make_interactive_prop("medals_shelf", Vector3(0.0, 2.85, -4.16), Vector3(1.65, 0.55, 0.36))
	_box_child(ms_root, Vector3(1.55, 0.08, 0.30), Vector3(0.0, -0.12, 0.0), desk_mat)
	_box_child(ms_root, Vector3(0.18, 0.28, 0.18), Vector3(-0.45, 0.06, 0.02), brass_mat)
	_box_child(ms_root, Vector3(0.22, 0.34, 0.20), Vector3(0.0, 0.09, 0.02), brass_mat)
	_box_child(ms_root, Vector3(0.18, 0.28, 0.18), Vector3(0.45, 0.06, 0.02), brass_mat)

	# 5) الهاتف على الطاولة (يمين الطاولة — محضر الجلسة)
	var ph_root := _make_interactive_prop("desk_phone", Vector3(0.82, 0.99, -1.30), Vector3(0.42, 0.26, 0.36))
	_box_child(ph_root, Vector3(0.28, 0.10, 0.22), Vector3(0.0, -0.02, 0.0), leather_mat)
	_box_child(ph_root, Vector3(0.34, 0.07, 0.08), Vector3(0.0, 0.07, -0.02), brass_mat)

	tier2_nodes.append(_box_m(Vector3(1.6, 2.4, 0.5), Vector3(-3.6, 1.2, -3.9), desk_mat))
	tier2_nodes.append(_box_m(Vector3(1.6, 2.4, 0.5), Vector3(3.6, 1.2, -3.9), desk_mat))
	tier2_nodes.append(_box_m(Vector3(5.0, 0.04, 3.4), Vector3(0, 0.02, -1.0), navy_mat))

	var gold_emblem := _cyl_m(0.55, 0.55, 0.08, Vector3(0, 1.95, -4.22), brass_mat)
	gold_emblem.rotation_degrees = Vector3(90, 0, 0)
	tier3_nodes.append(gold_emblem)
	tier3_nodes.append(_cyl_m(0.22, 0.26, 3.8, Vector3(-4.2, 1.9, -3.6), paper_mat))
	tier3_nodes.append(_cyl_m(0.22, 0.26, 3.8, Vector3(4.2, 1.9, -3.6), paper_mat))

	# المحامي الرئيسي في المكتب
	var lead := HumanChar.new()
	lead.position = Vector3(0.0, 0.0, -2.35)
	lead.rotation_degrees = Vector3(0, 0, 0)
	add_child(lead)
	lead.configure({
		"model_id": "sam", "role": "lawyer", "display_name": "المحامي الرئيسي",
		"skin": Color(0.86, 0.68, 0.53), "hair": Color(0.11, 0.09, 0.08),
		"suit": Color(0.10, 0.16, 0.34), "tie": Color(0.62, 0.14, 0.16),
		"outfit": "suit", "hairstyle": "parted",
	}, 0.2)
	lead_node = lead

	# المحامي المساعد والمستشار القانوني بنماذج .glb حقيقية
	var jr := HumanChar.new()
	jr.position = Vector3(-2.3, 0, -0.8)
	jr.rotation_degrees = Vector3(0, 20, 0)
	add_child(jr)
	jr.configure({
		"model_id": "casual_female", "role": "witness", "display_name": "المساعدة القانونية",
		"skin": Color(0.85, 0.68, 0.54), "hair": Color(0.14, 0.11, 0.09),
		"suit": Color(0.14, 0.26, 0.38), "tie": Color(0.75, 0.58, 0.22),
		"outfit": "suit", "hairstyle": "bun", "female": true,
	}, 0.8)
	jr.visible = false
	junior_node = jr

	var cn := HumanChar.new()
	cn.position = Vector3(2.3, 0, -0.8)
	cn.rotation_degrees = Vector3(0, -20, 0)
	add_child(cn)
	cn.configure({
		"model_id": "character", "role": "consultant", "display_name": "المستشار القانوني",
		"skin": Color(0.80, 0.63, 0.49), "hair": Color(0.68, 0.68, 0.70),
		"suit": Color(0.24, 0.14, 0.18), "tie": Color(0.84, 0.66, 0.24),
		"outfit": "suit", "hairstyle": "judge_silver", "beard": true, "glasses": true,
	}, 2.2)
	cn.visible = false
	consultant_node = cn

	camera = Camera3D.new()
	camera.position = cam_target_pos
	camera.fov = 50.0
	camera.current = false
	add_child(camera)
	camera.look_at(global_position + cam_target_look, Vector3.UP)


func _make_interactive_prop(obj_id: String, pos: Vector3, hit_size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Prop_" + obj_id
	body.position = pos
	body.set_meta("office_obj_id", obj_id)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = hit_size
	col.shape = shape
	body.add_child(col)
	add_child(body)
	office_objects[obj_id] = body
	return body


func _box_child(parent_node: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	parent_node.add_child(mi)
	return mi


func _box_m(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi


func _cyl_m(top: float, bottom: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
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
