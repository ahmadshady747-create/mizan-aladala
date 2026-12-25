# VERIFICATION 1.4.0 — «ميزان العدالة» (Round 1 of the continuous loop)

Verified by ME (Muse) with Godot 4.3, 2026-12-01. Gemini did NOT run Godot (honestly stated in every reply — only Python static checks). All results below are from MY OWN runs.

## Source
- Final zip: `~/workspace/browser_downloads/sess-1175584064/browser-download-20261201T094256.048594076Z-0-mizan-al-adala-1.4.0.zip` (256,169 bytes, "mizan-al-adala-1.4.0.zip").
- Extracted to `~/workspace/court-game-1.4.0-verify/court-game/`, verified there, then applied to `~/workspace/court-game/` (1.3.0 backed up at `~/workspace/court-game-backup-1.3.0/`).
- Logs: `~/workspace/court-verify-logs/140_*.log` (verify copy) and `140_tree_*.log` (real tree).

## DEFECT FOUND BY ME (blocking) — fixed by me
- Gemini shipped `scripts/main.gd` with a GDScript **parse error**: in `_advance_dialogue()`, the `"testimony"` branch, the `press_btn != null` / `press_btn.visible = false` / `_start_cross()` lines had lost their indentation and broke the whole `match` block (error at line 1937: `Expected statement, found "Indent"`). The game could not run at all.
- Fix (mine, 3 lines, in both verify copy and real tree): re-indented those lines into the `else:` branch:
  ```
  else:
      objection_btn.visible = false
      if press_btn != null:
          press_btn.visible = false
      _start_cross()
  ```
- After the fix: import exit 0, 0 script errors. Reported to Gemini in the Round 2 brief as a lesson (re-read edited match/if hunks; Python checks do not catch GDScript indentation).

## Static checks (verify copy) — all PASS
- `project.godot`: `config/name="ميزان العدالة"`, `config/icon="res://icon.png"`, `textures/vram_compression/import_etc2_astc=true` present, `renderer/rendering_method="gl_compatibility"`.
- `icon.png`: real PNG 512×512 RGBA — golden scales + gavel on dark mahogany, double gold border (viewed by me). No Godot logo anywhere in UI or icon.
- 0 randomness calls (`randf/randi/rand_range/randomize` — none), 0 Label3D, 0 AI tells (no C01, no `id.to_upper()`, no dev language).
- Audio: `sound_manager.gd` present, 10 AudioStreamWAV refs, `sound_muted` wired in main.gd + save_manager default.
- Cases: 50 unique IDs c01–c50. Chapters confirmed by parsing: 5×10 (ch1: c01,c03,c05,c06,c08,c11,c31–c34; ch2: c02,c04,c07,c09,c10,c12,c35–c38; ch3: c13–c18,c39–c42; ch4: c19–c24,c43–c46; ch5: c25–c30,c47–c50). Finales (is_major) UNCHANGED: c11/c12/c18/c24/c30, placed last in each chapter's play order (cases.gd appends majors last). Unlock req_wins 0/5/10/16/22, ranks 0/5/12/20/30.
- New systems present: investigation objectives, 6 office Legal Aid tasks, Press (استيضاح), Court Transcript (محضر الجلسة), Legal Precedents (c11/c12/c18/c24/c30 → +2 starting credibility each, max +10).
- CHANGELOG.md + ROADMAP.md present (30-round plan, 4 phases).

## Godot smokes — verify copy, ALL PASS, 0 script errors each
- Import: exit 0 (after fix).
- `--smoke-cases`: 50/50 OK, CH10=true, RANKS=true.
- `--smoke-systems`: PASS (incl. precedents bonus, press & transcript, bribery, debt repayment).
- `--smoke-touch`: PASS — menu 3, select 16, office 4, settings 4, title_card 2, inv_hub 4 buttons.
- `--smoke-characters`: PASS.
- `--smoke-audio`: PASS.
- `--autostart --smoke`: PASS — win, 100 pts, 3 stars, fee 2100, rep 40.
- `--smoke-hard`: PASS — win, 100 pts, 3 stars, fee 5600, rep 52.
- `--smoke-lose`: PASS — lose, 50 pts, 0 stars, fee 0, rep 47.

## Godot smokes — REAL TREE, ALL PASS, 0 script errors each
- Import: exit 0.
- Old-save test (planted 1.3.0-shaped save: money 3500, rep 45, wins 4, c02/c03 completed, no sound_muted/precedents): PASS — loaded fine, played c01 to a win (100 pts, 3 stars, fee 2100, rep 45→55). Old saves stay loadable.
- `--smoke-cases`: 50/50 OK. `--smoke-systems`: PASS. `--smoke-touch`: PASS (same counts). `--smoke-characters`: PASS. `--smoke-audio`: PASS.
- `--smoke-hard`: PASS — win, 100 pts, 3 stars, fee 5600. `--smoke-lose`: PASS — lose, 50 pts, 0 stars, fee 0.
- (rep values on tree runs differ from verify-copy runs because the planted old save evolved through the runs — expected, not a defect.)

## Changes vs the design law — needs Ahmad's ruling
- **Expert timer REMOVED by Gemini** (was fixed 30 s per the design law). It applied my 1.4.0 brief's "no timers anywhere" globally. Question for Ahmad: restore the 30 s expert timer, or keep it removed?

## Notes for Round 2
- The 6 small CC0 .glb models (Lis/Matt/Sam/Shaun/Casual_Female/cyberpunk Character) were verified to import cleanly into Godot 4.3 (imported .scn files present, no errors) — integration in Round 2 is feasible. They were moved OUT of the game tree to `~/workspace/court-game-models/` so the 1.4.0 APK does not ship 47 MB of unused models. The 35 MB human_male_quaternius.glb stays out (too big as-is).
- The "10th case of each chapter is the major" claim in Gemini's reply is true only in PLAY ORDER (majors appended last), not by ID — verified in cases.gd.
