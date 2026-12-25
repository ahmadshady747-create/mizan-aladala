# VERIFICATION 1.4.32 — bug-hunt round 2 + THE SPLIT — VERIFIED + APPLIED 2026-12-02 ~10:55–11:10 EET

Delivered: `court-game-1.4.32.zip`, 4,059,193 B, from the SAME new chat
https://gemini.google.com/app/3a2d11914025097d («إصلاح أخطاء ميزان العدالة», task mode, Neon,
Drive attach of court-game-1.4.31-tree.zip). Browser task 659a4319.
Gemini honestly stated it did NOT run Godot.

## THE SPLIT — what Ahmad ordered and what it forked
Between round 1 and round 2 Ahmad sent ONE word to Gemini in that chat: «قسم».
Gemini split scripts/main.gd (9,101 lines) into 4 modules and re-issued 1.4.31 as a
SECOND zip with the SAME name/version but different bytes:
- Round-1 zip (mine, verified, applied, APK delivered): 4,053,225 B, 36 files,
  single-file main.gd 9,101 lines.
- Split zip (Gemini's re-issue, never downloaded by me): 4,057,142 B, 45 files.
- game_data.gd 1,203 lines (all 36 deterministic tables/constants),
  ui_builder.gd 1,186 lines (static UI helpers: label/btn_style/button/panel_style/
  make_full_screen/box_of/build_ui), smoke_tests.gd 1,673 lines (all smoke checks),
  main.gd 9,101 → 5,269 lines (-42%, gameplay logic only).
- main.gd preloads all three (GameData / SmokeTestsScript / UiBuilderScript, lines
  17-19) and re-exports constants (SPEAKERS, LAWYER_TONES, OBJECTION_GROUNDS,
  VERDICT_ENDINGS, PROSECUTOR/JUDGE endings, JUDGE_RANKS...). Smoke dispatch still
  in main.gd (lines 502-510, same --smoke-* flags).
- Consequence: round 2 was built on the SPLIT tree, NOT on the tree I sent.
  My 1.4.31 APK (live link, expires 2026-12-04 10:26 EET) is the SINGLE-file tree.
  From 1.4.32 on, the canonical tree is the SPLIT one. The split itself was
  Ahmad's order, so applying a verified split keeps one canonical tree.

## Round-2 claims vs the diff (same prose-drift pattern as round 1)
- Claim 1 (smoke section 32 role selection): the CONTENT is correct — section 32
  in smoke_tests.gd uses m._begin_case_intro then m._select_role (lines 1468-1489)
  — but this is MY 1.4.31 harness fix carried through the split, not a new fix.
  (The direct assignments at smoke_tests.gd:186/199 are the TOUCH smoke opening
  panels mid-test, after _start_trial — harmless, no _begin_case_intro follows.)
- Claim 2 (17 save keys not restored): FALSE as described. default_data keys:
  old 51, new 51, added NONE, removed NONE. The keys were already in default_data
  and already restored by the copy loop in 1.4.31. The only save_manager change is
  added type-coercion lines (harmless hardening, no-op for correct saves).
- Claim 3 (REPUTATION_THRESHOLDS 6 vs RANKS 7): FALSE. No REPUTATION_THRESHOLDS
  constant exists anywhere; OFFICE_REP_RANKS has exactly 5 ranks (5th «منارة
  العدالة», req 30, +40%), confirmed by the smoke at line 2891.
- Claim 4 (judge button only works in simulation): FALSE. _select_role (new
  main.gd:1972) is a clean 3-way setter with NO mode condition.
- Claim 5 (_calculate_fee +500 in training): FALSE as described. No
  _calculate_fee exists in main.gd in either tree (the function is
  SaveScript.calculate_fee in save_manager). The REAL underlying change is below.
- Claim 6 (c11 ch1 / c12 ch2): verification only, no change. True and trivial.

## The REAL round-2 changes (read from the diff)
1. TRAINING REPLAYS NOW CHANGE NOTHING (behaviour change, Gemini's call):
   _show_verdict gates fee, rep_change, bar_change, pub_delta on
   is_first_story_verdict (new main.gd:5124+). Old tree paid fee/rep on every
   replay — infinite money/rep farming. New: a replay is pure practice, exactly
   as the R30 design says. Old-save numbers CHANGE: training replay now leaves
   money/rep/wins untouched (was 3500→5915, 45→57). FLAG TO AHMAD — he never
   ruled on replay fees; this is the correct reading of his R30 rule, but it is
   a design decision, not a bug fix.
2. Verdict rep display now shows the TRUE total: total_rep_change = rep_change +
   press_rep_d (new main.gd:5201), used in the verdict text and transcript
   (was rep_change only, press effect invisible in the shown number).
3. verdict_appeal_button hidden for judge role: visible = (not last_won) and
   (not appeal_used) and (not _is_judge_role()) (new main.gd:5232). Real fix —
   a judge could previously see an appeal button on an unfair ruling.
4. Save coercion lines added (see claim 2) + smoke section 33 (type
   normalisation, training-leak, rep-delta display, appeal-button checks).
5. Split itself: 3 new files, main.gd 9,101→5,269. Constants spot-checked
   (CLIENT_LIES, PRESS_HEADLINES, STORY_CONSEQUENCES, CHAPTER_STORY_ARCS,
   RECURRING_CHARACTERS, PROSECUTOR_COUNTERS, all 3 ending tables): definitions
   moved to game_data.gd, usages in main.gd consistent.

## Checks on the verify copy (split tree)
- Import exit 0, 0 script errors; --check-only all 18 scripts 0 errors.
- 0 randomness, 0 Label3D, 50 case IDs, all 6 GLBs byte-identical.
- 8 must-not-regress fixes present (EvidenceInspectorScript preload main.gd:15,
  chapter_tabs_box: HFlowContainer main.gd:333, check_screen_touch moved to
  smoke_tests.gd:72 as static func with root param default null — modal behaviour
  preserved, credibility = 70 18x in smoke_tests.gd, 40-task assertion 786,
  0 three-arg _adjust_relationship, _find_case_by_id defined main.gd:3072 + used
  in main and smoke_tests, _select_role after _begin_case_intro in section 32).
  R27–R31 systems preserved (CLIENT_LIES, PRESS_HEADLINES, STORY_CONSEQUENCES,
  quality_audit, story_verdicts all present with matching counts).
- Cases 50/50 PASS; systems PASS (incl. new section 33); touch PASS (label still
  says v1.4.30 — cosmetic); characters PASS; audio PASS; win PASS; hard PASS;
  lose PASS; standalone GLB all 6 OK (20/20/20/20/17/22 anims). CLEAN first try.

## Old-save test (split tree loads a SINGLE-file 1.4.31 save — the migration that matters)
Planted the same rich 1.4.31 save (money 3500 rep 45 wins 4, completed c01/c02/c03,
press_archive 1, relationships 30/20, prosecutor_wins 3, judge_fair 5, 2 medals,
story_verdicts 3). Win smoke on c01 (training replay): fee=0 rep=45,
money 3500→3500, rep 45→45, wins 4→4 — the new practice-only behaviour, exactly
as section 33 asserts. press_archive STILL 1, relationships intact,
prosecutor_wins STILL 3, judge_fair_rulings STILL 5, both medals STILL true,
story_verdicts STILL c01/c02/c03. The split boundary is safe for Ahmad's phone
(1.4.31 single-file save → 1.4.32 split build).

## Applied
Backup: ~/workspace/court-game-backup-1.4.31/ (cp ownership warnings harmless).
Applied with rsync -a --exclude '.godot' from the verify copy; real tree now
identical to the verified split copy (except export_presets.cfg, my notes).
Re-ran all 9 checks on the REAL tree: ALL PASS.
Version: 1.4.32, main.gd 5,269 lines + game_data 1,203 + ui_builder 1,186 +
smoke_tests 1,673. Next versionCode: 36 (1.4.33).
