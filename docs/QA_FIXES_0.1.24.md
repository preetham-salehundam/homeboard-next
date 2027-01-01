# HomeBoard0.1.24/code28 — QA findings follow-up

Affected HOME-01/02/03, CAL-11, UI-02, MEDIA-01/02, CLK-01, SYS-04/05/06, INK-01/03. Continues the existing Flutter app; original Kotlin/Fujia/data untouched. No new dependencies, system density, launcher, model or prompt changes.

| Finding | Change | Evidence/status |
|---|---|---|
| QA-10 layout persistence | Explicitly typed nested immutable placement collections; real service save/reload/other write/Undo/restore and touch relocation regressions. | VERIFIED host + native touch drag/resize in both orientations, restart and custom-layout restore. |
| QA-09 edit overlap | Separate opaque56dp control strip; preview begins below its border. Existing drag/collision engine, dimensions and48dp resize target unchanged. | VERIFIED host geometry and native screenshots in both orientations. |
| QA-01 dense week | Seven date/count selectors remain fixed while every existing event card scrolls. Selecting any date shows its complete focus agenda; no truncation/type shrinking. | VERIFIED filled-week host and native screenshots in both orientations; native day focus/Now context also checked. |
| QA-02 portrait photos | Fit/Fill menu explicitly describes cropping; local setting persists and is included in backups, defaults to Fit on old records. | VERIFIED host + native Fit/Fill/restart with existing photos; Fit restored. |
| QA-03 empty space | Opt-in Settings > Use content-focused layout, current orientation only, confirmed and undoable. Existing saved layouts never migrated. | VERIFIED both presets by explicit application on the isolated device app; production layouts preserved. |
| QA-04 partial batch | Inline warning appears before subset saving; no extra modal, no weakened duplicate receipts and no automatic records. | Host warning/select-all/no-creation VERIFIED. |
| QA-05 long image quality | Reject padded regions over3072logicalpx before image/draft/upload; prompt selection of a smaller section, retain original pad. | Renderer + actual review UI with zero upload calls VERIFIED on host. This mitigates excessive downsampling; broad real handwriting accuracy and paginated inference remain unverified. |
| QA-06 updater wording | Distinguish installed build newer than public release from equal/up-to-date. Download/signature/version policy unchanged. | VERIFIED standard native build and live GitHub check on installed0.1.24. |
| QA-07 clock context | Now prefix and Agenda date when browsing another day. | VERIFIED host + native browsed-day capture. |
| QA-08 stale instructions | Removed false automatic-save authorization from AGENTS/current ink docs; marked historical0.1.22 claims rejected. | Reviewed current explicit Save-only contract. |

78 Flutter checks pass, including9 new targeted regressions.4 native policy host checks pass; Dart analysis clean. Logs in ignored artifacts/qa-fixes-tests-final.txt, qa-fixes-native-policy.txt, qa-fixes-analysis.txt. No live model calls. Build/device evidence and final limits follow.

## Build, device and delivery evidence

- Standard offline Gradle debug/release succeeded in42s/118tasks (`artifacts/qa-fixes-0.1.24/gradle.txt`). Isolated QA release build33s/69tasks (`qa-gradle.txt`), same runtime source except application ID/label.
- Valid landscape Today→Notes collision relocation saved and survived process restart with identical before/reopen screenshot hash. Native resize reduced only Today; other bounds unchanged. Repeated drag/width resize in portrait succeeded. Edit strips no longer cover headings (`device-qa-{edit,dragged,moved,reopened,resized,edit-portrait,drag-portrait,resize-portrait}.png`). No guides over occupied cells.
- Explicit content-focused presets applied independently in both orientations; native filled previews inspected, all seven date/count selectors visible. Complete event rows remain internally scrollable (`device-qa-filled-{landscape,portrait}.png`). No synthetic records persisted. Production layout was not reset.
- QA local-folder first backup included nonempty portrait/landscape layouts and new photoFit field. Replaced portrait with default layout, then explicitly restored earlier archive after pre-restore backup; compact portrait returned. No archive bytes copied off the display. Evidence `device-qa-backup-custom-layouts.png`, `device-qa-default-portrait.png`, `device-qa-restored-custom-layouts.png`, `device-qa-restored-portrait.png`. No photos in this isolated restore fixture; photo-file restore/USB interruption/corrupt-primary recovery remain separate gates.
- Checked same-certificate ARM32 production upgrade code28 over27 (`update-precheck.txt`, `update-install.txt`), no uninstall/data clear. Existing records/ink/photos/key/preferences retained. Native portrait Fit→Fill filled the screen with explicit cropping; Fill persisted through force-stop/reopen with board concealment intact, then Fit restored (`device-photo-portrait-{fit,fill}.png`, `device-photo-fill-reopened.png`).
- Real Check now succeeded and identifies installed0.1.24 as newer than published0.1.15 (`device-update-status.png`). No newer APK download/Android installer test or GitHub release publication. No paid/free model request or household ink upload.
- Native browsed Sunday showed Now time + Agenda date; Today reset normally. Final production dashboard `device-final-home.png`. Native QA and final production error captures each contain28-byte header only (no AndroidRuntime:E/flutter:E entries). This does not establish physical-panel sharpness or long-term performance.
- Removed only QA package and its dedicated synthetic display folder. Restored original accelerometer_rotation1/user_rotation0, left normal HomeBoard open. Original Kotlin/Fujia/launcher/OS untouched.

APK: `artifacts/HomeBoard-Next-0.1.24-armv7.apk`, 23297301bytes, ABI armeabi-v7a, SHA256 `d3bd7308c63818fca6a584382850fc8d44224cc2d25093c860ea93ea8d454b4e`. Private local before/after gallery: `artifacts/qa-fixes-0.1.24/index.html`.
