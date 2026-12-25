# BUGHUNT CHAT BRIEF — new task-mode chat (opened 2026-12-02 ~09:51 EET at Ahmad's order)

Ahmad's decision (2026-12-02 ~09:51 EET, reply to the R31 golden-version report): NO additions now — open a NEW conversation in task mode and make Gemini hunt down errors and problems and fix them. This is a bug-hunt/fix phase, not a feature round. The old 31-round chat (https://gemini.google.com/app/2e6ee34549566d36?hl=ar) is kept as history; the new chat starts fresh in «مهمة» mode with the 1.4.30 tree attached from Drive (court-game-1.4.30-tree.zip, Drive id 1icgrSYcsWPdz_FNLsL8IkpVM-RUwCKa4).

The brief sent verbatim as the first message is the one in the browser task. Summary of its rules:
- Mission: hunt bugs/problems only — no additions, no new systems, no new content.
- Check: parse/type errors, argument-count mismatches, dead code, unreachable screens, buttons with no handler, cross-system contradictions (totals, fees, rep effects), save/load + migration gaps, case↔chapter links not matching the real chapter field, displayed numbers contradicting applied numbers.
- Design law stands: organization first, against randomness; every outcome from a visible player decision; every system ≤2 taps; every number visible and meaningful.
- 7 must-not-regress fixes (same as R31 brief, incl. the chapter-map rule with the full real map).
- Truthfulness clause. Version bump to 1.4.31. CHANGELOG lists each bug found + fixed (file, line, problem, fix). Smoke section for each fix. Honest statement on whether Godot ran.
- The bug-hunt deliveries are verified by me exactly like rounds (diff, grep, import, check-only, smokes, old-save, APK) before anything reaches Ahmad's phone.
