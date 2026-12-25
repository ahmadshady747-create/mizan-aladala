extends PanelContainer
## EvidenceInspector — شاشة معاينة تفاعلية ثلاثية الأبعاد للأدلة (الإصدار 1.4.4)
## تتيح تكبير الدليل، تدوير مجسمه ثلاثي الأبعاد بإصبع اللاعب، وفحص بنوده واحداً واحداً لاكتشاف التناقضات.
## حتمية بالكامل (صفر عشوائية، صفر صوت، أزرار >= 72px).

signal closed()
signal evidence_submitted(ev: Dictionary)
signal clause_inspected(ev_id: String, clause_idx: int)

const FONT: Font = preload("res://fonts/NotoSansArabic-Regular.ttf")
const CourtroomScript = preload("res://scripts/courtroom.gd")
const MatLib = preload("res://scripts/material_lib.gd")

const COL_PANEL := Color(0.13, 0.09, 0.07, 0.99)
const COL_GOLD := Color(0.90, 0.72, 0.30, 1.0)
const COL_GOLD_BORDER := Color(0.78, 0.60, 0.24, 0.95)
const COL_TEXT := Color(0.96, 0.92, 0.84, 1.0)
const COL_TEXT_DIM := Color(0.78, 0.72, 0.62, 1.0)
const COL_GREEN := Color(0.42, 0.88, 0.54, 1.0)

var current_ev: Dictionary = {}
var current_case: Dictionary = {}
var can_submit_mode: bool = false
var clauses: Array = []
var inspected_clauses: Array = [false, false, false]
var selected_clause_idx: int = 0

var zoom_level: float = 1.0
var rot_yaw: float = 0.45
var rot_pitch: float = -0.35
var is_dragging: bool = false
var last_drag_pos: Vector2 = Vector2.ZERO
var prev_pinch_dist: float = 0.0
var active_touches: Dictionary = {}

var title_label: Label
var kind_badge_label: Label
var vp_frame_panel: PanelContainer
var viewport_container: SubViewportContainer
var sub_viewport: SubViewport
var preview_camera: Camera3D
var prop_pivot: Node3D
var clause_buttons: Array = []
var clause_detail_label: Label
var status_label: Label
var submit_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 12
	offset_right = -12
	offset_top = 66
	offset_bottom = -12
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = COL_PANEL
	sb.border_color = COL_GOLD_BORDER
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	add_theme_stylebox_override("panel", sb)

	_build_ui()


func _process(_delta: float) -> void:
	if not visible:
		return
	if prop_pivot != null:
		prop_pivot.rotation.y = lerpf(prop_pivot.rotation.y, rot_yaw, 0.22)
		prop_pivot.rotation.x = lerpf(prop_pivot.rotation.x, rot_pitch, 0.22)
		prop_pivot.scale = prop_pivot.scale.lerp(Vector3(zoom_level, zoom_level, zoom_level), 0.22)


func open_evidence(ev: Dictionary, case_data: Dictionary, allow_submit: bool = false) -> void:
	current_ev = ev.duplicate(true)
	current_case = case_data
	can_submit_mode = allow_submit
	zoom_level = 1.0
	rot_yaw = 0.45
	rot_pitch = -0.35
	selected_clause_idx = 0
	inspected_clauses = [false, false, false]
	active_touches.clear()
	prev_pinch_dist = 0.0

	var ev_name: String = String(current_ev.get("name", "دليل القضية"))
	var ev_desc: String = String(current_ev.get("desc", ""))
	title_label.text = "معاينة الدليل: %s" % ev_name

	_rebuild_3d_prop(ev_name, ev_desc)
	clauses = _build_evidence_clauses(current_ev, current_case)

	for i in range(clause_buttons.size()):
		var b := clause_buttons[i] as Button
		if i < clauses.size():
			b.text = "بند %d: %s" % [i + 1, String(clauses[i]["short_title"])]
			b.visible = true
		else:
			b.visible = false

	submit_btn.visible = can_submit_mode
	var vp_sz: Vector2 = get_viewport_rect().size
	apply_responsive_layout(vp_sz.y > vp_sz.x)
	visible = true
	select_clause(0)


func apply_responsive_layout(is_portrait: bool, top_offset: int = -1) -> void:
	var resolved_top: int = top_offset if top_offset >= 0 else (104 if is_portrait else 66)
	var side_m: int = 10 if is_portrait else 16
	offset_left = side_m
	offset_right = -side_m
	offset_top = resolved_top
	offset_bottom = -12
	if vp_frame_panel != null:
		vp_frame_panel.custom_minimum_size = Vector2(0, 260 if is_portrait else 210)
	if viewport_container != null:
		viewport_container.custom_minimum_size = Vector2(0, 250 if is_portrait else 200)
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 32 if is_portrait else 38)


func select_clause(idx: int) -> void:
	if idx < 0 or idx >= clauses.size():
		return
	selected_clause_idx = idx
	inspected_clauses[idx] = true
	var c: Dictionary = clauses[idx]
	if idx < clause_buttons.size():
		var b := clause_buttons[idx] as Button
		b.text = "[تم] بند %d: %s" % [idx + 1, String(c["short_title"])]
	clause_detail_label.text = "%s
%s" % [String(c["heading"]), String(c["body"])]
	_update_status()
	clause_inspected.emit(String(current_ev.get("id", "")), idx)


func set_zoom(z: float) -> void:
	zoom_level = clampf(z, 0.65, 2.20)
	_update_status()


func adjust_zoom(delta_z: float) -> void:
	set_zoom(zoom_level + delta_z)


func rotate_by(dyaw: float, dpitch: float) -> void:
	rot_yaw += dyaw
	rot_pitch = clampf(rot_pitch + dpitch, -1.15, 1.15)


func reset_view() -> void:
	zoom_level = 1.0
	rot_yaw = 0.45
	rot_pitch = -0.35
	_update_status()


func get_zoom() -> float:
	return zoom_level


func get_yaw() -> float:
	return rot_yaw


func get_clause_count() -> int:
	return clauses.size()


func get_inspected_clause_count() -> int:
	var cnt := 0
	for f in inspected_clauses:
		if f:
			cnt += 1
	return cnt


func _update_status() -> void:
	var done := get_inspected_clause_count()
	status_label.text = "التكبير: %d%%  •  البنود المفحوصة: %d / %d  (اسحب بإصبعك لتدوير المجسم)" % [
		int(round(zoom_level * 100.0)), done, clauses.size()
	]


func _on_viewport_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			active_touches[st.index] = st.position
			is_dragging = true
			last_drag_pos = st.position
			if active_touches.size() == 2:
				var pts: Array = active_touches.values()
				prev_pinch_dist = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
		else:
			active_touches.erase(st.index)
			prev_pinch_dist = 0.0
			if active_touches.is_empty():
				is_dragging = false
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		active_touches[sd.index] = sd.position
		if active_touches.size() >= 2:
			var pts: Array = active_touches.values()
			var cur_dist: float = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if prev_pinch_dist > 10.0:
				adjust_zoom((cur_dist - prev_pinch_dist) * 0.0045)
			prev_pinch_dist = cur_dist
		else:
			rotate_by(sd.relative.x * 0.014, sd.relative.y * 0.012)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			is_dragging = mb.pressed
			last_drag_pos = mb.position
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			adjust_zoom(0.15)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			adjust_zoom(-0.15)
	elif event is InputEventMouseMotion and is_dragging:
		var mm := event as InputEventMouseMotion
		rotate_by(mm.relative.x * 0.014, mm.relative.y * 0.012)


func _rebuild_3d_prop(ev_name: String, ev_desc: String) -> void:
	if prop_pivot == null:
		return
	for child in prop_pivot.get_children():
		child.queue_free()
	var kind: String = CourtroomScript.build_exhibit_mesh(ev_name, ev_desc, prop_pivot)
	# تكبير المجسم داخل نافذة المعاينة ليملأ الإطار بوضوح
	for child in prop_pivot.get_children():
		if child is Node3D:
			(child as Node3D).scale = Vector3(2.8, 2.8, 2.8)
	var kind_names := {
		"digital": "تصنيف الدليل: سجل رقمي / جهاز إلكتروني",
		"metal": "تصنيف الدليل: أداة مادية / مقتنى معدني",
		"forensic": "تصنيف الدليل: عينة فحص جنائي ومختبر",
		"document": "تصنيف الدليل: مستند رسمي / عقد موثّق",
	}
	kind_badge_label.text = String(kind_names.get(kind, kind_names["document"]))


func _build_evidence_clauses(ev: Dictionary, case_data: Dictionary) -> Array:
	var ev_id: String = String(ev.get("id", ""))
	var ev_name: String = String(ev.get("name", ""))
	var ev_desc: String = String(ev.get("desc", ""))
	var kind: String = CourtroomScript.classify_exhibit_kind(ev_name, ev_desc)

	var source_text: String = "محرّر رسمي ومستند مرفق بملف الدعوى ومحفوظ في حرز المحكمة."
	if kind == "digital":
		source_text = "مستخرج رقمي مفحوص زمنياً ومطابق لسجلات النظام دون تعديل لاحق."
	elif kind == "metal":
		source_text = "مضبوطة مادية محفوظة في حرز التحقيق مع توثيق مكان العثور عليها وقياساتها."
	elif kind == "forensic":
		source_text = "عينة وتقرير فحص فني معتمد من المختبر الجنائي ومختوم رسمياً."

	# التحقق مما إذا كان هذا الدليل يرتبط مباشرة بتناقض في القضية
	var contra_match_note: String = "قرينة مساندة في ملف الدعوى: قارن توقيتها ومضمونها مع أقوال الشهود."
	var contras: Array = case_data.get("contradictions", [])
	if contras.is_empty() and case_data.has("contradiction"):
		contras = [case_data["contradiction"]]
	for c_var in contras:
		var c_dict := c_var as Dictionary
		if String(c_dict.get("evidence_id", "")) == ev_id:
			contra_match_note = "ملاحظة التناقض: هذا الدليل يكشف تعارضاً جوهرياً مع شهادة الشاهد — " + String(c_dict.get("hint", ""))
			break
		elif c_dict.has("evidence_chain"):
			var chain: Array = c_dict["evidence_chain"]
			if ev_id in chain:
				contra_match_note = "ملاحظة سلسلة الأدلة: هذا الدليل جزء من ثنائي أدلة يكشف التناقض عند ربطه بالدليل المكمل — " + String(c_dict.get("hint", ""))
				break
	if ev_id in ["e_inv", "e_appeal", "e_archive"]:
		contra_match_note = "دليل تحقيق حاسم: يثبت تناقض الرواية عند مواجهتها في الاستجواب."

	return [
		{
			"short_title": "المصدر والحرز",
			"heading": "البند 1 — التوثيق ومصدر الدليل (%s):" % ev_name,
			"body": source_text,
		},
		{
			"short_title": "المضمون الدقيق",
			"heading": "البند 2 — التفاصيل المثبتة داخل الدليل:",
			"body": ev_desc,
		},
		{
			"short_title": "مطابقة الشهادة",
			"heading": "البند 3 — الفحص المقارن مع أقوال الشهود:",
			"body": contra_match_note,
		},
	]


func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(vbox)

	title_label = _label("معاينة الدليل", 38, COL_GOLD)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_label)

	kind_badge_label = _label("", 24, COL_TEXT_DIM)
	kind_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(kind_badge_label)

	# نافذة العرض ثلاثية الأبعاد التفاعلية للمجسم
	vp_frame_panel = PanelContainer.new()
	vp_frame_panel.custom_minimum_size = Vector2(0, 220)
	vp_frame_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var vp_sb := StyleBoxFlat.new()
	vp_sb.bg_color = Color(0.08, 0.06, 0.05, 1.0)
	vp_sb.border_color = COL_GOLD_BORDER
	vp_sb.set_border_width_all(2)
	vp_sb.set_corner_radius_all(10)
	vp_frame_panel.add_theme_stylebox_override("panel", vp_sb)
	vbox.add_child(vp_frame_panel)

	viewport_container = SubViewportContainer.new()
	viewport_container.stretch = true
	viewport_container.custom_minimum_size = Vector2(0, 220)
	viewport_container.mouse_filter = Control.MOUSE_FILTER_PASS
	viewport_container.gui_input.connect(_on_viewport_gui_input)
	vp_frame_panel.add_child(viewport_container)

	sub_viewport = SubViewport.new()
	sub_viewport.own_world_3d = true
	sub_viewport.transparent_bg = false
	sub_viewport.size = Vector2i(640, 220)
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(sub_viewport)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.065, 0.05, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.48, 0.38)
	env.ambient_light_energy = 0.85
	world_env.environment = env
	sub_viewport.add_child(world_env)

	var key_l := DirectionalLight3D.new()
	key_l.rotation_degrees = Vector3(-42, -30, 0)
	key_l.light_color = Color(1.0, 0.94, 0.82)
	key_l.light_energy = 1.35
	sub_viewport.add_child(key_l)

	var rim_l := OmniLight3D.new()
	rim_l.position = Vector3(-1.2, 1.4, -1.2)
	rim_l.light_color = Color(0.75, 0.85, 1.0)
	rim_l.light_energy = 0.9
	rim_l.omni_range = 6.0
	sub_viewport.add_child(rim_l)

	# قاعدة عرض نحاسية دائرية للمجسم
	var pedestal := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.52
	pm.bottom_radius = 0.58
	pm.height = 0.06
	pedestal.mesh = pm
	pedestal.position = Vector3(0.0, -0.34, 0.0)
	pedestal.material_override = MatLib.brass(Color(0.84, 0.66, 0.24))
	sub_viewport.add_child(pedestal)

	prop_pivot = Node3D.new()
	prop_pivot.position = Vector3(0.0, 0.04, 0.0)
	sub_viewport.add_child(prop_pivot)

	preview_camera = Camera3D.new()
	preview_camera.position = Vector3(0.0, 0.88, 1.55)
	preview_camera.fov = 42.0
	preview_camera.current = true
	sub_viewport.add_child(preview_camera)
	preview_camera.look_at(Vector3(0.0, 0.0, 0.0), Vector3.UP)

	status_label = _label("", 22, COL_GOLD)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(status_label)

	# أزرار التكبير والتصغير وإعادة الضبط للمس على الهاتف (>= 72px، تلتف تلقائياً في الوضع الطولي)
	var zoom_row := HFlowContainer.new()
	zoom_row.alignment = FlowContainer.ALIGNMENT_CENTER
	zoom_row.add_theme_constant_override("h_separation", 10)
	zoom_row.add_theme_constant_override("v_separation", 10)
	zoom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(zoom_row)

	var btn_zin := _button("تكبير +", 72, "normal", 154)
	btn_zin.pressed.connect(func() -> void: adjust_zoom(0.25))
	zoom_row.add_child(btn_zin)

	var btn_zout := _button("تصغير −", 72, "normal", 154)
	btn_zout.pressed.connect(func() -> void: adjust_zoom(-0.25))
	zoom_row.add_child(btn_zout)

	var btn_rot := _button("تدوير 45°", 72, "normal", 154)
	btn_rot.pressed.connect(func() -> void: rotate_by(0.7854, 0.0))
	zoom_row.add_child(btn_rot)

	var btn_rst := _button("إعادة ضبط", 72, "normal", 154)
	btn_rst.pressed.connect(reset_view)
	zoom_row.add_child(btn_rst)

	# أزرار فحص بنود الدليل واحداً واحداً
	vbox.add_child(_label("افحص بنود الدليل واحداً واحداً:", 26, COL_GOLD))
	var clauses_row := HFlowContainer.new()
	clauses_row.alignment = FlowContainer.ALIGNMENT_CENTER
	clauses_row.add_theme_constant_override("h_separation", 10)
	clauses_row.add_theme_constant_override("v_separation", 10)
	clauses_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(clauses_row)

	clause_buttons.clear()
	for i in range(3):
		var cb := _button("بند %d" % (i + 1), 74, "normal", 205)
		cb.pressed.connect(select_clause.bind(i))
		clauses_row.add_child(cb)
		clause_buttons.append(cb)

	var detail_panel := PanelContainer.new()
	detail_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dsb := StyleBoxFlat.new()
	dsb.bg_color = Color(0.18, 0.125, 0.095, 0.96)
	dsb.border_color = COL_GOLD_BORDER
	dsb.set_border_width_all(2)
	dsb.set_corner_radius_all(10)
	dsb.content_margin_left = 14
	dsb.content_margin_right = 14
	dsb.content_margin_top = 10
	dsb.content_margin_bottom = 10
	detail_panel.add_theme_stylebox_override("panel", dsb)
	vbox.add_child(detail_panel)

	clause_detail_label = _label("", 26, COL_TEXT)
	clause_detail_label.custom_minimum_size = Vector2(0, 92)
	detail_panel.add_child(clause_detail_label)

	# صف الإجراءات السفلية (تقديم الدليل في المحاكمة + إغلاق المعاينة)
	var act_row := HFlowContainer.new()
	act_row.alignment = FlowContainer.ALIGNMENT_CENTER
	act_row.add_theme_constant_override("h_separation", 12)
	act_row.add_theme_constant_override("v_separation", 10)
	act_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(act_row)

	submit_btn = _button("تقديم هذا الدليل الآن", 78, "primary", 260)
	submit_btn.visible = false
	submit_btn.pressed.connect(func() -> void:
		visible = false
		evidence_submitted.emit(current_ev))
	act_row.add_child(submit_btn)

	var close_btn := _button("إغلاق المعاينة", 76, "normal", 220)
	close_btn.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	act_row.add_child(close_btn)


func _label(text: String, size: int = 26, color: Color = COL_TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(text: String, min_h: int = 74, tone: String = "normal", min_w: int = 120) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", COL_TEXT)
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.85))
	b.add_theme_color_override("font_pressed_color", Color(0.10, 0.06, 0.03))
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = false
	b.custom_minimum_size = Vector2(maxi(72, min_w), maxi(72, min_h))
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.42, 0.28, 0.12) if tone == "primary" else Color(0.22, 0.15, 0.11)
	s.border_color = COL_GOLD if tone == "primary" else COL_GOLD_BORDER
	s.set_border_width_all(3)
	s.set_corner_radius_all(12)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	b.add_theme_stylebox_override("normal", s)
	b.add_theme_stylebox_override("hover", s)
	b.add_theme_stylebox_override("pressed", s)
	return b
