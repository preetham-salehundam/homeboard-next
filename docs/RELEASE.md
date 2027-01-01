# Release0.1.25/code29 — Navigation, month Calendar and Media

User requested AI moved into Settings, Weather removed, and distinct Calendar/Planner (explicitly month/week). Added fixed Firefox YouTube/YouTube TV chooser with native allowlisting/errors. No database/schema, saved layout, credentials or OS/default-launcher migration.85 Flutter +4 host policy checks pass; analysis clean. Standard offline Gradle debug/release33s/118tasks, ARM32-only. Matching-signature code29over28 installed.

Native landscape month/dock/AI settings and YouTube→Firefox checked. User requested wrap-up/shutdown before YouTube TV, portrait and fresh Planner screenshot verification; these remain pending. ADB shutdown returned Done. [Current handoff and exact evidence](NAVIGATION_0.1.25.md). No live model call, household mutation or new GitHub APK Release.

# Release0.1.24/code28 — Fix QA findings

Typed immutable layout persistence fixes native drag/resize/restore; separate edit strips, fixed seven-day navigation, explicit content-focused orientation presets, persistent Photo Fit/Fill, clear Now/Agenda and ahead-of-public-release wording. Partial handwriting save warns inline; very long padded ink bounds ask for smaller selection before upload. Explicit Save only remains mandatory. No automatic layout migration, model/prompt/provider change or extra API call.

78 Flutter +4 host native-policy checks pass; analysis clean. Standard offline debug/release42s/118tasks, ARM32-only. Actual landscape/portrait drag/resize, restart, explicit presets, filled-week rendering and custom-layout backup/restore passed on isolated QA package. Checked same-identity code28over27 installed; production Fit/Fill/restart/privacy and live GitHub wording verified, original household records/layout/key/settings preserved. Rotation restored and QA package/folder removed. Exact APK hash, screenshots, scope and remaining integration gates: [QA fixes](QA_FIXES_0.1.24.md). Public stable remains0.1.15; no new release uploaded.

# QA addendum — 2026-12-31, installed0.1.23 unchanged

69 existing Flutter checks +2 exploratory UI journeys pass;4 host native-policy checks pass. A newly added isolated regression FAILS: valid layout save throws List<dynamic>/List<Placement> at domain.dart363. Native touch drag and resize reproduce it. Treat layout customization as broken until fixed; engine-only tests missed the save path. Edit-strip heading overlap also reproduced. Separate QA APK built/tested for safe native task/ink persistence and backup/delete/restore. Full scope, screenshots, limitations and cleanup: [QA report](QA_2026-12-31.md). This audit does not deliver a new production version or re-run model benchmarks.

# Release0.1.23/code27 — Correct unwanted auto-save

AI-01/INK-03/UI-02/SYS-04. User clarified that0.1.22 auto-save was a misunderstanding: they wanted Save all enabled without additional review, NOT automatic record creation. Removed auto-save helper and its invocation completely. Read/Organize persists preselected drafts only. Save all/selected is the sole commitInkReview caller in the editor. Valid grocery arrays can use explicit Save all without an extra review dialog; invalid/incomplete items remain blocked. Original ink, current saved records/receipts, defaults, scrolling and settings untouched; no deletion or silent rollback of already-created records.

69 host tests pass, analysis clean. Integration test asserts reading/organizing creates zero records, invalid re-extraction preserves drafts, and records appear only after Save all. New grocery UI regression verifies button enabled with no extra review step and no creation until tap; domain failed-write/duplicate/undo guards remain. Standard offline Gradle debug/release40s/118tasks; ARM32-only package. Checked same-identity code27 upgrade installed over26. No Kimi/API call, actual save or deletion by agent for this correction. Native bridge/model/prompt unchanged. Existing saved items remain, and existing added-source duplicate guards are preserved.

APK artifacts/HomeBoard-Next-0.1.23-armv7.apk SHA256 `bdb342577b4db02ce5f5fb3de7e9b07dc6e1840feb104ec6bee7805a9100c0c3`,23264533bytes. Evidence artifacts/flutter-test-0.1.23.txt, dart-analysis-0.1.23.txt, gradle-0.1.23.txt, update-install-0.1.23.txt, explicit-save-0.1.23.png. Prior auto-save statements below are historical and superseded. Public release/backup limitations unchanged; no original Kotlin/Fujia/OS/launcher work.

# Historical0.1.22/code26 — Rejected automatic-save regression

AI-01/INK-03/UI-02/SYS-04. The assistant incorrectly inferred automatic-save authorization; this behavior was rejected and removed in0.1.23. Historical implementation: explicit Read handwriting/Organize saved complete validated newly returned Kimi proposals through atomic BoardService.commitInkReview, preserving original ink/duplicate receipts. Incomplete/unknown and obvious unsupported recurring/reminder/destructive wording remain pending. No destructive execution or background run/replay. Validated groceries use an opt-in domain path (nonempty/valid array and all existing checks); legacy manual calls retain prior review constraint. All model date/time validation unchanged; no repairs. Read action is renamed from Review. AI-off local MLKit/manual path remains manual.

Success returns to writing when no pending rows remain; reports count and provides save Undo, guarded by saved revision to avoid undoing newer edits. Undo restores proposals without replay.68 host checks pass including actual selected-save domain action without extra inference, guarded Undo path, failed writes/no partial records, grocery validation/duplicate receipts and existing cancellation/layout/scrolling tests. Analysis clean. Standard offline Gradle debug/release40s/118tasks, ARM32-only APK; checked same-identity code26over25 installation retained existing data. No new model call or real household record save by agent; automatic persistence/Undo verified through isolated host fixtures, not production household mutation. Native model/prompt/limits unchanged.

APK artifacts/HomeBoard-Next-0.1.22-armv7.apk SHA256 `3be8a2f525c19cfdc331ef7aedc8ac218685ead51a32a72eaeeff7538984aa6f`,23297301bytes. Evidence flutter-test-0.1.22-final.txt, dart-analysis-0.1.22.txt, gradle-0.1.22.txt, update-install-0.1.22.txt and direct-save-0.1.22.png under ignoredartifacts. Existing pending items not auto-saved on upgrade; user can explicitly process them or use manual controls. Public stable/backup verification limits below unchanged. No OS/launcher/Fujia/microphone work.

# Release0.1.21/code25 — Scrollable ink, scheduling defaults and bulk review

AI-01/INK-01/03/UI-02/SYS-04. See current KIMI_IMAGE_REVIEW.md. Vertically extended original-coordinate pad, always-visible/draggable right scrollbar in separate gutter, Move/Write and More space. User approved60minute default when duration absent and next occurrence of undated start. Native Kimi input now includes local clock; model generates output values, validator rejects wrong defaults without repair. Explicit day/end/duration wins. Same-minute start uses today; default crossing midnight remains manual in existing single-day schema.

New rows preselected; deliberate Save all/Save selected still required. Select/Deselect all, individual trash with confirmation/undo, plain Clear; shared-source duplicate guards retained.65 checks passed oncode24 for defaults/review,66 on finalscrollsource; targeted actual thumb-drag-in-Pen check passed without extra ink. Analysis clean. Standard offline debug/releasecode24 build80s/118tasks, final25 build42s/118tasks. ARM32-only final APK; checked same-signature upgrades24over23 then25over24 with existing records/ink/preferences preserved.

One user-authorized current pending-image refresh oncode24 through the REAL UI yielded validated default dates/durations, all rows preselected and Save all enabled. This sent that requested handwriting image to Kimi and changed pending drafts only; Save all was NOT pressed, no calendar/list records created/deleted by agent. No private content/response copied into public diagnostics; captures stay ignored local artifacts. Actual landscape/portrait screenshots inspected, rotation restored; error capture header only. Source same in25 except scrolling; no extra model request. Delete/cancel/confirm/bulk save exercised in isolated host fixtures, not real records. Current code25 native scroll capture checked separately. Broader recognition/long-term hardware performance unverified.

Final APK artifacts/HomeBoard-Next-0.1.21-armv7.apk SHA256 `e854f127292798eae93091d4540453b1e2231180870f1027ebafb8305771a26b`,23264529bytes. artifacts/gradle-0.1.21.txt, update-install-0.1.21.txt, abi-0.1.21.json, flutter-test-0.1.21.txt, dart-analysis-0.1.21.txt, scrollbar-test-0.1.21.txt. Code24 defaults captures review-defaults-0.1.20.png and review-defaults-portrait-0.1.20.png, runtime-0.1.20.txt. Final scroll capture scroll-canvas-0.1.21.png. No original Kotlin/Fujia/launcher/density/OS changes. Public stable remains0.1.15; local APK only. External backup/native restore and CI success remain unverified; no Mac/cloud backup copy.

# Release0.1.19/code23 — Default Kimi cropped-image review

AI-01 / INK-01 / INK-03 / UI-02 / SYS-04. User approved KimiK3.2Flash as default and images rather than MLKit→cloud text, with no app time conversion. Enabled Review handwriting/Organize now render original new/selected strokes to a padded bounded PNG, send directly with Low reasoning/concrete JSON examples and strict passages/items schema, reject invalid/stale/inconsistent responses, and retain unchecked editable proposals for existing atomic Save selected. Edited-text extraction uses Kimi; disabled/unconfigured path retains ML Kit/manual editing. Existing encrypted key/enabled flag, records, ink, theme/layout/privacy settings preserved. No per-send prompt, automatic save/retry/paid model fallback or screen/database/photo upload. Current contract and shared source-batch limitations: KIMI_IMAGE_REVIEW.md.

58 final Flutter regressions pass (artifacts/flutter-test-0.1.19-final.txt), plus1 offline check of the actual production response through the new parser. Analysis clean (dart-analysis-0.1.19.txt). Standard offline Gradle initial native debug/release49s/118tasks, final version/guidance rebuild35s/118tasks; ARM32-only final APK and bundled prompt bytes match source. Checked same-identity upgradescode22 over21 then final23 over22; no uninstall/data clear. Finalcode23 differs from live-tested22 only in accurate clear-review guidance and version; Kimi native code/prompt unchanged. Initial cancellation regression exposed an AI-status waiting gap; fixed so Stop review also invalidates setup lookup. Final checks cover crop pixels/padding/bounds, malformed data/AMPM/end/day conflicts, no ML pre-read or send dialog, response cancellation, partial-batch duplicate protection, settings preservation and reviewed selected save.

One newly authorized synthetic image request invoked the ACTUAL minified installed release22 OpenRouterBridge.extractImage under temporary signed instrumentation, rather than the old independent network probe. Invalid PNG rejected before request; existing Keystore key reused without ever leaving native code. Original fictional crossout/grocery image→HTTP200/3.894s, tomorrow4:15–5PM/975–1020 and all3groceries, strict JSON accepted unchanged as unchecked drafts. No BoardService/data read/write in probe; no household upload/record save by agent. Response stored docs/results/kimi-production-image-0.1.19.json; artifacts/kimi-production-validator-0.1.19.txt. Bridge does not expose usage/cost; this call has no invented cost figure. Diagnostic removed; no test fixture/probe entrypoint shipped.

Final native settings model/paid-pricing labels inspected; existing secret field never read/returned. Final Scribble review1920×1080 and1080×1920 screenshots inspected, original rotation restored. App-process AndroidRuntime/flutter error capture28-byte header only. Device left on Scribble with existing content. No original Kotlin/Fujia/OS/launcher/density/data change. Broader handwriting accuracy/long-term device performance and a live UI household upload remain unverified; tests establish host flow plus native bridge behavior, not unattended reliability.

Final APK artifacts/HomeBoard-Next-0.1.19-armv7.apk SHA256 `414f9390dbe8df8a91b421d927414a6bdbbc2838f743741360ae93cf5236f72c`,23264029bytes,code23. Evidence artifacts/gradle-0.1.19-final.txt, abi-0.1.19-final.json, update-install-0.1.19-final.txt, scribble-0.1.19.png, scribble-portrait-0.1.19.png, runtime-0.1.19.txt. Code22 live-test APK retained locally as HomeBoard-Next-0.1.19-code22-armv7.apk. Latest public stable remains0.1.15; current APK installed locally only. Backup destination/first external archive/native restore remain unverified, no Mac/cloud backup copy. No extra model benchmark/retry or GitHub CI success claim.

# Release0.1.18/code21 — Direct enabled smart-review send

AI-01 / INK-03 / UI-02 / SYS-04. User explicitly requested no repeated text-send prompt. Enabled/configured Review handwriting, Organize and passage Extract fields now invoke the shared text extraction helper directly. Settings documents this behavior and keeps the enable switch/provider notice. No automatic record creation, extra native models, cloud ink/image route, retries or household test request. Unchecked editable results, literal-time/duration validation, source receipts, atomic selected save, refresh undo and failure preservation remain.

50 Flutter regressions pass with the direct-send behavior/no-dialog, unchanged native text-only arguments, invalid refresh preservation and explicit selected save/no additional inference checked through mocked channel. Two additional offline checks against saved erroneous paid-image outputs confirm the existing validator rejects both; one further check accepts the correct GPT known-case output as unchecked drafts. Dart analysis clean. Standard Gradle offline debug/release63s/118tasks; ARM32-only APK. Checked same-identity upgrade code21 over20; original data retained. Native Scribble review screenshots inspected1920×1080 and1080×1920; original rotation restored. No app-process runtime errors (28-byte header only). Agent did not trigger live household recognition/extraction/save. Direct-send wire behavior host-verified, not additionally retested with real household content.

APK artifacts/HomeBoard-Next-0.1.18-armv7.apk SHA256 `99c342d6172c4733a6e37b2ecce6b74e6c3f342858a96600d6a669792526f8f9`,23246333bytes. Evidence artifacts/flutter-test-0.1.18.txt, saved-image-validator-0.1.18.txt, dart-analysis-0.1.18.txt, gradle-0.1.18.txt, update-install-0.1.18.txt, scribble-0.1.18.png, scribble-portrait-0.1.18.png, runtime-0.1.18.txt. Latest public stable remains0.1.15; subsequent APKs locally installed only. Backup destination/first real archive still unverified; no backup bytes copied to Mac/cloud.

Isolated newly requested synthetic image tests are documented in PAID_IMAGE_TESTS.md/results. Production model stays SuperVL/text-only. Free image follow-up503; initial paid Gemini/Qwen404, one fresh each after user guardrail change200 but both action plans rejected for semantic/source-index errors. Subsequent same-fixture Sonnet request400/no answer; GPT low-effort request200/4.825s/USD0.0098785 passes all6 known-case checks and existing production validator offline. No Opus call, household image upload or runtime image integration. A later explicitly requested Kimi low-effort call is recorded in PAID_IMAGE_TESTS.md. All results/limits preserved without altering historical attempts.

# Release 0.1.17/code20 — Clear handwriting review and visible canvas

INK-01 / INK-03 / UI-02 / SYS-04. Added confirmed Clear review in the drawer and full writing toolbar. Removes pending drafts and hides added passages while retaining original ink, saved records and duplicate-source receipts. Unsaved ink can be recognized again. Atomic BoardService operation with existing session undo; failure preserves visible drafts. Backward-compatible archived receipt flag survives persistence and validated backup restore.

The exact aspect-fitted writing surface now has a contrasting tonal fill and 2dp accent border. Pointer/painter bounds and stored1200×700 coordinates are unchanged, so existing ink is neither stretched nor cropped. The unused area is visibly outside the canvas, including portrait; full-height portrait writing is not introduced.

50 Flutter tests passed, including clear/cancel/confirm, records/ink preservation, receipt persistence, undo and painter/border bounds. Dart analysis clean. Standard offline Gradle debug/release succeeded57s/118tasks; ARM32-only APK. Checked same-identity code20 upgrade installed over19, no uninstall/data clear. Actual landscape writing/review/confirmation and portrait writing screenshots inspected. Device confirmation canceled deliberately; household review/ink/records retained. Original rotation settings restored. App-process AndroidRuntime/flutter error capture contains only the28-byte log header. No recognition/provider request, microphone or system/launcher changes.

Evidence: artifacts/flutter-test-0.1.17.txt, dart-analysis-0.1.17.txt, gradle-0.1.17.txt, update-install-0.1.17.txt, scribble-writing-0.1.17.png, scribble-review-0.1.17.png, scribble-clear-confirm-0.1.17.png, scribble-portrait-0.1.17.png, runtime-0.1.17.txt. APK artifacts/HomeBoard-Next-0.1.17-armv7.apk SHA256 `d0131d68b12b335a37553fc563338bba908b4ef1a39de43ec8950d13a15159a0`,23262717bytes.

Latest public APK remains0.1.15;0.1.16/17 locally installed only. External backup destination/first real archive still unverified; previous picker was left for user approval, but current screen is Scribble rather than the picker. Do not claim backups exist or overwrite real records for testing. Cloud CI success remains unverified.

# Release 0.1.16/code19 — Local display/USB backups (native folder approval pending)

SYS-06 / SYS-04 / MEDIA-01 / UI-02. Settings > Backups, local SAF folder/USB-only export, all core records/original ink/photos/layouts, read-back SHA verification, manual/daily/retained pre-update/pre-restore archives, bounded path-safe photo staging and explicit validated atomic restore/undo. API keys/Android permissions excluded; archives are plaintext and remain local. No Mac copy, cloud upload, broad storage grant or direct native board replacement.

48 Flutter regressions and4 Python/actual Java-policy checks pass; initial missing restore failure reproduced first. Atomic restore revision/privacy/undo/disk failure, canceled folder/restore, export isolation/no credential fields, malformed records/settings/layouts and actual native archive traversal/duplicates/extra-file guards covered. Dart analysis clean. Final standard offline debug/release build13s/118tasks; ARM32 only, no archives/docs in APK. Checked same-identity updater installedcode19 overcode18; no uninstall/data clear/system/launcher change. Initial feature upgrade preserves data normally; external backup starts after folder approval. Existing Photo Wall/ink/user preferences preserved.

Native Backups page screenshot inspected, DocumentsUI folder picker opened. Folder approval is still pending; no actual backup archive created and no native restore/roundtrip claim yet. Backup APK is locally installed but not yet a GitHub Release. User must choose/grant the destination before first write. Technical format/bounds/retention and unreadable-primary-store recovery limitation in BACKUPS.md. Do not replace household data to test restore; a canceled import preview can verify readability safely. No backup bytes or household records copied to Mac or public source.

APK artifacts/HomeBoard-Next-0.1.16-armv7.apk SHA256 `8e42361f37dee070c4f56a7be72240b194c78d8bc53463c74755f480bf57c4b1`, 23246337bytes. Latest public stable remains0.1.15. Hosted CI from prior activation remains queued, not verified successful. No extra model request.

# Release 0.1.15/code18 — GitHub app updates

SYS-05 / DEV-01 / UI-02. Calendar integration excluded. Added Settings > App updates with public repository source (preetham-salehundam/homeboard-next), manual check, optional quiet daily checking while the app runs, release notes, explicit checked APK download/cancel and Android permission/installer actions. Board records, personal key, original ink, layouts, themes and Photo Wall preserved. No extra model call or launcher/system permission change.

43 Flutter checks and4 Python checks pass, including the actual Java update-policy guards; Dart analysis clean. Native guard/page failures reproduced first. Tests cover explicit source save vs check/download/install, quiet offline handling, no automatic installer, URL/host/version/digest attacks and wrong package/cert/minSdk/ABI/downgrade. Standard offline debug/release final build56s/118tasks, ARM32-only; optimized provider manifest/cache-only XML inspected (resource renamed to res/Po.xml). Checked same-identity upgrade installedcode18 overcode17; no clear/uninstall/stale-APK relabel. Initial device GitHub request correctly reports no public stable release for the new empty repo.

App source/hosted CI/public stable release activation is tracked in OTA_UPDATES.md/status. First public main is an audited snapshot with user-requested personal Git author identity; earlier work-email commits retained only locally. No credential-pattern findings in298 historical blobs or current tracked/untracked source; no keystore/APK/device captures in source. Tracked raster references are generated mockups/default icons, not household captures. Public CI produces unsigned candidates; the installed prototype signing key stays local. Portable JDK/heap settings and real pinned action commits verified, YAML parsed; doc-only changes skip app builds.

APK artifacts/HomeBoard-Next-0.1.15-armv7.apk SHA256 `7192601a6546be509d09eee51c79349e671871cd09def941bc9e173a1df0bbb2`, size23213565bytes. Current prototype identity retained. Full native download→Android installer upgrade to a higher version remains pending a later release and user install-source permission; do not infer that path from host mocks or same-version checking. Current release/source/device checks and CI result are recorded below after activation. No docs-only APK rebuild.

# Release 0.1.14/code17 — ML Kit text → Super VL → reviewed actions

AI-01 / INK-03 / UI-02 / SYS-04. Removed experimental model/image-test screens, native dummy/inspection/storage-test endpoints and bundled test fixtures. Historical image/v2 prompt moved into docs references outside APK; saved earlier outputs remain immutable. Existing local English ML Kit adapter/ink preserved. Smart review now pins SuperVL free with text-v3.1 prompt, migrating old model setting while preserving the same encrypted key and enabled flag. No network call during upgrade/setup save.

Every batch/single-passage cloud request previews recognized text and NVIDIA free-endpoint no-personal/confidential-data notice; Cancel sends nothing. Only text and local date/offset are sent. Returned rows remain unchecked, source-linked and editable. Save selected uses existing validated atomic BoardService commits; original ink, duplicate protection, missing-field checks, grocery review and undo preserved. No model tools/SQL/IDs, auto-execution, images, paid fallback or retries. Common tmrw/tomo forms and explicit a/p clock suffixes accepted; bare7 AM/PM still not guessed.

38 retained cached Flutter regressions pass; clean Dart analysis. Workflow/settings initially reproduced failures; literal8PM→3PM shift reproduced as an accepted error before new deterministic literal-time and duration checks. Final guards reject the shift and wrong90-minute arithmetic, preserve correct values/source text and leave drafts unchecked. End-to-end mocked ML text → cancel/no-send → approved structured suggestion → invalid-refresh preservation → checkbox/Save selected creates an appointment via domain service with original ink and no extra inference. Mocked checks do not establish model accuracy.

One actual production text request on preliminarycode16, using three already recognized pending passages, returnedHTTP200 and locally accepted schema. One clock value was nevertheless wrong; no record was saved. Undo review edit restored all prior drafts before upgrade. This prompted finalcode17 literal-time/duration guards and explicit v3.1 never-convert-by-UTC-offset rule. No further API request, benchmark rerun or raw household response log; v3.1 efficacy beyond offline checks remains unverified. Existing ML Kit recognition was not repeated. Privacy-preserving evidence in results/super-vl-text-integration-2026-12-30.json. Earlier image503 does not contradict successful text transport, nor does HTTP200 prove semantic accuracy.

Final standard Gradle --offline assembleDebug/assembleRelease succeeded29s/118tasks with installed toolchain. APK inspected: armeabi-v7a only, exact v3.1 runtime prompt bytes, no diagnostic image/v2 prompt/docs. Preliminarycode15/16 builds were superseded by newly builtcode17, never relabeled as final. Checked updater verified matching signing identity and upgraded in place, no uninstall/clear/default-launcher/density/firmware changes. Final landscape/portrait review screens inspected (artifacts/super-vl-text-final-landscape.png and super-vl-text-final-portrait.png); all three draft rows and controls fit. Original rotation settings restored (accelerometer1/user_rotation0). App-process Flutter/AndroidRuntime error capture contained only the log header. Device left on restored pending review with zero selected; no inference after final installation. No docs-only rebuild.

APK artifacts/HomeBoard-Next-0.1.14-armv7.apk SHA256 `73f762684992c90a6e49a33c3e287c6a55bd9bdfbe32f6eaf9a56325ba5cee70`; prompt SHA256 `14b0bfb38f06296d7fac4ff445ee31241d890497e5df68d74502092f2216d600`. Development signing retained. Current limitations: ambiguous OCR still needs manual correction, ML grouping may need Split/Combine, source-changed older drafts remain blocked from saving, recurring reminders/sync/phone API remain unimplemented. Broader semantic reliability is not guaranteed.

# Release 0.1.13 — Fixed fictional handwriting image diagnostic

AI-01 / INK-03 / SYS-04. Installed0.1.13/code14 in place; original app/data/preferences and selected household model preserved. Native one-shot image test has no arguments and owns its bundled generated fixture/reference date. No arbitrary user image/text or household ink upload path. Key stays native/Keystore, no automatic test/retry, paid fallback, or save action.

User rejected easy preview before any request; harder generated fixture includes canceled/replacement time, abbreviations and wrapped grocery quantity/size. Exactly one SuperVL request returnedHTTP503; no model output or quality evidence. Stopped/no other inference. Current text-validation shorthand gap is explicit, unchanged. See SUPER_VL_IMAGE_TEST.md and results/super-vl-image-2026-12-30.json; no claim of working household vision integration.

47 cached offline tests pass; Dart analysis clean. Native build syntax correction preceded final successful standard --offline assembleDebug/assembleRelease31s/118tasks. ARM32-only libs, exact PNG asset bytes and checked in-place signing/version update verified. Screenshot actual test/result in landscape and portrait; temporary rotation settings restored. Process error capture contains only log header. Artifacts: flutter-test-0.1.13.txt, dart-analysis-0.1.13.txt, gradle-0.1.13.txt, abi-0.1.13.json, update-install-0.1.13.txt, super-vl-image-{before,result,portrait}.png, image-runtime-errors-0.1.13.txt. No new live UI/dashboard/MLKit/boot/soak accuracy claims. No rebuild solely for docs.

APK artifacts/HomeBoard-Next-0.1.13-armv7.apk SHA256 `947c04a22db663d3f30d7ae2e5183ed981a23b75657b399916e602763719fcce`. Development signing retained; production distribution remains planned. No additional model calls without explicit user request.

# Release 0.1.12 — Offline SuperVL prompt v2 and drink/snack groceries

AI-01 / INK-03 / SYS-04. Installed0.1.12/code13 in place, same identity/key/model/data retained. User asked to refine SuperVL using saved errors without API calls; this was completed offline. A later explicit user request and saved allowlist separately authorized exactly one dummy-only call to each Gemma4free model. No previous model was retried.

## Changed and verified locally

- SuperVLv2 runtime JSON prompt asset makes real-date/weekday/year rollover, ambiguous AMPM, exact duration arithmetic and nonempty grocery-array contracts explicit, with hand-authored worked examples.18:00+90=19:30/start1080,end1170. Missing/impossible/contradictory/unsupported fields stay unresolved. No inferred default date/hour/duration, brands or product quantities. Mixed clauses split into distinct rows.
- Only a future explicitly requested SuperVL fixed-dummy call uses v2; no v2 inference occurred and no efficacy/latency improvement claimed. Ordinary household GLM/Flint prompt/model/key unchanged; NVIDIA/Gemma remain test-only. Saved NVIDIA and GLM JSON confirmed byte-for-byte unchanged versus prior commit. Examples are not model-generated evidence.
- Local fallback now recognizes beer/drinks/chips/crisps/snacks/soda/juice/wine/water and common multiword drink/snack phrases. Still requires item review; event/task context retained; c chips preserved verbatim, no invented extra product or OCR repair. No saved record migration.
-43 full cached Flutter tests passed, analysis clean. Missing grocery classification and Gemma controls first reproduced failures. Runtime prompt examples pass actual strict readCloudDrafts contract plus independent literal/calendar/duration checks; old rejected NVIDIA JSON still rejected, so guards were not relaxed. artifacts/flutter-test-0.1.12.txt,dart-analysis-0.1.12.txt,grocery-red-0.1.12.txt,gemma-red-0.1.12.txt. Offline example tests do not establish model performance.
- Standard Gradle --offline assembleDebug/assembleRelease final build succeeded29s/118tasks using unchanged installed toolchain/dependencies. ARM32-only actual APK inspected; assets/prompts/super_vl_v2.json bytes match source exactly. Checked updater installedcode13 overcode12 with matching signing identity/data retained. artifacts/gradle-0.1.12.txt,abi-0.1.12.json,update-install-0.1.12.txt. No docs-as-build-input or doc rebuild. Existing optional proguard warning remains.

## Authorized Gemma follow-up

Fixed ten fictional passages/date, baselinev1 JSON-object mode plus schema instruction and same local validator; reasoning disabled, zero-price filter/no paid fallback/plugins/redirects, one attempt each. Gemma26B-A4Bfree at 2026-12-30T03:11:14.929991-05:00 returned upstreamHTTP429, observed0.67s;31Bfree at 2026-12-30T03:12:41.237033-05:00 returned upstreamHTTP429, observed0.22s. No generated answers, quality score or retries. No SuperVL/Lightning/GLM request during this update. Saved sanitized reports in docs/results/gemma-dummy-2026-12-30.json; current comparison table updated.

Actual1920×1080 dummy page/Gemma results inspected; no household data read by test harness or changed, no key returned/logged, no photos/ink/current calendar context sent. Process-filtered runtime error capture contained no Flutter/AndroidRuntime errors. No new native portrait claim; existing local layout tests apply. No system density/rotation/launcher/firmware changes or microphone work. Device left on dummy results; all inference stopped.

## Subsequent newly authorized SuperVLv2 test (same APK)

User explicitly requested testing the revised prompt. Exactly one fixed-dummy SuperVLv2 call at 2026-12-30T03:21:03.197949-05:00 returnedHTTP200/native9.47s, accepted by actual local batch validator,12rows,10/10 semantic checks. Corrected the previous duration/grocery/ambiguous-time failures; other fields preserved. No other model or retry, no household records/key/model preference changes. Full final synthetic response and prompt hash saved in docs/results/super-vl-v2-dummy-2026-12-30.json; known-case comparison updated, earlier provider JSON unchanged.

These are development cases, several demonstrated by prompt examples. No held-out accuracy claim, production NVIDIA activation, real image/ink upload or reliability guarantee. Native screenshot artifacts/super-vl-v2-result.png inspected; device left on this result. Installed APK/prompt unchanged; documentation-only update, no rebuild or duplicate automated test run. All inference stopped again.

## Deliverable and next session

Exact APK artifacts/HomeBoard-Next-0.1.12-armv7.apk SHA256 `bc96534303ce54dca8173028fd6862e84b48770dcfbc2a73595f73cc95538383`; prompt asset SHA256 `e04dff0d6f8c42a0663cd645a3435f323c7d377300704790d98b531e409634ce`. Development signing retained. Living rationale/examples in SUPER_VL_PROMPT_V2.md, full saved results in docs/results/. No further API tests without a new explicit request. Promptv2 now passes one known-case batch as recorded above; actual household AI still requires provider availability, broader verification, correct validated suggestions and user review. No image pipeline enabled. Original HomeBoard/Fujia and data preserved.

---

# Release 0.1.11 — Saved dummy comparison and one GLM follow-up

AI-01 / INK-03 / SYS-04. HomeBoard Next0.1.11/code12 installed with existing signing identity/key/model/board data preserved. Includes0.1.9/0.1.10 isolated dummy comparison implementation and diagnostic refinement delivered during this session. NVIDIA models are test-only, not household review options.

## Actual provider results

- User explicitly requested SuperVL/Lightning with dummy data and edge cases, then confirmed both free IDs were added/saved in OpenRouter's allowlist. Native fixtures use only ten fixed fictional passages/date; no household ink, images, records or current date context sent.
- Two requests per NVIDIA model occurred during initial/corrected harness testing. Latest outputs retained: SuperVL HTTP200/8.72s, Lightning HTTP200/5.86s. Both full batches rejected by strict local validation, no accepted plan/records. SuperVL guessed AM/PM and miscomputed90minute end; Lightning had more date/time/missing-field/list/reminder errors. Both represented delete injection as unknown. Groceries-format mismatch is an integration/prompt-shape issue as well as a failed contract. No broad model accuracy/speed guarantee from this toy set. Full raw final synthetic JSON and manual table committed under docs/results/.
- User explicitly requested save/no more NVIDIA retries, followed by one GLMfree dummy test. Added GLM button without changing household prompt or selected model. One new confirmed GLM call returned HTTP429 upstream/Retry-After5s, page-observed0.98s, no model answer. No retry or additional NVIDIA call after stop instruction. docs/results/glm-dummy-2026-12-30.json and artifacts/glm-dummy-0.1.11.{png,xml,json}.

## Boundaries and executed checks

- New aiSampleTest accepts only one fixed permitted test model ID. Native owns all inputs/date. Main aiExtract still rejects NVIDIA test IDs; no native model/key preference save from tests. Household GLM/Flint behavior/domain writes unchanged. Extra ambiguity instructions gated by explicit sample flag. Separate page has no BoardService/repository/save/import action.
- SuperVL uses strict response JSON schema; Lightning forces exactly one propose_drafts reporting-function argument object, never executes a tool/action. Both use same readCloudDrafts gate. Rejected-synthetic-output view is bounded12K chars, test-only and never displays model reasoning or secret/account metadata. No paid fallback/plugins/redirects or auto retries. Existing caps/timeouts/zero-price filter and encrypted native key retained.
-39 full Flutter tests passed; Dart analysis lib/test clean. Initial comparison, hidden-diagnostic and missing-GLM controls each reproduced a failing regression first. Semantic tests detect hallucinated fields and misleading success; UI checks reject key/preference/board writes and verify one attempt only. Test provider replies are MOCK, separate from actual live outputs. artifacts/flutter-test-0.1.11.txt,dart-analysis-0.1.11.txt and regression-red logs.
- Standard Gradle debug/release builds succeeded:0.1.9=32s,0.1.10=30s,0.1.11=31s,118tasks each. Checked ARM32 in-place installs retained app identity/data. Actual latest APK contains only armeabi-v7a. No toolchain/dependency upgrade. Existing optional proguard warning remains.
- Actual dummy page/results inspected on1920×1080;0.1.10 portrait captured via temporary lock and original rotation settings restored in finally. No density/font/default launcher/OS changes. No new portrait claim for third GLM button beyond host regression/native landscape; no boot/soak claim. Process-filtered Flutter/AndroidRuntime capture had no errors. App left on GLM dummy429 result; no household record save or selection/model/key change.

## Deliverable and resume

Exact installed APK artifacts/HomeBoard-Next-0.1.11-armv7.apk SHA256 `94a1c3a609ad32fbb4428d51236d97d90a1941f68b76d9ed630798935347b8ac`. Source and saved synthetic evidence are reviewable; no credentials or household snapshots in committed results. Living protocol/findings in NEMOTRON_DUMMY_TESTS.md and OPENROUTER_DIAGNOSTICS.md. Do not rerun NVIDIA or GLM tests without a new user request. Main real-data AI remains unverified/GLM provider blocked; local/manual review works. NVIDIA free endpoint terms request no personal/confidential input, so no production or real-image use enabled. User asked about image capability: SuperVL yes, Lightning text-only; no image test implemented/sent. Original HomeBoard/Fujia/data preserved; microphone paused.

---

# Release 0.1.8 — Pinned free Flint option, policy gate pending

AI-01 / INK-03 / SYS-04. HomeBoard Next0.1.8/code9 installed in place with same signing identity and preserved key/data/model preference. Adds explicit pinned Recursive Flint1.1free beside GLM5.3free, after user requested a different free route. No automatic fallback, selected-model migration or account policy change. Old GLM remains selected until explicit save.

## Executed verification

- New model-switch regression first failed on absent Flint option, then full33 Flutter tests passed. It exercises explicit model save, no silent preference write on dropdown selection, blank key preservation and existing opt-in. Provider replies are MOCK. artifacts/flint-regression-red-0.1.8.txt and flutter-test-0.1.8.txt.
- Dart analysis lib/test clean after a test-only braces style correction. No production changes after successful build. artifacts/dart-analysis-0.1.8.txt.
- Standard Gradle assembleDebug + assembleRelease succeeded34s/118tasks; ARM32-only actual APK inspected; existing toolchain/dependencies/signing retained. Checked updater confirmed candidatecode9/devicecode8 same identity, install-r succeeded and reopened app. artifacts/gradle-0.1.8.txt,abi-0.1.8.json,update-install-0.1.8.txt.
- Actual target secure AI dropdown shows GLM5.3free and Recursive Flint1.1free; inspected nonpassword model labels only, cancelled dropdown without changing/saving model or key, returned to Board. artifacts/flint-choice-device-0.1.8.json and0.1.8-board.png. No inference call or board record save. Original ink, drafts, layout, photos/settings retained. No new portrait/boot/soak claim for unchanged editor geometry.

## Compatibility and remaining blocker

Live public Flint1.1free endpoint is Recursive, with zero token prices and JSON response_format but NO server JSON-schema enforcement. Flint therefore requests json_object and supplies the exact schema in its system instruction. Both models feed the same strict readCloudDrafts field/source/date/time validation and explicit review/atomic domain saves. GLM retains json_schema. Same key encryption/native-only secret, zero-price provider cap, require_parameters, no plugins/model fallback/redirects, request limits and timeouts. Do not label Flint JSON mode a provider-enforced schema.

User picker showed Flint Latest(free), but saving it failed Invalid allowed_models: ~recursive/flint-latest:free. This supersedes the user's earlier report of adding it; do not claim that policy save succeeded. Asked user to remove alias and search pinned Flint1.1(free). Successful pinned-model policy save remains required before a live request. Current original GLM route is still blocked by Decart429; no successful model generation has been established. No extra key/management credential requested or restriction bypassed. Full living evidence and exact next step in OPENROUTER_DIAGNOSTICS.md.

Exact APK artifacts/HomeBoard-Next-0.1.8-armv7.apk SHA256 `323bb0ca4029cb2b1503729ac8264c0b02a8c83c9c7d764ad4506a9e9ca4bb13`. Next after policy is saved: explicitly choose pinned Flint in AI setup, Save with blank key field, then one reviewed test call without record creation; restore draft selections and document true outcome. Microphone work remains paused; original HomeBoard/Fujia/apps/OS/density/default launcher unchanged.

---

# Release 0.1.7 — OpenRouter failure diagnosis

AI-01 / INK-03 / SYS-04. User observed no HomeBoard generations and correctly questioned the generic quota banner. A bounded diagnostic update fixes that misclassification, adds read-only Check connection and limits in secured AI setup, and establishes the current external blocker. No guardrail/model/key/fallback restrictions changed. No board records were created or deleted.

## Verified result

- Existing encrypted key accepted by OpenRouter GET/key: HTTP200, free requests today0used/1000allowed/1000remaining, observed before extraction. No key/account identity/raw response returned from native code. artifacts/openrouter-key-check-0.1.7.json.
- One explicit extraction attempt on only the current third passage returned HTTP429 classified as upstream model-provider throttling, with Retry-After5seconds. UI observed result after3.27s, including automation overhead. artifacts/openrouter-extraction-check-0.1.7.json / openrouter-result-0.1.7.png. This proves the reproduced provider failure, not successful model output. Earlier0.1.6 body was discarded, so its precise cause is unrecoverable; the unconditional exhausted-quota claim was wrong.
- The user screenshot shows an assigned model-only allowlist for dated GLM5.3free; live public catalog maps the app's request ID to that canonical model. No account policy was changed. Last-used/generation dashboard alone cannot establish where the rejected request stopped; live responses above are the diagnostic evidence.
-3 new regression tests reproduced the old wrong429 message/error-text propagation before the fix. Full32 Flutter tests now pass, analysis lib/test clean; artifacts/ai-regression-red-0.1.7.txt,flutter-test-0.1.7.txt,dart-analysis-0.1.7.txt. Provider fixtures in tests are MOCK.
- Standard Gradle assembleDebug/assembleRelease succeeded34s/118tasks using existing toolchain/JDK17. Actual signed ARM32 APK checked by updater and installedcode8 overcode7 with matching identity; data retained. artifacts/gradle-0.1.7.txt,update-install-0.1.7.txt,abi-0.1.7.json. No dependency upgrade or launcher/system/density changes. Existing optional proguard warning remains.
- Inspected native final failure screen; restored all3 review checkboxes to prior unchecked state. Original ink, stale drafts and actual household records retained; Save selected never invoked. Native process-filtered Flutter/AndroidRuntime log had no errors. Artifacts/openrouter-final-0.1.7.png and runtime-errors-0.1.7.txt.0.1.6 orientation evidence remains applicable to unchanged editor geometry; no new portrait/boot/soak claim.

Fresh user-requested retry: existing native encrypted key reused without sharing/retrieval. At 2026-12-30T02:13:12.909437-05:00 a new confirmed request showed active progress then HTTP429 upstream throttling/Retry-After5 after4.32s including UI observation. No successful generation. Selections restored; no records/policy changes. artifacts/openrouter-retry-{start,after}.png and openrouter-retry-result.json. See OPENROUTER_DIAGNOSTICS.md. No source/build change.

## Safety and remaining gate

Error body reads are bounded16KB, key-status64KB; only HTTP code, known category/source, bounded retry advice and safe numeric daily counters cross the native bridge. No raw provider messages/headers, secret, account identity or household payload logged/returned. GET/key does not run a model or modify storage/opt-in. No auto retry, paid fallback or host key retrieval.

Exact installed APK artifacts/HomeBoard-Next-0.1.7-armv7.apk SHA256 `b0b6a7b708dc18d37dbc44345588550d7434ce1f294f9f7a8ddf935714334c8c`. Development signing retained. Current blocker: provider throttling; successful JSON/schema/semantic inference remains unverified. Explicit later retry respecting provider wait is required. OCR ambiguity1opm and stale source IDs are separate from network rejection; retain manual correction and never invent missing fields. Full living investigation/resume in OPENROUTER_DIAGNOSTICS.md. Microphone stays paused; original HomeBoard/Fujia untouched.

---

# Release 0.1.6 — Write-all Scribble review

HomeBoard Next `com.homeboard.homeboard_flutter`, version0.1.6/code7 installed on JT320M-M01 Android10/API29 ARM32 at192.168.4.68:5555. Separate Flutter continuation; original HomeBoard/Fujia apps, OS, launcher, density, font scale and data untouched. Microphone work stays paused. This delivers the user-approved paired writing/review concept;0.1.5/code6 was the preliminary implementation installed and checked in the same session.

## Result and scope

INK-01/02/03 / UI-02 / SYS-04: full writing canvas; explicit on-device grouped English handwriting review; original ink kept; persistent per-passage drafts with editable type/text/date/time/grocery items, Split/Combine, missing-field actions, unchecked selection and atomic Save selected. Added-source receipts prevent normal repeat conversions across restart. Draft edits and pen strokes persist serially without blocking the next stroke. The0.1.6 tray follows content height up to a bounded half-screen region, so one row leaves more canvas; larger batches scroll internally. No dashboard placement/dock/theme changes.

AI-01: optional text-only OpenRouter extraction, pinned `z-ai/glm-5.3:free`, Android Keystore AES/GCM-encrypted personal key entered on-device, no secret embedded in source/APK/logs. No ink cloud upload, offline LLM, paid model fallback, automatic execution or backend. Use OpenRouter can explicitly refresh existing unsaved drafts after send/replace confirmation; malformed or failed requests preserve local drafts, and review Undo restores replaced suggestions. Provider policy is user-reported configured, not independently inspected. Details/limits in INK_REVIEW.md.

## Executed evidence

-29 Flutter tests passed (`artifacts/flutter-test-0.1.6.txt`), including previous17 regressions and grouping, explicit time/date fallback, strict model JSON/source coverage, mixed atomic save/failure/reload/undo/idempotence, missing fields/stale source rejection, Split/Combine/reopen, cancellation, writing during delayed persistence, both review orientations with actual Inter metrics, and text-only AI refresh/malformed-response preservation. Provider replies in these tests are MOCK fixtures; no real account inference inferred from them.
- Dart analysis lib/test: No issues found (`artifacts/dart-analysis-0.1.6.txt`). Standard Gradle assembleDebug + assembleRelease with target-platform=android-arm and existing JDK17/toolchain: BUILD SUCCESSFUL31s,118tasks (`artifacts/gradle-0.1.6.txt`). Existing optional proguard warning remains. No dependency/toolchain upgrade.
- Checked updater installed0.1.5/code6 over0.1.4/code5, then newly rebuilt0.1.6/code7 overcode6, matching package/signing identity/ARM32/version before adb install-r. Both succeeded and reopened the app; no uninstall/clear. `artifacts/update-install-0.1.5.txt`, `update-install-0.1.6.txt`. Package manager confirms0.1.6/code7,min29,target35. Release APK contains only armeabi-v7a libapp/libflutter/libdigitalink (`artifacts/abi-0.1.6.json`).
- Real native ML Kit read the user's existing Tennis6pm ink into one draft on0.1.5. Local fallback separated title Tennis/start18:00, leaving unstated date/end missing.0.1.6 edit dialog confirmed these persisted fields (`artifacts/0.1.6-edit.png`/XML); Cancel preserved draft. No test event/task/grocery/note was saved from that real ink. Legacy user note Tennis6am remains untouched; old records lack added-source receipts and are not silently linked.
- Inspected actual0.1.6 writing and review screenshots at1920×1080 landscape and1080×1920 portrait: original vector ink, visible type/detail/missing-day controls and bounded review drawer; `artifacts/0.1.6-writing-landscape.png`, `0.1.6-review-landscape.png`, `0.1.6-writing-portrait.png`, `0.1.6-review-portrait.png`. Portrait tested via temporary rotation lock, restored in finally to original accelerometer_rotation=1/user_rotation=0 (`artifacts/0.1.6-orientation-check.json`). Dashboard layout/density untouched.
- Native Check secure storage on0.1.5 passed random nonsecret encryption/decryption using a separate temporary alias, then deleted it. Firmware reports hardware-backed=false (`artifacts/keystore-check-0.1.5.txt`). This verifies software-backed encrypted storage, not TEE support or actual provider access. Crypto code unchanged in0.1.6. Saving settings does not automatically call the model.
- Process-filtered Flutter/AndroidRuntime error log for the running0.1.6 process had no errors (`artifacts/runtime-errors-0.1.6.txt`). This is a bounded observation, not a performance/soak claim.

## Deliverable and resume state

Exact installed release-mode local APK: `artifacts/HomeBoard-Next-0.1.6-armv7.apk`, SHA256 `0454e616cb4e8aa28ce111b6cb8c15c9c38be000e780dfc495669d12c15ce78c`. Existing development signing identity retained. Artifacts/screenshots are local ignored verification files and may contain household ink; no credentials included. Do not use0.1.5-writing.png as writing evidence: it captured Home during a navigation transition; use the actual0.1.6 writing captures.

Device left at secured OpenRouter setup for the user to enter the key directly, enable smart review, Save AI settings and Close. No assistant access to the key. Live model inference/latency, actual guardrail assignment enforcement and mixed-handwriting accuracy remain PENDING. Next: once user reports saved, use Use OpenRouter on the existing draft, confirm recognized-text upload, inspect returned title/time/missing fields without Save selected. If endpoint/schema/free capacity/policy blocks, keep drafts and report actual failure; never switch to a paid model. Record results here and in status.json. One original handwritten phrase is insufficient to claim multi-item or offline accuracy.

Existing Photo Wall/import/slideshow, filled-calendar and updater checks were not gratuitously repeated for unchanged code. Hardware drag/resize, physical-panel sharpness, boot after user-selected launcher and long-duration performance remain pending. Calendar sync, voice, weather, reminders, local/phone transport and generic command assistant are not implemented by this release. GitHub CI remains prepared locally; no remote/push/release or matching AVD activated.

---

# Release 0.1.4 — clean sample titles and prepared delivery

HomeBoard Next `com.homeboard.homeboard_flutter`, version0.1.4/code5 installed on the Android10/API29 ARM32 JT320M-M01. CAL-11/UI-02 fixture titles now omit redundant weekdays (including the all-day plan); activity IDs/dates/times and real stored titles unchanged. No theme/layout/data changes. SYS-05/DEV-01/DEV-02 add external update/build tooling and an explicitly planned emulator profile; see DELIVERY.md.

## Executed evidence

-17 Flutter tests passed, including filled-sample weekday-suffix regression and both viewport/list-end checks.3 Python updater guard tests passed for wrong package, signature mismatch, unsigned certificate output, downgrade and same-version/no-op behavior. `artifacts/flutter-test-0.1.4.txt`, `artifacts/update-tests-0.1.4.txt`.
- Dart analysis lib/test: No issues found (`artifacts/dart-analysis-0.1.4.txt`). Prepared workflow YAML parsed with Ruby YAML; this is syntax validation, not a hosted run.
- Standard Gradle assembleDebug + assembleRelease signed build succeeded in38s,118tasks (`artifacts/gradle-0.1.4.txt`). Exact CI unsigned assembleRelease command also succeeded in2s/68tasks (`artifacts/gradle-ci-unsigned-0.1.4.txt`); no source change between signed/unsigned builds. Existing optional proguard warning remains. Existing Flutter/AGP/Gradle/JDK versions retained.
- Used the actual new updater against connected192.168.4.68:5555: check-only recognized candidatecode5/devicecode4, verified signing identity and performed no install. Explicit --install then installed0.1.4 successfully using adb install-r and reopened HomeBoard Next. `artifacts/update-check-0.1.4.txt`, `artifacts/update-install-0.1.4.txt`. No uninstall/clear/default HOME/OS changes. Existing app data retained by in-place update.
- Unsigned candidate was rejected by standard apksigner before any device access, even with --install, using deliberately non-device serial validation-no-device. `artifacts/update-unsigned-rejection-0.1.4.txt`.
- Inspected actual1920×1080 screenshot and native UI dump: clean activity titles under Mon/Tue date headings; labeled filled preview enabled through Settings, not seeded into real data. `artifacts/0.1.4-clean-titles.png`/XML. Portrait framework regressions passed;0.1.3 native rotation/scroll evidence remains applicable to unchanged geometry, not claimed as a repeated0.1.4 native portrait test.
- Actual signed APK contains exclusively armeabi-v7a libraries (`artifacts/abi-0.1.4.json`). Error-level Flutter/AndroidRuntime capture for the new process had no errors (`artifacts/runtime-errors-0.1.4.txt`).

## Deliverable and current limits

`artifacts/HomeBoard-Next-0.1.4-armv7.apk` is the exact signed local release build installed, SHA256 `30048b7ba8fd06b1394cbe80000c5f7422802af791e408242d499a2a1cff74a3`. It retains the existing development identity for this prototype. Unsigned CI candidates are deliberately not installable; no private signing key uploaded.

GitHub workflow is PREPARED, not run remotely: no GitHub remote/repository created, code pushed, secret stored or release published. GitHub-tag download/update path cannot yet be exercised; only signed-local-APK path is device verified. No in-app Check for updates, polling or silent installer implemented. Prepared profile is PLANNED: matching API29 AVD not created/booted; separate emulator ABI/debug package still required. Current installed generic API37 phone image is not an equivalent-device test.

Device left on labeled filled read-only preview. Original HomeBoard/Fujia apps, real records, photos, layout/theme and system settings preserved. Microphone remains paused. Heavy calendar still requires week scrolling; physical hardware remains the final gate for sharpness, ARM32 native inference, GPU/touch/audio, boot and soak behavior. Historical evidence follows.

---

# Release 0.1.3 — filled preview on both device orientations

HomeBoard Next `com.homeboard.homeboard_flutter`, version0.1.3/code4; installed alongside the original apps on JT320M-M01 Android10/API29 ARM32. No firmware/default launcher/density/font-scale changes. Microphone work remains paused.

## Changes and scope

HOME-02/03 / CAL-11 / TASK-01/02 / UI-02: Settings > Filled sample week enables105 fictional appointments:7AM through8PM hourly plus an all-day item on each of the7 dates. Also24 groceries,24 tasks and10 notes, with completed checks and wrapping titles. Light sample remains available. Filled preview is labeled read-only, session-only and never saved to real records; existing persistence, layout geometry, palette, Photo Wall and navigation are unchanged. Dataset is MOCK; rendered preview and tested scrolling are real application behavior. No integration or schema/dependency change.

## Executed verification

-17 Flutter tests passed. New fixture checks cover all7 dates/14 hourly slots plus all-day, deterministic105-event output,24+24 list entries/10 notes and mutation protection. Widget checks at1920×1080 and1080×1920 reach Sunday final event, last grocery/task/note and focus-day final event; no framework overflow exception. `artifacts/flutter-test-0.1.3.txt`.
- Dart analysis lib/test: No issues found. `artifacts/dart-analysis-0.1.3.txt`.
- Standard Gradle assembleDebug and assembleRelease, target-platform=android-arm: BUILD SUCCESSFUL in38s,118tasks. `artifacts/gradle-0.1.3.txt`. Existing missing optional proguard-rules.pro warning remains; build succeeded. No toolchain upgrade. Actual APK metadata0.1.3/code4, min29/target35; native libapp/libflutter/libdigitalink exclusively armeabi-v7a (`artifacts/abi-0.1.3.json`). Personal release-mode build retains existing local debug signing.
- ADB install-r succeeded; cold launch statusOK, reported746ms activity launch (not FPS/first-frame benchmark). `artifacts/device-0.1.3.txt`.
- Inspected actual1920×1080 landscape and1080×1920 portrait screenshots, with all panels, unchanged fonts and content-sized bottom dock / left rail. Toggled light/filled samples through real Settings controls. Native swipes reached Sunday8PM, grocery24 Fresh basil, task24 Prepare bags for Monday and note10 Sunday reset in both orientations, confirmed in screenshots/UI dumps.
- Portrait focus agenda also reached its8PM row (native node bounds[146,661][570,728]); see `artifacts/0.1.3-portrait-agenda-end.png` and matching XML/agenda-check JSON. The first automation assertion expected an isolated time label; parsing its actual merged time/title/end semantics confirmed the visible row without an app change.
- Portrait was checked on the actual device via temporary Android rotation lock. Original accelerometer_rotation=1/user_rotation=0 were restored in a finally block and confirmed afterward. No resolution or density changes. `artifacts/0.1.3-orientation-check.json`.
- Error-level Flutter/AndroidRuntime log filtered to the new process contained no errors (`artifacts/runtime-errors-0.1.3.txt`).

## Capacity findings

At15 appointments per day, the existing week panel shows approximately two days at once in landscape, with later days reached by scrolling. Portrait's narrow day columns wrap titles to more lines. Every appointment remains available; this load does **not** provide all seven complete daily agendas simultaneously at a glance. This is a visible layout-capacity limit, not a completed redesign. Today and each list/note region scroll independently; dashboard itself stays fixed. Scroll-boundary screenshots can show a partial row at the edge of a viewport.

## Artifacts and resume state

- `artifacts/0.1.3-filled-landscape-top.png` and `0.1.3-filled-portrait-top.png`: initial filled dashboard.
- `artifacts/0.1.3-filled-landscape-bottom.png` and `0.1.3-filled-portrait-bottom.png`: Sunday final event and lazy-list ends.
- Matching XML captures include exact visible labels. `0.1.3-filled-final.png` is a later landscape review capture.
- `artifacts/HomeBoard-Next-0.1.3-armv7.apk`; SHA256 `bab764aa9a24ee46972c0f2b6d247b6d413160cc6296bb8ef423f44f8c5da04f`.

Device left in filled read-only preview. Leave preview returns to real records; restarting the app also drops temporary preview mode. Original HomeBoard/Fujia/data and previous imported photo/settings are preserved. Physical-panel sharpness, real touch/drag/resize in portrait, handwriting/model/offline accuracy, explicit user-selected boot launch and performance soak remain unverified. Existing0.1.2 Photo Wall checks were not unnecessarily repeated; source for those features is unchanged. Historical releases follow.

---

# Release 0.1.2 — installed and verified in landscape

HomeBoard Next `com.homeboard.homeboard_flutter`, version0.1.2/code3. Target JT320M-M01 at192.168.4.68:5555, Android10/API29, ARM32. This is the separate Flutter app; original HomeBoard/Fujia apps and data preserved. No launcher, reboot, density, font scale or firmware changes. Microphone diagnostics remain paused.

## Changes

- TASK-01/02 / UI-02: shared Compact/Comfortable/Spacious list-spacing menu beside both list titles. Minimum rows48/56/64dp and insets12/16/20dp; unchanged17sp body,48dp checkbox targets, wrapping and internal scrolling. Compact default; real-board choice persists, sample preview stays temporary.
- CAL-11 / UI-02: independent two-column week stacks remove pair-height gaps under short days. All seven dates/every event/time/All day retained, with full-width Sunday and internal scrolling; saved panel placements unchanged.
- MEDIA-01/02: controls start32% opaque, wake to100% on touch and fade after8 idle seconds. First touch wakes; awake controls perform actions. Menus/import/confirmation hold controls awake. Persistent auto-rotate Off/10/30/60/300seconds,30default; manual Next restarts interval. Clock/date remain fully visible. Settings use validated atomic BoardService persistence with backward-compatible defaults.

## Executed verification

-14 Flutter tests passed, including new settings migration/persistence/validation without record changes; controls wake/fade/Off; independent week geometry and density touch areas/preview isolation. `artifacts/flutter-test-0.1.2.txt`.
- Dart analysis of lib/test: No issues found. `artifacts/dart-analysis-0.1.2.txt`.
- Standard Gradle assembleDebug and assembleRelease with target-platform=android-arm: BUILD SUCCESSFUL in39s,118tasks. `artifacts/gradle-0.1.2.txt`. Actual APK version0.1.2/code3, min29/target35. Existing local debug signing for personal release-mode testing; production signing remains pending.
- ADB install-r succeeded; activity cold launch succeeded (reported790ms initially,767ms at later restart; not FPS or first-frame benchmarks).
- Inspected native1920×1080 screenshots of Compact/Comfortable/Spacious via actual list menu; all seven day cards including Tuesday visible, short day gaps removed, no observed overflow. Long list content remains internally scrollable; font size unchanged. Spacious intentionally shows fewer simultaneous rows. Sample preview never seeds records.
- Inspected actual opaque and idle/translucent Photo Wall screenshots with clock/date and existing imported photo. At10-second setting image center hashes changed across18.28s; excludes top controls and bottom clock. Off kept the same image across17.73s, longer than the tested10-second interval. See `artifacts/0.1.2-rotation-check.json` and `0.1.2-off-check.json`.
- Force-stop/cold-relaunch retained Auto-rotate: Off and Photo Wall. Native UI dump contained no Groceries/To do/Week at a glance/Notes. `artifacts/0.1.2-photo-restart-ui.xml`. Previous0.1.1 Back/import/privacy evidence remains below.
- Process-filtered error-level Flutter/AndroidRuntime log had no errors (`artifacts/runtime-errors-0.1.2.txt`).
- Restored30-second rotation and deliberately returned to board for visual review. Physical display sharpness, portrait hardware interaction, handwriting/model/offline accuracy, drag/resize hardware tests, user-selected boot launch and long-duration performance remain unverified. Phone/API/sync/AI/weather ports unchanged; no new listener/dependencies.

## Review artifacts

- `artifacts/0.1.2-compact.png`, `0.1.2-comfortable.png`, `0.1.2-spacious.png` — actual sample dashboard density comparisons.
- `artifacts/week-spacing-before.png` — prior week geometry.
- `artifacts/0.1.2-dashboard-final.png` — final dashboard in labeled read-only preview; leave preview returns to real records.
- `artifacts/0.1.2-photo-active.png`, `0.1.2-photo-idle.png` — opaque and translucent controls.
- `artifacts/0.1.2-rotation-before.png`, `0.1.2-rotation-after.png`, `0.1.2-off-before.png` — timing captures.
- `artifacts/HomeBoard-Next-0.1.2-armv7.apk` — exact release build. SHA256 `e580bc2aba41f8ce9c941b06e841f40852b4ae43b533558619df41ca1a0dfcf0`.

The three generated1672×941 scenic samples imported in0.1.1 persist; no repeated import or unnecessary completed diagnostics. Photo Wall is display concealment, not PIN protection or suppression of Android notifications. Source/screenshots cannot prove physical-panel appearance. Historical release evidence follows.

---

# Release 0.1.1 — installed and rendered

Package `com.homeboard.homeboard_flutter` / HomeBoard Next, version0.1.1/code2, minAPI29/target35. Original HomeBoard and Fujia apps/data kept intact. No launcher selection, reboot, density, font-scale or firmware changes.

## Changes

Implemented the selected mockup: all seven compact day cards (including focus day), smaller day/date labels and wrapping time/title rows, full-width Sunday; separate Notes under Today; current clock/day/date inside Today; previous/range/next/Today controls inside week header; no global header; centered content-sized dock with all eleven actions and Photo Wall. Notes, list entries and events retain their existing local persistence boundary. Valid custom five-panel layouts remain supported and unchanged; current defaults can be explicitly applied per orientation in Settings.

## Executed verification

- Standard Gradle assembleDebug and assembleRelease: BUILD SUCCESSFUL in40s,118 tasks. ARM32-only `libapp.so`, `libflutter.so`, `libdigitalink.so` confirmed in actual APK. Local debug signing is used for this personal release-mode build.
- Flutter suite11 tests passed: persistence/failure/undo, validation, sample isolation, collision planning, original ink timestamps, large editor save, portrait no-overflow, complete busy-day event content, Photo Wall privacy, old/new layout validity, and geometry of all seven dates/Notes placement/centered dock with actual Inter fonts.
- Dart analysis lib/test: No issues found.
- ADB install-r succeeded on JT320M-M01 at192.168.4.68:5555; cold launch succeeded (Android activity report776ms, not an FPS/first-frame benchmark). Metadata confirms0.1.1/code2.
- Inspected actual1920×1080 screenshots of empty real board and labeled read-only sample dashboard: Tuesday/all seven dates visible, all sample event content fits without clipping, Notes below Today and dock centered. Next week and Today exercised and returned to current week. Sample data was never seeded into real records.
- Three generated HD1672×941 scenic samples (coast/forest/mountains, no upscaling) pushed to `/sdcard/Download/HomeBoard-Sample-Photos/` and selected together through the real native Android document picker. App-private photo directory count3; import succeeded. Manual Next photo produced distinct image-center hashes across the three captures.
- Photo Wall rendered actual imported images with clock/full date. Controls can be hidden. UI dumps after Android Back and after force-stop/cold-relaunch contained no household headings; clock/date remained. Deliberate Return to board > Show board restored the dashboard.
- Timed slideshow changed the photo over37.45s with no input; PNG center-scanline comparison excludes clock and control overlays. See artifacts/slideshow-check.json.
- New app process error-level Flutter/AndroidRuntime log capture contained no errors. Photo Wall process meminfo snapshot TOTAL139560KB, no swap; this is one snapshot, not a memory/performance soak.

## Artifacts

- artifacts/0.1.1-dashboard-final.png — actual device, clearly labeled fictional sample preview.
- artifacts/0.1.1-real-board.png — existing real board immediately after upgrade.
- artifacts/0.1.1-photo-wall.png and0.1.1-photo-wall-controls.png — imported image with clock/date, controls hidden/visible.
- artifacts/0.1.1-photo-2.png,0.1.1-photo-3.png,0.1.1-slideshow-before.png,0.1.1-slideshow-after.png — manual and timed slideshow evidence.
- artifacts/photo-back-ui.xml,photo-restart-ui.xml — privacy checks; runtime-errors-0.1.1.txt/device-0.1.1.txt/meminfo-0.1.1.txt — device checks.
- artifacts/flutter-test-0.1.1.txt, dart-analysis-0.1.1.txt, gradle-0.1.1.txt.
- artifacts/HomeBoard-Next-0.1.1-armv7.apk — copied from this exact successful release build. SHA256: 687fe74da797daed5d202730567e14ebee83281bf90b02f3dfce36b1eef7390f.

## Current state and limits

Display left on the updated board in labeled read-only sample preview for visual review. Leave preview returns to untouched real records. Three imported sample photos persist and are available via Photo Wall after leaving preview. Their original local files and generation prompts/resolution are in sample-photos/. Generated samples are not personal photos.

Physical portrait rotation, hardware drag/resize, actual handwriting model/accuracy/offline recognition, boot after explicit user Home selection and long-term performance remain pending. Automated portrait tests and screenshots do not prove physical-panel sharpness. No API key migration, weather/AI/voice/sync port or active phone network transport. Photo Wall conceals app content but is not PIN access control or suppression of Android notifications. See README/FEATURES for prototype scope. Microphone work remains paused.

0.1.0's earlier visual-correction stop was superseded by the user's explicit request to implement this final mockup.

0.1.15 activation: public main and stable signed release published (https://github.com/preetham-salehundam/homeboard-next/releases/tag/v0.1.15); uploaded digest/size exactly match installed APK. Device anonymous latest-release check now200/up-to-date0.1.15 with actual successful-fetch timestamp; initial404 was truthful. Landscape/portrait inspected, rotation restored, app error capture has no entries. CLI workflow scope explicitly approved; cloud run in progress: https://github.com/preetham-salehundam/homeboard-next/actions/runs/52815508479. Full native newer-version download/install remains pending, not implied by same-version checking.
