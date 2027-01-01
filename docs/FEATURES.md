## Current0.1.25 navigation

UI-07/AI-01: AI and Weather removed from the shared dock; secured AI setup is under Settings > Handwriting AI. CAL-01/CAL-11: user selected distinct month Calendar and week Planner, both with complete day agendas and no record writes on navigation. MEDIA-03: real explicit Firefox shortcuts to YouTube and YouTube TV using fixed native allowlisted IDs; browser launch, account sign-in and playback have separate verification scopes. See NAVIGATION_0.1.25.md.

## Current0.1.24 QA fixes

HOME-01/03/SYS-04 typed layout save/reload/restore fixed in code and host UI regressions; HOME-02/CAL-11 fixed seven-day navigator with complete scrolling agendas; UI-02 separate edit strip and explicit content-focused orientation preset; MEDIA-01/02 persistent/backed-up Photo Fit/Fill; CLK-01 clear Now/Agenda labels; SYS-05 accurate ahead-of-public-release wording; INK-01/03 pre-upload long-page guard and inline partial-batch warning. Historical QA findings below describe0.1.23; current hardware/build evidence is in QA_FIXES_0.1.24.md.

## Historical0.1.23 QA notice — resolved in0.1.24

HOME-01/03/SYS-04: native drag/resize saving is **BROKEN** (QA-10), despite passing placement-engine tests; valid layouts throw a typed collection error before persistence. UI-02 edit strips also obscure headings (QA-09). SYS-06 synthetic native backup/delete/restore passed, excluding photos/custom layouts/USB failure. Current feature-by-feature evidence, gaps and prioritized improvements: [QA report](QA_2026-12-31.md). No new production APK or fixes in this audit.

# Feature register

- HOME-01/03: six panels (legacy five-panel layouts remain valid), touch drag/drop with atomic collision-aware relocations, independent persisted orientation layouts; selected-only resizing. Panel deletion/widget gallery from the older app not ported.
- HOME-02 / CAL-11: large focus-day agenda, seven compact day cards with every event and its time or All day, content-sized day cards and internal week scrolling. Tap another day to focus, Today resets, week arrows navigate. No shrinking or count-only truncation.
- CAL-01: local appointment create/edit/delete, explicit start/end or all-day, detail/location, chronological lists and a month calendar with complete selected-day agenda. Recurrence/timezone conversion/account synchronization planned.
- TASK-01/02/03: local task/grocery add/edit/check/delete and notes. Custom named lists, planned dates, inbox/overdue and recurrence not ported yet.
- INK-01/02: persistent timestamped strokes, expanded vertically scrollable original-coordinate canvas, pen/stroke eraser, rectangular selection, session undo/clear. Native English ML Kit candidate recognition adapter and model download. Existing one-phrase target reading verified; broad batch accuracy/offline inference remain unverified.
- INK-03 (0.1.5): write-all/selection recognition into persistent review drafts, manual Split/Combine/type/field corrections, reviewed grocery boundaries and atomic Save selected. Optional OpenRouter type/field suggestions are editable, never automatic records; added sources tracked to prevent repeats. Original ink retained.
- INK-04: opt-in auto text from original app not ported; explicit recognition only here.
- MEDIA-01/02 / CLK-01: real local photo picker/import, configurable slideshow (default 30 seconds), clock/day/date, persistent photo privacy mode. No bundled fake photos. Missing/invalid photo states explicit. PIN and external albums planned.
- UI-01/02/07: Nightboard palette approved; Modern light and Buckeye alternatives; bundled Inter; native vector icons; large editors; nine current labeled actions (AI/Weather removed at user request), plus Photo Wall. Device screenshots and interaction checks tracked separately from implementation.
- SYS-01/02/04: Android HOME candidate, keep-awake when visible, local atomic snapshots/revision checks/session undo, Android/developer/Home settings via public intents. User chooses launcher; boot/reboot verification pending.
- MOB-01/02: shared validated domain service/repository available to future adapters. Network listener disabled/not implemented; authenticated encrypted revocable pairing transport planned.
- AI-01: optional OpenRouter Kimi cropped-original-image/edited-text extraction and encrypted on-device personal-key setup. Strict local validation and explicit Save all/selected; one known synthetic native image success is recorded, broad handwriting accuracy remains PARTIAL. Voice/generic command assistant remain unconnected.
- WTH-01/02, AI-02, SYNC-01/02, REM-01/02: not ported to this app. Original HomeBoard unchanged. No keys copied, fake sync or microphone diagnostics.

Statuses and actual verification are in status.json and RELEASE.md.

## Historical mockup directions (superseded by 0.1.1 delivery)
HOME-02/03 / CAL-11 / UI-02: user selects Option A compact week cards with smaller day/date labels; requests a distinct Notes panel directly beneath Today. Notes add/edit/overflow and independent saved layouts must be preserved when implemented. Full-dashboard mockup in progress; installed layout unchanged.

HOME-02 / UI-02/07 / CLK-01: latest landscape visual direction consolidates global time/day/date/week controls and Photo Wall into the menu bar and removes the global header to increase content height. Mockup under review; preserve action order and accessible targets.

## 0.1.1 delivery
HOME-02/03 / CAL-11 / CLK-01 / UI-02/07: approved seven-day Option A dashboard, separate Notes below Today, current clock/date in focus panel, week controls in week header, no global header and centered content-sized dock plus Photo Wall. Existing records and saved custom layouts preserved. MEDIA-01/02: add three generated HD scenic samples and verify real picker/import/slideshow/privacy. Tests11 passed; build/device evidence is recorded in RELEASE.md.

## 0.1.2 Photo Wall and spacing
MEDIA-01/02: translucent idle controls become opaque on touch, fade after8 seconds; first touch wakes controls, actions require an awake tap. Persistent auto-rotate Off/10/30/60/300 seconds. Clock/date and privacy remain. CAL-11/UI-02: independently stacked content-sized week columns remove pair-height holes; Sunday stays full-width. TASK-01/02/UI-02: Compact48dp/Comfortable56dp/Spacious64dp list rows and12/16/20dp insets, same17sp text, minimum48dp actions. List spacing persists on real board; preview changes are session-only.

## 0.1.3 filled preview
HOME-02/03 / CAL-11 / TASK-01/02 / UI-02: opt-in deterministic filled sample week,105 events (14 hourly7AM–8PM plus one all-day per day),24 groceries,24 tasks and10 notes. Uses existing rendering/layout/scrolling and preserves lighter sample. Marked read-only; no records/settings writes. This is a MOCK dataset for visual load checks, not calendar sync or real household records.

## 0.1.4 label cleanup and delivery
CAL-11/UI-02: remove redundant weekday text from fictional filled sample titles, preserving IDs/times/real records. SYS-05: explicit Mac/ADB APK upgrade command, check-only default; package/ABI/signature/version guards. DEV-01: GitHub Actions candidate workflow prepared, cloud execution pending repo. DEV-02: target emulator profile/plan documented, not created or booted; separate debug ABI still needed. In-app OTA/polling/silent deployment not implemented. See DELIVERY.md.

INK-01/02/03 / UI-02 / AI-01: Scribble-only A/B/C raster mockups and text-to-field extraction architecture proposed. MOCK UI / PLANNED parser and opt-in OpenRouter adapter; no source/integration/model changes. Existing conversion currently copies full recognized text into title with unset times. See SCRIBBLE_OPTIONS.md.

INK-01/02/03 / UI-02 / AI-01 multi-item continuation: two write/review frame mockups and explicit grouping/correction/selected-save proposal. No per-line recognition requirement, no assumption that one line equals one item. Mixed batch domain operation/group-to-source mapping/dedup not implemented.

## 0.1.5 approved batch flow
INK-01/02/03 / UI-02 / SYS-04: paired writing/review direction approved and implemented. AI-01: encrypted personal OpenRouter key and pinned free GLM5.3 structured extraction client implemented; provider accuracy/latency unverified until a real key is configured and tested. No in-display LLM, voice or generic command assistant claimed.28 tests pass; target evidence in RELEASE.md. INK_REVIEW.md supersedes earlier mock-only batch statements.

## 0.1.6 review refinement and target checks
INK-01/02/03 / UI-02 / AI-01: content-sized review tray and confirmed Use OpenRouter refresh for existing drafts.29 host tests pass; target writing/review/edit inspected in both orientations, original ink retained and temporary rotation restored. Software-backed encrypted storage round trip verified. Live provider extraction awaits key entry; not claimed as verified. See RELEASE.md.

0.1.7 AI-01/INK-03/SYS-04: accurate bounded HTTP failure categories/retry advice and read-only key/free-limit status. Provider success remains separately verified; see OPENROUTER_DIAGNOSTICS.md.

0.1.8 AI-01/INK-03: explicit pinned Flint1.1free choice, preserving GLM/key settings. Flint JSON-mode replies face the same strict local validation/review; account policy save and live output are separate gates.

0.1.9/0.1.10 AI-01/INK-03/SYS-04: isolated dummy-only SuperVL/Lightning comparison, ten fixed cases, local validation/semantic checks and bounded rejected-synthetic-output evidence. No real-data NVIDIA integration or image upload.

0.1.11 AI-01/INK-03/SYS-04: saved synthetic SuperVL/Lightning outputs/manual findings; one-shot GLM choice in dummy-only comparison. No automatic calls/retries, household changes or NVIDIA production integration.39 host tests pass; provider outcome is separate.

0.1.12 AI-01/INK-03: offline SuperVLv2 runtime prompt/examples; beverage/snack grocery fallback; preserve uncertain OCR and manual review. Gemma free IDs allowed only in fixed dummy tests, baselinev1; user authorized one call each, no NVIDIA/GLM retries. Prompt efficacy remains unverified.

AI-01/INK-03 evidence update on same0.1.12 APK: one subsequently authorized SuperVLv2 known-dummy call passed actual batch validation/10of10 checks in9.47s. General/unseen-data accuracy and real-data integration remain unverified; manual review preserved. Separate raw response/comparison saved, no other-model request.

0.1.13 AI-01/INK-03/SYS-04: fixed generated handwriting-image diagnostic only. Explicit one-shot SuperVL route accepts no caller inputs, preserves household image prohibition, key/model/data and current validator. Separate image transcription/semantic checks/raw-guard result. Live evidence tracked in SUPER_VL_IMAGE_TEST.md.

0.1.13 measured outcome: one image requestHTTP503, no model output; no quality claim.47 offline tests/clean analysis/fresh Gradle build/checked device install; actual result screen inspected in both orientations. Household image integration remains PLANNED.

## 0.1.14 current AI-01 / INK-03 / UI-02 / SYS-04
ML Kit recognition → explicit recognized-text preview → SuperVL text-v3 structured suggestions → reviewed Save selected. Experimental app test UI/endpoints/assets removed; archived results retained. SuperVL replaces old model setting with key/enabled flag intact. Both batch/single edit use preview, local source/field validation and existing atomic domain actions; no auto-execution/images/retries. IMPLEMENTED,38 offline checks pass; actual build/device status in RELEASE/status.

0.1.14 finalcode17 evidence:38 retained offline checks, clean analysis, fresh ARM32 build/in-place update. One real text request reachedHTTP200 but shifted a clock value; drafts restored/no records saved. New deterministic literal-time/duration checks reject this offline; v3.1 adds explicit no-time-zone-conversion rule. No remote retry. Real handwriting/time ambiguity remains user-reviewed.

0.1.15 SYS-05/DEV-01/UI-02: public GitHub stable-release checks, opt-in quiet daily checking, explicit bounded APK download/hash/package/version/certificate/ARM32 checks, Android install-permission/installer flow. Preserve core records/preferences/Photo Wall.43 Flutter/4 host policy checks, analysis/build/install pass; actual activation in OTA_UPDATES.md/RELEASE/status. Calendar integration excluded.

SYS-06/SYS-04/MEDIA-01/UI-02 (0.1.16): local SAF-folder archives with board/original ink/photos/settings/layouts, manual/daily/pre-update/pre-restore snapshots, read-back verification, retention and validated atomic restore. No Mac/cloud copy or API-key export.48 Flutter/4 native-policy checks pass; device folder/roundtrip evidence tracked in BACKUPS.md/RELEASE/status. Unreadable-primary-store direct recovery remains planned.

0.1.17 INK-01/03,UI-02,SYS-04: exact writable-surface frame; confirmed visible-review clearing with persistent added-source receipts. Host clear/undo/persistence checks and both-orientation hardware rendering VERIFIED; no destructive household test.

0.1.18 AI-01/INK-03/UI-02/SYS-04: enabled recognition/Organize/Extract fields send text directly without a repeated send prompt. No auto-save or cloud ink in production; errors retain local drafts. Offline mocked behavioral regression verified.

0.1.19 AI-01/INK-01/03/UI-02/SYS-04: default Kimi image review IMPLEMENTED,58 host regressions/native production synthetic HTTP200 VERIFIED; broader handwriting remains PARTIAL. Tight padded stroke-only PNG, strict passages/items JSON, unchanged model time values, shared batch duplicate guards, existing reviewed atomic save. Off mode retains MLKit. KIMI_IMAGE_REVIEW.md is current spec.

0.1.21 AI-01/INK-01/03/UI-02/SYS-04: user-approved60min/next-occurrence defaults generated by Kimi with explicit local clock context; locally reject inconsistent defaults. Preselected review/Save all/subset, Select/Deselect all/direct row delete/Clear. Expanded original-coordinate pad scrolls with reserved-gutter draggable scrollbar, Move/Write and More space.66 host checks pass; current spec/evidence KIMI_IMAGE_REVIEW.md and RELEASE/status.

0.1.22 historical regression — REJECTED assistant assumption, superseded by explicit-save0.1.23: automatic result creation was removed. No prior claimed authorization in this historical entry is valid.

0.1.23 AI-01/INK-03/UI-02/SYS-04 correction: user requires explicit Save all/selected, not auto-save. Read/Organize prepares preselected drafts only. Valid items (including grocery arrays) need no extra review dialog. Existing saved records/ink/receipts unchanged. Current spec KIMI_IMAGE_REVIEW.md.
