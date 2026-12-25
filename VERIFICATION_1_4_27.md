# VERIFICATION — Round 28 (1.4.27) — Press headlines (عناوين الصحافة) — deterministic headlines after each case

**Delivered:** 2026-12-02 ~01:23 EET, browser task 688d6f35 (Neon, task mode). Zip `court-game-1.4.27.zip`, 4,005,668 B, 45 entries, testzip OK. Gemini said the Drive-attached 1.4.26-tree file "did not reach the upload folder" and built on its own 1.4.26 copy — same caveat as R16–R27; the diff below proves the round valid anyway. Gemini honestly stated it did NOT run Godot (static check only).

## Claims — ALL VERIFIED PRESENT with real identifiers

- **Deterministic headline table** (`PRESS_HEADLINES`, 8 refs, main.gd:1031): all 13 endings covered — 5 lawyer, 5 prosecutor, 3 judge — each with 3 fixed formulations by chapter phase (early / mid / late), fixed newspaper names («جريدة العدالة» 15 refs total, «صوت المدينة»), and a fixed deterministic effect (rep_delta / pub_delta / rel_delta). Example verified: full_acquittal → «جريدة العدالة», rep +6 / pub +6 / rel +4.
- **Headline screen after the verdict** (`press_headline_screen` 16, `_show_press_headline_screen` 4, `verdict_press_btn` 4): paper name, case date and the headline large, with the deterministic effect visible before continuing; recorded in `transcript_entries` and `_build_post_verdict_review`.
- **Press archive in the office** (`press_archive_screen` 7, `_show_press_archive` 5, `office_press_archive_btn` 6): all previous headlines with their case results and effects, one tap from the office, with a saved-headlines counter on the button.
- **Smoke section 28** (main.gd:2899) asserts coverage of all endings, phase-based headline choice, the deterministic effect, the archive and the transcript.
- **Diff vs real 1.4.26 tree: only 4 files differ** — `main.gd` 8094→8416 (+322), `project.godot`, `CHANGELOG.md`, `ROADMAP.md`. `courtroom.gd` byte-identical. (Gemini's "38 files unchanged" is wrong arithmetic — 45−4=41; trivial count slip.)

## DEFECT FOUND + FIXED BY ME — parse error (game would not start)

**First game parse error since Round 7 — the 20-round clean streak (R8–R27) is broken, owned plainly.** `--check-only` on main.gd failed: `Parse Error: Too many arguments for "_adjust_relationship()" call. Expected at most 2 but received 3. at main.gd:6300`. Gemini's new `_record_press_headline` called `_adjust_relationship("client_network", rel_d, "تغطية صحفية لقضية ...")` with a 3rd argument (a reason string) that the function does not accept — `_adjust_relationship(char_id, delta)` takes exactly 2 parameters (main.gd:4905; every other call site uses 2). **My fix: 1 line in the verify copy — dropped the invented 3rd argument.** Nothing is lost: the press effect is already recorded in the transcript entry appended immediately below. After the fix, check-only on all 15 scripts: 0 errors.

## Static checks (verify copy)
- Icon SHA-256 identical. Version 1.4.27, name «ميزان العدالة». 0 randomness, 0 Label3D. 50 case IDs. All 6 GLBs byte-identical.
- **All 5 must-not-regress fixes present:** EvidenceInspectorScript preload (main.gd:15), `chapter_tabs_box: HFlowContainer` (1432), `_check_screen_touch(screen_name, root = ui_root)` (1674), credibility-reset rule 16×, 40-task assertion (2376).
- R27 client-lie system preserved with identical counts (CLIENT_LIES 10, effect constants 7/9, panel 19, confront/ignore 4/4). R24–R26 systems preserved (COL_GOLD 69→74 from the new headline styling — expected; VERDICT_ENDINGS 6→9 because the table now references prosecutor/judge endings too — expected).

## Godot checks — ALL PASS on verify copy AND real tree (after my 1-line fix)
- `--import` exit 0 (1 script error before the fix, 0 after). `--check-only` on all 15 scripts: 0 errors each.
- Cases 50/50 OK. Systems PASS (v1.4.27, incl. section 28). Touch PASS (portrait + landscape, incl. press screens). Characters PASS. Audio PASS.
- Win 100/3 stars/fee 2415 **rep 63** (was 57 — the +6 is the full-acquittal headline rep_delta, applied by `_record_press_headline` at main.gd:8349 inside `_show_verdict`; deterministic and intended, NOT a regression). Hard 100/fee 5600. Lose 50/0 stars/fee 0. 0 script errors.
- Standalone GLB smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00; anims 20/20/20/20/17/22).
- Old-save test PASS: rep 45→63, money 3500→4915, wins 4→5, completed c01+c02+c03 preserved.

## Application
- Previous tree backed up at `~/workspace/court-game-backup-1.4.26/`. Applied with `rsync -a --exclude '.godot'` (no --delete). All 9 checks re-run PASS on the real tree.
- **Lesson for the R29 brief:** add a 6th protected rule — never call an existing function with more arguments than its signature takes; check the real signature before adding a call. (Gemini invented a 3rd parameter for `_adjust_relationship`.)
