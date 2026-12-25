# VERIFICATION 1.4.4 — VERIFIED BY ME + APPLIED (Round 5: interactive evidence inspection screen)

Verified by ME (Muse), 2026-12-01. Tree: `~/workspace/court-game/` (version 1.4.4). 1.4.3 tree backed up at `~/workspace/court-game-backup-1.4.3/`.

## Source
- Zip: `~/workspace/browser_downloads/sess-721498676/browser-download-20261201T114415.308000152Z-1-mizan-al-adala-1.4.4.zip` (3,909,801 bytes), downloaded 2026-12-01 ~13:44 EET. 28 files inside `court-game/`. No explicit statement that Gemini ran Godot.

## Static checks (verify copy `~/workspace/court-game-1.4.4-verify/court-game/`)
- `diff -rq` vs real 1.4.3 tree: **only 6 items differ** — CHANGELOG.md, ROADMAP.md, project.godot, courtroom.gd, main.gd changed + new scripts/evidence_inspector.gd. All other files byte-identical (cases, models, fonts, icon, save/sound managers, crime_scene, human_character, office_scene, court_emblem, material_lib, test_smoke_characters).
- evidence_inspector.gd new, 495 lines; courtroom.gd 633→669 (+36), main.gd 2,507→2,573 (+66) — targeted deltas.
- project.godot: version 1.4.4, name «ميزان العدالة», config/icon res://icon.png, etc2 line present. icon.png SHA-256 **identical** to 1.4.3.
- **Zero randomness** in all scripts. **0 Label3D** in the whole tree. 50 case IDs c01–c50. Defense Momentum present (22 refs).

## DEFECTS FOUND BY ME (blocking), FIXED BY ME — same failure pattern as Round 1
1. **Parse error — game could not run at all.** main.gd line 1248 used `EvidenceInspectorScript.new()` but the file had NO `const EvidenceInspectorScript = preload(...)` and evidence_inspector.gd has no `class_name`. Godot: "Parse Error: Identifier EvidenceInspectorScript not declared in the current scope" + "Failed to load script res://scripts/main.gd". **Fix (1 line, in both verify copy and real tree)**: added `const EvidenceInspectorScript = preload("res://scripts/evidence_inspector.gd")` after line 14 in main.gd. After fix: --check-only clean, import exit 0.
2. **Touch smoke failed on the new inspector screen.** Button '1. فحص المسرح' (investigation hub, still visible UNDER the inspector) was flagged as blocked by the inspector's full-screen modal panel + one of its buttons. Root cause: the inspector is a full-screen modal (PRESET_FULL_RECT, MOUSE_FILTER_STOP) that opens ON TOP of the parent screen without hiding it; the old touch smoke assumed one screen at a time and flagged the intentionally-unreachable buttons underneath. The inspector's OWN 9 buttons were all fine. **Fix (smoke harness only, in main.gd)**: `_check_screen_touch(screen_name, root = null)` now takes an optional root; the evidence_inspector check scans only the inspector subtree. The modal behaviour itself is correct UX (standard dialog) and was left unchanged — hiding the parent on open would have required fixing the close handler for all 3 open paths (it only restores ev_hub / present_evidence), risking a stranded blank screen.

## Godot checks — ALL PASS on verify copy AND real tree, 0 script errors (after the 2 fixes)
- Import exit 0 (one non-blocking LOD warning, same as before).
- `--smoke-cases`: 50/50 OK, CH10=true, RANKS=true. `--smoke-systems` (v1.4.4): PASS (incl. inspector open/zoom/rotate/3-clause inspection). `--smoke-touch` (v1.4.4): PASS (menu 3, select 16, office 4, settings 4, title_card 2, inv_hub 4, evidence_inspector 9). `--smoke-characters` (v1.4.2): PASS. `--smoke-audio`: PASS.
- `--autostart --smoke` (win): 100 pts, 3 stars, fee 2100. Hard: 100 pts, fee 5600. Lose: 50 pts, 0 stars, fee 0. (Same values as 1.4.0–1.4.3.)
- Standalone `--script res://scripts/test_smoke_characters.gd`: all 6 models [SMOKE OK] (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22, hidden_weapons=verified); [CASE AUDIT OK] 50 cases.
- **Old-save test (1.4.3-shaped save: money 3500, rep 45, wins 4, c02/c03 won)**: PASS — loaded, 0 script errors, played c01 to a win (100 pts, 3 stars, fee 2100, rep 45→55, money 3500→4600, wins 4→5, completed c01+c02+c03). Old saves stay loadable.

## Round 5 content (verified present in code)
- **Interactive 3D evidence inspector** (scripts/evidence_inspector.gd, 495 lines): SubViewport 3D viewer with brass pedestal, drag rotate (touch + mouse), pinch/wheel zoom, buttons ≥72px (zoom +/−, rotate 45°, reset), 3 inspection clauses per evidence (source/custody, exact contents, testimony match revealing the contradiction or chain link).
- Unified exhibit mesh generator Courtroom.build_exhibit_mesh() shared by judge's bench and inspector. Inspector opens from the evidence hub, the trial evidence panel, and the objection-linking screen, with a "present this evidence now" button inside.
- Lesson for Gemini (sent in the Round 6 brief): the 2 fixes above must NOT be regressed — keep the preload line and the modal touch-check.

## Still open
- **Expert timer (fixed 30 s) still REMOVED** — needs Ahmad's ruling (restore or keep removed).
- APK 1.4.4 built after this note (see below). Round 6 (1.4.5: outfits/story) sent to Gemini after delivery.
