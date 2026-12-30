# GitHub app updates — 0.1.15

SYS-05 / DEV-01 / UI-02. Calendar integration explicitly excluded. Default public source: https://github.com/preetham-salehundam/homeboard-next. Settings > App updates: installed version, configurable repository, Check now, opt-in daily checks, release notes, Download update, and explicit Android permission/installation. No GitHub token or mandatory server.

## Check behavior

Update preferences/cache/executor are separate from board records and AI credentials. Settings save makes no network request. Startup/hourly app timers ask native code to check; it makes at most one automatic attempt per24hours when opted in. This runs while the app remains running, including Photo Wall; no OS background job when closed. No automatic overlay/download/installer. No household data, strokes or personal key sent. Manual checks have30second cooldown. Public GitHub latest-release API only; failures remain failures, not false up-to-date messages.

Accept owner/repository or its HTTPS GitHub URL. Private releases/auth tokens unsupported. Published stable releases only, tag vX.Y.Z, numeric semantic version newer than installed. For a newer release require exactly one uploaded HomeBoard-Next-X.Y.Z-armv7.apk asset, positive declared size <=200MiB and GitHub SHA256 digest. Same/older releases never offered. Transient failures may retain the last known candidate for the same source.

## Download/install guards

Download uses native-cached metadata, never caller URLs or paths. Initial URL bound to repository/tag/asset; at most5 redirects on HTTPS github.com, release-assets.githubusercontent.com or objects.githubusercontent.com, no userinfo/nonstandard port/fragment. Size/free-space/3minute deadline bounds; cancel/failure deletes partial files. No raw signed redirect URLs in Dart/logs.

App-private cache APK must match exact size/SHA256, HomeBoard Next package, tag/version name, strictly newer Android versionCode, supported minSdk, installed signing-certificate identity and ARM32 app/Flutter libraries without other ABIs. Revalidate before installer. Certificate inspection is preflight; Android performs final cryptographic APK signature verification and user confirmation. No uninstall/data clear/downgrade/launcher/firmware changes.

Non-exported UpdateFileProvider grants read access only to homeboard-updates cache. REQUEST_INSTALL_PACKAGES declared. Explicit Allow update installation opens the app-specific Android permission screen; user grants it and returns to Install update. Restricted/missing installer/settings returns an error; checked Mac/ADB updater remains available. No install privilege is granted automatically.

## Publishing and CI

Use the existing local signing identity. GitHub Actions tests and builds an UNSIGNED ARM32 candidate using pinned actions/Flutter3.38.7/JDK17, without signing keys. Sign a candidate locally or build locally, verify with scripts/update_app.py, test on hardware, then upload the matching signed APK to stable release vX.Y.Z. Unsigned CI artifacts are not OTA packages. Current prototype development identity must remain compatible; production signing is separate.

CI uses JAVA_HOME instead of a committed Mac JDK path,4GiB Gradle heap and2CI workers. Flutter action pin resolved from annotated tag to commit. Doc-only changes skip app rebuild. First public main is an audited snapshot with the personal email requested by the user; earlier work-email history remains local.

## Evidence and limits

43 Flutter checks,4 Python/actual Java-policy guard checks passed; Dart analysis clean. Missing-page/policy regressions reproduced first. Guards cover URL/redirect attacks, invalid versions/digests, wrong package/certificate/minSdk/ABI/downgrade. UI verifies explicit source-save/check/download/permission and truthful errors, with no automatic network/install on opening. Standard offline Gradle debug/release final build56s/118tasks; APK ARM32/provider non-exported/cache scope verified in optimized resources (XML filename is renamed), same-identity code18 update installed.

Native GitHub/release/hosted-CI results are recorded in RELEASE/status after activation. Full native newer-release download→Android installer upgrade requires a later higher signed version and explicit Android install-source approval; host tests do not establish that end-to-end path. No extra AI request; existing records/ink/key/theme/layout/Photo Wall preserved.

APK SHA256: 7192601a6546be509d09eee51c79349e671871cd09def941bc9e173a1df0bbb2.

0.1.15 activation: public main and stable signed release published (https://github.com/preetham-salehundam/homeboard-next/releases/tag/v0.1.15); uploaded digest/size exactly match installed APK. Device anonymous latest-release check now200/up-to-date0.1.15 with actual successful-fetch timestamp; initial404 was truthful. Landscape/portrait inspected, rotation restored, app error capture has no entries. CLI workflow scope explicitly approved; cloud run in progress: https://github.com/preetham-salehundam/homeboard-next/actions/runs/52815508479. Full native newer-version download/install remains pending, not implied by same-version checking.
