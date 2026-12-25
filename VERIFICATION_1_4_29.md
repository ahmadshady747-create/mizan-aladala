# VERIFICATION — Round 30 (1.4.29) — «القصة تتذكر: الحكم نهائي» — permanent canonical verdicts

**Delivered:** 2026-12-02 ~02:02 EET, browser task 57d5d6a4 (Neon, task mode). Zip `court-game-1.4.29.zip`, 4,012,943 B, 45 entries, testzip OK. Gemini said the Drive-attached 1.4.28-tree file "did not reach the upload folder" and built on its own 1.4.28 copy — same caveat as R16–R29; the diff below proves the round valid anyway. Gemini honestly stated it did NOT run Godot (static check only). It claimed 219 functions with 0 argument-count conflicts — my own check confirms 0 three-arg `_adjust_relationship` calls.

## Claims — mostly REAL; two prose identifiers do not exist (R24/R29 pattern)

- **Permanent story verdicts** (`story_verdicts` 19, `_is_case_already_judged` 3, `_migrate_story_verdicts` 4): first verdict per case recorded once with ending id/title, won/lost, score, stars, role and date — never replaced. Old saves migrated from `completed` entries (verified live in the old-save test below).
- **Training replay** (`is_training_replay` 8+ refs): replaying a judged case is labeled «تدريب» explicitly (title prefix `[تدريب]`, header tag «تدريب — حكم القصة مسجَّل نهائياً»); best result still counts for chapter unlocking/stars (verified in smoke section 30).
- **Verdict record screen** (`verdict_record_screen` 7, `verdict_record_list` 7, `office_verdict_record_btn` 6, `_show_verdict_record` 4): all 50 cases with their first canonical verdict (or «بلا حكم بعد»), one tap from the office, touch-checked.
- **Warning before the verdict** (real name `_verdict_finality_warning_text`, main.gd:6756 — NOT the claimed `_show_verdict_warning`, which does not exist): «⚠ تنبيه: هذا الحكم سيُسجَّل نهائياً في قصتك ولا يُمحى بالإعادة — النهاية المتوقعة الآن: ...» (training variant returns the training text instead).
- **Story consequences** (`STORY_CONSEQUENCES` 4, `active_story_consequence` 6, real lookup `_active_story_consequence`, main.gd:6740 — NOT the claimed `_get_story_consequence`, which does not exist): fixed table, witness_refused + intro/witness notes, wired into case intro and the witness-talk screen.
- **Smoke section 30** (main.gd:3034) asserts the record, training not changing it, no press from training, the record screen, the consequences and the migration.
- **Diff vs real 1.4.28 tree: only 4 files differ** — `main.gd` 8631→8868 (+237), `project.godot`, `CHANGELOG.md`, `ROADMAP.md`. `courtroom.gd` byte-identical. (Gemini's "38 files unchanged" is wrong arithmetic — 45−4=41; trivial count slip.)

## DEFECT FOUND + FIXED BY ME — the story-consequence table used wrong case IDs (real logic bug, not just prose)

**The systems smoke FAILED on first run:** `SMOKE SYS FAIL: STORY_CONSEQUENCES did not trigger witness_refused on c11 after c01 loss`. Diagnosis (proven by running Godot itself): Gemini assumed case IDs map to chapters in order (c11 = chapter 2's first case, c21 = chapter 3's, c31 = chapter 4's). **The real chapter map, printed by Godot from `CasesScript.all()`, is scrambled relative to IDs:** ch1 = c01,c05,c06,c08,c03,c31,c32,c33,c34,c11 | ch2 = c02,c07,c04,c09,c10,c35,c36,c37,c38,c12 | ch3 = c13–c18,c39–c42 | ch4 = c19–c24,c43–c46 | ch5 = c25–c30,c47–c50. So c11 is chapter 1 (same as its source c01), c31 is chapter 1 while its "source" c21 is chapter 4 (backwards), and the smoke's `cases[10]` is c02, not c11 — the lookup correctly returned nothing. **My fix (2 parts, in the verify copy):** (1) re-keyed the table to the real chain — `c02←c01`, `c13←c02`, `c19←c13`, `c25←c19` (first case of each next chapter ← a fixed case of the previous chapter), with the intro/witness notes' IDs corrected to match; (2) fixed the smoke to look the target case up **by ID** (`c02`) instead of by index (`cases[10]`). After the fix, check-only 0 errors and the systems smoke PASSES. **New protected rule for every brief from R31 on (7th): never assume case IDs map to chapters in order — the chapter field is authoritative; any table or test that maps cases to chapters must look cases up by ID and verify the chapter from the data.**

## Static checks (verify copy)
- Icon SHA-256 identical. Version 1.4.29, name «ميزان العدالة». 0 randomness, 0 Label3D. 50 case IDs. All 6 GLBs byte-identical.
- **All 6 must-not-regress fixes present:** EvidenceInspectorScript preload (main.gd:15), `chapter_tabs_box: HFlowContainer` (1491), `_check_screen_touch(screen_name, root = ui_root)` (1734), credibility-reset rule 18×, 40-task assertion (2443), 0 three-arg `_adjust_relationship` calls.
- R27–R29 systems preserved with identical counts (CLIENT_LIES 10, panel 19; PRESS_HEADLINES 8, headline screen 16, archive 7; logic_board_panel 17, _build_logic_board_cards 4, LOGIC_BOARD_OK_CRED 6). R24–R26 systems preserved.

## Godot checks — ALL PASS on verify copy AND real tree (after my fix)
- `--import` exit 0, 0 script errors. `--check-only` on all 15 scripts: 0 errors each.
- Cases 50/50 OK. Systems PASS (v1.4.29, incl. section 30). Touch PASS (portrait + landscape, incl. verdict record screen). Characters PASS. Audio PASS.
- Win 100/3 stars/fee 2415. Hard 100/fee 5600. Lose 50/0 stars/fee 0. 0 script errors.
- Standalone GLB smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00; anims 20/20/20/20/17/22).
- **Old-save test — TWO runs, both PASS, and the difference is the proof the system works:**
  - Planted save with c01/c02/c03 already completed → migration builds `story_verdicts` for all three (full_acquittal, won=true, date «سجل مرحّل»); the win smoke on c01 runs as a **training replay**: money 3500→5915 (no 1000 weekly deduction — `_show_verdict` advances the week only on a first verdict, main.gd:8767), rep 45→57 (no +6 press headline — press records only from first verdicts).
  - Planted save with NO completed cases → c01 is unjudged, first-verdict path: money 3500→4915 (week −1000 applied), rep 45→63 (+6 headline), `story_verdicts` = [c01], `press_archive` = 1 entry.
  - So the new expected old-save numbers depend on whether the played case was already judged — recorded here for future rounds.

## Application
- Previous tree backed up at `~/workspace/court-game-backup-1.4.28/`. Applied with `rsync -a --exclude '.godot'` (no --delete). All 9 checks re-run PASS on the real tree.
