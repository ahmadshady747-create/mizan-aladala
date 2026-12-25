# VERIFICATION — Round 27 (1.4.26) — Client lies (كذبة الموكّل) — deterministic lie system

**Delivered:** 2026-12-02 ~01:10 EET, browser task 53a70dab (Neon, task mode). Zip `court-game-1.4.26.zip`, 4,001,295 B, 45 entries, testzip OK. Gemini said the Drive-attached 1.4.25-tree file "did not reach the upload folder" and built on its own 1.4.25 copy — same caveat as R16–R26; the diff below proves the round valid anyway. Gemini honestly stated it did NOT run Godot (static check only). A "take a short break" notice appeared during the wait and was dismissed by the browser worker with no effect.

## Claims — ALL VERIFIED PRESENT with real identifiers and exact values

- **Deterministic lie table** (`CLIENT_LIES`, 10 refs): 10 fixed cases across all 5 chapters — c02, c05, c09, c13, c18, c22, c27, c33, c39, c45 (c02 appears twice: table + smoke test; the rest once each) — each with a fixed client claim, a fixed contradicting official evidence in the same case, a contradiction point and a deterministic confession. No randomness anywhere.
- **Effect constants — exact values as claimed** (main.gd:962–966): `CLIENT_LIE_CONFRONT_OK_CRED := 8`, `CLIENT_LIE_CONFRONT_OK_TRUST := 10`, `CLIENT_LIE_CONFRONT_BAD_CRED := -6`, `CLIENT_LIE_CONFRONT_BAD_TRUST := -12`, `CLIENT_LIE_IGNORE_VERDICT_CRED := -12`.
- **Review + instant alert** (`main.gd`): `_check_client_lie_on_evidence` (6), `client_lie_panel` (19), `_open_client_lie_panel` (7), `inv_hub_client_lie_btn` (9), `dlg_client_lie_btn` (10). Inspecting the contradicting evidence shows «هذا يناقض ما قاله موكّلك» and the review panel opens in one tap from the investigation hub or the trial bar.
- **Confront / ignore decision** (`main.gd`): `_confirm_client_lie_confront` (4), `_confirm_client_lie_ignore` (4), linked to `_show_verdict`, `transcript_entries`, `_build_post_verdict_review`. Effects shown before confirming. Smoke section 27 (main.gd:2720) asserts table, detection, correct/wrong confront and ignore consequence (incl. `credibility != 78 or client_trust != 80` after a correct confront, and the ignore-verdict −12 check at line 2784).
- **Diff vs real 1.4.25 tree: only 4 files differ** — `main.gd` 7754→8094 (+340), `project.godot`, `CHANGELOG.md`, `ROADMAP.md`. `courtroom.gd` byte-identical. (Gemini's "38 files unchanged" is wrong arithmetic — 45−4=41; trivial count slip, no missing files.)

## Static checks (verify copy)
- Icon SHA-256 identical (3de3cc31…). Version 1.4.26, name «ميزان العدالة». 0 randomness, 0 Label3D. 50 case IDs. All 6 GLBs byte-identical.
- **All 5 must-not-regress fixes present:** EvidenceInspectorScript preload (main.gd:15), `chapter_tabs_box: HFlowContainer` (1327), `_check_screen_touch(screen_name, root = ui_root)` (1569), credibility-reset rule now 16× (generalized to the new smoke tests), **and my R26 fix KEPT: the 40-task assertion at line 2264 (`!= 40`)** — Gemini applied the 5th protected fix itself this round, as it claimed.
- R24–R26 systems preserved: office objects, COL_* palette, fade, minimal HUD, menu_backdrop, lit exhibits, objection moment, verdict ceremony, LEGAL_AID_SOCIAL_TASKS (4), OFFICE_REP_RANKS (6), منارة العدالة (5).
- Prior rounds preserved: all counts match 1.4.25 (COL_GOLD 67→69 from the new lie-panel styling — expected).

## Godot checks — ALL PASS on verify copy AND real tree, CLEAN FIRST TRY
- `--import` exit 0, 0 script errors. `--check-only` on all 15 scripts: 0 errors each.
- Cases 50/50 OK. Systems PASS (v1.4.26, incl. section 27). Touch PASS (portrait + landscape, incl. client_lie_panel). Characters PASS. Audio PASS.
- Win 100/3 stars/fee 2415 rep 57. Hard 100/fee 5600. Lose 50/0 stars/fee 0. 0 script errors.
- Standalone GLB smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00; anims 20/20/20/20/17/22).
- Old-save test PASS: rep 45→57, money 3500→4915, wins 4→5, completed c01+c02+c03 preserved.

## Application
- Previous tree backed up at `~/workspace/court-game-backup-1.4.25/`. Applied with `rsync -a --exclude '.godot'` (no --delete). All 9 checks re-run PASS on the real tree.
- **Twentieth consecutive clean round** (R8–R27; R8 and R26 each needed one small harness fix by me, the rest needed nothing). No parse errors in any task-mode round.
