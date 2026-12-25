# VERIFICATION — Round 29 (1.4.28) — Logic board (لوحة المنطق) — deterministic timeline assembly

**Delivered:** 2026-12-02 ~01:34 EET, browser task 661c20d9 (Neon, task mode). Zip `court-game-1.4.28.zip`, 4,008,926 B, 45 entries, testzip OK. Gemini said the Drive-attached 1.4.27-tree file "did not reach the upload folder" and built on its own 1.4.27 copy — same caveat as R16–R28; the diff below proves the round valid anyway. Gemini honestly stated it did NOT run Godot (static check only). It also claimed it checked all 214 functions' argument counts with 0 conflicts — plausible, and my own check below confirms 0 three-arg `_adjust_relationship` calls.

## Claims — functionality REAL, prose identifiers WRONG (R24 pattern again)

Gemini's prose listed 13 identifiers that return **0 grep hits** and do not exist: `logic_cards`, `correct_logic_sequence`, `_logic_card_up`, `_logic_card_down`, `_submit_logic_sequence`, `_close_logic_board`, `_load_logic_board`, `_refresh_logic_board`, `_logic_board_record`, `_logic_board_effects`, `logic_board_button`, `_closing_bonus_logic`, `_on_open_logic_board_button`. **The system itself is real, implemented inline under different names** (verified by reading the code, not by trusting the prose):

- **Board construction** (`_build_logic_board_cards`, main.gd:4562): builds 5 fixed cards from the case's own data — background/client/charge, first witness statement, preliminary evidence, decisive contradicting evidence, conclusion/reveal — with the correct sequence fixed as step_1..step_5 and the display order shuffled by the fixed constant `LOGIC_BOARD_DISPLAY_ORDER := [2, 0, 4, 1, 3]` (deterministic, no randomness).
- **Effect constants — exact values as claimed** (main.gd:1126–1131): `LOGIC_BOARD_OK_CRED := 8`, `OK_MOM := 10.0`, `OK_JURY := 6`, `OK_CLOSING_CRED := 3`, `OK_CLOSING_JURY := 4`, `BAD_CRED := -6`.
- **Submission** (`_submit_logic_board`, main.gd:4634): compares the player's selected order against the card order; correct → +8 credibility / +10% momentum / +6 jury lean + closing bonus flagged, with the correct explanation shown; wrong → −6 credibility with the correct order explained. Result recorded in `transcript_entries` as «[لوحة المنطق — تسلسل صحيح: ...]» — inline, not via a separate `_logic_board_record` function.
- **Openers**: `inv_hub_logic_btn` (78px, from the investigation hub) and `dlg_logic_btn` (72px, from the trial bar) both connect to `_open_logic_board_panel`.
- **Smoke section 29** (main.gd:2966) asserts correct/wrong order, the effects, the transcript entry and the closing bonus.
- **Diff vs real 1.4.27 tree: only 4 files differ** — `main.gd` 8416→8631 (+215), `project.godot`, `CHANGELOG.md`, `ROADMAP.md`. `courtroom.gd` byte-identical. (Gemini's "38 files unchanged" is wrong arithmetic — 45−4=41; trivial count slip.)

## Static checks (verify copy)
- Icon SHA-256 identical. Version 1.4.28, name «ميزان العدالة». 0 randomness, 0 Label3D. 50 case IDs. All 6 GLBs byte-identical.
- **All 6 must-not-regress fixes present:** EvidenceInspectorScript preload (main.gd:15), `chapter_tabs_box: HFlowContainer` (1453), `_check_screen_touch(screen_name, root = ui_root)` (1695), credibility-reset rule now 18×, 40-task assertion (2401), **and the 6th rule WORKED: 0 three-argument `_adjust_relationship` calls** — Gemini fixed its own R28 mistake in its copy, and the line matches my R28 fix exactly (`_adjust_relationship("client_network", rel_d)`, main.gd:6510).
- R27 client-lie system preserved with identical counts (CLIENT_LIES 10, panel 19, confront 4). R28 press system preserved (PRESS_HEADLINES 8, headline screen 16, archive 7, _record_press_headline 3). R24–R26 systems preserved (COL_GOLD 74→76 — expected).

## Godot checks — ALL PASS on verify copy AND real tree, CLEAN FIRST TRY
- `--import` exit 0, 0 script errors. `--check-only` on all 15 scripts: 0 errors each.
- Cases 50/50 OK. Systems PASS (v1.4.28, incl. section 29). Touch PASS (portrait + landscape, incl. logic board). Characters PASS. Audio PASS.
- Win 100/3 stars/fee 2415 rep 63. Hard 100/fee 5600. Lose 50/0 stars/fee 0. 0 script errors.
- Standalone GLB smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00; anims 20/20/20/20/17/22).
- Old-save test PASS: rep 45→63, money 3500→4915, wins 4→5, completed c01+c02+c03 preserved.

## Application
- Previous tree backed up at `~/workspace/court-game-backup-1.4.27/`. Applied with `rsync -a --exclude '.godot'` (no --delete). All 9 checks re-run PASS on the real tree.
- **Note:** R28's parse error was a one-round break; R29 is clean first try. The prose-drift pattern (R13 recycled list, R18 wrong names, R19 invented additions, R24 imaginary files, R29 invented identifiers) continues — the diff + grep verification is what protects the loop; keep it.
