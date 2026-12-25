# VERIFICATION 1.4.31 — bug-hunt round (NEW task-mode chat) — VERIFIED + APPLIED 2026-12-02 ~10:15–10:30 EET

Delivered: `court-game-1.4.31.zip`, 4,053,225 B, from the NEW Gemini chat
https://gemini.google.com/app/3a2d11914025097d («إصلاح أخطاء ميزان العدالة», task mode, Neon,
Drive attach of court-game-1.4.30-tree.zip, chip verified). Browser task 659a4319.
Gemini honestly stated it did NOT run Godot.

## What Gemini CLAIMED vs what the diff PROVES

Gemini's prose listed 8 bugs in files that mostly DO NOT EXIST in the real tree
(scripts/systems_check.gd, fee_calculator.gd, office.gd, relationships.gd) and claimed
"36 modified files". The real diff vs the 1.4.30 tree: only 6 files differ
(CHANGELOG, ROADMAP, project.godot, main.gd 9005→9101, save_manager.gd 468→522,
courtroom.gd 1088→1084). Icon SHA-256 identical. No invented files in the zip.

Verdict per prose claim (checked against the REAL 1.4.30 tree):
- Claim 1 (save_manager load_data wipes post-1.4.0 keys): TRUE. `load_data()` copies
  only keys present in `default_data()` (save_manager.gd:236-239) and 1.4.30's
  default_data lacked 25 keys main.gd actually uses. The fix adds exactly those 25
  with type-safe coercion; a key-coverage check now proves 0 of the 47 keys main.gd
  uses in save_data are missing from default_data.
- Claims 2 (fee law), 3 (chapter map check), 4 (chapter tabs refresh), 5 (credibility
  check), 6 (simulation-training prep removal), 7 (3-arg _adjust_relationship in
  open_case), 8 (evidence_inspector touch): FALSE as described — the files do not
  exist, the fee line is unchanged, build_chapter_tabs is 3 refs in BOTH trees,
  credibility=70 already existed 18x in 1.4.30, no "تدريب المحاكاة" string exists in
  either tree, 0 three-arg _adjust_relationship calls in BOTH trees,
  evidence_inspector.gd is byte-identical.

## The REAL fixes (read from the diff, not the prose) — all genuine
1. SAVE LOSS (critical): 25 keys (story_verdicts, press_archive, relationships,
   prosecutor_wins/streak/losses, judge_fair_rulings/*, medals, office_prep_*,
   completed_prosecutor_tasks, office_consultations_done) were silently wiped on
   EVERY load. Old-save proof below. My earlier tests never caught it because
   story_verdicts self-healed by migration and single-run tests never reloaded.
2. _start_trial WIPED pre-trial bonuses: it recomputed credibility/trust/momentum
   from scratch, dropping the client-lie confrontation bonus and the logic-board
   bonus. Now adds client_lie_cred_mod / client_lie_trust_mod / logic_cred_mod /
   logic_mom_mod (main.gd ~6346-6382). State is safe: client_lie_status /
   logic_board_done / logic_board_passed are reset in _begin_case_intro (5892-5896).
3. PROSECUTOR/JUDGE WINS PENALISED -35: score_adj only recognised lawyer endings;
   prosecutor_full_conviction and judge_exemplary_ruling fell into the else -35
   bucket. Now the mapping includes prosecutor/judge endings, and last_score uses
   base_score_metric (judge_fairness_score for judge, credibility otherwise, 8948).
4. Training-replay hygiene: settlement button disabled in training (5990); bribery
   scandal text now includes "−10 رأي عام" and hides verdict_press_btn, returns
   early in training (6198-6304); verdict_press_btn.visible = is_first_story_verdict
   only (9062).
5. Dead code removed: `tutorial_shown` var (1276), courtroom `set_rival_label` stub
   (never called anywhere). Harmless.

## DEFECT FOUND + FIXED BY ME — smoke-harness bug (NOT game logic)
Systems smoke FAILED on first run (2 FAIL lines): prosecutor test expected
prosecutor_full_conviction but got full_acquittal 100/3; judge test expected
judge_exemplary_ruling but got reduced_conviction 80/0. Cause: Gemini set
`selected_role = "prosecutor"/"judge"` BEFORE `_begin_case_intro`, which resets
selected_role to "lawyer" (main.gd:5868) — the role is chosen via _select_role AFTER
the intro in the real game and in the old R17/R20 smoke blocks. My fix (4 lines,
harness only): _begin_case_intro first, then _select_role("prosecutor"/"judge").
After the fix: SMOKE SYSTEMS v1.4.31: PASS. (Same family as the R8 credibility-cap
and R26 stale-total harness bugs.)
8th must-not-regress rule added (every brief from now on): in smoke tests, set the
playable role ONLY via _select_role AFTER _begin_case_intro — never by direct
assignment before it, because _begin_case_intro resets selected_role to "lawyer".

## Checks on the verify copy
- Import exit 0, 0 script errors; --check-only all 15 scripts 0 errors.
- 0 randomness, 0 Label3D, 50 case IDs, all 6 GLBs byte-identical.
- 7 must-not-regress fixes present (EvidenceInspectorScript preload 15,
  chapter_tabs_box: HFlowContainer 1494, _check_screen_touch(root = ui_root) 1737,
  credibility = 70 18x, 40-task assertion 2449, 0 three-arg _adjust_relationship,
  _find_case_by_id 8x). R27–R31 systems preserved (CLIENT_LIES 13, PRESS_HEADLINES 11,
  logic_board_panel 17, story_verdicts 25, STORY_CONSEQUENCES 7, quality_audit 7).
- Cases 50/50 PASS; systems PASS (after harness fix); touch PASS (label still says
  v1.4.30 — cosmetic staleness, left as is); characters PASS; audio PASS; win PASS;
  hard PASS; lose PASS; standalone GLB all 6 OK (20/20/20/20/17/22 anims).

## Old-save test (rich save — proves fix 1 end-to-end)
Planted: money 3500 rep 45 wins 4, completed c01/c02/c03, press_archive 1 entry,
relationships judge_chief 30 / client_network 20, prosecutor_wins 3, judge_fair 5,
2 medals true, story_verdicts c01/c02/c03, office_prep_trust 5.
After one win smoke on c01 (training replay): money 3500→5915, rep 45→57, wins 4→5
(R30-era training-replay expectations); press_archive STILL 1, relationships
unchanged, prosecutor_wins STILL 3, judge_fair_rulings STILL 5, both medals STILL
true, story_verdicts STILL c01/c02/c03. office_prep_trust 5→0 is BY DESIGN
(_start_trial consumes it into office_prep_trust_applied, main.gd:6352-6356).

## Applied
Backup: ~/workspace/court-game-backup-1.4.30/ (cp ownership warnings harmless).
Applied with rsync -a --exclude '.godot' from the verify copy; real tree now
identical to the verified copy (except export_presets.cfg, which is mine).
Re-ran all 9 checks on the REAL tree: ALL PASS (same lines as above).
Version: 1.4.31, main.gd 9101 lines. Next versionCode: 35 (1.4.32).
