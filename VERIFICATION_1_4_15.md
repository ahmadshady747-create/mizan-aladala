# Verification — Round 16 (1.4.15) — Connected story arcs + relationship board

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
09b1595c, 19:56–20:21 EET. No parse error, no smoke failure — clean on first
try, ninth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.15.zip`, 3,988,952 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-449099971/browser-download-20261201T181946.550813878Z-1-court-game-1.4.15.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.14 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — attachment failure + Drive workaround (important)
- Direct file upload failed 9 times in a row: the upload tool reported
  "attached" every time, but no file chip ever appeared above the input box
  (checked with zoom, waiting and page reloads). The «تحميل ملفات» menu item —
  the method that worked in R12/R14/R15 — failed the same way this time.
- Workaround: I uploaded `court-game-1.4.14-tree.zip` to the user's Google
  Drive (root, same name) and instructed the browser to attach from Drive
  («إضافة ملفات من Drive» → «إدراج»). The chip appeared and the message was
  sent. **But Gemini then said the Drive-attached file "did not reach the
  upload folder in this message" and that it built on its own matching copy of
  court-game-1.4.14.zip from the previous round.**
- **My verdict on that claim: the round is VALID anyway.** My diff vs the real
  verified 1.4.14 tree shows only the 4 expected files differ, and all R13–R15
  content is present in the new main.gd (PROSECUTOR_COUNTERS 7 refs,
  VERDICT_ENDINGS 2, EXTRA_LEGAL_AID_TASKS 6, office_tasks_board_screen 5,
  _effective_task_fee 5, office_prep_* 25 — same count as 1.4.14). The 17
  changed lines in main.gd are all expected edits (version strings, smoke
  labels, the screen list now including relationships_screen, arc-extended
  chapter/case labels, the credibility formula extended with relationship
  bonuses). No regression, no stale base. The Drive route is now the standing
  attach method until direct upload works again — the 1.4.15 tree zip was also
  uploaded to Drive for the next round.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.14. project.godot version 1.4.15, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:635), modal
  touch-check with root parameter (main.gd:826), and the credibility reset
  (`credibility = 70`) still 9 times. The touch smoke now also checks the new
  relationships screen (main.gd:876 includes `_office_tasks_board`).
- ROADMAP.md marks Round 16 complete.
- main.gd 4966 → 5246 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.15 PASS; touch v1.4.15 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R15
  (the endings payout: win line `fee=2415 rep=57`).

## Real tree (after rsync apply, backup 1.4.14 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.14/` (version 1.4.14
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 16 content (verified present)
- 5 deterministic chapter story arcs (`CHAPTER_STORY_ARCS`, main.gd:407): Old
  Market, Al-Mansour family, Eastern District, Port & Data, Supreme Court.
  The next case's introduction changes deterministically from the previous
  case's ending (full acquittal / reasonable doubt / mistrial / conviction),
  without touching the 50 case files or save_manager.gd.
- Relationship board (`RECURRING_CHARACTERS`, 8 characters, main.gd:450;
  `relationships_screen`, main.gd:620, built at line 1950): a responsive screen
  inside the office showing the judge, client circle, witness circle and the 5
  rival prosecutors, each with a deterministic relationship level (ally ≥ +25 /
  neutral / rival ≤ −25) that changes after each session from the ending,
  objections, bribery and confrontation.
- Deterministic effects on later cases: ally judge +5 starting credibility,
  ally clients +10 client trust, ally witnesses add an extra evidence item
  (`e_ally`, the "ally witness memo", main.gd:1529) to the case file and 3D
  inspector, and a rival chapter prosecutor hardens objections (−2 credibility
  extra on a wrong objection, with a visible warning beforehand).
- Gemini's own additions — genuinely new: a live story-arc card on the case
  selection screen and title card (arc title, progress X/10 cases, previous
  case summary); the `e_ally` evidence accepted as decisive proof; and arc /
  relationship changes documented in the transcript and post-verdict review,
  with the rival-hardening warning shown before confirming inside the objection
  panel. The systems smoke checks all 5 arcs, introduction change,
  relationship levels, ally-evidence injection and rival hardening
  (main.gd:1511).

## APK
- court-game-1.4.15-debug.apk, 29,798,496 B, versionCode 18, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1113057721740948/frufho99blb78a9m9mb34lsz/court-game-1.4.15-debug.apk — expires 2026-12-03 20:30 EET.

## Pattern update
- Task mode now has NINE consecutive clean rounds (R8–R16): no parse errors,
  no smoke failures on first try (R8 needed one 1-line harness fix; R9–R16
  needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
