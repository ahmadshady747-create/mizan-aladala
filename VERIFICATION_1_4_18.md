# Verification — Round 19 (1.4.18) — Playable prosecutor (part 3): prosecution office + career

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
9077f294, 21:01–21:10 EET. No parse error, no smoke failure — clean on first
try, twelfth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.18.zip`, 4,002,970 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-449099971/browser-download-20261201T190958.853007887Z-4-court-game-1.4.18.zip`.
  Zip integrity OK.
- Claimed: 7 files touched (main.gd, project.godot, CHANGELOG, ROADMAP + 3 new
  files smoke_tests/prosecutor_office_tests.gd, prosecutor_career_tests.gd,
  prosecutor_prep_tests.gd). **FALSE — the zip contains NO smoke_tests/
  directory at all.** My diff shows only the usual 4 files differ vs the real
  1.4.17 tree (main.gd, project.godot, CHANGELOG.md, ROADMAP.md);
  courtroom.gd byte-identical this round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — Drive attach caveat, round still valid
- The tree was attached from Google Drive (court-game-1.4.17-tree.zip, uploaded
  by me to the user's Drive root) — the chip was visible above the input box
  before sending and on the sent message.
- Gemini again said the Drive file "did not reach the upload folder in this
  message" and built on its own matching copy of court-game-1.4.17.zip.
- **My verdict: the round is VALID anyway.** My diff vs the real verified
  1.4.17 tree shows only the 4 expected files differ, and all R13–R18 content
  is present in the new main.gd (PROSECUTOR_RANKS 4 refs, prosecutor_witness
  57, prosecutor_expert 54, PROSECUTOR_VERDICT_ENDINGS 2, CHAPTER_STORY_ARCS
  4, RECURRING_CHARACTERS 4, e_ally 4, EXTRA_LEGAL_AID_TASKS 6,
  PROSECUTOR_COUNTERS 7, VERDICT_ENDINGS 4, office_prep 25 — same counts as
  1.4.17). No regression, no stale base. The Drive route remains the standing
  attach method; the 1.4.18 tree zip was also uploaded to Drive for the next
  round.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.17. project.godot version 1.4.18, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:887), modal
  touch-check with root parameter (main.gd:1093), and the credibility reset
  (`credibility = 70`) still 13 times.
- ROADMAP.md marks Round 19 complete.
- main.gd 5875 → 6303 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.18 PASS; touch v1.4.18 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R18
  (the endings payout: win line `fee=2415 rep=57`).

## Real tree (after rsync apply, backup 1.4.17 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.17/` (version 1.4.17
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 19 content (verified present)
- 10 deterministic prosecutor office tasks (`PROSECUTOR_OFFICE_TASKS`, p01–p10,
  14 refs): investigation-file review, first indictment memo, prosecution
  witness interview, judicial-police coordination, search-warrant request,
  forensic-lab report review, extended indictment, sentence-execution
  follow-up, junior-prosecutor training, closed-case archiving. Each with a
  visible unlock condition (prosecution rank / finished cases), completion
  condition and reward (money / reputation / credibility / momentum) before
  accepting, shown in a dedicated prosecutor tasks board screen
  (`prosecutor_tasks_board_screen`, main.gd:867, built at 2430) with task
  states (available / accepted / completed / locked) — touch-checked in the
  smoke (main.gd:1153–1155).
- Prosecution career: win streak (`prosecutor_streak`, best streak, losses)
  with an escalating fee bonus (`_prosecutor_streak_bonus_mult`, main.gd:3580:
  +10% per win up to +50% at streak 5, reset to 0 on a loss), a separate
  conviction/acquittal record, and the «نيابة بلا هزيمة» medal after 5
  consecutive wins (permanent +3 starting credibility). Smoke-tested
  (main.gd:1970–1976: medal + 0.50 multiplier at streak 5, streak reset on
  loss).
- Prosecution preparation carried to the next session via save
  (`prosecutor_prep_cred_applied` / `prosecutor_prep_mom_applied`, 26 refs to
  `prosecutor_prep`; per-task `prep_cred`/`prep_mom` rewards), mirroring the
  lawyer-side office preparation. (Gemini's reply called it
  `prosecutor_prep_points` — that identifier does not exist; the system
  itself is present under the prep_cred/prep_mom names.)
- Lawyer role and law office untouched (verified: all R13–R18 content counts
  identical).

## HONEST BLEMISHES — false claims in Gemini's reply (not defects in the game)
1. **The 3 claimed "own additions" do NOT exist in the delivered code:**
   «يوميات النيابة» (diary) — 0 refs; «تحدي النيابة الأسبوعي» (weekly
   challenge) — 0 refs (the single `weekly` hit is a pre-existing
   `SaveScript.weekly_total_cost` call); «مؤشر ثقة المجتمع» (community trust
   meter) — 0 refs. They were listed as new this round but were never
   implemented.
2. **The 3 claimed new test files do NOT exist in the zip** (no smoke_tests/
   directory). The 12 "new smoke tests" live inside main.gd's smoke functions
   as usual (the systems smoke checks the prosecutor office at main.gd:1934
   and the streak/medal at 1970–1976) — and they PASS in real Godot.
3. **The streak reward numbers in the reply are wrong:** the prose promised
   +100/+250/+500/+900/+1500 coins per streak step; the code implements a fee
   multiplier (+10% per win, +50% at 5) plus the medal's +3 credibility.
- **Decision: ACCEPT the round.** Every item in the brief is present and
  smoke-tested in real Godot; only the self-promoted extras are invented.
  Pattern note: Gemini's prose is drifting from its code (R13 recycled list,
  R18 wrong identifier names, R19 invented additions + nonexistent files).
  The diff + grep verification is what protects the loop — keep it, and add a
  truthfulness clause to the Round 20 brief: list only additions actually
  present in the delivered zip, with their real identifier names.

## APK
- court-game-1.4.18-debug.apk, 29,831,264 B, versionCode 21, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1013710164547014/097xkkzk7djas6h8agzqm6fw/court-game-1.4.18-debug.apk — expires 2026-12-03 21:37 EET.

## Pattern update
- Task mode now has TWELVE consecutive clean rounds (R8–R19): no parse errors,
  no smoke failures on first try (R8 needed one 1-line harness fix; R9–R19
  needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
