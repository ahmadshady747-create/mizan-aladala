extends RefCounted
## SmokeTests — جميع اختبارات الدخان الآلية (اللمس، الشخصيات، الصوت، القضايا، الأنظمة 32 قسماً، والخطوات)

const SaveScript = preload("res://scripts/save_manager.gd")
const EvidenceInspectorScript = preload("res://scripts/evidence_inspector.gd")
const GameData = preload("res://scripts/game_data.gd")

const SPEAKERS := GameData.SPEAKERS
const LAWYER_TONES := GameData.LAWYER_TONES
const SUPPRESS_GROUNDS := GameData.SUPPRESS_GROUNDS
const OBJECTION_GROUNDS := GameData.OBJECTION_GROUNDS
const VERDICT_ENDINGS := GameData.VERDICT_ENDINGS
const PROSECUTOR_VERDICT_ENDINGS := GameData.PROSECUTOR_VERDICT_ENDINGS
const JUDGE_VERDICT_ENDINGS := GameData.JUDGE_VERDICT_ENDINGS
const JUDGE_RANKS := GameData.JUDGE_RANKS
const JUDGE_PRESTIGE_WARN_THRESHOLD := GameData.JUDGE_PRESTIGE_WARN_THRESHOLD
const JUDGE_SENTENCING_TIERS := GameData.JUDGE_SENTENCING_TIERS
const PROSECUTOR_RANKS := GameData.PROSECUTOR_RANKS
const PROSECUTOR_EXPERTS := GameData.PROSECUTOR_EXPERTS
const PROSECUTOR_OFFICE_TASKS := GameData.PROSECUTOR_OFFICE_TASKS
const PROSECUTOR_COUNTERS := GameData.PROSECUTOR_COUNTERS
const RIVAL_COUNTER_STYLES := GameData.RIVAL_COUNTER_STYLES
const EXTRA_LEGAL_AID_TASKS := GameData.EXTRA_LEGAL_AID_TASKS
const LEGAL_AID_EXTENDED_TASKS := GameData.LEGAL_AID_EXTENDED_TASKS
const LEGAL_AID_SOCIAL_TASKS := GameData.LEGAL_AID_SOCIAL_TASKS
const OFFICE_REP_RANKS := GameData.OFFICE_REP_RANKS
const CLIENT_LIE_CONFRONT_OK_CRED := GameData.CLIENT_LIE_CONFRONT_OK_CRED
const CLIENT_LIE_CONFRONT_OK_TRUST := GameData.CLIENT_LIE_CONFRONT_OK_TRUST
const CLIENT_LIE_CONFRONT_BAD_CRED := GameData.CLIENT_LIE_CONFRONT_BAD_CRED
const CLIENT_LIE_CONFRONT_BAD_TRUST := GameData.CLIENT_LIE_CONFRONT_BAD_TRUST
const CLIENT_LIE_IGNORE_VERDICT_CRED := GameData.CLIENT_LIE_IGNORE_VERDICT_CRED
const CLIENT_LIES := GameData.CLIENT_LIES
const PRESS_HEADLINES := GameData.PRESS_HEADLINES
const LOGIC_BOARD_DISPLAY_ORDER := GameData.LOGIC_BOARD_DISPLAY_ORDER
const LOGIC_BOARD_OK_CRED := GameData.LOGIC_BOARD_OK_CRED
const LOGIC_BOARD_OK_MOM := GameData.LOGIC_BOARD_OK_MOM
const LOGIC_BOARD_OK_JURY := GameData.LOGIC_BOARD_OK_JURY
const LOGIC_BOARD_OK_CLOSING_CRED := GameData.LOGIC_BOARD_OK_CLOSING_CRED
const LOGIC_BOARD_OK_CLOSING_JURY := GameData.LOGIC_BOARD_OK_CLOSING_JURY
const LOGIC_BOARD_BAD_CRED := GameData.LOGIC_BOARD_BAD_CRED
const STORY_CONSEQUENCES := GameData.STORY_CONSEQUENCES
const CHAPTER_STORY_ARCS := GameData.CHAPTER_STORY_ARCS
const RECURRING_CHARACTERS := GameData.RECURRING_CHARACTERS

# ---------- فحص اللمس (--smoke-touch: كل زر >= 72px ولا يحجبه شيء) ----------

static func _collect_buttons(node: Node, out: Array) -> void:
	if node is Button:
		out.append(node)
	for child in node.get_children():
		_collect_buttons(child, out)


static func _collect_stop_controls(node: Node, out: Array) -> void:
	if node is Control:
		var ctrl := node as Control
		if ctrl.is_visible_in_tree() and ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
			out.append(ctrl)
	for child in node.get_children():
		_collect_stop_controls(child, out)


static func _is_ancestor(anc: Node, desc: Node) -> bool:
	var cur: Node = desc.get_parent()
	while cur != null:
		if cur == anc:
			return true
		cur = cur.get_parent()
	return false


static func check_screen_touch(m: Node3D, screen_name: String, root: Node = null) -> bool:
	if root == null:
		root = m.ui_root
	var btns: Array = []
	_collect_buttons(root, btns)
	var stops: Array = []
	_collect_stop_controls(root, stops)
	var vp_rect: Rect2 = m.get_viewport().get_visible_rect()
	var checked := 0
	var ok := true
	for b_var in btns:
		var b := b_var as Button
		if not b.is_visible_in_tree() or b.disabled:
			continue
		checked += 1
		var min_sz: Vector2 = b.custom_minimum_size
		var rect: Rect2 = b.get_global_rect()
		if min_sz.y < 72.0 or (rect.size.y > 0.0 and rect.size.y < 72.0):
			print("SMOKE TOUCH FAIL [%s]: button '%s' height < 72 (min=%s rect=%s)" % [screen_name, b.text, str(min_sz), str(rect.size)])
			ok = false
		if min_sz.x < 72.0 or (rect.size.x > 0.0 and rect.size.x < 72.0):
			print("SMOKE TOUCH FAIL [%s]: button '%s' width < 72 (min=%s rect=%s)" % [screen_name, b.text, str(min_sz), str(rect.size)])
			ok = false
		if rect.size.x > 0.0 and (rect.position.x < -1.0 or rect.end.x > vp_rect.size.x + 1.0):
			print("SMOKE TOUCH FAIL [%s]: button '%s' clipped horizontally (rect=%s vp=%s)" % [screen_name, b.text, str(rect), str(vp_rect.size)])
			ok = false
		var b_idx: int = stops.find(b)
		if b_idx != -1:
			for j in range(b_idx + 1, stops.size()):
				var blocker := stops[j] as Control
				if _is_ancestor(b, blocker) or _is_ancestor(blocker, b):
					continue
				if blocker.get_global_rect().intersects(rect):
					print("SMOKE TOUCH FAIL [%s]: button '%s' blocked by %s" % [screen_name, b.text, blocker.name])
					ok = false
	print("SMOKE TOUCH [%s]: checked=%d ok=%s" % [screen_name, checked, str(ok)])
	return ok and checked > 0


static func check_all_screens_in_orientation(m: Node3D, tag: String) -> bool:
	var ok := true
	m._show_menu()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_menu") and ok
	m._show_select()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_select") and ok
	m._show_office()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_office") and ok
	m._show_office_tasks_board()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_office_tasks_board") and ok
	m._open_legal_aid_task(EXTRA_LEGAL_AID_TASKS[0])
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_office_task") and ok
	m._show_relationships_board()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_relationships") and ok
	m._show_prosecutor_office()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_prosecutor_office") and ok
	m._show_prosecutor_tasks_board()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_prosecutor_tasks_board") and ok
	m._open_prosecutor_office_task(PROSECUTOR_OFFICE_TASKS[0])
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_prosecutor_task") and ok
	m._show_settings()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_settings") and ok
	m._begin_case_intro(m.cases[0])
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_title_card") and ok
	m._show_inv_hub()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_inv_hub") and ok
	m._start_investigation()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_investigate") and ok
	m._start_trial(m.cases[0])
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_trial_dialogue") and ok
	m._open_evidence_preview(m.cases[0]["evidence"][0], true)
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_evidence_inspector", m.evidence_inspector) and ok
	m.evidence_inspector.visible = false
	m._open_interruption_prompt("prosecutor", "cross", "مقاطعة فحص اللمس لاختيار نبرة الرد.", Callable(), "dialogue")
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_interruption", m.interruption_panel) and ok
	m.interruption_panel.visible = false
	m._start_closing_builder()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_closing_builder", m.closing_builder_panel) and ok
	m.closing_builder_panel.visible = false
	m._open_confrontation_panel()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_confrontation", m.confrontation_panel) and ok
	m.confrontation_panel.visible = false
	m._open_suppress_panel(m.cases[0]["evidence"][0])
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_suppress", m.suppress_panel) and ok
	m.suppress_panel.visible = false
	m._start_trial(m.cases[0])
	m.state = "testimony"
	m.testimony_idx = 0
	m._on_objection_pressed()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_objection", m.objection_panel) and ok
	m.objection_panel.visible = false
	m._open_counter_objection("contradiction", "testimony_resume")
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_counter_objection", m.counter_objection_panel) and ok
	m.counter_objection_panel.visible = false
	m.selected_role = "prosecutor"
	m._open_indictment_panel()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_indictment", m.indictment_panel) and ok
	m.indictment_panel.visible = false
	m._open_prosecutor_witness_panel()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_prosecutor_witness", m.prosecutor_witness_panel) and ok
	m.prosecutor_witness_panel.visible = false
	m._open_prosecutor_expert_panel()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_prosecutor_expert", m.prosecutor_expert_panel) and ok
	m.prosecutor_expert_panel.visible = false
	m.selected_role = "judge"
	m.judge_stage_idx = 0
	m._open_judge_stage()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_judge_session", m.judge_session_panel) and ok
	m.judge_session_panel.visible = false
	m._open_judge_chambers()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_judge_chambers", m.judge_chambers_panel) and ok
	m.judge_chambers_panel.visible = false
	m._open_judge_sentencing()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_judge_sentencing", m.judge_sentencing_panel) and ok
	m.judge_sentencing_panel.visible = false
	m._open_judge_appeal_review()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_judge_appeal_review", m.judge_appeal_review_panel) and ok
	m.judge_appeal_review_panel.visible = false
	m._show_judge_career()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_judge_career") and ok
	m._begin_case_intro(m._find_case_by_id("c02"))
	m._open_client_lie_panel()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_client_lie_panel", m.client_lie_panel) and ok
	m.client_lie_panel.visible = false
	m._open_logic_board_panel()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_logic_board_panel", m.logic_board_panel) and ok
	m.logic_board_panel.visible = false
	m._show_press_headline_screen()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_press_headline", m.press_headline_screen) and ok
	m.press_headline_screen.visible = false
	m._show_press_archive()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_press_archive") and ok
	m._show_verdict_record()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_verdict_record") and ok
	m._show_quality_audit()
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_quality_audit") and ok
	m.selected_role = "lawyer"
	m._hide_all_screens()
	m.menu_backdrop.visible = true
	m.verdict_screen.visible = true
	m.verdict_title_label.text = "براءة كاملة ساحقة  ★★★"
	m.verdict_body_label.text = "معاينة فحص اللمس لشاشة النهاية."
	m.verdict_review_label.text = "ملخص الفحص."
	m.verdict_appeal_button.visible = true
	m.verdict_next_button.visible = true
	await m.get_tree().process_frame
	ok = check_screen_touch(m, tag + "_verdict", m.verdict_screen) and ok
	m.verdict_screen.visible = false
	return ok


static func run_touch_smoke(m: Node3D) -> void:
	var all_ok := true
	var win := m.get_window()
	# 1) فحص الوضع العرضي (1280x720)
	if win != null:
		win.size = Vector2i(1280, 720)
	m._apply_responsive_layout()
	await m.get_tree().process_frame
	all_ok = await check_all_screens_in_orientation(m, "landscape") and all_ok
	# 2) التبديل إلى الوضع الطولي (720x1280) وفحص جميع الشاشات
	if win != null:
		win.size = Vector2i(720, 1280)
	m._apply_responsive_layout()
	await m.get_tree().process_frame
	all_ok = await check_all_screens_in_orientation(m, "portrait") and all_ok
	# 3) العودة إلى الوضع العرضي للتأكد من عدم انكسار التخطيط بعد التبديل المتكرر
	if win != null:
		win.size = Vector2i(1280, 720)
	m._apply_responsive_layout()
	await m.get_tree().process_frame
	m._show_menu()
	await m.get_tree().process_frame
	all_ok = check_screen_touch(m, "restore_landscape_menu") and all_ok
	print("SMOKE TOUCH v1.4.30 (PORTRAIT + LANDSCAPE): %s" % ("PASS" if all_ok else "FAIL"))
	m.get_tree().quit(0 if all_ok else 1)


# ---------- فحص الشخصيات البشرية والتعبيرات (--smoke-characters) ----------

static func run_characters_smoke(m: Node3D) -> void:
	var ok := true
	var roles := ["judge", "lawyer", "prosecutor", "witness", "defendant"]
	var exprs := ["neutral", "confident", "angry", "nervous", "scared"]
	m.courtroom.configure_trial_cast(2, "سلمى المحاسبة", "محاسبة الشركة", "ليلى منصور")
	for role in roles:
		var ch: Node3D = m.courtroom.get_character(role)
		if ch == null:
			print("SMOKE CHAR FAIL: missing ", role)
			ok = false
			continue
		var ratio: float = ch.get_head_to_body_ratio()
		if ratio < 6.5 or ratio > 8.5:
			print("SMOKE CHAR FAIL: bad head/body ratio for %s: %.2f" % [role, ratio])
			ok = false
		if not ch.has_facial_rig():
			print("SMOKE CHAR FAIL: missing facial rig for ", role)
			ok = false
		for ex in exprs:
			m.courtroom.set_expression(role, ex)
			if ch.get_expression() != ex:
				print("SMOKE CHAR FAIL: expression %s did not apply on %s" % [ex, role])
				ok = false
	m.courtroom.trigger_objection("lawyer")
	if m.courtroom.get_character("lawyer").get_expression() != "confident":
		ok = false
	var glb_checks := {
		"shaun": {"scale": 1.08, "anims": 20},
		"matt": {"scale": 1.02, "anims": 20},
		"sam": {"scale": 0.98, "anims": 20},
		"lis": {"scale": 0.93, "anims": 20},
		"casual_female": {"scale": 0.95, "anims": 17},
		"character": {"scale": 1.00, "anims": 22},
	}
	var probe := preload("res://scripts/human_character.gd").new()
	m.add_child(probe)
	for mid in glb_checks.keys():
		var loaded: bool = probe.load_glb_by_id(mid, "judge")
		var diag: Dictionary = probe.get_diagnostics()
		var exp_s: float = float(glb_checks[mid]["scale"])
		var exp_a: int = int(glb_checks[mid]["anims"])
		if not loaded or absf(float(diag["armature_scale"]) - exp_s) > 0.01 or int(diag["anim_count"]) != exp_a or not (diag["visible_weapons"] as Array).is_empty():
			print("SMOKE GLB FAIL [%s]: %s" % [mid, str(diag)])
			ok = false
	probe.queue_free()
	m.courtroom.trigger_objection("lawyer")
	if not m.courtroom.has_active_camera_sequence():
		print("SMOKE CHAR FAIL: objection did not queue automatic camera cutaway sequence")
		ok = false
	m.courtroom.show_exhibit_prop("سجل كاميرا الباب الخلفي", "يثبت أن الباب ظل مقفلاً")
	if m.courtroom.get_active_exhibit_title() != "سجل كاميرا الباب الخلفي":
		print("SMOKE CHAR FAIL: 3D exhibit prop did not spawn on judge bench")
		ok = false
	m.courtroom.clear_exhibit_prop()
	# فحص أزياء الشخصيات وتطوّرها عبر الفصول والمهن والقضايا الكبرى (الجولة 6)
	m.courtroom.configure_trial_cast(1, "فارس عون", "حارس ليلي", "رامي الشريف", false, false, 0)
	if m.courtroom.get_character("lawyer").get_wardrobe_tag() != "lawyer_junior" or m.courtroom.get_character("witness").get_wardrobe_tag() != "security":
		print("SMOKE CHAR FAIL: chapter 1 junior/security wardrobe mismatch")
		ok = false
	m.courtroom.configure_trial_cast(5, "د. هدى", "رئيسة المختبر", "طارق منصور", true, true, 22)
	if m.courtroom.get_character("lawyer").get_wardrobe_tag() != "lawyer_grand" or m.courtroom.get_character("judge").get_wardrobe_tag() != "judge_grand" or m.courtroom.get_character("witness").get_wardrobe_tag() != "lab_medical" or m.courtroom.get_character("defendant").get_wardrobe_tag() != "defendant_appeal":
		print("SMOKE CHAR FAIL: chapter 5 major/appeal wardrobe evolution mismatch")
		ok = false
	m.office_scene.update_office(3, true, true, 20)
	if m.office_scene.lead_node.get_wardrobe_tag() != "lawyer_grand":
		print("SMOKE CHAR FAIL: office tier 3 lead wardrobe mismatch")
		ok = false
	print("SMOKE CHARACTERS v1.4.5: %s" % ("PASS" if ok else "FAIL"))
	m.get_tree().quit(0 if ok else 1)

# ---------- فحص الأصوات وزر الكتم (--smoke-audio) ----------

static func run_audio_smoke(m: Node3D) -> void:
	var ok: bool = m.sfx != null and m.sfx.has_all_sounds()
	var prev_muted: bool = m.sfx.is_muted()
	m._toggle_mute()
	if m.sfx.is_muted() == prev_muted:
		ok = false
		print("SMOKE AUDIO FAIL: mute toggle did not change state")
	m._toggle_mute()
	if m.sfx.is_muted() != prev_muted:
		ok = false
		print("SMOKE AUDIO FAIL: mute toggle did not restore state")
	print("SMOKE AUDIO v1.4.0: %s" % ("PASS" if ok else "FAIL"))
	m.get_tree().quit(0 if ok else 1)



# ---------- فحص القضايا الخمسين والفصول والألقاب (--smoke-cases) ----------

static func run_case_validation(m: Node3D) -> void:
	var ok := 0
	var ch_req := {1: 0, 2: 5, 3: 10, 4: 16, 5: 22}
	var ch_counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	for c in m.cases:
		var problems: Array = []
		var ch_id: int = int(c.get("chapter", 1))
		ch_counts[ch_id] = int(ch_counts.get(ch_id, 0)) + 1
		if int(c.get("req_wins", -1)) != int(ch_req.get(ch_id, 0)):
			problems.append("req_wins_mismatch")
		if c.get("evidence", []).size() < 3 or c.get("witnesses", []).size() < 2:
			problems.append("ev/wit")
		var contras: Array = c.get("contradictions", [])
		var is_maj: bool = bool(c.get("is_major", false))
		if contras.is_empty() or (is_maj and contras.size() < 2):
			problems.append("contras")
		var ev_ids: Array = []
		for e in c.get("evidence", []):
			ev_ids.append(String(e.get("id", "")))
		for contra in contras:
			if not String(contra.get("evidence_id", "")) in ev_ids:
				problems.append("bad_eid")
			if contra.has("evidence_chain"):
				var chain: Array = contra["evidence_chain"]
				if chain.size() != 2 or not (String(chain[0]) in ev_ids and String(chain[1]) in ev_ids):
					problems.append("bad_chain")
		if c.get("opening", []).size() < 5 or c.get("closing", []).size() < 2:
			problems.append("open/close")
		var correct := 0
		for q in c.get("cross", []):
			if bool(q.get("correct", false)):
				correct += 1
		if c.get("cross", []).size() < 4 or correct < (2 if is_maj else 1):
			problems.append("cross")
		var tlines: Array = c.get("testimony_lines", [])
		var oidx: int = int(c.get("objection_idx", -1))
		if tlines.size() < 3 or oidx < 0 or oidx >= tlines.size():
			problems.append("objection_idx")
		if problems.is_empty():
			ok += 1
		else:
			print("SMOKE CASE FAIL: ", c["id"], " ", problems)
	var ch_ok := true
	var reqs := [0, 5, 10, 16, 22]
	for i in range(5):
		if int(ch_counts[i + 1]) != 10:
			ch_ok = false
		if not SaveScript.is_chapter_unlocked(i + 1, reqs[i], 3):
			ch_ok = false
		if reqs[i] > 0 and SaveScript.is_chapter_unlocked(i + 1, reqs[i] - 1, 3):
			ch_ok = false
	var rank_ok := (
		SaveScript.rank_name(50, 0) == "محامٍ مبتدئ"
		and SaveScript.rank_name(55, 5) == "محامٍ صاعد"
		and SaveScript.rank_name(68, 12) == "محامٍ مشهور"
		and SaveScript.rank_name(80, 20) == "محامي القضايا الكبرى"
		and SaveScript.rank_name(92, 30) == "أسطورة المحاكم"
	)
	print("SMOKE CASES v1.4.0: %d/%d OK | CH10=%s RANKS=%s" % [ok, m.cases.size(), str(ch_ok), str(rank_ok)])
	m.get_tree().quit(0 if (ok == 50 and ch_ok and rank_ok) else 1)


# ---------- فحص الأنظمة والمهام (--smoke-systems) ----------

static func run_systems_smoke(m: Node3D) -> void:
	var passed := true
	# 1) مهام المكتب الاستشارية (Legal Aid)
	var d: Dictionary = SaveScript.default_data()
	var t: Dictionary = SaveScript.next_legal_aid_task(d)
	if t.is_empty():
		passed = false
	# 2) أهداف التحقيق قبل المحاكمة
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	if m._objectives_done():
		passed = false
	m.obj_inspected_scene = true
	m.obj_talked_witness = true
	m.obj_reviewed_evidence = ["e1", "e2", "e3"]
	if not m._objectives_done():
		passed = false
	# 3) الرشوة الحتمية + النقابة + سداد الدين
	m.save_data["money"] = 6000
	m._do_bribe_witness()
	if not m.witness_bribed:
		passed = false
	m._do_bribe_witness()
	if not m.bribe_scandal_triggered:
		passed = false
	# 4) مدونة السوابق القضائية + محضر الجلسة + استيضاح الشاهد (إضافات الجولة 1)
	var pd: Dictionary = SaveScript.default_data()
	pd["completed"] = {"c11": {"won": true, "score": 90, "stars": 3}, "c12": {"won": true, "score": 88, "stars": 2}}
	if SaveScript.precedent_cred_bonus(pd) != 4:
		passed = false
		print("SMOKE SYS FAIL: legal precedents bonus")
	m.transcript_entries = []
	m.state = "testimony"
	m.current_case = m.cases[0]
	m.testimony_idx = int(m.current_case.get("objection_idx", 0))
	m._on_press_pressed()
	if m.state != "testimony_press_reply" or m.transcript_entries.is_empty():
		passed = false
		print("SMOKE SYS FAIL: press & transcript")
	# 5) ربط الاعتراض بالدليل القاطع وعرض المجسم على المنصة (إضافات الجولة 3)
	m.state = "testimony"
	m.current_case = m.cases[0]
	m.exposed_indices = []
	m.objection_hit_this_trial = false
	m.testimony_idx = int(m.current_case.get("objection_idx", 0))
	m._resolve_objection("contradiction")
	if not m.objection_linking_mode or m.state != "present_evidence":
		passed = false
		print("SMOKE SYS FAIL: objection did not enter evidence linking mode")
	var target_id: String = String(m.current_case["contradiction"]["evidence_id"])
	var target_ev: Dictionary = {}
	for ev_item in m.current_case["evidence"]:
		if String(ev_item["id"]) == target_id:
			target_ev = ev_item
			break
	m._submit_evidence(target_ev)
	if not m.objection_hit_this_trial or m.courtroom.get_active_exhibit_title().is_empty():
		passed = false
		print("SMOKE SYS FAIL: evidence-linked objection did not sustain or spawn 3D exhibit")
	# 6) التحقق من مسارح الجريمة الخمسة المميزة للفصول الخمسة (إضافات الجولة 4)
	var seen_themes: Array = []
	for ch_idx in range(1, 6):
		var sample_case: Dictionary = {}
		for c_item in m.cases:
			if int(c_item.get("chapter", 1)) == ch_idx:
				sample_case = c_item
				break
		if sample_case.is_empty():
			passed = false
			print("SMOKE SYS FAIL: missing sample case for chapter ", ch_idx)
			continue
		m.crime_scene.setup_scene(ch_idx, sample_case.get("investigation_hotspots", []))
		var diag_cs: Dictionary = m.crime_scene.get_scene_diagnostics()
		var th_name: String = String(diag_cs["theme_name"])
		if th_name in seen_themes or int(diag_cs["spot_count"]) != 3 or int(diag_cs["prop_count"]) < 8 or int(diag_cs["light_count"]) < 2:
			passed = false
			print("SMOKE SYS FAIL: crime_scene chapter %d diagnostics invalid: %s" % [ch_idx, str(diag_cs)])
		seen_themes.append(th_name)
		for s_i in range(3):
			m.crime_scene.focus_spot(s_i)
			m.crime_scene.set_spot_inspected(s_i, true)
		if int(m.crime_scene.get_scene_diagnostics()["inspected_count"]) != 3:
			passed = false
			print("SMOKE SYS FAIL: crime_scene chapter %d spot inspection failed" % ch_idx)
	# 7) التحقق من شاشة المعاينة التفاعلية للأدلة 3D والتكبير والتدوير وفحص البنود الثلاثة (الجولة 5)
	m.current_case = m.cases[0]
	var sample_ev: Dictionary = m.current_case["evidence"][1]
	m._open_evidence_preview(sample_ev, true)
	m.evidence_inspector.adjust_zoom(0.35)
	m.evidence_inspector.rotate_by(0.5, 0.2)
	for cl_i in range(3):
		m.evidence_inspector.select_clause(cl_i)
	if not m.evidence_inspector.visible or m.evidence_inspector.get_zoom() <= 1.0 or m.evidence_inspector.get_inspected_clause_count() != 3:
		passed = false
		print("SMOKE SYS FAIL: evidence_inspector zoom/clauses check failed")
	m.evidence_inspector.visible = false
	# 8) التحقق من الحوار التفاعلي والمقاطعات الفورية ونبرات الرد وتفاعل القاضي والمدعي (الجولة 8)
	m.selected_style = "methodical"
	m._start_trial(m.cases[0])
	if m.selected_tone != "calm":
		passed = false
		print("SMOKE SYS FAIL: default tone did not match methodical style")
	m._cycle_lawyer_tone()
	if m.selected_tone != "firm" or m.courtroom.get_lawyer_tone_ar() != "حازم":
		passed = false
		print("SMOKE SYS FAIL: tone cycle failed")
	m.credibility = 70
	var cred_before_int: int = m.credibility
	m._open_interruption_prompt("prosecutor", "cross", "تعترض النيابة على تفسير الدفاع لهذا الدليل.", Callable(), "dialogue")
	if m.state != "interruption_choice" or not m.interruption_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: interruption prompt did not open")
	m._resolve_interruption_tone("firm")
	var mood_after_firm: Dictionary = m.courtroom.get_courtroom_mood()
	if m.state != "interruption_reply" or m.interruption_panel.visible or m.credibility <= cred_before_int or int(mood_after_firm["prosecutor_pressure"]) <= 0:
		passed = false
		print("SMOKE SYS FAIL: firm tone interruption resolution invalid")
	m._open_interruption_prompt("judge", "closing", "ما الركيزة الأهم في مرافعة الدفاع؟", Callable(), "dialogue")
	m._resolve_interruption_tone("calm")
	var mood_after_calm: Dictionary = m.courtroom.get_courtroom_mood()
	if int(mood_after_calm["judge_disposition"]) <= 0 or m.synergy_hits_count < 1:
		passed = false
		print("SMOKE SYS FAIL: calm tone synergy with methodical style failed")
	m.credibility = 60
	m.exposed_indices = []
	m._open_interruption_prompt("judge", "closing", "اختبار النبرة المسرحية بمصداقية منخفضة.", Callable(), "dialogue")
	m._resolve_interruption_tone("dramatic")
	if m.credibility >= 60:
		passed = false
		print("SMOKE SYS FAIL: dramatic tone low-credibility penalty did not apply")
	m.current_dialogue_phase = "opening"
	m.opening_interject_used = false
	m.state = "dialogue"
	m._on_player_interject_pressed()
	if not m.opening_interject_used or m.state != "interruption_choice":
		passed = false
		print("SMOKE SYS FAIL: player opening interjection did not trigger")
	m.interruption_panel.visible = false
	# 9) التحقق من نظام بناء المرافعة الختامية (تجميع 3 وقائع وأدلة بالترتيب المنطقي الصحيح — الجولة 9)
	m.selected_style = "balanced"
	m._start_trial(m.cases[0])
	m._start_closing_builder()
	if m.state != "closing_builder" or not m.closing_builder_panel.visible or m.closing_cards.size() != 3:
		passed = false
		print("SMOKE SYS FAIL: closing builder did not initialize 3 cards")
	if m.closing_cards.size() == 3 and String(m.closing_cards[0]["id"]) == "premise" and String(m.closing_cards[1]["id"]) == "proof" and String(m.closing_cards[2]["id"]) == "conclusion":
		passed = false
		print("SMOKE SYS FAIL: closing cards should not start pre-solved")
	m.credibility = 70
	var cred_before_cb: int = m.credibility
	m.selected_tone = "firm"
	m._toggle_closing_card("premise")
	m._toggle_closing_card("proof")
	m._toggle_closing_card("conclusion")
	m._submit_closing_argument()
	var mood_cb_ok: Dictionary = m.courtroom.get_courtroom_mood()
	if not m.closing_builder_done or not m.closing_builder_passed or m.credibility <= cred_before_cb or int(mood_cb_ok["jury_lean"]) <= 0:
		passed = false
		print("SMOKE SYS FAIL: valid closing argument order did not award credibility and jury lean")
	m._start_closing_builder()
	m.credibility = 70
	var cred_before_cb_bad: int = m.credibility
	m._toggle_closing_card("conclusion")
	m._toggle_closing_card("premise")
	m._toggle_closing_card("proof")
	m._submit_closing_argument()
	if not m.closing_builder_done or m.closing_builder_passed or m.credibility >= cred_before_cb_bad:
		passed = false
		print("SMOKE SYS FAIL: wrong closing argument order did not trigger judge warning penalty")
	m.closing_builder_panel.visible = false
	# 10) التحقق من استدعاء الشاهد الثاني والمقابلة المباشرة بين شهادتين (الجولة 10)
	m.selected_style = "balanced"
	m._start_trial(m.cases[0])
	m._summon_second_witness()
	if not m.second_witness_summoned or not m.courtroom.is_second_witness_active() or m.courtroom.get_session_parties().size() != 7:
		passed = false
		print("SMOKE SYS FAIL: second witness summon did not activate witness2 on stand")
	m._open_confrontation_panel()
	if m.state != "confrontation_choice" or not m.confrontation_panel.visible or m.confrontation_points.size() != 3:
		passed = false
		print("SMOKE SYS FAIL: confrontation panel did not open with 3 points")
	m.credibility = 70
	var cred_before_cf: int = m.credibility
	var wcred_before_cf: int = m.witness_cred
	m.selected_tone = "firm"
	m._resolve_confrontation_choice("core_clash")
	var mood_cf_ok: Dictionary = m.courtroom.get_courtroom_mood()
	if not m.confrontation_done or not m.confrontation_passed or m.credibility <= cred_before_cf or m.witness_cred >= wcred_before_cf or int(mood_cf_ok["jury_lean"]) <= 0:
		passed = false
		print("SMOKE SYS FAIL: valid confrontation did not reward credibility or drop witness credibility")
	m.confrontation_done = false
	m.confrontation_passed = false
	m._open_confrontation_panel()
	m.credibility = 70
	var cred_before_cf_bad: int = m.credibility
	m._resolve_confrontation_choice("minor_tone")
	if not m.confrontation_done or m.confrontation_passed or m.credibility >= cred_before_cf_bad:
		passed = false
		print("SMOKE SYS FAIL: wrong confrontation choice did not apply penalty")
	m.confrontation_panel.visible = false
	# 11) التحقق من نظام الطعن في قبول الأدلة قبل الجلسة (Motion to Suppress — الجولة 11)
	m._begin_case_intro(m.cases[0])
	var target_sup_ev: Dictionary = m.cases[0]["evidence"][0]
	m._open_suppress_panel(target_sup_ev)
	if m.state != "suppress_motion" or not m.suppress_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: suppress panel did not open")
	m._resolve_suppress_motion("chain_of_custody")
	var remaining_ids: Array = []
	for ev_rem in m._current_evidence_list():
		remaining_ids.append(String(ev_rem["id"]))
	if not m.suppress_attempted or not m.suppress_succeeded or String(target_sup_ev["id"]) in remaining_ids or m.suppress_cred_mod <= 0:
		passed = false
		print("SMOKE SYS FAIL: valid motion to suppress did not exclude exhibit or grant bonus")
	m._start_trial(m.cases[0])
	if m.momentum_tone_bonus < 10.0:
		passed = false
		print("SMOKE SYS FAIL: successful suppress momentum bonus did not apply in trial")
	m._begin_case_intro(m.cases[0])
	var core_ev_id: String = String(m.cases[0]["contradiction"]["evidence_id"])
	var core_ev: Dictionary = {}
	for ev_c in m.cases[0]["evidence"]:
		if String(ev_c["id"]) == core_ev_id:
			core_ev = ev_c
			break
	m._open_suppress_panel(core_ev)
	m._resolve_suppress_motion("chain_of_custody")
	var remaining_ids_bad: Array = []
	for ev_rem2 in m._current_evidence_list():
		remaining_ids_bad.append(String(ev_rem2["id"]))
	if not m.suppress_attempted or m.suppress_succeeded or not (core_ev_id in remaining_ids_bad) or m.suppress_cred_mod >= 0:
		passed = false
		print("SMOKE SYS FAIL: protected core evidence should not be suppressed and must incur cost")
	m.suppress_panel.visible = false
	# 12) التحقق من توسيع أسباب الاعتراض القانونية الحتمية (الجولة 12)
	m.selected_style = "balanced"
	m._start_trial(m.cases[0])
	m.state = "testimony"
	m.testimony_idx = 0
	var exp_g0: String = m._classify_testimony_objection(0)
	if exp_g0 == "contradiction" or exp_g0.is_empty():
		passed = false
		print("SMOKE SYS FAIL: line 0 did not classify to a procedural objection ground")
	m.credibility = 70
	var cred_before_obj: int = m.credibility
	m.selected_tone = "firm"
	m._resolve_objection(exp_g0)
	if m.credibility <= cred_before_obj or m.procedural_objections_sustained != 1 or not (exp_g0 in m.objection_grounds_sustained):
		passed = false
		print("SMOKE SYS FAIL: sustained procedural objection did not award credibility or record ground")
	m.state = "testimony"
	m.testimony_idx = 1
	var exp_g1: String = m._classify_testimony_objection(1)
	var wrong_g1: String = "hypothetical" if exp_g1 != "hypothetical" else "leading"
	m.credibility = 70
	var cred_before_obj_bad: int = m.credibility
	m._resolve_objection(wrong_g1)
	if m.credibility >= cred_before_obj_bad or m.state != "testimony_resume":
		passed = false
		print("SMOKE SYS FAIL: wrong procedural objection ground did not apply penalty")
	m.objection_panel.visible = false
	# 13) التحقق من تعدد نهايات الجلسة الخمس الحتمية بشروطها (الجولة 13)
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	# أ) براءة كاملة ساحقة
	m.exposed_indices = [0]
	m.required_contradictions = 1
	m.credibility = 88
	m.client_trust = 90
	m.momentum_tone_bonus = 10.0
	m.closing_builder_passed = true
	m.courtroom.adjust_jury_lean(10)
	var end1: Dictionary = m._evaluate_verdict_ending()
	if String(end1["id"]) != "full_acquittal" or not bool(end1["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: expected full_acquittal, got ", end1)
	# ب) براءة لوجود شك معقول
	m.credibility = 62
	m.client_trust = 50
	m.momentum_tone_bonus = 0.0
	m.closing_builder_passed = false
	m.confrontation_passed = false
	m.courtroom.reset_trial_mood()
	var end2: Dictionary = m._evaluate_verdict_ending()
	if String(end2["id"]) != "reasonable_doubt" or not bool(end2["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: expected reasonable_doubt, got ", end2)
	# ج) عدم صلاحية المحاكمة لخطأ إجرائي
	m.exposed_indices = []
	m.credibility = 65
	m.client_trust = 60
	m.suppress_succeeded = true
	m.procedural_objections_sustained = 1
	var end3: Dictionary = m._evaluate_verdict_ending()
	if String(end3["id"]) != "mistrial_procedural" or bool(end3["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: expected mistrial_procedural, got ", end3)
	# د) إدانة مخففة
	m.suppress_succeeded = false
	m.procedural_objections_sustained = 1
	m.credibility = 55
	m.momentum_tone_bonus = 8.0
	var end4: Dictionary = m._evaluate_verdict_ending()
	if String(end4["id"]) != "reduced_conviction" or bool(end4["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: expected reduced_conviction, got ", end4)
	# هـ) إدانة كاملة
	m.procedural_objections_sustained = 0
	m.closing_builder_passed = false
	m.confrontation_passed = false
	m.credibility = 30
	m.client_trust = 20
	m.momentum_tone_bonus = -5.0
	var end5: Dictionary = m._evaluate_verdict_ending()
	if String(end5["id"]) != "full_conviction" or bool(end5["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: expected full_conviction, got ", end5)
	# 14) التحقق من الاعتراضات المضادة الذكية من النيابة والردود عليها (الجولة 14)
	m.selected_style = "balanced"
	m._start_trial(m.cases[0])
	for g_item in OBJECTION_GROUNDS:
		var gk: String = String(g_item["id"])
		if not PROSECUTOR_COUNTERS.has(gk):
			passed = false
			print("SMOKE SYS FAIL: missing PROSECUTOR_COUNTERS entry for ", gk)
	m._open_counter_objection("contradiction", "testimony_resume")
	if m.state != "counter_objection_choice" or not m.counter_objection_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: counter objection panel did not open")
	m.credibility = 70
	var cred_before_co: int = m.credibility
	m.selected_tone = "firm"
	m._resolve_counter_objection("rebut_evidence")
	if m.credibility <= cred_before_co or m.counter_objections_won != 1 or m.counter_objections_total != 1 or m.counter_objection_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: correct counter-objection rebuttal did not reward credibility")
	m._open_counter_objection("leading", "testimony_resume")
	m.credibility = 70
	var cred_before_co_bad: int = m.credibility
	m._resolve_counter_objection("accept_counter")
	if m.credibility >= cred_before_co_bad or m.counter_objections_won != 1 or m.counter_objections_total != 2:
		passed = false
		print("SMOKE SYS FAIL: wrong counter-objection response did not apply penalty")
	m.counter_objection_panel.visible = false
	# 15) التحقق من توسيع مهام المكتب (Legal Aid) من 6 إلى 20 مهمة وشروطها ومكافآتها (الجولة 15)
	var all_tasks: Array = m._all_legal_aid_tasks()
	if all_tasks.size() != 40:
		passed = false
		print("SMOKE SYS FAIL: expected 40 legal aid tasks, got ", all_tasks.size())
	var seen_tids: Array = []
	for tk_item in all_tasks:
		var tid_s: String = String(tk_item.get("id", ""))
		if tid_s.is_empty() or tid_s in seen_tids:
			passed = false
			print("SMOKE SYS FAIL: duplicate or empty task id: ", tid_s)
		seen_tids.append(tid_s)
		var ok_opts: int = 0
		for o_it in tk_item.get("options", []):
			if bool(o_it.get("ok", false)):
				ok_opts += 1
		if ok_opts != 1:
			passed = false
			print("SMOKE SYS FAIL: task %s must have exactly 1 correct option" % tid_s)
	var fresh_sd: Dictionary = SaveScript.default_data()
	if not m._is_legal_aid_task_unlocked(EXTRA_LEGAL_AID_TASKS[0], fresh_sd):
		passed = false
		print("SMOKE SYS FAIL: chapter 1 extra task t07 should be unlocked at start")
	if m._is_legal_aid_task_unlocked(EXTRA_LEGAL_AID_TASKS[13], fresh_sd):
		passed = false
		print("SMOKE SYS FAIL: chapter 5 task t20 should be locked at 0 wins")
	m.save_data = SaveScript.default_data()
	m.save_data["junior_hired"] = true
	var money_before_t: int = int(m.save_data["money"])
	var t08_item: Dictionary = EXTRA_LEGAL_AID_TASKS[1]
	m._answer_legal_aid_task(t08_item, t08_item["options"][0])
	var expected_t08_fee: int = m._effective_task_fee(t08_item, m.save_data)
	if not bool(m.save_data.get("completed_tasks", {}).get("t08", false)) or int(m.save_data["money"]) != money_before_t + expected_t08_fee or float(m.save_data.get("office_prep_momentum", 0.0)) <= 0.0:
		passed = false
		print("SMOKE SYS FAIL: task t08 reward/staff bonus/carryover failed")
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	if m.office_prep_momentum_applied <= 0.0:
		passed = false
		print("SMOKE SYS FAIL: office prep momentum carryover did not apply at trial start")
	# 16) التحقق من الأقواس القصصية المترابطة ولوحة العلاقات وأثرها الحتمي (الجولة 16)
	if CHAPTER_STORY_ARCS.size() != 5 or RECURRING_CHARACTERS.size() != 8:
		passed = false
		print("SMOKE SYS FAIL: expected 5 chapter story arcs and 8 recurring characters")
	m.save_data = SaveScript.default_data()
	m.save_data["completed"] = {"c01": {"won": true, "score": 92, "stars": 3, "ending_id": "full_acquittal"}}
	var arc_win_line: String = m._arc_continuity_line(m.cases[1])
	m.save_data["completed"] = {"c01": {"won": false, "score": 30, "stars": 0, "ending_id": "full_conviction"}}
	var arc_lose_line: String = m._arc_continuity_line(m.cases[1])
	if arc_win_line.is_empty() or arc_lose_line.is_empty() or arc_win_line == arc_lose_line:
		passed = false
		print("SMOKE SYS FAIL: chapter story arc continuity did not vary deterministically by previous outcome")
	if m._relationship_tier(30) != "حليف" or m._relationship_tier(0) != "محايد" or m._relationship_tier(-30) != "خصم":
		passed = false
		print("SMOKE SYS FAIL: relationship tier classification mismatch")
	m.save_data["relationships"] = {"witness_allies": 30, "rival_1": -30, "judge_chief": 30, "client_network": 30}
	m._begin_case_intro(m.cases[0])
	var has_ally_ev: bool = false
	for ev_a in m._current_evidence_list():
		if String(ev_a.get("id", "")) == "e_ally":
			has_ally_ev = true
			break
	if not m.ally_evidence_active or not has_ally_ev or not m.rival_hostile_penalty_active:
		passed = false
		print("SMOKE SYS FAIL: ally evidence or hostile rival penalty did not activate")
	var rel_before_j: int = m._get_relationship_score("judge_chief")
	m._update_relationships_after_verdict("full_acquittal", 1)
	if m._get_relationship_score("judge_chief") <= rel_before_j:
		passed = false
		print("SMOKE SYS FAIL: relationship update after full_acquittal did not increase judge_chief")
	# 17) التحقق من دور وكيل النيابة القابل للعب والفوز بالإدانة وعكس العلاقات (الجولة 17)
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	if m.selected_role != "lawyer":
		passed = false
		print("SMOKE SYS FAIL: default role must remain lawyer")
	m._select_role("prosecutor")
	if not m._is_prosecutor_role():
		passed = false
		print("SMOKE SYS FAIL: _select_role(prosecutor) did not switch role")
	m._start_trial(m.cases[0])
	var p_cards: Array = m._build_closing_cards(m.cases[0])
	var has_convict_card: bool = false
	for pc in p_cards:
		if "إدانة" in String(pc.get("text", "")):
			has_convict_card = true
			break
	if not has_convict_card:
		passed = false
		print("SMOKE SYS FAIL: prosecutor closing cards did not ask for conviction")
	m.exposed_indices = [0]
	m.required_contradictions = 1
	m.credibility = 88
	m.client_trust = 90
	m.momentum_tone_bonus = 10.0
	m.closing_builder_passed = true
	m.courtroom.adjust_jury_lean(10)
	var pend1: Dictionary = m._evaluate_verdict_ending()
	if String(pend1["id"]) != "prosecutor_full_conviction" or not bool(pend1["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: prosecutor full conviction did not count as win: ", pend1)
	m.credibility = 62
	m.client_trust = 50
	m.momentum_tone_bonus = 0.0
	m.closing_builder_passed = false
	m.courtroom.reset_trial_mood()
	var pend2: Dictionary = m._evaluate_verdict_ending()
	if String(pend2["id"]) != "prosecutor_reduced_conviction" or not bool(pend2["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: prosecutor reduced conviction did not count as win: ", pend2)
	m.exposed_indices = []
	m.credibility = 30
	m.client_trust = 20
	var pend3: Dictionary = m._evaluate_verdict_ending()
	if String(pend3["id"]) != "prosecutor_full_acquittal" or bool(pend3["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: prosecutor full acquittal must count as loss: ", pend3)
	var r1_before: int = m._get_relationship_score("rival_1")
	var cl_before: int = m._get_relationship_score("client_network")
	m._update_relationships_after_verdict("prosecutor_full_conviction", 1)
	if m._get_relationship_score("rival_1") <= r1_before or m._get_relationship_score("client_network") >= cl_before:
		passed = false
		print("SMOKE SYS FAIL: prosecutor role did not invert rival/client relationship changes")
	m.selected_role = "lawyer"
	# 18) التحقق من عمق دور وكيل النيابة: لائحة الاتهام، شاهد النيابة، خبير النيابة، ورتبة النيابة (الجولة 18)
	if String(m._prosecutor_rank_info(0)["name"]) != "وكيل نيابة مبتدئ" or String(m._prosecutor_rank_info(3)["name"]) != "وكيل نيابة أول" or String(m._prosecutor_rank_info(8)["name"]) != "رئيس نيابة" or String(m._prosecutor_rank_info(15)["name"]) != "نائب عام مساعد":
		passed = false
		print("SMOKE SYS FAIL: prosecutor ranks progression mismatch")
	m.save_data = SaveScript.default_data()
	m.save_data["prosecutor_wins"] = 8
	m._begin_case_intro(m.cases[0])
	m._select_role("prosecutor")
	m._start_trial(m.cases[0])
	m.credibility = 70
	var cred_before_ind: int = m.credibility
	m._open_indictment_panel()
	if m.state != "indictment" or not m.indictment_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: indictment panel did not open")
	m._resolve_indictment("primary_evidence")
	if not m.indictment_done or m.credibility <= cred_before_ind or m.indictment_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: indictment resolution did not award credibility")
	m.credibility = 70
	var cred_before_pw: int = m.credibility
	var wcred_before_pw: int = m.witness_cred
	m._open_prosecutor_witness_panel()
	if m.state != "prosecutor_witness_choice" or (m.prosecutor_witness_data.get("points", []) as Array).size() != 3:
		passed = false
		print("SMOKE SYS FAIL: prosecutor witness did not produce 3 contradiction points")
	m._resolve_prosecutor_witness("pw_core_clash")
	if not m.prosecutor_witness_done or not m.prosecutor_witness_passed or m.credibility <= cred_before_pw or m.witness_cred >= wcred_before_pw:
		passed = false
		print("SMOKE SYS FAIL: prosecutor witness core clash did not reward credibility or drop defense witness")
	m.credibility = 70
	var cred_before_pe: int = m.credibility
	m._open_prosecutor_expert_panel()
	var exp_spec_ch1: String = String(PROSECUTOR_EXPERTS[1]["specialty"])
	m._resolve_prosecutor_expert(exp_spec_ch1)
	if not m.prosecutor_expert_done or not m.prosecutor_expert_passed or m.credibility <= cred_before_pe:
		passed = false
		print("SMOKE SYS FAIL: prosecutor expert matching specialty did not award credibility")
	m.prosecutor_expert_done = false
	m.credibility = 70
	var cred_before_pe_bad: int = m.credibility
	m._open_prosecutor_expert_panel()
	m._resolve_prosecutor_expert("wrong_specialty")
	if m.prosecutor_expert_passed or m.credibility >= cred_before_pe_bad:
		passed = false
		print("SMOKE SYS FAIL: wrong prosecutor expert specialty did not penalize")
	m.indictment_panel.visible = false
	m.prosecutor_witness_panel.visible = false
	m.prosecutor_expert_panel.visible = false
	m.selected_role = "lawyer"
	# 19) التحقق من مكتب النيابة (10 مهام، لوحة المهام، المسيرة، وسام نيابة بلا هزيمة، وتحضير النيابة — الجولة 19)
	if PROSECUTOR_OFFICE_TASKS.size() != 10:
		passed = false
		print("SMOKE SYS FAIL: expected 10 prosecutor office tasks, got ", PROSECUTOR_OFFICE_TASKS.size())
	var seen_pids: Array = []
	for pt_it in PROSECUTOR_OFFICE_TASKS:
		var pid_s: String = String(pt_it.get("id", ""))
		if pid_s.is_empty() or pid_s in seen_pids:
			passed = false
			print("SMOKE SYS FAIL: duplicate/empty prosecutor task id: ", pid_s)
		seen_pids.append(pid_s)
		var p_ok_cnt: int = 0
		for po in pt_it.get("options", []):
			if bool(po.get("ok", false)):
				p_ok_cnt += 1
		if p_ok_cnt != 1:
			passed = false
			print("SMOKE SYS FAIL: prosecutor task %s must have exactly 1 correct option" % pid_s)
	m.save_data = SaveScript.default_data()
	if not m._is_prosecutor_task_unlocked(PROSECUTOR_OFFICE_TASKS[0], m.save_data) or m._is_prosecutor_task_unlocked(PROSECUTOR_OFFICE_TASKS[9], m.save_data):
		passed = false
		print("SMOKE SYS FAIL: prosecutor task unlock rules invalid")
	var p02: Dictionary = PROSECUTOR_OFFICE_TASKS[1]
	var money_before_p: int = int(m.save_data["money"])
	m._answer_prosecutor_office_task(p02, p02["options"][0])
	if not bool(m.save_data.get("completed_prosecutor_tasks", {}).get("p02", false)) or int(m.save_data["money"]) != money_before_p + int(p02["fee"]) or int(m.save_data.get("prosecutor_prep_cred", 0)) <= 0:
		passed = false
		print("SMOKE SYS FAIL: prosecutor task p02 reward or prep carryover failed")
	m._begin_case_intro(m.cases[0])
	m._select_role("prosecutor")
	m._start_trial(m.cases[0])
	if m.prosecutor_prep_cred_applied <= 0:
		passed = false
		print("SMOKE SYS FAIL: prosecutor prep cred did not carry into trial")
	for _s_i in range(5):
		m._record_prosecutor_career_result(true, "prosecutor_full_conviction")
	if not bool(m.save_data.get("prosecutor_undefeated_medal", false)) or int(m.save_data.get("prosecutor_streak", 0)) != 5 or absf(m._prosecutor_streak_bonus_mult(m.save_data) - 0.50) > 0.01:
		passed = false
		print("SMOKE SYS FAIL: prosecutor undefeated medal or streak bonus failed")
	m._record_prosecutor_career_result(false, "prosecutor_full_acquittal")
	if int(m.save_data.get("prosecutor_losses", 0)) != 1 or int(m.save_data.get("prosecutor_streak", -1)) != 0:
		passed = false
		print("SMOKE SYS FAIL: prosecutor loss record or streak reset failed")
	m.selected_role = "lawyer"
	# 20) التحقق من دور القاضي القابل للعب وإدارة الجلسة وعدالة الحكم (الجولة 20)
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._select_role("judge")
	if not m._is_judge_role():
		passed = false
		print("SMOKE SYS FAIL: _select_role(judge) did not activate judge role")
	m._start_trial(m.cases[0])
	m._open_judge_stage()
	if m.state != "judge_stage" or not m.judge_session_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: judge_session_panel did not open")
	m._resolve_judge_action("sustain")
	m._resolve_judge_action("admit")
	m._resolve_judge_action("question_core")
	if m._expected_judge_verdict() != "acquit" or m.judge_fairness_score < 85:
		passed = false
		print("SMOKE SYS FAIL: fair judge decisions did not reach exemplary fairness or acquit rule")
	m.judge_final_verdict_choice = "acquit"
	var jend1: Dictionary = m._evaluate_verdict_ending()
	if String(jend1["id"]) != "judge_exemplary_ruling" or not bool(jend1["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: fair judge verdict did not yield judge_exemplary_ruling: ", jend1)
	m.judge_final_verdict_choice = "convict"
	var jend2: Dictionary = m._evaluate_verdict_ending()
	if String(jend2["id"]) != "judge_unfair_ruling" or bool(jend2["counts_as_win"]):
		passed = false
		print("SMOKE SYS FAIL: unfair judge verdict must yield judge_unfair_ruling: ", jend2)
	m.judge_evidence_admitted = false
	if m._expected_judge_verdict() != "mistrial":
		passed = false
		print("SMOKE SYS FAIL: excluding core exhibit must set expected judge verdict to mistrial")
	m.judge_session_panel.visible = false
	m.selected_role = "lawyer"
	# 21) التحقق من غرفة المداولة وتقدير العقوبة والمسيرة القضائية ووسام «ميزان العدالة» (الجولة 21)
	if String(m._judge_rank_info(0)["name"]) != "قاضٍ مبتدئ" or String(m._judge_rank_info(3)["name"]) != "قاضٍ أول" or String(m._judge_rank_info(7)["name"]) != "رئيس محكمة" or String(m._judge_rank_info(12)["name"]) != "قاضٍ بالمحكمة العليا":
		passed = false
		print("SMOKE SYS FAIL: judge ranks progression mismatch")
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._select_role("judge")
	m._start_trial(m.cases[0])
	m._open_judge_chambers()
	if m.state != "judge_chambers" or not m.judge_chambers_panel.visible or m._build_judge_chambers_summary().is_empty():
		passed = false
		print("SMOKE SYS FAIL: judge chambers panel or summary failed")
	m._resolve_judge_chambers_verdict("convict")
	if m.state != "judge_sentencing" or not m.judge_sentencing_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: convict in chambers did not open sentencing panel")
	m._resolve_judge_sentencing("lenient")
	if m.judge_sentence_tier != "lenient" or m.judge_sentencing_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: judge sentencing tier did not record lenient")
	for _j_i in range(10):
		m._record_judge_career_result("judge_exemplary_ruling")
	m._record_judge_career_result("judge_fair_ruling")
	m._record_judge_career_result("judge_unfair_ruling")
	if int(m.save_data.get("judge_exemplary_rulings", 0)) != 10 or int(m.save_data.get("judge_fair_only_rulings", 0)) != 1 or int(m.save_data.get("judge_unfair_rulings", 0)) != 1 or not bool(m.save_data.get("scale_of_justice_medal", false)):
		passed = false
		print("SMOKE SYS FAIL: judge career counters or scale_of_justice_medal failed")
	m.judge_chambers_panel.visible = false
	m.judge_sentencing_panel.visible = false
	m.selected_role = "lawyer"
	# 22) التحقق من هيبة المنصة وإنذار القاعة ومراجعة الاستئناف ووسام «قاضٍ لا يُستأنف عليه» (الجولة 22)
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._select_role("judge")
	m._start_trial(m.cases[0])
	var p_start: int = m.judge_prestige
	m._resolve_judge_action("sustain")
	if m.judge_prestige <= p_start:
		passed = false
		print("SMOKE SYS FAIL: sustain did not increase judge_prestige")
	m._start_trial(m.cases[0])
	m._resolve_judge_action("overrule")
	m._resolve_judge_action("exclude")
	if m.judge_prestige >= JUDGE_PRESTIGE_WARN_THRESHOLD or m.judge_prestige_warning_count < 1:
		passed = false
		print("SMOKE SYS FAIL: low judge_prestige did not trigger courtroom warning")
	var ar_bad: Dictionary = m._evaluate_judge_appeal_review()
	if not bool(ar_bad["appealable"]) or (ar_bad["flaws"] as Array).is_empty():
		passed = false
		print("SMOKE SYS FAIL: flawed judge session should be appealable")
	m._start_trial(m.cases[0])
	m._resolve_judge_action("sustain")
	m._resolve_judge_action("admit")
	m._resolve_judge_action("question_core")
	m.judge_final_verdict_choice = "acquit"
	var ar_clean: Dictionary = m._evaluate_judge_appeal_review()
	if bool(ar_clean["appealable"]):
		passed = false
		print("SMOKE SYS FAIL: clean fair judge session should not be appealable")
	m.judge_last_appeal_review = ar_clean
	for _u_i in range(5):
		m._record_judge_career_result("judge_exemplary_ruling")
	if not bool(m.save_data.get("unappealable_judge_medal", false)) or int(m.save_data.get("judge_unappealable_streak", 0)) != 5:
		passed = false
		print("SMOKE SYS FAIL: unappealable_judge_medal did not unlock after 5 clean rulings")
	m.judge_last_appeal_review = ar_bad
	m._record_judge_career_result("judge_fair_ruling")
	if int(m.save_data.get("judge_unappealable_streak", -1)) != 0:
		passed = false
		print("SMOKE SYS FAIL: appealable ruling did not reset judge_unappealable_streak")
	m.judge_appeal_review_panel.visible = false
	m.judge_chambers_panel.visible = false
	m.selected_role = "lawyer"
	# 23) التحقق من توسعة المساعدة القانونية (20←30)، رتب سمعة المكتب، سجل إنجاز المكتب، ووسام «سمعة المكتب الذهبية» (الجولة 23)
	if LEGAL_AID_EXTENDED_TASKS.size() != 10 or m._all_legal_aid_tasks().size() != 40:
		passed = false
		print("SMOKE SYS FAIL: expected 10 extended tasks and 40 total legal aid tasks")
	if String(m._office_rep_rank_info(0)["name"]) != "مكتب ناشئ" or String(m._office_rep_rank_info(5)["name"]) != "مكتب موثوق" or String(m._office_rep_rank_info(12)["name"]) != "مكتب مرجعي" or String(m._office_rep_rank_info(20)["name"]) != "مكتب العدالة":
		passed = false
		print("SMOKE SYS FAIL: OFFICE_REP_RANKS progression mismatch")
	m.save_data = SaveScript.default_data()
	var done_15: Dictionary = {}
	for k_i in range(14):
		done_15[String(m._all_legal_aid_tasks()[k_i]["id"])] = true
	m.save_data["completed_tasks"] = done_15
	var t21_item: Dictionary = LEGAL_AID_EXTENDED_TASKS[0]
	var cl_before_t21: int = m._get_relationship_score("client_network")
	m._answer_legal_aid_task(t21_item, t21_item["options"][0])
	if not bool(m.save_data.get("golden_office_rep_medal", false)) or int(m.save_data.get("office_consultations_done", 0)) < 1 or m._get_relationship_score("client_network") <= cl_before_t21:
		passed = false
		print("SMOKE SYS FAIL: golden_office_rep_medal, consultation counter, or client relationship boost failed")
	var rec_off: Dictionary = m._office_achievement_record(m.save_data)
	if int(rec_off["tasks_done"]) != 15 or int(rec_off["tasks_total"]) != 40:
		passed = false
		print("SMOKE SYS FAIL: _office_achievement_record mismatch: ", rec_off)
	m._begin_case_intro(m.cases[0])
	m._select_role("judge")
	m._start_trial(m.cases[0])
	if m.judge_fairness_score < 30:
		passed = false
		print("SMOKE SYS FAIL: golden_office_rep_medal permanent +5 fairness did not apply")
	m.selected_role = "lawyer"
	# 24) التحقق من «العالم هو القائمة» (المرحلة 1): المكتب التفاعلي بـ 5 أشياء، القائمة/بطاقة العنوان داخل العالم، التلاشي السينمائي، وواجهة المحاكمة المصغّرة (الجولة 24)
	if m.office_scene.get_interactive_objects().size() != 5 or m.office_obj_btns.size() != 5:
		passed = false
		print("SMOKE SYS FAIL: expected 5 interactive office objects and 5 world-label buttons")
	m._show_menu()
	if m.menu_backdrop.visible or not m.courtroom.visible:
		passed = false
		print("SMOKE SYS FAIL: main menu should display live 3D courtroom behind translucent panel")
	m._begin_case_intro(m.cases[0])
	if m.menu_backdrop.visible or not m.office_scene.visible:
		passed = false
		print("SMOKE SYS FAIL: title card should display live 3D office scene behind translucent panel")
	m._show_office()
	m._on_office_object_clicked("tasks_board")
	if not m.office_tasks_board_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: tasks_board object did not open office_tasks_board_screen")
	m._on_office_object_clicked("relationships_board")
	if not m.relationships_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: relationships_board object did not open relationships_screen")
	m._on_office_object_clicked("medals_shelf")
	if not m.judge_career_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: medals_shelf object did not open judge_career_screen")
	m._on_office_object_clicked("case_files")
	if not m.select_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: case_files object did not open select_screen")
	m._show_office()
	m._on_office_object_clicked("desk_phone")
	if not m.transcript_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: desk_phone object did not open transcript_panel")
	m.transcript_panel.visible = false
	m._play_cinematic_fade(0.70)
	if m.fade_alpha < 0.65 or not m.transition_overlay.visible:
		passed = false
		print("SMOKE SYS FAIL: _play_cinematic_fade did not activate transition_overlay")
	m._start_trial(m.cases[0])
	m.trial_hud_pinned = false
	m.trial_hud_reveal_timer = 0.0
	m._apply_trial_hud_visibility()
	if m.trial_hud_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: minimalist trial HUD should auto-hide when timer is 0 and unpinned")
	m.credibility = 62
	m._sync_trial_hud()
	if not m.trial_hud_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: minimalist trial HUD did not auto-reveal when meter changed")
	m._toggle_trial_hud_visibility()
	if not m.trial_hud_pinned or not m.trial_hud_panel.visible:
		passed = false
		print("SMOKE SYS FAIL: _toggle_trial_hud_visibility did not pin trial HUD")
	m._toggle_trial_hud_visibility()
	# 25) التحقق من «العرض داخل العالم + مراسم الحكم» (المرحلة 2 — الجولة 25)
	m._show_world_exhibit("سجل الدخول الإلكتروني", "يُثبت وجود المتهم خارج المبنى ساعة الحادثة")
	var ex_info: Dictionary = m.courtroom.get_active_exhibit_info()
	if not bool(ex_info.get("lit", false)) or not m.exhibit_card_panel.visible or String(ex_info.get("title", "")) != "سجل الدخول الإلكتروني":
		passed = false
		print("SMOKE SYS FAIL: physical 3D exhibit spotlight/rim light or side card failed: ", ex_info)
	m._clear_world_exhibit()
	if m.exhibit_card_panel.visible or bool(m.courtroom.get_active_exhibit_info().get("lit", true)):
		passed = false
		print("SMOKE SYS FAIL: _clear_world_exhibit did not clear exhibit card and lights")
	m._trigger_world_objection_moment("اعتراض!", "اختبار تناقض حاسم", "lawyer", 0.12)
	if not m.objection_world_banner.visible or m.objection_banner_timer <= 0.0 or m.courtroom.shake_timer <= 0.0:
		passed = false
		print("SMOKE SYS FAIL: in-world objection moment did not trigger banner and camera shake")
	m._show_verdict()
	if m.menu_backdrop.visible or not m.courtroom.visible or not m.courtroom.is_verdict_ceremony_active() or not m.courtroom.judge_standing or not m.verdict_screen.visible or m.fade_alpha <= 0.0:
		passed = false
		print("SMOKE SYS FAIL: in-world verdict ceremony did not keep courtroom active with standing judge and fade")
	m.courtroom.reset_verdict_ceremony()
	if m.courtroom.is_verdict_ceremony_active() or m.courtroom.judge_standing:
		passed = false
		print("SMOKE SYS FAIL: reset_verdict_ceremony did not reset ceremony state")
	# 26) التحقق من توسعة المساعدة القانونية (30←40) والرتبة الخامسة «منارة العدالة» عند 30 مهمة (الجولة 26)
	var all_la_40: Array = m._all_legal_aid_tasks()
	if LEGAL_AID_SOCIAL_TASKS.size() != 10 or all_la_40.size() != 40:
		passed = false
		print("SMOKE SYS FAIL: expected 10 social legal aid tasks and 40 total tasks")
	var seen_la_ids: Dictionary = {}
	for la_it in all_la_40:
		seen_la_ids[String(la_it["id"])] = true
	if seen_la_ids.size() != 40:
		passed = false
		print("SMOKE SYS FAIL: duplicate legal aid task IDs detected: ", seen_la_ids.size())
	var rk5: Dictionary = m._office_rep_rank_info(30)
	if OFFICE_REP_RANKS.size() != 5 or String(rk5["name"]) != "منارة العدالة" or absf(float(rk5["fee_bonus_mult"]) - 0.40) > 0.001:
		passed = false
		print("SMOKE SYS FAIL: 5th office rank at 30 tasks mismatch: ", rk5)
	m.save_data = SaveScript.default_data()
	var done_30: Dictionary = {}
	for k30 in range(29):
		done_30[String(all_la_40[k30]["id"])] = true
	m.save_data["completed_tasks"] = done_30
	var t31_item: Dictionary = LEGAL_AID_SOCIAL_TASKS[0]
	m._answer_legal_aid_task(t31_item, t31_item["options"][0])
	var rec_40: Dictionary = m._office_achievement_record(m.save_data)
	if int(rec_40["tasks_done"]) != 30 or int(rec_40["tasks_total"]) != 40 or String(rec_40["rank_name"]) != "منارة العدالة" or not bool(rec_40["golden_medal"]):
		passed = false
		print("SMOKE SYS FAIL: _office_achievement_record at 30/40 mismatch: ", rec_40)
	# 27) التحقق من نظام «كذبة الموكّل» الحتمي: الجدول، كشف التناقض، المواجهة بالدليل الصحيح والخاطئ، وعاقبة التجاهل عند الحكم (الجولة 27)
	if CLIENT_LIES.size() < 10:
		passed = false
		print("SMOKE SYS FAIL: expected at least 10 deterministic entries in CLIENT_LIES")
	var case_map_27: Dictionary = {}
	for c27 in m.cases:
		case_map_27[String(c27["id"])] = c27
	for lie_cid in CLIENT_LIES.keys():
		if not case_map_27.has(lie_cid):
			passed = false
			print("SMOKE SYS FAIL: CLIENT_LIES references missing case ", lie_cid)
		else:
			var req_eid: String = String(CLIENT_LIES[lie_cid]["evidence_id"])
			var found_eid: bool = false
			for ev_c in case_map_27[lie_cid].get("evidence", []):
				if String(ev_c.get("id", "")) == req_eid:
					found_eid = true
					break
			if not found_eid:
				passed = false
				print("SMOKE SYS FAIL: CLIENT_LIES evidence_id missing in case ", lie_cid, ": ", req_eid)
	var c02_ref: Dictionary = case_map_27["c02"]
	m._begin_case_intro(c02_ref)
	m._start_trial(c02_ref)
	m.credibility = 70
	m.client_trust = 70
	var e3_c02: Dictionary = {}
	for ev_it in m._current_evidence_list():
		if String(ev_it.get("id", "")) == "e3":
			e3_c02 = ev_it
			break
	var lie_alert: String = m._check_client_lie_on_evidence(e3_c02)
	if not m.client_lie_detected or not ("هذا يناقض ما قاله موكّلك" in lie_alert):
		passed = false
		print("SMOKE SYS FAIL: client lie not detected when inspecting contradicting evidence")
	# مواجهة بدليل خاطئ
	m.client_lie_selected_ev_id = "e1"
	m._confirm_client_lie_confront()
	if m.client_lie_status != "confronted_wrong" or m.credibility != 64 or m.client_trust != 58:
		passed = false
		print("SMOKE SYS FAIL: wrong confrontation penalty mismatch: ", m.client_lie_status, m.credibility, m.client_trust)
	# إعادة التهيئة ومواجهة بالدليل الصحيح
	m._begin_case_intro(c02_ref)
	m._start_trial(c02_ref)
	m.credibility = 70
	m.client_trust = 70
	m._check_client_lie_on_evidence(e3_c02)
	m.client_lie_selected_ev_id = "e3"
	m._confirm_client_lie_confront()
	var rev_ok_27: String = m._build_post_verdict_review()
	if m.client_lie_status != "confronted_ok" or m.credibility != 78 or m.client_trust != 80 or not ("كذبة الموكّل" in rev_ok_27):
		passed = false
		print("SMOKE SYS FAIL: correct confrontation reward or review log failed: ", m.client_lie_status, m.credibility, m.client_trust)
	# تجاهل الكذبة وعاقبتها الحتمية عند الحكم
	m._begin_case_intro(c02_ref)
	m._start_trial(c02_ref)
	m.credibility = 70
	m._check_client_lie_on_evidence(e3_c02)
	m._confirm_client_lie_ignore()
	if m.client_lie_status != "ignored":
		passed = false
		print("SMOKE SYS FAIL: _confirm_client_lie_ignore did not set ignored status")
	var cred_before_v27: int = m.credibility
	m._show_verdict()
	if m.credibility != cred_before_v27 + CLIENT_LIE_IGNORE_VERDICT_CRED:
		passed = false
		print("SMOKE SYS FAIL: ignored client lie penalty did not apply at verdict: ", m.credibility)
	# 28) التحقق من نظام «عناوين الصحافة» الحتمي: تغطية كل النهايات، اختيار العنوان حسب الفصل، الأثر الحتمي، الأرشيف، والمحضر (الجولة 28)
	for e_id in VERDICT_ENDINGS.keys():
		if not PRESS_HEADLINES.has(e_id):
			passed = false
			print("SMOKE SYS FAIL: PRESS_HEADLINES missing lawyer ending ", e_id)
	for p_id in PROSECUTOR_VERDICT_ENDINGS.keys():
		if not PRESS_HEADLINES.has(p_id):
			passed = false
			print("SMOKE SYS FAIL: PRESS_HEADLINES missing prosecutor ending ", p_id)
	for j_id in JUDGE_VERDICT_ENDINGS.keys():
		if not PRESS_HEADLINES.has(j_id):
			passed = false
			print("SMOKE SYS FAIL: PRESS_HEADLINES missing judge ending ", j_id)
	var h_early: Dictionary = m._build_press_headline_entry("full_acquittal", m.cases[0])
	var h_late: Dictionary = m._build_press_headline_entry("full_acquittal", m.cases[m.cases.size() - 1])
	if String(h_early["headline"]) == String(h_late["headline"]) or String(h_early["paper"]).is_empty():
		passed = false
		print("SMOKE SYS FAIL: chapter-based press headline variation failed")
	m.save_data = SaveScript.default_data()
	m.save_data["rep"] = 50
	m.save_data["public_opinion"] = 50
	var cl_b28: int = m._get_relationship_score("client_network")
	var pe_rec: Dictionary = m._record_press_headline("full_acquittal", m.cases[0])
	if int(m.save_data["rep"]) != 56 or int(m.save_data["public_opinion"]) != 56 or m._get_relationship_score("client_network") != cl_b28 + 4:
		passed = false
		print("SMOKE SYS FAIL: full_acquittal press deterministic impact mismatch")
	var pa_arr: Array = m.save_data.get("press_archive", [])
	if pa_arr.size() != 1 or String((pa_arr[0] as Dictionary)["headline"]) != String(pe_rec["headline"]):
		passed = false
		print("SMOKE SYS FAIL: press_archive did not store headline")
	m._show_press_headline_screen()
	if not m.press_headline_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: press_headline_screen did not open")
	m._show_press_archive()
	if not m.press_archive_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: press_archive_screen did not open")
	var rev_28: String = m._build_post_verdict_review()
	if not ("عناوين الصحافة" in rev_28):
		passed = false
		print("SMOKE SYS FAIL: post-verdict review missing press headline entry")
	# 29) التحقق من «لوحة المنطق» الحتمية عبر كل القضايا الـ 50: الترتيب الصحيح والخاطئ والأثر والمحضر ومكافأة المرافعة (الجولة 29)
	for c50 in m.cases:
		if m._build_logic_board_cards(c50).size() != 5:
			passed = false
			print("SMOKE SYS FAIL: case did not generate 5 logic board cards: ", c50.get("id", ""))
			break
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	m.credibility = 70
	m.logic_board_selected_ids = ["step_2", "step_1", "step_3", "step_4", "step_5"]
	m._submit_logic_board()
	if not m.logic_board_done or m.logic_board_passed or m.credibility != 64 or not ("التسلسل الصحيح" in m.logic_board_note):
		passed = false
		print("SMOKE SYS FAIL: logic board wrong order penalty or explanation failed: ", m.credibility, m.logic_board_note)
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	m.credibility = 70
	var mom_before_lb: float = m.momentum_tone_bonus
	var jury_before_lb: int = int(m.courtroom.get_courtroom_mood().get("jury_lean", 0))
	m.logic_board_selected_ids = ["step_1", "step_2", "step_3", "step_4", "step_5"]
	m._submit_logic_board()
	var jury_after_lb: int = int(m.courtroom.get_courtroom_mood().get("jury_lean", 0))
	var rev_29: String = m._build_post_verdict_review()
	if not m.logic_board_passed or m.credibility != 78 or m.momentum_tone_bonus <= mom_before_lb or jury_after_lb != jury_before_lb + LOGIC_BOARD_OK_JURY or not ("لوحة المنطق" in rev_29):
		passed = false
		print("SMOKE SYS FAIL: logic board correct order rewards or review log failed")
	# 30) التحقق من «القصة تتذكر: الحكم نهائي»: السجل القانوني، التدريب لا يغيّره ولا يولّد صحافة، سجل الأحكام، العواقب السردية، والترحيل (الجولة 30)
	var legacy_sd: Dictionary = SaveScript.default_data()
	legacy_sd["completed"] = {"c01": {"won": false, "score": 30, "stars": 0, "ending_id": "full_conviction"}}
	m._migrate_story_verdicts(legacy_sd)
	var mig_sv: Dictionary = legacy_sd.get("story_verdicts", {}) as Dictionary
	if not mig_sv.has("c01") or bool((mig_sv["c01"] as Dictionary).get("won", true)):
		passed = false
		print("SMOKE SYS FAIL: _migrate_story_verdicts failed to migrate legacy completed entry")
	var c02_lookup: Dictionary = m._find_case_by_id("c02")
	var cons_c02: Dictionary = m._active_story_consequence(c02_lookup, legacy_sd)
	if cons_c02.is_empty() or not bool(cons_c02.get("witness_refused", false)):
		passed = false
		print("SMOKE SYS FAIL: STORY_CONSEQUENCES did not trigger witness_refused on c02 (Ch2) after c01 (Ch1) loss")
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	var warn_first: String = m._verdict_finality_warning_text()
	if not ("هذا الحكم سيُسجَّل نهائياً في قصتك" in warn_first):
		passed = false
		print("SMOKE SYS FAIL: pre-verdict finality warning text missing")
	m.credibility = 20
	m.exposed_indices = []
	m._show_verdict()
	var sv_after_first: Dictionary = (m.save_data.get("story_verdicts", {}) as Dictionary).get("c01", {}) as Dictionary
	var press_cnt_after_first: int = (m.save_data.get("press_archive", []) as Array).size()
	if sv_after_first.is_empty() or bool(sv_after_first.get("won", true)) or press_cnt_after_first != 1:
		passed = false
		print("SMOKE SYS FAIL: first canonical verdict or press entry not recorded")
	# إعادة القضية كتدريب بفوز كامل — لا تغيّر story_verdicts ولا press_archive لكن تحدّث completed للفتح
	m._begin_case_intro(m.cases[0])
	if not m.is_training_replay:
		passed = false
		print("SMOKE SYS FAIL: replaying judged case did not enter training mode")
	m._start_trial(m.cases[0])
	m.credibility = 95
	m.client_trust = 90
	m.exposed_indices = [0]
	m.closing_builder_passed = true
	m._show_verdict()
	var sv_after_train: Dictionary = (m.save_data.get("story_verdicts", {}) as Dictionary).get("c01", {}) as Dictionary
	var press_cnt_after_train: int = (m.save_data.get("press_archive", []) as Array).size()
	var comp_after_train: Dictionary = (m.save_data.get("completed", {}) as Dictionary).get("c01", {}) as Dictionary
	if bool(sv_after_train.get("won", true)) or press_cnt_after_train != 1 or not bool(comp_after_train.get("won", false)):
		passed = false
		print("SMOKE SYS FAIL: training replay violated finality or blocked progression unlock")
	m._show_verdict_record()
	if not m.verdict_record_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: verdict_record_screen did not open")
	# 31) التحقق النهائي من شاشة «فحص الجودة» وعدم وجود أي بند مفتوح متبقٍّ (النسخة الذهبية — الجولة 31)
	var qa_res: Dictionary = m._compute_quality_audit()
	var qa_issues: Array = qa_res.get("open_issues", []) as Array
	if not qa_issues.is_empty() or int(qa_res.get("cases_total", 0)) != 50 or int(qa_res.get("legal_aid_total", 0)) != 40 or int(qa_res.get("prosecutor_tasks_total", 0)) != 10 or int(qa_res.get("office_objects_count", 0)) != 5:
		passed = false
		print("SMOKE SYS FAIL: quality audit reported open issues or mismatched counts: ", qa_res)
	m._show_quality_audit()
	if not m.quality_audit_screen.visible:
		passed = false
		print("SMOKE SYS FAIL: quality_audit_screen did not open")
	# 32) التحقق من إصلاحات 1.4.31: حفظ/تحميل المفاتيح الجديدة، حفظ مكافآت كذبة الموكّل ولوحة المنطق عند دخول الجلسة، حساب نتيجة النيابة والقاضي، امتداد الأقواس لكل الأدوار، زر الصحافة، ونص فضيحة الرشوة والتسوية في التدريب
	var sd_roundtrip: Dictionary = SaveScript.default_data()
	sd_roundtrip["prosecutor_wins"] = 4
	sd_roundtrip["judge_fair_rulings"] = 6
	sd_roundtrip["golden_office_rep_medal"] = true
	sd_roundtrip["relationships"] = {"judge_chief": 30}
	sd_roundtrip["press_archive"] = [{"paper": "جريدة العدالة", "headline": "خبر اختبار"}]
	sd_roundtrip["story_verdicts"] = {"c01": {"won": true, "ending_id": "full_acquittal"}}
	SaveScript.save_data(sd_roundtrip)
	var sd_loaded: Dictionary = SaveScript.load_data()
	if int(sd_loaded.get("prosecutor_wins", 0)) != 4 or int(sd_loaded.get("judge_fair_rulings", 0)) != 6 or not bool(sd_loaded.get("golden_office_rep_medal", false)) or int((sd_loaded.get("relationships", {}) as Dictionary).get("judge_chief", 0)) != 30 or (sd_loaded.get("press_archive", []) as Array).size() != 1 or not (sd_loaded.get("story_verdicts", {}) as Dictionary).has("c01"):
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 SaveScript.load_data dropped post-1.4.0 keys")
	# التحقق من بقاء مكافآت كذبة الموكّل ولوحة المنطق المنجزة قبل دخول الجلسة في _start_trial
	m.save_data = SaveScript.default_data()
	m.selected_role = "lawyer"
	m.selected_diff = "expert"
	m.selected_style = "balanced"
	var c02_fix: Dictionary = m._find_case_by_id("c02")
	m._begin_case_intro(c02_fix)
	m.client_lie_selected_ev_id = String((CLIENT_LIES["c02"] as Dictionary)["evidence_id"])
	m._confirm_client_lie_confront()
	m.logic_board_cards = m._build_logic_board_cards(c02_fix)
	m.logic_board_selected_ids = ["step_1", "step_2", "step_3", "step_4", "step_5"]
	m._submit_logic_board()
	m._start_trial(c02_fix)
	if m.client_trust != 100 + CLIENT_LIE_CONFRONT_OK_TRUST or m.momentum_tone_bonus < LOGIC_BOARD_OK_MOM or m.credibility < 80 + CLIENT_LIE_CONFRONT_OK_CRED + LOGIC_BOARD_OK_CRED:
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 _start_trial wiped pre-trial client_lie or logic_board bonuses")
	m.selected_diff = "medium"
	# التحقق من حساب score_adj للنيابة والقاضي وعدم معاقبتهما بـ -35 (اختيار الدور عبر _select_role بعد _begin_case_intro)
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._select_role("prosecutor")
	m._start_trial(m.cases[0])
	m.credibility = 85
	m.client_trust = 90
	m.exposed_indices = [0]
	m.closing_builder_passed = true
	m._show_verdict()
	if m.last_ending_id != "prosecutor_full_conviction" or m.last_score < 95 or m.last_stars != 3:
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 prosecutor win score_adj/stars mismatch: ", m.last_ending_id, " ", m.last_score, " ", m.last_stars)
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._select_role("judge")
	m._start_trial(m.cases[0])
	m.judge_fairness_score = 90
	m.judge_evidence_admitted = true
	m.judge_final_verdict_choice = m._expected_judge_verdict()
	m._show_verdict()
	if m.last_ending_id != "judge_exemplary_ruling" or m.last_score < 95 or m.last_stars != 3:
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 judge exemplary score_adj/stars mismatch: ", m.last_ending_id, " ", m.last_score, " ", m.last_stars)
	m._select_role("lawyer")
	# التحقق من _arc_continuity_line بعد فوز النيابة أو القاضي في القضية السابقة بالفصل
	var c05_fix: Dictionary = m._find_case_by_id("c05")
	m.save_data = SaveScript.default_data()
	m.save_data["completed"] = {"c01": {"won": true, "ending_id": "prosecutor_full_conviction"}}
	var arc_pros_line: String = m._arc_continuity_line(c05_fix)
	if not (String((CHAPTER_STORY_ARCS[1] as Dictionary)["win_hook"]) in arc_pros_line):
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 _arc_continuity_line fell back to lose_hook for prosecutor win")
	# التحقق من إخفاء verdict_press_btn ومنع التسوية في التدريب واكتمال نص فضيحة الرشوة
	m.save_data = SaveScript.default_data()
	m.save_data["story_verdicts"] = {"c01": {"won": true, "ending_id": "full_acquittal"}}
	m._begin_case_intro(m.cases[0])
	var money_before_train_settle: int = int(m.save_data["money"])
	m._do_settlement()
	if int(m.save_data["money"]) != money_before_train_settle:
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 _do_settlement allowed money gain in training replay")
	m._trigger_bribe_scandal("اختبار فضيحة")
	if not ("−10 رأي عام" in m.verdict_body_label.text) or m.verdict_press_btn.visible:
		passed = false
		print("SMOKE SYS FAIL: v1.4.31 bribe scandal text missing public_opinion penalty or verdict_press_btn visible")
	# 33) التحقق من إصلاحات 1.4.32: تطبيع كل مفاتيح الحفظ الـ 51، منع تسرّب المال والسمعة والانتصارات في التدريب، تطابق دلتا السمعة مع أثر الصحافة، وإخفاء زر الاستئناف لدور القاضي
	var sd_types: Dictionary = SaveScript.default_data()
	sd_types["wins"] = 7
	sd_types["losses"] = 2
	sd_types["win_streak"] = 3
	sd_types["tutorial_enabled"] = false
	sd_types["completed"] = {"c01": {"won": true, "score": 90, "stars": 3}}
	SaveScript.save_data(sd_types)
	var sd_reloaded: Dictionary = SaveScript.load_data()
	if typeof(sd_reloaded["wins"]) != TYPE_INT or int(sd_reloaded["wins"]) != 7 or typeof(sd_reloaded["tutorial_enabled"]) != TYPE_BOOL or bool(sd_reloaded["tutorial_enabled"]) or not (sd_reloaded["completed"] is Dictionary):
		passed = false
		print("SMOKE SYS FAIL: v1.4.32 SaveScript.load_data failed to normalize legacy key types")
	# التحقق من أن إعادة قضية فائزة في وضع التدريب لا تمنح مالاً أو سمعة أو wins مكررة
	m.save_data = SaveScript.default_data()
	m.save_data["wins"] = 1
	m.save_data["completed"] = {"c01": {"won": true, "score": 90, "stars": 3}}
	m.save_data["story_verdicts"] = {"c01": {"won": true, "ending_id": "full_acquittal"}}
	var money_pre_tr: int = int(m.save_data["money"])
	var rep_pre_tr: int = int(m.save_data["rep"])
	var wins_pre_tr: int = int(m.save_data["wins"])
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	m.credibility = 95
	m.client_trust = 95
	m.exposed_indices = [0]
	m.closing_builder_passed = true
	m._show_verdict()
	if m.last_fee_earned != 0 or int(m.save_data["money"]) != money_pre_tr or int(m.save_data["rep"]) != rep_pre_tr or int(m.save_data["wins"]) != wins_pre_tr:
		passed = false
		print("SMOKE SYS FAIL: v1.4.32 training replay leaked money/rep/wins")
	# التحقق من تطابق دلتا السمعة الظاهرة مع الأثر الفعلي الشامل للصحافة في أول حكم
	m.save_data = SaveScript.default_data()
	var rep_start_v: int = int(m.save_data["rep"])
	m._begin_case_intro(m.cases[0])
	m._start_trial(m.cases[0])
	m.credibility = 95
	m.client_trust = 95
	m.exposed_indices = [0]
	m.closing_builder_passed = true
	m._show_verdict()
	var rep_diff_actual: int = int(m.save_data["rep"]) - rep_start_v
	var rep_diff_token: String = "(+%d)" % rep_diff_actual
	if not (rep_diff_token in m.verdict_body_label.text):
		passed = false
		print("SMOKE SYS FAIL: v1.4.32 displayed rep delta does not match actual applied rep delta: expected ", rep_diff_token)
	# التحقق من إخفاء زر الاستئناف لدور القاضي عند صدور حكم جائر
	m.save_data = SaveScript.default_data()
	m._begin_case_intro(m.cases[0])
	m._select_role("judge")
	m._start_trial(m.cases[0])
	m.judge_fairness_score = 30
	m.judge_evidence_admitted = true
	m.judge_final_verdict_choice = "convict"
	m._show_verdict()
	if m.last_ending_id != "judge_unfair_ruling" or m.verdict_appeal_button.visible:
		passed = false
		print("SMOKE SYS FAIL: v1.4.32 verdict_appeal_button remained visible for judge role")
	m._select_role("lawyer")
	print("SMOKE SYSTEMS v1.4.32: %s" % ("PASS" if passed else "FAIL"))
	m.get_tree().quit(0 if passed else 1)


# ---------- خطوات الدخان (بطاقة العنوان → افتتاحية → تحقيق 3 أهداف → محاكمة → حكم) ----------

static func smoke_step(m: Node3D) -> void:
	match m.state:
		"menu": m._show_select()
		"select": m._begin_case_intro(m.cases[0])
		"title_card": m._start_case_opening_scene()
		"case_opening": m._advance_dialogue()
		"inv_hub":
			if not m.obj_inspected_scene:
				m.obj_inspected_scene = true
				m.inv_inspected = [true, true, true]
				m.inv_evidence_found = true
				m._show_inv_hub()
			elif not m.obj_talked_witness:
				m.obj_talked_witness = true
				m._show_inv_hub()
			elif m.obj_reviewed_evidence.size() < 3:
				m.obj_reviewed_evidence = ["e1", "e2", "e3"]
				m._show_inv_hub()
			else:
				if m.smoke_hard:
					m.selected_diff = "hard"
				m._on_start_trial_pressed()
		"dialogue", "testimony", "testimony_resume":
			m._advance_dialogue()
		"cross":
			if m.smoke_lose:
				for q in m.current_case["cross"]:
					if not bool(q.get("correct", false)) and not q in m.asked:
						m._ask_question(q, null)
						return
				m._end_cross()
			elif not m._all_contradictions_exposed():
				for q in m.current_case["cross"]:
					if bool(q.get("correct", false)) and not q in m.asked:
						m._ask_question(q, null)
						return
				m._end_cross()
			else:
				m._end_cross()
		"present_evidence":
			var cidx: int = int(m.pending_question.get("contra_idx", 0))
			var contras: Array = m.current_case.get("contradictions", [m.current_case["contradiction"]])
			var target_eid: String = String(contras[cidx]["evidence_id"])
			for e in m._current_evidence_list():
				if String(e["id"]) == target_eid:
					m._submit_evidence(e)
					return
			m._cancel_present_evidence()
		"interruption_choice":
			m._resolve_interruption_tone("calm" if m.smoke_lose else "firm")
		"confrontation_choice":
			m._resolve_confrontation_choice("minor_tone" if m.smoke_lose else "core_clash")
		"judge_appeal_review":
			m._finish_judge_appeal_review()
		"judge_chambers":
			m._resolve_judge_chambers_verdict("convict" if m.smoke_lose else m._expected_judge_verdict())
		"judge_sentencing":
			m._resolve_judge_sentencing("strict" if m.smoke_lose else "lenient")
		"judge_stage":
			if m.judge_stage_idx == 0:
				m._resolve_judge_action("overrule" if m.smoke_lose else "sustain")
			elif m.judge_stage_idx == 1:
				m._resolve_judge_action("exclude" if m.smoke_lose else "admit")
			elif m.judge_stage_idx == 2:
				m._resolve_judge_action("question_biased" if m.smoke_lose else "question_core")
			else:
				m._resolve_judge_action("convict" if m.smoke_lose else m._expected_judge_verdict())
		"indictment":
			m._resolve_indictment("primary_evidence")
		"prosecutor_witness_choice":
			m._resolve_prosecutor_witness("pw_style" if m.smoke_lose else "pw_core_clash")
		"prosecutor_expert_choice":
			var ch_ex: int = clampi(int(m.current_case.get("chapter", 1)), 1, 5)
			m._resolve_prosecutor_expert("wrong_specialty" if m.smoke_lose else String(PROSECUTOR_EXPERTS[ch_ex]["specialty"]))
		"counter_objection_choice":
			var best_co: String = String(PROSECUTOR_COUNTERS.get(m.counter_objection_ground, PROSECUTOR_COUNTERS["contradiction"])["best_response"])
			var pick_co: String = ("accept_counter" if best_co != "accept_counter" else "rebut_rule") if m.smoke_lose else best_co
			m._resolve_counter_objection(pick_co)
		"closing_builder":
			m.closing_selected_ids = []
			if m.smoke_lose:
				m._toggle_closing_card("conclusion")
				m._toggle_closing_card("premise")
				m._toggle_closing_card("proof")
			else:
				m._toggle_closing_card("premise")
				m._toggle_closing_card("proof")
				m._toggle_closing_card("conclusion")
			m._submit_closing_argument()
		"cross_response", "cross_response_reveal", "interruption_reply":
			m._advance_dialogue()
		"verdict":
			print("SMOKE: verdict win=%s score=%d stars=%d fee=%d rep=%d" % [
				str(m.last_won), m.last_score, m.last_stars, m.last_fee_earned, int(m.save_data["rep"])])
			print("SMOKE PASS")
			m.get_tree().quit(0)


