# Development plan

UI change rule (agreed during Phase 5): once a screen's design is approved, its layout (elements, order and spacing) is kept. Requests get the smallest change that achieves them; if a request cannot fit without moving things, the change is described and agreed before it is built. Larger visual refinements wait for Phase 8.

Branching: each phase is developed on its own branch and merged into `main` once its exit criteria pass.

Workflow per phase: Claude writes the code and docs → you build and test locally → you paste output → Claude fixes → phase closes only when exit criteria pass. Nothing is reported as compiled or tested without your output.

| Phase | Scope | Exit criteria | Status |
|---|---|---|---|
| 0 | Environment and requirements | Environment confirmed, decisions approved | Complete |
| 1 | Foundation: project, navigation, theme, Home | Compiles, launches, navigation works, tests pass | Complete (simulator) |
| 2 | Quick Count, CountingService, persistence, recovery | Counter tests pass, survives app close | Complete (simulator) |
| 3 | Salah Tasbeeh | 99-count, cross-stage undo, one completion record | Complete (simulator) |
| 4 | Haptics | Correct events, silent mode, settings persist, physical test | Complete (simulator and physical fēnix 6 Pro) |
| 5 | Dhikr Library | Verified entries, Arabic or fallback | Complete (simulator and physical watch; religious review pending before release) |
| 6 | Statistics and history | Totals reconcile, boundaries correct | Next — awaiting approval |
| 7 | Goals and streaks | Multi-goal, >100%, period resets | |
| 8 | UI/UX refinement | No clipping, consistent design, scaffolding removed | |
| 9 | Hardening and compatibility | Regression, memory, battery, device matrix | |
| 10 | Release | Clean build, `.iq`, docs, checklist | |
