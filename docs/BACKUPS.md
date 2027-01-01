# 0.1.24 verification

Photo Fit/Fill is an optional validated snapshot field, default Fit for old records. Native backup creation accepts it. Nonempty portrait/landscape layout backup→default-layout change→explicit restore passed on isolated ARM32 hardware after the typed placement fix. No photo payloads in that restore fixture, no archive copied off display, no household restore. See QA_FIXES_0.1.24.md for scoped evidence and remaining USB/photo/corrupt-store gates.

# Current verification addendum — 2026-12-31

A separate HomeBoard QA package completed native local-folder first/manual backup, synthetic task deletion and explicit restore with pre-restore backup. Task and two strokes restored; no archive bytes copied off the display. Production backup page also shows an existing configured local folder and previous verified archive, superseding the old awaiting-folder state below. This does not verify household restore, photo/custom-layout restore, USB interruption or unreadable-primary-store recovery. See [QA report](QA_2026-12-31.md).

# Display/USB backups — 0.1.16

SYS-06 / SYS-04 / MEDIA-01 / UI-02. User selected DISPLAY/USB FOLDER ONLY, no Mac copies. Settings > Backups chooses a local folder through Android SAF, writes/verifies the first archive, provides Back up now, automatic daily snapshots while running, and explicit restore with a current-board backup first. API keys excluded. Never upload actual archives, records or screenshots to the public repository.

## Storage and contents

Native BoardBackups owns SAF writing/reading on the board I/O executor; folder grant/preferences are separate from BoardData. Only local external-storage/downloads document providers accepted, never a cloud provider. User chooses/grants the folder; no broad Android storage permission. Files remain outside app storage and survive an uninstall. Removable USB must remain mounted until write AND read-back finish.

HomeBoard-kind-timestamp-random.hbbackup is a plaintext ZIP, not password encryption. Contents: schema1 board.json, original photo bytes under indexed photos/N.img, manifest.json with per-entry lengths/SHA256 and archive creation time. Relative photo names replace device-specific paths; no original private paths in the photo table. Includes appointments, groceries/tasks/notes, original strokes, review drafts/receipts, photos, theme/list spacing/slideshow/Photo Wall settings and both orientation layouts. Does not include API keys/Keystore, Android permissions/launcher, GitHub update preferences or folder grants. Re-enter key/reselect folder after reinstalling. No mandatory backend, new network listener or cloud backup.

Each exported archive is read back from the chosen destination and SHA256 compared before success. Missing/unsupported photos, missing folder/USB, full storage or verification failure aborts without changing board data. Partial newly created archives are removed where possible; completed archives survive metadata-save failure. Snapshot source is immutable; shared native lock protects AtomicFile reads against concurrent writes. No credentials read from private preferences.

## Automatic and update protection

Once a folder is selected, daily backups are enabled with an explicit switch to pause them. Startup/hourly app timers ask native code; native24hour last-attempt gate prevents repeated requests, and failures remain on Backups page without Photo Wall overlays. No scheduled OS job when app is closed. Manual Back up now retries immediately.

Keep14 daily,5 before-update and5 before-restore archives tracked by this installation/current destination. Manual backups remain until user deletes them. Changing folders resets only retention tracking; previous folders/files stay untouched. Reinstalling loses tracking/grants but does not remove exported files.

Before launching an update installer for an existing persisted board, make a verified before-update snapshot; failure blocks installation. Empty installations with no persisted board have no records to protect. Existing APK/package/signature/ABI checks and Android approval remain. Installer also refuses to begin while a BoardService save is active.

## Restore

User selects archive via Android document picker. Native parser checks format, bounded archive/manifest/entries, duplicates, expected indexed paths, lengths/hashes and decodable photos. It stages new UUID-named photos only inside this app’s photo directory, never extracts attacker paths. Actual shared Java BackupPolicy rejects traversal, extra/missing entries and duplicate names. Dart validates types/schema/IDs/real dates/times/settings/layouts/stroke coordinates; incomplete pending review entries and missing source references stay pending, not fabricated actions.

A counts-only confirmation explains full replacement. Cancel discards staged files and preserves records. On confirmation, verify the current revision is unchanged, write/read-back a before-restore backup, then BoardService.restoreBackup validates and atomically commits a rebased revision with current Photo Wall privacy preserved. No native direct board replacement, SQL, model IDs or secret restore. Existing session Undo can restore the previous board; old photos are retained. Cleanup never deletes staged photos now referenced by a committed board. Process interruption can leave unreferenced staged photo files; it must not delete referenced data.

Current prototype restore requires a loadable current board or fresh empty installation. Direct repair of an unreadable/corrupt primary store needs a dedicated recovery path; do not claim it is implemented. AtomicFile still protects incomplete normal writes. Backup/restore archive bounds:8MB board JSON,1000 photos/512MiB total,30MiB and40MP per photo,544MiB archive,256KiB manifest,250000 stroke points. Unsupported/oversized data is rejected explicitly, never silently omitted.

## Verification

48 Flutter regressions pass, including export isolation/no credential fields, folder/restore cancel, bad records/layouts/duplicate IDs, stale revision, failed persistence, atomic rebased restore/privacy/undo and existing app behavior.4 Python tests include actual Java backup-entry traversal/duplicate/extra/missing-file guards. Initial missing-restore failures reproduced first. Dart analysis clean; standard ARM32 debug/release builds and native destination/archive checks tracked in RELEASE/status. Native first backup and canceled restore inspection remain pending user folder selection until evidence is recorded. No actual household backup bytes copied to Mac or public GitHub.

## Current native state
Installed0.1.16/code19 by checked same-identity updater; records/key preserved. Backups settings rendered and Choose backup folder opened Android DocumentsUI. As of handoff, folder access is still awaiting user approval; NO archive has been created yet. Next: choose/approve a local display/USB folder; UI automatically writes/read-back verifies its first manual archive. Inspect actual success/error. Then inspect portrait and, optionally, open the new archive in Restore and Cancel the counts-only prompt to test parsing without replacing current records. Never copy archive bytes to Mac/GitHub. Current backup APK has not been published as a release pending native verification.
