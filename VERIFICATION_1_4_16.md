# Verification — Round 17 (1.4.16) — Playable prosecutor (part 1)

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
1963db2b, 20:31–20:38 EET. No parse error, no smoke failure — clean on first
try, tenth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.16.zip`, 3,991,632 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-449099971/browser-download-20261201T183811.603971944Z-2-court-game-1.4.16.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.15 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — Drive attach caveat, round still valid
- The tree was attached from Google Drive (court-game-1.4.15-tree.zip, uploaded
  by me to the user's Drive root after Round 16) — the chip was visible above
  the input box before sending and stayed visible on the sent message.
- Gemini again said the Drive file "did not reach the upload folder in this
  message" and built on its own matching copy of court-game-1.4.15.zip.
- **My verdict: the round is VALID anyway.** My diff vs the real verified
  1.4.15 tree shows only the 4 expected files differ, and all R13–R16 content
  is present in the new main.gd (CHAPTER_STORY_ARCS 4 refs,
  RECURRING_CHARACTERS 4, relationships_screen 5, e_ally 4,
  EXTRA_LEGAL_AID_TASKS 6, PROSECUTOR_COUNTERS 7, VERDICT_ENDINGS 4,
  office_prep 25 — same counts as 1.4.15). No regression, no stale base. The
  Drive route remains the standing attach method; the 1.4.16 tree zip was also
  uploaded to Drive for the next round.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.15. project.godot version 1.4.16, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:699), modal
  touch-check with root parameter (main.gd:893), and the credibility reset
  (`credibility = 70`) still 9 times.
- ROADMAP.md marks Round 17 complete.
- main.gd 5246 → 5467 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.16 PASS; touch v1.4.16 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R16
  (the endings payout: win line `fee=2415 rep=57`). The new prosecutor_wins
  counter does not break old saves (default 0).

## Real tree (after rsync apply, backup 1.4.15 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.15/` (version 1.4.15
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 17 content (verified present)
- Role choice at the start of every case (title_card_screen): two role buttons
  (≥76px, responsive HFlowContainer) — lawyer (defense, still the default) or
  public prosecutor (prove the conviction), with the deterministic objective
  rules shown before the case starts.
- Fully reversed session flow in prosecutor role across all 50 cases: present
  incriminating evidence, cross-examine defense witnesses, answer the defense
  lawyer's objections, and demand conviction in the closing argument — without
  touching the 50 case files or save_manager.gd.
- 5 reversed deterministic endings (`PROSECUTOR_VERDICT_ENDINGS`, main.gd:183):
  win = crushing full conviction or reduced conviction, mistrial for a
  procedural error; loss = acquittal on reasonable doubt or full acquittal —
  documented in the transcript and post-verdict review.
- Gemini's own additions — genuinely new: a prosecutor-wins record
  (`prosecutor_wins`, saved) with a `[إدانة بالنيابة]` badge on case cards;
  reversed relationship compass when playing as prosecutor (winning as
  prosecutor strengthens the chapter rival as a prosecution colleague and
  lowers the client circle, the opposite of the lawyer role); and a live
  identity switch for the momentum/parties bar («زخم الاتهام» / «وكيل النيابة
  (أنت)» / «محامي الدفاع (الخصم)», main.gd:4234) fixed on the session-parties
  card, transcript and post-verdict review header.
- The systems smoke checks the lawyer role staying default, switching to the
  prosecutor role, the conviction closing argument, winning by full/reduced
  conviction, losing by acquittal, and the reversed relationships; the touch
  smoke checks the role buttons.

## APK
- court-game-1.4.16-debug.apk, 29,806,688 B, versionCode 19, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1167134072688588/t4914ussilpaalwb1bvv5vm6/court-game-1.4.16-debug.apk — expires 2026-12-03 20:45 EET.

## Pattern update
- Task mode now has TEN consecutive clean rounds (R8–R17): no parse errors, no
  smoke failures on first try (R8 needed one 1-line harness fix; R9–R17 needed
  nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
