## Current0.1.25

MonthCalendar and media_shortcuts Flutter components plus native MediaShortcuts allowlisted Firefox intents. MainActivity handles missing/restricted browser; no new dependency or permission. Main dock removes AI/Weather; secured Handwriting AI stays in Settings.85 Flutter tests,4 policy checks and clean analysis; standard ARM32 build/install succeeded. Device checks intentionally incomplete at user-requested shutdown; see NAVIGATION_0.1.25.md before claiming native completion.

# Implementation and verification

Automated checks: atomic publish on save/failure/reload/undo, event validation/order, preview isolation, collision-safe placement across orientations, timestamped ink roundtrip, landscape large task dialog save, portrait layout, all busy-day events present, Photo Wall absence of household widgets. Flutter analyze and target-device evidence belong in RELEASE.md/status.json, not inferred from source.

Device verification plan: assembleDebug and optimized ARM32 release APK, confirm ABI/manifest, install alongside old apps, launch, inspect1920x1080 framebuffer screenshot, task editor/keyboard/real save/restart, sample-preview rendering, photo privacy and Back/restart, vector ink persistence, portrait rendering without changing persistent density/rotation settings. Recognition/model/offline and actual imported-photo slideshow should be tested separately and labeled pending unless exercised. Boot test only after explicit user launcher selection. No reboot or automatic default change.

0.1.1 executed results: see RELEASE.md and artifacts.11 tests, clean analysis, standard debug/release builds, target dashboard render and week controls, real3-photo import/manual+timed slideshow/privacy Back+restart/confirmed return. Remaining physical portrait/drag/ink/boot/soak checks stay pending.

0.1.2 verification: automated settings compatibility/validation, controls wake/fade/Off, no pair-height holes and selectable list density with48dp targets. Executed:14 Flutter checks passed, clean Dart analysis, standard debug/release Gradle builds. Device screenshots inspected for all three densities, independent week columns and opaque/idle Photo Wall controls. At10s interval image changed over18.28s; Off image stayed unchanged over17.73s and persisted across force-stop/relaunch with household headings absent. Full evidence and remaining limits in RELEASE.md.

0.1.3:17 automated checks passed, clean Dart analysis. New checks verify105 deterministic events with hourly coverage on all7 dates,24+24 list items/10 notes, no preview writes, and scroll reachability of Sunday final event plus every lazy-list end at1920×1080 and1080×1920 test viewports. Standard debug/release builds succeeded; actual target landscape and portrait screenshots/internal scrolling verified. Temporary rotation locks restored to prior values; complete evidence and layout capacity limits in RELEASE/status.

0.1.4: fixture-only redundant day labels removed; prepared workflow YAML parses, Python updater guard tests pass. 17 Flutter/3 updater tests and analysis passed. Standard signed debug/release and unsigned CI-candidate Gradle builds succeeded. Local updater check/install verified0.1.3→0.1.4; unsigned candidate rejected before device access; native clean-title screenshot inspected. No GitHub remote/release or matching AVD exists; do not claim hosted CI or emulator execution. See DELIVERY.md and RELEASE.md.

0.1.5:28 Flutter checks pass, including new grouping/parser/strict AI output validation, atomic mixed save/failure/undo/reload, duplicate-source prevention, missing/stale sources, split/combine, cancellation and writing during persistence; both orientation layouts use Inter. Dart analysis clean; standard ARM32 debug/release build successful. Native preliminary0.1.5 reading/secure-storage checks are recorded in RELEASE; live provider results remain pending.

0.1.6:29 Flutter tests passed, Dart analysis clean; standard debug/release Gradle build succeeded31s/118tasks. Checked updater installedcode7 overcode6 with matching identity; ARM32-only APK inspected. Actual1920×1080/1080×1920 writing and review screenshots plus editable Tennis/start6PM/missing-day/end dialog inspected. Rotation settings restored. Process-filtered Flutter/AndroidRuntime error capture empty. Existing ink kept; no review records committed during target checks. Live OpenRouter key/inference still pending; see RELEASE/status.

0.1.7 regression-first HTTP classification tests:3 failures reproduced, then32 total Flutter tests pass and Dart analysis clean. Native build and live result evidence tracked in OPENROUTER_DIAGNOSTICS.md; no provider success inferred from fixtures.

0.1.7 native/live evidence: checked installcode8; encrypted key GET/key HTTP200,0used/1000remaining; controlled extraction HTTP429 upstream-provider category with5s retry hint. Full32 tests/analysis/build pass. No successful inference claimed. User ink/records/checkbox state preserved; see OPENROUTER_DIAGNOSTICS.md.

0.1.8 missing-model regression reproduced before implementation;33 full Flutter tests pass, including explicit model save/key preservation. Analysis clean after test style fix; native build/device/provider outcomes recorded separately in RELEASE and OPENROUTER_DIAGNOSTICS.

0.1.10:38 Flutter tests pass; dummy isolation, strict validation/semantic checks and rejected-output evidence tested with host fixtures. Dart analysis clean; standard native build succeeded30s/118tasks. Device/live comparison details in NEMOTRON_DUMMY_TESTS.md; no model-quality claim from mocked replies.

0.1.11:39 full Flutter tests pass, analysis clean, including absent GLM-button regression then model-only one-call/no-retry behavior. Two native NVIDIA routes returned HTTP200 on dummy fixtures but were locally rejected; no success score inferred. Saved actual JSON/manual comparison in docs/results/; one GLM follow-up requested.

0.1.12:43 local tests pass; missing grocery/model controls reproduced before changes. Runtime prompt hand-authored examples validated against actual local contract/date arithmetic; saved rejected outputs replayed and still rejected. No SuperVLv2 call. Gemma one-shot actual results kept separate. Analysis clean; standard offline Gradle ARM32 build/in-place device evidence in RELEASE/status.

0.1.13:47 cached tests passed, new image diagnostic first failed absent implementation; independent semantic/reading fixtures and source/field/no-retry/no-save checks. Dart analysis clean. Final standard offline Gradle debug/release build31s/118tasks after correcting native message construction. Actual ARM32 APK/fixture hash and in-place version14 signing continuity verified. One authorized generated-image inference returnedHTTP503, no output/score; no retry. Landscape/portrait result inspected, rotation restored and app-process error capture has no entries. See SUPER_VL_IMAGE_TEST.md.

0.1.14:38 retained offline regressions pass, analysis clean, final standard ARM32 debug/release build29s/118tasks. Explicit time/duration failure reproduced before guard fix. Actual production request oncode16 returned200/schema-valid with wrong time; review undone, no records saved; finalcode17 now rejects that mismatch offline and uses revised no-offset prompt. No further inference. Device evidence in RELEASE/status.

0.1.15:43 Flutter checks,4 Python/actual Java-policy checks pass, analysis clean; initial missing-page/policy failures reproduced. Standard offline debug/release56s/118tasks. New ARM32 code18 APK/signing continuity/provider cache scope verified/in-place installed. GitHub/cloud/device activation in OTA_UPDATES.md/RELEASE/status; full future-version installer upgrade pending.

0.1.16:48 Flutter/4 actual-Java-policy checks pass, analysis clean, final standard ARM32 debug/release13s/118tasks. Code19 same-identity in-place install verified. Backups page inspected; native folder picker open awaiting user grant. No actual archive or native restore claim; exact continuation in BACKUPS.md/RELEASE/status.

0.1.19 implementation/validation: see KIMI_IMAGE_REVIEW.md and RELEASE/status.58 tests+analysis clean; actual code22 production image bridge synthetic call200 and strict parser accepted unchanged times; finalcode23 adjusts only clear-review guidance/version. No key returned/household test data mutated. Prompt/image/bounds/domain tests remain ordinary host regressions, not documentation build requirements.

0.1.21 AI-01/INK-01/03/UI-02/SYS-04: user-approved60min/next-occurrence defaults generated by Kimi with explicit local clock context; locally reject inconsistent defaults. Preselected review/Save all/subset, Select/Deselect all/direct row delete/Clear. Expanded original-coordinate pad scrolls with reserved-gutter draggable scrollbar, Move/Write and More space.66 host checks pass; current spec/evidence KIMI_IMAGE_REVIEW.md and RELEASE/status.

0.1.22 historical regression — REJECTED assistant assumption, superseded by explicit-save0.1.23: automatic result creation was removed. No prior claimed authorization in this historical entry is valid.

0.1.23 AI-01/INK-03/UI-02/SYS-04 correction: user requires explicit Save all/selected, not auto-save. Read/Organize prepares preselected drafts only. Valid items (including grocery arrays) need no extra review dialog. Existing saved records/ink/receipts unchanged. Current spec KIMI_IMAGE_REVIEW.md.
