extends Node3D
## Main — المتحكم الرئيسي للعبة قاعة المحكمة (1.4.22)
## مسار اللعب: القائمة الرئيسية → بطاقات الحلقات → بطاقة العنوان → المشهد الافتتاحي
##           → مركز التحقيق (4 خيارات كبيرة + 3 أهداف تحقيق) → المحاكمة → الحكم.
## لا مؤقتات ولا انتقالات تلقائية؛ كل سطر ينتظر لمسة اللاعب.

const FONT: Font = preload("res://fonts/NotoSansArabic-Regular.ttf")
const CourtroomScript = preload("res://scripts/courtroom.gd")
const CrimeSceneScript = preload("res://scripts/crime_scene.gd")
const OfficeSceneScript = preload("res://scripts/office_scene.gd")
const SoundManagerScript = preload("res://scripts/sound_manager.gd")
const LOGO_TEX: Texture2D = preload("res://icon.png")
const CasesScript = preload("res://scripts/cases.gd")
const SaveScript = preload("res://scripts/save_manager.gd")
const EvidenceInspectorScript = preload("res://scripts/evidence_inspector.gd")

const GameData = preload("res://scripts/game_data.gd")
const SmokeTestsScript = preload("res://scripts/smoke_tests.gd")
const UiBuilderScript = preload("res://scripts/ui_builder.gd")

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

var courtroom: Node3D
var crime_scene: Node3D
var office_scene: Node3D
var sfx: Node
var save_data: Dictionary = {}
var cases: Array = []
var current_case: Dictionary = {}
var current_case_num_in_ch: int = 1
var selected_chapter: int = 1
var selected_diff: String = "medium"
var selected_style: String = "balanced"
var selected_role: String = "lawyer"
var state: String = "menu"

# أهداف التحقيق داخل القضية (لا تبدأ المحاكمة قبل إكمالها!)
var obj_inspected_scene: bool = false
var obj_talked_witness: bool = false
var obj_reviewed_evidence: Array = []

# حالة المحاكمة
var credibility: int = 100
var witness_cred: int = 100
var client_trust: int = 100
var exposed_indices: Array = []
var required_contradictions: int = 1
var asked: Array = []
var hints_left: int = 1
var pending_question: Dictionary = {}
var chain_selected_ids: Array = []
var objection_linking_mode: bool = false
var challenged_statement_text: String = ""
var pending_reveal_text: String = ""
var testimony_idx: int = 0
var objection_hit_this_trial: bool = false
var chain_solved_this_trial: bool = false
var appeal_used: bool = false
var is_appeal_run: bool = false
var inv_inspected: Array = [false, false, false]
var inv_evidence_found: bool = false
var inv_bonus_claimed: bool = false
var major_fee_paid: bool = false
var surprise_triggered: bool = false
var connected_bonus_active: bool = false
var witness_bribe_count: int = 0
var witness_bribed: bool = false
var archive_bribed: bool = false
var bribe_scandal_triggered: bool = false
var selected_tone: String = "calm"
var momentum_tone_bonus: float = 0.0
var opening_interject_used: bool = false
var closing_interject_used: bool = false
var prosecutor_interrupted_trial: bool = false
var judge_interrupted_closing: bool = false
var interruption_count: int = 0
var interruption_success_count: int = 0
var synergy_hits_count: int = 0
var tone_usage_counts: Dictionary = {"calm": 0, "firm": 0, "dramatic": 0}
var active_interruption: Dictionary = {}
var interruption_resume_cb: Callable = Callable()
var interruption_resume_state: String = ""
var current_dialogue_phase: String = ""
var closing_cards: Array = []
var closing_selected_ids: Array = []
var closing_builder_done: bool = false
var closing_builder_passed: bool = false
var closing_builder_tone_used: String = ""
var second_witness_summoned: bool = false
var confrontation_done: bool = false
var confrontation_passed: bool = false
var confrontation_tone_used: String = ""
var confrontation_points: Array = []
var suppressed_evidence_ids: Array = []
var suppress_attempted: bool = false
var suppress_succeeded: bool = false
var suppress_target_ev: Dictionary = {}
var suppress_target_name: String = ""
var suppress_ground_used: String = ""
var suppress_cred_mod: int = 0
var suppress_momentum_mod: float = 0.0
var suppress_ruling_text: String = ""
var procedural_objections_attempted: int = 0
var procedural_objections_sustained: int = 0
var procedural_objection_lines: Array = []
var objection_grounds_sustained: Array = []
var counter_objections_total: int = 0
var counter_objections_won: int = 0
var counter_objection_ground: String = ""
var counter_objection_resume_state: String = ""
var counter_objection_triggered_lines: Array = []
var office_prep_momentum_applied: float = 0.0
var office_prep_trust_applied: int = 0
var office_prep_task_title: String = ""
var active_arc_continuity_text: String = ""
var ally_evidence_active: bool = false
var rival_hostile_penalty_active: bool = false
var last_relationship_summary: String = ""
var indictment_done: bool = false
var indictment_pillar: String = ""
var prosecutor_witness_done: bool = false
var prosecutor_witness_passed: bool = false
var prosecutor_witness_data: Dictionary = {}
var prosecutor_expert_done: bool = false
var prosecutor_expert_passed: bool = false
var prosecutor_prep_cred_applied: int = 0
var prosecutor_prep_mom_applied: float = 0.0
var prosecutor_prep_task_title: String = ""
var judge_stage_idx: int = 0
var judge_fairness_score: int = 25
var judge_objection_sustained: bool = false
var judge_evidence_admitted: bool = true
var judge_question_neutral: bool = false
var judge_final_verdict_choice: String = ""
var judge_decisions_log: Array = []
var judge_sentence_tier: String = ""
var judge_prestige: int = 60
var judge_prestige_warning_count: int = 0
var judge_prestige_warning_text: String = ""
var judge_question_biased: bool = false
var judge_last_appeal_review: Dictionary = {}

# الحوار والكتابة التدريجية (بلا أي تقدم تلقائي)
var dialogue_lines: Array = []
var dialogue_idx: int = 0
var dialogue_next: Callable = Callable()
var typing: bool = false
var type_total: float = 1.0
var type_elapsed: float = 0.0
var last_score: int = 0
var last_won: bool = false
var last_stars: int = 0
var last_fee_earned: int = 0
var last_ending_id: String = "full_conviction"
var last_ending_data: Dictionary = {}

# الواجهة
var canvas: CanvasLayer
var ui_root: Control
var menu_backdrop: ColorRect
var transition_overlay: ColorRect
var fade_alpha: float = 0.0
const FADE_SPEED := 2.4
var trial_hud_pinned: bool = false
var trial_hud_reveal_timer: float = 0.0
var last_hud_signature: String = ""
var hud_toggle_btn: Button
var office_world_objects_box: HFlowContainer
var office_obj_btns: Dictionary = {}
var client_lie_detected: bool = false
var client_lie_status: String = "none"
var client_lie_note: String = ""
var client_lie_selected_ev_id: String = ""
var client_lie_panel: Control
var client_lie_info_label: Label
var client_lie_ev_box: VBoxContainer
var client_lie_feedback_label: Label
var client_lie_confirm_btn: Button
var client_lie_ignore_btn: Button
var inv_hub_client_lie_btn: Button
var dlg_client_lie_btn: Button
var last_press_entry: Dictionary = {}
var press_headline_screen: Control
var press_paper_label: Label
var press_date_label: Label
var press_title_label: Label
var press_impact_label: Label
var press_archive_screen: Control
var press_archive_summary_label: Label
var press_archive_list: VBoxContainer
var office_press_archive_btn: Button
var verdict_press_btn: Button
var logic_board_done: bool = false
var logic_board_passed: bool = false
var logic_board_cards: Array = []
var logic_board_selected_ids: Array = []
var logic_board_note: String = ""
var logic_board_panel: Control
var logic_board_info_label: Label
var logic_board_cards_box: VBoxContainer
var logic_board_feedback_label: Label
var logic_board_submit_btn: Button
var logic_board_reset_btn: Button
var inv_hub_logic_btn: Button
var dlg_logic_btn: Button
var is_training_replay: bool = false
var active_story_consequence: Dictionary = {}
var verdict_record_screen: Control
var verdict_record_summary_label: Label
var verdict_record_list: VBoxContainer
var office_verdict_record_btn: Button
var closing_finality_warning_label: Label
var quality_audit_screen: Control
var quality_audit_summary_label: Label
var quality_audit_list: VBoxContainer
var office_quality_btn: Button
var exhibit_card_panel: PanelContainer
var exhibit_card_title_label: Label
var exhibit_card_desc_label: Label
var objection_world_banner: PanelContainer
var objection_world_label: Label
var objection_world_sub_label: Label
var objection_banner_timer: float = 0.0
var top_bar: PanelContainer
var top_case_label: Label
var top_money_label: Label
var top_rep_label: Label
var top_cred_label: Label
var defense_momentum: float = 50.0
var trial_hud_panel: PanelContainer
var momentum_label: Label
var momentum_bar: ProgressBar
var parties_list_label: Label
var full_screens: Array = []

var menu_screen: Control
var menu_play_btn: Button
var menu_stats_label: Label

var settings_screen: Control
var settings_tut_btn: Button
var settings_mute_btn: Button

var office_screen: Control
var office_info_label: Label
var office_upgrade_btn: Button
var junior_btn: Button
var junior_auto_btn: Button
var consultant_btn: Button
var office_task_btn: Button
var office_tasks_board_btn: Button
var office_feedback_label: Label
var office_tasks_board_screen: Control
var office_tasks_summary_label: Label
var office_tasks_board_list: VBoxContainer
var office_rel_btn: Button
var relationships_screen: Control
var relationships_arc_label: Label
var relationships_list: VBoxContainer
var office_pros_btn: Button
var prosecutor_office_screen: Control
var pros_office_info_label: Label
var pros_office_career_label: Label
var pros_office_feedback_label: Label
var pros_office_next_task_btn: Button
var pros_office_board_btn: Button
var prosecutor_tasks_board_screen: Control
var pros_board_summary_label: Label
var pros_board_list: VBoxContainer
var prosecutor_task_screen: Control
var pros_task_title_label: Label
var pros_task_question_label: Label
var pros_task_options_box: VBoxContainer
var pros_task_feedback_label: Label
var office_ach_summary_label: Label
var office_ach_list: VBoxContainer
var office_prec_summary_label: Label
var office_prec_list: VBoxContainer

var task_screen: Control
var task_title_label: Label
var task_question_label: Label
var task_options_box: VBoxContainer
var task_feedback_label: Label

var select_screen: Control
var chapter_tabs_box: HFlowContainer
var chapter_info_label: Label
var select_list: VBoxContainer

# بداية القضية البطيئة: بطاقة العنوان + مركز التحقيق (4 خيارات كبيرة)
var title_card_screen: Control
var tc_chapter_label: Label
var tc_title_label: Label
var tc_desc_label: Label
var tc_role_desc_label: Label
var tc_role_lawyer_btn: Button
var tc_role_prosecutor_btn: Button
var tc_role_judge_btn: Button

var inv_hub_screen: Control
var inv_hub_title_label: Label
var inv_hub_obj_label: Label
var inv_hub_tut_label: Label
var inv_hub_trial_btn: Button

var talk_screen: Control
var talk_list: VBoxContainer
var talk_detail_label: Label

var evidence_hub_screen: Control
var ev_hub_list: VBoxContainer
var ev_hub_detail_label: Label
var ev_hub_diff_desc: Label
var ev_hub_diff_btns: Dictionary = {}
var ev_hub_style_btns: Dictionary = {}
var ev_hub_bribe_w_btn: Button
var ev_hub_bribe_a_btn: Button
var ev_hub_settle_btn: Button

var investigate_panel: PanelContainer
var inv_clue_label: Label
var inv_status_label: Label
var inv_spot_buttons: Array = []

var verdict_screen: Control
var verdict_title_label: Label
var verdict_body_label: Label
var verdict_review_label: Label
var verdict_appeal_button: Button
var verdict_next_button: Button

var dialogue_panel: PanelContainer
var speaker_label: Label
var dlg_label: Label
var dlg_hint_label: Label
var objection_btn: Button
var press_btn: Button
var tone_btn: Button
var interject_btn: Button
var transcript_entries: Array = []
var transcript_panel: Control
var transcript_text_label: Label

var choices_panel: Control
var choices_box: VBoxContainer

var present_panel: Control
var present_title_label: Label
var present_box: VBoxContainer

var evidence_panel: Control
var evidence_text_label: Label
var evidence_list_box: VBoxContainer
var evidence_inspector: Control

var confirm_panel: Control
var confirm_label: Label
var confirm_ok_cb: Callable = Callable()
var objection_panel: Control
var objection_quote_label: Label
var objection_rules_label: Label
var objection_tone_btn: Button
var objection_box: VBoxContainer
var interruption_panel: Control
var interruption_title_label: Label
var interruption_quote_label: Label
var interruption_status_label: Label
var interruption_box: VBoxContainer
var closing_builder_panel: Control
var closing_builder_title_label: Label
var closing_builder_rules_label: Label
var closing_builder_preview_label: Label
var closing_builder_cards_box: VBoxContainer
var closing_builder_tone_btn: Button
var closing_builder_submit_btn: Button
var confrontation_panel: Control
var confrontation_title_label: Label
var confrontation_rules_label: Label
var confrontation_pair_grid: GridContainer
var confrontation_w1_label: Label
var confrontation_w2_label: Label
var confrontation_tone_btn: Button
var confrontation_box: VBoxContainer
var suppress_panel: Control
var suppress_title_label: Label
var suppress_rules_label: Label
var suppress_target_label: Label
var suppress_box: VBoxContainer
var counter_objection_panel: Control
var counter_objection_title_label: Label
var counter_objection_quote_label: Label
var counter_objection_rules_label: Label
var counter_objection_tone_btn: Button
var counter_objection_box: VBoxContainer
var indictment_panel: Control
var indictment_title_label: Label
var indictment_body_label: Label
var indictment_box: VBoxContainer
var prosecutor_witness_panel: Control
var prosecutor_witness_title_label: Label
var prosecutor_witness_body_label: Label
var prosecutor_witness_box: VBoxContainer
var prosecutor_expert_panel: Control
var prosecutor_expert_title_label: Label
var prosecutor_expert_body_label: Label
var prosecutor_expert_box: VBoxContainer
var judge_session_panel: Control
var judge_session_title_label: Label
var judge_session_body_label: Label
var judge_session_box: VBoxContainer
var judge_chambers_panel: Control
var judge_chambers_title_label: Label
var judge_chambers_body_label: Label
var judge_chambers_box: VBoxContainer
var judge_sentencing_panel: Control
var judge_sentencing_title_label: Label
var judge_sentencing_body_label: Label
var judge_sentencing_box: VBoxContainer
var office_judge_btn: Button
var judge_career_screen: Control
var judge_career_info_label: Label
var judge_career_stats_label: Label
var judge_appeal_review_panel: Control
var judge_appeal_review_title_label: Label
var judge_appeal_review_body_label: Label
var judge_appeal_review_btn: Button

# أوضاع الاختبار
var smoke_mode: bool = false
var smoke_lose: bool = false
var smoke_hard: bool = false
var smoke_timer: float = 0.0


func _ready() -> void:
	courtroom = CourtroomScript.new()
	add_child(courtroom)
	crime_scene = CrimeSceneScript.new()
	add_child(crime_scene)
	crime_scene.spot_clicked.connect(_inspect_hotspot)
	office_scene = OfficeSceneScript.new()
	add_child(office_scene)
	office_scene.object_clicked.connect(_on_office_object_clicked)
	sfx = SoundManagerScript.new()
	add_child(sfx)
	cases = CasesScript.all()
	save_data = SaveScript.load_data()
	_migrate_story_verdicts(save_data)
	sfx.set_muted(bool(save_data.get("sound_muted", false)))
	_build_ui()
	get_viewport().size_changed.connect(_on_viewport_resized)
	_apply_responsive_layout()
	_show_menu()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if "--smoke-cases" in args:
		call_deferred("_run_case_validation")
	elif "--smoke-systems" in args:
		call_deferred("_run_systems_smoke")
	elif "--smoke-touch" in args:
		call_deferred("_run_touch_smoke")
	elif "--smoke-characters" in args:
		call_deferred("_run_characters_smoke")
	elif "--smoke-audio" in args:
		call_deferred("_run_audio_smoke")
	elif ("--autostart" in args and "--smoke" in args) or "--smoke-hard" in args or "--smoke-lose" in args:
		smoke_mode = true
		smoke_lose = "--smoke-lose" in args
		smoke_hard = "--smoke-hard" in args
		if smoke_hard:
			selected_diff = "hard"
		print("SMOKE: autostart enabled, case c01 (lose=%s hard=%s)" % [str(smoke_lose), str(smoke_hard)])


func _process(delta: float) -> void:
	if typing:
		type_elapsed += delta
		var r: float = clampf(type_elapsed / type_total, 0.0, 1.0)
		dlg_label.visible_ratio = r
		if r >= 1.0:
			typing = false
	if fade_alpha > 0.0 and transition_overlay != null:
		fade_alpha = maxf(0.0, fade_alpha - delta * FADE_SPEED)
		transition_overlay.color = Color(0.03, 0.05, 0.09, fade_alpha)
		transition_overlay.visible = fade_alpha > 0.005
	if trial_hud_reveal_timer > 0.0:
		trial_hud_reveal_timer = maxf(0.0, trial_hud_reveal_timer - delta)
		if trial_hud_reveal_timer <= 0.0 and not trial_hud_pinned:
			_apply_trial_hud_visibility()
	if objection_banner_timer > 0.0 and objection_world_banner != null:
		objection_banner_timer = maxf(0.0, objection_banner_timer - delta)
		var ob_alpha: float = clampf(objection_banner_timer / 0.45, 0.0, 1.0)
		objection_world_banner.modulate = Color(1.0, 1.0, 1.0, ob_alpha)
		if objection_banner_timer <= 0.0:
			objection_world_banner.visible = false
	if smoke_mode:
		smoke_timer += delta
		if smoke_timer >= 0.14:
			smoke_timer = 0.0
			_smoke_step()


# ---------- اختبارات الدخان (مفصولة في scripts/smoke_tests.gd) ----------

func _run_touch_smoke() -> void:
	SmokeTestsScript.run_touch_smoke(self)


func _run_characters_smoke() -> void:
	SmokeTestsScript.run_characters_smoke(self)


func _run_audio_smoke() -> void:
	SmokeTestsScript.run_audio_smoke(self)


func _run_case_validation() -> void:
	SmokeTestsScript.run_case_validation(self)


func _run_systems_smoke() -> void:
	SmokeTestsScript.run_systems_smoke(self)


func _smoke_step() -> void:
	SmokeTestsScript.smoke_step(self)


# ---------- أدوات بناء الواجهة (أزرار ضخمة >= 72px، خطوط عناوين >= 64، نصوص >= 28) ----------

func _label(text: String, size: int = 28, color: Color = COL_TEXT, wrap: bool = true) -> Label:
	return UiBuilderScript.label(text, size, color, wrap)


func _btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	return UiBuilderScript.btn_style(bg, border)


func _button(text: String, min_h: int = 76, tone: String = "normal", min_w: int = 76) -> Button:
	return UiBuilderScript.button(self, text, min_h, tone, min_w)


func _panel_style(bg: Color = COL_PANEL, border: Color = COL_GOLD_BORDER) -> StyleBoxFlat:
	return UiBuilderScript.panel_style(bg, border)


func _make_full_screen(root: Control, top_margin: int = 68) -> Control:
	return UiBuilderScript.make_full_screen(self, root, top_margin)


func _box_of(screen_wrap: Control) -> VBoxContainer:
	return UiBuilderScript.box_of(screen_wrap)


func _build_ui() -> void:
	UiBuilderScript.build_ui(self)


func _on_viewport_resized() -> void:
	_apply_responsive_layout()


func _apply_responsive_layout() -> void:
	if ui_root == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var is_p: bool = vp_size.y > vp_size.x

	# 1) الشريط العلوي المتجاوب
	if top_bar != null:
		top_bar.offset_bottom = 98 if is_p else 60
		var top_flow := top_bar.get_node_or_null("TopFlow") as HFlowContainer
		if top_flow != null:
			top_flow.add_theme_constant_override("h_separation", 14 if is_p else 26)
	for lbl in [top_case_label, top_money_label, top_rep_label, top_cred_label]:
		if lbl != null:
			lbl.add_theme_font_size_override("font_size", 22 if is_p else 26)

	# 2) هوامش الشاشات الكاملة في الوضعين الطولي والعرضي
	var side_margin: int = 14 if is_p else 48
	for sc_var in full_screens:
		var sc := sc_var as MarginContainer
		if sc == null:
			continue
		var base_top: int = int(sc.get_meta("base_top_margin", 68))
		var resolved_top: int = (104 if is_p else base_top) if base_top >= 60 else (20 if is_p else base_top)
		sc.add_theme_constant_override("margin_left", side_margin)
		sc.add_theme_constant_override("margin_right", side_margin)
		sc.add_theme_constant_override("margin_top", resolved_top)

	# 3) بطاقة أطراف الجلسة ومؤشر زخم الدفاع
	if trial_hud_panel != null:
		if is_p:
			trial_hud_panel.offset_left = 14
			trial_hud_panel.offset_top = 104
			trial_hud_panel.offset_right = vp_size.x - 14.0
			trial_hud_panel.offset_bottom = 315
		else:
			trial_hud_panel.offset_left = 16
			trial_hud_panel.offset_top = 68
			trial_hud_panel.offset_right = 385
			trial_hud_panel.offset_bottom = 355

	if exhibit_card_panel != null:
		if is_p:
			exhibit_card_panel.anchor_left = 0.0
			exhibit_card_panel.anchor_right = 1.0
			exhibit_card_panel.offset_left = 14
			exhibit_card_panel.offset_right = -14
			exhibit_card_panel.offset_top = 324
			exhibit_card_panel.offset_bottom = 472
		else:
			exhibit_card_panel.anchor_left = 1.0
			exhibit_card_panel.anchor_right = 1.0
			exhibit_card_panel.offset_left = -395
			exhibit_card_panel.offset_right = -16
			exhibit_card_panel.offset_top = 68
			exhibit_card_panel.offset_bottom = 248

	# 4) لوحات الحوار والفحص والاستجواب السفلية
	var bottom_h: float = -362.0 if is_p else -290.0
	if investigate_panel != null:
		investigate_panel.offset_top = bottom_h
		investigate_panel.offset_left = 12 if is_p else 16
		investigate_panel.offset_right = -12 if is_p else -16
	if dialogue_panel != null:
		dialogue_panel.offset_top = bottom_h
		dialogue_panel.offset_left = 12 if is_p else 16
		dialogue_panel.offset_right = -12 if is_p else -16
	if dlg_label != null:
		dlg_label.custom_minimum_size = Vector2(0, 88 if is_p else 100)
	if choices_panel != null:
		choices_panel.offset_bottom = -370 if is_p else -296
	if confrontation_pair_grid != null:
		confrontation_pair_grid.columns = 1 if is_p else 2

	# 5) شاشة معاينة الأدلة والمشاهد ثلاثية الأبعاد
	if evidence_inspector != null and evidence_inspector.has_method("apply_responsive_layout"):
		evidence_inspector.apply_responsive_layout(is_p, 104 if is_p else 66)
	if courtroom != null and courtroom.has_method("set_portrait_mode"):
		courtroom.set_portrait_mode(is_p)
	if crime_scene != null and crime_scene.has_method("set_portrait_mode"):
		crime_scene.set_portrait_mode(is_p)
	if office_scene != null and office_scene.has_method("set_portrait_mode"):
		office_scene.set_portrait_mode(is_p)


func _show_confirm(msg: String, cb: Callable) -> void:
	confirm_label.text = msg
	confirm_ok_cb = cb
	confirm_panel.visible = true


func _hide_all_screens() -> void:
	for sc in [menu_screen, settings_screen, office_screen, task_screen, office_tasks_board_screen, relationships_screen, prosecutor_office_screen, prosecutor_tasks_board_screen, prosecutor_task_screen, judge_career_screen, press_archive_screen, verdict_record_screen, quality_audit_screen, press_headline_screen, select_screen, title_card_screen, inv_hub_screen, talk_screen, evidence_hub_screen, investigate_panel, verdict_screen, choices_panel, present_panel, evidence_panel, transcript_panel, client_lie_panel, logic_board_panel, objection_panel, interruption_panel, closing_builder_panel, confrontation_panel, suppress_panel, counter_objection_panel, indictment_panel, prosecutor_witness_panel, prosecutor_expert_panel, judge_session_panel, judge_chambers_panel, judge_sentencing_panel, judge_appeal_review_panel, dialogue_panel, confirm_panel, evidence_inspector]:
		if sc != null:
			sc.visible = false
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	if tone_btn != null:
		tone_btn.visible = false
	if interject_btn != null:
		interject_btn.visible = false
	if hud_toggle_btn != null:
		hud_toggle_btn.visible = false
	if dlg_client_lie_btn != null:
		dlg_client_lie_btn.visible = false
	if dlg_logic_btn != null:
		dlg_logic_btn.visible = false
	if exhibit_card_panel != null:
		exhibit_card_panel.visible = false
	if objection_world_banner != null:
		objection_world_banner.visible = false
		objection_banner_timer = 0.0


func _on_dialogue_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_advance_dialogue()


func _current_evidence_list() -> Array:
	var list: Array = []
	for e in current_case.get("evidence", []):
		if not (String(e.get("id", "")) in suppressed_evidence_ids):
			list.append(e)
	if inv_evidence_found and not current_case.get("investigation_evidence", {}).is_empty():
		var ie: Dictionary = current_case["investigation_evidence"]
		if not (String(ie.get("id", "")) in suppressed_evidence_ids):
			list.append(ie)
	if archive_bribed and not current_case.get("archive_secret_evidence", {}).is_empty():
		var ae: Dictionary = current_case["archive_secret_evidence"]
		if not (String(ae.get("id", "")) in suppressed_evidence_ids):
			list.append(ae)
	if is_appeal_run and not current_case.get("appeal_evidence", {}).is_empty():
		var ape: Dictionary = current_case["appeal_evidence"]
		if not (String(ape.get("id", "")) in suppressed_evidence_ids):
			list.append(ape)
	if ally_evidence_active and not ("e_ally" in suppressed_evidence_ids):
		list.append({
			"id": "e_ally",
			"name": "مذكرة الشاهد الحليف (دليل علاقات)",
			"desc": "توثيق إضافي قدّمته دائرة الشهود المتعاونين (علاقة حليف) يؤيد موقف الدفاع ويكشف التناقض.",
		})
	return list


func _open_evidence_preview(ev: Dictionary, allow_submit: bool = false) -> void:
	if sfx != null:
		sfx.play("paper", -6.0)
	var eid: String = String(ev.get("id", ""))
	if not eid.is_empty() and not eid in obj_reviewed_evidence:
		obj_reviewed_evidence.append(eid)
	var lie_msg: String = _check_client_lie_on_evidence(ev)
	if not lie_msg.is_empty() and ev_hub_detail_label != null:
		ev_hub_detail_label.text = "%s:\n%s\n\n%s" % [String(ev.get("name", "")), String(ev.get("desc", "")), lie_msg]
	if courtroom != null and courtroom.visible:
		courtroom.show_exhibit_prop(String(ev.get("name", "")), String(ev.get("desc", "")))
	if evidence_inspector != null:
		evidence_inspector.open_evidence(ev, current_case, allow_submit)


func _on_evidence_inspector_closed() -> void:
	if state == "ev_hub":
		_show_evidence_hub()
	elif state == "present_evidence":
		present_panel.visible = true


func _toggle_evidence_panel() -> void:
	if sfx != null:
		sfx.play("paper", -8.0)
	if evidence_panel.visible:
		evidence_panel.visible = false
		return
	if evidence_list_box != null:
		for child in evidence_list_box.get_children():
			child.queue_free()
	var lines: Array = []
	for e in _current_evidence_list():
		var lie_tag_ev: String = ""
		if _is_client_lie_evidence(String(e.get("id", ""))):
			_check_client_lie_on_evidence(e)
			lie_tag_ev = "  [⚠ هذا يناقض ما قاله موكّلك]"
		lines.append("• %s: %s%s" % [String(e.get("name", "")), String(e.get("desc", "")), lie_tag_ev])
		if evidence_list_box != null:
			var eb := _button("معاينة 3D: %s" % String(e.get("name", "")), 74)
			eb.pressed.connect(func() -> void:
				evidence_panel.visible = false
				_open_evidence_preview(e, false))
			evidence_list_box.add_child(eb)
	evidence_text_label.text = "\n".join(lines)
	evidence_panel.visible = true


func _current_case_has_client_lie() -> bool:
	return CLIENT_LIES.has(String(current_case.get("id", "")))


func _current_client_lie() -> Dictionary:
	var cid: String = String(current_case.get("id", ""))
	if CLIENT_LIES.has(cid):
		return CLIENT_LIES[cid] as Dictionary
	return {}


func _is_client_lie_evidence(eid: String) -> bool:
	var lie: Dictionary = _current_client_lie()
	return (not lie.is_empty()) and String(lie.get("evidence_id", "")) == eid


func _check_client_lie_on_evidence(ev: Dictionary) -> String:
	var lie: Dictionary = _current_client_lie()
	if lie.is_empty():
		return ""
	if String(ev.get("id", "")) != String(lie.get("evidence_id", "")):
		return ""
	if not client_lie_detected:
		client_lie_detected = true
		if client_lie_status == "none":
			client_lie_status = "detected"
		client_lie_note = "هذا يناقض ما قاله موكّلك: %s" % String(lie["contradiction_ar"])
		transcript_entries.append("[كشف تناقض في أقوال الموكّل — الدليل «%s»: %s]" % [String(ev.get("name", "")), String(lie["contradiction_ar"])])
	return "⚠ هذا يناقض ما قاله موكّلك: " + String(lie["contradiction_ar"])


func _open_client_lie_panel() -> void:
	if client_lie_panel == null:
		return
	if sfx != null:
		sfx.play("paper", -8.0)
	for child in client_lie_ev_box.get_children():
		child.queue_free()
	var lie: Dictionary = _current_client_lie()
	if lie.is_empty():
		client_lie_info_label.text = "أقوال الموكّل (%s) متسقة مع أوراق القضية الحالية — لا توجد كذبة مسجّلة في هذه القضية." % String(current_case.get("client", "الموكّل"))
		client_lie_feedback_label.text = ""
		client_lie_confirm_btn.visible = false
		client_lie_ignore_btn.visible = false
		client_lie_panel.visible = true
		return
	var status_txt: String = "لم يُفحص الدليل المناقض بعد"
	if client_lie_status == "detected":
		status_txt = "⚠ هذا يناقض ما قاله موكّلك: " + String(lie["contradiction_ar"])
	elif client_lie_status == "confronted_ok":
		status_txt = "تمت المواجهة بالدليل الصحيح واعترف الموكّل (+%d مصداقية، +%d ثقة)." % [CLIENT_LIE_CONFRONT_OK_CRED, CLIENT_LIE_CONFRONT_OK_TRUST]
	elif client_lie_status == "confronted_wrong":
		status_txt = "واجهت الموكّل بدليل خاطئ (%d مصداقية، %d ثقة)." % [CLIENT_LIE_CONFRONT_BAD_CRED, CLIENT_LIE_CONFRONT_BAD_TRUST]
	elif client_lie_status == "ignored":
		status_txt = "اخترت تجاهل الكذبة (عاقبة حتمية عند الحكم: %d مصداقية)." % CLIENT_LIE_IGNORE_VERDICT_CRED
	client_lie_info_label.text = "قول الموكّل: «%s»\nالحالة: %s\n\nقواعد القرار الظاهرة قبل التأكيد:\n• مواجهة بالدليل الصحيح: +%d مصداقية و+%d ثقة موكّل بعد اعترافه.\n• مواجهة بدليل خاطئ: %d مصداقية و%d ثقة موكّل.\n• تجاهل الكذبة: %d مصداقية حتمية عند الحكم إذا انكشفت الكذبة دون مواجهة." % [
		String(lie["claim_ar"]), status_txt,
		CLIENT_LIE_CONFRONT_OK_CRED, CLIENT_LIE_CONFRONT_OK_TRUST,
		CLIENT_LIE_CONFRONT_BAD_CRED, CLIENT_LIE_CONFRONT_BAD_TRUST,
		CLIENT_LIE_IGNORE_VERDICT_CRED
	]
	var locked: bool = client_lie_status in ["confronted_ok", "confronted_wrong", "ignored"]
	client_lie_confirm_btn.visible = not locked
	client_lie_ignore_btn.visible = not locked
	if not locked:
		for e in _current_evidence_list():
			var eid: String = String(e.get("id", ""))
			var mark: String = "◀ " if eid == client_lie_selected_ev_id else ""
			var warn_t: String = " [⚠ هذا يناقض ما قاله موكّلك]" if (client_lie_detected and eid == String(lie["evidence_id"])) else ""
			var eb := _button("%s%s%s" % [mark, String(e.get("name", "")), warn_t], 74)
			eb.pressed.connect(func() -> void:
				client_lie_selected_ev_id = eid
				_open_client_lie_panel())
			client_lie_ev_box.add_child(eb)
		client_lie_confirm_btn.disabled = client_lie_selected_ev_id.is_empty()
		client_lie_confirm_btn.text = "تأكيد مواجهة الموكّل بالدليل المختار (+8/+10 إن صح أو −6/−12 إن أخطأ)" if not client_lie_selected_ev_id.is_empty() else "اختر دليلاً أولاً لمواجهة الموكّل"
	client_lie_feedback_label.text = client_lie_note
	client_lie_panel.visible = true


func _confirm_client_lie_confront() -> void:
	var lie: Dictionary = _current_client_lie()
	if lie.is_empty() or client_lie_selected_ev_id.is_empty():
		return
	if client_lie_status in ["confronted_ok", "confronted_wrong", "ignored"]:
		return
	var req_eid: String = String(lie["evidence_id"])
	var chosen_name: String = _evidence_name_by_id(client_lie_selected_ev_id)
	if client_lie_selected_ev_id == req_eid:
		client_lie_detected = true
		client_lie_status = "confronted_ok"
		credibility = clampi(credibility + CLIENT_LIE_CONFRONT_OK_CRED, 0, 100)
		client_trust = clampi(client_trust + CLIENT_LIE_CONFRONT_OK_TRUST, 0, 100)
		client_lie_note = "اعترف الموكّل: %s (+%d مصداقية، +%d ثقة)" % [String(lie["confession_ar"]), CLIENT_LIE_CONFRONT_OK_CRED, CLIENT_LIE_CONFRONT_OK_TRUST]
		transcript_entries.append("[كذبة الموكّل — مواجهة ناجحة بالدليل «%s»: +%d مصداقية، +%d ثقة | %s]" % [chosen_name, CLIENT_LIE_CONFRONT_OK_CRED, CLIENT_LIE_CONFRONT_OK_TRUST, String(lie["confession_ar"])])
	else:
		client_lie_status = "confronted_wrong"
		credibility = clampi(credibility + CLIENT_LIE_CONFRONT_BAD_CRED, 0, 100)
		client_trust = clampi(client_trust + CLIENT_LIE_CONFRONT_BAD_TRUST, 0, 100)
		client_lie_note = "الدليل «%s» لا يثبت كذبة الموكّل — اهتزت الثقة (%d مصداقية، %d ثقة)." % [chosen_name, CLIENT_LIE_CONFRONT_BAD_CRED, CLIENT_LIE_CONFRONT_BAD_TRUST]
		transcript_entries.append("[كذبة الموكّل — مواجهة بدليل خاطئ «%s»: %d مصداقية، %d ثقة]" % [chosen_name, CLIENT_LIE_CONFRONT_BAD_CRED, CLIENT_LIE_CONFRONT_BAD_TRUST])
	if sfx != null:
		sfx.play("gavel", -6.0)
	_update_topbar()
	if client_lie_panel != null and client_lie_panel.visible:
		_open_client_lie_panel()


func _confirm_client_lie_ignore() -> void:
	var lie: Dictionary = _current_client_lie()
	if lie.is_empty():
		return
	if client_lie_status in ["confronted_ok", "confronted_wrong", "ignored"]:
		return
	client_lie_status = "ignored"
	client_lie_note = "تجاهلت كذبة الموكّل — العاقبة الحتمية عند الحكم: %d مصداقية." % CLIENT_LIE_IGNORE_VERDICT_CRED
	transcript_entries.append("[كذبة الموكّل — قرار بالتجاهل: عاقبة %d مصداقية عند الحكم]" % CLIENT_LIE_IGNORE_VERDICT_CRED)
	_update_topbar()
	if client_lie_panel != null and client_lie_panel.visible:
		_open_client_lie_panel()


func _trim_logic_text(raw: String, max_len: int = 86) -> String:
	var cleaned: String = raw.replace("\n", " ").strip_edges()
	if cleaned.length() <= max_len:
		return cleaned
	return cleaned.substr(0, max_len - 1) + "…"


func _build_logic_board_cards(case_dict: Dictionary) -> Array:
	if case_dict.is_empty():
		return []
	var bg_txt: String = _trim_logic_text(String(case_dict.get("background", case_dict.get("summary", ""))), 84)
	var witnesses_arr: Array = case_dict.get("witnesses", [])
	var w_name: String = String((witnesses_arr[0] as Dictionary).get("name", "الشاهد")) if not witnesses_arr.is_empty() else "الشاهد"
	var w_stmt: String = _trim_logic_text(String((witnesses_arr[0] as Dictionary).get("statement", "")), 78) if not witnesses_arr.is_empty() else "إفادة الشاهد الأولية في الملف."
	var contras: Array = case_dict.get("contradictions", [case_dict.get("contradiction", {})])
	var main_contra: Dictionary = contras[0] as Dictionary if not contras.is_empty() else {}
	var contra_eid: String = String(main_contra.get("evidence_id", ""))
	var ev_arr: Array = case_dict.get("evidence", [])
	var prelim_ev: Dictionary = ev_arr[0] as Dictionary if not ev_arr.is_empty() else {}
	var decisive_ev: Dictionary = prelim_ev
	for ev_it in ev_arr:
		var ed: Dictionary = ev_it as Dictionary
		if String(ed.get("id", "")) == contra_eid:
			decisive_ev = ed
		elif String(prelim_ev.get("id", "")) == contra_eid:
			prelim_ev = ed
	var reveal_txt: String = _trim_logic_text(String(main_contra.get("reveal", case_dict.get("win", ""))), 84)
	return [
		{"id": "step_1", "order": 1, "phase": "١) خلفية الواقعة", "text": "الواقعة الأولية (%s — %s): %s" % [String(case_dict.get("client", "")), String(case_dict.get("charge", "")), bg_txt]},
		{"id": "step_2", "order": 2, "phase": "٢) شهادة الإثبات الأولى", "text": "أقوال %s: «%s»" % [w_name, w_stmt]},
		{"id": "step_3", "order": 3, "phase": "٣) الدليل التمهيدي", "text": "قرينة «%s»: %s" % [String(prelim_ev.get("name", "مستند أولي")), _trim_logic_text(String(prelim_ev.get("desc", "")), 72)]},
		{"id": "step_4", "order": 4, "phase": "٤) الدليل الحاسم المناقض", "text": "دليل الحسم «%s»: %s" % [String(decisive_ev.get("name", "الدليل القاطع")), _trim_logic_text(String(decisive_ev.get("desc", "")), 72)]},
		{"id": "step_5", "order": 5, "phase": "٥) الاستنتاج وكشف التناقض", "text": "النتيجة المثبتة: %s" % reveal_txt},
	]


func _logic_board_correct_explanation() -> String:
	var exp_lines: Array = ["التسلسل الصحيح للواقعة (من الأقدم إلى الاستنتاج):"]
	for card in logic_board_cards:
		exp_lines.append("%s — %s" % [String(card["phase"]), String(card["text"])])
	return "\n".join(exp_lines)


func _open_logic_board_panel() -> void:
	if logic_board_panel == null or current_case.is_empty():
		return
	if sfx != null:
		sfx.play("paper", -8.0)
	if logic_board_cards.is_empty():
		logic_board_cards = _build_logic_board_cards(current_case)
	for child in logic_board_cards_box.get_children():
		child.queue_free()
	logic_board_info_label.text = "رتّب البطاقات الخمس بالتسلسل الزمني والمنطقي الصحيح (1 ← 5) باللمس:\n• الترتيب الصحيح: +%d مصداقية • +%d%% زخم • +%d اقتناع محلفين • +%d مصداقية إضافية في المرافعة الختامية.\n• الترتيب الخاطئ: %d مصداقية مع شرح الترتيب الصحيح كاملاً." % [
		LOGIC_BOARD_OK_CRED, int(round(LOGIC_BOARD_OK_MOM)), LOGIC_BOARD_OK_JURY, LOGIC_BOARD_OK_CLOSING_CRED, LOGIC_BOARD_BAD_CRED
	]
	logic_board_submit_btn.visible = not logic_board_done
	logic_board_reset_btn.visible = not logic_board_done
	if not logic_board_done:
		for idx_pos in LOGIC_BOARD_DISPLAY_ORDER:
			if idx_pos < 0 or idx_pos >= logic_board_cards.size():
				continue
			var card: Dictionary = logic_board_cards[idx_pos] as Dictionary
			var cid: String = String(card["id"])
			var sel_i: int = logic_board_selected_ids.find(cid)
			var prefix: String = "[%d] " % (sel_i + 1) if sel_i >= 0 else "[ ] "
			var cb := _button(prefix + String(card["text"]), 74, "primary" if sel_i >= 0 else "normal")
			cb.pressed.connect(func() -> void:
				if cid in logic_board_selected_ids:
					logic_board_selected_ids.erase(cid)
				else:
					logic_board_selected_ids.append(cid)
				_open_logic_board_panel())
			logic_board_cards_box.add_child(cb)
		logic_board_submit_btn.disabled = logic_board_selected_ids.size() != logic_board_cards.size()
		logic_board_submit_btn.text = "تأكيد التسلسل المنطقي (%d / %d)" % [logic_board_selected_ids.size(), logic_board_cards.size()]
	logic_board_feedback_label.text = logic_board_note
	logic_board_panel.visible = true


func _submit_logic_board() -> void:
	if logic_board_done or logic_board_cards.is_empty():
		return
	if logic_board_selected_ids.size() != logic_board_cards.size():
		return
	logic_board_done = true
	var is_ok: bool = true
	for i in range(logic_board_cards.size()):
		if String(logic_board_selected_ids[i]) != String((logic_board_cards[i] as Dictionary)["id"]):
			is_ok = false
			break
	logic_board_passed = is_ok
	if is_ok:
		credibility = clampi(credibility + LOGIC_BOARD_OK_CRED, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus + LOGIC_BOARD_OK_MOM, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_jury_lean(LOGIC_BOARD_OK_JURY)
		logic_board_note = "استدلال منطقي صحيح! (+%d مصداقية، +%d%% زخم، +%d اقتناع محلفين، ومكافأة المرافعة الختامية مفعّلة).\n%s" % [
			LOGIC_BOARD_OK_CRED, int(round(LOGIC_BOARD_OK_MOM)), LOGIC_BOARD_OK_JURY, _logic_board_correct_explanation()
		]
		transcript_entries.append("[لوحة المنطق — تسلسل صحيح: +%d مصداقية | +%d%% زخم | +%d اقتناع محلفين]" % [LOGIC_BOARD_OK_CRED, int(round(LOGIC_BOARD_OK_MOM)), LOGIC_BOARD_OK_JURY])
	else:
		credibility = clampi(credibility + LOGIC_BOARD_BAD_CRED, 0, 100)
		logic_board_note = "تسلسل غير دقيق (%d مصداقية). راجع الترابط المنطقي الصحيح:\n%s" % [LOGIC_BOARD_BAD_CRED, _logic_board_correct_explanation()]
		transcript_entries.append("[لوحة المنطق — تسلسل خاطئ: %d مصداقية | تم شرح الترتيب الصحيح]" % LOGIC_BOARD_BAD_CRED)
	if sfx != null:
		sfx.play("gavel", -6.0)
	_update_topbar()
	if logic_board_panel != null and logic_board_panel.visible:
		_open_logic_board_panel()


func _toggle_transcript_panel() -> void:
	if sfx != null:
		sfx.play("paper", -8.0)
	if transcript_panel.visible:
		transcript_panel.visible = false
		return
	if transcript_entries.is_empty():
		transcript_text_label.text = "لم تُسجَّل أقوال في محضر الجلسة بعد."
	else:
		transcript_text_label.text = "\n\n".join(transcript_entries)
	transcript_panel.visible = true


# ---------- الشريط العلوي، البداية، الإعدادات ----------

func _update_topbar() -> void:
	var show_bar: bool = state not in ["menu", "settings", "title_card"]
	top_bar.visible = show_bar
	if not show_bar:
		return
	top_money_label.text = "المال: %d" % int(save_data.get("money", 0))
	top_rep_label.text = "السمعة: %d" % int(save_data.get("rep", 50))
	var in_trial: bool = state in ["dialogue", "testimony", "testimony_resume", "testimony_press_reply", "cross", "present_evidence", "cross_response", "cross_response_reveal", "interruption_choice", "interruption_reply", "closing_builder", "confrontation_choice", "counter_objection_choice", "indictment", "prosecutor_witness_choice", "prosecutor_expert_choice", "judge_stage", "judge_chambers", "judge_sentencing", "judge_appeal_review"]
	top_cred_label.visible = in_trial
	if hud_toggle_btn != null:
		hud_toggle_btn.visible = in_trial and courtroom != null and courtroom.visible
	if dlg_client_lie_btn != null:
		var show_cl_btn: bool = in_trial and courtroom != null and courtroom.visible and (not _is_prosecutor_role()) and (not _is_judge_role()) and _current_case_has_client_lie()
		dlg_client_lie_btn.visible = show_cl_btn
		if show_cl_btn:
			dlg_client_lie_btn.text = "⚠ تناقض الموكّل!" if (client_lie_detected and client_lie_status == "detected") else "أقوال الموكّل"
	if dlg_logic_btn != null:
		var show_lb_btn: bool = in_trial and courtroom != null and courtroom.visible and (not current_case.is_empty())
		dlg_logic_btn.visible = show_lb_btn
		if show_lb_btn:
			dlg_logic_btn.text = "لوحة المنطق ✓" if logic_board_passed else ("لوحة المنطق (مكتملة)" if logic_board_done else "لوحة المنطق")
	if in_trial:
		top_cred_label.text = "مصداقيتك: %d | الشاهد: %d%%" % [credibility, witness_cred]
		_sync_trial_hud()
	_apply_trial_hud_visibility()


func _play_cinematic_fade(strength: float = 0.68) -> void:
	fade_alpha = clampf(strength, 0.0, 0.92)
	if transition_overlay != null:
		transition_overlay.color = Color(0.03, 0.05, 0.09, fade_alpha)
		transition_overlay.visible = fade_alpha > 0.005


func _is_in_trial_state() -> bool:
	return state in ["dialogue", "testimony", "testimony_resume", "testimony_press_reply", "cross", "present_evidence", "cross_response", "cross_response_reveal", "interruption_choice", "interruption_reply", "closing_builder", "confrontation_choice", "counter_objection_choice", "indictment", "prosecutor_witness_choice", "prosecutor_expert_choice", "judge_stage", "judge_chambers", "judge_sentencing", "judge_appeal_review"]


func _apply_trial_hud_visibility() -> void:
	if trial_hud_panel == null:
		return
	var active_trial: bool = _is_in_trial_state() and courtroom != null and courtroom.visible
	trial_hud_panel.visible = active_trial and (trial_hud_pinned or trial_hud_reveal_timer > 0.0)
	if hud_toggle_btn != null:
		hud_toggle_btn.text = "إخفاء المؤشرات" if trial_hud_pinned else "المؤشرات"


func _reveal_trial_hud(duration: float = 3.5) -> void:
	trial_hud_reveal_timer = maxf(trial_hud_reveal_timer, duration)
	_apply_trial_hud_visibility()


func _toggle_trial_hud_visibility() -> void:
	trial_hud_pinned = not trial_hud_pinned
	if trial_hud_pinned:
		trial_hud_reveal_timer = 0.0
	_apply_trial_hud_visibility()


func _show_world_exhibit(ev_title: String, ev_desc: String = "") -> void:
	if courtroom != null:
		courtroom.show_exhibit_prop(ev_title, ev_desc)
	if exhibit_card_panel != null:
		exhibit_card_title_label.text = ev_title
		exhibit_card_desc_label.text = ev_desc if not ev_desc.is_empty() else "دليل مادي معروض أمام هيئة المحكمة على منصة القاضي."
		exhibit_card_panel.visible = not ev_title.is_empty()


func _clear_world_exhibit() -> void:
	if courtroom != null:
		courtroom.clear_exhibit_prop()
	if exhibit_card_panel != null:
		exhibit_card_panel.visible = false


func _trigger_world_objection_moment(headline: String = "اعتراض!", subtext: String = "", who: String = "lawyer", intensity: float = 0.11) -> void:
	if courtroom != null:
		courtroom.trigger_objection(who)
		courtroom.trigger_camera_shake(intensity)
	if sfx != null:
		sfx.play("objection", -3.0)
	if objection_world_banner != null:
		objection_world_label.text = headline
		objection_world_sub_label.text = subtext
		objection_world_banner.modulate = Color(1.0, 1.0, 1.0, 1.0)
		objection_world_banner.visible = true
		objection_banner_timer = 1.85


func _on_office_object_clicked(obj_id: String) -> void:
	if office_scene != null and office_scene.has_method("focus_object"):
		office_scene.focus_object(obj_id)
	if sfx != null:
		sfx.play("click", -8.0)
	if obj_id == "case_files":
		_show_select()
	elif obj_id == "tasks_board":
		_show_office_tasks_board()
	elif obj_id == "relationships_board":
		_show_relationships_board()
	elif obj_id == "medals_shelf":
		_show_judge_career()
	elif obj_id == "desk_phone":
		_toggle_transcript_panel()


func _show_menu() -> void:
	state = "menu"
	_hide_all_screens()
	_play_cinematic_fade(0.68)
	menu_backdrop.visible = false
	courtroom.visible = true
	courtroom.focus_on("wide")
	if courtroom.camera != null:
		courtroom.camera.current = true
	crime_scene.visible = false
	office_scene.visible = false
	menu_screen.visible = true
	var rep: int = int(save_data.get("rep", 50))
	var wins: int = int(save_data.get("wins", 0))
	menu_play_btn.text = "متابعة" if wins > 0 else "العب"
	menu_stats_label.text = "%s  •  انتصارات: %d / 50  •  المال: %d" % [SaveScript.rank_name(rep, wins), wins, int(save_data.get("money", 0))]
	_update_topbar()


func _show_settings() -> void:
	state = "settings"
	_hide_all_screens()
	menu_backdrop.visible = true
	settings_screen.visible = true
	var on: bool = bool(save_data.get("tutorial_enabled", true))
	settings_tut_btn.text = "الشرح التعليمي في القضية الأولى: " + ("مفعّل" if on else "متوقّف")
	var muted_now: bool = bool(save_data.get("sound_muted", false))
	settings_mute_btn.text = "أصوات قاعة المحكمة: " + ("مكتومة" if muted_now else "مفعّلة")
	_update_topbar()


func _toggle_mute() -> void:
	var next_m: bool = not bool(save_data.get("sound_muted", false))
	save_data["sound_muted"] = next_m
	if sfx != null:
		sfx.set_muted(next_m)
	SaveScript.save_data(save_data)
	if state == "settings":
		_show_settings()


func _toggle_tutorial() -> void:
	save_data["tutorial_enabled"] = not bool(save_data.get("tutorial_enabled", true))
	SaveScript.save_data(save_data)
	_show_settings()


func _reset_save() -> void:
	save_data = SaveScript.default_data()
	SaveScript.save_data(save_data)
	_show_menu()


# ---------- شاشة المكتب + مهام المكتب (Legal Aid) ----------

func _show_office() -> void:
	state = "office"
	_hide_all_screens()
	_play_cinematic_fade(0.64)
	menu_backdrop.visible = false
	courtroom.visible = false
	crime_scene.visible = false
	var lvl: int = int(save_data.get("office_level", 1))
	var jh: bool = bool(save_data.get("junior_hired", false))
	var ch: bool = bool(save_data.get("consultant_hired", false))
	office_scene.update_office(lvl, jh, ch, int(save_data.get("wins", 0)))
	office_scene.focus_object("overview")
	office_scene.activate_camera()
	office_screen.visible = true
	top_case_label.text = "مكتبي"
	var tier: Dictionary = SaveScript.get_office_tier(lvl)
	var bar: int = int(save_data.get("bar_standing", 55))
	var off_rec: Dictionary = _office_achievement_record(save_data)
	var g_med_txt: String = "مفتوح ✓ (+5 عدالة/مصداقية بداية دائمة)" if bool(off_rec["golden_medal"]) else "%d/15 مهمة" % mini(15, int(off_rec["tasks_done"]))
	office_info_label.text = "المقر: %s  •  رتبة سمعة المكتب: %s (+%d%% أتعاب)\nالمال: %d  •  الديون: %d  •  مصاريف الأسبوع: %d  •  النقابة: %d/100 (%s)\nسجل إنجاز المكتب: %d/%d مهمة • %d استشارة • %d أحكام عادلة • وسام سمعة المكتب الذهبية: %s" % [
		String(tier["name"]), String(off_rec["rank_name"]), int(round(float(off_rec["fee_bonus_mult"]) * 100.0)),
		int(save_data.get("money", 0)), int(save_data.get("debt", 0)),
		SaveScript.weekly_total_cost(save_data), bar, SaveScript.bar_status_text(bar),
		int(off_rec["tasks_done"]), int(off_rec["tasks_total"]), int(off_rec["consultations_done"]),
		int(off_rec["judge_fair_rulings"]), g_med_txt]

	var done_t_count: int = _completed_legal_aid_count(save_data)
	var total_t_count: int = _all_legal_aid_tasks().size()
	var wins_now: int = int(save_data.get("wins", 0))
	var medals_unlocked: int = (1 if bool(save_data.get("prosecutor_undefeated_medal", false)) else 0) + (1 if bool(save_data.get("scale_of_justice_medal", false)) else 0) + (1 if bool(save_data.get("unappealable_judge_medal", false)) else 0) + (1 if bool(save_data.get("golden_office_rep_medal", false)) else 0)
	if office_obj_btns.has("case_files"):
		office_obj_btns["case_files"].text = "ملفات القضايا (%d / 50)" % wins_now
	if office_obj_btns.has("tasks_board"):
		office_obj_btns["tasks_board"].text = "لوحة المهام (%d / %d)" % [done_t_count, total_t_count]
	if office_obj_btns.has("relationships_board"):
		office_obj_btns["relationships_board"].text = "لوحة العلاقات (5 فصول)"
	if office_obj_btns.has("medals_shelf"):
		office_obj_btns["medals_shelf"].text = "رف الأوسمة (%d / 4 أوسمة)" % medals_unlocked
	if office_obj_btns.has("desk_phone"):
		office_obj_btns["desk_phone"].text = "الهاتف: محضر الجلسة"
	if office_press_archive_btn != null:
		var pa_cnt: int = (save_data.get("press_archive", []) as Array).size()
		office_press_archive_btn.text = "الأرشيف الصحفي (%d عنوان)" % pa_cnt
	if office_verdict_record_btn != null:
		var sv_cnt: int = (save_data.get("story_verdicts", {}) as Dictionary).size()
		office_verdict_record_btn.text = "سجل الأحكام القانونية (%d / 50)" % sv_cnt
	var nt: Dictionary = _next_legal_aid_task(save_data)
	if nt.is_empty():
		office_task_btn.text = "أنجزت كل مهام المكتب المتاحة حالياً (%d/%d)" % [done_t_count, total_t_count]
		office_task_btn.disabled = true
	else:
		var eff_f: int = _effective_task_fee(nt, save_data)
		office_task_btn.text = "مهمة مكتب تالية: %s (+%d مال)" % [String(nt["title"]), eff_f]
		office_task_btn.disabled = false
	if office_tasks_board_btn != null:
		var prep_m: int = int(round(float(save_data.get("office_prep_momentum", 0.0))))
		var prep_tr: int = int(save_data.get("office_prep_trust", 0))
		var prep_tag: String = (" • رصيد جلسة: +%d%% زخم / +%d ثقة" % [prep_m, prep_tr]) if (prep_m > 0 or prep_tr > 0) else ""
		office_tasks_board_btn.text = "دليل مهام المكتب (%d / %d)%s" % [done_t_count, total_t_count, prep_tag]
	if office_pros_btn != null:
		office_pros_btn.text = "مكتب النيابة العامة والمسيرة (%d / %d)" % [_completed_prosecutor_tasks_count(save_data), PROSECUTOR_OFFICE_TASKS.size()]
	if office_judge_btn != null:
		var jf_off: int = int(save_data.get("judge_fair_rulings", 0))
		office_judge_btn.text = "المسيرة القضائية: %s (%d أحكام عادلة)" % [String(_judge_rank_info(jf_off)["name"]), jf_off]

	if lvl < 3:
		var nxt: Dictionary = SaveScript.get_office_tier(lvl + 1)
		office_upgrade_btn.text = "ترقية إلى %s (التكلفة: %d)" % [String(nxt["name"]), int(nxt["cost"])]
		office_upgrade_btn.disabled = int(save_data.get("money", 0)) < int(nxt["cost"])
	else:
		office_upgrade_btn.text = "المكتب في أعلى مستوى (فخم)"
		office_upgrade_btn.disabled = true

	junior_btn.text = ("فصل المحامي المساعد (800/أسبوع)" if jh else "تعيين محامٍ مساعد (800/أسبوع)")
	var used_map: Dictionary = save_data.get("junior_auto_chapters", {})
	var ch_open: bool = SaveScript.is_chapter_unlocked(selected_chapter, int(save_data.get("wins", 0)), lvl)
	junior_auto_btn.visible = jh
	junior_auto_btn.disabled = bool(used_map.get(str(selected_chapter), false)) or not ch_open
	junior_auto_btn.text = "تكليف المحامي المساعد بقضية صغيرة (+750)"
	consultant_btn.text = ("فصل المستشار القانوني (1200/أسبوع)" if ch else "تعيين مستشار قانوني (1200/أسبوع)")

	for child in office_ach_list.get_children():
		child.queue_free()
	var unlocked: Dictionary = save_data.get("achievements", {})
	var count := 0
	for a in SaveScript.ACHIEVEMENTS:
		var has_it: bool = bool(unlocked.get(String(a["id"]), false))
		if has_it:
			count += 1
		office_ach_list.add_child(_label("%s%s — %s" % ["• [مكتمل] " if has_it else "• [مغلق] ", String(a["name"]), String(a["desc"])], 26, COL_GREEN if has_it else COL_TEXT_DIM))
	office_ach_summary_label.text = "الإنجازات المهنية (%d / %d):" % [count, SaveScript.ACHIEVEMENTS.size()]
	for child in office_prec_list.get_children():
		child.queue_free()
	var unlocked_precs: Array = SaveScript.unlocked_precedents(save_data)
	var unlocked_ids: Array = []
	for up in unlocked_precs:
		unlocked_ids.append(String(up["case_id"]))
	for p in SaveScript.LEGAL_PRECEDENTS:
		var has_p: bool = String(p["case_id"]) in unlocked_ids
		office_prec_list.add_child(_label("%s%s — %s" % ["• [مفتوحة] " if has_p else "• [مقفلة] ", String(p["title"]), String(p["desc"])], 26, COL_GREEN if has_p else COL_TEXT_DIM))
	office_prec_summary_label.text = "سوابقك القضائية (%d / %d) — مكافأة مصداقية بداية: +%d" % [unlocked_precs.size(), SaveScript.LEGAL_PRECEDENTS.size(), SaveScript.precedent_cred_bonus(save_data)]
	_update_topbar()


func _all_legal_aid_tasks() -> Array:
	var all_t: Array = []
	for base_t in SaveScript.LEGAL_AID_TASKS:
		var item: Dictionary = (base_t as Dictionary).duplicate(true)
		if not item.has("chapter"):
			item["chapter"] = 1
		if not item.has("req_wins"):
			item["req_wins"] = 0
		if not item.has("req_office"):
			item["req_office"] = 1
		if not item.has("condition_ar"):
			item["condition_ar"] = "مفتوحة منذ البداية (الفصل 1) • اختر الرأي القانوني الصحيح."
		all_t.append(item)
	for extra_t in EXTRA_LEGAL_AID_TASKS:
		all_t.append(extra_t)
	for ext_t in LEGAL_AID_EXTENDED_TASKS:
		all_t.append(ext_t)
	for soc_t in LEGAL_AID_SOCIAL_TASKS:
		all_t.append(soc_t)
	return all_t


func _office_rep_rank_info(tasks_done: int) -> Dictionary:
	var cur: Dictionary = OFFICE_REP_RANKS[0]
	for rk in OFFICE_REP_RANKS:
		if tasks_done >= int(rk["req_tasks"]):
			cur = rk
	return cur


func _office_rep_next_rank_text(tasks_done: int) -> String:
	for rk in OFFICE_REP_RANKS:
		var req: int = int(rk["req_tasks"])
		if tasks_done < req:
			return "الترقية القادمة: %s (عند %d مهمة)" % [String(rk["name"]), req]
	return "أعلى رتبة سمعة مكتب (منارة العدالة)"


func _office_achievement_record(sd: Dictionary) -> Dictionary:
	var t_done: int = _completed_legal_aid_count(sd)
	var t_total: int = _all_legal_aid_tasks().size()
	var rk: Dictionary = _office_rep_rank_info(t_done)
	return {
		"tasks_done": t_done,
		"tasks_total": t_total,
		"consultations_done": int(sd.get("office_consultations_done", 0)),
		"judge_fair_rulings": int(sd.get("judge_fair_rulings", 0)),
		"rank_name": String(rk["name"]),
		"fee_bonus_mult": float(rk["fee_bonus_mult"]),
		"rel_bonus": int(rk["rel_bonus"]),
		"golden_medal": bool(sd.get("golden_office_rep_medal", false)),
	}


func _is_legal_aid_task_unlocked(t: Dictionary, sd: Dictionary) -> bool:
	var wins_now: int = int(sd.get("wins", 0))
	var lvl_now: int = int(sd.get("office_level", 1))
	return wins_now >= int(t.get("req_wins", 0)) and lvl_now >= int(t.get("req_office", 1))


func _completed_legal_aid_count(sd: Dictionary) -> int:
	var done: Dictionary = sd.get("completed_tasks", {})
	var cnt: int = 0
	for t in _all_legal_aid_tasks():
		if bool(done.get(String(t["id"]), false)):
			cnt += 1
	return cnt


func _next_legal_aid_task(sd: Dictionary) -> Dictionary:
	var done: Dictionary = sd.get("completed_tasks", {})
	for t in _all_legal_aid_tasks():
		if not bool(done.get(String(t["id"]), false)) and _is_legal_aid_task_unlocked(t, sd):
			return t
	return {}


func _effective_task_fee(t: Dictionary, sd: Dictionary) -> int:
	var base_fee: int = int(t.get("fee", 0))
	var mult: float = 1.0
	if bool(sd.get("junior_hired", false)):
		mult += 0.15
	if bool(sd.get("consultant_hired", false)):
		mult += 0.10
	var off_rk: Dictionary = _office_rep_rank_info(_completed_legal_aid_count(sd))
	mult += float(off_rk["fee_bonus_mult"])
	return int(round(float(base_fee) * mult))


func _task_reward_summary(t: Dictionary, sd: Dictionary) -> String:
	var parts: Array = ["+%d مال" % _effective_task_fee(t, sd)]
	if int(t.get("rep", 0)) > 0:
		parts.append("+%d سمعة" % int(t["rep"]))
	if int(t.get("bar", 0)) > 0:
		parts.append("+%d نقابة" % int(t["bar"]))
	if float(t.get("momentum_bonus", 0.0)) > 0.0:
		parts.append("+%d%% زخم للجلسة القادمة" % int(round(float(t["momentum_bonus"]))))
	if int(t.get("trust_bonus", 0)) > 0:
		parts.append("+%d ثقة موكّل للجلسة القادمة" % int(t["trust_bonus"]))
	if int(t.get("pub_bonus", 0)) > 0:
		parts.append("+%d رأي عام" % int(t["pub_bonus"]))
	return " • ".join(parts)


func _show_office_tasks_board() -> void:
	state = "office_tasks_board"
	_hide_all_screens()
	menu_backdrop.visible = true
	office_tasks_board_screen.visible = true
	top_case_label.text = "دليل مهام المكتب"
	var done_map: Dictionary = save_data.get("completed_tasks", {})
	var all_t: Array = _all_legal_aid_tasks()
	var staff_note: String = ""
	if bool(save_data.get("junior_hired", false)) or bool(save_data.get("consultant_hired", false)):
		staff_note = " | مكافأة الطاقم مفعّلة على الأتعاب"
	var off_rec_b: Dictionary = _office_achievement_record(save_data)
	office_tasks_summary_label.text = "سمعة المكتب: %s (+%d%% أتعاب) • %s\nإنجاز المكتب: %d/%d مهمة • %d استشارة • %d أحكام عادلة | وسام سمعة المكتب الذهبية: %s%s" % [
		String(off_rec_b["rank_name"]), int(round(float(off_rec_b["fee_bonus_mult"]) * 100.0)),
		_office_rep_next_rank_text(int(off_rec_b["tasks_done"])),
		int(off_rec_b["tasks_done"]), int(off_rec_b["tasks_total"]), int(off_rec_b["consultations_done"]),
		int(off_rec_b["judge_fair_rulings"]),
		"مفتوح ✓" if bool(off_rec_b["golden_medal"]) else "%d/15" % mini(15, int(off_rec_b["tasks_done"])),
		staff_note
	]
	for child in office_tasks_board_list.get_children():
		child.queue_free()
	for t in all_t:
		var tid: String = String(t["id"])
		var is_done: bool = bool(done_map.get(tid, false))
		var is_open: bool = _is_legal_aid_task_unlocked(t, save_data)
		var status_tag: String = "[مكتملة] " if is_done else ("[متاحة] " if is_open else "[مقفلة] ")
		var ch_tag: String = "الفصل %d" % int(t.get("chapter", 1))
		var rew_s: String = _task_reward_summary(t, save_data)
		var req_s: String = " — %s" % String(t.get("condition_ar", "")) if (not is_open and not is_done) else ""
		var b_tone: String = "primary" if (is_open and not is_done) else "normal"
		var b := _button("%s%s (%s) — %s%s" % [status_tag, String(t["title"]), ch_tag, rew_s, req_s], 74, b_tone)
		b.disabled = is_done or not is_open
		b.pressed.connect(_open_legal_aid_task.bind(t))
		office_tasks_board_list.add_child(b)
	_update_topbar()


func _get_relationship_score(char_id: String) -> int:
	var rels: Dictionary = save_data.get("relationships", {})
	if rels.has(char_id):
		return int(rels[char_id])
	for rc in RECURRING_CHARACTERS:
		if String(rc["id"]) == char_id:
			return int(rc["default_score"])
	return 0


func _relationship_tier(score: int) -> String:
	if score >= 25:
		return "حليف"
	elif score <= -25:
		return "خصم"
	return "محايد"


func _adjust_relationship(char_id: String, delta: int) -> int:
	var rels: Dictionary = save_data.get("relationships", {})
	var cur: int = _get_relationship_score(char_id)
	var nxt: int = clampi(cur + delta, -50, 50)
	rels[char_id] = nxt
	save_data["relationships"] = rels
	return nxt


func _chapter_arc_progress(ch_id: int) -> Dictionary:
	var completed: Dictionary = save_data.get("completed", {})
	var won_cnt: int = 0
	var total_cnt: int = 0
	for c in cases:
		if int(c.get("chapter", 1)) == ch_id:
			total_cnt += 1
			if bool(completed.get(String(c["id"]), {}).get("won", false)):
				won_cnt += 1
	var arc: Dictionary = CHAPTER_STORY_ARCS.get(ch_id, CHAPTER_STORY_ARCS[1])
	return {"title": String(arc["title"]), "summary": String(arc["summary"]), "won": won_cnt, "total": total_cnt}


func _previous_case_in_chapter(c: Dictionary) -> Dictionary:
	var ch_id: int = int(c.get("chapter", 1))
	var prev: Dictionary = {}
	for item in cases:
		if int(item.get("chapter", 1)) != ch_id:
			continue
		if String(item["id"]) == String(c.get("id", "")):
			return prev
		prev = item
	return {}


func _arc_continuity_line(c: Dictionary) -> String:
	var ch_id: int = int(c.get("chapter", 1))
	var arc: Dictionary = CHAPTER_STORY_ARCS.get(ch_id, CHAPTER_STORY_ARCS[1])
	var prev_c: Dictionary = _previous_case_in_chapter(c)
	if prev_c.is_empty():
		return "%s — %s" % [String(arc["title"]), String(arc["summary"])]
	var rec: Dictionary = save_data.get("completed", {}).get(String(prev_c["id"]), {})
	if rec.is_empty():
		return "%s — %s" % [String(arc["title"]), String(arc["summary"])]
	var end_id: String = String(rec.get("ending_id", "full_acquittal" if bool(rec.get("won", false)) else "full_conviction"))
	var hook: String = String(arc["lose_hook"])
	if end_id in ["full_acquittal", "prosecutor_full_conviction", "judge_exemplary_ruling"]:
		hook = String(arc["win_hook"])
	elif end_id in ["reasonable_doubt", "prosecutor_reduced_conviction", "judge_fair_ruling"]:
		hook = String(arc["doubt_hook"])
	elif end_id in ["mistrial_procedural", "prosecutor_mistrial"]:
		hook = String(arc["mistrial_hook"])
	return "%s (امتداد «%s»): %s" % [String(arc["title"]), String(prev_c["title"]), hook]


func _update_relationships_after_verdict(ending_id: String, ch_id: int) -> void:
	var rival_key: String = "rival_%d" % clampi(ch_id, 1, 5)
	var j_d: int = 0
	var cl_d: int = 0
	var w_d: int = 0
	var r_d: int = 0
	if _is_judge_role():
		if ending_id == "judge_exemplary_ruling":
			j_d = 15
			cl_d = 10
			w_d = 8
			r_d = 6
		elif ending_id == "judge_fair_ruling":
			j_d = 8
			cl_d = 5
			w_d = 4
			r_d = 2
		else:
			j_d = -12
			cl_d = -8
			w_d = -5
			r_d = -6
		if JUDGE_SENTENCING_TIERS.has(judge_sentence_tier):
			cl_d += int(JUDGE_SENTENCING_TIERS[judge_sentence_tier]["client_rel"])
			r_d += int(JUDGE_SENTENCING_TIERS[judge_sentence_tier]["rival_rel"])
	elif _is_prosecutor_role():
		if ending_id == "prosecutor_full_conviction":
			j_d = 10
			cl_d = -12
			w_d = 6
			r_d = 14
		elif ending_id == "prosecutor_reduced_conviction":
			j_d = 5
			cl_d = -8
			w_d = 3
			r_d = 8
		elif ending_id == "prosecutor_mistrial":
			j_d = 2
			cl_d = 0
			w_d = 0
			r_d = 2
		else:
			j_d = -6
			cl_d = 10
			w_d = -4
			r_d = -10
	elif ending_id == "full_acquittal":
		j_d = 12 if (not witness_bribed and not archive_bribed) else -10
		cl_d = 18
		w_d = (15 if confrontation_passed else 8) + (-20 if witness_bribed else 0)
		r_d = -10
	elif ending_id == "reasonable_doubt":
		j_d = 6 if (not witness_bribed and not archive_bribed) else -10
		cl_d = 10
		w_d = (10 if confrontation_passed else 4) + (-20 if witness_bribed else 0)
		r_d = -6
	elif ending_id == "mistrial_procedural":
		j_d = 4
		cl_d = 5
		w_d = 4
		r_d = -8
	elif ending_id == "reduced_conviction":
		j_d = -2
		cl_d = 4
		w_d = -2
		r_d = 4
	else:
		j_d = -8
		cl_d = -15
		w_d = -8
		r_d = 8
	if procedural_objections_sustained >= 1:
		j_d += 3
	if counter_objections_won >= 1:
		r_d -= 4
	var j_now: int = _adjust_relationship("judge_chief", j_d)
	var cl_now: int = _adjust_relationship("client_network", cl_d)
	var w_now: int = _adjust_relationship("witness_allies", w_d)
	var r_now: int = _adjust_relationship(rival_key, r_d)
	last_relationship_summary = "القاضي: %s (%d) | الموكّلون: %s (%d) | الشهود: %s (%d) | منافس الفصل: %s (%d)" % [
		_relationship_tier(j_now), j_now, _relationship_tier(cl_now), cl_now,
		_relationship_tier(w_now), w_now, _relationship_tier(r_now), r_now
	]


func _show_relationships_board() -> void:
	state = "relationships"
	_hide_all_screens()
	menu_backdrop.visible = true
	relationships_screen.visible = true
	top_case_label.text = "لوحة العلاقات والأقواس"
	var arc_lines: Array = ["الأقواس القصصية للفصول الخمسة:"]
	for ch_i in range(1, 6):
		var pr: Dictionary = _chapter_arc_progress(ch_i)
		arc_lines.append("• الفصل %d — %s (%d/%d منجزة): %s" % [ch_i, String(pr["title"]), int(pr["won"]), int(pr["total"]), String(pr["summary"])])
	relationships_arc_label.text = "\n".join(arc_lines)
	for child in relationships_list.get_children():
		child.queue_free()
	for rc in RECURRING_CHARACTERS:
		var cid: String = String(rc["id"])
		var sc: int = _get_relationship_score(cid)
		var tier: String = _relationship_tier(sc)
		var col: Color = COL_GREEN if tier == "حليف" else (COL_RED if tier == "خصم" else COL_GOLD)
		var eff: String = String(rc["ally_effect"]) if tier == "حليف" else (String(rc["enemy_effect"]) if tier == "خصم" else "أثر متوازن (يصل لحليف عند ≥ +25 أو خصم عند ≤ −25)")
		relationships_list.add_child(_label("• %s (%s) — [%s: %d] • الأثر: %s" % [String(rc["name"]), String(rc["role"]), tier, sc, eff], 24, col))
	_update_topbar()


func _is_prosecutor_task_unlocked(t: Dictionary, sd: Dictionary) -> bool:
	return int(sd.get("prosecutor_wins", 0)) >= int(t.get("req_pwins", 0))


func _completed_prosecutor_tasks_count(sd: Dictionary) -> int:
	var done: Dictionary = sd.get("completed_prosecutor_tasks", {})
	var cnt: int = 0
	for t in PROSECUTOR_OFFICE_TASKS:
		if bool(done.get(String(t["id"]), false)):
			cnt += 1
	return cnt


func _next_prosecutor_office_task(sd: Dictionary) -> Dictionary:
	var done: Dictionary = sd.get("completed_prosecutor_tasks", {})
	for t in PROSECUTOR_OFFICE_TASKS:
		if not bool(done.get(String(t["id"]), false)) and _is_prosecutor_task_unlocked(t, sd):
			return t
	return {}


func _prosecutor_task_reward_summary(t: Dictionary) -> String:
	var parts: Array = ["+%d مال" % int(t.get("fee", 0))]
	if int(t.get("rep", 0)) > 0:
		parts.append("+%d سمعة" % int(t["rep"]))
	if int(t.get("bar", 0)) > 0:
		parts.append("+%d نقابة" % int(t["bar"]))
	if int(t.get("prep_cred", 0)) > 0:
		parts.append("+%d مصداقية للجلسة القادمة" % int(t["prep_cred"]))
	if float(t.get("prep_mom", 0.0)) > 0.0:
		parts.append("+%d%% زخم اتهام للجلسة القادمة" % int(round(float(t["prep_mom"]))))
	return " • ".join(parts)


func _prosecutor_streak_bonus_mult(sd: Dictionary) -> float:
	var st_now: int = mini(5, int(sd.get("prosecutor_streak", 0)))
	return float(st_now) * 0.10


func _record_prosecutor_career_result(won: bool, ending_id: String) -> void:
	if won:
		var st_new: int = int(save_data.get("prosecutor_streak", 0)) + 1
		save_data["prosecutor_streak"] = st_new
		save_data["prosecutor_best_streak"] = maxi(int(save_data.get("prosecutor_best_streak", 0)), st_new)
		if st_new >= 5:
			save_data["prosecutor_undefeated_medal"] = true
	elif ending_id != "prosecutor_mistrial":
		save_data["prosecutor_losses"] = int(save_data.get("prosecutor_losses", 0)) + 1
		save_data["prosecutor_streak"] = 0


func _show_prosecutor_office() -> void:
	state = "prosecutor_office"
	_hide_all_screens()
	menu_backdrop.visible = true
	prosecutor_office_screen.visible = true
	top_case_label.text = "مكتب النيابة العامة"
	var pwins: int = int(save_data.get("prosecutor_wins", 0))
	var plosses: int = int(save_data.get("prosecutor_losses", 0))
	var pstreak: int = int(save_data.get("prosecutor_streak", 0))
	var pbest: int = int(save_data.get("prosecutor_best_streak", 0))
	var medal: bool = bool(save_data.get("prosecutor_undefeated_medal", false))
	var prk: Dictionary = _prosecutor_rank_info(pwins)
	var prep_c: int = int(save_data.get("prosecutor_prep_cred", 0))
	var prep_m: int = int(round(float(save_data.get("prosecutor_prep_momentum", 0.0))))
	pros_office_info_label.text = "رتبة النيابة: %s (+%d مصداقية، +%d%% زخم) • %s\nسجل قضايا النيابة: %d إدانة (فوز) | %d براءة (خسارة)\nرصيد تحضير النيابة للجلسة القادمة: +%d مصداقية | +%d%% زخم اتهام" % [
		String(prk["name"]), int(prk["cred_bonus"]), int(round(float(prk["mom_bonus"]))),
		_prosecutor_next_rank_text(pwins), pwins, plosses, prep_c, prep_m
	]
	var medal_txt: String = "مفتوح ✓ (+3 مصداقية بداية دائمة)" if medal else "مقفل (يتطلب 5 انتصارات نيابية متتالية — الحالي: %d/5)" % mini(5, pstreak)
	pros_office_career_label.text = "سلسلة الانتصارات المتتالية: %d (أعلى سلسلة: %d) • مكافأة السلسلة التصاعدية: +%d%% أتعاب\nوسام «نيابة بلا هزيمة»: %s" % [
		pstreak, pbest, int(round(_prosecutor_streak_bonus_mult(save_data) * 100.0)), medal_txt
	]
	var done_p: int = _completed_prosecutor_tasks_count(save_data)
	var nxt_p: Dictionary = _next_prosecutor_office_task(save_data)
	if nxt_p.is_empty():
		pros_office_next_task_btn.text = "أنجزت كل مهام النيابة المتاحة حالياً (%d / %d)" % [done_p, PROSECUTOR_OFFICE_TASKS.size()]
		pros_office_next_task_btn.disabled = true
	else:
		pros_office_next_task_btn.text = "مهمة نيابة تالية: %s (%s)" % [String(nxt_p["title"]), _prosecutor_task_reward_summary(nxt_p)]
		pros_office_next_task_btn.disabled = false
	pros_office_board_btn.text = "لوحة مهام النيابة (%d / %d)" % [done_p, PROSECUTOR_OFFICE_TASKS.size()]
	_update_topbar()


func _show_prosecutor_tasks_board() -> void:
	state = "prosecutor_tasks_board"
	_hide_all_screens()
	menu_backdrop.visible = true
	prosecutor_tasks_board_screen.visible = true
	top_case_label.text = "لوحة مهام النيابة"
	var done_map: Dictionary = save_data.get("completed_prosecutor_tasks", {})
	var pwins: int = int(save_data.get("prosecutor_wins", 0))
	pros_board_summary_label.text = "مهام النيابة المكتملة: %d / %d | رتبة النيابة: %s | انتصارات النيابة: %d" % [
		_completed_prosecutor_tasks_count(save_data), PROSECUTOR_OFFICE_TASKS.size(),
		String(_prosecutor_rank_info(pwins)["name"]), pwins
	]
	for child in pros_board_list.get_children():
		child.queue_free()
	for t in PROSECUTOR_OFFICE_TASKS:
		var tid: String = String(t["id"])
		var is_done: bool = bool(done_map.get(tid, false))
		var is_open: bool = _is_prosecutor_task_unlocked(t, save_data)
		var st_tag: String = "[مكتملة] " if is_done else ("[متاحة] " if is_open else "[مقفلة] ")
		var rew: String = _prosecutor_task_reward_summary(t)
		var req: String = " — %s" % String(t["condition_ar"]) if (not is_open and not is_done) else ""
		var b := _button("%s%s (الفصل %d) — %s%s" % [st_tag, String(t["title"]), int(t["chapter"]), rew, req], 74, "primary" if (is_open and not is_done) else "normal")
		b.disabled = is_done or not is_open
		b.pressed.connect(_open_prosecutor_office_task.bind(t))
		pros_board_list.add_child(b)
	_update_topbar()


func _open_prosecutor_office_task(task_override: Dictionary = {}) -> void:
	var t: Dictionary = task_override if not task_override.is_empty() else _next_prosecutor_office_task(save_data)
	if t.is_empty():
		return
	state = "prosecutor_task"
	_hide_all_screens()
	menu_backdrop.visible = true
	prosecutor_task_screen.visible = true
	top_case_label.text = "مهمة نيابة (%s)" % String(t["id"])
	pros_task_title_label.text = "%s — الجهة: %s (الفصل %d)" % [String(t["title"]), String(t["requester"]), int(t["chapter"])]
	pros_task_question_label.text = "الشرط: %s\nالمكافأة الحتمية قبل القبول: %s\n\n%s" % [
		String(t["condition_ar"]), _prosecutor_task_reward_summary(t), String(t["question"])
	]
	pros_task_feedback_label.text = ""
	for child in pros_task_options_box.get_children():
		child.queue_free()
	for opt in t.get("options", []):
		var b := _button(String(opt["t"]), 76)
		b.pressed.connect(_answer_prosecutor_office_task.bind(t, opt))
		pros_task_options_box.add_child(b)
	_update_topbar()


func _answer_prosecutor_office_task(t: Dictionary, opt: Dictionary) -> void:
	if bool(opt.get("ok", false)):
		var done: Dictionary = save_data.get("completed_prosecutor_tasks", {})
		done[String(t["id"])] = true
		save_data["completed_prosecutor_tasks"] = done
		SaveScript.apply_earnings(save_data, int(t["fee"]))
		save_data["rep"] = clampi(int(save_data.get("rep", 50)) + int(t["rep"]), 0, 100)
		save_data["bar_standing"] = clampi(int(save_data.get("bar_standing", 55)) + int(t["bar"]), 0, 100)
		if int(t.get("prep_cred", 0)) > 0:
			save_data["prosecutor_prep_cred"] = clampi(int(save_data.get("prosecutor_prep_cred", 0)) + int(t["prep_cred"]), 0, 12)
		if float(t.get("prep_mom", 0.0)) > 0.0:
			save_data["prosecutor_prep_momentum"] = clampf(float(save_data.get("prosecutor_prep_momentum", 0.0)) + float(t["prep_mom"]), 0.0, 15.0)
		save_data["prosecutor_prep_last_title"] = String(t["title"])
		SaveScript.save_data(save_data)
		pros_office_feedback_label.text = "أحسنت! أنجزت مهمة النيابة «%s» (%s)." % [String(t["title"]), _prosecutor_task_reward_summary(t)]
		_show_prosecutor_office()
	else:
		pros_task_feedback_label.text = "قرار غير سليم إجرائياً — راجع أصول التحقيق والنيابة واختر الإجابة الصحيحة."


func _open_legal_aid_task(task_override: Dictionary = {}) -> void:
	var t: Dictionary = task_override if not task_override.is_empty() else _next_legal_aid_task(save_data)
	if t.is_empty():
		return
	state = "office_task"
	_hide_all_screens()
	menu_backdrop.visible = true
	task_screen.visible = true
	top_case_label.text = "مهمة مكتب (%s)" % String(t["id"])
	task_title_label.text = "%s — الموكل: %s (الفصل %d)" % [String(t["title"]), String(t["client"]), int(t.get("chapter", 1))]
	task_question_label.text = "الشرط: %s\nالمكافأة الحتمية قبل القبول: %s\n\n%s" % [
		String(t.get("condition_ar", "اختر الرأي القانوني الصحيح.")),
		_task_reward_summary(t, save_data),
		String(t["question"])
	]
	task_feedback_label.text = ""
	for child in task_options_box.get_children():
		child.queue_free()
	for opt in t.get("options", []):
		var b := _button(String(opt["t"]), 76)
		b.pressed.connect(_answer_legal_aid_task.bind(t, opt))
		task_options_box.add_child(b)
	_update_topbar()


func _answer_legal_aid_task(t: Dictionary, opt: Dictionary) -> void:
	if bool(opt.get("ok", false)):
		var done: Dictionary = save_data.get("completed_tasks", {})
		done[String(t["id"])] = true
		save_data["completed_tasks"] = done
		var earned_fee: int = _effective_task_fee(t, save_data)
		SaveScript.apply_earnings(save_data, earned_fee)
		save_data["rep"] = clampi(int(save_data.get("rep", 50)) + int(t.get("rep", 0)), 0, 100)
		save_data["bar_standing"] = clampi(int(save_data.get("bar_standing", 55)) + int(t.get("bar", 0)), 0, 100)
		if int(t.get("pub_bonus", 0)) > 0:
			save_data["public_opinion"] = clampi(int(save_data.get("public_opinion", 50)) + int(t["pub_bonus"]), 0, 100)
		if float(t.get("momentum_bonus", 0.0)) > 0.0:
			save_data["office_prep_momentum"] = clampf(float(save_data.get("office_prep_momentum", 0.0)) + float(t["momentum_bonus"]), 0.0, 12.0)
		if int(t.get("trust_bonus", 0)) > 0:
			save_data["office_prep_trust"] = clampi(int(save_data.get("office_prep_trust", 0)) + int(t["trust_bonus"]), 0, 20)
		save_data["office_prep_last_title"] = String(t["title"])
		if String(t.get("category", "")) == "consultation" or "استشارة" in String(t.get("title", "")):
			save_data["office_consultations_done"] = int(save_data.get("office_consultations_done", 0)) + 1
		var done_now: int = _completed_legal_aid_count(save_data)
		if done_now >= 15:
			save_data["golden_office_rep_medal"] = true
		var rk_rel_b: int = int(_office_rep_rank_info(done_now)["rel_bonus"])
		_adjust_relationship("client_network", 2 + rk_rel_b)
		SaveScript.check_achievements(save_data, {})
		SaveScript.save_data(save_data)
		office_feedback_label.text = "أحسنت! أنجزت «%s» (%s)." % [String(t["title"]), _task_reward_summary(t, save_data)]
		_show_office()
	else:
		task_feedback_label.text = "إجابة غير دقيقة قانونياً — راجع السؤال واختر الرأي السليم."


func _on_upgrade_office() -> void:
	if SaveScript.upgrade_office(save_data):
		SaveScript.check_achievements(save_data, {})
		SaveScript.save_data(save_data)
		office_feedback_label.text = "تمت ترقية مكتبك بنجاح!"
	_show_office()


func _on_toggle_junior() -> void:
	save_data["junior_hired"] = not bool(save_data.get("junior_hired", false))
	SaveScript.save_data(save_data)
	_show_office()


func _on_junior_auto_case() -> void:
	if not SaveScript.is_chapter_unlocked(selected_chapter, int(save_data.get("wins", 0)), int(save_data.get("office_level", 1))):
		return
	var used_map: Dictionary = save_data.get("junior_auto_chapters", {})
	if bool(used_map.get(str(selected_chapter), false)):
		return
	used_map[str(selected_chapter)] = true
	save_data["junior_auto_chapters"] = used_map
	SaveScript.apply_earnings(save_data, 750)
	SaveScript.save_data(save_data)
	office_feedback_label.text = "تولّى المحامي المساعد قضية صغيرة وحقق +750 أتعاب."
	_show_office()


func _on_toggle_consultant() -> void:
	save_data["consultant_hired"] = not bool(save_data.get("consultant_hired", false))
	SaveScript.save_data(save_data)
	_show_office()


# ---------- بطاقات الحلقات (Episode Cards — اختيار القضية) ----------

func _show_select() -> void:
	state = "select"
	_hide_all_screens()
	menu_backdrop.visible = true
	courtroom.visible = false
	crime_scene.visible = false
	office_scene.visible = false
	select_screen.visible = true
	top_case_label.text = "اختر قضية"
	_rebuild_chapter_tabs()
	_rebuild_case_list()
	_update_topbar()


func _rebuild_chapter_tabs() -> void:
	for child in chapter_tabs_box.get_children():
		child.queue_free()
	var wins: int = int(save_data.get("wins", 0))
	var off_lvl: int = int(save_data.get("office_level", 1))
	for ch in SaveScript.CHAPTERS:
		var cid: int = int(ch["id"])
		var unlocked: bool = SaveScript.is_chapter_unlocked(cid, wins, off_lvl)
		var b := _button(String(ch["theme"]) + ("" if unlocked else " (مغلق)"), 72, "primary" if cid == selected_chapter else "normal", 190)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			selected_chapter = cid
			_rebuild_chapter_tabs()
			_rebuild_case_list())
		chapter_tabs_box.add_child(b)


func _rebuild_case_list() -> void:
	for child in select_list.get_children():
		child.queue_free()
	var ch: Dictionary = SaveScript.get_chapter(selected_chapter)
	var wins: int = int(save_data.get("wins", 0))
	var off_lvl: int = int(save_data.get("office_level", 1))
	var ch_unlocked: bool = SaveScript.is_chapter_unlocked(selected_chapter, wins, off_lvl)
	var req_txt: String = "مفتوح" if ch_unlocked else "يتطلب %d انتصارات" % int(ch["req_wins"])
	if not ch_unlocked and off_lvl < int(ch["req_office"]):
		req_txt += " ومكتباً محترماً"
	var arc_p: Dictionary = _chapter_arc_progress(selected_chapter)
	chapter_info_label.text = "%s  •  الخصم: %s  •  %s\n%s (%d/%d قضايا منجزة)" % [String(ch["name"]), String(ch["rival_title"]), req_txt, String(arc_p["title"]), int(arc_p["won"]), int(arc_p["total"])]
	var completed: Dictionary = save_data.get("completed", {})
	var idx_in_ch := 0
	for c in cases:
		if int(c.get("chapter", 1)) != selected_chapter:
			continue
		idx_in_ch += 1
		var unlocked: bool = SaveScript.is_case_unlocked(c, save_data)
		var done: Dictionary = completed.get(c["id"], {})
		var stars_txt: String = ""
		if not done.is_empty():
			var st: int = int(done.get("stars", 0))
			stars_txt = "  " + "★".repeat(st) + "☆".repeat(3 - st)
		var state_txt: String = ""
		if not ch_unlocked:
			state_txt = " — مقفلة"
		elif not unlocked:
			state_txt = " — تتطلب الفوز على مستوى خبير"
		elif bool(c.get("is_major", false)):
			state_txt = " — القضية الكبرى للفصل"
		var pros_badge: String = " [إدانة بالنيابة]" if bool(done.get("prosecutor_won", false)) else ""
		var judge_badge: String = " [حكم عادل]" if bool(done.get("judge_fair_won", false)) else ""
		var train_badge: String = " [تدريب]" if _is_case_already_judged(String(c["id"])) else ""
		var card_txt := "القضية %d: %s%s%s%s%s%s" % [idx_in_ch, String(c["title"]), train_badge, state_txt, pros_badge, judge_badge, stars_txt]
		var b := _button(card_txt, 82, "primary" if bool(c.get("is_major", false)) else "normal")
		b.disabled = not unlocked
		b.pressed.connect(_begin_case_intro.bind(c, idx_in_ch))
		select_list.add_child(b)


# ---------- بداية القضية البطيئة: بطاقة العنوان → المشهد الافتتاحي → مركز التحقيق ----------

func _is_prosecutor_role() -> bool:
	return selected_role == "prosecutor"


func _is_judge_role() -> bool:
	return selected_role == "judge"


func _select_role(role_id: String) -> void:
	if role_id == "prosecutor":
		selected_role = "prosecutor"
	elif role_id == "judge":
		selected_role = "judge"
	else:
		selected_role = "lawyer"
	_sync_role_selector_ui()


func _sync_role_selector_ui() -> void:
	if tc_role_lawyer_btn != null:
		tc_role_lawyer_btn.text = ("• " if selected_role == "lawyer" else "") + "دور المحامي (الدفاع — افتراضي)"
	if tc_role_prosecutor_btn != null:
		tc_role_prosecutor_btn.text = ("• " if _is_prosecutor_role() else "") + "دور وكيل النيابة (إثبات الإدانة)"
	if tc_role_judge_btn != null:
		tc_role_judge_btn.text = ("• " if _is_judge_role() else "") + "دور القاضي (إدارة الجلسة والحكم)"
	if tc_role_desc_label != null:
		if _is_prosecutor_role():
			var pwins: int = int(save_data.get("prosecutor_wins", 0))
			var prk: Dictionary = _prosecutor_rank_info(pwins)
			var nxt_txt: String = _prosecutor_next_rank_text(pwins)
			tc_role_desc_label.text = "الدور المختار: وكيل النيابة | الرتبة: %s (+%d مصداقية، +%d%% زخم) • %s\nالهدف: إثبات الإدانة (الفوز = إدانة كاملة/مخففة | الخسارة = براءة)." % [
				String(prk["name"]), int(prk["cred_bonus"]), int(round(float(prk["mom_bonus"]))), nxt_txt
			]
		elif _is_judge_role():
			var j_fair: int = int(save_data.get("judge_fair_rulings", 0))
			var jrk: Dictionary = _judge_rank_info(j_fair)
			var jmedal: String = (" • وسام ميزان العدالة ✓" if bool(save_data.get("scale_of_justice_medal", false)) else "") + (" • قاضٍ لا يُستأنف عليه ✓" if bool(save_data.get("unappealable_judge_medal", false)) else "")
			tc_role_desc_label.text = "الدور المختار: القاضي | الرتبة: %s (+%d عدالة بداية، +%d%% مكافأة)%s • %s\nالأحكام العادلة: %d (الفوز = حكم عادل مطابق للقواعد | الخسارة = حكم مخالف للقواعد)." % [String(jrk["name"]), int(jrk["fairness_bonus"]), int(round(float(jrk["fee_bonus_mult"]) * 100.0)), jmedal, _judge_next_rank_text(j_fair), j_fair]
		else:
			tc_role_desc_label.text = "الدور المختار: المحامي (افتراضي) — هدفك براءة الموكّل وكشف تناقض شهود الادعاء (الفوز = براءة | الخسارة = إدانة)."


func _prosecutor_rank_info(p_wins: int) -> Dictionary:
	var cur: Dictionary = PROSECUTOR_RANKS[0]
	for rk in PROSECUTOR_RANKS:
		if p_wins >= int(rk["req_wins"]):
			cur = rk
	return cur


func _prosecutor_next_rank_text(p_wins: int) -> String:
	for rk in PROSECUTOR_RANKS:
		var req: int = int(rk["req_wins"])
		if p_wins < req:
			return "الترقية القادمة: %s (عند %d انتصارات نيابة)" % [String(rk["name"]), req]
	return "أعلى رتبة نيابية (نائب عام مساعد)"


func _begin_case_intro(c: Dictionary, num_in_ch: int = 1) -> void:
	current_case = c
	current_case_num_in_ch = num_in_ch
	selected_role = "lawyer"
	obj_inspected_scene = false
	obj_talked_witness = false
	obj_reviewed_evidence = []
	appeal_used = false
	is_appeal_run = false
	inv_inspected = [false, false, false]
	inv_evidence_found = false
	inv_bonus_claimed = false
	major_fee_paid = false
	witness_bribe_count = 0
	witness_bribed = false
	archive_bribed = false
	bribe_scandal_triggered = false
	suppressed_evidence_ids = []
	suppress_attempted = false
	suppress_succeeded = false
	suppress_target_ev = {}
	suppress_target_name = ""
	suppress_ground_used = ""
	suppress_cred_mod = 0
	suppress_momentum_mod = 0.0
	suppress_ruling_text = ""
	client_lie_detected = false
	client_lie_status = "none"
	client_lie_note = ""
	client_lie_selected_ev_id = ""
	logic_board_done = false
	logic_board_passed = false
	logic_board_cards = _build_logic_board_cards(c)
	logic_board_selected_ids = []
	logic_board_note = ""
	is_training_replay = _is_case_already_judged(String(c["id"]))
	active_story_consequence = _active_story_consequence(c)
	var conn: Dictionary = c.get("connected_from", {})
	connected_bonus_active = (not conn.is_empty()) and bool(save_data.get("completed", {}).get(String(conn.get("from_id", "")), {}).get("won", false))

	state = "title_card"
	_hide_all_screens()
	_play_cinematic_fade(0.68)
	menu_backdrop.visible = false
	courtroom.visible = false
	crime_scene.visible = false
	office_scene.update_office(int(save_data.get("office_level", 1)), bool(save_data.get("junior_hired", false)), bool(save_data.get("consultant_hired", false)), int(save_data.get("wins", 0)))
	office_scene.focus_object("case_files")
	office_scene.activate_camera()
	title_card_screen.visible = true
	var ch: Dictionary = SaveScript.get_chapter(int(c.get("chapter", 1)))
	tc_chapter_label.text = "%s  •  القضية %d" % [String(ch["name"]), current_case_num_in_ch]
	var ch_id_intro: int = int(c.get("chapter", 1))
	active_arc_continuity_text = _arc_continuity_line(c)
	ally_evidence_active = (_relationship_tier(_get_relationship_score("witness_allies")) == "حليف")
	rival_hostile_penalty_active = (_relationship_tier(_get_relationship_score("rival_%d" % clampi(ch_id_intro, 1, 5))) == "خصم")
	var rel_tag_tc: String = ""
	if ally_evidence_active:
		rel_tag_tc += "\n• دعم حليف: أُضيفت «مذكرة الشاهد الحليف» إلى ملف أدلتك."
	if rival_hostile_penalty_active:
		rel_tag_tc += "\n• خصم متشدد: منافس الفصل يشدّد الاعتراضات (−2 إضافية عند الخطأ)."
	var train_hdr_tag: String = " [تدريب — حكم القصة مسجَّل نهائياً]" if is_training_replay else ""
	var cons_tc_tag: String = ("\n• " + String(active_story_consequence["intro_note"])) if not active_story_consequence.is_empty() else ""
	tc_title_label.text = String(c["title"]) + train_hdr_tag
	tc_desc_label.text = "الموكل: %s — %s\n%s%s%s" % [String(c["client"]), String(c["charge"]), active_arc_continuity_text, rel_tag_tc, cons_tc_tag]
	_sync_role_selector_ui()
	_update_topbar()


func _start_case_opening_scene() -> void:
	state = "case_opening"
	_hide_all_screens()
	menu_backdrop.visible = true
	dialogue_panel.visible = true
	top_case_label.text = String(current_case["title"])
	var lines: Array = []
	if not active_arc_continuity_text.is_empty():
		lines.append({"s": "assistant", "t": active_arc_continuity_text})
	lines.append({"s": "defendant", "t": "أرجوك يا أستاذ، أنا %s، ومتهم بـ %s." % [String(current_case["client"]), String(current_case["charge"])]})
	lines.append({"s": "assistant", "t": String(current_case["summary"])})
	lines.append({"s": "assistant", "t": String(current_case["background"])})
	if String(current_case["id"]) == "c01" and bool(save_data.get("tutorial_enabled", true)):
		lines.append({"s": "assistant", "t": "درس سريع: سنبدأ بمرحلة التحقيق أولاً — افحص المسرح، تحدث مع الشهود، وراجع الأدلة قبل دخول القاعة."})
	if _is_prosecutor_role():
		lines.append({"s": "prosecutor", "t": "بصفتي وكيل النيابة، سأجمع الأدلة المُدينة وأفكّك دفوع الدفاع لإثبات التهمة «%s» أمام المحكمة." % String(current_case["charge"])})
	elif _is_judge_role():
		lines.append({"s": "judge", "t": "بصفتي رئيس المحكمة، سأفحص ملف القضية بحياد تام لأدير الجلسة وأفصل في الاعتراضات والأدلة وأصدر الحكم العادل."})
	else:
		lines.append({"s": "lawyer", "t": "سأقبل الدفاع عنك. لنبدأ التحقيق ونجمع الحقيقة من جذورها."})
	_play_lines(lines, _show_inv_hub, "case_opening")
	_update_topbar()


func _objectives_done() -> bool:
	return obj_inspected_scene and obj_talked_witness and obj_reviewed_evidence.size() >= 3


func _show_inv_hub() -> void:
	state = "inv_hub"
	_hide_all_screens()
	menu_backdrop.visible = true
	courtroom.visible = false
	crime_scene.visible = false
	inv_hub_screen.visible = true
	top_case_label.text = String(current_case["title"])
	inv_hub_title_label.text = String(current_case["title"])
	var c1: String = "[تم]" if obj_inspected_scene else "[مطلوب]"
	var c2: String = "[تم]" if obj_talked_witness else "[مطلوب]"
	var c3: String = "[تم]" if obj_reviewed_evidence.size() >= 3 else "[%d/3]" % obj_reviewed_evidence.size()
	inv_hub_obj_label.text = "أهداف التحقيق قبل المحاكمة:\n• %s فحص مسرح الجريمة\n• %s التحدث مع الشهود\n• %s مراجعة 3 أدلة في الملف" % [c1, c2, c3]
	if String(current_case["id"]) == "c01" and bool(save_data.get("tutorial_enabled", true)):
		inv_hub_tut_label.text = "توجيه المساعد: أكمل الأهداف الثلاثة أعلاه من الخيارات الكبيرة ليُفتح زر «بدء المحاكمة»."
		inv_hub_tut_label.visible = true
	else:
		inv_hub_tut_label.visible = false
	if inv_hub_client_lie_btn != null:
		if _current_case_has_client_lie():
			if client_lie_status == "confronted_ok":
				inv_hub_client_lie_btn.text = "مراجعة أقوال الموكّل [تم الاعتراف ✓]"
			elif client_lie_detected and client_lie_status == "detected":
				inv_hub_client_lie_btn.text = "⚠ مراجعة أقوال الموكّل (هذا يناقض ما قاله موكّلك!)"
			else:
				inv_hub_client_lie_btn.text = "مراجعة أقوال الموكّل (تحقّق من صدق روايته)"
		else:
			inv_hub_client_lie_btn.text = "مراجعة أقوال الموكّل (متسقة)"
	if inv_hub_logic_btn != null:
		if logic_board_passed:
			inv_hub_logic_btn.text = "لوحة المنطق [تسلسل صحيح ✓ (+8 مصداقية)]"
		elif logic_board_done:
			inv_hub_logic_btn.text = "لوحة المنطق [تمت المراجعة]"
		else:
			inv_hub_logic_btn.text = "لوحة المنطق (تركيب 5 بطاقات زمنية)"
	var ready: bool = _objectives_done()
	inv_hub_trial_btn.disabled = not ready
	inv_hub_trial_btn.text = "4. بدء المحاكمة" if ready else "4. بدء المحاكمة (أكمل أهداف التحقيق أولاً)"
	_update_topbar()


func _show_talk_screen() -> void:
	state = "talk"
	_hide_all_screens()
	menu_backdrop.visible = true
	talk_screen.visible = true
	var w_list_talk: Array = current_case.get("witnesses", [])
	var refuse_last: bool = bool(active_story_consequence.get("witness_refused", false)) and w_list_talk.size() > 1
	talk_detail_label.text = String(active_story_consequence.get("witness_note", "")) if refuse_last else "اختر شاهداً للاستماع إلى أقواله."
	for child in talk_list.get_children():
		child.queue_free()
	var talk_limit: int = w_list_talk.size() - (1 if refuse_last else 0)
	for wi in range(talk_limit):
		var w: Dictionary = w_list_talk[wi] as Dictionary
		var b := _button("%s — %s" % [String(w["name"]), String(w["role"])], 76)
		b.pressed.connect(func() -> void:
			obj_talked_witness = true
			talk_detail_label.text = "%s (%s):\n«%s»" % [String(w["name"]), String(w["role"]), String(w["statement"])])
		talk_list.add_child(b)
	_update_topbar()


func _show_evidence_hub() -> void:
	if sfx != null:
		sfx.play("paper", -8.0)
	state = "ev_hub"
	_hide_all_screens()
	menu_backdrop.visible = true
	evidence_hub_screen.visible = true
	if not suppress_ruling_text.is_empty():
		ev_hub_detail_label.text = suppress_ruling_text
	else:
		ev_hub_detail_label.text = "اختر دليلاً لفحصه ثلاثياً، أو قدّم طعناً تمهيدياً في قبول دليل قبل بدء الجلسة (طعن واحد لكل قضية)."
	for child in ev_hub_list.get_children():
		child.queue_free()
	for e in _current_evidence_list():
		var eid: String = String(e["id"])
		var seen: bool = eid in obj_reviewed_evidence
		var row := HFlowContainer.new()
		row.alignment = FlowContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("h_separation", 10)
		row.add_theme_constant_override("v_separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b := _button(("[تم] " if seen else "") + "معاينة 3D: " + String(e["name"]), 74, "normal", 360)
		b.pressed.connect(func() -> void:
			ev_hub_detail_label.text = "%s:\n%s" % [String(e["name"]), String(e["desc"])]
			_open_evidence_preview(e, false))
		row.add_child(b)
		var sp_lbl: String = "تم الطعن" if suppress_attempted else "طعن بالاستبعاد"
		var sp_b := _button(sp_lbl, 74, "normal" if suppress_attempted else "danger", 185)
		sp_b.disabled = suppress_attempted
		sp_b.pressed.connect(_open_suppress_panel.bind(e))
		row.add_child(sp_b)
		ev_hub_list.add_child(row)
	for did in ev_hub_diff_btns.keys():
		ev_hub_diff_btns[did].text = ("• " if did == selected_diff else "") + String(SaveScript.DIFFICULTIES[did]["name"])
	ev_hub_diff_desc.text = String(SaveScript.DIFFICULTIES[selected_diff]["desc"])
	for sid in ev_hub_style_btns.keys():
		ev_hub_style_btns[sid].text = ("• " if sid == selected_style else "") + String(SaveScript.PLEADING_STYLES[sid]["name"])
	ev_hub_bribe_w_btn.text = "رشوة الشاهد (1500)" if witness_bribe_count == 0 else "رشوة الشاهد مجدداً (تنكشف حتماً)"
	var bar_now: int = int(save_data.get("bar_standing", 55))
	ev_hub_bribe_a_btn.disabled = archive_bribed
	ev_hub_bribe_a_btn.text = "أُضيفت وثيقة الأرشيف" if archive_bribed else ("رشوة الأرشيف (800)" if bar_now >= SaveScript.BRIBE_ARCHIVE_MIN_BAR else "رشوة الأرشيف (تنكشف حتماً)")
	ev_hub_settle_btn.disabled = bool(current_case.get("is_major", false)) or is_training_replay
	_update_topbar()


func _required_contradiction_evidence_ids() -> Array:
	var req_ids: Array = []
	var contras: Array = current_case.get("contradictions", [current_case.get("contradiction", {})])
	for con in contras:
		var cid: String = String(con.get("evidence_id", ""))
		if not cid.is_empty() and not (cid in req_ids):
			req_ids.append(cid)
		if con.has("evidence_chain"):
			for ch_id in con["evidence_chain"]:
				var s_id: String = String(ch_id)
				if not s_id.is_empty() and not (s_id in req_ids):
					req_ids.append(s_id)
	return req_ids


func _classify_suppress_ground(ev: Dictionary) -> String:
	var eid: String = String(ev.get("id", ""))
	if eid in _required_contradiction_evidence_ids():
		return "protected_official"
	var ev_name: String = String(ev.get("name", ""))
	var ev_desc: String = String(ev.get("desc", ""))
	var txt: String = ev_name + " " + ev_desc
	if "شهادة" in txt or "إفادة" in txt or "رواية" in txt or "سماع" in txt or "جارة" in txt or "صاحب" in txt:
		return "hearsay_bias"
	var kind: String = CourtroomScript.classify_exhibit_kind(ev_name, ev_desc)
	if kind in ["digital", "metal", "forensic"] or "بصمات" in txt:
		return "chain_of_custody"
	return "procedural_flaw"


func _open_suppress_panel(ev: Dictionary) -> void:
	if suppress_attempted:
		return
	suppress_target_ev = ev
	suppress_target_name = String(ev.get("name", "الدليل"))
	state = "suppress_motion"
	_hide_all_screens()
	menu_backdrop.visible = true
	suppress_target_label.text = "الدليل محل الطعن: «%s»\nالوصف: %s" % [suppress_target_name, String(ev.get("desc", ""))]
	suppress_rules_label.text = "القاعدة الظاهرة قبل التأكيد (طعن تمهيدي واحد لكل قضية):\n• نجاح الطعن (السبب القانوني المطابق لدليل قابل للاستبعاد): يُستبعد الدليل من ملف القضية ومن المحاكمة، وتنال +8 مصداقية بداية، +10%% زخم، +5 انطباع القاضي، وتعزيزاً للاعتراض والمرافعة الختامية.\n• فشل الطعن (سبب غير مطابق أو دليل رسمي جوهري لا يُستبعد): تتحمل التكلفة المهنية (−8 مصداقية بداية و−8%% زخم) ويبقى الدليل في الملف."
	for child in suppress_box.get_children():
		child.queue_free()
	for g in SUPPRESS_GROUNDS:
		var gid: String = String(g["id"])
		var b := _button("%s — %s" % [String(g["name"]), String(g["hint"])], 76, "normal")
		b.pressed.connect(_resolve_suppress_motion.bind(gid))
		suppress_box.add_child(b)
	suppress_panel.visible = true
	_update_topbar()


func _cancel_suppress_motion() -> void:
	suppress_panel.visible = false
	_show_evidence_hub()


func _resolve_suppress_motion(ground_id: String) -> void:
	if suppress_attempted:
		return
	suppress_panel.visible = false
	suppress_attempted = true
	suppress_ground_used = ground_id
	var expected_ground: String = _classify_suppress_ground(suppress_target_ev)
	var eid: String = String(suppress_target_ev.get("id", ""))
	var g_name: String = ground_id
	for g in SUPPRESS_GROUNDS:
		if String(g["id"]) == ground_id:
			g_name = String(g["name"])
			break
	if expected_ground != "protected_official" and ground_id == expected_ground:
		suppress_succeeded = true
		if not eid.is_empty() and not (eid in suppressed_evidence_ids):
			suppressed_evidence_ids.append(eid)
		if not eid.is_empty() and not (eid in obj_reviewed_evidence):
			obj_reviewed_evidence.append(eid)
		suppress_cred_mod = 8
		suppress_momentum_mod = 10.0
		suppress_ruling_text = "حكم تمهيدي بقبول الطعن (%s): استُبعد الدليل «%s» نهائياً من ملف القضية ومن المحاكمة (+8 مصداقية بداية، +10%% زخم، وتعزيز للاعتراض والمرافعة الختامية)." % [g_name, suppress_target_name]
		if sfx != null:
			sfx.play("gavel", -5.0)
	else:
		suppress_succeeded = false
		suppress_cred_mod = -8
		suppress_momentum_mod = -8.0
		var reason_txt: String = "لأنه دليل رسمي جوهري لا يجوز استبعاده من ملف الدعوى" if expected_ground == "protected_official" else "لعدم مطابقة السبب القانوني المختار لطبيعة الدليل"
		suppress_ruling_text = "حكم تمهيدي برفض الطعن (%s) في «%s» %s. تحمّل الدفاع التكلفة المهنية (−8 مصداقية بداية و−8%% زخم) وبقي الدليل في المحاكمة." % [g_name, suppress_target_name, reason_txt]
		if sfx != null:
			sfx.play("gavel", -4.0)
	_show_evidence_hub()


# ---------- فحص مسرح الجريمة 3D ----------

func _start_investigation() -> void:
	state = "investigate"
	_hide_all_screens()
	menu_backdrop.visible = false
	courtroom.visible = false
	office_scene.visible = false
	var hotspots: Array = current_case.get("investigation_hotspots", [])
	var ch_id: int = int(current_case.get("chapter", 1))
	crime_scene.setup_scene(ch_id, hotspots)
	for k in range(3):
		if k < inv_inspected.size() and bool(inv_inspected[k]):
			crime_scene.set_spot_inspected(k, true)
	crime_scene.activate_camera()
	investigate_panel.visible = true
	top_case_label.text = "مسرح الجريمة — %s" % crime_scene.get_chapter_theme_name(ch_id)
	for i in range(mini(inv_spot_buttons.size(), hotspots.size())):
		inv_spot_buttons[i].text = ("تم: " if inv_inspected[i] else "") + String(hotspots[i]["label"])
	inv_clue_label.text = "%s\nاضغط على أي نقطة لفحص الأدلة المرئية في المشهد." % crime_scene.get_chapter_atmosphere_desc(ch_id)
	_update_inv_status()
	_update_topbar()


func _inspect_hotspot(idx: int) -> void:
	var hotspots: Array = current_case.get("investigation_hotspots", [])
	if idx < 0 or idx >= hotspots.size():
		return
	if sfx != null:
		sfx.play("paper", -7.0)
	crime_scene.focus_spot(idx)
	crime_scene.set_spot_inspected(idx, true)
	inv_inspected[idx] = true
	obj_inspected_scene = true
	inv_spot_buttons[idx].text = "تم: " + String(hotspots[idx]["label"])
	var vis_detail: String = crime_scene.get_spot_visual_detail(idx)
	var prefix_vis: String = ("المعاينة البصرية: %s\n" % vis_detail) if not vis_detail.is_empty() else ""
	inv_clue_label.text = "%s%s: %s" % [prefix_vis, String(hotspots[idx]["label"]), String(hotspots[idx]["clue"])]
	if inv_inspected[0] and inv_inspected[1] and inv_inspected[2] and not inv_evidence_found:
		inv_evidence_found = true
		inv_clue_label.text += "\nعُثر على دليل إضافي: «%s»!" % String(current_case["investigation_evidence"]["name"])
	_update_inv_status()


func _update_inv_status() -> void:
	var done := 0
	for v in inv_inspected:
		if v:
			done += 1
	inv_status_label.text = "النقاط المفحوصة: %d / 3" % done


# ---------- الرشوة والتسوية ----------

func _ask_bribe_witness() -> void:
	var will_expose: bool = SaveScript.will_witness_bribe_expose(witness_bribe_count)
	var msg: String = "هذه المرة الثانية وستنكشف حتماً!" if will_expose else "ستنجح المرة الأولى (+20 مصداقية، −8 نقابة) وتكرارها ينكشف حتماً."
	_show_confirm("رشوة الشاهد (1500):\n" + msg, _do_bribe_witness)


func _do_bribe_witness() -> void:
	if not SaveScript.spend_money(save_data, SaveScript.BRIBE_WITNESS_COST):
		ev_hub_detail_label.text = "المال غير كافٍ (تحتاج 1500)."
		return
	if SaveScript.will_witness_bribe_expose(witness_bribe_count):
		_trigger_bribe_scandal("حاولت رشوة الشاهد نفسه مرتين فانكشف الأمر!")
		return
	witness_bribe_count += 1
	witness_bribed = true
	save_data["bar_standing"] = clampi(int(save_data.get("bar_standing", 55)) - 8, 0, 100)
	SaveScript.save_data(save_data)
	_show_evidence_hub()


func _ask_bribe_archive() -> void:
	var bar_now: int = int(save_data.get("bar_standing", 55))
	var msg: String = "مكانتك لدى النقابة أقل من 50 وستنكشف حتماً!" if bar_now < SaveScript.BRIBE_ARCHIVE_MIN_BAR else "ستحصل على وثيقة سرية إضافية (−8 نقابة)."
	_show_confirm("رشوة الأرشيف (800):\n" + msg, _do_bribe_archive)


func _do_bribe_archive() -> void:
	if not SaveScript.spend_money(save_data, SaveScript.BRIBE_ARCHIVE_COST):
		ev_hub_detail_label.text = "المال غير كافٍ (تحتاج 800)."
		return
	if SaveScript.will_archive_bribe_expose(int(save_data.get("bar_standing", 55))):
		_trigger_bribe_scandal("مكانتك لدى النقابة أقل من 50 فانكشفت رشوة الأرشيف!")
		return
	archive_bribed = true
	save_data["bar_standing"] = clampi(int(save_data.get("bar_standing", 55)) - 8, 0, 100)
	SaveScript.save_data(save_data)
	_show_evidence_hub()


func _trigger_bribe_scandal(reason: String) -> void:
	bribe_scandal_triggered = true
	save_data["rep"] = clampi(int(save_data.get("rep", 50)) - 20, 0, 100)
	save_data["bar_standing"] = clampi(int(save_data.get("bar_standing", 55)) - 15, 0, 100)
	save_data["public_opinion"] = clampi(int(save_data.get("public_opinion", 50)) - 10, 0, 100)
	var money: int = int(save_data.get("money", 0))
	if money >= SaveScript.BRIBE_SCANDAL_FINE:
		save_data["money"] = money - SaveScript.BRIBE_SCANDAL_FINE
	else:
		save_data["debt"] = int(save_data.get("debt", 0)) + (SaveScript.BRIBE_SCANDAL_FINE - money)
		save_data["money"] = 0
	save_data["losses"] = int(save_data.get("losses", 0)) + 1
	save_data["win_streak"] = 0
	SaveScript.save_data(save_data)
	state = "verdict"
	_hide_all_screens()
	menu_backdrop.visible = true
	verdict_screen.visible = true
	verdict_title_label.text = "فضيحة رشوة!"
	verdict_title_label.add_theme_color_override("font_color", COL_RED)
	verdict_body_label.text = reason + "\nخسارة فورية • −20 سمعة • −15 نقابة • −10 رأي عام • غرامة 3000."
	verdict_review_label.text = _build_post_verdict_review()
	verdict_appeal_button.visible = false
	verdict_next_button.visible = false
	if verdict_press_btn != null:
		verdict_press_btn.visible = false
	_update_topbar()


func _ask_settlement() -> void:
	var half_fee: int = int(SaveScript.DIFFICULTIES[selected_diff]["base_fee"] / 2)
	_show_confirm("تسوية خارج المحكمة: تكسب +%d فوراً دون دخول الجلسة، بلا نجوم أو سمعة." % half_fee, _do_settlement)


func _do_settlement() -> void:
	if is_training_replay:
		return
	var half_fee: int = int(SaveScript.DIFFICULTIES[selected_diff]["base_fee"] / 2)
	SaveScript.apply_earnings(save_data, half_fee)
	SaveScript.advance_week(save_data)
	SaveScript.save_data(save_data)
	state = "verdict"
	_hide_all_screens()
	menu_backdrop.visible = true
	verdict_screen.visible = true
	verdict_title_label.text = "تمت التسوية"
	verdict_body_label.text = "أُغلقت القضية بتسوية خارج المحكمة (+%d أتعاب)." % half_fee
	verdict_review_label.text = ""
	verdict_appeal_button.visible = false
	verdict_next_button.visible = false
	if verdict_press_btn != null:
		verdict_press_btn.visible = false
	_update_topbar()


# ---------- المحاكمة ----------

func _on_start_trial_pressed() -> void:
	if bool(current_case.get("is_major", false)) and not major_fee_paid:
		var maj_fee: int = SaveScript.effective_major_fee(int(save_data.get("bar_standing", 55)))
		if not SaveScript.spend_money(save_data, maj_fee):
			inv_hub_tut_label.text = "تحتاج إلى %d رسوم تحضير لهذه القضية الكبرى." % maj_fee
			inv_hub_tut_label.visible = true
			return
		major_fee_paid = true
		SaveScript.save_data(save_data)
	_start_trial(current_case)


func _start_trial(c: Dictionary) -> void:
	current_case = c
	var d: Dictionary = SaveScript.DIFFICULTIES[selected_diff]
	var st: Dictionary = SaveScript.PLEADING_STYLES[selected_style]
	var pub_bonus: int = SaveScript.judge_mood_bonus(int(save_data.get("public_opinion", 50)))
	var bar_bonus: int = SaveScript.bar_cred_bonus(int(save_data.get("bar_standing", 55)))
	var cons_bonus: int = 5 if (bool(save_data.get("consultant_hired", false)) and (selected_diff == "hard" or selected_diff == "expert")) else 0
	var conn_bonus: int = 10 if connected_bonus_active else 0
	var prec_bonus: int = SaveScript.precedent_cred_bonus(save_data)
	var judge_rel_bonus: int = 5 if _relationship_tier(_get_relationship_score("judge_chief")) == "حليف" else 0
	var pros_rk_info: Dictionary = _prosecutor_rank_info(int(save_data.get("prosecutor_wins", 0)))
	var pros_rk_cred: int = int(pros_rk_info["cred_bonus"]) if _is_prosecutor_role() else 0
	prosecutor_prep_cred_applied = 0
	prosecutor_prep_mom_applied = 0.0
	prosecutor_prep_task_title = ""
	var medal_cred_bonus: int = (3 if (_is_prosecutor_role() and bool(save_data.get("prosecutor_undefeated_medal", false))) else 0) + (5 if bool(save_data.get("golden_office_rep_medal", false)) else 0)
	if _is_prosecutor_role():
		prosecutor_prep_cred_applied = int(save_data.get("prosecutor_prep_cred", 0))
		prosecutor_prep_mom_applied = float(save_data.get("prosecutor_prep_momentum", 0.0))
		prosecutor_prep_task_title = String(save_data.get("prosecutor_prep_last_title", ""))
		if prosecutor_prep_cred_applied > 0 or prosecutor_prep_mom_applied > 0.0:
			save_data["prosecutor_prep_cred"] = 0
			save_data["prosecutor_prep_momentum"] = 0.0
			save_data["prosecutor_prep_last_title"] = ""
	var client_lie_cred_mod: int = CLIENT_LIE_CONFRONT_OK_CRED if client_lie_status == "confronted_ok" else (CLIENT_LIE_CONFRONT_BAD_CRED if client_lie_status == "confronted_wrong" else 0)
	var client_lie_trust_mod: int = CLIENT_LIE_CONFRONT_OK_TRUST if client_lie_status == "confronted_ok" else (CLIENT_LIE_CONFRONT_BAD_TRUST if client_lie_status == "confronted_wrong" else 0)
	var logic_cred_mod: int = (LOGIC_BOARD_OK_CRED if logic_board_passed else LOGIC_BOARD_BAD_CRED) if logic_board_done else 0
	var logic_mom_mod: float = LOGIC_BOARD_OK_MOM if (logic_board_done and logic_board_passed) else 0.0
	credibility = clampi(int(d["start_cred"]) + int(st["start_cred"]) + pub_bonus + bar_bonus + cons_bonus + conn_bonus + prec_bonus + suppress_cred_mod + judge_rel_bonus + pros_rk_cred + prosecutor_prep_cred_applied + medal_cred_bonus + client_lie_cred_mod + logic_cred_mod + (20 if witness_bribed else 0), 20, 100)
	witness_cred = 60 if witness_bribed else 100
	office_prep_trust_applied = int(save_data.get("office_prep_trust", 0))
	office_prep_momentum_applied = float(save_data.get("office_prep_momentum", 0.0))
	office_prep_task_title = String(save_data.get("office_prep_last_title", ""))
	if office_prep_trust_applied > 0 or office_prep_momentum_applied > 0.0:
		save_data["office_prep_trust"] = 0
		save_data["office_prep_momentum"] = 0.0
		save_data["office_prep_last_title"] = ""
	var client_rel_mod: int = 10 if _relationship_tier(_get_relationship_score("client_network")) == "حليف" else (-10 if _relationship_tier(_get_relationship_score("client_network")) == "خصم" else 0)
	client_trust = clampi(100 + office_prep_trust_applied + client_rel_mod + client_lie_trust_mod, 20, 120)
	exposed_indices = []
	required_contradictions = c.get("contradictions", [c["contradiction"]]).size()
	asked = []
	transcript_entries = []
	hints_left = int(d["hints"]) + (1 if bool(save_data.get("junior_hired", false)) else 0)
	pending_question = {}
	chain_selected_ids = []
	objection_linking_mode = false
	challenged_statement_text = ""
	_clear_world_exhibit()
	if courtroom != null and courtroom.has_method("reset_verdict_ceremony"):
		courtroom.reset_verdict_ceremony()
	pending_reveal_text = ""
	testimony_idx = 0
	objection_hit_this_trial = false
	chain_solved_this_trial = false
	inv_bonus_claimed = false
	surprise_triggered = false
	selected_tone = _default_tone_for_style(selected_style)
	var wit_rel_mom: float = -5.0 if _relationship_tier(_get_relationship_score("witness_allies")) == "خصم" else 0.0
	var pros_rk_mom: float = float(pros_rk_info["mom_bonus"]) if _is_prosecutor_role() else 0.0
	momentum_tone_bonus = clampf(suppress_momentum_mod + office_prep_momentum_applied + wit_rel_mom + pros_rk_mom + prosecutor_prep_mom_applied + logic_mom_mod, -15.0, 20.0)
	opening_interject_used = false
	closing_interject_used = false
	prosecutor_interrupted_trial = false
	judge_interrupted_closing = false
	interruption_count = 0
	interruption_success_count = 0
	synergy_hits_count = 0
	tone_usage_counts = {"calm": 0, "firm": 0, "dramatic": 0}
	active_interruption = {}
	interruption_resume_cb = Callable()
	interruption_resume_state = ""
	current_dialogue_phase = "opening"
	closing_cards = []
	closing_selected_ids = []
	closing_builder_done = false
	closing_builder_passed = false
	closing_builder_tone_used = ""
	second_witness_summoned = false
	confrontation_done = false
	confrontation_passed = false
	confrontation_tone_used = ""
	confrontation_points = []
	procedural_objections_attempted = 0
	procedural_objections_sustained = 0
	procedural_objection_lines = []
	objection_grounds_sustained = []
	last_ending_id = "full_conviction"
	last_ending_data = {}
	counter_objections_total = 0
	counter_objections_won = 0
	counter_objection_ground = ""
	counter_objection_resume_state = ""
	counter_objection_triggered_lines = []
	indictment_done = false
	indictment_pillar = ""
	prosecutor_witness_done = false
	prosecutor_witness_passed = false
	prosecutor_witness_data = {}
	prosecutor_expert_done = false
	prosecutor_expert_passed = false
	judge_stage_idx = 0
	var jrk_st: Dictionary = _judge_rank_info(int(save_data.get("judge_fair_rulings", 0)))
	var j_medal_b: int = 5 if bool(save_data.get("scale_of_justice_medal", false)) else 0
	var j_unapp_b: int = 6 if bool(save_data.get("unappealable_judge_medal", false)) else 0
	var j_gold_off_b: int = 5 if bool(save_data.get("golden_office_rep_medal", false)) else 0
	judge_fairness_score = clampi(25 + int(jrk_st["fairness_bonus"]) + j_medal_b + j_unapp_b + j_gold_off_b, 0, 100)
	judge_sentence_tier = ""
	judge_prestige = clampi(60 + (5 if bool(save_data.get("unappealable_judge_medal", false)) else 0), 0, 100)
	judge_prestige_warning_count = 0
	judge_prestige_warning_text = ""
	judge_question_biased = false
	judge_last_appeal_review = {}
	judge_objection_sustained = false
	judge_evidence_admitted = true
	judge_question_neutral = false
	judge_final_verdict_choice = ""
	judge_decisions_log = []

	menu_backdrop.visible = false
	crime_scene.visible = false
	office_scene.visible = false
	var main_w_idx: int = int(c.get("contradiction", {}).get("witness", 0))
	var main_w: Dictionary = c.get("witnesses", [{}])[clampi(main_w_idx, 0, c.get("witnesses", [{}]).size() - 1)]
	courtroom.configure_trial_cast(int(c.get("chapter", 1)), String(main_w.get("name", "")), String(main_w.get("role", "")), String(c.get("client", "")), bool(c.get("is_major", false)), is_appeal_run, int(save_data.get("wins", 0)))
	courtroom.activate_camera()
	courtroom.set_witness_stressed(false)
	courtroom.set_expression("witness", "nervous" if witness_bribed else "confident")
	courtroom.set_lawyer_tone(selected_tone)
	if suppress_attempted:
		if suppress_succeeded:
			courtroom.adjust_courtroom_mood(5, 12)
			courtroom.adjust_jury_lean(5)
		else:
			courtroom.adjust_courtroom_mood(-4, -6)
			courtroom.adjust_jury_lean(-4)
	_sync_tone_button()

	_hide_all_screens()
	dialogue_panel.visible = true
	top_case_label.text = String(c["title"])
	_update_topbar()

	var open_lines: Array = []
	for ln in c.get("opening", []):
		open_lines.append(ln)
	if suppress_attempted and not suppress_ruling_text.is_empty():
		open_lines.insert(1 if open_lines.size() >= 1 else 0, {"s": "judge", "t": "إثبات تمهيدي في محضر الجلسة: %s" % suppress_ruling_text})
		transcript_entries.append("[الطعن في قبول الأدلة: %s]" % suppress_ruling_text)
	var role_tr_name: String = "القاضي (إدارة الجلسة والحكم العادل)" if _is_judge_role() else ("وكيل النيابة (إثبات الإدانة)" if _is_prosecutor_role() else "محامي الدفاع (إثبات البراءة)")
	transcript_entries.append("[دور الجلسة: %s]" % role_tr_name)
	if bool(save_data.get("golden_office_rep_medal", false)):
		transcript_entries.append("[وسام سمعة المكتب الذهبية: +5 عدالة/مصداقية بداية دائمة]")
	if not active_arc_continuity_text.is_empty():
		transcript_entries.append("[القوس القصصي: %s]" % active_arc_continuity_text)
	if ally_evidence_active:
		transcript_entries.append("[علاقات المكتب: قدّم الشاهد الحليف «مذكرة الشاهد الحليف» إلى ملف الدعوى]")
	if prosecutor_prep_cred_applied > 0 or prosecutor_prep_mom_applied > 0.0:
		transcript_entries.append("[تحضير مكتب النيابة (%s): +%d مصداقية | +%d%% زخم اتهام]" % [
			prosecutor_prep_task_title if not prosecutor_prep_task_title.is_empty() else "مهام النيابة",
			prosecutor_prep_cred_applied, int(round(prosecutor_prep_mom_applied))
		])
	if office_prep_momentum_applied > 0.0 or office_prep_trust_applied > 0:
		transcript_entries.append("[تجهيز المكتب (%s): +%d%% زخم بداية | +%d ثقة موكّل]" % [
			office_prep_task_title if not office_prep_task_title.is_empty() else "مهام المكتب",
			int(round(office_prep_momentum_applied)), office_prep_trust_applied
		])
	if is_appeal_run:
		open_lines.append({"s": "judge", "t": "جلسة استئناف: قُبل الدليل الجديد «%s»." % String(c["appeal_evidence"]["name"])})
	if sfx != null:
		sfx.play("gavel", -4.0)
	var post_open_cb: Callable = _open_judge_stage if _is_judge_role() else (_open_indictment_panel if _is_prosecutor_role() else _start_oath)
	_play_lines(open_lines, post_open_cb, "dialogue")


func _open_indictment_panel() -> void:
	state = "indictment"
	current_dialogue_phase = "indictment"
	dialogue_panel.visible = false
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	var prk: Dictionary = _prosecutor_rank_info(int(save_data.get("prosecutor_wins", 0)))
	var ev_names: Array = []
	for e in _current_evidence_list():
		ev_names.append("«%s»" % String(e.get("name", "")))
	indictment_title_label.text = "لائحة الاتهام الرسمية — %s" % String(prk["name"])
	indictment_body_label.text = "المتهم: %s | التهمة: %s\nالأدلة المُدينة في ملف النيابة: %s\nاختر ركيزة لائحة الاتهام قبل بدء الاستجواب (كل ركيزة تمنح مكافأة حتمية وتتناغم مع خبير أو شاهد النيابة):" % [
		String(current_case.get("client", "المتهم")),
		String(current_case.get("charge", "")),
		"، ".join(ev_names)
	]
	for child in indictment_box.get_children():
		child.queue_free()
	var pillars := [
		{"id": "primary_evidence", "label": "الركيزة المادية: تأسيس الاتهام على الدليل القاطع (+6 مصداقية، +6% زخم، وتناغم +3 مع خبير النيابة)"},
		{"id": "witness_focus", "label": "الركيزة الشهادية: تفنيد رواية الدفاع عبر شهود الإثبات (+5 مصداقية، +7% زخم، وتناغم +3 مع شاهد النيابة)"},
		{"id": "procedural_strict", "label": "الركيزة الإجرائية: ضبط القاعة وحصر دفوع الدفاع (+4 مصداقية، +4% زخم، +5 انطباع القاضي)"},
	]
	for pl in pillars:
		var b := _button(String(pl["label"]), 76, "primary" if String(pl["id"]) == "primary_evidence" else "normal")
		b.pressed.connect(_resolve_indictment.bind(String(pl["id"])))
		indictment_box.add_child(b)
	indictment_panel.visible = true
	_update_topbar()


func _resolve_indictment(pillar_id: String) -> void:
	indictment_panel.visible = false
	dialogue_panel.visible = true
	indictment_done = true
	indictment_pillar = pillar_id
	var c_add: int = 6 if pillar_id == "primary_evidence" else (5 if pillar_id == "witness_focus" else 4)
	var m_add: float = 6.0 if pillar_id == "primary_evidence" else (7.0 if pillar_id == "witness_focus" else 4.0)
	var j_add: int = 5 if pillar_id == "procedural_strict" else 3
	credibility = clampi(credibility + c_add, 0, 100)
	momentum_tone_bonus = clampf(momentum_tone_bonus + m_add, -15.0, 20.0)
	if courtroom != null:
		courtroom.adjust_courtroom_mood(j_add, 0)
		courtroom.adjust_jury_lean(4)
	var p_ar: String = "الركيزة المادية" if pillar_id == "primary_evidence" else ("الركيزة الشهادية" if pillar_id == "witness_focus" else "الركيزة الإجرائية")
	transcript_entries.append("[لائحة الاتهام الرسمية (%s): +%d مصداقية | +%d%% زخم اتهام]" % [p_ar, c_add, int(round(m_add))])
	_start_oath()


func _build_prosecutor_witness_data(c: Dictionary) -> Dictionary:
	var ch_id: int = clampi(int(c.get("chapter", 1)), 1, 5)
	var pw_names := {
		1: "المفتش رائد العلي (مباحث السرقات)",
		2: "المدقّقة هدى الشمري (الرقابة المالية)",
		3: "الضابط مازن القحطاني (المعاينة الميدانية)",
		4: "المحقّق سيف الدوسري (أمن البيانات والموانئ)",
		5: "المستشار فهد المنصور (تحقيقات النيابة العليا)",
	}
	var ev_id: String = String(c.get("contradiction", {}).get("evidence_id", ""))
	var ev_name: String = _evidence_name_by_id(ev_id)
	var def_w: Dictionary = _get_primary_witness()
	var def_w_name: String = String(def_w.get("name", "شاهد الدفاع"))
	var hint_txt: String = String(c.get("contradiction", {}).get("hint", "ثغرة زمنية ومادية واضحة في رواية الدفاع."))
	var points := [
		{"id": "pw_core_clash", "correct": true, "label": "تناقض مباشر مع شاهد الدفاع «%s» بدعم «%s»: %s" % [def_w_name, ev_name, hint_txt]},
		{"id": "pw_style", "correct": false, "label": "اختلاف طريقة سرد الجمل وطول الإجابة بين شاهد النيابة وشاهد الدفاع."},
		{"id": "pw_time_minor", "correct": false, "label": "اختلاف موعد وصول شاهد النيابة إلى باب المحكمة قبل الجلسة."},
	]
	return {
		"name": String(pw_names.get(ch_id, pw_names[1])),
		"statement": "بصفتي شاهد الإثبات في قضية «%s»، أؤكد أن الدليل الرسمي «%s» يثبت زيف رواية شاهد الدفاع «%s»." % [String(c.get("title", "")), ev_name, def_w_name],
		"points": points,
	}


func _open_prosecutor_witness_panel() -> void:
	if prosecutor_witness_done:
		return
	state = "prosecutor_witness_choice"
	choices_panel.visible = false
	dialogue_panel.visible = false
	prosecutor_witness_data = _build_prosecutor_witness_data(current_case)
	var syn_txt: String = " (+3 تناغم الركيزة الشهادية)" if indictment_pillar == "witness_focus" else ""
	prosecutor_witness_title_label.text = "شاهد النيابة — %s" % String(prosecutor_witness_data["name"])
	prosecutor_witness_body_label.text = "شهادة الإثبات: «%s»\nالقاعدة الظاهرة: اختر نقطة التناقض الحقيقية مع شاهد الدفاع (+10 مصداقية%s، +12%% زخم اتهام، −30%% مصداقية شاهد الدفاع) | الاختيار الخاطئ: −6 مصداقية و−7%% زخم." % [String(prosecutor_witness_data["statement"]), syn_txt]
	for child in prosecutor_witness_box.get_children():
		child.queue_free()
	for pt in prosecutor_witness_data["points"]:
		var b := _button(String(pt["label"]), 76, "normal")
		b.pressed.connect(_resolve_prosecutor_witness.bind(String(pt["id"])))
		prosecutor_witness_box.add_child(b)
	prosecutor_witness_panel.visible = true
	_update_topbar()


func _resolve_prosecutor_witness(pid: String) -> void:
	prosecutor_witness_panel.visible = false
	dialogue_panel.visible = true
	prosecutor_witness_done = true
	var is_ok: bool = (pid == "pw_core_clash")
	prosecutor_witness_passed = is_ok
	var pw_name: String = String(prosecutor_witness_data.get("name", "شاهد النيابة"))
	if is_ok:
		var gain: int = 10 + (3 if indictment_pillar == "witness_focus" else 0)
		credibility = clampi(credibility + gain, 0, 100)
		witness_cred = maxi(0, witness_cred - 30)
		momentum_tone_bonus = clampf(momentum_tone_bonus + 12.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(6, 0)
			courtroom.adjust_jury_lean(8)
			courtroom.trigger_nod("judge")
		var rec_pw: String = "[شاهد النيابة (%s) — إثبات التناقض مع الدفاع | +%d مصداقية | +12%% زخم اتهام]" % [pw_name, gain]
		transcript_entries.append(rec_pw)
		_play_lines([{"s": "prosecutor", "t": "شهادة %s أسقطت رواية شاهد الدفاع أمام هيئة المحكمة!\n%s" % [pw_name, rec_pw]}], _back_to_choices, "dialogue")
	else:
		credibility = clampi(credibility - 6, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus - 7.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(-4, 0)
		transcript_entries.append("[شاهد النيابة (%s) — نقطة غير جوهرية (−6 مصداقية)]" % pw_name)
		_play_lines([{"s": "judge", "t": "نبّه القاضي النيابة: «هذه النقطة لا تنقض شهادة الدفاع جوهرياً (−6 مصداقية).»"}], _back_to_choices, "dialogue")
	_update_topbar()


func _open_prosecutor_expert_panel() -> void:
	if prosecutor_expert_done:
		return
	state = "prosecutor_expert_choice"
	choices_panel.visible = false
	dialogue_panel.visible = false
	var ch_id: int = clampi(int(current_case.get("chapter", 1)), 1, 5)
	var ex: Dictionary = PROSECUTOR_EXPERTS[ch_id]
	var syn_txt: String = " (+3 تناغم الركيزة المادية)" if indictment_pillar == "primary_evidence" else ""
	prosecutor_expert_title_label.text = "خبير النيابة — %s" % String(ex["name"])
	prosecutor_expert_body_label.text = "التخصص المعتمد لهذه القضية: %s\nالقاعدة الظاهرة: وجّه للخبير سؤال الفحص المطابق لتخصصه (+11 مصداقية%s، +12%% زخم اتهام، +8 ميل محلفين) | سؤال خارج التخصص: −6 مصداقية و−6%% زخم." % [String(ex["specialty_ar"]), syn_txt]
	for child in prosecutor_expert_box.get_children():
		child.queue_free()
	var opts := [
		{"id": String(ex["specialty"]), "label": "طلب التقرير الفني المعتمد: %s" % String(ex["specialty_ar"])},
		{"id": "wrong_specialty", "label": "طلب تقييم نفسي شخصي لنوايا المتهم خارج نطاق الأدلة المادية"},
		{"id": "wrong_finance", "label": "طلب تقدير قيمة أتعاب محامي الدفاع في هذه الجلسة"},
	]
	for o in opts:
		var b := _button(String(o["label"]), 76, "normal")
		b.pressed.connect(_resolve_prosecutor_expert.bind(String(o["id"])))
		prosecutor_expert_box.add_child(b)
	prosecutor_expert_panel.visible = true
	_update_topbar()


func _resolve_prosecutor_expert(spec_id: String) -> void:
	prosecutor_expert_panel.visible = false
	dialogue_panel.visible = true
	prosecutor_expert_done = true
	var ch_id: int = clampi(int(current_case.get("chapter", 1)), 1, 5)
	var ex: Dictionary = PROSECUTOR_EXPERTS[ch_id]
	var is_ok: bool = (spec_id == String(ex["specialty"]))
	prosecutor_expert_passed = is_ok
	if is_ok:
		var gain: int = 11 + (3 if indictment_pillar == "primary_evidence" else 0)
		credibility = clampi(credibility + gain, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus + 12.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(6, 0)
			courtroom.adjust_jury_lean(8)
			courtroom.trigger_nod("judge")
		var rec_pe: String = "[شهادة خبير النيابة (%s) | +%d مصداقية | +12%% زخم اتهام]" % [String(ex["name"]), gain]
		transcript_entries.append(rec_pe)
		_play_lines([{"s": "prosecutor", "t": "تقرير %s: «%s»\n%s" % [String(ex["name"]), String(ex["report"]), rec_pe]}], _back_to_choices, "dialogue")
	else:
		credibility = clampi(credibility - 6, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus - 6.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(-4, 0)
		transcript_entries.append("[رفض سؤال خبير النيابة — خارج التخصص (−6 مصداقية)]")
		_play_lines([{"s": "judge", "t": "رفض القاضي توجيه السؤال للخبير: «هذا السؤال خارج تخصص الخبير المعتمد (−6 مصداقية).»"}], _back_to_choices, "dialogue")
	_update_topbar()


func _judge_rank_info(fair_count: int) -> Dictionary:
	var cur: Dictionary = JUDGE_RANKS[0]
	for rk in JUDGE_RANKS:
		if fair_count >= int(rk["req_fair"]):
			cur = rk
	return cur


func _judge_next_rank_text(fair_count: int) -> String:
	for rk in JUDGE_RANKS:
		var req: int = int(rk["req_fair"])
		if fair_count < req:
			return "الترقية القادمة: %s (عند %d أحكام عادلة)" % [String(rk["name"]), req]
	return "أعلى رتبة قضائية (قاضٍ بالمحكمة العليا)"


func _record_judge_career_result(ending_id: String) -> void:
	if ending_id == "judge_exemplary_ruling":
		save_data["judge_exemplary_rulings"] = int(save_data.get("judge_exemplary_rulings", 0)) + 1
		save_data["judge_fair_rulings"] = int(save_data.get("judge_fair_rulings", 0)) + 1
	elif ending_id == "judge_fair_ruling":
		save_data["judge_fair_only_rulings"] = int(save_data.get("judge_fair_only_rulings", 0)) + 1
		save_data["judge_fair_rulings"] = int(save_data.get("judge_fair_rulings", 0)) + 1
	else:
		save_data["judge_unfair_rulings"] = int(save_data.get("judge_unfair_rulings", 0)) + 1
	if int(save_data.get("judge_fair_rulings", 0)) >= 10:
		save_data["scale_of_justice_medal"] = true
	var is_clean_appeal: bool = (not bool(judge_last_appeal_review.get("appealable", false))) and (ending_id == "judge_exemplary_ruling" or ending_id == "judge_fair_ruling")
	if is_clean_appeal:
		var ust: int = int(save_data.get("judge_unappealable_streak", 0)) + 1
		save_data["judge_unappealable_streak"] = ust
		save_data["judge_best_unappealable_streak"] = maxi(int(save_data.get("judge_best_unappealable_streak", 0)), ust)
		if ust >= 5:
			save_data["unappealable_judge_medal"] = true
	else:
		save_data["judge_unappealable_streak"] = 0


func _build_press_headline_entry(ending_id: String, case_dict: Dictionary) -> Dictionary:
	var spec: Dictionary = PRESS_HEADLINES.get(ending_id, PRESS_HEADLINES["full_conviction"])
	var ch_num: int = clampi(int(case_dict.get("chapter", 1)), 1, 5)
	var tier_key: String = "early" if ch_num <= 2 else ("mid" if ch_num <= 4 else "late")
	var c_title: String = String(case_dict.get("title", "القضية"))
	var headline_txt: String = String(spec[tier_key]) % c_title
	var wk_num: int = maxi(1, int(save_data.get("week", 1)))
	var rep_d: int = int(spec["rep_delta"])
	var pub_d: int = int(spec["pub_delta"])
	var rel_d: int = int(spec["rel_delta"])
	return {
		"paper": String(spec["paper"]),
		"headline": headline_txt,
		"case_id": String(case_dict.get("id", "")),
		"case_title": c_title,
		"chapter": ch_num,
		"week": wk_num,
		"date_ar": "الأسبوع %d — الفصل %d" % [wk_num, ch_num],
		"ending_id": ending_id,
		"ending_title": String(last_ending_data.get("title", ending_id)),
		"rep_delta": rep_d,
		"pub_delta": pub_d,
		"rel_delta": rel_d,
	}


func _record_press_headline(ending_id: String, case_dict: Dictionary) -> Dictionary:
	var entry: Dictionary = _build_press_headline_entry(ending_id, case_dict)
	var rep_d: int = int(entry["rep_delta"])
	var pub_d: int = int(entry["pub_delta"])
	var rel_d: int = int(entry["rel_delta"])
	save_data["rep"] = clampi(int(save_data.get("rep", 50)) + rep_d, 0, 100)
	save_data["public_opinion"] = clampi(int(save_data.get("public_opinion", 50)) + pub_d, 0, 100)
	if rel_d != 0:
		_adjust_relationship("client_network", rel_d)
	var arch: Array = save_data.get("press_archive", [])
	arch.append(entry)
	save_data["press_archive"] = arch
	last_press_entry = entry
	var rs: String = "+" if rep_d >= 0 else ""
	var ps: String = "+" if pub_d >= 0 else ""
	var rls: String = "+" if rel_d >= 0 else ""
	transcript_entries.append("[%s — %s: «%s» | الأثر الصحفي: سمعة %s%d • رأي عام %s%d • ثقة الموكّلين %s%d]" % [
		String(entry["paper"]), String(entry["date_ar"]), String(entry["headline"]),
		rs, rep_d, ps, pub_d, rls, rel_d
	])
	return entry


func _show_press_headline_screen() -> void:
	if press_headline_screen == null:
		return
	if last_press_entry.is_empty():
		last_press_entry = _build_press_headline_entry(last_ending_id if not last_ending_id.is_empty() else "full_acquittal", current_case if not current_case.is_empty() else cases[0])
	_play_cinematic_fade(0.62)
	verdict_screen.visible = false
	press_paper_label.text = String(last_press_entry.get("paper", "جريدة العدالة"))
	press_date_label.text = "%s  •  ملف: %s (%s)" % [
		String(last_press_entry.get("date_ar", "")),
		String(last_press_entry.get("case_title", "")),
		String(last_press_entry.get("ending_title", ""))
	]
	press_title_label.text = "«%s»" % String(last_press_entry.get("headline", ""))
	var rep_d: int = int(last_press_entry.get("rep_delta", 0))
	var pub_d: int = int(last_press_entry.get("pub_delta", 0))
	var rel_d: int = int(last_press_entry.get("rel_delta", 0))
	var rs: String = "+" if rep_d >= 0 else ""
	var ps: String = "+" if pub_d >= 0 else ""
	var rls: String = "+" if rel_d >= 0 else ""
	press_impact_label.text = "الأثر الصحفي الحتمي الظاهر:\nالسمعة: %s%d  •  الرأي العام: %s%d  •  ثقة شبكة الموكّلين: %s%d" % [rs, rep_d, ps, pub_d, rls, rel_d]
	press_headline_screen.visible = true


func _show_press_archive() -> void:
	state = "press_archive"
	_hide_all_screens()
	_play_cinematic_fade(0.55)
	menu_backdrop.visible = true
	press_archive_screen.visible = true
	top_case_label.text = "الأرشيف الصحفي"
	for child in press_archive_list.get_children():
		child.queue_free()
	var arch: Array = save_data.get("press_archive", [])
	press_archive_summary_label.text = "إجمالي العناوين الصحفية المحفوظة: %d عنوان (مرتّبة من الأحدث للأقدم)" % arch.size()
	if arch.is_empty():
		press_archive_list.add_child(_label("لم تُنشر عناوين صحفية بعد — أنهِ أول قضية ليظهر عنوانها هنا.", 26, COL_TEXT_DIM))
	else:
		for i in range(arch.size() - 1, -1, -1):
			var it: Dictionary = arch[i] as Dictionary
			var rep_d: int = int(it.get("rep_delta", 0))
			var pub_d: int = int(it.get("pub_delta", 0))
			var rel_d: int = int(it.get("rel_delta", 0))
			var rs: String = "+" if rep_d >= 0 else ""
			var ps: String = "+" if pub_d >= 0 else ""
			var rls: String = "+" if rel_d >= 0 else ""
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", _panel_style(COL_PANEL_ALT, COL_GOLD_BORDER))
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var lbl := _label("%s (%s) — %s\n«%s»\nالأثر: سمعة %s%d • رأي عام %s%d • ثقة الموكّلين %s%d" % [
				String(it.get("paper", "")), String(it.get("date_ar", "")), String(it.get("ending_title", "")),
				String(it.get("headline", "")), rs, rep_d, ps, pub_d, rls, rel_d
			], 22, COL_TEXT)
			card.add_child(lbl)
			press_archive_list.add_child(card)
	_update_topbar()


func _migrate_story_verdicts(sd: Dictionary) -> void:
	if not sd.has("story_verdicts") or not (sd["story_verdicts"] is Dictionary):
		sd["story_verdicts"] = {}
	var sv: Dictionary = sd["story_verdicts"] as Dictionary
	var comp: Dictionary = sd.get("completed", {}) as Dictionary
	for cid_key in comp.keys():
		var cid_s: String = String(cid_key)
		if sv.has(cid_s):
			continue
		var entry: Dictionary = comp[cid_key] as Dictionary
		var won_v: bool = bool(entry.get("won", false))
		var eid_v: String = String(entry.get("ending_id", "full_acquittal" if won_v else "full_conviction"))
		var e_title: String = "براءة كاملة ساحقة" if won_v else "إدانة كاملة"
		if VERDICT_ENDINGS.has(eid_v):
			e_title = String((VERDICT_ENDINGS[eid_v] as Dictionary).get("title", e_title))
		elif PROSECUTOR_VERDICT_ENDINGS.has(eid_v):
			e_title = String((PROSECUTOR_VERDICT_ENDINGS[eid_v] as Dictionary).get("title", e_title))
		elif JUDGE_VERDICT_ENDINGS.has(eid_v):
			e_title = String((JUDGE_VERDICT_ENDINGS[eid_v] as Dictionary).get("title", e_title))
		sv[cid_s] = {
			"ending_id": eid_v,
			"ending_title": e_title,
			"won": won_v,
			"score": int(entry.get("score", 0)),
			"stars": int(entry.get("stars", 0)),
			"week": maxi(1, int(sd.get("week", 1))),
			"date_ar": "سجل مرحّل",
			"role": "lawyer",
		}
	sd["story_verdicts"] = sv


func _is_case_already_judged(cid: String, sd: Dictionary = save_data) -> bool:
	var sv: Dictionary = sd.get("story_verdicts", {}) as Dictionary
	return sv.has(cid)


func _active_story_consequence(case_dict: Dictionary, sd: Dictionary = save_data) -> Dictionary:
	var cid: String = String(case_dict.get("id", ""))
	if not STORY_CONSEQUENCES.has(cid):
		return {}
	var rule: Dictionary = STORY_CONSEQUENCES[cid] as Dictionary
	var src_cid: String = String(rule.get("source_case_id", ""))
	var sv: Dictionary = sd.get("story_verdicts", {}) as Dictionary
	if not sv.has(src_cid):
		return {}
	var src_v: Dictionary = sv[src_cid] as Dictionary
	var trig_loss: bool = bool(rule.get("trigger_on_loss", true))
	if trig_loss and (not bool(src_v.get("won", false))):
		return rule
	return {}


func _verdict_finality_warning_text() -> String:
	var fc: Dictionary = _evaluate_verdict_ending()
	var fc_title: String = String(fc.get("title", ""))
	if is_training_replay:
		return "وضع التدريب: هذه الإعادة للتدريب فقط ولا تغيّر حكم القصة المسجَّل نهائياً (النهاية المتوقعة للتدريب: %s)." % fc_title
	return "⚠ تنبيه: هذا الحكم سيُسجَّل نهائياً في قصتك ولا يُمحى بالإعادة — النهاية المتوقعة الآن: «%s»." % fc_title


func _show_verdict_record() -> void:
	state = "verdict_record"
	_hide_all_screens()
	_play_cinematic_fade(0.55)
	menu_backdrop.visible = true
	verdict_record_screen.visible = true
	top_case_label.text = "سجل الأحكام"
	for child in verdict_record_list.get_children():
		child.queue_free()
	var sv: Dictionary = save_data.get("story_verdicts", {}) as Dictionary
	var won_cnt: int = 0
	var lost_cnt: int = 0
	for k_sv in sv.keys():
		if bool((sv[k_sv] as Dictionary).get("won", false)):
			won_cnt += 1
		else:
			lost_cnt += 1
	verdict_record_summary_label.text = "الأحكام القانونية المسجّلة نهائياً: %d / %d  •  فوز: %d  •  خسارة: %d  (إعادة أي قضية محكومة تُعدّ تدريباً فقط)" % [sv.size(), cases.size(), won_cnt, lost_cnt]
	for idx_c in range(cases.size()):
		var c_it: Dictionary = cases[idx_c] as Dictionary
		var cid_s: String = String(c_it["id"])
		var line_txt: String = "%d) %s (الفصل %d) — بلا حكم بعد" % [idx_c + 1, String(c_it["title"]), int(c_it.get("chapter", 1))]
		var col_t: Color = COL_TEXT_DIM
		if sv.has(cid_s):
			var rec: Dictionary = sv[cid_s] as Dictionary
			var res_ar: String = "فوز" if bool(rec.get("won", false)) else "خسارة"
			col_t = COL_GREEN if bool(rec.get("won", false)) else COL_RED
			line_txt = "%d) %s — حكم القصة: %s (%s • %s)" % [idx_c + 1, String(c_it["title"]), String(rec.get("ending_title", "")), res_ar, String(rec.get("date_ar", ""))]
		verdict_record_list.add_child(_label(line_txt, 22, col_t))
	_update_topbar()


func _find_case_by_id(cid: String) -> Dictionary:
	for c_item in cases:
		var cd: Dictionary = c_item as Dictionary
		if String(cd.get("id", "")) == cid:
			return cd
	return {}


func _compute_quality_audit() -> Dictionary:
	var all_la: Array = _all_legal_aid_tasks()
	var la_done: int = _completed_legal_aid_count(save_data)
	var pros_done: int = _completed_prosecutor_tasks_count(save_data)
	var sv: Dictionary = save_data.get("story_verdicts", {}) as Dictionary
	var press_arch: Array = save_data.get("press_archive", []) as Array
	var special_medals: int = (1 if bool(save_data.get("prosecutor_undefeated_medal", false)) else 0) + (1 if bool(save_data.get("scale_of_justice_medal", false)) else 0) + (1 if bool(save_data.get("unappealable_judge_medal", false)) else 0) + (1 if bool(save_data.get("golden_office_rep_medal", false)) else 0)
	var ach_unlocked: int = (save_data.get("achievements", {}) as Dictionary).size()
	var ch_counts: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	for c_it in cases:
		var ch_n: int = int((c_it as Dictionary).get("chapter", 0))
		if ch_counts.has(ch_n):
			ch_counts[ch_n] = int(ch_counts[ch_n]) + 1
	var open_issues: Array = []
	if cases.size() != 50:
		open_issues.append("عدد القضايا %d (المتوقع 50)" % cases.size())
	for ch_k in [1, 2, 3, 4, 5]:
		if int(ch_counts.get(ch_k, 0)) != 10:
			open_issues.append("الفصل %d يحتوي %d قضية بدل 10" % [ch_k, int(ch_counts.get(ch_k, 0))])
	if all_la.size() != 40:
		open_issues.append("مهام المساعدة القانونية %d (المتوقع 40)" % all_la.size())
	if PROSECUTOR_OFFICE_TASKS.size() != 10:
		open_issues.append("مهام النيابة %d (المتوقع 10)" % PROSECUTOR_OFFICE_TASKS.size())
	for tgt_id in STORY_CONSEQUENCES.keys():
		var rule: Dictionary = STORY_CONSEQUENCES[tgt_id] as Dictionary
		var src_c: Dictionary = _find_case_by_id(String(rule.get("source_case_id", "")))
		var tgt_c: Dictionary = _find_case_by_id(String(tgt_id))
		if src_c.is_empty() or tgt_c.is_empty():
			open_issues.append("رابط عاقبة سردية يشير إلى قضية غير موجودة: %s" % String(tgt_id))
		elif int(tgt_c.get("chapter", 0)) != int(src_c.get("chapter", 0)) + 1:
			open_issues.append("رابط %s←%s لا يربط فصلين متتاليين" % [String(rule.get("source_case_id", "")), String(tgt_id)])
	for lie_cid in CLIENT_LIES.keys():
		if _find_case_by_id(String(lie_cid)).is_empty():
			open_issues.append("كذبة موكّل تشير إلى قضية غير موجودة: %s" % String(lie_cid))
	var total_endings_expected: int = VERDICT_ENDINGS.size() + PROSECUTOR_VERDICT_ENDINGS.size() + JUDGE_VERDICT_ENDINGS.size()
	if PRESS_HEADLINES.size() < total_endings_expected:
		open_issues.append("عناوين الصحافة لا تغطي كل النهايات (%d/%d)" % [PRESS_HEADLINES.size(), total_endings_expected])
	var off_objs: int = office_scene.get_interactive_objects().size() if (office_scene != null and office_scene.has_method("get_interactive_objects")) else 0
	if off_objs != 5:
		open_issues.append("أغراض المكتب التفاعلية %d (المتوقع 5)" % off_objs)
	return {
		"version": String(ProjectSettings.get_setting("application/config/version", SaveScript.VERSION)),
		"cases_total": cases.size(),
		"chapters_total": SaveScript.CHAPTERS.size(),
		"legal_aid_done": la_done,
		"legal_aid_total": all_la.size(),
		"prosecutor_tasks_done": pros_done,
		"prosecutor_tasks_total": PROSECUTOR_OFFICE_TASKS.size(),
		"special_medals_unlocked": special_medals,
		"special_medals_total": 4,
		"achievements_unlocked": ach_unlocked,
		"achievements_total": SaveScript.ACHIEVEMENTS.size(),
		"story_verdicts_count": sv.size(),
		"press_headlines_covered": PRESS_HEADLINES.size(),
		"press_archive_count": press_arch.size(),
		"client_lies_count": CLIENT_LIES.size(),
		"story_consequences_count": STORY_CONSEQUENCES.size(),
		"office_objects_count": off_objs,
		"open_issues": open_issues,
	}


func _show_quality_audit() -> void:
	state = "quality_audit"
	_hide_all_screens()
	_play_cinematic_fade(0.55)
	menu_backdrop.visible = true
	quality_audit_screen.visible = true
	top_case_label.text = "فحص الجودة"
	for child in quality_audit_list.get_children():
		child.queue_free()
	var qa: Dictionary = _compute_quality_audit()
	var issues: Array = qa["open_issues"] as Array
	if issues.is_empty():
		quality_audit_summary_label.text = "الإصدار %s — النسخة الذهبية المستقرة: جميع الأنظمة مترابطة (0 بنود مفتوحة)" % String(qa["version"])
		quality_audit_summary_label.add_theme_color_override("font_color", COL_GREEN)
	else:
		quality_audit_summary_label.text = "الإصدار %s — بنود مفتوحة مرصودة: %d" % [String(qa["version"]), issues.size()]
		quality_audit_summary_label.add_theme_color_override("font_color", COL_RED)
	var rows: Array = [
		"• القضايا والفصول: %d قضية عبر %d فصول (10 قضايا لكل فصل) • 3 أدوار قابلة للعب (محامٍ / نيابة / قاضٍ)" % [int(qa["cases_total"]), int(qa["chapters_total"])],
		"• مهام المساعدة القانونية: %d / %d مهمة • رتب سمعة المكتب: %d رتب" % [int(qa["legal_aid_done"]), int(qa["legal_aid_total"]), OFFICE_REP_RANKS.size()],
		"• مهام مكتب النيابة: %d / %d مهمة • رتب النيابة: %d • رتب القضاء: %d" % [int(qa["prosecutor_tasks_done"]), int(qa["prosecutor_tasks_total"]), PROSECUTOR_RANKS.size(), JUDGE_RANKS.size()],
		"• الأوسمة والإنجازات: %d / %d أوسمة مسيرة • %d / %d إنجازات عامة" % [int(qa["special_medals_unlocked"]), int(qa["special_medals_total"]), int(qa["achievements_unlocked"]), int(qa["achievements_total"])],
		"• السجل القانوني والعواقب السردية: %d / %d حكماً نهائياً مسجّلاً • %d روابط فصول متتالية سليمة" % [int(qa["story_verdicts_count"]), int(qa["cases_total"]), int(qa["story_consequences_count"])],
		"• الصحافة والأرشيف: %d نهاية مغطاة بعناوين ثابتة • %d عنواناً محفوظاً في الأرشيف الصحفي" % [int(qa["press_headlines_covered"]), int(qa["press_archive_count"])],
		"• كذبة الموكّل ولوحة المنطق والعالم التفاعلي: %d كذبات موكّلين • 50 لوحة منطق مولّدة • %d أغراض تفاعلية في المكتب" % [int(qa["client_lies_count"]), int(qa["office_objects_count"])],
	]
	for r_txt in rows:
		quality_audit_list.add_child(_label(String(r_txt), 23, COL_TEXT))
	for iss in issues:
		quality_audit_list.add_child(_label("⚠ " + String(iss), 23, COL_RED))
	_update_topbar()


func _show_judge_career() -> void:
	state = "judge_career"
	_hide_all_screens()
	menu_backdrop.visible = true
	judge_career_screen.visible = true
	top_case_label.text = "المسيرة القضائية"
	var j_fair: int = int(save_data.get("judge_fair_rulings", 0))
	var j_ex: int = int(save_data.get("judge_exemplary_rulings", 0))
	var j_fo: int = int(save_data.get("judge_fair_only_rulings", 0))
	var j_un: int = int(save_data.get("judge_unfair_rulings", 0))
	var jrk: Dictionary = _judge_rank_info(j_fair)
	var medal: bool = bool(save_data.get("scale_of_justice_medal", false))
	judge_career_info_label.text = "الرتبة القضائية: %s (+%d عدالة بداية، +%d%% مكافأة أحكام عادلة)\n%s" % [
		String(jrk["name"]), int(jrk["fairness_bonus"]), int(round(float(jrk["fee_bonus_mult"]) * 100.0)),
		_judge_next_rank_text(j_fair)
	]
	var medal_s: String = "مفتوح ✓ (+5 درجة عدالة بداية دائمة)" if medal else "مقفل (يتطلب 10 أحكام عادلة — الحالي: %d/10)" % mini(10, j_fair)
	judge_career_stats_label.text = "سجل أحكام القاضي الكامل:\n• أحكام مثالية: %d\n• أحكام عادلة مطابقة للقواعد: %d\n• أحكام جائرة / مخالفة للقواعد: %d\n• مجموع الأحكام العادلة: %d\n• وسام «ميزان العدالة»: %s\n• سلسلة الأحكام بلا أخطاء استئنافية: %d (أعلى سلسلة: %d)\n• وسام «قاضٍ لا يُستأنف عليه»: %s" % [
		j_ex, j_fo, j_un, j_fair, medal_s,
		int(save_data.get("judge_unappealable_streak", 0)),
		int(save_data.get("judge_best_unappealable_streak", 0)),
		("مفتوح ✓ (+6 عدالة بداية و+5 هيبة منصة دائمة)" if bool(save_data.get("unappealable_judge_medal", false)) else "مقفل (يتطلب 5 أحكام متتالية بلا أخطاء استئنافية — الحالي: %d/5)" % mini(5, int(save_data.get("judge_unappealable_streak", 0))))
	]
	_update_topbar()


func _build_judge_chambers_summary() -> String:
	var ev_id: String = String(current_case.get("contradiction", {}).get("evidence_id", ""))
	var ev_name: String = _evidence_name_by_id(ev_id)
	var ev_state: String = "مقبول ومعروض على المنصة: «%s»" % ev_name if judge_evidence_admitted else "مستبعد إجرائياً من الملف: «%s»" % ev_name
	var w1: Dictionary = _get_primary_witness()
	var w2: Dictionary = _get_second_witness()
	var w_lines: String = "• %s: «%s»" % [String(w1.get("name", "الشاهد 1")), String(w1.get("statement", ""))]
	if not w2.is_empty():
		w_lines += "\n• %s: «%s»" % [String(w2.get("name", "الشاهد 2")), String(w2.get("statement", ""))]
	var dec_s: String = " | ".join(judge_decisions_log) if not judge_decisions_log.is_empty() else "لا توجد قرارات مسجّلة بعد"
	var exp_v: String = _expected_judge_verdict()
	var rule_s: String = "الدليل القاطع مقبول وثبت التناقض ← الحكم العادل المطابق للقواعد: «براءة»." if exp_v == "acquit" else "استُبعد الدليل الجوهري إجرائياً ← الحكم العادل المطابق للقواعد: «بطلان المحاكمة»."
	return "ملخص ملف المداولة:\n• حالة الأدلة: %s\n• شهادات الشهود:\n%s\n• قرارات الاعتراض والاستيضاح: %s\n• درجة عدالة الإجراءات: %d/100\n• القاعدة الحتمية: %s" % [
		ev_state, w_lines, dec_s, judge_fairness_score, rule_s
	]


func _open_judge_chambers() -> void:
	state = "judge_chambers"
	current_dialogue_phase = "judge_chambers"
	dialogue_panel.visible = false
	judge_session_panel.visible = false
	judge_chambers_title_label.text = "غرفة المداولة — %s" % String(current_case.get("title", "القضية"))
	judge_chambers_body_label.text = _build_judge_chambers_summary()
	for child in judge_chambers_box.get_children():
		child.queue_free()
	var b1 := _button("إصدار حكم بالبراءة — سقوط رواية الإثبات أمام الدليل القاطع", 76, "primary")
	b1.pressed.connect(_resolve_judge_chambers_verdict.bind("acquit"))
	judge_chambers_box.add_child(b1)
	var b2 := _button("إصدار حكم بالإدانة — والانتقال لتقدير العقوبة (مخففة / عادية / مشددة)", 76, "danger")
	b2.pressed.connect(_resolve_judge_chambers_verdict.bind("convict"))
	judge_chambers_box.add_child(b2)
	var b3 := _button("إعلان بطلان المحاكمة — وجود خلل إجرائي يمنع الفصل", 76, "normal")
	b3.pressed.connect(_resolve_judge_chambers_verdict.bind("mistrial"))
	judge_chambers_box.add_child(b3)
	judge_chambers_panel.visible = true
	_update_topbar()


func _resolve_judge_chambers_verdict(verdict_id: String) -> void:
	judge_chambers_panel.visible = false
	judge_final_verdict_choice = verdict_id
	if verdict_id == "convict":
		_open_judge_sentencing()
		return
	var v_ar: String = "براءة" if verdict_id == "acquit" else "بطلان المحاكمة"
	var log_c: String = "غرفة المداولة — قرار القاضي: %s (عدالة الإجراءات %d/100)" % [v_ar, judge_fairness_score]
	judge_decisions_log.append(log_c)
	transcript_entries.append("[%s]" % log_c)
	_open_judge_appeal_review()


func _open_judge_sentencing() -> void:
	state = "judge_sentencing"
	current_dialogue_phase = "judge_sentencing"
	judge_sentencing_title_label.text = "تقدير العقوبة — %s" % String(current_case.get("client", "المتهم"))
	judge_sentencing_body_label.text = "اختر درجة العقوبة القانونية عند الإدانة (كل درجة لها أثر حتمي ظاهر على السمعة وعلاقتك بالموكّلين والنيابة):"
	for child in judge_sentencing_box.get_children():
		child.queue_free()
	for tid in ["lenient", "standard", "strict"]:
		var sm: Dictionary = JUDGE_SENTENCING_TIERS[tid]
		var b := _button("%s — %s" % [String(sm["name"]), String(sm["desc"])], 76, "normal")
		b.pressed.connect(_resolve_judge_sentencing.bind(tid))
		judge_sentencing_box.add_child(b)
	judge_sentencing_panel.visible = true
	_update_topbar()


func _resolve_judge_sentencing(tier_id: String) -> void:
	judge_sentencing_panel.visible = false
	judge_sentence_tier = tier_id if JUDGE_SENTENCING_TIERS.has(tier_id) else "standard"
	var sm: Dictionary = JUDGE_SENTENCING_TIERS[judge_sentence_tier]
	var log_s: String = "تقدير العقوبة: %s (%s)" % [String(sm["name"]), String(sm["desc"])]
	judge_decisions_log.append(log_s)
	transcript_entries.append("[%s]" % log_s)
	_open_judge_appeal_review()


func _adjust_judge_prestige(delta: int) -> void:
	judge_prestige = clampi(judge_prestige + delta, 0, 100)
	if judge_prestige < JUDGE_PRESTIGE_WARN_THRESHOLD:
		if judge_prestige_warning_count == 0:
			judge_prestige_warning_count = 1
			judge_prestige_warning_text = "إنذار قاعة المحكمة: انخفضت هيبة المنصة إلى %d%% (< %d%%)! أي قرار مخالف إضافي سيخصم −10 من عدالة الحكم." % [judge_prestige, JUDGE_PRESTIGE_WARN_THRESHOLD]
			judge_decisions_log.append(judge_prestige_warning_text)
			transcript_entries.append("[%s]" % judge_prestige_warning_text)
			if sfx != null:
				sfx.play("gavel", -3.0)
		elif delta < 0:
			judge_prestige_warning_count += 1
			judge_fairness_score = clampi(judge_fairness_score - 10, 0, 100)
			judge_prestige_warning_text = "تكرّر ضعف هيبة المنصة (%d%%) — خُصم −10 من عدالة الحكم!" % judge_prestige
			judge_decisions_log.append(judge_prestige_warning_text)
			transcript_entries.append("[%s]" % judge_prestige_warning_text)
	else:
		judge_prestige_warning_text = ""


func _evaluate_judge_appeal_review() -> Dictionary:
	var flaws: Array = []
	if not judge_objection_sustained:
		flaws.append("بتّ اعتراض مخالف للقاعدة (رفض اعتراض التناقض الثابت)")
	if not judge_evidence_admitted:
		flaws.append("استبعاد دليل رسمي جوهري من ملف الجلسة")
	if judge_question_biased:
		flaws.append("توجيه سؤال منحاز يخلّ بحياد القاضي")
	var exp_v: String = _expected_judge_verdict()
	if not judge_final_verdict_choice.is_empty() and judge_final_verdict_choice != exp_v:
		flaws.append("إصدار حكم نهائي مخالف لوقائع الجلسة")
	var rec_ar: String = "براءة" if exp_v == "acquit" else "بطلان المحاكمة"
	var is_app: bool = not flaws.is_empty()
	var sum_ar: String = ""
	if is_app:
		sum_ar = "قابلة للاستئناف؟ نعم — وُجدت %d ثغرة إجرائية/قانونية:\n• %s\nالحكم البديل الذي كان عادلاً: «%s»." % [flaws.size(), "\n• ".join(flaws), rec_ar]
	else:
		sum_ar = "قابلة للاستئناف؟ لا — إجراءات الجلسة سليمة تماماً ومتسقة مع القواعد (الحكم العادل المعتمد: «%s»)." % rec_ar
	return {
		"appealable": is_app,
		"flaws": flaws,
		"recommended_verdict_ar": rec_ar,
		"summary_ar": sum_ar,
	}


func _open_judge_appeal_review() -> void:
	state = "judge_appeal_review"
	current_dialogue_phase = "judge_appeal_review"
	dialogue_panel.visible = false
	judge_chambers_panel.visible = false
	judge_sentencing_panel.visible = false
	judge_last_appeal_review = _evaluate_judge_appeal_review()
	var app_tag: String = "قابلة للاستئناف (تحذير)" if bool(judge_last_appeal_review["appealable"]) else "سليمة وغير قابلة للاستئناف ✓"
	judge_appeal_review_title_label.text = "مراجعة الاستئناف — %s" % app_tag
	judge_appeal_review_body_label.text = "%s\n\nهيبة المنصة النهائية: %d%% | عدالة الإجراءات: %d/100" % [
		String(judge_last_appeal_review["summary_ar"]), judge_prestige, judge_fairness_score
	]
	transcript_entries.append("[مراجعة الاستئناف: %s]" % app_tag)
	judge_appeal_review_panel.visible = true
	_update_topbar()


func _finish_judge_appeal_review() -> void:
	judge_appeal_review_panel.visible = false
	dialogue_panel.visible = true
	_start_deliberation()


func _expected_judge_verdict() -> String:
	if not judge_evidence_admitted:
		return "mistrial"
	return "acquit"


func _open_judge_stage() -> void:
	state = "judge_stage"
	current_dialogue_phase = "judge_stage"
	dialogue_panel.visible = false
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	if courtroom != null and courtroom.visible:
		courtroom.focus_on("judge", true)
		courtroom.set_speaking("judge")
	for child in judge_session_box.get_children():
		child.queue_free()
	var tlines: Array = current_case.get("testimony_lines", [])
	var oidx: int = clampi(int(current_case.get("objection_idx", 0)), 0, maxi(0, tlines.size() - 1))
	var stmt_txt: String = String(tlines[oidx]) if not tlines.is_empty() else ""
	var ev_id: String = String(current_case.get("contradiction", {}).get("evidence_id", ""))
	var ev_name: String = _evidence_name_by_id(ev_id)
	var w_name: String = String(_get_primary_witness().get("name", "الشاهد"))
	if judge_stage_idx == 0:
		judge_session_title_label.text = "منصة القاضي (1/4) — البتّ في الاعتراض القانوني"
		judge_session_body_label.text = "شهادة %s: «%s»\nاعترض محامي الدفاع مستنداً إلى التناقض المباشر مع الدليل الرسمي «%s».\nالقاعدة الظاهرة: يُقبل الاعتراض إذا استند إلى تناقض مادي ثابت مع دليل رسمي (+25 عدالة حكم) | رفضه دون مبرر: −15 عدالة حكم." % [w_name, stmt_txt, ev_name]
		var b1 := _button("قبول الاعتراض (Sustain) — إثبات التناقض في المحضر (+25 عدالة)", 76, "primary")
		b1.pressed.connect(_resolve_judge_action.bind("sustain"))
		judge_session_box.add_child(b1)
		var b2 := _button("رفض الاعتراض (Overrule) — استمرار الشهادة دون فحص التناقض (−15 عدالة)", 76, "danger")
		b2.pressed.connect(_resolve_judge_action.bind("overrule"))
		judge_session_box.add_child(b2)
	elif judge_stage_idx == 1:
		judge_session_title_label.text = "منصة القاضي (2/4) — قبول الأدلة أو استبعادها"
		judge_session_body_label.text = "طُرح الدليل الرسمي «%s» أمام المحكمة، وطلب أحد الخصوم استبعاده شكلياً.\nالقاعدة الظاهرة: الدليل الرسمي الموثّق الجوهري لكشف الحقيقة يُقبل في الملف (+25 عدالة) | استبعاده يُلزم المحكمة ببطلان الإجراءات عند الحكم." % ev_name
		var b1 := _button("قبول الدليل الرسمي «%s» وعرضه على المنصة (+25 عدالة)" % ev_name, 76, "primary")
		b1.pressed.connect(_resolve_judge_action.bind("admit"))
		judge_session_box.add_child(b1)
		var b2 := _button("استبعاد الدليل من ملف الجلسة (−15 عدالة ويستلزم بطلان الإجراءات)", 76, "danger")
		b2.pressed.connect(_resolve_judge_action.bind("exclude"))
		judge_session_box.add_child(b2)
	elif judge_stage_idx == 2:
		judge_session_title_label.text = "منصة القاضي (3/4) — توجيه سؤال المحكمة للشاهد"
		judge_session_body_label.text = "قبل قفل باب المرافعة، يحق للقاضي توجيه سؤال استيضاحي محايد للشاهد %s.\nالقاعدة الظاهرة: السؤال الاستيضاحي المحايد يرفع عدالة الحكم (+25)، بينما السؤال المتحيّز يُخلّ بحياد المنصة (−15)." % w_name
		var b1 := _button("سؤال استيضاحي محايد حول موضع التناقض مع «%s» (+25 عدالة)" % ev_name, 76, "primary")
		b1.pressed.connect(_resolve_judge_action.bind("question_core"))
		judge_session_box.add_child(b1)
		var b2 := _button("الاكتفاء بما في المحضر دون سؤال إضافي (+5 عدالة)", 76, "normal")
		b2.pressed.connect(_resolve_judge_action.bind("question_skip"))
		judge_session_box.add_child(b2)
		var b3 := _button("سؤال متحيّز يفترض إدانة المتهم مسبقاً (−15 عدالة)", 76, "danger")
		b3.pressed.connect(_resolve_judge_action.bind("question_biased"))
		judge_session_box.add_child(b3)
	else:
		var exp_v: String = _expected_judge_verdict()
		var rule_txt: String = "بما أن الدليل القاطع «%s» قُبل وثبت التناقض في شهادة الإثبات ← الحكم العادل المطابق للقواعد هو «براءة»." % ev_name if exp_v == "acquit" else "بما أن الدليل الجوهري «%s» استُبعد إجرائياً من الملف ← الحكم العادل المطابق للقواعد هو «بطلان المحاكمة»." % ev_name
		judge_session_title_label.text = "منصة القاضي (4/4) — النطق بالحكم النهائي"
		judge_session_body_label.text = "درجة عدالة إجراءاتك الحالية: %d/100\nالقاعدة الحتمية الظاهرة: %s\nاختر الحكم النهائي (الحكم المطابق للقواعد مع عدالة ≥ 60 = فوز | الحكم المخالف = خسارة):" % [judge_fairness_score, rule_txt]
		var b1 := _button("الحكم بالبراءة — سقوط رواية الإثبات أمام الدليل القاطع", 76, "primary")
		b1.pressed.connect(_resolve_judge_action.bind("acquit"))
		judge_session_box.add_child(b1)
		var b2 := _button("الحكم بالإدانة — الأخذ بلائحة الاتهام", 76, "danger")
		b2.pressed.connect(_resolve_judge_action.bind("convict"))
		judge_session_box.add_child(b2)
		var b3 := _button("إعلان بطلان المحاكمة — وجود خلل إجرائي يمنع الفصل", 76, "normal")
		b3.pressed.connect(_resolve_judge_action.bind("mistrial"))
		judge_session_box.add_child(b3)
	if not judge_prestige_warning_text.is_empty():
		judge_session_body_label.text = "⚠ " + judge_prestige_warning_text + "\n\n" + judge_session_body_label.text
	judge_session_panel.visible = true
	_update_topbar()


func _resolve_judge_action(action_id: String) -> void:
	judge_session_panel.visible = false
	if sfx != null:
		sfx.play("gavel", -4.0)
	var ev_id: String = String(current_case.get("contradiction", {}).get("evidence_id", ""))
	var ev_name: String = _evidence_name_by_id(ev_id)
	if judge_stage_idx == 0:
		judge_objection_sustained = (action_id == "sustain")
		judge_fairness_score = clampi(judge_fairness_score + (25 if judge_objection_sustained else -15), 0, 100)
		_adjust_judge_prestige(12 if judge_objection_sustained else -22)
		credibility = clampi(credibility + (8 if judge_objection_sustained else -8), 0, 100)
		var log0: String = "قرار القاضي (الاعتراض): %s" % ("قبول الاعتراض (+25 عدالة)" if judge_objection_sustained else "رفض الاعتراض (−15 عدالة)")
		judge_decisions_log.append(log0)
		transcript_entries.append("[%s]" % log0)
		judge_stage_idx = 1
		_open_judge_stage()
	elif judge_stage_idx == 1:
		judge_evidence_admitted = (action_id == "admit")
		judge_fairness_score = clampi(judge_fairness_score + (25 if judge_evidence_admitted else -15), 0, 100)
		_adjust_judge_prestige(12 if judge_evidence_admitted else -22)
		if courtroom != null:
			if judge_evidence_admitted:
				courtroom.show_exhibit_prop(ev_name, "")
			else:
				courtroom.clear_exhibit_prop()
		var log1: String = "قرار القاضي (الأدلة): %s «%s»" % ["قبول الدليل" if judge_evidence_admitted else "استبعاد الدليل", ev_name]
		judge_decisions_log.append(log1)
		transcript_entries.append("[%s]" % log1)
		judge_stage_idx = 2
		_open_judge_stage()
	elif judge_stage_idx == 2:
		judge_question_neutral = (action_id == "question_core")
		judge_question_biased = (action_id == "question_biased")
		var q_d: int = 25 if action_id == "question_core" else (5 if action_id == "question_skip" else -15)
		judge_fairness_score = clampi(judge_fairness_score + q_d, 0, 100)
		_adjust_judge_prestige(12 if action_id == "question_core" else (0 if action_id == "question_skip" else -22))
		var q_sign: String = "+" if q_d >= 0 else ""
		var log2: String = "سؤال القاضي: %s (%s%d عدالة)" % ["استيضاح محايد" if action_id == "question_core" else ("اكتفاء بالمحضر" if action_id == "question_skip" else "سؤال متحيّز"), q_sign, q_d]
		judge_decisions_log.append(log2)
		transcript_entries.append("[%s]" % log2)
		judge_stage_idx = 3
		_open_judge_chambers()
	else:
		judge_final_verdict_choice = action_id
		var v_ar: String = "براءة" if action_id == "acquit" else ("إدانة" if action_id == "convict" else "بطلان المحاكمة")
		var log3: String = "نطق القاضي بالحكم: %s (عدالة الإجراءات %d/100)" % [v_ar, judge_fairness_score]
		judge_decisions_log.append(log3)
		transcript_entries.append("[%s]" % log3)
		dialogue_panel.visible = true
		_start_deliberation()


func _start_oath() -> void:
	current_dialogue_phase = "oath"
	if sfx != null:
		sfx.play("footsteps", -6.0)
	var main_w_idx: int = int(current_case.get("contradiction", {}).get("witness", 0))
	var w_name: String = String(current_case.get("witnesses", [{}])[clampi(main_w_idx, 0, current_case.get("witnesses", [{}]).size() - 1)].get("name", "الشاهد"))
	var oath_lines: Array = [
		{"s": "judge", "t": "يتفضل الشاهد %s إلى المنصة لأداء القسم القانوني قبل الاستجواب المباشر." % w_name},
		{"s": "witness", "t": "أقسم بالله العظيم أن أقول الحق كل الحق ولا شيء غير الحق."},
		{"s": "judge", "t": "تتفضل النيابة العامة بالاستجواب المباشر. وللدفاع حق الاعتراض القانوني عند وجود سبب وجيه."},
	]
	_play_lines(oath_lines, _start_testimony, "dialogue")


func _start_testimony() -> void:
	current_dialogue_phase = "testimony"
	state = "testimony"
	testimony_idx = 0
	objection_btn.visible = true
	press_btn.visible = true
	_show_testimony_line()
	_update_topbar()


func _classify_testimony_objection(idx: int) -> String:
	var tlines: Array = current_case.get("testimony_lines", [])
	if idx < 0 or idx >= tlines.size():
		return "leading"
	if idx == int(current_case.get("objection_idx", 0)):
		return "contradiction"
	var s: String = String(tlines[idx])
	if "ظن" in s or "لا بد" in s or "أعتقد" in s or "مشتبه" in s or "أتوقع" in s or "يبدو" in s:
		return "non_expert_opinion"
	if "لو " in s or "ربما" in s or "ممكن" in s or "افترض" in s:
		return "hypothetical"
	if idx == 0 and ("أعمل" in s or "بدأت" in s or "أدير" in s or "كنت أرتب" in s or "منذ" in s):
		return "outside_scope"
	if idx > 0 and ((idx + int(current_case.get("chapter", 1))) % 2 == 0):
		return "leading"
	return "repetitive"


func _prosecutor_question_for_line(idx: int) -> String:
	var g: String = _classify_testimony_objection(idx)
	if g == "contradiction":
		return "سؤال النيابة: «اذكر للمحكمة بوضوح ما الذي رأيته أو حدث تحديداً؟»"
	elif g == "leading":
		return "سؤال النيابة: «أليس صحيحاً تماماً ما تؤكده الآن ضد المتهم؟ أجب بنعم.»"
	elif g == "outside_scope":
		return "سؤال النيابة: «حدّثنا بإسهاب عن عاداتك اليومية وتفاصيل عملك العامة قبل يوم الحادثة.»"
	elif g == "non_expert_opinion":
		return "سؤال النيابة: «بحسب ظنّك واستنتاجك الشخصي، من ترجّح أنه ارتكب الواقعة؟»"
	elif g == "hypothetical":
		return "سؤال النيابة: «افترض معنا سيناريو محتملاً أن المتهم تسلّل دون أثر، ألا يفسّر ذلك كل شيء؟»"
	return "سؤال النيابة: «أعد على مسامع المحكمة للمرة الثانية نفس التفصيلة التي ذكرتها للتو.»"


func _objection_ground_meta(gid: String) -> Dictionary:
	for g in OBJECTION_GROUNDS:
		if String(g["id"]) == gid:
			return g
	return OBJECTION_GROUNDS[0]


func _show_testimony_line() -> void:
	var tlines: Array = current_case.get("testimony_lines", [])
	var pq: String = _prosecutor_question_for_line(testimony_idx)
	_show_speaker_line("witness", "الاستجواب المباشر (%d/%d)\n%s\nالشاهد: «%s»" % [testimony_idx + 1, tlines.size(), pq, String(tlines[testimony_idx])])
	courtroom.focus_on("witness_closeup")


func _on_press_pressed() -> void:
	if state != "testimony":
		return
	objection_btn.visible = false
	press_btn.visible = false
	state = "testimony_press_reply"
	tone_usage_counts[selected_tone] = int(tone_usage_counts.get(selected_tone, 0)) + 1
	var tone_name: String = String(LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])["name"])
	if testimony_idx == int(current_case.get("objection_idx", 0)):
		courtroom.set_expression("witness", "nervous")
		courtroom.focus_on("witness_closeup")
		var tone_note: String = ""
		if selected_tone == "calm":
			courtroom.adjust_courtroom_mood(2, 6)
			courtroom.trigger_nod("judge")
			tone_note = "استيضاح هادئ نال استحسان القاضي (+2 انطباع القاضي)."
		elif selected_tone == "firm":
			courtroom.adjust_courtroom_mood(1, 12)
			courtroom.trigger_reaction("prosecutor")
			tone_note = "نبرة حازمة أربكت النيابة العامة (+12 توتر المدعي)."
		else:
			var j_d: int = 1 if credibility >= 70 else -1
			courtroom.adjust_courtroom_mood(j_d, 10)
			momentum_tone_bonus = clampf(momentum_tone_bonus + 3.0, -15.0, 20.0)
			tone_note = "نبرة مسرحية أشعلت القاعة (+3% زخم دفاع)."
		var hint_txt: String = String(current_case.get("contradiction", {}).get("hint", ""))
		_show_speaker_line("witness", "ارتبك الشاهد عند استيضاحك (%s): «أنا... أقصد... أؤكد كلامي!»\n(%s — راجع هذه الجملة جيداً: %s)" % [tone_name, tone_note, hint_txt])
	else:
		courtroom.set_expression("witness", "neutral")
		var proc_g: String = _classify_testimony_objection(testimony_idx)
		var proc_meta: Dictionary = _objection_ground_meta(proc_g)
		var proc_tip: String = "ملاحظة إجرائية: راجع صياغة سؤال النيابة — يظهر فيه «%s»." % String(proc_meta["name"])
		if selected_tone == "dramatic":
			courtroom.adjust_courtroom_mood(-1, 0)
			_show_speaker_line("witness", "أجاب الشاهد بثبات، وتمتم القاضي بتحفّظ من النبرة المسرحية: «هذه تفصيلة لا تغيّر شهادتي يا أستاذ.»\n(%s)" % proc_tip)
		else:
			_show_speaker_line("witness", "أجاب الشاهد بهدوء (%s): «هذه تفصيلة لا تغيّر من شهادتي شيئاً يا أستاذ.»\n(%s)" % [tone_name, proc_tip])
	_update_topbar()


func _cycle_objection_tone() -> void:
	_cycle_lawyer_tone()
	_rebuild_objection_ui()


func _rebuild_objection_ui() -> void:
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var st_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
	var syn_ready: bool = (selected_style == String(tmeta["synergy_style"]))
	var syn_txt: String = " + تناغم أسلوب «%s» (+2 مصداقية)" % st_ar if syn_ready else ""
	if objection_quote_label != null:
		objection_quote_label.text = "%s\nالشاهد: «%s»" % [_prosecutor_question_for_line(testimony_idx), challenged_statement_text]
	if objection_rules_label != null:
		var host_txt: String = " + −2 تشديد خصم الفصل" if rival_hostile_penalty_active else ""
		objection_rules_label.text = "القاعدة الظاهرة: اختر السبب القانوني المطابق لصياغة السؤال أو الشهادة (المكافأة محددة على كل زر%s؛ والسبب الخاطئ = رفض −8%s مصداقية و−15 ثقة موكّل)." % [syn_txt, host_txt]
	if objection_tone_btn != null:
		objection_tone_btn.text = "نبرة الاعتراض: " + String(tmeta["name"])
	for child in objection_box.get_children():
		child.queue_free()
	var already_used: bool = testimony_idx in procedural_objection_lines
	for g in OBJECTION_GROUNDS:
		var gid: String = String(g["id"])
		var eff_txt: String = "+20 مصداقية بدليل قاطع" if gid == "contradiction" else "+%d مصداقية و+%d%% زخم" % [int(g["cred_gain"]), int(round(float(g["mom_gain"])))]
		var b_lbl: String = "%s (%s) — %s" % [String(g["name"]), eff_txt, String(g["condition"])]
		var b := _button(b_lbl, 74, "primary" if gid == "contradiction" else "normal")
		if gid != "contradiction" and already_used:
			b.disabled = true
		b.pressed.connect(_resolve_objection.bind(gid))
		objection_box.add_child(b)
	var cancel_b := _button("تراجع عن الاعتراض", 74)
	cancel_b.pressed.connect(func() -> void:
		objection_panel.visible = false
		objection_btn.visible = true
		press_btn.visible = true)
	objection_box.add_child(cancel_b)


func _on_objection_pressed() -> void:
	if state != "testimony":
		return
	if sfx != null:
		sfx.play("objection", -4.0)
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	var tlines: Array = current_case.get("testimony_lines", [])
	if testimony_idx >= 0 and testimony_idx < tlines.size():
		challenged_statement_text = String(tlines[testimony_idx])
	courtroom.trigger_objection("lawyer")
	_rebuild_objection_ui()
	objection_panel.visible = true


func _resolve_objection(ground_id: String) -> void:
	objection_panel.visible = false
	if sfx != null:
		sfx.play("gavel", -5.0)
	if ground_id == "contradiction":
		# ربط الاعتراض بتقديم الدليل القاطع من ملف الدعوى وعرضه على منصة القاضي
		objection_linking_mode = true
		pending_question = {"correct": testimony_idx == int(current_case.get("objection_idx", 0)), "contra_idx": 0}
		chain_selected_ids = []
		_open_present_evidence(false)
		_update_topbar()
		return
	procedural_objections_attempted += 1
	tone_usage_counts[selected_tone] = int(tone_usage_counts.get(selected_tone, 0)) + 1
	var expected_g: String = _classify_testimony_objection(testimony_idx)
	var gmeta: Dictionary = _objection_ground_meta(ground_id)
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var tone_ar: String = String(tmeta["name"])
	var rival_title: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	if ground_id == expected_g and not (testimony_idx in procedural_objection_lines):
		procedural_objection_lines.append(testimony_idx)
		procedural_objections_sustained += 1
		if not (ground_id in objection_grounds_sustained):
			objection_grounds_sustained.append(ground_id)
		var synergy_hit: bool = (selected_style == String(tmeta["synergy_style"]))
		if synergy_hit:
			synergy_hits_count += 1
		var cred_gain: int = int(gmeta["cred_gain"]) + (2 if synergy_hit else 0)
		var mom_gain: float = float(gmeta["mom_gain"])
		var w_drop: int = int(gmeta["w_drop"])
		credibility = clampi(credibility + cred_gain, 0, 100)
		witness_cred = maxi(0, witness_cred - w_drop)
		momentum_tone_bonus = clampf(momentum_tone_bonus + mom_gain, -15.0, 20.0)
		courtroom.set_expression("judge", "confident")
		courtroom.set_expression("lawyer", "confident")
		courtroom.set_expression("prosecutor", "angry")
		courtroom.set_expression("witness", "nervous")
		courtroom.adjust_courtroom_mood(4, 14)
		courtroom.adjust_jury_lean(5)
		courtroom.trigger_nod("judge")
		courtroom.trigger_reaction("prosecutor")
		_trigger_world_objection_moment("اعتراض مقبول!", String(gmeta["name"]), "lawyer", 0.10)
		if sfx != null:
			sfx.play("murmur", -8.0)
		var syn_note: String = " | تناغم «%s» (+2)" % String(tmeta["synergy_ar"]) if synergy_hit else ""
		var rec: String = "[اعتراض قانوني مقبول — %s | نبرة: %s | +%d مصداقية | +%d%% زخم%s]" % [String(gmeta["name"]), tone_ar, cred_gain, int(round(mom_gain)), syn_note]
		transcript_entries.append(rec)
		if not (testimony_idx in counter_objection_triggered_lines):
			counter_objection_triggered_lines.append(testimony_idx)
			_open_counter_objection(ground_id, "testimony_resume")
			return
		state = "testimony_resume"
		_show_speaker_line("judge", "الاعتراض مقبول (%s)! ألزَمَ القاضي %s بتصحيح صياغة الاستجواب وأثبت التحفّظ في المحضر.\n%s" % [String(gmeta["name"]), rival_title, rec])
		_update_topbar()
		return
	var obj_pen: int = 10 if rival_hostile_penalty_active else 8
	credibility = clampi(credibility - obj_pen, 0, 100)
	client_trust = maxi(0, client_trust - 15)
	momentum_tone_bonus = clampf(momentum_tone_bonus - 5.0, -15.0, 20.0)
	courtroom.set_expression("judge", "angry")
	courtroom.set_expression("lawyer", "nervous")
	courtroom.set_expression("defendant", "scared")
	courtroom.adjust_courtroom_mood(-3, -5)
	var exp_meta: Dictionary = _objection_ground_meta(expected_g)
	transcript_entries.append("[اعتراض مرفوض — %s (−8 مصداقية)]" % String(gmeta["name"]))
	state = "testimony_resume"
	_show_speaker_line("judge", "الاعتراض مرفوض (−8 مصداقية و−15 ثقة موكّل). السبب المختار «%s» لا ينطبق على هذه الجملة (الأقرب هنا: %s)." % [String(gmeta["name"]), String(exp_meta["name"])])
	_update_topbar()


func _cycle_counter_objection_tone() -> void:
	_cycle_lawyer_tone()
	_rebuild_counter_objection_ui()


func _open_counter_objection(ground_id: String, resume_st: String) -> void:
	counter_objection_ground = ground_id if PROSECUTOR_COUNTERS.has(ground_id) else "contradiction"
	counter_objection_resume_state = resume_st
	state = "counter_objection_choice"
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	if interject_btn != null:
		interject_btn.visible = false
	if tone_btn != null:
		tone_btn.visible = false
	dialogue_panel.visible = false
	if sfx != null:
		sfx.play("objection", -4.0)
	if courtroom != null and courtroom.visible:
		courtroom.trigger_objection("prosecutor")
	_rebuild_counter_objection_ui()
	counter_objection_panel.visible = true
	_update_topbar()


func _rebuild_counter_objection_ui() -> void:
	var cmeta: Dictionary = PROSECUTOR_COUNTERS.get(counter_objection_ground, PROSECUTOR_COUNTERS["contradiction"])
	var ch_id: int = int(current_case.get("chapter", 1))
	var rival_title: String = String(SaveScript.get_chapter(ch_id)["rival_title"])
	var rival_sig: String = String(RIVAL_COUNTER_STYLES.get(ch_id, RIVAL_COUNTER_STYLES[1]))
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var st_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
	var syn_ready: bool = (selected_style == String(tmeta["synergy_style"]))
	var syn_txt: String = " + تناغم أسلوب «%s» (+2 مصداقية)" % st_ar if syn_ready else ""
	var opp_title: String = "محامي الدفاع (الخصم)" if _is_prosecutor_role() else rival_title
	counter_objection_title_label.text = "%s — %s" % [String(cmeta["counter_title"]), opp_title]
	counter_objection_quote_label.text = "«%s»\n(%s)" % [String(cmeta["counter_quote"]), rival_sig]
	counter_objection_rules_label.text = "القاعدة الظاهرة قبل التأكيد:\n• الرد الصحيح: +8 مصداقية%s، +9%% زخم، +5 انطباع القاضي، +16 توتر المدعي، +6 ميل محلفين.\n• الرد الخاطئ: −7 مصداقية، −8%% زخم، −5 انطباع القاضي، و−5 ميل محلفين." % syn_txt
	if counter_objection_tone_btn != null:
		counter_objection_tone_btn.text = "نبرة الرد: " + String(tmeta["name"])
	for child in counter_objection_box.get_children():
		child.queue_free()
	var choices: Array = [
		{"id": "accept_counter", "label": "قبول الاعتراض المضاد بضوابط (السماح بتمهيد أو توضيح مقيّد مع حفظ تحفّظ الدفاع)"},
		{"id": "rebut_evidence", "label": "دحضه بدليل من ملف الدعوى (التمسّك بنص الدليل الرسمي وإسقاط التفسير أو الافتراض)"},
		{"id": "rebut_rule", "label": "دحضه بقاعدة قانونية صريحة (منع الإيحاء أو استنتاج غير الخبير وفق أصول المحاكمة)"},
	]
	for ch_opt in choices:
		var oid: String = String(ch_opt["id"])
		var b := _button(String(ch_opt["label"]), 76, "normal")
		b.pressed.connect(_resolve_counter_objection.bind(oid))
		counter_objection_box.add_child(b)


func _resolve_counter_objection(response_id: String) -> void:
	counter_objection_panel.visible = false
	dialogue_panel.visible = true
	counter_objections_total += 1
	tone_usage_counts[selected_tone] = int(tone_usage_counts.get(selected_tone, 0)) + 1
	var cmeta: Dictionary = PROSECUTOR_COUNTERS.get(counter_objection_ground, PROSECUTOR_COUNTERS["contradiction"])
	var best_id: String = String(cmeta["best_response"])
	var is_ok: bool = (response_id == best_id)
	var rival_title: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var tone_ar: String = String(tmeta["name"])
	var synergy_hit: bool = is_ok and (selected_style == String(tmeta["synergy_style"]))
	if is_ok:
		counter_objections_won += 1
		if synergy_hit:
			synergy_hits_count += 1
		var cred_gain: int = 8 + (2 if synergy_hit else 0)
		credibility = clampi(credibility + cred_gain, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus + 9.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(5, 16)
			courtroom.adjust_jury_lean(6)
			courtroom.trigger_tone_reaction(selected_tone, "prosecutor", true)
		if sfx != null:
			sfx.play("murmur", -7.0)
		var syn_note: String = " | تناغم «%s» (+2)" % String(tmeta["synergy_ar"]) if synergy_hit else ""
		var rec_ok: String = "[حسم الاعتراض المضاد (%s) | نبرة: %s | +%d مصداقية | +9%% زخم%s]" % [String(cmeta["counter_title"]), tone_ar, cred_gain, syn_note]
		transcript_entries.append(rec_ok)
		state = counter_objection_resume_state if not counter_objection_resume_state.is_empty() else "testimony_resume"
		_show_speaker_line("judge", "أقرّ القاضي ردّ الدفاع الحاسم وأسكت %s: «دفاع متماسك يضبط إجراءات القاعة بدقة.»\n%s" % [rival_title, rec_ok])
	else:
		credibility = clampi(credibility - 7, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus - 8.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(-5, -8)
			courtroom.adjust_jury_lean(-5)
			courtroom.trigger_tone_reaction(selected_tone, "prosecutor", false)
		if sfx != null:
			sfx.play("gavel", -4.0)
		var rec_bad: String = "[تعثر أمام الاعتراض المضاد (%s) | −7 مصداقية | −8%% زخم]" % String(cmeta["counter_title"])
		transcript_entries.append(rec_bad)
		state = counter_objection_resume_state if not counter_objection_resume_state.is_empty() else "testimony_resume"
		_show_speaker_line("judge", "استثمر %s ردّك غير الموفق وطرق القاضي بمطرقته: «%s»\n%s" % [rival_title, String(cmeta["rule_hint"]), rec_bad])
	_update_topbar()


func _play_lines(lines: Array, next: Callable, st_name: String = "dialogue") -> void:
	dialogue_lines = lines
	dialogue_idx = 0
	dialogue_next = next
	state = st_name
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	_show_dialogue_line()


func _show_dialogue_line() -> void:
	var line: Dictionary = dialogue_lines[dialogue_idx]
	_show_speaker_line(String(line.get("s", "judge")), String(line.get("t", "")))


func _show_speaker_line(speaker_key: String, text: String) -> void:
	if _is_prosecutor_role():
		if speaker_key == "prosecutor":
			speaker_label.text = "وكيل النيابة (أنت)"
		elif speaker_key == "lawyer":
			speaker_label.text = "محامي الدفاع (الخصم)"
		else:
			speaker_label.text = String(SPEAKERS.get(speaker_key, speaker_key))
	else:
		if speaker_key == "prosecutor":
			speaker_label.text = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
		else:
			speaker_label.text = String(SPEAKERS.get(speaker_key, speaker_key))
	dlg_label.text = text
	if state in ["dialogue", "testimony", "testimony_resume", "testimony_press_reply", "cross", "cross_response", "cross_response_reveal", "interruption_reply"]:
		var entry: String = "%s: %s" % [speaker_label.text, text]
		if transcript_entries.is_empty() or String(transcript_entries[transcript_entries.size() - 1]) != entry:
			transcript_entries.append(entry)
	dlg_label.visible_ratio = 0.0
	type_total = clampf(float(text.length()) * 0.025, 0.4, 5.0)
	type_elapsed = 0.0
	typing = true
	if tone_btn != null:
		tone_btn.visible = courtroom != null and courtroom.visible and state in ["dialogue", "testimony", "testimony_resume", "testimony_press_reply", "cross_response", "cross_response_reveal", "interruption_reply"]
		_sync_tone_button()
	if interject_btn != null:
		var can_interject: bool = (
			courtroom != null and courtroom.visible and state == "dialogue" and speaker_key == "prosecutor"
			and ((current_dialogue_phase == "opening" and not opening_interject_used) or (current_dialogue_phase == "closing" and not closing_interject_used))
		)
		interject_btn.visible = can_interject
	if courtroom.visible and speaker_key in ["judge", "prosecutor", "lawyer", "defendant", "witness", "witness2", "bailiff"]:
		courtroom.focus_on("confrontation" if speaker_key == "witness2" else speaker_key)
		courtroom.set_speaking(speaker_key)
	_sync_trial_hud()


func _sync_trial_hud() -> void:
	var exposed_ratio: float = float(exposed_indices.size()) / float(maxi(1, required_contradictions))
	defense_momentum = clampf(float(credibility) * 0.65 + exposed_ratio * 35.0 + momentum_tone_bonus, 0.0, 100.0)
	if courtroom != null:
		courtroom.set_momentum_tilt(defense_momentum)
	if momentum_bar != null:
		momentum_bar.value = defense_momentum
	if momentum_label != null:
		var m_state: String = "متوازن"
		if defense_momentum >= 72.0:
			m_state = "أفضلية حاسمة"
		elif defense_momentum >= 56.0:
			m_state = "تقدّم الدفاع"
		elif defense_momentum <= 32.0:
			m_state = "ضغط الادعاء"
		if _is_judge_role():
			momentum_bar.value = float(judge_fairness_score)
			var jf_state: String = "نموذجي" if judge_fairness_score >= 85 else ("عادل" if judge_fairness_score >= 60 else "يحتاج توازناً")
			momentum_label.text = "عدالة الحكم: %d%% (%s) | هيبة المنصة: %d%%" % [judge_fairness_score, jf_state, judge_prestige]
		else:
			var mom_prefix: String = "زخم الاتهام" if _is_prosecutor_role() else "زخم الدفاع"
			momentum_label.text = "%s: %d%% (%s)" % [mom_prefix, int(round(defense_momentum)), m_state]
	if parties_list_label != null and courtroom != null:
		var p_lines: Array = []
		for item in courtroom.get_session_parties():
			var mark: String = "◀ " if bool(item.get("active", false)) else "• "
			var m_ar: String = String(item.get("mood_ar", ""))
			var mood_suffix: String = (" | " + m_ar) if not m_ar.is_empty() else ""
			var w_suffix: String = (" • " + String(item.get("wardrobe_ar", ""))) if bool(item.get("active", false)) else ""
			p_lines.append("%s%s: %s [%s%s%s]" % [mark, String(item["role_ar"]), String(item["name"]), String(item["expression_ar"]), mood_suffix, w_suffix])
		var style_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
		var role_hud_ar: String = "القاضي — %s" % String(_judge_rank_info(int(save_data.get("judge_fair_rulings", 0)))["name"]) if _is_judge_role() else (("وكيل النيابة — %s" % String(_prosecutor_rank_info(int(save_data.get("prosecutor_wins", 0)))["name"])) if _is_prosecutor_role() else "محامي الدفاع")
		p_lines.append("— الدور: %s | الأسلوب: %s | النبرة: %s | المحلفون: %s" % [role_hud_ar, style_ar, courtroom.get_lawyer_tone_ar(), courtroom.get_jury_mood_ar()])
		if counter_objections_total > 0:
			p_lines.append("— ثبات الدفاع أمام النيابة: حسمت %d/%d اعتراض مضاد" % [counter_objections_won, counter_objections_total])
		if suppress_succeeded and not suppress_target_name.is_empty():
			p_lines.append("— دليل مستبعد تمهيدياً: «%s»" % suppress_target_name)
		var ex_title: String = courtroom.get_active_exhibit_title()
		if not ex_title.is_empty():
			p_lines.append("— الدليل المعروض: «%s»" % ex_title)
		parties_list_label.text = "\n".join(p_lines)
	var hud_sig: String = "%d|%d|%d|%d|%d" % [int(round(defense_momentum)), judge_fairness_score, judge_prestige, credibility, witness_cred]
	if hud_sig != last_hud_signature:
		last_hud_signature = hud_sig
		_reveal_trial_hud(3.5)


func _default_tone_for_style(style_id: String) -> String:
	if style_id == "aggressive":
		return "dramatic"
	elif style_id == "balanced":
		return "firm"
	return "calm"


func _sync_tone_button() -> void:
	if tone_btn == null:
		return
	var t_name: String = String(LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])["name"])
	tone_btn.text = "نبرة: " + t_name


func _cycle_lawyer_tone() -> void:
	var order: Array = ["calm", "firm", "dramatic"]
	var idx: int = order.find(selected_tone)
	selected_tone = String(order[(idx + 1) % order.size()])
	if courtroom != null:
		courtroom.set_lawyer_tone(selected_tone)
	_sync_tone_button()
	_sync_trial_hud()


func _on_player_interject_pressed() -> void:
	if state != "dialogue":
		return
	if current_dialogue_phase == "opening":
		if opening_interject_used:
			return
		opening_interject_used = true
	elif current_dialogue_phase == "closing":
		if closing_interject_used:
			return
		closing_interject_used = true
	else:
		return
	if interject_btn != null:
		interject_btn.visible = false
	var rival_name: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	var quote_now: String = dlg_label.text if dlg_label != null else ""
	_open_interruption_prompt("prosecutor", current_dialogue_phase, "قاطعت %s أثناء مرافعته: «%s»" % [rival_name, quote_now], Callable(), "dialogue")


func _open_interruption_prompt(interrupter: String, source_phase: String, quote_text: String, resume_cb: Callable, resume_state: String = "") -> void:
	state = "interruption_choice"
	active_interruption = {"interrupter": interrupter, "phase": source_phase, "quote": quote_text}
	interruption_resume_cb = resume_cb
	interruption_resume_state = resume_state
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	if interject_btn != null:
		interject_btn.visible = false
	if tone_btn != null:
		tone_btn.visible = false
	if sfx != null:
		sfx.play("objection" if interrupter == "prosecutor" else "gavel", -4.0)
	if courtroom != null and courtroom.visible:
		if interrupter == "prosecutor":
			courtroom.trigger_objection("prosecutor")
		else:
			courtroom.focus_on("judge", true)
			courtroom.set_speaking("judge")
			courtroom.trigger_nod("judge")
	var rival_title: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	if interrupter == "prosecutor":
		interruption_title_label.text = "مقاطعة فورية — %s!" % rival_title
	else:
		interruption_title_label.text = "مقاطعة استيضاحية من رئيس المحكمة!"
	interruption_quote_label.text = quote_text
	var mood_now: Dictionary = courtroom.get_courtroom_mood() if courtroom != null else {"judge_mood_ar": "محايد", "prosecutor_mood_ar": "متماسك"}
	var style_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
	interruption_status_label.text = "القاضي: %s | المدعي العام: %s | أسلوبك: %s | مصداقيتك: %d" % [
		String(mood_now["judge_mood_ar"]), String(mood_now["prosecutor_mood_ar"]), style_ar, credibility
	]
	for child in interruption_box.get_children():
		child.queue_free()
	var dramatic_ok: bool = (credibility >= 70 or _all_contradictions_exposed())
	var tone_cards: Array = [
		{
			"id": "calm",
			"desc": ("+6 مصداقية و+6% زخم (يرضي القاضي)" if interrupter == "judge" else "+4 مصداقية و+4% زخم (يمتص غضب النيابة)"),
			"syn": selected_style == "methodical",
		},
		{
			"id": "firm",
			"desc": ("+7 مصداقية و+8% زخم (يربك المدعي العام)" if interrupter == "prosecutor" else "+4 مصداقية و+5% زخم (رد قانوني مباشر)"),
			"syn": selected_style == "balanced",
		},
		{
			"id": "dramatic",
			"desc": ("+5 مصداقية و+12% زخم (مصداقيتك ≥ 70 أو التناقضات مكشوفة)" if dramatic_ok else "−4 مصداقية و+8% زخم (تحذير القاضي لأن المصداقية < 70)"),
			"syn": selected_style == "aggressive",
		},
	]
	for tc in tone_cards:
		var tid: String = String(tc["id"])
		var tmeta: Dictionary = LAWYER_TONES[tid]
		var syn_txt: String = " • [تناغم +2 مصداقية]" if bool(tc["syn"]) else ""
		var b_tone: String = "primary" if bool(tc["syn"]) else ("danger" if tid == "dramatic" and not dramatic_ok else "normal")
		var btn_label: String = "%s — %s%s" % [String(tmeta["btn_title"]), String(tc["desc"]), syn_txt]
		var b := _button(btn_label, 76, b_tone)
		b.pressed.connect(_resolve_interruption_tone.bind(tid))
		interruption_box.add_child(b)
	interruption_panel.visible = true
	_update_topbar()


func _resolve_interruption_tone(tone_id: String) -> void:
	interruption_panel.visible = false
	selected_tone = tone_id if LAWYER_TONES.has(tone_id) else "calm"
	tone_usage_counts[selected_tone] = int(tone_usage_counts.get(selected_tone, 0)) + 1
	interruption_count += 1
	var interrupter: String = String(active_interruption.get("interrupter", "prosecutor"))
	var tmeta: Dictionary = LAWYER_TONES[selected_tone]
	var synergy_hit: bool = (selected_style == String(tmeta["synergy_style"]))
	var cred_delta: int = 0
	var mom_delta: float = 0.0
	var judge_delta: int = 0
	var pros_delta: int = 0
	var positive_outcome: bool = true
	var rival_title: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	var reply_speaker: String = "judge"
	var reply_text: String = ""

	if selected_tone == "calm":
		cred_delta = 6 if interrupter == "judge" else 4
		mom_delta = 6.0 if interrupter == "judge" else 4.0
		judge_delta = 6 if interrupter == "judge" else 4
		pros_delta = 10 if interrupter == "prosecutor" else 6
		if synergy_hit:
			cred_delta += 2
			judge_delta += 2
			synergy_hits_count += 1
		reply_speaker = "judge"
		reply_text = "أومأ القاضي بتقدير لردك الهادئ الموثّق: «هذا هو الانضباط القانوني المطلوب في قاعة المحكمة.» وتراجع %s خطوةً للخلف." % rival_title
	elif selected_tone == "firm":
		cred_delta = 7 if interrupter == "prosecutor" else 4
		mom_delta = 8.0 if interrupter == "prosecutor" else 5.0
		judge_delta = 4 if interrupter == "prosecutor" else 3
		pros_delta = 22 if interrupter == "prosecutor" else 14
		if synergy_hit:
			cred_delta += 2
			pros_delta += 6
			synergy_hits_count += 1
		reply_speaker = "prosecutor" if interrupter == "prosecutor" else "judge"
		if interrupter == "prosecutor":
			reply_text = "ارتبك %s أمام ردك الحازم المباشر: «نتمسّك بلائحة الاتهام... لكن نطلب تثبيت التحفظ في المحضر!» وأشار القاضي بالموافقة للدفاع." % rival_title
		else:
			reply_text = "تقبّل القاضي ردك الحازم: «صياغة واضحة ومباشرة يا أستاذ. واصل مرافعتك على هذا الأساس.»"
	else:
		var dramatic_ok: bool = (credibility >= 70 or _all_contradictions_exposed())
		positive_outcome = dramatic_ok
		if dramatic_ok:
			cred_delta = 5
			mom_delta = 12.0
			judge_delta = 3
			pros_delta = 24
			if synergy_hit:
				cred_delta += 2
				mom_delta += 3.0
				synergy_hits_count += 1
			if sfx != null:
				sfx.play("murmur", -7.0)
			reply_speaker = "judge"
			reply_text = "سرت همهمة إعجاب في القاعة أمام عرضك المسرحي المتماسك! ضغط %s على أوراقه بغضب بينما قال القاضي: «حجة مؤثرة مدعومة بالوقائع.»" % rival_title
		else:
			cred_delta = -4
			mom_delta = 8.0
			judge_delta = -5
			pros_delta = -6
			if sfx != null:
				sfx.play("gavel", -4.0)
			reply_speaker = "judge"
			reply_text = "طرق القاضي بمطرقته محذّراً: «القاعة ليست مسرحاً للاستعراض قبل إثبات الوقائع يا أستاذ!» وابتسم %s بسخرية." % rival_title

	if positive_outcome:
		interruption_success_count += 1
	credibility = clampi(credibility + cred_delta, 0, 100)
	momentum_tone_bonus = clampf(momentum_tone_bonus + mom_delta, -15.0, 20.0)
	if courtroom != null:
		courtroom.adjust_courtroom_mood(judge_delta, pros_delta)
		courtroom.trigger_tone_reaction(selected_tone, interrupter, positive_outcome)
	_sync_tone_button()
	var cred_sign: String = "+" if cred_delta >= 0 else ""
	var syn_note: String = " | تناغم أسلوب «%s» مفعّل" % String(tmeta["synergy_ar"]) if synergy_hit else ""
	var summary_line: String = "[مقاطعة فورية — نبرة: %s | %s%d مصداقية | +%d%% زخم%s]" % [
		String(tmeta["name"]), cred_sign, cred_delta, int(round(mom_delta)), syn_note
	]
	transcript_entries.append(summary_line)
	state = "interruption_reply"
	_show_speaker_line(reply_speaker, reply_text + "\n" + summary_line)
	_update_topbar()


func _advance_dialogue() -> void:
	if typing:
		dlg_label.visible_ratio = 1.0
		typing = false
		return
	match state:
		"dialogue", "case_opening":
			dialogue_idx += 1
			if state == "dialogue" and current_dialogue_phase == "closing" and dialogue_idx == 1 and dialogue_idx < dialogue_lines.size() and not judge_interrupted_closing:
				judge_interrupted_closing = true
				var st_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
				_open_interruption_prompt("judge", "closing", "قاطعك القاضي أثناء المرافعة الختامية: «لاحظتُ اعتمادك الأسلوب %s طوال الجلسة؛ كيف تلخّص ركيزة دفاعك الحاسمة قبل المداولة؟»" % st_ar, Callable(), "dialogue")
				return
			if dialogue_idx < dialogue_lines.size():
				_show_dialogue_line()
			else:
				var cb: Callable = dialogue_next
				dialogue_next = Callable()
				if cb.is_valid():
					cb.call()
		"interruption_reply":
			var r_cb: Callable = interruption_resume_cb
			var r_st: String = interruption_resume_state
			interruption_resume_cb = Callable()
			interruption_resume_state = ""
			if r_cb.is_valid():
				r_cb.call()
			elif r_st == "dialogue":
				state = "dialogue"
				if dialogue_idx < dialogue_lines.size():
					_show_dialogue_line()
				else:
					var cb2: Callable = dialogue_next
					dialogue_next = Callable()
					if cb2.is_valid():
						cb2.call()
			else:
				_back_to_choices()
		"testimony_press_reply":
			state = "testimony"
			objection_btn.visible = true
			press_btn.visible = true
			_show_testimony_line()
		"testimony", "testimony_resume":
			var tlines: Array = current_case.get("testimony_lines", [])
			testimony_idx += 1
			if testimony_idx < tlines.size():
				state = "testimony"
				objection_btn.visible = true
				press_btn.visible = true
				_show_testimony_line()
			else:
				objection_btn.visible = false
				if press_btn != null:
					press_btn.visible = false
				_start_cross()
		"cross_response":
			if client_trust <= 0:
				_end_cross()
				return
			if not pending_reveal_text.is_empty():
				var rev: String = pending_reveal_text
				pending_reveal_text = ""
				state = "cross_response_reveal"
				_show_speaker_line("lawyer", rev)
			else:
				_back_to_choices()
		"cross_response_reveal":
			if bool(current_case.get("is_major", false)) and not surprise_triggered and not current_case.get("surprise_witness", {}).is_empty():
				surprise_triggered = true
				var sw: Dictionary = current_case["surprise_witness"]
				var well_prepped: bool = (inv_evidence_found or connected_bonus_active or bool(save_data.get("consultant_hired", false)))
				credibility = clampi(credibility + (10 if well_prepped else -10), 0, 100)
				_show_speaker_line("witness", "شاهد مفاجئ (%s): %s" % [String(sw["name"]), String(sw["helpful"] if well_prepped else sw["harmful"])])
				_update_topbar()
				return
			if not prosecutor_interrupted_trial and exposed_indices.size() >= 1:
				prosecutor_interrupted_trial = true
				var rival_t: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
				_open_interruption_prompt("prosecutor", "cross", "قفز %s مقاطعاً مرافعتك: «اعترض يا سيدي القاضي! الدفاع يضخّم تفصيلة جانبية لتشتيت هيئة المحكمة عن أصل التهمة!»" % rival_t, _back_to_choices, "cross")
				return
			_back_to_choices()


func _all_contradictions_exposed() -> bool:
	return exposed_indices.size() >= required_contradictions


func _mark_contradiction_exposed(cidx: int) -> void:
	if not cidx in exposed_indices:
		exposed_indices.append(cidx)
		save_data["contradictions_exposed"] = int(save_data.get("contradictions_exposed", 0)) + 1
	var drop: int = int(ceil(100.0 / float(maxi(1, required_contradictions))))
	witness_cred = maxi(0, witness_cred - drop)
	if witness_cred <= 0:
		courtroom.set_witness_stressed(true)


func _start_cross() -> void:
	state = "cross"
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	var w: Dictionary = current_case["witnesses"][int(current_case["contradiction"].get("witness", 0))]
	_show_speaker_line("witness", "«%s»" % String(w.get("statement", "")))
	typing = false
	dlg_label.visible_ratio = 1.0
	_rebuild_choices()
	_update_topbar()


func _rebuild_choices() -> void:
	for child in choices_box.get_children():
		child.queue_free()
	var cross_hdr: String = ("استجواب شاهد الدفاع (النيابة العامة) — ثغرات الدفاع المكشوفة: %d / %d" if _is_prosecutor_role() else "الاستجواب المضاد (الدفاع) — التناقضات المكشوفة: %d / %d") % [exposed_indices.size(), required_contradictions]
	choices_box.add_child(_label(cross_hdr, 28, COL_GOLD))
	if _all_contradictions_exposed():
		choices_box.add_child(_label("كشفت جميع التناقضات! انتقل للمرافعة الختامية الآن.", 28, COL_GREEN))
	for q in current_case.get("cross", []):
		var b := _button(String(q["q"]), 74)
		if q in asked:
			b.disabled = true
		b.pressed.connect(_ask_question.bind(q, b))
		choices_box.add_child(b)
	var util := HFlowContainer.new()
	util.alignment = FlowContainer.ALIGNMENT_CENTER
	util.add_theme_constant_override("h_separation", 10)
	util.add_theme_constant_override("v_separation", 8)
	util.mouse_filter = Control.MOUSE_FILTER_IGNORE
	choices_box.add_child(util)
	var w2_info: Dictionary = _get_second_witness()
	if not w2_info.is_empty():
		var w2_lbl: String = "مقابلة الشاهد الثاني: %s" % String(w2_info.get("name", "الشاهد الثاني"))
		if confrontation_done:
			w2_lbl = "تمت المقابلة (%s)" % ("كُشف التناقض" if confrontation_passed else "حُسمت")
		var w2_btn := _button(w2_lbl, 74, "normal" if confrontation_done else "danger", 240)
		w2_btn.disabled = confrontation_done
		w2_btn.pressed.connect(_summon_second_witness)
		util.add_child(w2_btn)
	if _is_prosecutor_role():
		var pw_lbl: String = "تم استدعاء شاهد النيابة" if prosecutor_witness_done else "استدعاء شاهد النيابة (إثبات)"
		var pw_b := _button(pw_lbl, 74, "normal" if prosecutor_witness_done else "primary", 230)
		pw_b.disabled = prosecutor_witness_done
		pw_b.pressed.connect(_open_prosecutor_witness_panel)
		util.add_child(pw_b)
		var pe_lbl: String = "تمت شهادة خبير النيابة" if prosecutor_expert_done else "طلب شهادة خبير النيابة"
		var pe_b := _button(pe_lbl, 74, "normal" if prosecutor_expert_done else "primary", 220)
		pe_b.disabled = prosecutor_expert_done
		pe_b.pressed.connect(_open_prosecutor_expert_panel)
		util.add_child(pe_b)
	if not _all_contradictions_exposed():
		var hb := _button("تلميح (%d)" % hints_left if hints_left > 0 else "شراء تلميح (200)", 74, "normal", 180)
		hb.pressed.connect(_use_hint)
		util.add_child(hb)
	var eb := _button("إنهاء الاستجواب والمرافعة الختامية", 74, "primary", 250)
	eb.pressed.connect(_end_cross)
	util.add_child(eb)
	choices_panel.visible = true


func _use_hint() -> void:
	if hints_left > 0:
		if hints_left < 50:
			hints_left -= 1
	else:
		if not SaveScript.spend_money(save_data, SaveScript.HINT_COST):
			choices_panel.visible = false
			state = "cross_response"
			pending_reveal_text = ""
			_show_speaker_line("lawyer", "المال غير كافٍ لشراء تلميح (التكلفة 200).")
			return
		SaveScript.save_data(save_data)
	var contras: Array = current_case.get("contradictions", [current_case["contradiction"]])
	var tc: Dictionary = contras[0]
	for i in range(contras.size()):
		if not i in exposed_indices:
			tc = contras[i]
			break
	choices_panel.visible = false
	state = "cross_response"
	pending_reveal_text = ""
	_show_speaker_line("assistant", "تلميح: " + String(tc["hint"]))
	_update_topbar()


func _ask_question(q: Dictionary, btn: Variant) -> void:
	var d: Dictionary = SaveScript.DIFFICULTIES[selected_diff]
	var st: Dictionary = SaveScript.PLEADING_STYLES[selected_style]
	var is_correct: bool = bool(q.get("correct", false))
	var is_trap: bool = bool(q.get("perjury_trap", false)) and bool(d.get("perjury_traps", false))
	if is_correct or is_trap:
		pending_question = q
		chain_selected_ids = []
		challenged_statement_text = String(q.get("q", ""))
		choices_panel.visible = false
		_open_present_evidence(is_trap)
		return
	if btn != null:
		btn.disabled = true
	asked.append(q)
	credibility = clampi(credibility + int(d["wrong_penalty"]) + int(st["wrong_extra"]), 0, 100)
	client_trust = maxi(0, client_trust - 20)
	state = "cross_response"
	choices_panel.visible = false
	pending_reveal_text = ""
	_show_speaker_line("witness", String(q["r"]))
	_update_topbar()


func _needs_evidence_chain(q: Dictionary) -> bool:
	if not bool(q.get("correct", false)):
		return false
	var cidx: int = int(q.get("contra_idx", 0))
	var contras: Array = current_case.get("contradictions", [current_case["contradiction"]])
	var contra: Dictionary = contras[clampi(cidx, 0, contras.size() - 1)]
	return contra.has("evidence_chain") and (contra["evidence_chain"] as Array).size() == 2


func _open_present_evidence(is_trap: bool) -> void:
	state = "present_evidence"
	for child in present_box.get_children():
		child.queue_free()
	var is_chain: bool = _needs_evidence_chain(pending_question)
	if objection_linking_mode:
		present_title_label.text = "اربط اعتراضك بالدليل الرسمي الذي يناقض الشهادة (+20 مصداقية):"
	elif is_trap:
		present_title_label.text = "قدّم الدليل القاطع وإلا خسرت −12 مصداقية:"
	elif is_chain:
		present_title_label.text = "سلسلة أدلة — اختر دليلين معاً (%d/2):" % chain_selected_ids.size()
	else:
		present_title_label.text = "اختر الدليل الذي يثبت التناقض (+25 للصحيح / −10 للخاطئ):"
	if not challenged_statement_text.is_empty():
		present_box.add_child(_label("القول محل المواجهة: «%s»" % challenged_statement_text, 24, COL_TEXT_DIM))
	var is_chain_now: bool = (not objection_linking_mode) and _needs_evidence_chain(pending_question)
	for e in _current_evidence_list():
		var eid: String = String(e["id"])
		var prefix: String = "[مختار] " if eid in chain_selected_ids else ""
		var row := HFlowContainer.new()
		row.alignment = FlowContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("h_separation", 10)
		row.add_theme_constant_override("v_separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b := _button("%s%s — %s" % [prefix, String(e["name"]), String(e.get("desc", ""))], 76, "normal", 420)
		b.pressed.connect(_submit_evidence.bind(e))
		row.add_child(b)
		var prev_b := _button("معاينة 3D", 76, "normal", 160)
		prev_b.pressed.connect(func() -> void:
			present_panel.visible = false
			_open_evidence_preview(e, not is_chain_now))
		row.add_child(prev_b)
		present_box.add_child(row)
	var cb := _button("تراجع", 74)
	cb.pressed.connect(_cancel_present_evidence)
	present_box.add_child(cb)
	present_panel.visible = true


func _cancel_present_evidence() -> void:
	present_panel.visible = false
	pending_question = {}
	chain_selected_ids = []
	challenged_statement_text = ""
	if objection_linking_mode:
		objection_linking_mode = false
		state = "testimony"
		objection_btn.visible = true
		if press_btn != null:
			press_btn.visible = true
		_update_topbar()
		return
	_back_to_choices()


func _submit_evidence(ev: Dictionary) -> void:
	var q: Dictionary = pending_question
	var was_obj_link: bool = objection_linking_mode
	var is_chain: bool = (not was_obj_link) and _needs_evidence_chain(q)
	var chosen_eid: String = String(ev["id"])
	if is_chain:
		if chosen_eid in chain_selected_ids:
			chain_selected_ids.erase(chosen_eid)
			_open_present_evidence(false)
			return
		chain_selected_ids.append(chosen_eid)
		if chain_selected_ids.size() < 2:
			_open_present_evidence(false)
			return

	present_panel.visible = false
	pending_question = {}
	objection_linking_mode = false
	challenged_statement_text = ""
	var d: Dictionary = SaveScript.DIFFICULTIES[selected_diff]
	var is_correct_q: bool = bool(q.get("correct", false))
	var cidx: int = int(q.get("contra_idx", 0))
	var contras: Array = current_case.get("contradictions", [current_case["contradiction"]])
	var contra: Dictionary = contras[clampi(cidx, 0, contras.size() - 1)]

	var valid_proof: bool = false
	if is_chain:
		var req_chain: Array = contra["evidence_chain"]
		valid_proof = (String(req_chain[0]) in chain_selected_ids and String(req_chain[1]) in chain_selected_ids)
	else:
		valid_proof = is_correct_q and (chosen_eid == String(contra["evidence_id"]) or chosen_eid in ["e_inv", "e_appeal", "e_archive", "e_ally"])
	chain_selected_ids = []

	if valid_proof:
		_show_world_exhibit(String(ev.get("name", "")), String(ev.get("desc", "")))
		_mark_contradiction_exposed(cidx)
		_trigger_world_objection_moment("اعتراض!", "تناقض حاسم — " + String(ev.get("name", "")), "lawyer", 0.12)
		courtroom.set_expression("witness", "scared" if witness_cred <= 0 else "nervous")
		courtroom.set_expression("prosecutor", "angry")
		courtroom.set_expression("judge", "confident")
		courtroom.set_expression("defendant", "confident")
		courtroom.trigger_nod("judge")
		courtroom.trigger_reaction("witness")
		if was_obj_link:
			objection_hit_this_trial = true
			var obj_gain: int = 20 + (3 if suppress_succeeded else 0)
			credibility = clampi(credibility + obj_gain, 0, 100)
			if sfx != null:
				sfx.play("murmur", -8.0)
			state = "cross_response_reveal"
			var sup_obj_note: String = " (+3 أثر استبعاد الدليل)" if suppress_succeeded else ""
			_show_speaker_line("lawyer", "اعتراض مقبول بالدليل القاطع «%s»! (+%d مصداقية%s)\n%s" % [String(ev.get("name", "")), obj_gain, sup_obj_note, String(contra["reveal"])])
			if not (testimony_idx in counter_objection_triggered_lines):
				counter_objection_triggered_lines.append(testimony_idx)
				_open_counter_objection("contradiction", "cross_response_reveal")
		else:
			asked.append(q)
			var bonus: int = int(d["correct_bonus"]) + (30 if is_chain else 25)
			if is_chain:
				chain_solved_this_trial = true
			if chosen_eid == "e_inv" and not inv_bonus_claimed:
				inv_bonus_claimed = true
				bonus += 10
			credibility = clampi(credibility + bonus, 0, 100)
			state = "cross_response"
			pending_reveal_text = "دليل قاطع («%s»)!\n%s" % [String(ev.get("name", "")), String(contra["reveal"])]
			_show_speaker_line("witness", String(q["r"]))
	else:
		_clear_world_exhibit()
		if was_obj_link:
			credibility = clampi(credibility - 8, 0, 100)
			client_trust = maxi(0, client_trust - 15)
			courtroom.set_expression("judge", "angry")
			courtroom.set_expression("lawyer", "nervous")
			courtroom.set_expression("defendant", "scared")
			state = "testimony_resume"
			_show_speaker_line("judge", "الدليل «%s» لا يثبت تناقضاً هنا — الاعتراض مرفوض (−8 مصداقية)." % String(ev.get("name", "")))
		else:
			var pen: int = -12 if (not is_correct_q and bool(d.get("perjury_traps", false))) else -10
			if not is_correct_q:
				asked.append(q)
			credibility = clampi(credibility + pen, 0, 100)
			client_trust = maxi(0, client_trust - 25)
			courtroom.set_expression("judge", "angry")
			courtroom.set_expression("lawyer", "nervous")
			courtroom.set_expression("witness", "confident")
			courtroom.set_expression("defendant", "scared")
			state = "cross_response"
			pending_reveal_text = ""
			_show_speaker_line("judge", "الدليل لا يثبت التناقض (%d مصداقية)." % pen)
	_update_topbar()


func _back_to_choices() -> void:
	state = "cross"
	_rebuild_choices()
	_update_topbar()


func _get_primary_witness() -> Dictionary:
	var witnesses: Array = current_case.get("witnesses", [])
	if witnesses.is_empty():
		return {}
	var idx: int = clampi(int(current_case.get("contradiction", {}).get("witness", 0)), 0, witnesses.size() - 1)
	return witnesses[idx]


func _get_second_witness() -> Dictionary:
	var witnesses: Array = current_case.get("witnesses", [])
	if witnesses.size() < 2:
		return {}
	var primary_idx: int = clampi(int(current_case.get("contradiction", {}).get("witness", 0)), 0, witnesses.size() - 1)
	var second_idx: int = 1 if primary_idx == 0 else 0
	return witnesses[second_idx]


func _build_confrontation_points(c: Dictionary) -> Array:
	var w1: Dictionary = _get_primary_witness()
	var w2: Dictionary = _get_second_witness()
	var w1_name: String = String(w1.get("name", "الشاهد الأول"))
	var w2_name: String = String(w2.get("name", "الشاهد الثاني"))
	var contra: Dictionary = c.get("contradiction", {})
	var ev_name: String = _evidence_name_by_id(String(contra.get("evidence_id", "")))
	var hint_txt: String = String(contra.get("hint", "التناقض الجوهري بين الشهادتين."))
	var p_core: Dictionary = {
		"id": "core_clash",
		"correct": true,
		"label": "تناقض الوقائع المباشر بين %s و%s (بدعم «%s»): %s" % [w1_name, w2_name, ev_name, hint_txt],
	}
	var p_minor: Dictionary = {
		"id": "minor_tone",
		"correct": false,
		"label": "اختلاف نبرة الصوت وطريقة سرد التفاصيل الثانوية بين %s و%s." % [w1_name, w2_name],
	}
	var p_proc: Dictionary = {
		"id": "procedure_order",
		"correct": false,
		"label": "ترتيب استدعاء %s إلى منصة الشهادة بعد %s." % [w2_name, w1_name],
	}
	# ترتيب عرض حتمي حسب الفصل ورقم القضية (صفر عشوائية)
	var slot: int = (int(c.get("chapter", 1)) + String(c.get("id", "c01")).length()) % 3
	if slot == 0:
		return [p_minor, p_core, p_proc]
	elif slot == 1:
		return [p_proc, p_minor, p_core]
	return [p_core, p_proc, p_minor]


func _summon_second_witness() -> void:
	if confrontation_done:
		return
	var w2: Dictionary = _get_second_witness()
	if w2.is_empty():
		return
	choices_panel.visible = false
	second_witness_summoned = true
	var w2_name: String = String(w2.get("name", "الشاهد الثاني"))
	var w2_role: String = String(w2.get("role", ""))
	var w2_stmt: String = String(w2.get("statement", ""))
	if courtroom != null:
		courtroom.summon_second_witness(w2_name, w2_role)
	if sfx != null:
		sfx.play("footsteps", -6.0)
	transcript_entries.append("[استدعاء الشاهد الثاني للمقابلة: %s (%s)]" % [w2_name, w2_role])
	current_dialogue_phase = "second_witness_summon"
	var summon_lines: Array = [
		{"s": "judge", "t": "يُستدعى الشاهد الثاني %s (%s) إلى المنصة فوراً لإجراء مقابلة مباشرة مع الشاهد الأول." % [w2_name, w2_role]},
		{"s": "witness2", "t": "أقسم أن أقول الحق. شهادتي هي: «%s»" % w2_stmt},
	]
	_play_lines(summon_lines, _open_confrontation_panel, "dialogue")
	_update_topbar()


func _open_confrontation_panel() -> void:
	state = "confrontation_choice"
	current_dialogue_phase = "confrontation"
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	if interject_btn != null:
		interject_btn.visible = false
	if tone_btn != null:
		tone_btn.visible = false
	dialogue_panel.visible = false
	choices_panel.visible = false
	confrontation_points = _build_confrontation_points(current_case)
	if courtroom != null and courtroom.visible:
		courtroom.focus_on("confrontation", true)
	_rebuild_confrontation_ui()
	confrontation_panel.visible = true
	_update_topbar()


func _cycle_confrontation_tone() -> void:
	_cycle_lawyer_tone()
	_rebuild_confrontation_ui()


func _cancel_confrontation() -> void:
	confrontation_panel.visible = false
	dialogue_panel.visible = true
	_back_to_choices()


func _rebuild_confrontation_ui() -> void:
	var w1: Dictionary = _get_primary_witness()
	var w2: Dictionary = _get_second_witness()
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var st_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
	var syn_ready: bool = (selected_style == String(tmeta["synergy_style"]))
	var syn_txt: String = " + تناغم أسلوب «%s» (+3 مصداقية)" % st_ar if syn_ready else ""
	confrontation_rules_label.text = "قارن الشهادتين جنباً إلى جنب واختر نقطة التناقض الحقيقية:\n• الاختيار الصحيح: +12 مصداقية، +14%% زخم، −35%% مصداقية الشاهد، وتعزيز المرافعة الختامية%s.\n• الاختيار الخاطئ: تحذير القاضي (−8 مصداقية و−10%% زخم)." % syn_txt
	confrontation_w1_label.text = "الشاهد الأول — %s (%s):\n«%s»" % [String(w1.get("name", "الشاهد الأول")), String(w1.get("role", "")), String(w1.get("statement", ""))]
	confrontation_w2_label.text = "الشاهد الثاني — %s (%s):\n«%s»" % [String(w2.get("name", "الشاهد الثاني")), String(w2.get("role", "")), String(w2.get("statement", ""))]
	for child in confrontation_box.get_children():
		child.queue_free()
	for pt in confrontation_points:
		var pid: String = String(pt["id"])
		var b := _button(String(pt["label"]), 76, "normal")
		b.pressed.connect(_resolve_confrontation_choice.bind(pid))
		confrontation_box.add_child(b)
	if confrontation_tone_btn != null:
		confrontation_tone_btn.text = "نبرة المواجهة: " + String(tmeta["name"])


func _resolve_confrontation_choice(point_id: String) -> void:
	confrontation_panel.visible = false
	dialogue_panel.visible = true
	confrontation_done = true
	confrontation_tone_used = selected_tone
	tone_usage_counts[selected_tone] = int(tone_usage_counts.get(selected_tone, 0)) + 1
	var is_ok: bool = (point_id == "core_clash")
	confrontation_passed = is_ok
	var w1_name: String = String(_get_primary_witness().get("name", "الشاهد الأول"))
	var w2_name: String = String(_get_second_witness().get("name", "الشاهد الثاني"))
	var rival_title: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var tone_ar: String = String(tmeta["name"])
	var synergy_hit: bool = is_ok and (selected_style == String(tmeta["synergy_style"]))
	var reply_lines: Array = []
	if is_ok:
		var cred_gain: int = 12 + (3 if synergy_hit else 0)
		if synergy_hit:
			synergy_hits_count += 1
		credibility = clampi(credibility + cred_gain, 0, 100)
		witness_cred = maxi(0, witness_cred - 35)
		momentum_tone_bonus = clampf(momentum_tone_bonus + 14.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(8, 20)
			courtroom.adjust_jury_lean(10)
			courtroom.trigger_confrontation_sequence(true, selected_tone)
			if witness_cred <= 0:
				courtroom.set_witness_stressed(true)
		if sfx != null:
			sfx.play("objection", -4.0)
			sfx.play("murmur", -7.0)
		var syn_note: String = " | تناغم أسلوب «%s» (+3 مصداقية)" % String(tmeta["synergy_ar"]) if synergy_hit else ""
		var rec_ok: String = "[مقابلة الشاهدين (%s × %s) — كشف تناقض مباشر | نبرة: %s | +%d مصداقية | +14%% زخم | −35%% مصداقية الشاهد%s]" % [w1_name, w2_name, tone_ar, cred_gain, syn_note]
		transcript_entries.append(rec_ok)
		reply_lines = [
			{"s": "lawyer", "t": "اعتراض بالمقابلة (%s)! شهادة %s تنسف رواية %s أمام هيئة المحكمة مباشرة!\n%s" % [tone_ar, w2_name, w1_name, rec_ok]},
			{"s": "witness", "t": "ارتبك %s على المنصة وهو يلتفت نحو %s: «أنا... لم أكن أعلم أنه سيُستدعى ليكشف ذلك!»" % [w1_name, w2_name]},
			{"s": "judge", "t": "أومأ القاضي بتثبيت التناقض في المحضر بينما شدّ %s أوراقه بتوتر: «مقابلة حاسمة تدعم دفاعك في المرافعة الختامية.»" % rival_title},
		]
	else:
		credibility = clampi(credibility - 8, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus - 10.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(-6, -10)
			courtroom.adjust_jury_lean(-6)
			courtroom.trigger_confrontation_sequence(false, selected_tone)
		if sfx != null:
			sfx.play("gavel", -4.0)
		var rec_bad: String = "[مقابلة الشاهدين (%s × %s) — اعتراض غير جوهري | تحذير القاضي: −8 مصداقية | −10%% زخم]" % [w1_name, w2_name]
		transcript_entries.append(rec_bad)
		reply_lines = [
			{"s": "judge", "t": "طرق القاضي بمطرقته: «هذه ليست نقطة تناقض جوهرية بين %s و%s يا أستاذ! ركّز على الوقائع.» وابتسم %s.\n%s" % [w1_name, w2_name, rival_title, rec_bad]},
		]
	current_dialogue_phase = "confrontation_result"
	_play_lines(reply_lines, _back_to_choices, "dialogue")
	_update_topbar()


func _end_cross() -> void:
	choices_panel.visible = false
	present_panel.visible = false
	current_dialogue_phase = "closing"
	_play_lines(current_case.get("closing", []), _start_closing_builder, "dialogue")


func _build_closing_cards(c: Dictionary) -> Array:
	var main_w_idx: int = int(c.get("contradiction", {}).get("witness", 0))
	var witnesses: Array = c.get("witnesses", [{}])
	var w: Dictionary = witnesses[clampi(main_w_idx, 0, maxi(0, witnesses.size() - 1))]
	var w_name: String = String(w.get("name", "الشاهد"))
	var tlines: Array = c.get("testimony_lines", [])
	var oidx: int = clampi(int(c.get("objection_idx", 0)), 0, maxi(0, tlines.size() - 1))
	var claim_txt: String = String(tlines[oidx]) if not tlines.is_empty() else String(w.get("statement", ""))
	var contra: Dictionary = c.get("contradiction", {})
	var ev_id: String = String(contra.get("evidence_id", ""))
	var ev_name: String = _evidence_name_by_id(ev_id)
	var ev_desc: String = ""
	for e in _current_evidence_list():
		if String(e.get("id", "")) == ev_id:
			ev_desc = String(e.get("desc", ""))
			break
	var client_name: String = String(c.get("client", "الموكّل"))
	var charge_txt: String = String(c.get("charge", "التهمة المنسوبة"))
	var w2_tag_txt: String = (" (وتضاربت روايته في المقابلة مع %s)" % String(_get_second_witness().get("name", "الشاهد الثاني"))) if confrontation_passed else ""
	var premise_card: Dictionary = {
		"id": "premise",
		"order": 1,
		"tag": "الادعاء محل الطعن",
		"text": "أولاً (الواقعة): ادعاء الشاهد %s في شهادته%s: «%s»" % [w_name, w2_tag_txt, claim_txt],
	}
	var proof_card: Dictionary = {
		"id": "proof",
		"order": 2,
		"tag": "الدليل الرسمي القاطع",
		"text": "ثانياً (الدليل): الدليل الرسمي «%s» — %s" % [ev_name, ev_desc],
	}
	var sup_c_txt: String = (" بعد استبعاد «%s» بحكم تمهيدي" % suppress_target_name) if (suppress_succeeded and not suppress_target_name.is_empty()) else ""
	var conclusion_txt: String = (
		"ثالثاً (الخلاصة): تفنيد رواية الدفاع بالدليل المُدين%s يثبت أركان الجريمة ويوجب إدانة %s بتهمة «%s»." % [sup_c_txt, client_name, charge_txt]
	) if _is_prosecutor_role() else (
		"ثالثاً (الخلاصة): تناقض الشهادة مع الدليل%s يسقط الاتهام ويثبت براءة %s من «%s»." % [sup_c_txt, client_name, charge_txt]
	)
	var conclusion_card: Dictionary = {
		"id": "conclusion",
		"order": 3,
		"tag": "طلب الإدانة القانونية" if _is_prosecutor_role() else "النتيجة القانونية",
		"text": conclusion_txt,
	}
	# ترتيب عرض حتمي غير محلول مسبقاً (صفر عشوائية)
	var seed_val: int = int(c.get("chapter", 1)) + String(c.get("id", "c01")).length()
	if seed_val % 2 == 0:
		return [proof_card, conclusion_card, premise_card]
	return [conclusion_card, premise_card, proof_card]


func _closing_card_by_id(cid: String) -> Dictionary:
	for card in closing_cards:
		if String(card.get("id", "")) == cid:
			return card
	return {}


func _start_closing_builder() -> void:
	state = "closing_builder"
	current_dialogue_phase = "closing_builder"
	closing_cards = _build_closing_cards(current_case)
	closing_selected_ids = []
	closing_builder_done = false
	closing_builder_passed = false
	objection_btn.visible = false
	if press_btn != null:
		press_btn.visible = false
	if interject_btn != null:
		interject_btn.visible = false
	if tone_btn != null:
		tone_btn.visible = false
	dialogue_panel.visible = false
	if courtroom != null and courtroom.visible:
		courtroom.focus_on("lawyer", true)
		courtroom.set_speaking("lawyer")
	_rebuild_closing_builder_ui()
	closing_builder_panel.visible = true
	_update_topbar()


func _reset_closing_selection() -> void:
	closing_selected_ids = []
	_rebuild_closing_builder_ui()


func _cycle_closing_builder_tone() -> void:
	_cycle_lawyer_tone()
	_rebuild_closing_builder_ui()


func _toggle_closing_card(cid: String) -> void:
	if cid in closing_selected_ids:
		closing_selected_ids.erase(cid)
	elif closing_selected_ids.size() < 3:
		closing_selected_ids.append(cid)
	_rebuild_closing_builder_ui()


func _rebuild_closing_builder_ui() -> void:
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var st_ar: String = String(SaveScript.PLEADING_STYLES.get(selected_style, SaveScript.PLEADING_STYLES["balanced"])["name"])
	var syn_ready: bool = (selected_style == String(tmeta["synergy_style"]))
	var syn_txt: String = " + تناغم أسلوب «%s» (+3 مصداقية و+4 ميل محلفين)" % st_ar if syn_ready else ""
	var cf_txt: String = " + تعزيز مقابلة الشاهدين (+2 مصداقية و+4 ميل محلفين)" if confrontation_passed else ""
	var sp_txt: String = " + أثر استبعاد الدليل (+2 مصداقية و+3 ميل محلفين)" if suppress_succeeded else ""
	var ob_txt: String = " + ثبات الاعتراضات الإجرائية (+2 مصداقية و+3 ميل محلفين)" if procedural_objections_sustained > 0 else ""
	var co_txt: String = " + حسم الاعتراضات المضادة (+2 مصداقية و+3 ميل محلفين)" if counter_objections_won > 0 else ""
	var forecast: Dictionary = _evaluate_verdict_ending()
	closing_builder_rules_label.text = "القاعدة الظاهرة: رتّب (الادعاء محل الطعن ← الدليل الرسمي القاطع ← النتيجة القانونية).\n• الترتيب الصحيح: +10 مصداقية و+12%% زخم ورضى القاضي والمحلفين%s%s%s%s%s.\n• الترتيب الخاطئ: تحذير القاضي (−6 مصداقية و−8%% زخم).\n• اتجاه الحكم الحالي قبل المرافعة: «%s» (مصداقية %d • زخم %d%%)." % [syn_txt, cf_txt, sp_txt, ob_txt, co_txt, String(forecast["title"]), credibility, int(round(float(forecast["momentum"])))]
	if closing_selected_ids.is_empty():
		closing_builder_preview_label.text = "ترتيبك الحالي: لم تختر أي بند بعد (0/3)."
	else:
		var seq_parts: Array = []
		for i in range(closing_selected_ids.size()):
			var card: Dictionary = _closing_card_by_id(String(closing_selected_ids[i]))
			seq_parts.append("%d) %s" % [i + 1, String(card.get("tag", ""))])
		closing_builder_preview_label.text = "ترتيبك الحالي (%d/3): %s" % [closing_selected_ids.size(), "  ←  ".join(seq_parts)]
	for child in closing_builder_cards_box.get_children():
		child.queue_free()
	for card in closing_cards:
		var cid: String = String(card["id"])
		var pos: int = closing_selected_ids.find(cid)
		var prefix: String = "[%d] " % (pos + 1) if pos != -1 else "[ ] "
		var b_tone: String = "primary" if pos != -1 else "normal"
		var b := _button(prefix + String(card["text"]), 78, b_tone)
		b.pressed.connect(_toggle_closing_card.bind(cid))
		closing_builder_cards_box.add_child(b)
	if closing_builder_tone_btn != null:
		closing_builder_tone_btn.text = "نبرة الإلقاء: " + String(tmeta["name"])
	if closing_builder_submit_btn != null:
		if closing_finality_warning_label != null:
			closing_finality_warning_label.text = _verdict_finality_warning_text()
		closing_builder_submit_btn.disabled = (closing_selected_ids.size() != 3)
		closing_builder_submit_btn.text = "تقديم المرافعة للمحكمة (%d/3)" % closing_selected_ids.size()


func _submit_closing_argument() -> void:
	if closing_selected_ids.size() != 3:
		return
	closing_builder_panel.visible = false
	dialogue_panel.visible = true
	closing_builder_done = true
	closing_builder_tone_used = selected_tone
	tone_usage_counts[selected_tone] = int(tone_usage_counts.get(selected_tone, 0)) + 1
	var correct_order: bool = (
		String(closing_selected_ids[0]) == "premise"
		and String(closing_selected_ids[1]) == "proof"
		and String(closing_selected_ids[2]) == "conclusion"
	)
	closing_builder_passed = correct_order
	var tmeta: Dictionary = LAWYER_TONES.get(selected_tone, LAWYER_TONES["calm"])
	var tone_ar: String = String(tmeta["name"])
	var synergy_hit: bool = correct_order and (selected_style == String(tmeta["synergy_style"]))
	var rival_title: String = String(SaveScript.get_chapter(int(current_case.get("chapter", 1)))["rival_title"])
	var chosen_summary: Array = []
	for i in range(3):
		var c_item: Dictionary = _closing_card_by_id(String(closing_selected_ids[i]))
		chosen_summary.append("%d) %s" % [i + 1, String(c_item.get("tag", ""))])
	var order_line: String = " ← ".join(chosen_summary)
	var presentation_lines: Array = []
	if correct_order:
		var pros_boost_c: int = 3 if (_is_prosecutor_role() and (prosecutor_witness_passed or prosecutor_expert_passed)) else 0
		var pros_boost_j: int = 4 if (_is_prosecutor_role() and (prosecutor_witness_passed or prosecutor_expert_passed)) else 0
		var lb_boost_c: int = LOGIC_BOARD_OK_CLOSING_CRED if logic_board_passed else 0
		var lb_boost_j: int = LOGIC_BOARD_OK_CLOSING_JURY if logic_board_passed else 0
		var cred_gain: int = 10 + (3 if synergy_hit else 0) + (2 if confrontation_passed else 0) + (2 if suppress_succeeded else 0) + (2 if procedural_objections_sustained > 0 else 0) + (2 if counter_objections_won > 0 else 0) + pros_boost_c + lb_boost_c
		var jury_gain: int = 12 + (4 if synergy_hit else 0) + (4 if confrontation_passed else 0) + (3 if suppress_succeeded else 0) + (3 if procedural_objections_sustained > 0 else 0) + (3 if counter_objections_won > 0 else 0) + pros_boost_j + lb_boost_j
		if synergy_hit:
			synergy_hits_count += 1
		credibility = clampi(credibility + cred_gain, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus + 12.0, -15.0, 20.0)
		var ev_id: String = String(current_case.get("contradiction", {}).get("evidence_id", ""))
		var ev_name: String = _evidence_name_by_id(ev_id)
		if courtroom != null:
			courtroom.show_exhibit_prop(ev_name, "")
			courtroom.adjust_courtroom_mood(6, 18)
			courtroom.adjust_jury_lean(jury_gain)
			courtroom.trigger_closing_showcase(true, selected_tone)
		if sfx != null:
			sfx.play("murmur", -7.0)
		var syn_note: String = " | تناغم أسلوب «%s» (+3 مصداقية)" % String(tmeta["synergy_ar"]) if synergy_hit else ""
		var rec: String = "[بناء المرافعة الختامية — ترتيب منطقي صحيح (%s) | نبرة: %s | +%d مصداقية | +12%% زخم%s]" % [order_line, tone_ar, cred_gain, syn_note]
		transcript_entries.append(rec)
		presentation_lines = [
			{"s": "lawyer", "t": "مرافعتي الختامية (%s): %s\n%s" % [tone_ar, order_line, rec]},
			{"s": "judge", "t": "أومأ القاضي بإعجاب، وسرت همهمة اقتناع بين هيئة المحلفين (%s): «تسلسل منطقي متماسك يربط الواقعة بالدليل القاطع ويصل إلى نتيجته دون ثغرة.» بينما التزم %s الصمت." % [courtroom.get_jury_mood_ar() if courtroom != null else "مقتنعة بالبراءة", rival_title]},
		]
	else:
		credibility = clampi(credibility - 6, 0, 100)
		momentum_tone_bonus = clampf(momentum_tone_bonus - 8.0, -15.0, 20.0)
		if courtroom != null:
			courtroom.adjust_courtroom_mood(-6, -8)
			courtroom.adjust_jury_lean(-8)
			courtroom.trigger_closing_showcase(false, selected_tone)
		if sfx != null:
			sfx.play("gavel", -4.0)
		var rec_bad: String = "[بناء المرافعة الختامية — ترتيب مرتبك (%s) | تحذير القاضي: −6 مصداقية | −8%% زخم]" % order_line
		transcript_entries.append(rec_bad)
		presentation_lines = [
			{"s": "lawyer", "t": "قدّمت المرافعة الختامية (%s) بالترتيب: %s\n%s" % [tone_ar, order_line, rec_bad]},
			{"s": "judge", "t": "طرق القاضي بمطرقته محذّراً، وبدا التردد على هيئة المحلفين (%s): «ترتيب مرافعتك غير متماسك يا أستاذ! المنطق القانوني يبدأ بعرض الادعاء محل الطعن، ثم الدليل القاطع، ثم النتيجة القانونية.» وابتسم %s بارتياح." % [courtroom.get_jury_mood_ar() if courtroom != null else "تميل للاتهام", rival_title]},
		]
	current_dialogue_phase = "closing_showcase"
	_play_lines(presentation_lines, _start_deliberation, "dialogue")
	_update_topbar()


func _evidence_name_by_id(eid: String) -> String:
	for e in _current_evidence_list():
		if String(e["id"]) == eid:
			return String(e["name"])
	return eid


func _build_post_verdict_review() -> String:
	var rev_role_ar: String = "القاضي (إدارة الجلسة والحكم)" if _is_judge_role() else ("وكيل النيابة (الاتهام)" if _is_prosecutor_role() else "محامي الدفاع (البراءة)")
	var lines: Array = ["مراجعة ما بعد الحكم — الدور: %s:" % rev_role_ar]
	if not last_ending_data.is_empty():
		lines.append("• النهاية المحققة: «%s» — الشرط: %s" % [String(last_ending_data.get("title", "")), String(last_ending_data.get("criteria_ar", ""))])
		lines.append("• مؤشرات الحسم: مصداقية %d | زخم %d%% | ميل المحلفين %d | ثقة الموكّل %d" % [
			int(last_ending_data.get("credibility", credibility)),
			int(round(float(last_ending_data.get("momentum", defense_momentum)))),
			int(last_ending_data.get("jury_lean", 0)),
			int(last_ending_data.get("client_trust", client_trust))
		])
	var contras: Array = current_case.get("contradictions", [current_case["contradiction"]])
	for i in range(contras.size()):
		var con: Dictionary = contras[i]
		var status: String = "كشفته" if i in exposed_indices else "فاتك"
		var proof_txt: String = "الدليل الحاسم: «%s»" % _evidence_name_by_id(String(con["evidence_id"]))
		if con.has("evidence_chain"):
			var ch: Array = con["evidence_chain"]
			proof_txt = "سلسلة دليلين: «%s» + «%s»" % [_evidence_name_by_id(String(ch[0])), _evidence_name_by_id(String(ch[1]))]
		lines.append("• التناقض %d (%s): %s" % [i + 1, status, proof_txt])
	if interruption_count > 0 or courtroom != null:
		var mood_end: Dictionary = courtroom.get_courtroom_mood() if courtroom != null else {"judge_mood_ar": "محايد", "prosecutor_mood_ar": "متماسك"}
		var dominant_tone: String = "calm"
		var max_t: int = -1
		for tk in ["calm", "firm", "dramatic"]:
			var cnt: int = int(tone_usage_counts.get(tk, 0))
			if cnt > max_t:
				max_t = cnt
				dominant_tone = tk
		var dom_ar: String = String(LAWYER_TONES[dominant_tone]["name"])
		lines.append("• الحوار التفاعلي: حسمت %d/%d مقاطعة | النبرة الغالبة: %s | تناغم الأسلوب: %d | القاضي: %s | المدعي: %s | المحلفون: %s" % [
			interruption_success_count, interruption_count, dom_ar, synergy_hits_count,
			String(mood_end["judge_mood_ar"]), String(mood_end["prosecutor_mood_ar"]),
			String(mood_end.get("jury_mood_ar", "مترددة"))
		])
	if _current_case_has_client_lie() and (not _is_prosecutor_role()) and (not _is_judge_role()):
		var cl_rev: String = "مواجهة ناجحة (+%d مصداقية، +%d ثقة)" % [CLIENT_LIE_CONFRONT_OK_CRED, CLIENT_LIE_CONFRONT_OK_TRUST]
		if client_lie_status == "confronted_wrong":
			cl_rev = "مواجهة بدليل خاطئ (%d مصداقية، %d ثقة)" % [CLIENT_LIE_CONFRONT_BAD_CRED, CLIENT_LIE_CONFRONT_BAD_TRUST]
		elif client_lie_status in ["none", "detected", "ignored"]:
			cl_rev = "تجاهل/عدم مواجهة الكذبة (%d مصداقية عند الحكم)" % CLIENT_LIE_IGNORE_VERDICT_CRED
		lines.append("• كذبة الموكّل: %s" % cl_rev)
	if is_training_replay:
		var sv_cur: Dictionary = (save_data.get("story_verdicts", {}) as Dictionary).get(String(current_case.get("id", "")), {}) as Dictionary
		lines.append("• سجل القصة: هذه الجولة «تدريب» — الحكم القانوني الأول المسجّل نهائياً لم يتغير («%s»)." % String(sv_cur.get("ending_title", "")))
	else:
		lines.append("• سجل القصة: سُجّل هذا الحكم نهائياً في سجل الأحكام القانونية.")
	if logic_board_done:
		var lb_rev: String = "تسلسل صحيح (+%d مصداقية، +%d%% زخم، +%d محلفين، ومكافأة المرافعة)" % [LOGIC_BOARD_OK_CRED, int(round(LOGIC_BOARD_OK_MOM)), LOGIC_BOARD_OK_JURY] if logic_board_passed else "تسلسل خاطئ (%d مصداقية)" % LOGIC_BOARD_BAD_CRED
		lines.append("• لوحة المنطق: %s" % lb_rev)
	if not last_press_entry.is_empty():
		var pr_r: int = int(last_press_entry.get("rep_delta", 0))
		var pr_p: int = int(last_press_entry.get("pub_delta", 0))
		var pr_l: int = int(last_press_entry.get("rel_delta", 0))
		var pr_rs: String = "+" if pr_r >= 0 else ""
		var pr_ps: String = "+" if pr_p >= 0 else ""
		var pr_ls: String = "+" if pr_l >= 0 else ""
		lines.append("• عناوين الصحافة (%s): «%s» | سمعة %s%d • رأي عام %s%d • ثقة موكّلين %s%d" % [
			String(last_press_entry.get("paper", "")), String(last_press_entry.get("headline", "")),
			pr_rs, pr_r, pr_ps, pr_p, pr_ls, pr_l
		])
	if _is_judge_role():
		var j_f_cnt: int = int(save_data.get("judge_fair_rulings", 0))
		var j_rk_s: String = String(_judge_rank_info(j_f_cnt)["name"])
		var j_med_s: String = (" | وسام «ميزان العدالة» ✓" if bool(save_data.get("scale_of_justice_medal", false)) else "") + (" | وسام «قاضٍ لا يُستأنف عليه» ✓" if bool(save_data.get("unappealable_judge_medal", false)) else "")
		var j_sent_s: String = (" | تقدير العقوبة: " + String(JUDGE_SENTENCING_TIERS[judge_sentence_tier]["name"])) if JUDGE_SENTENCING_TIERS.has(judge_sentence_tier) else ""
		lines.append("• المسيرة القضائية: %s (%d مثالية / %d عادلة / %d جائرة)%s%s | عدالة الجلسة: %d/100" % [
			j_rk_s, int(save_data.get("judge_exemplary_rulings", 0)), int(save_data.get("judge_fair_only_rulings", 0)),
			int(save_data.get("judge_unfair_rulings", 0)), j_med_s, j_sent_s, judge_fairness_score
		])
		if not judge_last_appeal_review.is_empty():
			lines.append("• مراجعة الاستئناف: %s | هيبة المنصة: %d%% | سلسلة بلا استئناف: %d/5" % [
				"قابلة للاستئناف (الحكم العادل: %s)" % String(judge_last_appeal_review.get("recommended_verdict_ar", "براءة")) if bool(judge_last_appeal_review.get("appealable", false)) else "غير قابلة للاستئناف ✓",
				judge_prestige, int(save_data.get("judge_unappealable_streak", 0))
			])
		if not judge_decisions_log.is_empty():
			lines.append("• قرارات المنصة: " + " | ".join(judge_decisions_log))
	if _is_prosecutor_role():
		var pwins_r: int = int(save_data.get("prosecutor_wins", 0))
		var prk_r: Dictionary = _prosecutor_rank_info(pwins_r)
		var pmedal_s: String = " | وسام «نيابة بلا هزيمة» ✓" if bool(save_data.get("prosecutor_undefeated_medal", false)) else ""
		var pprep_s: String = (" | تحضير النيابة: +%d مصداقية / +%d%% زخم" % [prosecutor_prep_cred_applied, int(round(prosecutor_prep_mom_applied))]) if (prosecutor_prep_cred_applied > 0 or prosecutor_prep_mom_applied > 0.0) else ""
		lines.append("• مسيرة النيابة: %s (%d إدانة / %d براءة • سلسلة %d)%s%s | لائحة الاتهام: %s | شاهد النيابة: %s | خبير النيابة: %s" % [
			String(prk_r["name"]), pwins_r, int(save_data.get("prosecutor_losses", 0)), int(save_data.get("prosecutor_streak", 0)), pmedal_s, pprep_s,
			"مُثبتة" if indictment_done else "—",
			("نجح" if prosecutor_witness_passed else "لم يُحسم") if prosecutor_witness_done else "لم يُستدعَ",
			("أُعتمد التقرير" if prosecutor_expert_passed else "رُفض السؤال") if prosecutor_expert_done else "لم يُطلب"
		])

	if not last_relationship_summary.is_empty():
		lines.append("• العلاقات بعد الجلسة: " + last_relationship_summary)
	var off_rec_pv: Dictionary = _office_achievement_record(save_data)
	if int(off_rec_pv["tasks_done"]) > 0 or bool(off_rec_pv["golden_medal"]):
		var gm_pv: String = " | وسام سمعة المكتب الذهبية ✓" if bool(off_rec_pv["golden_medal"]) else ""
		lines.append("• سمعة المكتب: %s (%d/%d مهمة • %d استشارة)%s" % [String(off_rec_pv["rank_name"]), int(off_rec_pv["tasks_done"]), int(off_rec_pv["tasks_total"]), int(off_rec_pv["consultations_done"]), gm_pv])
	if office_prep_momentum_applied > 0.0 or office_prep_trust_applied > 0:
		lines.append("• تجهيز مهام المكتب (%s): +%d%% زخم بداية | +%d ثقة موكّل" % [
			office_prep_task_title if not office_prep_task_title.is_empty() else "مهام المكتب",
			int(round(office_prep_momentum_applied)), office_prep_trust_applied
		])
	if counter_objections_total > 0:
		lines.append("• الاعتراضات المضادة من النيابة: حسمت %d/%d سجالاً مضاداً" % [counter_objections_won, counter_objections_total])
	if procedural_objections_attempted > 0:
		var g_names: Array = []
		for gid in objection_grounds_sustained:
			g_names.append(String(_objection_ground_meta(String(gid))["name"]))
		var g_list: String = "، ".join(g_names) if not g_names.is_empty() else "لا يوجد اعتراض مقبول"
		lines.append("• الاعتراضات القانونية الإجرائية: قُبل %d/%d (%s)" % [procedural_objections_sustained, procedural_objections_attempted, g_list])
	if suppress_attempted:
		var sp_rev: String = "استُبعد «%s» بحكم تمهيدي (+8 مصداقية / +10%% زخم)" % suppress_target_name if suppress_succeeded else "رُفض الطعن في «%s» وبقي في الملف (−8 مصداقية / −8%% زخم)" % suppress_target_name
		lines.append("• الطعن في قبول الأدلة: %s" % sp_rev)
	if confrontation_done:
		var cf_status: String = "كُشف التناقض بين الشاهدين (+12 مصداقية)" if confrontation_passed else "اعتراض غير جوهري (−8 مصداقية)"
		var cf_tone_ar: String = String(LAWYER_TONES.get(confrontation_tone_used, LAWYER_TONES["calm"])["name"])
		lines.append("• مقابلة الشاهد الثاني (%s × %s): %s | نبرة المواجهة: %s" % [
			String(_get_primary_witness().get("name", "الشاهد الأول")),
			String(_get_second_witness().get("name", "الشاهد الثاني")),
			cf_status, cf_tone_ar
		])
	if closing_builder_done:
		var cb_status: String = "ترتيب منطقي صحيح (+10 مصداقية)" if closing_builder_passed else "ترتيب مرتبك (تحذير القاضي −6)"
		var cb_tone_ar: String = String(LAWYER_TONES.get(closing_builder_tone_used, LAWYER_TONES["calm"])["name"])
		lines.append("• بناء المرافعة الختامية: %s | نبرة الإلقاء: %s" % [cb_status, cb_tone_ar])
	return "\n".join(lines)


func _start_deliberation() -> void:
	current_dialogue_phase = "deliberation"
	if sfx != null:
		sfx.play("gavel", -4.0)
		sfx.play("murmur", -9.0)
	var delib_lines: Array = [
		{"s": "judge", "t": "ختمت المرافعات. ترفع المحكمة الجلسة للمداولة ومراجعة الأدلة قبل النطق بالحكم."},
		{"s": "judge", "t": "بعد المداولة والاطلاع على محضر الاستجواب والأدلة المقدّمة، تنطق المحكمة بالحكم الآن."},
	]
	_play_lines(delib_lines, _show_verdict, "dialogue")


func _evaluate_verdict_ending() -> Dictionary:
	var exposed_ratio: float = float(exposed_indices.size()) / float(maxi(1, required_contradictions))
	var mom_now: float = clampf(float(credibility) * 0.65 + exposed_ratio * 35.0 + momentum_tone_bonus, 0.0, 100.0)
	defense_momentum = mom_now
	var mood_now: Dictionary = courtroom.get_courtroom_mood() if courtroom != null else {"jury_lean": 0, "judge_disposition": 0}
	var j_lean: int = int(mood_now.get("jury_lean", 0))
	var all_exp: bool = _all_contradictions_exposed()
	var out: Dictionary = {}
	if _is_judge_role():
		var exp_jv: String = _expected_judge_verdict()
		var j_match: bool = (judge_final_verdict_choice == exp_jv)
		var jeid: String = "judge_unfair_ruling"
		if j_match and judge_fairness_score >= 85:
			jeid = "judge_exemplary_ruling"
		elif j_match and judge_fairness_score >= 60:
			jeid = "judge_fair_ruling"
		out = (JUDGE_VERDICT_ENDINGS[jeid] as Dictionary).duplicate(true)
		out["credibility"] = judge_fairness_score
		out["momentum"] = float(judge_fairness_score)
		out["jury_lean"] = j_lean
		out["client_trust"] = client_trust
		return out
	if _is_prosecutor_role():
		var peid: String = "prosecutor_full_acquittal"
		if all_exp and client_trust > 0:
			if credibility >= 80 and mom_now >= 70.0 and client_trust >= 60 and (j_lean >= 6 or closing_builder_passed or confrontation_passed or counter_objections_won >= 1):
				peid = "prosecutor_full_conviction"
			else:
				peid = "prosecutor_reduced_conviction"
		elif suppress_succeeded and procedural_objections_sustained >= 1 and credibility >= 55:
			peid = "prosecutor_mistrial"
		elif credibility >= 45 and (mom_now >= 40.0 or closing_builder_passed or confrontation_passed or procedural_objections_sustained >= 1 or suppress_succeeded or counter_objections_won >= 1):
			peid = "prosecutor_doubt_acquittal"
		else:
			peid = "prosecutor_full_acquittal"
		out = (PROSECUTOR_VERDICT_ENDINGS[peid] as Dictionary).duplicate(true)
	else:
		var eid: String = "full_conviction"
		if all_exp and client_trust > 0:
			if credibility >= 80 and mom_now >= 70.0 and client_trust >= 60 and (j_lean >= 6 or closing_builder_passed or confrontation_passed or counter_objections_won >= 1):
				eid = "full_acquittal"
			else:
				eid = "reasonable_doubt"
		elif suppress_succeeded and procedural_objections_sustained >= 1 and credibility >= 55:
			eid = "mistrial_procedural"
		elif credibility >= 45 and (mom_now >= 40.0 or closing_builder_passed or confrontation_passed or procedural_objections_sustained >= 1 or suppress_succeeded or counter_objections_won >= 1):
			eid = "reduced_conviction"
		else:
			eid = "full_conviction"
		out = (VERDICT_ENDINGS[eid] as Dictionary).duplicate(true)
	out["credibility"] = credibility
	out["momentum"] = mom_now
	out["jury_lean"] = j_lean
	out["client_trust"] = client_trust
	return out


func _show_verdict() -> void:
	if sfx != null:
		sfx.play("gavel", -3.0)
	state = "verdict"
	_hide_all_screens()
	_play_cinematic_fade(0.78)
	menu_backdrop.visible = false
	courtroom.visible = true
	courtroom.activate_camera()

	var d: Dictionary = SaveScript.DIFFICULTIES[selected_diff]
	var st: Dictionary = SaveScript.PLEADING_STYLES[selected_style]
	if (not _is_prosecutor_role()) and (not _is_judge_role()) and _current_case_has_client_lie() and client_lie_status in ["none", "detected", "ignored"]:
		credibility = clampi(credibility + CLIENT_LIE_IGNORE_VERDICT_CRED, 0, 100)
		transcript_entries.append("[كذبة الموكّل انكشفت في الجلسة دون مواجهة: %d مصداقية عند الحكم]" % CLIENT_LIE_IGNORE_VERDICT_CRED)
	last_ending_data = _evaluate_verdict_ending()
	last_ending_id = String(last_ending_data["id"])
	last_won = bool(last_ending_data["counts_as_win"])
	var score_adj: int = -35
	if last_ending_id in ["full_acquittal", "prosecutor_full_conviction", "judge_exemplary_ruling"]:
		score_adj = 18
	elif last_ending_id in ["reasonable_doubt", "prosecutor_reduced_conviction", "judge_fair_ruling"]:
		score_adj = 10
	elif last_ending_id in ["mistrial_procedural", "prosecutor_mistrial"]:
		score_adj = -10
	elif last_ending_id in ["reduced_conviction", "prosecutor_doubt_acquittal"]:
		score_adj = -20
	var base_score_metric: int = judge_fairness_score if _is_judge_role() else credibility
	last_score = clampi(base_score_metric + (int(st["score_bonus"]) if last_won else 0) + score_adj, 0, 100)
	last_stars = SaveScript.compute_stars(last_won, last_score, selected_diff)

	var completed: Dictionary = save_data.get("completed", {})
	var cid: String = String(current_case["id"])
	var old: Dictionary = completed.get(cid, {})
	var sv_map: Dictionary = save_data.get("story_verdicts", {}) as Dictionary
	var is_first_story_verdict: bool = not sv_map.has(cid)
	is_training_replay = not is_first_story_verdict

	var fee_mult: float = float(last_ending_data["fee_mult"])
	if last_won:
		fee_mult += float(_office_rep_rank_info(_completed_legal_aid_count(save_data))["fee_bonus_mult"])
	if _is_prosecutor_role() and last_won:
		fee_mult += _prosecutor_streak_bonus_mult(save_data)
	elif _is_judge_role() and last_won:
		fee_mult += float(_judge_rank_info(int(save_data.get("judge_fair_rulings", 0)))["fee_bonus_mult"])
	var base_calc_fee: int = SaveScript.calculate_fee(selected_diff, maxi(1, last_stars), int(save_data.get("office_level", 1)))
	last_fee_earned = (int(round(float(base_calc_fee) * fee_mult)) if fee_mult > 0.0 else 0) if is_first_story_verdict else 0
	if last_fee_earned > 0:
		SaveScript.apply_earnings(save_data, last_fee_earned)
	var rep_base: int = int(last_ending_data["rep_base"])
	var rep_change: int = (int(round(float(rep_base) * float(d["rep_mult"]))) if rep_base > 0 else rep_base) if is_first_story_verdict else 0
	if is_first_story_verdict and _is_judge_role() and JUDGE_SENTENCING_TIERS.has(judge_sentence_tier):
		rep_change += int(JUDGE_SENTENCING_TIERS[judge_sentence_tier]["rep_mod"])
	var bar_base: int = int(last_ending_data["bar_base"])
	var bar_change: int = ((bar_base if (not witness_bribed and not archive_bribed) else 0) if bar_base > 0 else bar_base) if is_first_story_verdict else 0
	var pub_delta: int = int(last_ending_data["pub_delta"]) if is_first_story_verdict else 0
	if is_first_story_verdict and last_won:
		SaveScript.update_staff_levels(save_data)

	if is_first_story_verdict:
		save_data["rep"] = clampi(int(save_data.get("rep", 50)) + rep_change, 0, 100)
		save_data["bar_standing"] = clampi(int(save_data.get("bar_standing", 55)) + bar_change, 0, 100)
		save_data["public_opinion"] = clampi(int(save_data.get("public_opinion", 50)) + pub_delta, 0, 100)
	if last_won and (is_first_story_verdict or not bool(old.get("won", false))):
		save_data["wins"] = int(save_data.get("wins", 0)) + 1
		if is_first_story_verdict:
			save_data["win_streak"] = int(save_data.get("win_streak", 0)) + 1
			save_data["best_streak"] = maxi(int(save_data.get("best_streak", 0)), int(save_data["win_streak"]))
		if selected_diff == "expert":
			save_data["expert_wins"] = int(save_data.get("expert_wins", 0)) + 1
		if bool(current_case.get("is_major", false)):
			save_data["major_wins"] = int(save_data.get("major_wins", 0)) + 1
	elif is_first_story_verdict and (not last_won) and last_ending_id != "mistrial_procedural" and last_ending_id != "prosecutor_mistrial":
		save_data["losses"] = int(save_data.get("losses", 0)) + 1
		save_data["win_streak"] = 0

	var wk: Dictionary = SaveScript.advance_week(save_data) if is_first_story_verdict else {"cost": 0}
	if _is_prosecutor_role():
		if last_won and (is_first_story_verdict or not bool(old.get("prosecutor_won", false))):
			save_data["prosecutor_wins"] = int(save_data.get("prosecutor_wins", 0)) + 1
		if is_first_story_verdict:
			_record_prosecutor_career_result(last_won, last_ending_id)
	elif _is_judge_role():
		if is_first_story_verdict:
			_record_judge_career_result(last_ending_id)
	completed[cid] = {
		"won": bool(old.get("won", false)) or last_won,
		"score": maxi(int(old.get("score", 0)), last_score),
		"stars": maxi(int(old.get("stars", 0)), last_stars),
		"ending_id": last_ending_id,
		"prosecutor_won": bool(old.get("prosecutor_won", false)) or (_is_prosecutor_role() and last_won),
		"judge_fair_won": bool(old.get("judge_fair_won", false)) or (_is_judge_role() and last_won),
	}
	save_data["completed"] = completed
	if is_first_story_verdict:
		var wk_now_sv: int = maxi(1, int(save_data.get("week", 1)))
		sv_map[cid] = {
			"ending_id": last_ending_id,
			"ending_title": String(last_ending_data["title"]),
			"won": last_won,
			"score": last_score,
			"stars": last_stars,
			"week": wk_now_sv,
			"date_ar": "الأسبوع %d — الفصل %d" % [wk_now_sv, int(current_case.get("chapter", 1))],
			"role": selected_role,
		}
		save_data["story_verdicts"] = sv_map
	SaveScript.check_achievements(save_data, {
		"stars": last_stars,
		"objection_hit": objection_hit_this_trial,
		"found_inv_evidence": inv_evidence_found,
		"won_on_appeal": last_won and is_appeal_run,
		"chain_solved": chain_solved_this_trial,
	})
	var press_rep_d: int = 0
	var press_pub_d: int = 0
	if is_first_story_verdict:
		_update_relationships_after_verdict(last_ending_id, int(current_case.get("chapter", 1)))
		var press_rec: Dictionary = _record_press_headline(last_ending_id, current_case)
		press_rep_d = int(press_rec.get("rep_delta", 0))
		press_pub_d = int(press_rec.get("pub_delta", 0))
	SaveScript.save_data(save_data)

	var total_rep_change: int = rep_change + press_rep_d
	var total_pub_delta: int = pub_delta + press_pub_d
	var rep_sign_tr: String = "+" if total_rep_change >= 0 else ""
	transcript_entries.append("[الحكم النهائي: %s | النتيجة %d/100 | الأتعاب +%d | السمعة %s%d]" % [
		String(last_ending_data["title"]), last_score, last_fee_earned, rep_sign_tr, total_rep_change
	])
	if courtroom != null and courtroom.has_method("start_verdict_ceremony"):
		courtroom.start_verdict_ceremony(last_won)
	verdict_screen.visible = true
	var stars_str: String = ("  " + "★".repeat(last_stars) + "☆".repeat(3 - last_stars)) if last_won else ""
	verdict_title_label.text = ("[تدريب] " if is_training_replay else "") + String(last_ending_data["title"]) + stars_str
	verdict_title_label.add_theme_color_override("font_color", last_ending_data["color"] as Color)
	var ch_meta: Dictionary = SaveScript.get_chapter(int(current_case.get("chapter", 1)))
	var rival_note: String = String(ch_meta["rival_win_comment"] if last_won else ch_meta["rival_lose_comment"])
	var case_story: String = String(current_case["win"] if last_won else current_case["lose"])
	var rep_sign: String = "+" if total_rep_change >= 0 else ""
	var bar_sign: String = "+" if bar_change >= 0 else ""
	var pub_sign: String = "+" if total_pub_delta >= 0 else ""
	verdict_body_label.text = "%s\n%s\n\nتعليق %s: «%s»\n\nالنتيجة: %d/100 • الأتعاب: +%d • مصاريف الأسبوع: −%d\nالسمعة: %d (%s%d) • النقابة: %s%d • الرأي العام: %s%d\nاللقب: %s" % [
		String(last_ending_data["summary_ar"]),
		case_story,
		String(ch_meta["rival_title"]),
		rival_note,
		last_score, last_fee_earned, int(wk["cost"]),
		int(save_data["rep"]), rep_sign, total_rep_change,
		bar_sign, bar_change,
		pub_sign, total_pub_delta,
		SaveScript.rank_name(int(save_data["rep"]), int(save_data["wins"]))]
	verdict_review_label.text = _build_post_verdict_review()
	if verdict_press_btn != null:
		verdict_press_btn.visible = is_first_story_verdict
	verdict_appeal_button.visible = (not last_won) and (not appeal_used) and (not _is_judge_role())
	if last_ending_id == "mistrial_procedural" or last_ending_id == "prosecutor_mistrial":
		verdict_appeal_button.text = "إعادة المحاكمة بدليل إضافي (بعد بطلان الإجراءات)"
	else:
		verdict_appeal_button.text = "استئناف الحكم — فرصة أخيرة بدليل جديد"
	var next_c: Dictionary = _next_unlocked_case()
	verdict_next_button.visible = not next_c.is_empty()
	if not next_c.is_empty():
		verdict_next_button.text = "القضية التالية: " + String(next_c["title"])
	_update_topbar()


func _start_appeal() -> void:
	appeal_used = true
	is_appeal_run = true
	_start_trial(current_case)


func _next_unlocked_case() -> Dictionary:
	var completed: Dictionary = save_data.get("completed", {})
	var found_current := false
	for c in cases:
		if String(c["id"]) == String(current_case.get("id", "")):
			found_current = true
			continue
		if not found_current:
			continue
		if SaveScript.is_case_unlocked(c, save_data) and not bool(completed.get(c["id"], {}).get("won", false)):
			return c
	return {}


func _next_case() -> void:
	var next_c: Dictionary = _next_unlocked_case()
	if next_c.is_empty():
		_show_menu()
	else:
		_begin_case_intro(next_c, 1)
