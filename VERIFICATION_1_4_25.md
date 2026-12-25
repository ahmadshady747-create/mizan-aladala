# VERIFICATION — Round 26 (1.4.25) — Legal Aid expansion part 2: tasks 30→40 + 5th office rank

**Delivered:** 2026-12-02 ~00:48 EET, browser task 8934b2ac (Neon, task mode). Zip `court-game-1.4.25.zip`, 3,996,102 B, 45 entries, testzip OK. Gemini said the Drive-attached 1.4.24-tree file "did not reach the upload folder" and built on its own 1.4.24 copy — same caveat as R16–R25; the diff below proves the round valid anyway. Gemini honestly stated it did NOT run Godot (static check only).

## Claims — ALL VERIFIED PRESENT with real identifiers

- **10 new Legal Aid tasks t31–t40** (`LEGAL_AID_SOCIAL_TASKS`, 4 refs; each id exactly once): eviction consultation (t31), small business partnership contract (t32), alimony execution follow-up (t33), will documentation (t34), inheritance mediation (t35), unfair employment contract review (t36), wrongful termination help (t37), administrative complaint (t38), accident compensation consultation (t39), community lecture on tenants'/workers' rights (t40). Wired into `_all_legal_aid_tasks` (10 refs).
- **5th office rep rank «منارة العدالة»** (`OFFICE_REP_RANKS`, 6 refs): `{"name": "منارة العدالة", "req_tasks": 30, "fee_bonus_mult": 0.40, "rel_bonus": 8}` — +40% fees, +8 client-network relation at 30 completed tasks, linked to `_office_achievement_record` (8) and `golden_office_rep_medal` (9). `_office_rep_next_rank_text` (2).
- **Smoke section 26** (main.gd:2608) asserts 40 tasks with unique IDs + the 5th rank at 30 tasks. ROADMAP.md distributes the 4 approved brainstorm ideas to rounds 27–30: R27 client lies, R28 press headlines, R29 logic board, R30 losing consequences (not implemented here).
- **Diff vs real 1.4.24 tree: only 4 files differ** — `main.gd` 7602→7754 (+152), `project.godot`, `CHANGELOG.md`, `ROADMAP.md`. `courtroom.gd` byte-identical. (Gemini's "38 files unchanged" is wrong arithmetic — 45−4=41; trivial count slip, no missing files.)

## DEFECT FOUND + FIXED BY ME — stale smoke expectation (harness bug, NOT game logic)

The first systems-smoke run FAILED: `SMOKE SYS FAIL: expected 30 legal aid tasks, got 40`. Cause: Gemini added the new section 26 (correctly asserting 40) but **forgot to update the older R23 assertion** at main.gd:2178 (`if all_tasks.size() != 30`). The game itself was correct (40 tasks, all present). **Fix (mine, 2 lines in the smoke harness only):** line 2178 `!= 30` → `!= 40`, message "expected 30" → "expected 40". After the fix: `SMOKE SYSTEMS v1.4.25: PASS`. Same pattern as R8's credibility-cap harness fix. **New must-not-regress rule: when a round changes a total (tasks, cases, ranks), every older smoke assertion of that total must be updated in the same round — add this to every future brief.**

## Static checks (verify copy)
- Icon SHA-256 identical (3de3cc31…). Version 1.4.25, name «ميزان العدالة». 0 randomness, 0 Label3D. 50 case IDs. All 6 GLBs byte-identical.
- Must-not-regress fixes present: EvidenceInspectorScript preload (main.gd:15), `chapter_tabs_box: HFlowContainer` (1246), `_check_screen_touch(screen_name, root = ui_root)` (1488), credibility-reset rule 13×.
- R24/R25 systems preserved: office objects (case_files/tasks_board/relationships_board/medals_shelf/desk_phone), COL_* palette, transition_overlay/_play_cinematic_fade, minimal HUD, menu_backdrop, lit exhibits (exhibit_spot 15, exhibit_rim_light 13), objection moment (objection_world_banner 22, _trigger_world_objection_moment 4), verdict ceremony (9/8 refs).
- Prior rounds preserved: all counts match 1.4.24 (OFFICE_REP_RANKS 5→6 refs from the new rank — expected; everything else identical).

## Godot checks — ALL PASS on verify copy AND real tree (after the 1-line harness fix)
- `--import` exit 0, 0 script errors. `--check-only` on all 15 scripts: 0 errors each.
- Cases 50/50 OK. Systems PASS (v1.4.25, incl. sections 24–26). Touch PASS (portrait + landscape). Characters PASS. Audio PASS.
- Win 100/3 stars/fee 2415 rep 57. Hard 100/fee 5600. Lose 50/0 stars/fee 0. 0 script errors.
- Standalone GLB smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00; anims 20/20/20/20/17/22).
- Old-save test PASS: rep 45→57, money 3500→4915, wins 4→5, completed c01+c02+c03 preserved.

## Application
- Previous tree backed up at `~/workspace/court-game-backup-1.4.24/`. Applied with `rsync -a --exclude '.godot'` (no --delete; the fix rides along in the applied main.gd). All 9 checks re-run PASS on the real tree.
- **Nineteenth consecutive clean round** (R8–R26; R8 and R26 each needed one small harness fix by me, R9–R25 needed nothing). No parse errors in any task-mode round.
