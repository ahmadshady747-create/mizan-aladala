# VERIFICATION 1.4.3 — VERIFIED BY ME + APPLIED (Round 4: crime scene per chapter)

Verified by ME (Muse), 2026-12-01. Tree: `~/workspace/court-game/` (version 1.4.3). 1.4.2 tree backed up at `~/workspace/court-game-backup-1.4.2/`.

## Source
- Zip: `~/workspace/browser_downloads/sess-721498676/browser-download-20261201T113525.796655798Z-0-mizan-al-adala-1.4.3.zip` (3,902,648 bytes), downloaded 2026-12-01 ~13:35 EET. 27 files inside `court-game/`. No explicit statement that Gemini ran Godot.

## Static checks (verify copy `~/workspace/court-game-1.4.3-verify/court-game/`)
- `diff -rq` vs real 1.4.2 tree: **only 5 files differ** — CHANGELOG.md, ROADMAP.md, project.godot, crime_scene.gd, main.gd. All other files byte-identical (cases, models, fonts, icon, save/sound managers, courtroom, human_character, office_scene, court_emblem, material_lib, test_smoke_characters).
- crime_scene.gd 173→655 lines (+482), main.gd 2,473→2,507 (+34) — targeted deltas. main.gd diff: +1 signal connect, extended systems smoke (chapter scene checks), setup_scene now takes hotspots, theme name + atmosphere desc in labels, visual detail in clue label, paper sound on hotspot inspect.
- project.godot: version 1.4.3, name «ميزان العدالة», config/icon res://icon.png, etc2 line present. icon.png SHA-256 **identical** to 1.4.2.
- **Zero randomness** in all scripts. **0 Label3D** in the whole tree. 50 case IDs c01–c50. Defense Momentum present (22 refs).
- **Gemini's claimed "automatic backup alert" in main.gd does NOT exist** — grep for backup/نسخة احتياطية/unpack/فك ضغط found nothing. The claim was false; no suspicious code was added. Noted, not a defect.

## Godot checks — ALL PASS on verify copy AND real tree, 0 script errors
- Import exit 0 (one non-blocking LOD warning, same as before).
- `--smoke-cases`: 50/50 OK, CH10=true, RANKS=true. `--smoke-systems` (v1.4.3, extended): PASS — validates all 5 chapter scenes (distinct themes, 3 spots each, props ≥8, lights ≥2, spot inspection). `--smoke-touch`: PASS (menu 3, select 16, office 4, settings 4, title_card 2, inv_hub 4). `--smoke-characters` (v1.4.2): PASS. `--smoke-audio`: PASS.
- `--autostart --smoke` (win): 100 pts, 3 stars, fee 2100. Hard: 100 pts, fee 5600. Lose: 50 pts, 0 stars, fee 0. (Same values as 1.4.0–1.4.2.)
- Standalone `--script res://scripts/test_smoke_characters.gd`: all 6 models [SMOKE OK] (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22, hidden_weapons=verified); [CASE AUDIT OK] 50 cases.
- **Old-save test (1.4.2-shaped save: money 3500, rep 45, wins 4, c02/c03 won)**: PASS — loaded, 0 script errors, played c01 to a win (100 pts, 3 stars, fee 2100, rep 45→55, money 3500→4600, wins 4→5, completed c01+c02+c03). Old saves stay loadable.

## Round 4 content (verified present in code)
- **5 distinct 3D crime scenes**, one per chapter (CHAPTER_INFO with theme + atmosphere desc; setup_scene(chapter_id, hotspot_data)): ch1 thefts — closed shop + display safe; ch2 forgery/fraud — contracts & accounting office; ch3 violence — wet night alley + iron bridge; ch4 major cases — server tower + smart shipping gate; ch5 impossible cases — ancient palace hall + mysterious lab.
- Per-chapter + per-hotspot camera angles (overview -1, spots 0/1/2), direct tap on glowing 3D markers (spot_clicked), big inspection buttons; markers/ring turn green after inspection; all 50 cases linked to their chapter's scene; 3 investigation objectives + investigation_evidence preserved.

## Still open
- **Expert timer (fixed 30 s) still REMOVED** — needs Ahmad's ruling (restore or keep removed).
- APK 1.4.3 built after this note (see below). Round 5 (1.4.4: interactive evidence inspection screen) sent to Gemini after delivery.
