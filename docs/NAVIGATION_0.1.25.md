# HomeBoard0.1.25/code29 — Navigation, Calendar and Media

User requests: remove AI from menu and put it in Settings; remove Weather; address Calendar/Planner duplication. User explicitly selected Calendar=month and Planner=week. Restored original approved MEDIA-03 behavior (YouTube/YouTube TV in Firefox) after the reported placeholder.

Affected UI-02/07, AI-01, CAL-01/CAL-11, MEDIA-03. The shared dock has9 actions in existing relative order: Home, Calendar, Planner, Tasks, Board, Photos, Media, Settings, Edit. Photo Wall is unchanged. No dashboard layout, records, key, appearance, default launcher or system setting migration.

- Settings > Handwriting AI opens the existing secured setup; no inference/save is triggered by opening it. Ink settings gear remains available in its existing context. Weather is no longer a menu action; the original Kotlin app/weather service remains untouched.
- Calendar month grid has month/year, month arrows/This month, circular selected/today dates, appointment counts and full selected-day agenda. Landscape shows month/agenda side-by-side; portrait stacks them. Date selection/month browsing never writes records. Month ends/leap days are clamped and the supported2000–2100 boundaries are respected by controls. Planner keeps complete week/event cards.
- Media chooser opens only fixed youtube/youtube_tv IDs. Native code maps to https://www.youtube.com/ or https://tv.youtube.com/ in org.mozilla.firefox. Cancel does nothing. Missing/restricted Firefox shows an error. No arbitrary links/intents, native YouTube TV fallback, WebView, third-party APK, login/session modifications or embedded playback. Successful Android intent launch is not proof of account/DRM/playback.

85 Flutter checks pass (7 new navigation/media/month checks),4 native policy checks pass, analysis clean. Standard offline Gradle debug/release succeeded33s/118tasks; ARM32-only APK. Logs artifacts/navigation-media-{tests,policy,analysis}.txt and artifacts/navigation-0.1.25/gradle.txt. Checked matching-signature upgrade29over28 is installed; device evidence and unfinished checks follow. No model calls or household writes for testing.

## Device evidence and stopping point

- Checked matching-signature ARM32 upgrade code29over28 succeeded (`artifacts/navigation-0.1.25/update-install.txt`); no uninstall/data clear. Real appointments, lists, ink, photos and AI key/config kept.
- Native landscape Home shows the shorter dock without AI/Weather; Calendar renders the actual month and adjacent complete day agenda (`device-home-landscape.png`, `device-calendar-month-landscape.png`). Settings > Handwriting AI opened the existing secured setup; no key save or model request. Closing it restored normal screenshot rendering.
- Native Media chooser rendered both large service buttons (`device-media-shortcuts.png`). Choosing YouTube launched installed Firefox; its tab URL was the fixed https://www.youtube.com/. Initial capture caught Firefox startup/Android role UI, later hierarchy showed Firefox browser controls and the YouTube tab (`device-firefox-current.png`). No browser default, account/login or session settings changed by the agent; no playback tested.
- **Device checks stopped at the user's request to wrap up and power off.** YouTube TV launch and portrait month/Planner captures were not completed. The first attempted native Planner screenshot captured Home, so it is not accepted as Planner verification; capture the Planner page afresh next session. Host tests verify separate month/week widgets in both orientations. Do not claim the entire native pass completed.
- Executed `adb -s 192.168.4.83:5555 shell reboot -p`; command returned Done. Do not resume device tests until the user powers it back on. Last address may change on boot; original launcher/OS/rotation remain as before this update.

APK: `artifacts/HomeBoard-Next-0.1.25-armv7.apk`, 23313681bytes, only armeabi-v7a, SHA256 `3be10cbab8a42eeabe7becf2a4ab1b80a1663c8742962e991f6a3936c1f7f77b`. Private screenshots/logs remain ignored. User explicitly requested pushing these changes to GitHub after shutdown; no new APK Release upload requested.
