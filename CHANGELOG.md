# 0.1.25 — Simplify navigation and connect Media shortcuts

- UI-07/AI-01: remove AI and Weather from the dock at user request; retain secured AI setup under Settings > Handwriting AI. Remaining9 actions keep their order, size, orientation behavior and Photo Wall.
- CAL-01/CAL-11: user chose Calendar=month plus selected-day agenda and Planner=week. Add native-rendered month navigation/counts, leap-month handling and circular date selection, using existing local records.
- MEDIA-03: restore fixed YouTube/YouTube TV links in Firefox with explicit selection and actionable launch errors. No WebView, arbitrary URL/intent, native-app fallback or claimed playback integration.
-85 Flutter checks,4 host policy checks and clean analysis; standard ARM32 debug/release33s/118tasks. Checked code29over28 installed. Native month/menu/AI settings and YouTube launch checked; user requested shutdown before remaining native checks. Exact scope in docs/NAVIGATION_0.1.25.md.

# 0.1.24 — Resolve QA layout and UI findings

- HOME-01/03/SYS-04: fix nested placement-list type cast blocking valid layout saves, reloads and restores; add serialized persistence and actual touch-drag regressions. UI-02: separate edit controls from content.
- HOME-02/CAL-11: fixed seven-day date/count navigation while complete agendas scroll; clearer Now/Agenda context. Optional current-orientation content-focused layout preserves saved layouts by default.
- MEDIA-01/02/SYS-06: persistent Fit/Fill with explicit cropping, legacy Fit default and validated backup support. SYS-05: identify builds newer than public release.
- INK-01/03: pre-upload long-page selection guard and inline partial-batch warning; no automatic save, retry, time conversion or model call. Correct rejected0.1.22 authorization claims in current docs.
-78 Flutter +4 native-policy checks, clean analysis, standard ARM32 builds and real device checks pass. Installed code28 over27; evidence/limits in docs/QA_FIXES_0.1.24.md.

# QA audit — 2026-12-31 (no version/APK change)

- HOME-01/03/SYS-04: reproduced drag/resize save failure (typed layout collection) on hardware and in a new failing regression. UI-02: edit controls cover widget headings. No production fixes in this report-only pass.
- Executed portrait/landscape journeys, real Photo Wall privacy/restart/rotation, isolated task/ink persistence and local backup/delete/restore.69 baseline +2 UI Flutter checks and4 native policy checks pass; new layout regression fails. Prioritized findings and explicit integration gaps in docs/QA_2026-12-31.md.

# 0.1.23 — Correct unintended automatic saving

- AI-01/INK-03/UI-02/SYS-04: user clarified Save all must be enabled, not automatic. Removed auto-save function/call; Kimi only prepares preselected drafts. Explicit Save all/selected is the sole creation trigger.
- Valid grocery arrays enable Save all without an extra review dialog; invalid/incomplete items still block. Already-saved records are not deleted/undone. Regression tests verify no creation on reading/organizing and explicit button-only creation. Evidence in RELEASE/status.

# Historical0.1.22 — Rejected automatic-save regression

- AI-01/INK-03/UI-02/SYS-04: incorrect assistant assumption introduced automatic save after Read/Organize. The user rejected it;0.1.23 restored explicit Save all/selected. Historical implementation: Complete new items use atomic domain save; incomplete items stay as drafts, original ink/duplicate receipts preserved. Validated groceries supported; legacy manual validation unchanged.
- Snapshot-guarded save Undo, no replay on opening/upgrade, no destructive model execution. Native/model/prompt/caps unchanged. Tests/build/device evidence in RELEASE/status.

# 0.1.21 — Scrollable handwriting and simpler bulk review

- INK-01/03/UI-02: vertically extended original-coordinate canvas, always-visible draggable scrollbar in separate gutter, Move/Write panning and More space. Preserves original ink and review receipts.
- AI-01/SYS-04: user-approved60minute default and next-occurrence day when unwritten; pass current local clock to Kimi, preserve explicit fields and reject inconsistent model output without repair. New review rows preselected; Save all/subset, select/deselect all, direct delete and Clear.
-66 tests pass; build/device evidence and limits in RELEASE/status. No calendar records saved by agent.0.1.20/code24 installed/tested defaults/UI refresh; final0.1.21 adds scroll surface, no additional model request needed.

# 0.1.19 — Default Kimi handwriting images

- AI-01 / INK-01 / INK-03 / UI-02 / SYS-04: switch configured smart review to KimiK3.2Flash/Low and tight padded original-stroke PNGs; strict passages/items JSON, unchanged model times, unchecked editable review and existing atomic selected save. Manual text extraction also uses Kimi; disabled smart review retains ML Kit.
- Keep encrypted key/enabled flag, original ink/data/layouts; bound image/network/model prices; reject malformed/stale responses and partial/shared/added-source re-extraction without repairs or automatic retries. No per-send prompt/auto-save.58 tests and clean analysis; real installed native synthetic bridge200, correct times/groceries, invalid image rejected before request. Exact build/install/UI evidence and shared-batch limitations in docs/KIMI_IMAGE_REVIEW.md and RELEASE/status.

# Research-informed Kimi prompt sweep (same0.1.18 APK)

- AI-01 / INK-03 / SYS-04: user requested prompt-only improvements, rejected app time conversion. Four newly authorized one-shot Kimi variants use vendor-recommended clear fields/concrete examples/concise JSON and Low/High effort, plus explicit EST hypothesis. EST alone failed; unrelated-example variants passed6/6 known checks atLow3.308s/USD0.000795684 andHigh3.851s/USD0.000877284. All final times model-generated and unmodified.
- Saved all outputs/specifications/source links and best Low candidate. Four offline validator checks pass (rejectA/B, acceptC/D unchecked). No GPT rerun/automatic retry/runtime integration/APK change; only one known synthetic image, no broad reliability claim. See docs/PAID_IMAGE_TESTS.md/results.

# Refined Kimi retest (same0.1.18 APK)

- AI-01 / INK-03 / SYS-04: user authorized one image-v1.1 low-effort retest. HTTP200/3.305s/USD0.001077984,4/6 known checks. Explicitly transcribed PM interval still returned AM numbers; prompt change did not fix it. Existing validator rejects saved output offline (1 check passed). No GPT rerun, automatic retry, record creation, production change or rebuilt APK. Evidence docs/results/kimi-refined-image-2026-12-30.json and PAID_IMAGE_TESTS.md; all inference stopped.

# Kimi image comparison and offline prompt refinement (same0.1.18 APK)

- AI-01 / INK-03 / SYS-04: one newly authorized KimiK3.2Flash low-effort image call compared with saved GPT. Kimi4/6 known checks,3.488s/USD0.000928284; PM→AM error rejected by existing validator. GPT6/6,4.825s/USD0.0098785; not called again. Original fictional image only, no record save/production model change.
- Added Kimi image-v1.1 prompt proposal with suffix preservation, crossed-out replacement handling and local AM/PM arithmetic/audit. Offline request invariants checked; no inference during refinement or claimed accuracy gain. Exact response and evidence in docs/PAID_IMAGE_TESTS.md/results. No app source/version/APK change.

# 0.1.18 — Direct smart review

- AI-01 / INK-03 / UI-02 / SYS-04: user-requested removal of repeated SuperVL send confirmation; enabled recognition, Organize and Extract fields send recognized text directly. Keep editable unchecked suggestions, explicit Save selected, undo and failure preservation.
- Settings explains direct-send behavior; no paid model/ink-image switch in production.50 Flutter tests pass; clean analysis and standard ARM32 build. Release and isolated synthetic image-test evidence in docs/RELEASE.md/results. GPT passes the original difficult image known case; Qwen/GeminiLite plans rejected, Sonnet400/freeSuperVL503. No production image/model switch.

# 0.1.17 — Clear handwriting review and show canvas bounds

- INK-01/03 / UI-02 / SYS-04: confirmed Clear review removes pending entries/hides added receipts, preserving ink, saved records and duplicate prevention; existing session undo supported.
- Contrasting writing surface and precise accent border show actual writable area without changing coordinates or scaling existing ink.
-50 Flutter checks and clean analysis; standard ARM32 build/in-place installation and native landscape/portrait screenshot checks passed. Real user review clearing canceled during device check; no model calls. Full evidence in docs/RELEASE.md.

# SuperVLv2 known-case validation (same APK, no source change)

- AI-01 / INK-03: newly user-authorized single dummy call returnedHTTP200/9.47s; actual batch accepted with10/10 known semantic checks. Duration, grocery arrays and ambiguous-time failures corrected on this development set. Full response/comparison saved under docs/results; no held-out or general accuracy claim.
- No other model call, record/key/model preference change, retry or rebuild.

# 0.1.12 — Offline prompt refinement and beverage/snack groceries

- AI-01 / INK-03: SuperVLv2 runtime prompt with explicit real-date/AMPM/duration/grocery-array rules and hand-authored examples; no SuperVL call or claimed model improvement. Previous provider results preserved.
- Local fallback recognizes beer, drinks, chips and common beverage/snack phrases without removing manual review or repairing uncertain OCR.
- Add two explicit dummy-only Gemma free controls on baselinev1, separately authorized for one call each; no prior-model retries.43 local tests pass; build/live evidence in RELEASE/results.

# 0.1.11 — Save model findings and add one-shot GLM dummy control

- AI-01 / INK-03 / SYS-04: preserve complete synthetic NVIDIA outputs and manual findings in docs/results; user requests no NVIDIA retries. Add GLM to the fixed dummy-only comparison with one-call/no-retry behavior and unchanged household prompt/model/key.
-39 tests pass; analysis clean. Live GLM outcome and exact deliverable in RELEASE/NEMOTRON_DUMMY_TESTS.

# 0.1.10 — Inspect rejected dummy responses

- AI-01 / INK-03 / SYS-04: fixed synthetic SuperVL/Lightning comparison separates HTTP success from local validation failure and shows bounded final dummy JSON for diagnosis; never real household content or model reasoning.
-38 host tests pass, analysis clean, standard ARM32 build successful. Live outcome/evidence in docs/NEMOTRON_DUMMY_TESTS.md.

# 0.1.9 — Dummy-only model comparison

- Native fixed inputs/date and test-only NVIDIA IDs; SuperVL schema versus Lightning reporting function; no record execution/saves or selected-model/key change. Ten semantic edge cases after strict local validation.
-37 tests passed, build installed. Preliminary live failures needed clearer diagnostic report, delivered0.1.10. No quality/speed guarantee from published model metrics.

# Nemotron candidate research (no APK)

- AI-01: compare free SuperVL/Lightning/Nano endpoint output support and provider terms. SuperVL fits current schema path; no accuracy/speed/inference claim. NVIDIA free endpoints request no personal/confidential data, so synthetic evaluation only. No app/model/policy/key change. Living notes in docs/OPENROUTER_DIAGNOSTICS.md.

# 0.1.8 — Explicit pinned free Flint choice

- AI-01 / INK-03: add Recursive Flint1.1free beside GLM; explicit model Save preserves existing encrypted key and old preference until chosen. No automatic fallback or paid route.
- Flint JSON mode includes the schema in its instruction and retains strict local validation/manual review. No provider-schema guarantee claimed.
-33 Flutter tests pass; live policy/model outcome recorded in docs/OPENROUTER_DIAGNOSTICS.md/RELEASE. Latest alias policy save was rejected; pinned-model permission still needs successful save.

# Provider-side throttle confirmation (diagnostic only)

- AI-01: user upstream-activity screenshot confirms Decart429 responses matching retries. Public endpoint catalog lists Decart as the only free route for this GLM model. No provider/model/policy or APK change; living evidence in docs/OPENROUTER_DIAGNOSTICS.md.

# OpenRouter fresh retry (diagnostic only)

- AI-01 / INK-03: user-requested new on-device extraction again received upstream HTTP429 with5s retry hint. Existing key reused privately; no successful generation, record/policy/source changes or new APK. Evidence in docs/OPENROUTER_DIAGNOSTICS.md/status/RELEASE.

# 0.1.7 — Accurate OpenRouter diagnostics

- AI-01 / INK-03 / SYS-04: stop equating every HTTP429 with exhausted free quota. Return bounded allowlisted failure categories and retry advice; no raw provider/key/household output.
- AI setup adds read-only Check connection and limits using the stored encrypted key, with no inference or board writes. Guardrail, selected model and paid-fallback restrictions unchanged.
-32 Flutter tests pass, including3 reproduced error regressions; native/live evidence in docs/OPENROUTER_DIAGNOSTICS.md and RELEASE.md.

# 0.1.6 — Compact review and existing-draft AI refresh

- INK-01/02/03 / UI-02 / AI-01: size the review tray to its content; confirmed Use OpenRouter refresh for selected or all pending readable drafts, with failure preservation and review Undo.
-29 Flutter tests pass; analysis clean; standard ARM32 debug/release build successful. Installedcode7 via checked updater and inspected writing/review in both target orientations; rotation restored, existing ink retained.
- Native ML Kit read the existing phrase; encrypted-storage round trip passed on0.1.5 with hardware-backed=false. Live provider inference awaits user key entry; see RELEASE.md/INK_REVIEW.md.

# 0.1.5 — Write-all Scribble review

- INK-01/02/03 / UI-02 / SYS-04: full canvas, proposed stroke groups, persistent review drafts, editable type/text/date/time/groceries, Split/Combine, atomic Save selected and added-source dedup. Original ink and other app data preserved.
- AI-01: personal API key in Android Keystore-backed encryption, secured entry window and explicit opt-in text-only OpenRouter GLM5.3:free structured extraction; no paid fallback/add-ons, no key in APK/source/logs, no offline LLM.
-28 Flutter tests and standard ARM32 builds passed for preliminary0.1.5. Native existing-ink reading and secure-storage checks passed; refinements delivered in0.1.6. See RELEASE.md.

# Multi-item Scribble review mockup (no APK)

- INK-01/02/03 / UI-02 / AI-01: paired full-canvas writing and mixed-item review mockups. Propose write all → review grouped passages → correct types/fields → Save selected. Keep single-selection path, original ink and manual split/combine.
- Grouping/extraction/mixed atomic saves/dedup remain PLANNED. No app/device/data/model/key/network changes. Prompts and handoff in docs/SCRIBBLE_OPTIONS.md.

# Scribble pad design options (mockups, no new APK)

- INK-01/02/03 / UI-02: current ADB capture; user chooses Scribble-only exploration. Generate A side review/B bottom tray/C context card in approved palette. No design selected or app/data state changed.
- AI-01/INK-03: document existing title-only prefill gap, proposed offline field parser + optional text-only OpenRouter fallback. No local LLM benchmark, API call, key, provider or semantic extraction implemented. Living proposal/prompts in docs/SCRIBBLE_OPTIONS.md.

# 0.1.4 — Clean sample titles and delivery preparation

- CAL-11/UI-02: remove redundant weekdays from filled preview appointment titles; real records unaffected.
- SYS-05/DEV-01/DEV-02: checked Mac updater, pinned GitHub candidate workflow, unsigned-build switch, target emulator profile and honest setup plan. No GitHub publishing/in-app OTA/matching emulator activated.
-17 Flutter/3 updater guard tests passed; analysis clean. Signed debug/release and unsigned candidate builds succeeded. Actual local updater checked and installed0.1.4 over0.1.3; clean-title screenshot inspected. Hosted CI/GitHub-release download/emulator remain pending, not falsely verified. See RELEASE.md.

# 0.1.3 — Filled sample week

- HOME-02/03 / CAL-11 / TASK-01/02 / UI-02: separate read-only filled preview with105 appointments,24 groceries,24 tasks and10 notes; light sample/real records preserved.
-17 automated checks passed; Dart analysis clean; standard debug/release builds succeeded. Installed0.1.3/code4 and captured/inspected native landscape/portrait load previews and list ends. Rotation settings restored. Heavy-load week requires scrolling; portrait wraps more. See docs/RELEASE.md.

# 0.1.2 — Photo controls and spacing

- MEDIA-01/02: translucent controls wake on touch and fade after8 seconds; persistent auto-rotate interval/Off.
- CAL-11/UI-02: independently stack compact week cards to remove holes beneath shorter cards.
- TASK-01/02/UI-02: three list densities with unchanged body text and minimum48dp actions. Preview spacing stays session-only.
- 14 automated checks passed; Dart analysis clean; standard debug/release Gradle builds succeeded. Installed0.1.2/code3 on ARM32 target. Captured all three densities and the compact week; verified photo wake/fade, timed cycling, Off and restart persistence/privacy. Evidence and limits in docs/RELEASE.md.

# 0.1.1 verification completed

- Standard debug/release builds succeeded;11 Flutter tests and Dart analysis passed. Installed version0.1.1/code2 on ARM32 eCalendar and inspected real dashboard screenshots with all seven days, separate Notes, local controls and centered dock.
- MEDIA-01/02 / CLK-01: three generated HD samples imported via real native picker. Manual/timed slideshow, clock/date, Back and force-stop/relaunch concealment, and confirmed return verified. Originals remain in sample-photos.
- See docs/RELEASE.md for exact artifacts, hashes, scope and pending hardware checks. Device left in labeled read-only sample dashboard; real records preserved.

# 0.1.1 — Compact dashboard implementation

- HOME-02/03 / CAL-11 / CLK-01 / UI-02/07: implement latest mockup with full seven-day cards, separate Notes, contextual controls and centered dock. Preserve saved records/layouts.
- MEDIA-01/02: add three generated1672×941 scenic samples for actual photo picker/import/slideshow checks.
-11 Flutter tests pass; build/device checks pending. No claims of completed verification before execution.

# Centered menu mockup refinement

- UI-07 / HOME-02: user reiterates content-sized centered landscape menu with fixed gaps, all actions and Photo Wall. Mockup only; no app code/build changes.

# Today clock placement mockup

- CLK-01 / CAL-11 / UI-07: move current clock/day/date compactly into Today in mockup; keep contextual week controls and bottom app navigation/Photo Wall. No application changes.

# Contextual week controls mockup

- CAL-11 / UI-07: move week arrows/range/Today into week-panel header in the proposed design. Bottom retains clock/date, app actions and Photo Wall. No app code/build changes.

# Header space refinement mockup

- HOME-02 / UI-02/07 / CLK-01: explore moving clock/date/week controls to the single bottom menu and giving recovered header space to content. Retain Notes below Today and compact week A. No app code/build/install changes.

# Option A and Notes placement

- HOME-02/03 / CAL-11 / UI-02: retain selected compact-card Option A reference and explore separate Notes below Today. Visual mockup only; no installed layout/code/APK change.

# Week layout mockup comparison

- CAL-11 / UI-02: explore three section-only week views with smaller date labels and complete seven-day event content. Visual mocks only; installed app and source layout unchanged. See docs/WEEK_OPTIONS.md.

# Verification and paused revision

- Installed0.1.0/code1 ARM32 release-mode app through ADB; original apps preserved. Captured and inspected real device screenshots; task save/process-restart persistence/delete verified. Debug/release builds and9 tests passed; analysis clean before deployment.
- User declined the proposed seven-day row-layout/overflow correction after it was started. Unbuilt/uninstalled changes reverted; installed layout untouched. Known week viewport issue and remaining device checks recorded in docs/RELEASE.md. No new APK built/deployed after the stop request.

# 0.1.0 — Separate Flutter prototype

- New HomeBoard Next package/folder; original HomeBoard and Fujia apps/settings/data untouched. User authorizes Flutter.
- HOME-01/02/03, CAL-01/11, TASK-01/02/03, UI-01/02/07: Nightboard board, complete event cards, large editors, persistent local records, pan-based collision planning, separate orientations and selectable palettes.
- INK-01/02/03: timestamped vector ink, manual selection/ML Kit adapter/candidate review/Convert to with explicit Save and retained ink. Model/accuracy/offline checks pending.
- MEDIA-01/02, CLK-01: local photo import/slideshow/privacy presentation with clock/day/date and deliberate exit. Real import/device checks pending.
- SYS-01/02/04: Home candidate/keep-awake, atomic revision-checked store and public settings links. No default launcher change or reboot.
- MOB-01/02: domain boundary ready for future secure adapters; no active network API or pairing.
- Validation so far:9 Flutter tests passed, lib analysis clean, standard Gradle debug build succeeded. Release build/device checks pending. No claims of production readiness or completed external integrations.

## 0.1.13 — Fixed fictional handwriting-image diagnostic
AI-01/INK-03/SYS-04: add explicit one-shot SuperVL multimodal test on generated handwriting with canceled/replacement time, abbreviations, wrapped groceries and quantities. Native owns the fixture/date; no arbitrary image/text or household records accepted, no model/key change or save. Tests distinguish image reading, expected fields and unchanged raw-text guard limitations. Actual verification recorded in docs/SUPER_VL_IMAGE_TEST.md and RELEASE.md.

0.1.13 evidence:47 offline tests passed, analysis clean, fresh ARM32 Gradle build installed with same signing identity. Exactly one harder synthetic-image call returnedHTTP503 with no model reply; stopped/no retry. Both orientations inspected, rotation restored. No successful image recognition claimed.

## 0.1.14/code17 — ML Kit text → Super VL → reviewed actions
AI-01/INK-03/UI-02/SYS-04: remove experimental model/image-test screens, native test endpoints and APK fixtures. Use local ML Kit text with SuperVL free/text-v3.1, existing encrypted key and enabled flag; migrate old model setting. Preview text/provider notice before every send; return unchecked, editable suggestions to existing atomic Save selected. Preserve ink, records, layouts, missing-field/item review and undo. Accept clear tmrw/tomo/a/p shorthand; deterministic literal-clock and duration checks reject altered times/arithmetic. One live text request returnedHTTP200 but shifted a clock; drafts restored/no records saved, guards added offline/no remote retry.38 automated checks, clean analysis, fresh ARM32 build/in-place install; both orientations inspected and rotation restored. Evidence/remaining limits in docs/RELEASE.md and INK_REVIEW.md.

## 0.1.15 — GitHub app updates
SYS-05/DEV-01/UI-02: configurable public release source, manual/opt-in quiet daily checks, notes, explicit checked APK download and Android user-approved installer. Validate source/hash/package/version/signing identity/minSdk/ARM32; restrict redirects/provider cache. Preserve data/key/Photo Wall; calendar integration excluded. Portable CI/JDK, pinned actions, doc-only build exclusions.43 Flutter/4 native-policy checks pass; native build/install verified, activation in docs/OTA_UPDATES.md.

0.1.15 activation: public main and stable signed release published (https://github.com/preetham-salehundam/homeboard-next/releases/tag/v0.1.15); uploaded digest/size exactly match installed APK. Device anonymous latest-release check now200/up-to-date0.1.15 with actual successful-fetch timestamp; initial404 was truthful. Landscape/portrait inspected, rotation restored, app error capture has no entries. CLI workflow scope explicitly approved; cloud run in progress: https://github.com/preetham-salehundam/homeboard-next/actions/runs/52815508479. Full native newer-version download/install remains pending, not implied by same-version checking.

## 0.1.16 — Display/USB backups
SYS-06/SYS-04/MEDIA-01/UI-02: local folder archives for records/ink/photos/layouts, verified first/manual/daily/pre-update/pre-restore snapshots and retention. Strict bounded ZIP/photo integrity/path checks; confirmed atomic revision-safe restore with pre-restore backup and undo. No API keys, Mac/cloud copy or silent data replacement.48 Flutter/4 native-policy checks; device evidence/remaining recovery limits in docs/BACKUPS.md.
