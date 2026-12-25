extends RefCounted
## SaveManager — حفظ وتحميل تقدّم اللاعب (الإصدار 1.4.0)
## 50 قضية (5 فصول × 10 قضايا)، مهام مكتب قصيرة (Legal Aid)، بلا عشوائية، وبلا مؤقتات تلقائية.

const PATH := "user://court_save.json"
const VERSION := "1.4.32"

const WEEKLY_OFFICE_EXPENSE := 1000
const HINT_COST := 200
const INVESTIGATION_COST := 500
const MAJOR_PREP_FEE := 2000
const JUNIOR_WAGE := 800
const CONSULTANT_WAGE := 1200

const BRIBE_WITNESS_COST := 1500
const BRIBE_WITNESS_MAX_SAFE := 1
const BRIBE_ARCHIVE_COST := 800
const BRIBE_ARCHIVE_MIN_BAR := 50
const BRIBE_SCANDAL_FINE := 3000

const PLEADING_STYLES := {
	"balanced": {"name": "متزن", "desc": "بلا مخاطرة إضافية: قواعد القضية كما هي.", "start_cred": 0, "wrong_extra": 0, "score_bonus": 0},
	"aggressive": {"name": "هجومي", "desc": "+8 نقاط نتيجة عند الفوز، لكن −5 إضافية عند كل سؤال خاطئ.", "start_cred": 0, "wrong_extra": -5, "score_bonus": 8},
	"methodical": {"name": "منهجي بالأدلة", "desc": "+8 مصداقية بداية، لكن −4 نقاط من النتيجة النهائية للبطء.", "start_cred": 8, "wrong_extra": 0, "score_bonus": -4},
}

const OFFICE_TIERS := [
	{"level": 1, "name": "مكتب متواضع", "cost": 0, "desc": "يفتح الفصول 1 إلى 3 — مصاريف أسبوعية 1000."},
	{"level": 2, "name": "مكتب محترم", "cost": 4000, "desc": "مطلوب لفتح قضايا الفصلين 4 و5."},
	{"level": 3, "name": "مكتب فخم", "cost": 10000, "desc": "يمنح +10% أتعاباً إضافية عند كل فوز."},
]

# سلّم الألقاب المحدّث لمسيرة 50 قضية
const RANKS := [
	{"name": "محامٍ مبتدئ", "req_wins": 0, "req_rep": 0},
	{"name": "محامٍ صاعد", "req_wins": 5, "req_rep": 55},
	{"name": "محامٍ مشهور", "req_wins": 12, "req_rep": 68},
	{"name": "محامي القضايا الكبرى", "req_wins": 20, "req_rep": 80},
	{"name": "أسطورة المحاكم", "req_wins": 30, "req_rep": 92},
]

# الفصول الخمسة (10 قضايا لكل فصل = 50 قضية، شروط الفتح: 0 / 5 / 10 / 16 / 22)
const CHAPTERS := [
	{
		"id": 1, "name": "الفصل الأول: سرقات", "theme": "سرقات", "req_wins": 0, "req_office": 1,
		"rival": "زياد الحربي", "rival_title": "المدعي الصاعد زياد الحربي",
		"rival_win_comment": "همف... حظ مبتدئين. سنرى ما ستفعله في القضايا القادمة.",
		"rival_lose_comment": "كما توقعت تماماً. القاعة لا ترحم من يأتي بلا حجة محكمة.",
	},
	{
		"id": 2, "name": "الفصل الثاني: تزوير واحتيال", "theme": "تزوير واحتيال", "req_wins": 5, "req_office": 1,
		"rival": "سلمى المنصوري", "rival_title": "خبيرة التزوير سلمى المنصوري",
		"rival_win_comment": "قراءة دقيقة للتفاصيل... يبدو أنني استخففت بك قليلاً.",
		"rival_lose_comment": "قضايا الاحتيال تحتاج عيناً فاحصة، لا حماساً فارغاً.",
	},
	{
		"id": 3, "name": "الفصل الثالث: جرائم عنف", "theme": "جرائم عنف", "req_wins": 10, "req_office": 1,
		"rival": "طلال السويدي", "rival_title": "مدعي الجنايات طلال السويدي",
		"rival_win_comment": "حجة صلبة... أعترف أنك انتزعت البراءة بجدارة.",
		"rival_lose_comment": "الدفاع الضعيف في الجنايات يعني السجن الفوري لموكلك.",
	},
	{
		"id": 4, "name": "الفصل الرابع: قضايا كبرى", "theme": "قضايا كبرى", "req_wins": 16, "req_office": 2,
		"rival": "نور الدين العابد", "rival_title": "رئيس النيابة نور الدين العابد",
		"rival_win_comment": "مرافعة استثنائية أمام الرأي العام... اسمك سيُذكر طويلاً.",
		"rival_lose_comment": "الضغط كان أكبر منك. القضايا الكبرى لها أهلها.",
	},
	{
		"id": 5, "name": "الفصل الخامس: قضايا مستحيلة", "theme": "قضايا مستحيلة", "req_wins": 22, "req_office": 2,
		"rival": "منذر الكيلاني", "rival_title": "المستشار الأعلى منذر الكيلاني",
		"rival_win_comment": "مذهل... لأول مرة في حياتي المهنية أقف عاجزاً أمام منطق خصمي.",
		"rival_lose_comment": "القضايا المستحيلة سُمّيت كذلك لسبب وجيه. عُد حين تنضج أكثر.",
	},
]

const DIFFICULTIES := {
	"beginner": {
		"id": "beginner", "name": "مبتدئ",
		"desc": "تلميحات متاحة • خطأ −2 • صحيح +15 • بداية 100 • أتعاب 500",
		"start_cred": 100, "wrong_penalty": -2, "correct_bonus": 15,
		"hints": 99, "extra_lie": false, "perjury_traps": false,
		"rep_mult": 1.0, "star_bonus": 0, "base_fee": 500,
	},
	"medium": {
		"id": "medium", "name": "متوسط",
		"desc": "تلميح واحد • خطأ −5 • صحيح +15 • بداية 100 • أتعاب 1500",
		"start_cred": 100, "wrong_penalty": -5, "correct_bonus": 15,
		"hints": 1, "extra_lie": false, "perjury_traps": false,
		"rep_mult": 1.2, "star_bonus": 0, "base_fee": 1500,
	},
	"hard": {
		"id": "hard", "name": "صعب",
		"desc": "بلا تلميحات • خطأ −10 • إفادة مضللة إضافية • بداية 100 • أتعاب 4000",
		"start_cred": 100, "wrong_penalty": -10, "correct_bonus": 15,
		"hints": 0, "extra_lie": true, "perjury_traps": false,
		"rep_mult": 1.5, "star_bonus": 1, "base_fee": 4000,
	},
	"expert": {
		"id": "expert", "name": "خبير",
		"desc": "صعب + فخاخ شهادة زور + بداية 80 • أتعاب 10000 ويفتح القضايا الحصرية",
		"start_cred": 80, "wrong_penalty": -10, "correct_bonus": 15,
		"hints": 0, "extra_lie": true, "perjury_traps": true,
		"rep_mult": 2.0, "star_bonus": 1, "base_fee": 10000,
	},
}

# مهام مكتب قصيرة (استشارات ومراجعة عقود بين القضايا — بلا عشوائية، مكافأة ثابتة)
const LEGAL_AID_TASKS := [
	{
		"id": "t01", "title": "مراجعة عقد إيجار محل", "client": "ماهر التاجر",
		"question": "العقد ينص على زيادة الإيجار 50% شهرياً دون إشعار مسبق. ما البند المخالف؟",
		"options": [
			{"t": "الزيادة التعسفية دون إشعار مسبق تخالف عرف الإيجار التجاري.", "ok": true},
			{"t": "توقيع المؤجر بالحبر الأزرق يبطل العقد.", "ok": false},
			{"t": "كتابة العقد من صفحتين يجعله غير صالح.", "ok": false},
		],
		"fee": 400, "rep": 2, "bar": 2,
	},
	{
		"id": "t02", "title": "استشارة شيك مؤجّل", "client": "سلمى الموردة",
		"question": "استلمت الموكلة شيكاً بتاريخ لاحق وارتدّ بلا رصيد في موعده. ما الإجراء الأول الصحيح؟",
		"options": [
			{"t": "الحصول على شهادة رفض رسمية من المصرف لإثبات عدم وجود رصيد.", "ok": true},
			{"t": "تمزيق الشيك وكتابة شيك جديد بدلاً منه.", "ok": false},
			{"t": "الانتظار سنة كاملة قبل المطالبة.", "ok": false},
		],
		"fee": 400, "rep": 2, "bar": 2,
	},
	{
		"id": "t03", "title": "نزاع كفالة جهاز", "client": "رائد المهندس",
		"question": "رفض المتجر إصلاح جهاز تعطل خلال شهر الضمان بحجة أن العلبة الكرتونية مفقودة. ما الرأي القانوني؟",
		"options": [
			{"t": "فاتورة الشراء والرقم التسلسلي يكفيان للضمان ولا تُشترط العلبة.", "ok": true},
			{"t": "فقدان العلبة يسقط حق المشتري في الضمان فوراً.", "ok": false},
			{"t": "الضمان يسري على اللون الخارجي للجهاز فقط.", "ok": false},
		],
		"fee": 450, "rep": 2, "bar": 2,
	},
	{
		"id": "t04", "title": "فصل تعسفي من العمل", "client": "هند المحاسبة",
		"question": "فُصلت الموظفة فجأة دون إنذار كتابي أو تحقيق إداري رغم عقدها السنوي الساري. ما حقها؟",
		"options": [
			{"t": "المطالبة بتعويض الفصل التعسفي ومستحقات نهاية الخدمة كاملة.", "ok": true},
			{"t": "لا حق لها لأن صاحب العمل يملك المكتب.", "ok": false},
			{"t": "تدفع غرامة للشركة بسبب انتهاء عملها.", "ok": false},
		],
		"fee": 500, "rep": 2, "bar": 3,
	},
	{
		"id": "t05", "title": "عقد بيع سيارة مستعملة", "client": "أكرم السائق",
		"question": "اكتشف المشتري بعد يومين أن عدّاد المسافة مُرجَع للخلف بـ 100 ألف كم. ما الأساس القانوني للفسخ؟",
		"options": [
			{"t": "التدليس والعيب الخفي يجيزان فسخ العقد واسترداد الثمن.", "ok": true},
			{"t": "البيع نهائي ولا يُفسخ حتى مع الغش المثبت.", "ok": false},
			{"t": "يكتفي المشتري بتغيير إطارات السيارة فقط.", "ok": false},
		],
		"fee": 500, "rep": 3, "bar": 2,
	},
	{
		"id": "t06", "title": "حقوق تأليف كتاب", "client": "زياد الكاتب",
		"question": "نشرت دار طباعة فصولاً من كتابه دون إذن مكتوب أو ذكر اسمه. ما الإجراء السليم؟",
		"options": [
			{"t": "توجيه إنذار قضائي لوقف النشر والمطالبة بتعويض التعدي على الملكية الفكرية.", "ok": true},
			{"t": "إعادة نشر الكتاب مجاناً دون مطالبة قانونية.", "ok": false},
			{"t": "تغيير عنوان الكتاب فقط دون مقاضاة الدار.", "ok": false},
		],
		"fee": 550, "rep": 3, "bar": 3,
	},
]

# مدونة السوابق القضائية (تُفتح بالفوز في القضايا الكبرى الخمس، وتمنح +2 مصداقية بداية لكل سابقة)
const LEGAL_PRECEDENTS := [
	{"case_id": "c11", "title": "سابقة بطلان القرائن المنفردة", "desc": "سجل التحكم الإلكتروني يبطل الشهادة السماعية (+2 مصداقية بداية دائمة)."},
	{"case_id": "c12", "title": "سابقة استحالة التاريخ المادي", "desc": "تناقض تاريخ الورق والأصباغ يهدم حجية العقد والوثيقة (+2 مصداقية بداية دائمة)."},
	{"case_id": "c18", "title": "سابقة استحالة الموقع المزدوج", "desc": "تعارض السجلات الملاحية واللاسلكية يثبت تواطؤ الشاهد (+2 مصداقية بداية دائمة)."},
	{"case_id": "c24", "title": "سابقة حماية المبلّغ وكشف التواطؤ المؤسسي", "desc": "تزامن السجلات الرقمية يبطل المحاضر المصطنعة (+2 مصداقية بداية دائمة)."},
	{"case_id": "c30", "title": "سابقة بطلان الشهادة الملقّنة والختم المنقول", "desc": "الفحص المجهري والزمني يعلو على كل شهادة مصلحية (+2 مصداقية بداية دائمة)."},
]

const ACHIEVEMENTS := [
	{"id": "first_win", "name": "أول براءة", "desc": "الفوز بأول قضية في مسيرتك المهنية."},
	{"id": "streak_5", "name": "سلسلة لا تُقهر", "desc": "تحقيق 5 انتصارات متتالية دون خسارة."},
	{"id": "expert_win", "name": "قاهر المستحيل", "desc": "الفوز بقضية على مستوى خبير."},
	{"id": "expose_10", "name": "كاشف الأكاذيب", "desc": "كشف 10 تناقضات إجمالاً في المحاكم."},
	{"id": "major_win", "name": "بطل القضايا الكبرى", "desc": "الفوز بإحدى القضايا الكبرى في نهاية الفصول."},
	{"id": "perfect_3stars", "name": "مرافعة مثالية", "desc": "الحصول على تقييم 3 نجوم في أي قضية."},
	{"id": "objection_master", "name": "قنّاص الاعتراضات", "desc": "كشف تناقض فوراً بزر اعتراض! في اللحظة الصحيحة."},
	{"id": "investigator", "name": "المحقق الدقيق", "desc": "العثور على دليل إضافي من معاينة مسرح الجريمة."},
	{"id": "appeal_comeback", "name": "العودة من الهزيمة", "desc": "الفوز بقضية بعد استخدام فرصة الاستئناف."},
	{"id": "legal_aid_3", "name": "نصير الموكلين", "desc": "إنجاز 3 مهام استشارية بنجاح من شاشة المكتب."},
	{"id": "chain_master", "name": "سيد سلاسل الأدلة", "desc": "إثبات تناقض في قضية كبرى بالجمع بين دليلين معاً."},
	{"id": "office_luxury", "name": "مكتب النخبة", "desc": "ترقية مكتبك القانوني إلى مستوى «مكتب فخم»."},
]


static func default_data() -> Dictionary:
	return {
		"rep": 50,
		"wins": 0,
		"losses": 0,
		"win_streak": 0,
		"best_streak": 0,
		"contradictions_exposed": 0,
		"expert_wins": 0,
		"major_wins": 0,
		"public_opinion": 50,
		"bar_standing": 55,
		"money": 3000,
		"debt": 0,
		"week": 1,
		"office_level": 1,
		"tutorial_enabled": true,
		"sound_muted": false,
		"junior_hired": false,
		"junior_level": 1,
		"junior_wins": 0,
		"junior_auto_chapters": {},
		"consultant_hired": false,
		"consultant_level": 1,
		"consultant_wins": 0,
		"completed": {},
		"completed_tasks": {},
		"achievements": {},
		"completed_prosecutor_tasks": {},
		"relationships": {},
		"press_archive": [],
		"story_verdicts": {},
		"office_consultations_done": 0,
		"office_prep_momentum": 0.0,
		"office_prep_trust": 0,
		"office_prep_last_title": "",
		"golden_office_rep_medal": false,
		"prosecutor_wins": 0,
		"prosecutor_losses": 0,
		"prosecutor_streak": 0,
		"prosecutor_best_streak": 0,
		"prosecutor_undefeated_medal": false,
		"prosecutor_prep_cred": 0,
		"prosecutor_prep_momentum": 0.0,
		"prosecutor_prep_last_title": "",
		"judge_fair_rulings": 0,
		"judge_exemplary_rulings": 0,
		"judge_fair_only_rulings": 0,
		"judge_unfair_rulings": 0,
		"judge_unappealable_streak": 0,
		"judge_best_unappealable_streak": 0,
		"scale_of_justice_medal": false,
		"unappealable_judge_medal": false,
	}


static func load_data() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return default_data()
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return default_data()
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return default_data()
	var d: Dictionary = default_data()
	for k in parsed.keys():
		if d.has(k):
			d[k] = parsed[k]
	d["rep"] = clampi(int(d["rep"]), 0, 100)
	d["public_opinion"] = clampi(int(d["public_opinion"]), 0, 100)
	d["bar_standing"] = clampi(int(d["bar_standing"]), 0, 100)
	d["money"] = maxi(0, int(d["money"]))
	d["debt"] = maxi(0, int(d["debt"]))
	d["week"] = maxi(1, int(d["week"]))
	d["office_level"] = clampi(int(d["office_level"]), 1, 3)
	d["wins"] = maxi(0, int(d["wins"]))
	d["losses"] = maxi(0, int(d["losses"]))
	d["win_streak"] = maxi(0, int(d["win_streak"]))
	d["best_streak"] = maxi(0, int(d["best_streak"]))
	d["contradictions_exposed"] = maxi(0, int(d["contradictions_exposed"]))
	d["expert_wins"] = maxi(0, int(d["expert_wins"]))
	d["major_wins"] = maxi(0, int(d["major_wins"]))
	d["tutorial_enabled"] = bool(d["tutorial_enabled"])
	d["sound_muted"] = bool(d["sound_muted"])
	d["junior_hired"] = bool(d["junior_hired"])
	d["junior_level"] = clampi(int(d["junior_level"]), 1, 3)
	d["junior_wins"] = maxi(0, int(d["junior_wins"]))
	d["consultant_hired"] = bool(d["consultant_hired"])
	d["consultant_level"] = clampi(int(d["consultant_level"]), 1, 3)
	d["consultant_wins"] = maxi(0, int(d["consultant_wins"]))
	if not (d["junior_auto_chapters"] is Dictionary):
		d["junior_auto_chapters"] = {}
	if not (d["completed"] is Dictionary):
		d["completed"] = {}
	if not (d["completed_tasks"] is Dictionary):
		d["completed_tasks"] = {}
	if not (d["achievements"] is Dictionary):
		d["achievements"] = {}
	d["office_consultations_done"] = maxi(0, int(d["office_consultations_done"]))
	d["office_prep_momentum"] = float(d["office_prep_momentum"])
	d["office_prep_trust"] = maxi(0, int(d["office_prep_trust"]))
	d["office_prep_last_title"] = String(d["office_prep_last_title"])
	d["golden_office_rep_medal"] = bool(d["golden_office_rep_medal"])
	d["prosecutor_wins"] = maxi(0, int(d["prosecutor_wins"]))
	d["prosecutor_losses"] = maxi(0, int(d["prosecutor_losses"]))
	d["prosecutor_streak"] = maxi(0, int(d["prosecutor_streak"]))
	d["prosecutor_best_streak"] = maxi(0, int(d["prosecutor_best_streak"]))
	d["prosecutor_undefeated_medal"] = bool(d["prosecutor_undefeated_medal"])
	d["prosecutor_prep_cred"] = maxi(0, int(d["prosecutor_prep_cred"]))
	d["prosecutor_prep_momentum"] = float(d["prosecutor_prep_momentum"])
	d["prosecutor_prep_last_title"] = String(d["prosecutor_prep_last_title"])
	d["judge_fair_rulings"] = maxi(0, int(d["judge_fair_rulings"]))
	d["judge_exemplary_rulings"] = maxi(0, int(d["judge_exemplary_rulings"]))
	d["judge_fair_only_rulings"] = maxi(0, int(d["judge_fair_only_rulings"]))
	d["judge_unfair_rulings"] = maxi(0, int(d["judge_unfair_rulings"]))
	d["judge_unappealable_streak"] = maxi(0, int(d["judge_unappealable_streak"]))
	d["judge_best_unappealable_streak"] = maxi(0, int(d["judge_best_unappealable_streak"]))
	d["scale_of_justice_medal"] = bool(d["scale_of_justice_medal"])
	d["unappealable_judge_medal"] = bool(d["unappealable_judge_medal"])
	if not (d["completed_prosecutor_tasks"] is Dictionary):
		d["completed_prosecutor_tasks"] = {}
	if not (d["relationships"] is Dictionary):
		d["relationships"] = {}
	if not (d["press_archive"] is Array):
		d["press_archive"] = []
	if not (d["story_verdicts"] is Dictionary):
		d["story_verdicts"] = {}
	return d


static func save_data(data: Dictionary) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


static func rank_name(rep: int, wins: int = 0) -> String:
	var current: String = String(RANKS[0]["name"])
	for r in RANKS:
		if wins >= int(r["req_wins"]) and rep >= int(r["req_rep"]):
			current = String(r["name"])
	return current


static func get_chapter(chapter_id: int) -> Dictionary:
	for ch in CHAPTERS:
		if int(ch["id"]) == chapter_id:
			return ch
	return CHAPTERS[0]


static func get_office_tier(level: int) -> Dictionary:
	for t in OFFICE_TIERS:
		if int(t["level"]) == level:
			return t
	return OFFICE_TIERS[0]


static func is_chapter_unlocked(chapter_id: int, wins: int, office_level: int = 3) -> bool:
	var ch: Dictionary = get_chapter(chapter_id)
	return wins >= int(ch.get("req_wins", 0)) and office_level >= int(ch.get("req_office", 1))


static func is_case_unlocked(c: Dictionary, data: Dictionary) -> bool:
	var wins: int = int(data.get("wins", 0))
	var expert_wins: int = int(data.get("expert_wins", 0))
	var office_lvl: int = int(data.get("office_level", 1))
	var ch_id: int = int(c.get("chapter", 1))
	if not is_chapter_unlocked(ch_id, wins, office_lvl):
		return false
	if expert_wins < int(c.get("req_expert_wins", 0)):
		return false
	return true


static func next_legal_aid_task(data: Dictionary) -> Dictionary:
	var done: Dictionary = data.get("completed_tasks", {})
	for t in LEGAL_AID_TASKS:
		if not bool(done.get(String(t["id"]), false)):
			return t
	return {}


static func bar_status_text(bar: int) -> String:
	if bar >= 70:
		return "توصية النقابة (+5 مصداقية وخصم −500 رسوم كبرى)"
	if bar < 35:
		return "مراجعة تأديبية (+500 رسوم كبرى)"
	if bar < 50:
		return "تحت الرقابة (رشوة الأرشيف تنكشف حتماً)"
	return "معتمدة"


static func effective_major_fee(bar: int) -> int:
	if bar >= 70:
		return MAJOR_PREP_FEE - 500
	if bar < 35:
		return MAJOR_PREP_FEE + 500
	return MAJOR_PREP_FEE


static func bar_cred_bonus(bar: int) -> int:
	return 5 if bar >= 70 else 0


static func will_witness_bribe_expose(bribe_count_in_case: int) -> bool:
	return bribe_count_in_case >= BRIBE_WITNESS_MAX_SAFE


static func will_archive_bribe_expose(bar_standing: int) -> bool:
	return bar_standing < BRIBE_ARCHIVE_MIN_BAR


static func calculate_fee(diff_id: String, stars: int, office_level: int) -> int:
	var d: Dictionary = DIFFICULTIES.get(diff_id, DIFFICULTIES["medium"])
	var base: float = float(d.get("base_fee", 1500))
	var star_mult: float = 0.8 + float(maxi(1, stars)) * 0.2
	var office_mult: float = 1.1 if office_level >= 3 else 1.0
	return int(round(base * star_mult * office_mult))


static func apply_earnings(data: Dictionary, amount: int) -> Dictionary:
	var debt: int = int(data.get("debt", 0))
	var paid_debt: int = mini(debt, amount)
	debt -= paid_debt
	var net_money: int = amount - paid_debt
	data["debt"] = debt
	data["money"] = int(data.get("money", 0)) + net_money
	return {"paid_debt": paid_debt, "net_money": net_money}


static func weekly_total_cost(data: Dictionary) -> int:
	var total: int = WEEKLY_OFFICE_EXPENSE
	if bool(data.get("junior_hired", false)):
		total += JUNIOR_WAGE
	if bool(data.get("consultant_hired", false)):
		total += CONSULTANT_WAGE
	return total


static func advance_week(data: Dictionary) -> Dictionary:
	var cost: int = weekly_total_cost(data)
	var money: int = int(data.get("money", 0))
	var debt: int = int(data.get("debt", 0))
	var rep_pen: int = 0
	if money >= cost:
		money -= cost
	else:
		var shortfall: int = cost - money
		money = 0
		debt += shortfall
		rep_pen = -3
		data["rep"] = clampi(int(data.get("rep", 50)) + rep_pen, 0, 100)
	data["money"] = money
	data["debt"] = debt
	data["week"] = int(data.get("week", 1)) + 1
	return {"cost": cost, "debt": debt, "rep_penalty": rep_pen}


static func spend_money(data: Dictionary, amount: int) -> bool:
	var money: int = int(data.get("money", 0))
	if money < amount:
		return false
	data["money"] = money - amount
	return true


static func upgrade_office(data: Dictionary) -> bool:
	var cur: int = int(data.get("office_level", 1))
	if cur >= 3:
		return false
	var nxt: Dictionary = get_office_tier(cur + 1)
	if not spend_money(data, int(nxt["cost"])):
		return false
	data["office_level"] = cur + 1
	return true


static func update_staff_levels(data: Dictionary) -> void:
	if bool(data.get("junior_hired", false)):
		var jw: int = int(data.get("junior_wins", 0)) + 1
		data["junior_wins"] = jw
		data["junior_level"] = clampi(1 + int(jw / 3), 1, 3)
	if bool(data.get("consultant_hired", false)):
		var cw: int = int(data.get("consultant_wins", 0)) + 1
		data["consultant_wins"] = cw
		data["consultant_level"] = clampi(1 + int(cw / 3), 1, 3)


static func judge_mood_bonus(public_opinion: int) -> int:
	if public_opinion >= 65:
		return 5
	if public_opinion <= 35:
		return -5
	return 0


static func compute_stars(won: bool, score: int, diff_id: String) -> int:
	if not won:
		return 0
	var diff: Dictionary = DIFFICULTIES.get(diff_id, DIFFICULTIES["medium"])
	var bonus: int = int(diff.get("star_bonus", 0))
	var base_stars: int = 1
	if score >= 90:
		base_stars = 3
	elif score >= 75:
		base_stars = 2
	return clampi(base_stars + bonus, 1, 3)


static func check_achievements(data: Dictionary, ctx: Dictionary) -> Array:
	var unlocked: Dictionary = data.get("achievements", {})
	var newly: Array = []
	var checks := {
		"first_win": int(data.get("wins", 0)) >= 1,
		"streak_5": int(data.get("best_streak", 0)) >= 5,
		"expert_win": int(data.get("expert_wins", 0)) >= 1,
		"expose_10": int(data.get("contradictions_exposed", 0)) >= 10,
		"major_win": int(data.get("major_wins", 0)) >= 1,
		"perfect_3stars": int(ctx.get("stars", 0)) >= 3,
		"objection_master": bool(ctx.get("objection_hit", false)),
		"investigator": bool(ctx.get("found_inv_evidence", false)),
		"appeal_comeback": bool(ctx.get("won_on_appeal", false)),
		"legal_aid_3": data.get("completed_tasks", {}).size() >= 3,
		"chain_master": bool(ctx.get("chain_solved", false)),
		"office_luxury": int(data.get("office_level", 1)) >= 3,
	}
	for a in ACHIEVEMENTS:
		var aid: String = String(a["id"])
		if not bool(unlocked.get(aid, false)) and bool(checks.get(aid, false)):
			unlocked[aid] = true
			newly.append(String(a["name"]))
	data["achievements"] = unlocked
	return newly


static func unlocked_precedents(data: Dictionary) -> Array:
	var completed: Dictionary = data.get("completed", {})
	var res: Array = []
	for p in LEGAL_PRECEDENTS:
		if bool(completed.get(String(p["case_id"]), {}).get("won", false)):
			res.append(p)
	return res


static func precedent_cred_bonus(data: Dictionary) -> int:
	return unlocked_precedents(data).size() * 2
