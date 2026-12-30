# Current 0.1.15 delivery

Public source: https://github.com/preetham-salehundam/homeboard-next (main). Stable signed release: https://github.com/preetham-salehundam/homeboard-next/releases/tag/v0.1.15. First public snapshot excludes earlier work-email history, preserved only on local master/ci-preparation. Personal Git email configured per user; repo-only credential helper uses the existing personal gh login. Never push --all/--mirror or private-history branches.

In-app Settings > App updates now uses public releases, manual/optional quiet daily checks while running, and explicit checked download/Android install controls. Native latest check verified on hardware, correct404 before publication then200/up-to-date afterward. Signed APK checksum matches GitHub uploaded digest. Android install-source permission/newer-release installer path requires user approval and remains unverified until a higher release. Details: OTA_UPDATES.md and RELEASE.md. Calendar integration excluded.

GitHub Actions workflow now authorized/published; first cloud build running: https://github.com/preetham-salehundam/homeboard-next/actions/runs/52815508479. It produces unsigned candidates only. Existing local development signing identity remains on the Mac; do not publish unsigned CI artifacts as OTA updates or change signer to bypass an upgrade. Local43 Flutter/4 policy checks and native debug/release passed. No source signing secrets or household captures published. Doc-only commits skip APK rebuilds.

--- Historical preparation below (superseded by current state) ---

# Build, release, updates and emulator plan

Current state: local Git repository, no GitHub remote configured. Personal GitHub CLI login is available; no repository created, source pushed, secrets uploaded or releases published. This document distinguishes prepared tooling from an activated service.

## Prepared pipeline (DEV-01, PARTIAL)

`.github/workflows/android-ci.yml` runs on push/PR/manual dispatch using standard Ubuntu24.04: exact-commit pinned actions, Flutter3.38.7, JDK17, locked pub dependencies, Dart analysis, Flutter viewport/functional tests, Python updater validation tests and standard Gradle ARM32 release build. It uploads an **unsigned** candidate for7 days, with read-only repository permissions. No deployment/signing secrets or physical-device access. Workflow YAML parsed locally and its build/test commands exercised locally; it has NOT run on GitHub yet.

CI uses `-PhomeboardUnsignedRelease=true`. Normal local release builds keep the existing development signing identity. This preserves upgrades to the installed prototype. An ephemeral cloud debug key would not match and cannot replace it. Production signing/migration is not set up; do not uninstall/clear the app or switch signing keys to bypass a failed upgrade.

Recommended first deployment path:

1. Select a personal GitHub repository/name/visibility and push reviewed source only (artifacts/photos/keystores/local.properties stay ignored).
2. Let Actions test/build an unsigned candidate. Review run/commit and test report.
3. Download that exact candidate to the Mac and sign it with the existing local prototype key using Android apksigner; keep the private key off GitHub. Alternatively, build the same reviewed commit locally with the existing identity. Verify signatures and version; test on hardware before publishing.
4. Publish the signed tested APK as `HomeBoard-Next-X.Y.Z-armv7.apk` in a GitHub Release tagged `vX.Y.Z`. This is an explicit future external action; none has been published.
5. Mac pulls the exact selected release and runs a validated local ADB upgrade. Never expose ADB to GitHub/the internet. Existing local household data remains in the app.

A later cloud-signed release job can use a dedicated stored signing identity in GitHub Secrets with controlled release access; existing installs must remain compatible. This is PLANNED, not in the prepared workflow. No automatic repository polling or unattended installations are enabled.

## Update command (SYS-05, code implemented)

`python3 scripts/update_app.py --apk artifacts/HomeBoard-Next-0.1.4-armv7.apk --serial 192.168.4.68:5555`

Checks only by default. Add `--install` to explicitly apply it and reopen HomeBoard Next. Validates package, ARM32 libraries, signed APK, installed certificate match and monotonically increasing versionCode using established Android tools. Refuses downgrades, other packages and signature changes; never uninstalls, clears data, changes HOME or modifies system settings. A same-version check performs no installation. Uses the explicitly selected already-connected ADB device; no automatic network connection.

After a signed release exists:

`python3 scripts/update_app.py --repo OWNER/REPO --tag v0.1.4 --serial 192.168.4.68:5555`

Requires local `gh` authentication for a private repo, an exact published tag, and the named signed APK asset; tag and APK version must agree. Add `--install` after review. No GitHub credentials go onto the Android device. GitHub download path is prepared but cannot be exercised until a repository/release exists. Local check/install path is verified separately in RELEASE.md. This updates the application; calendar/phone data sync remains separate and unimplemented.

An eventual in-app Check for updates could fetch release metadata over HTTPS, download a signed APK and open Android's package installer for user confirmation. It needs repository/distribution/auth decisions first. It is PLANNED; no silent updater or GitHub token is embedded in this app.

## GitHub hosted runner allowance (research, verify at activation)

GitHub standard runners in public repositories are free. Current official billing documentation lists GitHub Free private compute allowance of $12/month and500MB artifact storage; at standard Linux $0.006/min that is about2000minutes, shared with other eligible compute. It is an allowance, not an unlimited free private build service. Larger runners are billed; short artifact retention reduces storage. No account plan/spending settings changed.

Sources: [GitHub Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions), [runner choices](https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/choose-the-runner-for-a-job).

## Emulator matching (DEV-02, PLANNED)

`tools/emulator/homeboard-profile.json` records target measurements: Android10/API29,1080×1920 portrait/1920×1080 landscape, effective173dpi,32inch diagonal and approximately2GB RAM. Use effective logical density separately from physical diagonal; it controls Flutter layout/text sizing. Measured device font scale is1.0 and is recorded in the profile. Portrait/landscape widget tests already run at these pixel viewports and173/160 DPR; native physical-device captures remain the ARM32 gate.

A custom AVD can reproduce resolution, density, API and orientations, but cannot clone the Allwinner SoC/GPU/drivers, Fujia firmware, touch digitizer, microphone, power/boot behavior or physical sharpness/performance. Keep a real-device smoke test before each approved release.

This Mac is Apple Silicon; accelerated emulation uses arm64-v8a. Linux x64 GitHub runners use x86_64 images. The delivered APK deliberately contains only armeabi-v7a, so emulator testing needs a **separate debug-only ABI/build package**. Do not broaden the ARM32 release artifact or pretend a different-ABI emulator proves ARM32 ML Kit/native performance.

Only a generic API37 phone AVD/image is currently installed, not this profile; Android command-line tools/API29 image are missing. The HomeBoard AVD has NOT been created/booted. Next setup work: install appropriate SDK tools/API29 image, create a custom32inch profile with matching framebuffer/density/RAM and both rotations, add isolated emulator debug ABI, build/install it, then automate screenshot/scroll/editor/restart/privacy checks. CI can later run an API29 x86_64 emulator job on standard Linux KVM; first establish local emulator/ABI tests. Existing CI currently runs Flutter viewport tests and builds ARM32, not native emulator tests.

Sources: [custom AVD hardware properties](https://developer.android.com/studio/run/managing-avds), [emulator acceleration/host architecture](https://developer.android.com/studio/run/emulator-acceleration), [APK signing and updates](https://developer.android.com/studio/publish/app-signing), [Android package installer](https://developer.android.com/reference/android/content/pm/PackageInstaller).
