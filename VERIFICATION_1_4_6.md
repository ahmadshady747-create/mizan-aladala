# VERIFICATION 1.4.6 — VERIFIED BY ME + APPLIED (Round 7: phone UI portrait/landscape + touch + fonts)

Verified by ME (Muse), 2026-12-01. Tree: `~/workspace/court-game/` (version 1.4.6). 1.4.5 tree backed up at `~/workspace/court-game-backup-1.4.5/`.

## Source
- Zip: `~/workspace/browser_downloads/sess-721498676/browser-download-20261201T122216.605043601Z-3-mizan-al-adala-1.4.6.zip` (3,916,170 bytes), downloaded 2026-12-01 ~14:22 EET. 28 files inside `court-game/`. No explicit statement that Gemini ran Godot.

## Static checks (verify copy `~/workspace/court-game-1.4.6-verify/court-game/`)
- `diff -rq` vs real 1.4.5 tree: **only 8 files differ** — CHANGELOG.md, ROADMAP.md, project.godot, courtroom.gd, crime_scene.gd, evidence_inspector.gd, main.gd, office_scene.gd. All other files byte-identical (cases, models, fonts, icon, save/sound managers, human_character, court_emblem, material_lib, test_smoke_characters).
- main.gd 2,588→2,718 (+130), evidence_inspector.gd 495→517 (+22), courtroom.gd 734→739 (+5), crime_scene.gd 655→660 (+5), office_scene.gd 157→162 (+5) — targeted deltas.
- project.godot: version 1.4.6, name «ميزان العدالة», config/icon res://icon.png, etc2 line present; `window/handheld/orientation="sensor"` added (accepted silently on import, no warning). icon.png SHA-256 **identical** to 1.4.5.
- **Zero randomness** in all scripts. **0 Label3D** in the whole tree. 50 case IDs c01–c50. Defense Momentum present (22 refs).
- **Round 5 fixes KEPT (verified, not regressed)**: preload line at main.gd:15; `_check_screen_touch(screen_name, root: Node = ui_root)` with the inspector-only call `_check_screen_touch(tag + "_evidence_inspector", evidence_inspector)` (tag prefix added by the new orientation loop).

## DEFECT FOUND BY ME (blocking), FIXED BY ME — third parse error in the loop (Rounds 1, 5, 7)
- **Parse error — game could not run at all.** Gemini converted the chapter-tabs row to HFlowContainer but left the member declaration typed as HBoxContainer. Godot: "Value of type HFlowContainer cannot be assigned to a variable of type HBoxContainer" + "Cannot assign a value of type FlowContainer.AlignmentMode as BoxContainer.AlignmentMode" (main.gd:1023–1024). **Fix (1 line, in both verify copy and real tree)**: changed main.gd:141 `var chapter_tabs_box: HBoxContainer` → `var chapter_tabs_box: HFlowContainer`. All other uses (get_children, add_child) are type-generic. After fix: --check-only clean, import exit 0. Other changed scripts (evidence_inspector, courtroom, crime_scene, office_scene) parsed clean before the fix.

## Godot checks — ALL PASS on verify copy AND real tree, 0 script errors (after the fix)
- Import exit 0 (one non-blocking LOD warning, same as before).
- `--smoke-cases`: 50/50 OK, CH10=true, RANKS=true. `--smoke-systems` (v1.4.4): PASS. `--smoke-touch` (v1.4.6, PORTRAIT + LANDSCAPE): PASS — 19 screen checks: landscape menu 3, select 16, office 4, settings 4, title_card 2, inv_hub 4, investigate 4, trial_dialogue 3, evidence_inspector 9; same 9 screens in portrait; restore_landscape_menu 3. `--smoke-characters` (v1.4.5): PASS. `--smoke-audio`: PASS.
- `--autostart --smoke` (win): 100 pts, 3 stars, fee 2100. Hard: 100 pts, fee 5600. Lose: 50 pts, 0 stars, fee 0. (Same values as 1.4.0–1.4.5.)
- Standalone `--script res://scripts/test_smoke_characters.gd`: all 6 models [SMOKE OK] (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22, hidden_weapons=verified); [CASE AUDIT OK] 50 cases.
- **Old-save test (1.4.5-shaped save: money 3500, rep 45, wins 4, c02/c03 won)**: PASS — loaded, 0 script errors, played c01 to a win (100 pts, 3 stars, fee 2100, rep 45→55, money 3500→4600, wins 4→5, completed c01+c02+c03). Old saves stay loadable.

## Round 7 content (verified present in code)
- **Responsive layout**: orientation sensor in project.godot; `size_changed` → `_apply_responsive_layout()`; top_bar + button rows (chapter tabs, difficulty, pleading styles, crime-scene hotspots, dialogue buttons, inspector zoom/clause buttons) converted to HFlowContainer (one row landscape, wraps to two in portrait); dialogue/investigate/choices panels + trial HUD sized in portrait to leave the 3D scene open; `set_portrait_mode` on courtroom/crime_scene/office_scene cameras (wider vertical FOV in portrait).
- **Touch + fonts**: all buttons ≥72×72 in both orientations; NotoSansArabic pinned on labels/buttons, AUTOWRAP_WORD_SMART, clip_text=false, gold/cream on dark wood contrast.

## Still open
- **Expert timer (fixed 30 s) still REMOVED** — needs Ahmad's ruling (restore or keep removed).
- APK 1.4.6 built after this note (see below). Round 8 (1.4.7: deepening interactive courtroom dialogue, Gemini's own proposal) sent to Gemini after delivery.
- Pattern note: 3 of 7 rounds shipped with a parse error that stopped the game entirely (R1 indentation, R5 missing preload, R7 wrong container type). All were caught by my --check-only step before any smoke ran. Gemini still does not run Godot itself.
