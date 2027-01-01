# Current0.1.25 navigation and media

The dock now has Home, Calendar, Planner, Tasks, Board, Photos, Media, Settings and Edit; Photo Wall remains. AI is under Settings > Handwriting AI, and Weather is removed from navigation. Calendar shows the month with a complete selected-day agenda; Planner keeps the complete weekly view. Both use existing local appointments. Media opens YouTube or YouTube TV in installed Firefox, matching the original app; no WebView or native YouTube TV fallback. Sign-in/playback stay in Firefox. No data/layout/key reset. See docs/NAVIGATION_0.1.25.md for actual build/device evidence and limits.

# Current0.1.24 QA fixes

Dashboard layouts now retain typed immutable placements through saving, reopening and backup restore. Edit handles use a dedicated strip above content. A fixed seven-day date/count navigator remains visible while full week agendas scroll; selecting a day opens its complete focus agenda. Existing saved orientation layouts stay unchanged. Settings offers an explicit content-focused preset.

Photo Wall adds persistent Fit/Fill (Fill crops edges), legacy Fit preserved. Browsed agendas distinguish current time from selected date. Partial handwriting batches explain their re-read restriction before saving; oversized pages ask for a smaller ink selection before upload. Save all is always explicit. Full changes/evidence: docs/QA_FIXES_0.1.24.md. No new dependencies, microphone work or model calls.

# HomeBoard Next — Flutter

Separate Android app for the JT320M-M01 eCalendar. Folder: `HomeBoardFlutter`. Package: `com.homeboard.homeboard_flutter`; label **HomeBoard Next**. The original HomeBoard and Fujia apps/data remain untouched. The user's request explicitly authorizes Flutter instead of the older Kotlin/Compose UI requirement.

Nightboard colors, large selected-day agenda, seven compact days listing every appointment, tall groceries/tasks, persistent notes and vector ink. Wide editors, native-rendered Inter text, independent portrait/landscape collision-aware panel layouts. First launch contains empty real records. Settings offers a clearly marked, read-only sample preview; those records are never stored.

Photo Wall uses locally imported images, clock/day/date and a deliberate return confirmation; household widgets are absent from its tree. Photo Wall mode persists across app restart. It is display concealment, not PIN-protected access or control of Android system notifications.

Kimi K3.2 Flash is the default smart-review model. With OpenRouter enabled, Review handwriting sends a tightly cropped PNG of new/selected original strokes directly to Kimi, using Low reasoning and concrete JSON examples. Returned transcriptions/actions are strictly validated; items remain as preselected drafts until explicit Save all or Save selected; no separate review dialog is required. Original ink stays local and unchanged; no app-side repair or conversion of model times. Existing encrypted key/enable preference migrate in place. Smart review off keeps the existing local English ML Kit/manual path. Requests use paid Kimi with input/output price ceilings and no retries/model fallback; settings explain image processing and prices. See docs/KIMI_IMAGE_REVIEW.md for schema, limits, source-batch behavior and actual verification.

## Build

Installed baseline: Flutter 3.38.7 / Dart 3.10.7, Gradle 8.9, AGP 8.7.3, Kotlin 2.0.21, JDK17, compile/target35, min29. Native dependency ML Kit19.0.0. Exact Dart resolution in pubspec.lock. This build uses the installed SDK; no Flutter upgrade was performed. Gradle installs required NDK/CMake under the existing Android SDK using already accepted SDK licenses.

```
flutter pub get
flutter analyze
flutter test
cd android
JAVA_HOME=/Library/Java/JavaVirtualMachines/amazon-corretto-17.jdk/Contents/Home ./gradlew assembleDebug -Ptarget-platform=android-arm -Ptarget=lib/main.dart
JAVA_HOME=/Library/Java/JavaVirtualMachines/amazon-corretto-17.jdk/Contents/Home ./gradlew assembleRelease -Ptarget-platform=android-arm -Ptarget=lib/main.dart
```

Release APK: `build/app/outputs/apk/release/app-release.apk`. Local testing uses the debug signing identity for this release-mode build; production signing/distribution is not set up. Bump pubspec.yaml and version.properties together before subsequent delivered APKs. Docs are not compiled into the app.

## Run

```
adb devices -l
adb -s 192.168.4.68:5555 install -r build/app/outputs/apk/release/app-release.apk
adb -s 192.168.4.68:5555 shell am start -n com.homeboard.homeboard_flutter/.MainActivity
adb -s 192.168.4.68:5555 exec-out screencap -p > artifacts/device-landscape.png
```

The app is an Android HOME candidate and keeps the display awake while visible. After testing, the user may explicitly choose it through Settings > Device > Choose Home app. Boot-to-app requires that user selection and a later reboot test; no default launcher was changed automatically. To return to the existing HomeBoard: `adb shell am start -n com.homeboard.app/.MainActivity`.

## Scope and handoff

See docs/FEATURES.md, DESIGN.md, WIDGETS.md, SCREENS.md, ARCHITECTURE.md, IMPLEMENTATION.md, RELEASE.md, status.json and CHANGELOG.md. Earlier project context remains in ../HomeBoard/docs. This is a new local prototype, not a complete port: calendar account sync, Groq/voice, live weather, recurring events, automatic handwriting, custom named lists, PIN access and production authenticated phone transport remain planned. Their dock actions report missing integrations truthfully. Original settings/keys are neither read nor migrated. Microphone investigation remains paused.

## 0.1.1 approved dashboard
All seven compact day cards with full event lists; Notes below Today; clock/day/date inside Today; week navigation within week header; no global top header; centered content-sized eleven-action dock plus Photo Wall. Default six-panel layout uses the existing placement engine. Legacy custom five-panel layouts stay valid; Settings offers explicit Apply latest layout for only the current orientation. Three generated1672×941 scenic images in sample-photos/ support real photo picker/import/slideshow checks. They are not silently seeded or bundled.

## 0.1.2 spacing and Photo Wall controls
Use the spacing icon beside Groceries or To do to choose Compact (48dp), Comfortable (56dp), or Spacious (64dp). Both lists share the setting; text stays 17sp and long lists scroll inside their cards. Real-board choices save locally; sample-preview choices are temporary. Compact is the default. Week columns stack independently with small consistent gaps and keep all seven dates and every event.

Photo Wall controls start translucent (32%), become opaque on touch and fade again after eight idle seconds. The first touch wakes them; tap an awake control to act. Menus/import/return confirmation keep controls awake. Auto-rotate offers Off, 10 seconds, 30 seconds, one minute, or five minutes; the choice persists. Clock/day/date remain visible. See docs/RELEASE.md for actual build/device evidence and outstanding checks.

## 0.1.3 filled sample preview
Settings > Filled sample week enables a temporary read-only load preview: hourly appointments7AM–8PM and one all-day item on every day of the current week (105 total),24 groceries,24 tasks and10 notes. Includes completed checks and long text to exercise wrapping. Turn it off to return to the light sample; Leave preview returns to real records. No demo records or preview preferences are persisted. Full appointments and lists remain scrollable inside their panels.

## 0.1.4 delivery preparation
Filled sample event titles no longer repeat their day. See docs/DELIVERY.md for the prepared GitHub Actions unsigned-candidate build, checked Mac/ADB updater, signing continuity and matching-emulator plan. No GitHub remote/release or in-app OTA client is configured; HomeBoard AVD not yet created.

## 0.1.6 write-all Scribble review
Full writing canvas with a content-sized, internally scrolling review drawer; manual grouping correction, editable type/date/time/items, explicit selected saves and persistent added-source tracking. OpenRouter setup is under AI, Settings and the editor gear. Key goes directly into the secured on-device field; never source/build/chat. Only GLM5.3:free, no paid fallbacks. Use OpenRouter can also refresh existing pending drafts. Installed and screenshot-checked on the target in both orientations; 29 tests pass. Live key access is verified; successful extraction is currently blocked by upstream provider throttling (see0.1.7 diagnostics). See docs/INK_REVIEW.md and RELEASE.md.

## 0.1.7 OpenRouter diagnosis
Check connection and limits in AI setup tests the stored key and reads safe daily counters without inference. HTTP429 is classified only from returned evidence; unknown rate limits are not called an exhausted quota. Live investigation/evidence in docs/OPENROUTER_DIAGNOSTICS.md.

## 0.1.8 pinned free model choice
AI setup offers GLM5.3free and pinned Recursive Flint1.1free. A model switch requires explicit Save; stored key/preferences stay intact on upgrade. Flint uses JSON mode with the same local field/source validation and manual review. OpenRouter rejected the Flint Latest alias in the user’s policy; pinned-model policy acceptance/live extraction must be verified. See docs/OPENROUTER_DIAGNOSTICS.md.

## 0.1.10 dummy-only Nemotron comparison
AI setup > Compare Nemotron with dummy data tests SuperVL and Lightning on fixed fictional edge cases. No household content or current date is read/sent, no records saved, no selected-model/key change. NVIDIA IDs remain blocked from household review. Results distinguish transport, strict local validation and semantic checks; see docs/NEMOTRON_DUMMY_TESTS.md.

## 0.1.11 saved comparison and one-shot GLM control
AI setup > Compare models with dummy data adds GLMfree on the same fixed synthetic set, with no retries. NVIDIA results are saved in docs/results/; both reachedHTTP200 but failed local validation on edge cases. User asked not to repeat NVIDIA calls. Dummy tests remain separate from household review and never save records or change selected model/key. See docs/NEMOTRON_DUMMY_TESTS.md.

## 0.1.12 offline Super VL prompt revision and Gemma tests
SuperVL v2 strengthens date, ambiguous-time, duration and grocery-array instructions with hand-authored examples; revised without calling SuperVL. Local fallback now recognizes beer/drinks/chips and common beverages/snacks, still requiring review. Gemma26B-A4Bfree/31Bfree are separate dummy-only choices, authorized for one call each on baselinev1; no other retries. See docs/SUPER_VL_PROMPT_V2.md and saved comparison results.

SuperVLv2 subsequently passed one newly authorized known-dummy batch:HTTP200,9.47s,12rows,10/10 checks. Saved separately under docs/results/super-vl-v2-dummy-2026-12-30.json. Several patterns are in prompt examples; this is not a held-out accuracy guarantee. No household data/save or other-model call.

## 0.1.13 fixed handwriting-image diagnostic
Compare models with dummy data > Handwriting image test sends only a bundled generated fictional image to SuperVL, once per open test/app session. It tests crossed-out times, abbreviations and wrapped groceries; no household ink upload or save action. See docs/SUPER_VL_IMAGE_TEST.md for protocol and measured outcome.

## 0.1.14 ML Kit → Super VL → reviewed actions
Experimental model-comparison/image-test screens, native dummy routes and bundled test image are removed. ML Kit reads ink on-device; preview/approve recognized text for SuperVL, review suggested appointments/tasks/groceries/notes, then Save selected through validated atomic BoardService operations. Existing key and enabled flag preserved, configured model migrated to SuperVL per user request; no network request on upgrade/settings save. NVIDIA free endpoint asks for no personal/confidential data. No cloud images, automatic execution or model retries. Historical diagnostic evidence is retained in docs, outside the APK.

## 0.1.15 GitHub app updates
Settings > App updates checks this public repository’s stable releases, shows notes, and offers checked APK download plus Android’s user-approved installer. Optional daily checks stay quiet while HomeBoard runs, including Photo Wall. Records/ink/key remain local. No token, silent install or calendar integration. See docs/OTA_UPDATES.md for signing, release naming and verified limits.

## 0.1.16 display/USB backups
Settings > Backups exports board data, handwriting, photos and layouts into a user-selected local folder that survives uninstall. First/manual/daily and pre-update/pre-restore snapshots are read-back verified. Restore previews counts and replaces records only after confirmation and a current-board backup. API keys excluded; archives contain private data and stay off GitHub/Mac. See docs/BACKUPS.md for retention, limits and actual device evidence.

## 0.1.17 handwriting review controls
Clear review removes pending drafts and hides added passages after confirmation; original handwriting and saved records remain. A contrasting border marks the exact writable canvas. See docs/INK_REVIEW.md and docs/RELEASE.md.

## 0.1.18 direct smart review
With OpenRouter enabled, Review handwriting, Organize with Super VL and Extract fields send recognized text directly. The repeated send dialog is removed at user request; returned suggestions still require review and Save selected. Original ink stays local. Settings retains the enable switch/provider notice.

0.1.21: scroll the expanded pad using its right-hand scrollbar, or Move to drag; Write resumes pen. More space extends the page. Timed AI appointments default to60minutes and the next occurrence when the day is unwritten; model values are validated, not repaired. Review supports Select/Deselect all, individual delete and Clear.

0.1.22 historical regression (rejected): the assistant incorrectly introduced automatic record saving. Removed in0.1.23; Read/Organize prepares drafts, and only explicit Save all/selected creates records. This is not an authorized default.

0.1.23 corrects the mistaken automatic-save behavior: Read/Organize only prepares drafts; Save all/selected is always required to create records. Existing saved items are left untouched.
