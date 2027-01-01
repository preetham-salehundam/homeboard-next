# Architecture and future API

Flutter rendering/UI → validated BoardService → BoardRepository → native MethodChannel adapter → AtomicFile app-private JSON snapshot. Save is atomic and guarded by expected revision. Changes publish after successful persistence; failed reads protect existing data. No storage writes from Flutter widgets. Future UI, phone commands, sync and AI must call the same service operations. No LLM IDs or SQL. A new transport must validate/authenticate before invoking this domain boundary.

No server/listener, ports, embedded credentials, pairing secrets or network-discoverable API is enabled. Future transport must be opt-in, encrypted, authenticated, revocable, bounded, with conflict/replay control and explicit on-device pairing. It is not currently reachable from a phone. This code provides the reusable domain boundary, not a pretend network API.

Dart files: domain.dart (models, validation, persistence boundary, placement engine), main.dart (theme/shell/board/editors), ink.dart (canvas/selection/revision checks/review), photo_wall.dart (privacy/slideshow). Android MainActivity.kt: single-threaded AtomicFile read/write and revision comparison, public settings intents, bounded SAF photo copies into private files, English MLKit19 adapter. Native calls never log keys/records/ink. INTERNET permission supports user-triggered ML Kit model download and explicitly enabled Kimi cropped-image/text OpenRouter calls; no other cloud service is connected.

Photo import copies originals, <=30 images per selection, <=30MB each, validates decodability, and cleans partial imports on failure. App photos remain local. Original ink persists at stroke completion and stays after text conversion. Recognition results are ignored after revision changes. English first; drawings remain drawings unless explicitly selected. Runtime model accuracy/ABI/offline tests are required.

JSON is appropriate for this small prototype; large household datasets, durable audit/undo, database migrations, photo removal and other credential-backed integrations remain future work. Existing HomeBoard database/keys/layouts are never read or changed.

0.1.2 adds backward-compatible snapshot fields photoIntervalSeconds (default30, allowed0/10/30/60/300;0=Off) and listDensity (defaultcompact). Shared BoardService validates settings; no direct widget storage writes. Slideshow re-arms only on interval/photo-count change or manual skip, and cancels while Off/disposed. No additional network capability or dependencies.

0.1.3 filledPreview is session-only BoardService view state, not a snapshot field. sampleBoard(now, filled: true) returns deterministic fictional data; all mutation guards remain active. No schema/native adapter/API change.

0.1.4 delivery tools remain outside APK: read-only CI tests/builds unsigned ARM32 candidates; explicit Mac updater validates signed APK against the installed package/version/certificate before adb install-r. No open listener, app credential or cloud key upload. Emulator profile is a plan, not a firmware clone. See DELIVERY.md.

0.1.5: BoardData schema1 adds backward-compatible typed inkReview entries with original stroke references and added record receipts. BoardService atomically validates/creates selected records and receipt state; immutable source IDs and saved statuses prevent accidental repeats. Ink/draft persistence serialized without blocking pen movement; cancel/revision checks ignore late recognition. OpenRouterBridge uses a separate worker/fixed HTTPS endpoint and Keystore-encrypted app-private credential preferences, not board JSON or build config. Exact free GLM model, no paid fallback, bounded structured text-only requests. See INK_REVIEW.md.

0.1.7 native HTTP errors cross the bridge only as allowlisted diagnostics (never raw error text/body/identity). GET/key returns only bounded numeric free-request counters. No key/model/policy or BoardService changes; see OPENROUTER_DIAGNOSTICS.md.

0.1.8 permits only pinned GLM5.3free and Flint1.1free native IDs. Flint requests json_object with schema in instruction, because its endpoint lacks JSON-schema enforcement; same readCloudDrafts validation/domain boundary. Existing model preference preserved; no alias or arbitrary model entry.

0.1.10 native aiSampleTest accepts only two NVIDIA IDs and owns fixed fictional inputs/date. aiExtract still excludes those IDs. Lightning forced reporting-function arguments and SuperVL JSON response both feed readCloudDrafts, never execute actions or write BoardService. Separate AI worker/shared request caps; no key returned. Test page has no repository/service reference.

0.1.11 aiSampleTest permits fixed-fixture GLM as well as the two test-only NVIDIA models. Explicit isSample flag controls extra ambiguity instructions, so household GLM prompt/preferences remain unchanged. No arbitrary text/date/image accepted by sample endpoint.

0.1.12 native SuperVL sample branch loads runtime JSON prompt asset; ordinary household request path unchanged. Test-only Gemma IDs use json_object/schema instruction and existing strict local validator; never ordinary household aiExtract. Native test inputs/reference date stay fixed. Valid and rejected synthetic outputs retained in diagnostic report; no keys/model reasoning.

0.1.13 native aiSampleImageTest accepts no arguments, reads one bundled generated fixture, uses multimodal user content and strict passages+items schema on SuperVL only. No original ink, image picker, arbitrary path/bytes or board access. One attempt per process, explicit diagnostic page, shared worker/caps/secure credential/HTTP transport. Local expected values are used after response only; raw transcription also tested against unchanged field guard. No save/domain writes.

0.1.14 removes aiSampleTest/aiSampleImageTest/aiInspect/aiStorageCheck channel methods and all comparison/image-test runtime code. Native aiExtract accepts only recognized texts/date/offset, pins SuperVL free with text-v3 prompt, migrates old model only and keeps sealed key/enabled flag. Both UI callers use shared preview wrapper before sending; local validation plus explicit selected BoardService commit creates records atomically. Archived fixture/v2 prompt are docs-only, not APK inputs. No image payload/tool mode/provider fallback or automatic model action remains.

0.1.14 finalcode17: readCloudDrafts also binds proposed starts to literal numeric source clock values and checks an unambiguous stated duration against end-start; mismatch rejects the whole replacement and keeps previous drafts. Shared error UI gives a local passage number without source content. Prompt text-v3.1 forbids applying utc_offset_minutes to local clock values.

0.1.15 app_updates.dart/native AppUpdates use separate update executor/preferences/cache, no board/AI-key access. Actual Java UpdatePolicy shared with host guards. HTTPS public release metadata cached natively; no caller candidate URL/path. Revalidate source/hash/package/version/certificate/ABI before restricted FileProvider installer. Explicit user permission/install; app startup/hourly timer with native24hour gate. Details in OTA_UPDATES.md.

0.1.16 BoardBackups reads consistent snapshots under shared AtomicFile lock and streams local SAF ZIP archives with indexed original photos/SHA manifest; no cloud/credentials. Actual Java BackupPolicy enforces archive entry names. Native restore stages immutable UUID photos; Dart validates then BoardService.restoreBackup atomically rebases only an unchanged revision after confirmation and verified current backup. No widget/native direct database restore. Startup/hourly quiet backups,24hour gate, pre-install backup and active-save guard. Details/limits in BACKUPS.md.

0.1.18 user refinement: configured/enabled review sends recognized text directly via extractWithSuperVl; no repeated send dialog. Settings retains opt-in and text/provider notice; all resulting mutations still require reviewed Save selected and shared domain validation. Paid image diagnostics are temporary signed instrumentation with fixed fictional assets, no board read/write or credential return, not a runtime bridge/model expansion.

0.1.19: ink_image.dart renders bounded PNGs from original strokes and validates strict image envelopes without repairing model times. Enabled InkEditor→aiExtractImage→native PNG checks/Kimi Low→readKimiImageDrafts→unchecked drafts→reviewed BoardService commit. Whole-image original source identities retained across multiple passages; overlapping partial re-extraction blocked. Native old model migration keeps sealed key/enabled flag. See KIMI_IMAGE_REVIEW.md for current JSON/security/cancellation contract.

0.1.21 AI-01/INK-01/03/UI-02/SYS-04: user-approved60min/next-occurrence defaults generated by Kimi with explicit local clock context; locally reject inconsistent defaults. Preselected review/Save all/subset, Select/Deselect all/direct row delete/Clear. Expanded original-coordinate pad scrolls with reserved-gutter draggable scrollbar, Move/Write and More space.66 host checks pass; current spec/evidence KIMI_IMAGE_REVIEW.md and RELEASE/status.

0.1.22 historical regression — REJECTED assistant assumption, superseded by explicit-save0.1.23: automatic result creation was removed. No prior claimed authorization in this historical entry is valid.

0.1.23 AI-01/INK-03/UI-02/SYS-04 correction: user requires explicit Save all/selected, not auto-save. Read/Organize prepares preselected drafts only. Valid items (including grocery arrays) need no extra review dialog. Existing saved records/ink/receipts unchanged. Current spec KIMI_IMAGE_REVIEW.md.

## 0.1.24 persistence and bounded rendering

BoardData uses explicit Map<String,List<Placement>> and List<Placement> immutable factories: nested type inference previously produced List<dynamic> and blocked valid layouts before repository.save. Regression coverage serializes through JSON, performs later writes/reload/Undo/restore and invokes real UI drag. Optional photoFit has values fit/fill, defaults fit for old snapshots, is copied/serialized/validated in Dart and accepted by native backup creation. Backup schema remains1 with backward-compatible optional input. No listener or cloud/data migration. Full agendas remain while a fixed seven-day navigator changes focus; layout presets only call existing saveLayout after explicit confirmation. Long image bounds are preflighted locally; no API splitting/fallback.

## 0.1.25 navigation-only additions

MonthCalendar reads BoardData and changes only BoardHome focus via onSelect. Calendar uses a month grid; Planner retains weekPanel and todayPanel. Month dates use calendar constructors to avoid24-hour DST arithmetic and clamp month ends. No persistence or calendar-account API is added. Native MediaShortcuts accepts only youtube/youtube_tv IDs, constructs fixed HTTPS ACTION_VIEW/BROWSABLE intents restricted to org.mozilla.firefox, and handles missing/restricted Firefox honestly. No arbitrary URL argument, WebView, chooser fallback, new permission or credential access. Handwriting AI moves within Settings without changing Keystore/config/extraction code.
