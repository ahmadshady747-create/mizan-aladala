extends SceneTree
## فحص مستقل للنماذج البشرية الستة (.glb) وأطوالها وحركاتها وإخفاء الأسلحة والقضايا الخمسين

const HumanChar = preload("res://scripts/human_character.gd")
const CasesScript = preload("res://scripts/cases.gd")


func _init() -> void:
	var root_node := Node3D.new()
	root.add_child(root_node)

	var test_order := ["shaun", "matt", "sam", "lis", "casual_female", "character"]
	var role_map := {
		"shaun": "judge",
		"matt": "prosecutor",
		"sam": "lawyer",
		"lis": "defendant",
		"casual_female": "witness",
		"character": "bailiff",
	}

	var all_ok: bool = true
	var anim_counts: Array = []

	for mid in test_order:
		var spec: Dictionary = HumanChar.MODEL_SPECS[mid]
		var actor := HumanChar.new()
		root_node.add_child(actor)
		var loaded: bool = actor.load_glb_by_id(mid, role_map[mid])
		var diag: Dictionary = actor.get_diagnostics()

		var expected_scale: float = float(spec["scale"])
		var actual_scale: float = float(diag["armature_scale"])
		var expected_anims: int = int(spec["anims"])
		var actual_anims: int = int(diag["anim_count"])
		var weapons: Array = diag["visible_weapons"]
		anim_counts.append(actual_anims)

		var scale_ok: bool = absf(actual_scale - expected_scale) < 0.005
		var anim_ok: bool = (actual_anims == expected_anims)
		var clean_ok: bool = weapons.is_empty()

		if not (loaded and scale_ok and anim_ok and clean_ok):
			all_ok = false
			push_error("[SMOKE FAIL] %s -> loaded=%s scale=%.2f/%.2f anims=%d/%d weapons=%s" % [
				mid, str(loaded), actual_scale, expected_scale, actual_anims, expected_anims, str(weapons)
			])
		else:
			print("[SMOKE OK] %s | scale=%.2f | anims=%d | hidden_weapons=verified" % [
				mid, actual_scale, actual_anims
			])

	var all_cases: Array = CasesScript.all()
	if all_cases.size() != 50:
		all_ok = false
		push_error("[CASE AUDIT FAIL] Expected 50 cases, got %d" % all_cases.size())
	else:
		print("[CASE AUDIT OK] Total verified cases = %d" % all_cases.size())

	print("Animation summary (Shaun/Matt/Sam/Lis/Casual_Female/Character): ", anim_counts)
	quit(0 if all_ok else 1)
