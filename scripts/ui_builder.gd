extends RefCounted
## UiBuilder — أدوات بناء الواجهة والشاشات الكاملة للعبة «ميزان العدالة» (أزرار >= 72px، خط عربي، RTL)

const FONT: Font = preload("res://fonts/NotoSansArabic-Regular.ttf")
const LOGO_TEX: Texture2D = preload("res://icon.png")
const SaveScript = preload("res://scripts/save_manager.gd")
const EvidenceInspectorScript = preload("res://scripts/evidence_inspector.gd")
const GameData = preload("res://scripts/game_data.gd")

const COL_BG_DARK := Color(0.055, 0.085, 0.145, 1.0)
const COL_PANEL := Color(0.080, 0.120, 0.200, 0.92)
const COL_PANEL_ALT := Color(0.115, 0.165, 0.265, 0.95)
const COL_WORLD_PANEL := Color(0.055, 0.085, 0.145, 0.72)
const COL_GOLD := Color(0.92, 0.75, 0.32, 1.0)
const COL_GOLD_BORDER := Color(0.80, 0.63, 0.26, 0.95)
const COL_TEXT := Color(0.97, 0.94, 0.87, 1.0)
const COL_TEXT_DIM := Color(0.80, 0.77, 0.70, 1.0)
const COL_GREEN := Color(0.42, 0.88, 0.56, 1.0)
const COL_RED := Color(0.94, 0.44, 0.40, 1.0)

static func label(text: String, size: int = 28, color: Color = COL_TEXT, wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(12)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


static func button(m: Node3D, text: String, min_h: int = 76, tone: String = "normal", min_w: int = 76) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", COL_TEXT)
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.85))
	b.add_theme_color_override("font_pressed_color", Color(0.10, 0.06, 0.03))
	b.add_theme_color_override("font_disabled_color", Color(0.58, 0.52, 0.45))
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = false
	b.custom_minimum_size = Vector2(maxi(72, min_w), maxi(72, min_h))
	b.mouse_filter = Control.MOUSE_FILTER_STOP

	var bg_norm := Color(0.11, 0.16, 0.27, 0.96)
	var bg_hov := Color(0.16, 0.23, 0.38, 0.98)
	var bg_prs := COL_GOLD
	var border := COL_GOLD_BORDER
	if tone == "primary":
		bg_norm = Color(0.19, 0.24, 0.36, 0.98)
		bg_hov = Color(0.27, 0.32, 0.44, 1.0)
		border = COL_GOLD
	elif tone == "danger":
		bg_norm = Color(0.36, 0.11, 0.14, 0.96)
		bg_hov = Color(0.48, 0.16, 0.19, 0.98)
		border = Color(0.90, 0.40, 0.36)

	b.add_theme_stylebox_override("normal", btn_style(bg_norm, border))
	b.add_theme_stylebox_override("hover", btn_style(bg_hov, COL_GOLD))
	b.add_theme_stylebox_override("pressed", btn_style(bg_prs, Color(1.0, 0.92, 0.62)))
	b.add_theme_stylebox_override("disabled", btn_style(Color(0.08, 0.11, 0.18, 0.72), Color(0.26, 0.30, 0.40)))

	b.button_down.connect(func() -> void:
		b.pivot_offset = b.size * 0.5
		b.scale = Vector2(0.97, 0.97)
		if m.sfx != null:
			m.sfx.play("click", -10.0))
	b.button_up.connect(func() -> void:
		b.scale = Vector2.ONE)
	return b


static func panel_style(bg: Color = COL_PANEL, border: Color = COL_GOLD_BORDER) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.set_content_margin_all(20)
	return s


static func make_full_screen(m: Node3D, root: Control, top_margin: int = 68) -> Control:
	var wrap := MarginContainer.new()
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.add_theme_constant_override("margin_left", 48)
	wrap.add_theme_constant_override("margin_right", 48)
	wrap.add_theme_constant_override("margin_top", top_margin)
	wrap.add_theme_constant_override("margin_bottom", 20)
	wrap.set_meta("base_top_margin", top_margin)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.visible = false
	m.full_screens.append(wrap)
	root.add_child(wrap)

	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_style())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	wrap.add_child(p)

	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(sc)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 16)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.add_child(vb)

	wrap.set_meta("box", vb)
	return wrap


static func box_of(screen_wrap: Control) -> VBoxContainer:
	return screen_wrap.get_meta("box") as VBoxContainer


static func build_ui(m: Node3D) -> void:
	m.canvas = CanvasLayer.new()
	m.add_child(m.canvas)
	m.ui_root = Control.new()
	m.ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.canvas.add_child(m.ui_root)

	m.menu_backdrop = ColorRect.new()
	m.menu_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.menu_backdrop.color = COL_BG_DARK
	m.menu_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.ui_root.add_child(m.menu_backdrop)

	# الشريط العلوي النظيف (لا يُظهر إلا الأرقام ذات المعنى المباشر، بلا تكديس)
	m.top_bar = PanelContainer.new()
	m.top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	m.top_bar.offset_bottom = 60
	m.top_bar.add_theme_stylebox_override("panel", panel_style(Color(0.065, 0.100, 0.175, 0.92), COL_GOLD_BORDER))
	m.top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.ui_root.add_child(m.top_bar)
	var top_h := HFlowContainer.new()
	top_h.name = "TopFlow"
	top_h.add_theme_constant_override("h_separation", 24)
	top_h.add_theme_constant_override("v_separation", 4)
	top_h.alignment = FlowContainer.ALIGNMENT_CENTER
	top_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.top_bar.add_child(top_h)
	m.top_case_label = label("", 28, COL_GOLD, false)
	m.top_money_label = label("", 26, COL_GREEN, false)
	m.top_rep_label = label("", 26, COL_TEXT, false)
	m.top_cred_label = label("", 26, COL_GOLD, false)
	for lbl in [m.top_case_label, m.top_money_label, m.top_rep_label, m.top_cred_label]:
		top_h.add_child(lbl)

	# بطاقة أطراف الجلسة ومؤشر زخم الدفاع (أعلى يسار الشاشة أثناء المحاكمة — تمرر اللمس بالكامل)
	m.trial_hud_panel = PanelContainer.new()
	m.trial_hud_panel.anchor_left = 0.0
	m.trial_hud_panel.anchor_right = 0.0
	m.trial_hud_panel.anchor_top = 0.0
	m.trial_hud_panel.anchor_bottom = 0.0
	m.trial_hud_panel.offset_left = 16
	m.trial_hud_panel.offset_top = 68
	m.trial_hud_panel.offset_right = 385
	m.trial_hud_panel.offset_bottom = 355
	m.trial_hud_panel.add_theme_stylebox_override("panel", panel_style(Color(0.065, 0.100, 0.175, 0.88), COL_GOLD_BORDER))
	m.trial_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.trial_hud_panel.visible = false
	m.ui_root.add_child(m.trial_hud_panel)

	var th_box := VBoxContainer.new()
	th_box.add_theme_constant_override("separation", 6)
	th_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.trial_hud_panel.add_child(th_box)

	m.momentum_label = label("زخم الدفاع: 50% (متوازن)", 22, COL_GOLD)
	th_box.add_child(m.momentum_label)

	m.momentum_bar = ProgressBar.new()
	m.momentum_bar.min_value = 0.0
	m.momentum_bar.max_value = 100.0
	m.momentum_bar.value = 50.0
	m.momentum_bar.show_percentage = false
	m.momentum_bar.custom_minimum_size = Vector2(0, 16)
	m.momentum_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th_box.add_child(m.momentum_bar)

	var parties_hdr := label("أطراف الجلسة:", 22, COL_GOLD)
	th_box.add_child(parties_hdr)

	m.parties_list_label = label("", 20, COL_TEXT)
	th_box.add_child(m.parties_list_label)

	# 1) شاشة البداية داخل مشهد قاعة المحكمة ثلاثية الأبعاد (العالم هو القائمة)
	m.menu_screen = make_full_screen(m, m.ui_root, 24)
	(m.menu_screen.get_child(0) as PanelContainer).add_theme_stylebox_override("panel", panel_style(COL_WORLD_PANEL, COL_GOLD_BORDER))
	var menu_box := box_of(m.menu_screen)
	var emb_c := CenterContainer.new()
	emb_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var logo_rect := TextureRect.new()
	logo_rect.texture = LOGO_TEX
	logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_rect.custom_minimum_size = Vector2(168, 168)
	logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emb_c.add_child(logo_rect)
	menu_box.add_child(emb_c)
	var title := label("ميزان العدالة", 68, COL_GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_box.add_child(title)
	var hook := label("خمسون قضية. قاضٍ واحد ينتظر. وأنت وحدك من يكشف الكذب.", 30, COL_TEXT)
	hook.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_box.add_child(hook)
	m.menu_stats_label = label("", 28, COL_TEXT_DIM)
	m.menu_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_box.add_child(m.menu_stats_label)
	m.menu_play_btn = button(m, "العب", 84, "primary")
	m.menu_play_btn.pressed.connect(m._show_select)
	menu_box.add_child(m.menu_play_btn)
	var office_btn := button(m, "مكتبي", 80)
	office_btn.pressed.connect(m._show_office)
	menu_box.add_child(office_btn)
	var settings_btn := button(m, "الإعدادات", 76)
	settings_btn.pressed.connect(m._show_settings)
	menu_box.add_child(settings_btn)

	# 2) شاشة الإعدادات (تخطي شرح الدرس التعليمي + مسح التقدم + رقم الإصدار صغيراً)
	m.settings_screen = make_full_screen(m, m.ui_root, 24)
	var set_box := box_of(m.settings_screen)
	var set_title := label("الإعدادات", 64, COL_GOLD)
	set_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_box.add_child(set_title)
	m.settings_mute_btn = button(m, "أصوات قاعة المحكمة: مفعّلة", 76)
	m.settings_mute_btn.pressed.connect(m._toggle_mute)
	set_box.add_child(m.settings_mute_btn)
	m.settings_tut_btn = button(m, "الشرح التعليمي في القضية الأولى: مفعّل", 76)
	m.settings_tut_btn.pressed.connect(m._toggle_tutorial)
	set_box.add_child(m.settings_tut_btn)
	var reset_btn := button(m, "مسح التقدّم والبدء من جديد", 76, "danger")
	reset_btn.pressed.connect(func() -> void:
		m._show_confirm("هل تريد مسح مسيرتك الحالية والبدء من جديد؟", m._reset_save))
	set_box.add_child(reset_btn)
	var set_back := button(m, "رجوع", 76, "primary")
	set_back.pressed.connect(m._show_menu)
	set_box.add_child(set_back)
	var tiny_ver := label(String(ProjectSettings.get_setting("application/config/version", SaveScript.VERSION)), 16, COL_TEXT_DIM)
	tiny_ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_box.add_child(tiny_ver)

	# 3) شاشة المكتب التفاعلي ثلاثي الأبعاد (العالم هو القائمة — 5 أشياء في الغرفة + أرقام ظاهرة)
	m.office_screen = make_full_screen(m, m.ui_root, 68)
	(m.office_screen.get_child(0) as PanelContainer).add_theme_stylebox_override("panel", panel_style(Color(0.055, 0.085, 0.145, 0.64), COL_GOLD_BORDER))
	var off_box := box_of(m.office_screen)
	var off_title := label("مكتبي القانوني — المس أي غرض في الغرفة أو اختره مباشرة", 46, COL_GOLD)
	off_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	off_box.add_child(off_title)
	m.office_info_label = label("", 26, COL_TEXT)
	off_box.add_child(m.office_info_label)
	m.office_world_objects_box = HFlowContainer.new()
	m.office_world_objects_box.alignment = FlowContainer.ALIGNMENT_CENTER
	m.office_world_objects_box.add_theme_constant_override("h_separation", 10)
	m.office_world_objects_box.add_theme_constant_override("v_separation", 10)
	m.office_world_objects_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	off_box.add_child(m.office_world_objects_box)
	for obj_def in [
		{"id": "case_files", "txt": "ملفات القضايا (0/50)", "tone": "primary"},
		{"id": "tasks_board", "txt": "لوحة المهام (0/40)", "tone": "normal"},
		{"id": "relationships_board", "txt": "لوحة العلاقات", "tone": "normal"},
		{"id": "medals_shelf", "txt": "رف الأوسمة والمسيرة", "tone": "normal"},
		{"id": "desk_phone", "txt": "الهاتف: المحضر", "tone": "normal"},
	]:
		var oid: String = String(obj_def["id"])
		var ob := button(m, String(obj_def["txt"]), 74, String(obj_def["tone"]), 205)
		ob.pressed.connect(m._on_office_object_clicked.bind(oid))
		m.office_world_objects_box.add_child(ob)
		m.office_obj_btns[oid] = ob
	m.office_task_btn = button(m, "مهمة مكتب جديدة (استشارة موكل)", 78, "primary")
	m.office_task_btn.pressed.connect(m._open_legal_aid_task)
	off_box.add_child(m.office_task_btn)
	m.office_tasks_board_btn = button(m, "دليل مهام المكتب (0 / 40)", 76)
	m.office_tasks_board_btn.pressed.connect(m._show_office_tasks_board)
	off_box.add_child(m.office_tasks_board_btn)
	m.office_rel_btn = button(m, "لوحة العلاقات والأقواس القصصية", 76)
	m.office_rel_btn.pressed.connect(m._show_relationships_board)
	off_box.add_child(m.office_rel_btn)
	m.office_pros_btn = button(m, "مكتب النيابة العامة والمسيرة (0 / 10)", 76)
	m.office_pros_btn.pressed.connect(m._show_prosecutor_office)
	off_box.add_child(m.office_pros_btn)
	m.office_judge_btn = button(m, "المسيرة القضائية وسجل الأحكام", 76)
	m.office_judge_btn.pressed.connect(m._show_judge_career)
	off_box.add_child(m.office_judge_btn)
	m.office_press_archive_btn = button(m, "الأرشيف الصحفي (0 عنوان)", 76)
	m.office_press_archive_btn.pressed.connect(m._show_press_archive)
	off_box.add_child(m.office_press_archive_btn)
	m.office_verdict_record_btn = button(m, "سجل الأحكام القانونية (0 / 50)", 76)
	m.office_verdict_record_btn.pressed.connect(m._show_verdict_record)
	off_box.add_child(m.office_verdict_record_btn)
	m.office_quality_btn = button(m, "فحص الجودة والأنظمة", 76)
	m.office_quality_btn.pressed.connect(m._show_quality_audit)
	off_box.add_child(m.office_quality_btn)
	m.office_upgrade_btn = button(m, "ترقية المكتب", 76)
	m.office_upgrade_btn.pressed.connect(m._on_upgrade_office)
	off_box.add_child(m.office_upgrade_btn)
	m.junior_btn = button(m, "تعيين محامٍ مساعد", 76)
	m.junior_btn.pressed.connect(m._on_toggle_junior)
	off_box.add_child(m.junior_btn)
	m.junior_auto_btn = button(m, "تكليف المحامي المساعد بقضية صغيرة", 76)
	m.junior_auto_btn.pressed.connect(m._on_junior_auto_case)
	off_box.add_child(m.junior_auto_btn)
	m.consultant_btn = button(m, "تعيين مستشار قانوني", 76)
	m.consultant_btn.pressed.connect(m._on_toggle_consultant)
	off_box.add_child(m.consultant_btn)
	m.office_feedback_label = label("", 28, COL_GREEN)
	off_box.add_child(m.office_feedback_label)
	m.office_ach_summary_label = label("", 30, COL_GOLD)
	off_box.add_child(m.office_ach_summary_label)
	m.office_ach_list = VBoxContainer.new()
	m.office_ach_list.add_theme_constant_override("separation", 8)
	m.office_ach_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	off_box.add_child(m.office_ach_list)
	m.office_prec_summary_label = label("", 30, COL_GOLD)
	off_box.add_child(m.office_prec_summary_label)
	m.office_prec_list = VBoxContainer.new()
	m.office_prec_list.add_theme_constant_override("separation", 8)
	m.office_prec_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	off_box.add_child(m.office_prec_list)
	var off_back := button(m, "رجوع للقائمة", 76)
	off_back.pressed.connect(m._show_menu)
	off_box.add_child(off_back)

	# 4) شاشة مهمة المكتب الاستشارية (Legal Aid)
	m.task_screen = make_full_screen(m, m.ui_root, 68)
	var t_box := box_of(m.task_screen)
	m.task_title_label = label("", 48, COL_GOLD)
	m.task_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_box.add_child(m.task_title_label)
	m.task_question_label = label("", 30, COL_TEXT)
	t_box.add_child(m.task_question_label)
	m.task_options_box = VBoxContainer.new()
	m.task_options_box.add_theme_constant_override("separation", 12)
	m.task_options_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_box.add_child(m.task_options_box)
	m.task_feedback_label = label("", 28, COL_GOLD)
	t_box.add_child(m.task_feedback_label)
	var t_back := button(m, "رجوع للمكتب", 76)
	t_back.pressed.connect(m._show_office)
	t_box.add_child(t_back)

	m.office_tasks_board_screen = make_full_screen(m, m.ui_root, 68)
	var otb_box := box_of(m.office_tasks_board_screen)
	otb_box.add_child(label("دليل مهام المكتب (Legal Aid — 40 مهمة)", 42, COL_GOLD))
	m.office_tasks_summary_label = label("", 26, COL_TEXT_DIM)
	otb_box.add_child(m.office_tasks_summary_label)
	m.office_tasks_board_list = VBoxContainer.new()
	m.office_tasks_board_list.add_theme_constant_override("separation", 10)
	m.office_tasks_board_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	otb_box.add_child(m.office_tasks_board_list)
	var otb_back := button(m, "رجوع للمكتب", 76, "primary")
	otb_back.pressed.connect(m._show_office)
	otb_box.add_child(otb_back)

	m.relationships_screen = make_full_screen(m, m.ui_root, 68)
	var rel_box := box_of(m.relationships_screen)
	rel_box.add_child(label("لوحة العلاقات والأقواس القصصية", 42, COL_GOLD))
	m.relationships_arc_label = label("", 25, COL_TEXT)
	rel_box.add_child(m.relationships_arc_label)
	m.relationships_list = VBoxContainer.new()
	m.relationships_list.add_theme_constant_override("separation", 10)
	m.relationships_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rel_box.add_child(m.relationships_list)
	var rel_back := button(m, "رجوع للمكتب", 76, "primary")
	rel_back.pressed.connect(m._show_office)
	rel_box.add_child(rel_back)

	m.prosecutor_office_screen = make_full_screen(m, m.ui_root, 68)
	var po_box := box_of(m.prosecutor_office_screen)
	po_box.add_child(label("مكتب النيابة العامة والمسيرة المهنية", 42, COL_GOLD))
	m.pros_office_info_label = label("", 26, COL_TEXT)
	po_box.add_child(m.pros_office_info_label)
	m.pros_office_career_label = label("", 25, COL_GREEN)
	po_box.add_child(m.pros_office_career_label)
	m.pros_office_feedback_label = label("", 26, COL_GOLD)
	po_box.add_child(m.pros_office_feedback_label)
	m.pros_office_next_task_btn = button(m, "مهمة نيابة تالية", 78, "primary")
	m.pros_office_next_task_btn.pressed.connect(m._open_prosecutor_office_task)
	po_box.add_child(m.pros_office_next_task_btn)
	m.pros_office_board_btn = button(m, "لوحة مهام النيابة (0 / 10)", 76)
	m.pros_office_board_btn.pressed.connect(m._show_prosecutor_tasks_board)
	po_box.add_child(m.pros_office_board_btn)
	var po_back := button(m, "رجوع لمكتب المحاماة", 76)
	po_back.pressed.connect(m._show_office)
	po_box.add_child(po_back)

	m.prosecutor_tasks_board_screen = make_full_screen(m, m.ui_root, 68)
	var ptb_box := box_of(m.prosecutor_tasks_board_screen)
	ptb_box.add_child(label("لوحة مهام النيابة العامة (10 مهام)", 42, COL_GOLD))
	m.pros_board_summary_label = label("", 25, COL_TEXT_DIM)
	ptb_box.add_child(m.pros_board_summary_label)
	m.pros_board_list = VBoxContainer.new()
	m.pros_board_list.add_theme_constant_override("separation", 10)
	m.pros_board_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ptb_box.add_child(m.pros_board_list)
	var ptb_back := button(m, "رجوع لمكتب النيابة", 76, "primary")
	ptb_back.pressed.connect(m._show_prosecutor_office)
	ptb_box.add_child(ptb_back)

	m.prosecutor_task_screen = make_full_screen(m, m.ui_root, 68)
	var pt_box := box_of(m.prosecutor_task_screen)
	m.pros_task_title_label = label("", 40, COL_GOLD)
	m.pros_task_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pt_box.add_child(m.pros_task_title_label)
	m.pros_task_question_label = label("", 26, COL_TEXT)
	pt_box.add_child(m.pros_task_question_label)
	m.pros_task_options_box = VBoxContainer.new()
	m.pros_task_options_box.add_theme_constant_override("separation", 12)
	m.pros_task_options_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pt_box.add_child(m.pros_task_options_box)
	m.pros_task_feedback_label = label("", 26, COL_GOLD)
	pt_box.add_child(m.pros_task_feedback_label)
	var pt_back := button(m, "رجوع لمكتب النيابة", 76)
	pt_back.pressed.connect(m._show_prosecutor_office)
	pt_box.add_child(pt_back)

	m.judge_career_screen = make_full_screen(m, m.ui_root, 68)
	var jc_box := box_of(m.judge_career_screen)
	jc_box.add_child(label("المسيرة القضائية وسجل أحكام القاضي", 42, COL_GOLD))
	m.judge_career_info_label = label("", 26, COL_TEXT)
	jc_box.add_child(m.judge_career_info_label)
	m.judge_career_stats_label = label("", 25, COL_GREEN)
	jc_box.add_child(m.judge_career_stats_label)
	var jc_back := button(m, "رجوع للمكتب", 76, "primary")
	jc_back.pressed.connect(m._show_office)
	jc_box.add_child(jc_back)

	m.press_archive_screen = make_full_screen(m, m.ui_root, 68)
	var pa_box := box_of(m.press_archive_screen)
	pa_box.add_child(label("الأرشيف الصحفي للمكتب", 44, COL_GOLD))
	m.press_archive_summary_label = label("", 25, COL_TEXT_DIM)
	pa_box.add_child(m.press_archive_summary_label)
	m.press_archive_list = VBoxContainer.new()
	m.press_archive_list.add_theme_constant_override("separation", 10)
	m.press_archive_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pa_box.add_child(m.press_archive_list)
	var pa_back := button(m, "رجوع للمكتب", 76, "primary")
	pa_back.pressed.connect(m._show_office)
	pa_box.add_child(pa_back)

	m.verdict_record_screen = make_full_screen(m, m.ui_root, 68)
	var vr_box := box_of(m.verdict_record_screen)
	vr_box.add_child(label("سجل الأحكام القانونية — القصة تتذكر (50 قضية)", 42, COL_GOLD))
	m.verdict_record_summary_label = label("", 25, COL_TEXT_DIM)
	vr_box.add_child(m.verdict_record_summary_label)
	m.verdict_record_list = VBoxContainer.new()
	m.verdict_record_list.add_theme_constant_override("separation", 8)
	m.verdict_record_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vr_box.add_child(m.verdict_record_list)
	var vr_back := button(m, "رجوع للمكتب", 76, "primary")
	vr_back.pressed.connect(m._show_office)
	vr_box.add_child(vr_back)

	m.quality_audit_screen = make_full_screen(m, m.ui_root, 68)
	var qa_box := box_of(m.quality_audit_screen)
	qa_box.add_child(label("فحص الجودة وحالة الأنظمة (أرقام حقيقية حيّة)", 42, COL_GOLD))
	m.quality_audit_summary_label = label("", 25, COL_GREEN)
	qa_box.add_child(m.quality_audit_summary_label)
	m.quality_audit_list = VBoxContainer.new()
	m.quality_audit_list.add_theme_constant_override("separation", 8)
	m.quality_audit_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qa_box.add_child(m.quality_audit_list)
	var qa_back := button(m, "رجوع للمكتب", 76, "primary")
	qa_back.pressed.connect(m._show_office)
	qa_box.add_child(qa_back)

	# 5) شاشة اختيار القضية (بطاقات حلقات Episode Cards ضخمة وواضحة)
	m.select_screen = make_full_screen(m, m.ui_root, 68)
	var sel_box := box_of(m.select_screen)
	var sel_title := label("اختر قضية", 64, COL_GOLD)
	sel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sel_box.add_child(sel_title)
	m.chapter_tabs_box = HFlowContainer.new()
	m.chapter_tabs_box.alignment = FlowContainer.ALIGNMENT_CENTER
	m.chapter_tabs_box.add_theme_constant_override("h_separation", 10)
	m.chapter_tabs_box.add_theme_constant_override("v_separation", 10)
	m.chapter_tabs_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sel_box.add_child(m.chapter_tabs_box)
	m.chapter_info_label = label("", 28, COL_TEXT_DIM)
	sel_box.add_child(m.chapter_info_label)
	m.select_list = VBoxContainer.new()
	m.select_list.add_theme_constant_override("separation", 14)
	m.select_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sel_box.add_child(m.select_list)
	var back_btn := button(m, "رجوع للقائمة", 76)
	back_btn.pressed.connect(m._show_menu)
	sel_box.add_child(back_btn)

	# 6) بطاقة عنوان القضية داخل مشهد المكتب ثلاثي الأبعاد (العالم هو القائمة)
	m.title_card_screen = make_full_screen(m, m.ui_root, 24)
	(m.title_card_screen.get_child(0) as PanelContainer).add_theme_stylebox_override("panel", panel_style(COL_WORLD_PANEL, COL_GOLD_BORDER))
	var tc_box := box_of(m.title_card_screen)
	m.tc_chapter_label = label("", 32, COL_TEXT_DIM)
	m.tc_chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc_box.add_child(m.tc_chapter_label)
	m.tc_title_label = label("", 68, COL_GOLD)
	m.tc_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc_box.add_child(m.tc_title_label)
	m.tc_desc_label = label("", 30, COL_TEXT)
	m.tc_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc_box.add_child(m.tc_desc_label)
	var tc_role_row := HFlowContainer.new()
	tc_role_row.alignment = FlowContainer.ALIGNMENT_CENTER
	tc_role_row.add_theme_constant_override("h_separation", 12)
	tc_role_row.add_theme_constant_override("v_separation", 8)
	tc_role_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tc_box.add_child(tc_role_row)
	m.tc_role_lawyer_btn = button(m, "دور المحامي (الدفاع — افتراضي)", 76, "primary", 280)
	m.tc_role_lawyer_btn.pressed.connect(m._select_role.bind("lawyer"))
	tc_role_row.add_child(m.tc_role_lawyer_btn)
	m.tc_role_prosecutor_btn = button(m, "دور وكيل النيابة (إثبات الإدانة)", 76, "normal", 280)
	m.tc_role_prosecutor_btn.pressed.connect(m._select_role.bind("prosecutor"))
	tc_role_row.add_child(m.tc_role_prosecutor_btn)
	m.tc_role_judge_btn = button(m, "دور القاضي (إدارة الجلسة والحكم)", 76, "normal", 280)
	m.tc_role_judge_btn.pressed.connect(m._select_role.bind("judge"))
	tc_role_row.add_child(m.tc_role_judge_btn)
	m.tc_role_desc_label = label("", 24, COL_GOLD)
	m.tc_role_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc_box.add_child(m.tc_role_desc_label)
	var tc_go := button(m, "تابع", 84, "primary")
	tc_go.pressed.connect(m._start_case_opening_scene)
	tc_box.add_child(tc_go)
	var tc_back := button(m, "رجوع لقائمة القضايا", 76)
	tc_back.pressed.connect(m._show_select)
	tc_box.add_child(tc_back)

	# 7) مركز التحقيق داخل القضية (4 خيارات كبيرة فقط على طراز Ace Attorney + قائمة الأهداف)
	m.inv_hub_screen = make_full_screen(m, m.ui_root, 68)
	var hub_box := box_of(m.inv_hub_screen)
	m.inv_hub_title_label = label("", 52, COL_GOLD)
	m.inv_hub_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hub_box.add_child(m.inv_hub_title_label)
	m.inv_hub_tut_label = label("", 28, COL_GOLD)
	hub_box.add_child(m.inv_hub_tut_label)
	m.inv_hub_obj_label = label("", 28, COL_TEXT)
	hub_box.add_child(m.inv_hub_obj_label)
	var b_scene := button(m, "1. فحص المسرح", 80)
	b_scene.pressed.connect(m._start_investigation)
	var b_talk := button(m, "2. التحدث مع الشهود", 80)
	b_talk.pressed.connect(m._show_talk_screen)
	var b_ev := button(m, "3. مراجعة الأدلة والاستعداد", 80)
	b_ev.pressed.connect(m._show_evidence_hub)
	m.inv_hub_client_lie_btn = button(m, "مراجعة أقوال الموكّل", 78)
	m.inv_hub_client_lie_btn.pressed.connect(m._open_client_lie_panel)
	m.inv_hub_logic_btn = button(m, "لوحة المنطق (تركيب تسلسل الأحداث)", 78)
	m.inv_hub_logic_btn.pressed.connect(m._open_logic_board_panel)
	m.inv_hub_trial_btn = button(m, "4. بدء المحاكمة", 84, "primary")
	m.inv_hub_trial_btn.pressed.connect(m._on_start_trial_pressed)
	var b_hub_back := button(m, "رجوع لقائمة القضايا", 76)
	b_hub_back.pressed.connect(m._show_select)
	for hb in [b_scene, b_talk, b_ev, m.inv_hub_client_lie_btn, m.inv_hub_logic_btn, m.inv_hub_trial_btn, b_hub_back]:
		hub_box.add_child(hb)

	# 8) شاشة التحدث مع الشهود
	m.talk_screen = make_full_screen(m, m.ui_root, 68)
	var tk_box := box_of(m.talk_screen)
	tk_box.add_child(label("التحدث مع الشهود", 54, COL_GOLD))
	m.talk_list = VBoxContainer.new()
	m.talk_list.add_theme_constant_override("separation", 12)
	m.talk_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tk_box.add_child(m.talk_list)
	m.talk_detail_label = label("", 28, COL_TEXT)
	tk_box.add_child(m.talk_detail_label)
	var tk_back := button(m, "رجوع للتحقيق", 76, "primary")
	tk_back.pressed.connect(m._show_inv_hub)
	tk_box.add_child(tk_back)

	# 9) شاشة مراجعة الأدلة والاستعداد (الصعوبة، النهج، الرشوة، التسوية)
	m.evidence_hub_screen = make_full_screen(m, m.ui_root, 68)
	var eh_box := box_of(m.evidence_hub_screen)
	eh_box.add_child(label("مراجعة الأدلة والاستعداد", 52, COL_GOLD))
	m.ev_hub_list = VBoxContainer.new()
	m.ev_hub_list.add_theme_constant_override("separation", 10)
	m.ev_hub_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eh_box.add_child(m.ev_hub_list)
	m.ev_hub_detail_label = label("", 28, COL_GOLD)
	eh_box.add_child(m.ev_hub_detail_label)

	eh_box.add_child(label("مستوى التحدي:", 28, COL_GOLD))
	var d_row := HFlowContainer.new()
	d_row.alignment = FlowContainer.ALIGNMENT_CENTER
	d_row.add_theme_constant_override("h_separation", 10)
	d_row.add_theme_constant_override("v_separation", 10)
	d_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eh_box.add_child(d_row)
	for did in ["beginner", "medium", "hard", "expert"]:
		var db := button(m, String(SaveScript.DIFFICULTIES[did]["name"]), 72, "normal", 150)
		db.pressed.connect(func() -> void:
			m.selected_diff = did
			m._show_evidence_hub())
		d_row.add_child(db)
		m.ev_hub_diff_btns[did] = db
	m.ev_hub_diff_desc = label("", 28, COL_TEXT_DIM)
	eh_box.add_child(m.ev_hub_diff_desc)

	var s_row := HFlowContainer.new()
	s_row.alignment = FlowContainer.ALIGNMENT_CENTER
	s_row.add_theme_constant_override("h_separation", 10)
	s_row.add_theme_constant_override("v_separation", 10)
	s_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eh_box.add_child(s_row)
	for sid in ["balanced", "aggressive", "methodical"]:
		var sb := button(m, String(SaveScript.PLEADING_STYLES[sid]["name"]), 72, "normal", 190)
		sb.pressed.connect(func() -> void:
			m.selected_style = sid
			m._show_evidence_hub())
		s_row.add_child(sb)
		m.ev_hub_style_btns[sid] = sb

	m.ev_hub_bribe_w_btn = button(m, "رشوة الشاهد (1500)", 72, "danger")
	m.ev_hub_bribe_w_btn.pressed.connect(m._ask_bribe_witness)
	eh_box.add_child(m.ev_hub_bribe_w_btn)
	m.ev_hub_bribe_a_btn = button(m, "رشوة الأرشيف (800)", 72, "danger")
	m.ev_hub_bribe_a_btn.pressed.connect(m._ask_bribe_archive)
	eh_box.add_child(m.ev_hub_bribe_a_btn)
	m.ev_hub_settle_btn = button(m, "تسوية خارج المحكمة", 72)
	m.ev_hub_settle_btn.pressed.connect(m._ask_settlement)
	eh_box.add_child(m.ev_hub_settle_btn)

	var eh_back := button(m, "رجوع للتحقيق", 76, "primary")
	eh_back.pressed.connect(m._show_inv_hub)
	eh_box.add_child(eh_back)

	# 10) لوحة فحص مسرح الجريمة 3D
	m.investigate_panel = PanelContainer.new()
	m.investigate_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	m.investigate_panel.offset_top = -290
	m.investigate_panel.offset_left = 16
	m.investigate_panel.offset_right = -16
	m.investigate_panel.offset_bottom = -12
	m.investigate_panel.add_theme_stylebox_override("panel", panel_style())
	m.investigate_panel.visible = false
	m.ui_root.add_child(m.investigate_panel)
	var inv_box := VBoxContainer.new()
	inv_box.add_theme_constant_override("separation", 10)
	inv_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.investigate_panel.add_child(inv_box)
	m.inv_clue_label = label("", 28, COL_TEXT)
	inv_box.add_child(m.inv_clue_label)
	m.inv_status_label = label("", 28, COL_GREEN)
	inv_box.add_child(m.inv_status_label)
	var inv_row := HFlowContainer.new()
	inv_row.alignment = FlowContainer.ALIGNMENT_CENTER
	inv_row.add_theme_constant_override("h_separation", 10)
	inv_row.add_theme_constant_override("v_separation", 8)
	inv_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inv_box.add_child(inv_row)
	for i in range(3):
		var sb := button(m, "نقطة %d" % (i + 1), 72, "normal", 150)
		sb.pressed.connect(m._inspect_hotspot.bind(i))
		inv_row.add_child(sb)
		m.inv_spot_buttons.append(sb)
	var inv_done := button(m, "رجوع للتحقيق", 72, "primary", 175)
	inv_done.pressed.connect(m._show_inv_hub)
	inv_row.add_child(inv_done)

	# 11) لوحة مراسم الحكم داخل قاعة المحكمة ثلاثية الأبعاد (العالم هو القائمة)
	m.verdict_screen = make_full_screen(m, m.ui_root, 68)
	(m.verdict_screen.get_child(0) as PanelContainer).add_theme_stylebox_override("panel", panel_style(COL_WORLD_PANEL, COL_GOLD))
	var v_box := box_of(m.verdict_screen)
	m.verdict_title_label = label("", 64, COL_GOLD)
	m.verdict_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v_box.add_child(m.verdict_title_label)
	m.verdict_body_label = label("", 28, COL_TEXT)
	v_box.add_child(m.verdict_body_label)
	m.verdict_review_label = label("", 28, COL_GOLD)
	v_box.add_child(m.verdict_review_label)
	m.verdict_appeal_button = button(m, "استئناف الحكم — فرصة أخيرة بدليل جديد", 78, "primary")
	m.verdict_appeal_button.pressed.connect(m._start_appeal)
	v_box.add_child(m.verdict_appeal_button)
	m.verdict_press_btn = button(m, "عناوين الصحافة بعد الحكم", 78, "primary")
	m.verdict_press_btn.pressed.connect(m._show_press_headline_screen)
	v_box.add_child(m.verdict_press_btn)
	m.verdict_next_button = button(m, "القضية التالية", 78, "primary")
	m.verdict_next_button.pressed.connect(m._next_case)
	v_box.add_child(m.verdict_next_button)
	var v_menu := button(m, "العودة للقائمة", 76)
	v_menu.pressed.connect(m._show_menu)
	v_box.add_child(v_menu)

	m.press_headline_screen = make_full_screen(m, m.ui_root, 68)
	(m.press_headline_screen.get_child(0) as PanelContainer).add_theme_stylebox_override("panel", panel_style(COL_WORLD_PANEL, COL_GOLD))
	var ph_box := box_of(m.press_headline_screen)
	m.press_paper_label = label("جريدة العدالة", 34, COL_GOLD)
	m.press_paper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ph_box.add_child(m.press_paper_label)
	m.press_date_label = label("", 24, COL_TEXT_DIM)
	m.press_date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ph_box.add_child(m.press_date_label)
	m.press_title_label = label("", 48, COL_TEXT)
	m.press_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ph_box.add_child(m.press_title_label)
	m.press_impact_label = label("", 26, COL_GOLD)
	m.press_impact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ph_box.add_child(m.press_impact_label)
	var ph_next := button(m, "متابعة إلى القضية التالية", 78, "primary")
	ph_next.pressed.connect(m._next_case)
	ph_box.add_child(ph_next)
	var ph_back_v := button(m, "العودة إلى لوحة الحكم والمراجعة", 76)
	ph_back_v.pressed.connect(func() -> void:
		m.press_headline_screen.visible = false
		m.verdict_screen.visible = true)
	ph_box.add_child(ph_back_v)
	var ph_arch := button(m, "فتح الأرشيف الصحفي", 76)
	ph_arch.pressed.connect(m._show_press_archive)
	ph_box.add_child(ph_arch)

	# 12) لوحة الحوار والشهادة (لا تتقدم تلقائياً أبداً + «اضغط للمتابعة» ظاهرة دائماً)
	m.dialogue_panel = PanelContainer.new()
	m.dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	m.dialogue_panel.offset_top = -290
	m.dialogue_panel.offset_left = 16
	m.dialogue_panel.offset_right = -16
	m.dialogue_panel.offset_bottom = -12
	m.dialogue_panel.add_theme_stylebox_override("panel", panel_style())
	m.dialogue_panel.visible = false
	m.ui_root.add_child(m.dialogue_panel)
	var dlg_box := VBoxContainer.new()
	dlg_box.add_theme_constant_override("separation", 8)
	dlg_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.dialogue_panel.add_child(dlg_box)
	m.speaker_label = label("", 28, COL_GOLD)
	dlg_box.add_child(m.speaker_label)
	m.dlg_label = label("", 28, COL_TEXT)
	m.dlg_label.custom_minimum_size = Vector2(0, 100)
	dlg_box.add_child(m.dlg_label)
	m.dlg_hint_label = label("اضغط للمتابعة", 24, COL_TEXT_DIM)
	dlg_box.add_child(m.dlg_hint_label)
	var dlg_row := HFlowContainer.new()
	dlg_row.alignment = FlowContainer.ALIGNMENT_CENTER
	dlg_row.add_theme_constant_override("h_separation", 10)
	dlg_row.add_theme_constant_override("v_separation", 8)
	dlg_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_box.add_child(dlg_row)
	var adv_btn := button(m, "تابع", 72, "primary", 145)
	adv_btn.pressed.connect(m._advance_dialogue)
	dlg_row.add_child(adv_btn)
	m.press_btn = button(m, "استيضاح", 72, "normal", 145)
	m.press_btn.visible = false
	m.press_btn.pressed.connect(m._on_press_pressed)
	dlg_row.add_child(m.press_btn)
	m.objection_btn = button(m, "اعتراض!", 72, "danger", 145)
	m.objection_btn.visible = false
	if m.press_btn != null:
		m.press_btn.visible = false
	m.objection_btn.pressed.connect(m._on_objection_pressed)
	dlg_row.add_child(m.objection_btn)
	var ev_btn := button(m, "الأدلة", 72, "normal", 125)
	ev_btn.pressed.connect(m._toggle_evidence_panel)
	dlg_row.add_child(ev_btn)
	var tr_btn := button(m, "المحضر", 72, "normal", 125)
	tr_btn.pressed.connect(m._toggle_transcript_panel)
	dlg_row.add_child(tr_btn)
	m.hud_toggle_btn = button(m, "المؤشرات", 72, "normal", 140)
	m.hud_toggle_btn.visible = false
	m.hud_toggle_btn.pressed.connect(m._toggle_trial_hud_visibility)
	dlg_row.add_child(m.hud_toggle_btn)
	m.dlg_client_lie_btn = button(m, "أقوال الموكّل", 72, "normal", 155)
	m.dlg_client_lie_btn.visible = false
	m.dlg_client_lie_btn.pressed.connect(m._open_client_lie_panel)
	dlg_row.add_child(m.dlg_client_lie_btn)
	m.dlg_logic_btn = button(m, "لوحة المنطق", 72, "normal", 155)
	m.dlg_logic_btn.visible = false
	m.dlg_logic_btn.pressed.connect(m._open_logic_board_panel)
	dlg_row.add_child(m.dlg_logic_btn)
	m.tone_btn = button(m, "نبرة: هادئ", 72, "normal", 160)
	m.tone_btn.visible = false
	m.tone_btn.pressed.connect(m._cycle_lawyer_tone)
	dlg_row.add_child(m.tone_btn)
	m.interject_btn = button(m, "مقاطعة فورية!", 72, "danger", 175)
	m.interject_btn.visible = false
	m.interject_btn.pressed.connect(m._on_player_interject_pressed)
	dlg_row.add_child(m.interject_btn)
	m.dialogue_panel.gui_input.connect(m._on_dialogue_input)

	# 13) لوحة الاستجواب + تقديم الدليل + نافذة الأدلة + التأكيد
	m.choices_panel = make_full_screen(m, m.ui_root, 64)
	m.choices_panel.offset_bottom = -296
	m.choices_box = box_of(m.choices_panel)

	m.present_panel = make_full_screen(m, m.ui_root, 68)
	var pr_w := box_of(m.present_panel)
	m.present_title_label = label("", 28, COL_GOLD)
	pr_w.add_child(m.present_title_label)
	m.present_box = VBoxContainer.new()
	m.present_box.add_theme_constant_override("separation", 10)
	m.present_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pr_w.add_child(m.present_box)

	m.evidence_panel = make_full_screen(m, m.ui_root, 68)
	var ev_bx := box_of(m.evidence_panel)
	ev_bx.add_child(label("أدلة القضية — اضغط على أي دليل للمعاينة ثلاثية الأبعاد:", 38, COL_GOLD))
	m.evidence_list_box = VBoxContainer.new()
	m.evidence_list_box.add_theme_constant_override("separation", 10)
	m.evidence_list_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ev_bx.add_child(m.evidence_list_box)
	m.evidence_text_label = label("", 26, COL_TEXT_DIM)
	ev_bx.add_child(m.evidence_text_label)
	var ev_c := button(m, "إغلاق", 76, "primary")
	ev_c.pressed.connect(func() -> void: m.evidence_panel.visible = false)
	ev_bx.add_child(ev_c)

	m.transcript_panel = make_full_screen(m, m.ui_root, 68)
	var tr_bx := box_of(m.transcript_panel)
	tr_bx.add_child(label("محضر الجلسة", 44, COL_GOLD))
	m.transcript_text_label = label("", 26, COL_TEXT)
	tr_bx.add_child(m.transcript_text_label)
	var tr_c := button(m, "إغلاق", 76, "primary")
	tr_c.pressed.connect(func() -> void: m.transcript_panel.visible = false)
	tr_bx.add_child(tr_c)

	m.client_lie_panel = make_full_screen(m, m.ui_root, 68)
	var cl_bx := box_of(m.client_lie_panel)
	cl_bx.add_child(label("مراجعة أقوال الموكّل", 42, COL_GOLD))
	m.client_lie_info_label = label("", 25, COL_TEXT)
	cl_bx.add_child(m.client_lie_info_label)
	m.client_lie_ev_box = VBoxContainer.new()
	m.client_lie_ev_box.add_theme_constant_override("separation", 10)
	m.client_lie_ev_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl_bx.add_child(m.client_lie_ev_box)
	m.client_lie_feedback_label = label("", 25, COL_GOLD)
	cl_bx.add_child(m.client_lie_feedback_label)
	m.client_lie_confirm_btn = button(m, "تأكيد مواجهة الموكّل بالدليل المختار", 78, "primary")
	m.client_lie_confirm_btn.pressed.connect(m._confirm_client_lie_confront)
	cl_bx.add_child(m.client_lie_confirm_btn)
	m.client_lie_ignore_btn = button(m, "تجاهل الكذبة والمتابعة (−12 مصداقية عند الحكم)", 76, "danger")
	m.client_lie_ignore_btn.pressed.connect(m._confirm_client_lie_ignore)
	cl_bx.add_child(m.client_lie_ignore_btn)
	var cl_close := button(m, "إغلاق", 76)
	cl_close.pressed.connect(func() -> void: m.client_lie_panel.visible = false)
	cl_bx.add_child(cl_close)

	m.logic_board_panel = make_full_screen(m, m.ui_root, 68)
	var lb_bx := box_of(m.logic_board_panel)
	lb_bx.add_child(label("لوحة المنطق — تركيب التسلسل الزمني للأحداث والأدلة", 40, COL_GOLD))
	m.logic_board_info_label = label("", 24, COL_TEXT)
	lb_bx.add_child(m.logic_board_info_label)
	m.logic_board_cards_box = VBoxContainer.new()
	m.logic_board_cards_box.add_theme_constant_override("separation", 10)
	m.logic_board_cards_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb_bx.add_child(m.logic_board_cards_box)
	m.logic_board_feedback_label = label("", 24, COL_GOLD)
	lb_bx.add_child(m.logic_board_feedback_label)
	m.logic_board_submit_btn = button(m, "تأكيد التسلسل المنطقي (0 / 5)", 78, "primary")
	m.logic_board_submit_btn.pressed.connect(m._submit_logic_board)
	lb_bx.add_child(m.logic_board_submit_btn)
	m.logic_board_reset_btn = button(m, "إعادة ترتيب البطاقات", 74)
	m.logic_board_reset_btn.pressed.connect(func() -> void:
		m.logic_board_selected_ids = []
		m._open_logic_board_panel())
	lb_bx.add_child(m.logic_board_reset_btn)
	var lb_close := button(m, "إغلاق", 76)
	lb_close.pressed.connect(func() -> void: m.logic_board_panel.visible = false)
	lb_bx.add_child(lb_close)

	m.objection_panel = make_full_screen(m, m.ui_root, 72)
	var ob_w := box_of(m.objection_panel)
	ob_w.add_child(label("حدّد السبب القانوني للاعتراض:", 34, COL_GOLD))
	m.objection_quote_label = label("", 24, COL_TEXT)
	ob_w.add_child(m.objection_quote_label)
	m.objection_rules_label = label("", 22, COL_TEXT_DIM)
	ob_w.add_child(m.objection_rules_label)
	m.objection_tone_btn = button(m, "نبرة الاعتراض: هادئ", 74, "normal", 220)
	m.objection_tone_btn.pressed.connect(m._cycle_objection_tone)
	ob_w.add_child(m.objection_tone_btn)
	m.objection_box = VBoxContainer.new()
	m.objection_box.add_theme_constant_override("separation", 10)
	m.objection_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ob_w.add_child(m.objection_box)

	m.interruption_panel = make_full_screen(m, m.ui_root, 88)
	var int_w := box_of(m.interruption_panel)
	m.interruption_title_label = label("مقاطعة فورية أثناء الجلسة!", 36, COL_GOLD)
	int_w.add_child(m.interruption_title_label)
	m.interruption_quote_label = label("", 28, COL_TEXT)
	int_w.add_child(m.interruption_quote_label)
	m.interruption_status_label = label("", 24, COL_TEXT_DIM)
	int_w.add_child(m.interruption_status_label)
	m.interruption_box = VBoxContainer.new()
	m.interruption_box.add_theme_constant_override("separation", 10)
	m.interruption_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	int_w.add_child(m.interruption_box)

	m.closing_builder_panel = make_full_screen(m, m.ui_root, 76)
	var cb_w := box_of(m.closing_builder_panel)
	m.closing_builder_title_label = label("بناء المرافعة الختامية — رتّب الوقائع والأدلة الثلاثة منطقياً", 34, COL_GOLD)
	cb_w.add_child(m.closing_builder_title_label)
	m.closing_builder_rules_label = label("", 24, COL_TEXT_DIM)
	cb_w.add_child(m.closing_builder_rules_label)
	m.closing_builder_preview_label = label("", 26, COL_GREEN)
	cb_w.add_child(m.closing_builder_preview_label)
	m.closing_builder_cards_box = VBoxContainer.new()
	m.closing_builder_cards_box.add_theme_constant_override("separation", 10)
	m.closing_builder_cards_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cb_w.add_child(m.closing_builder_cards_box)
	var cb_actions := HFlowContainer.new()
	cb_actions.alignment = FlowContainer.ALIGNMENT_CENTER
	cb_actions.add_theme_constant_override("h_separation", 10)
	cb_actions.add_theme_constant_override("v_separation", 8)
	cb_actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cb_w.add_child(cb_actions)
	var cb_reset_btn := button(m, "إعادة الترتيب", 74, "normal", 180)
	cb_reset_btn.pressed.connect(m._reset_closing_selection)
	cb_actions.add_child(cb_reset_btn)
	m.closing_builder_tone_btn = button(m, "نبرة الإلقاء: هادئ", 74, "normal", 210)
	m.closing_builder_tone_btn.pressed.connect(m._cycle_closing_builder_tone)
	cb_actions.add_child(m.closing_builder_tone_btn)
	m.closing_finality_warning_label = label("", 23, COL_RED)
	cb_w.add_child(m.closing_finality_warning_label)
	m.closing_builder_submit_btn = button(m, "تقديم المرافعة للمحكمة (0/3)", 74, "primary", 260)
	m.closing_builder_submit_btn.disabled = true
	m.closing_builder_submit_btn.pressed.connect(m._submit_closing_argument)
	cb_actions.add_child(m.closing_builder_submit_btn)

	m.confrontation_panel = make_full_screen(m, m.ui_root, 72)
	var cf_w := box_of(m.confrontation_panel)
	m.confrontation_title_label = label("المقابلة المباشرة بين الشاهدين على المنصة", 34, COL_GOLD)
	cf_w.add_child(m.confrontation_title_label)
	m.confrontation_rules_label = label("", 24, COL_TEXT_DIM)
	cf_w.add_child(m.confrontation_rules_label)
	m.confrontation_pair_grid = GridContainer.new()
	m.confrontation_pair_grid.columns = 2
	m.confrontation_pair_grid.add_theme_constant_override("h_separation", 12)
	m.confrontation_pair_grid.add_theme_constant_override("v_separation", 10)
	m.confrontation_pair_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cf_w.add_child(m.confrontation_pair_grid)
	var w1_card := PanelContainer.new()
	w1_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w1_card.add_theme_stylebox_override("panel", panel_style(COL_PANEL_ALT, COL_GOLD_BORDER))
	w1_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.confrontation_w1_label = label("", 24, COL_TEXT)
	w1_card.add_child(m.confrontation_w1_label)
	m.confrontation_pair_grid.add_child(w1_card)
	var w2_card := PanelContainer.new()
	w2_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w2_card.add_theme_stylebox_override("panel", panel_style(COL_PANEL_ALT, COL_GOLD_BORDER))
	w2_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.confrontation_w2_label = label("", 24, COL_TEXT)
	w2_card.add_child(m.confrontation_w2_label)
	m.confrontation_pair_grid.add_child(w2_card)
	m.confrontation_box = VBoxContainer.new()
	m.confrontation_box.add_theme_constant_override("separation", 10)
	m.confrontation_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cf_w.add_child(m.confrontation_box)
	var cf_actions := HFlowContainer.new()
	cf_actions.alignment = FlowContainer.ALIGNMENT_CENTER
	cf_actions.add_theme_constant_override("h_separation", 10)
	cf_actions.add_theme_constant_override("v_separation", 8)
	cf_actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cf_w.add_child(cf_actions)
	m.confrontation_tone_btn = button(m, "نبرة المواجهة: هادئ", 74, "normal", 220)
	m.confrontation_tone_btn.pressed.connect(m._cycle_confrontation_tone)
	cf_actions.add_child(m.confrontation_tone_btn)
	var cf_back_btn := button(m, "تراجع للاستجواب", 74, "normal", 190)
	cf_back_btn.pressed.connect(m._cancel_confrontation)
	cf_actions.add_child(cf_back_btn)

	m.suppress_panel = make_full_screen(m, m.ui_root, 72)
	var sp_w := box_of(m.suppress_panel)
	m.suppress_title_label = label("الطعن في قبول الدليل قبل الجلسة (Motion to Suppress)", 34, COL_GOLD)
	sp_w.add_child(m.suppress_title_label)
	m.suppress_target_label = label("", 26, COL_TEXT)
	sp_w.add_child(m.suppress_target_label)
	m.suppress_rules_label = label("", 24, COL_TEXT_DIM)
	sp_w.add_child(m.suppress_rules_label)
	m.suppress_box = VBoxContainer.new()
	m.suppress_box.add_theme_constant_override("separation", 10)
	m.suppress_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp_w.add_child(m.suppress_box)
	var sp_cancel := button(m, "إلغاء والعودة لملف الأدلة", 74)
	sp_cancel.pressed.connect(m._cancel_suppress_motion)
	sp_w.add_child(sp_cancel)

	m.counter_objection_panel = make_full_screen(m, m.ui_root, 72)
	var co_w := box_of(m.counter_objection_panel)
	m.counter_objection_title_label = label("اعتراض مضاد من النيابة العامة!", 34, COL_RED)
	co_w.add_child(m.counter_objection_title_label)
	m.counter_objection_quote_label = label("", 26, COL_TEXT)
	co_w.add_child(m.counter_objection_quote_label)
	m.counter_objection_rules_label = label("", 23, COL_TEXT_DIM)
	co_w.add_child(m.counter_objection_rules_label)
	m.counter_objection_tone_btn = button(m, "نبرة الرد: هادئ", 74, "normal", 220)
	m.counter_objection_tone_btn.pressed.connect(m._cycle_counter_objection_tone)
	co_w.add_child(m.counter_objection_tone_btn)
	m.counter_objection_box = VBoxContainer.new()
	m.counter_objection_box.add_theme_constant_override("separation", 10)
	m.counter_objection_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	co_w.add_child(m.counter_objection_box)

	m.indictment_panel = make_full_screen(m, m.ui_root, 72)
	var ind_w := box_of(m.indictment_panel)
	m.indictment_title_label = label("لائحة الاتهام الرسمية — افتتاح النيابة العامة", 34, COL_GOLD)
	ind_w.add_child(m.indictment_title_label)
	m.indictment_body_label = label("", 24, COL_TEXT)
	ind_w.add_child(m.indictment_body_label)
	m.indictment_box = VBoxContainer.new()
	m.indictment_box.add_theme_constant_override("separation", 10)
	m.indictment_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ind_w.add_child(m.indictment_box)

	m.prosecutor_witness_panel = make_full_screen(m, m.ui_root, 72)
	var pw_w := box_of(m.prosecutor_witness_panel)
	m.prosecutor_witness_title_label = label("استدعاء شاهد النيابة (شاهد الإثبات)", 34, COL_GOLD)
	pw_w.add_child(m.prosecutor_witness_title_label)
	m.prosecutor_witness_body_label = label("", 24, COL_TEXT)
	pw_w.add_child(m.prosecutor_witness_body_label)
	m.prosecutor_witness_box = VBoxContainer.new()
	m.prosecutor_witness_box.add_theme_constant_override("separation", 10)
	m.prosecutor_witness_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pw_w.add_child(m.prosecutor_witness_box)
	var pw_back := button(m, "تراجع للاستجواب", 74)
	pw_back.pressed.connect(func() -> void:
		m.prosecutor_witness_panel.visible = false
		m.dialogue_panel.visible = true
		m._back_to_choices())
	pw_w.add_child(pw_back)

	m.prosecutor_expert_panel = make_full_screen(m, m.ui_root, 72)
	var pe_w := box_of(m.prosecutor_expert_panel)
	m.prosecutor_expert_title_label = label("طلب شهادة خبير النيابة الجنائي", 34, COL_GOLD)
	pe_w.add_child(m.prosecutor_expert_title_label)
	m.prosecutor_expert_body_label = label("", 24, COL_TEXT)
	pe_w.add_child(m.prosecutor_expert_body_label)
	m.prosecutor_expert_box = VBoxContainer.new()
	m.prosecutor_expert_box.add_theme_constant_override("separation", 10)
	m.prosecutor_expert_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pe_w.add_child(m.prosecutor_expert_box)
	var pe_back := button(m, "تراجع للاستجواب", 74)
	pe_back.pressed.connect(func() -> void:
		m.prosecutor_expert_panel.visible = false
		m.dialogue_panel.visible = true
		m._back_to_choices())
	pe_w.add_child(pe_back)

	m.judge_session_panel = make_full_screen(m, m.ui_root, 72)
	var js_w := box_of(m.judge_session_panel)
	m.judge_session_title_label = label("منصة القاضي — إدارة الجلسة", 34, COL_GOLD)
	js_w.add_child(m.judge_session_title_label)
	m.judge_session_body_label = label("", 25, COL_TEXT)
	js_w.add_child(m.judge_session_body_label)
	m.judge_session_box = VBoxContainer.new()
	m.judge_session_box.add_theme_constant_override("separation", 10)
	m.judge_session_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	js_w.add_child(m.judge_session_box)

	m.judge_chambers_panel = make_full_screen(m, m.ui_root, 72)
	var jch_w := box_of(m.judge_chambers_panel)
	m.judge_chambers_title_label = label("غرفة المداولة — مراجعة الملف قبل النطق بالحكم", 34, COL_GOLD)
	jch_w.add_child(m.judge_chambers_title_label)
	m.judge_chambers_body_label = label("", 24, COL_TEXT)
	jch_w.add_child(m.judge_chambers_body_label)
	m.judge_chambers_box = VBoxContainer.new()
	m.judge_chambers_box.add_theme_constant_override("separation", 10)
	m.judge_chambers_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jch_w.add_child(m.judge_chambers_box)

	m.judge_sentencing_panel = make_full_screen(m, m.ui_root, 72)
	var jsn_w := box_of(m.judge_sentencing_panel)
	m.judge_sentencing_title_label = label("تقدير العقوبة عند الإدانة", 34, COL_GOLD)
	jsn_w.add_child(m.judge_sentencing_title_label)
	m.judge_sentencing_body_label = label("", 25, COL_TEXT)
	jsn_w.add_child(m.judge_sentencing_body_label)
	m.judge_sentencing_box = VBoxContainer.new()
	m.judge_sentencing_box.add_theme_constant_override("separation", 10)
	m.judge_sentencing_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jsn_w.add_child(m.judge_sentencing_box)

	m.judge_appeal_review_panel = make_full_screen(m, m.ui_root, 72)
	var jar_w := box_of(m.judge_appeal_review_panel)
	m.judge_appeal_review_title_label = label("مراجعة الاستئناف — فحص سلامة إجراءات الحكم", 34, COL_GOLD)
	jar_w.add_child(m.judge_appeal_review_title_label)
	m.judge_appeal_review_body_label = label("", 25, COL_TEXT)
	jar_w.add_child(m.judge_appeal_review_body_label)
	m.judge_appeal_review_btn = button(m, "اعتماد محضر الاستئناف والانتقال للنطق بالحكم", 78, "primary")
	m.judge_appeal_review_btn.pressed.connect(m._finish_judge_appeal_review)
	jar_w.add_child(m.judge_appeal_review_btn)

	m.confirm_panel = make_full_screen(m, m.ui_root, 120)
	var cf_bx := box_of(m.confirm_panel)
	m.confirm_label = label("", 28, COL_TEXT)
	cf_bx.add_child(m.confirm_label)
	var cf_row := HBoxContainer.new()
	cf_row.add_theme_constant_override("separation", 12)
	cf_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cf_bx.add_child(cf_row)
	var cf_yes := button(m, "تأكيد", 76, "primary")
	cf_yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cf_yes.pressed.connect(func() -> void:
		m.confirm_panel.visible = false
		if m.confirm_ok_cb.is_valid():
			m.confirm_ok_cb.call())
	var cf_no := button(m, "إلغاء", 76)
	cf_no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cf_no.pressed.connect(func() -> void: m.confirm_panel.visible = false)
	cf_row.add_child(cf_yes)
	cf_row.add_child(cf_no)

	# 14) شاشة المعاينة التفاعلية ثلاثية الأبعاد للأدلة (الجولة 5)
	m.evidence_inspector = EvidenceInspectorScript.new()
	m.evidence_inspector.evidence_submitted.connect(m._submit_evidence)
	m.evidence_inspector.closed.connect(m._on_evidence_inspector_closed)

	# بطاقة الدليل المادي الجانبية (تظهر بجانب مجسّم الدليل على منصة القاضي — تمرر اللمس بالكامل)
	m.exhibit_card_panel = PanelContainer.new()
	m.exhibit_card_panel.anchor_left = 1.0
	m.exhibit_card_panel.anchor_right = 1.0
	m.exhibit_card_panel.anchor_top = 0.0
	m.exhibit_card_panel.anchor_bottom = 0.0
	m.exhibit_card_panel.offset_left = -395
	m.exhibit_card_panel.offset_top = 68
	m.exhibit_card_panel.offset_right = -16
	m.exhibit_card_panel.offset_bottom = 248
	m.exhibit_card_panel.add_theme_stylebox_override("panel", panel_style(Color(0.060, 0.095, 0.170, 0.90), COL_GOLD))
	m.exhibit_card_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.exhibit_card_panel.visible = false
	m.ui_root.add_child(m.exhibit_card_panel)
	var ex_vb := VBoxContainer.new()
	ex_vb.add_theme_constant_override("separation", 6)
	ex_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.exhibit_card_panel.add_child(ex_vb)
	ex_vb.add_child(label("معروض على منصة القاضي", 20, COL_GOLD))
	m.exhibit_card_title_label = label("", 24, COL_TEXT)
	ex_vb.add_child(m.exhibit_card_title_label)
	m.exhibit_card_desc_label = label("", 20, COL_TEXT_DIM)
	ex_vb.add_child(m.exhibit_card_desc_label)

	# شعار «اعتراض!» الدرامي داخل المشهد ثلاثي الأبعاد (لا نافذة منبثقة — يمرر اللمس بالكامل)
	m.objection_world_banner = PanelContainer.new()
	m.objection_world_banner.anchor_left = 0.22
	m.objection_world_banner.anchor_right = 0.78
	m.objection_world_banner.anchor_top = 0.24
	m.objection_world_banner.anchor_bottom = 0.24
	m.objection_world_banner.offset_top = 0
	m.objection_world_banner.offset_bottom = 148
	m.objection_world_banner.add_theme_stylebox_override("panel", panel_style(Color(0.065, 0.095, 0.180, 0.88), COL_GOLD))
	m.objection_world_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.objection_world_banner.visible = false
	m.ui_root.add_child(m.objection_world_banner)
	var ob_b_vb := VBoxContainer.new()
	ob_b_vb.add_theme_constant_override("separation", 4)
	ob_b_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.objection_world_banner.add_child(ob_b_vb)
	m.objection_world_label = label("اعتراض!", 58, COL_GOLD)
	m.objection_world_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ob_b_vb.add_child(m.objection_world_label)
	m.objection_world_sub_label = label("", 24, COL_TEXT)
	m.objection_world_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ob_b_vb.add_child(m.objection_world_sub_label)

	# طبقة التلاشي السينمائي البطيء الموحدة بين الشاشات (تمرر اللمس بالكامل)
	m.transition_overlay = ColorRect.new()
	m.transition_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.transition_overlay.color = Color(0.03, 0.05, 0.09, 0.0)
	m.transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.transition_overlay.visible = false
	m.ui_root.add_child(m.transition_overlay)
	m.ui_root.add_child(m.evidence_inspector)


