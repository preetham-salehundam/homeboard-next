# Screens

Home: focus agenda, complete seven-day overview, writing/notes and groceries/tasks. Calendar: month grid and complete selected-day agenda (stacked in portrait). Planner: expanded focus/week view. Tasks: tasks/groceries/notes. Board:1200logical-width vector canvas, initially2100logical-height with vertical scrollbar/Move/More space; explicit grouped handwriting/selection review, editable per-passage types/fields and Save selected. Photos/Photo Wall: standalone photo presentation, native import, time/day/date; Back cannot expose board; return requires confirmation. Settings: palettes, read-only fictional sample preview, session undo, device settings and honest future-integration status. Nine shared navigation actions plus Photo Wall; AI setup is inside Settings > Handwriting AI, Weather is absent, and Media opens a YouTube/YouTube TV Firefox chooser.

First launch uses empty real records. Preview is opt-in from Settings and visually labeled. Preview disables mutations and remains session-only. Editors require explicit save; Cancel leaves records untouched. Every submitted field clears focus and hides keyboard. Destructive user actions confirm; last successful change supports session undo. Photo Wall is not PIN security and cannot suppress unrelated Android notifications.

0.1.1: Notes is a dedicated panel below Today. Current time/date is in Today, full seven-day overview has contextual week controls. Home has no global header; dock is centered/content-sized and includes Photo Wall. Sample preview is clearly labeled read-only within Today.

0.1.2 Photo Wall: tap wakes translucent controls;8 seconds idle fades them. Menus/import/return confirmation hold opacity. Auto-rotate menu persists interval or Off. Grocery/task headers offer list density choices; preview density changes do not write records. Week columns stack independently.

0.1.3: Settings > Filled sample week opens read-only busy preview and enables sample mode. The Today banner reads Filled preview · read-only. Disable this option for light preview, or Leave preview for real records. Preview state remains session-only across viewport rotations, never persisted. Long Today/week/list/note regions scroll internally; dashboard positions/dock stay fixed.

0.1.4: sample activities no longer repeat weekday labels beneath day headings. No in-app update page/control added; update tooling runs explicitly on the Mac.

Scribble pad mockups (post0.1.4): A compact side review; B bottom tray; C contextual selection card. No design selected/implemented. Proposed appointment title/start prefilling and missing-date review remain PLANNED; installed editor unchanged.

Proposed batch flow: Write everything → Review handwriting → correct grouped passages/type/fields → Save selected. Full canvas while writing; internal-scroll bottom review drawer afterward. Recognition grouping, smart type suggestions, atomic selected save and duplicate-source tracking remain PLANNED. Original ink stays.

## Implemented0.1.5
Scribble defaults to full canvas; existing pending drafts resume in bottom review. Review handwriting/selection processes new/unread ink; per-row fields, Split/Combine, corrected grocery lines and explicit Save selected. Added rows survive restart. AI action now opens secure OpenRouter settings, also in Settings/editor gear. This supersedes earlier unimplemented batch notes; full command/voice features remain unconnected. See INK_REVIEW.md.

0.1.6: tray height follows content up to its viewport bound. Use OpenRouter refreshes selected or all pending readable drafts after confirmation; original fields survive failure and review Undo can restore replaced suggestions. All selections remain explicit; setup opens a secured window.

0.1.7 secure AI setup adds Check connection and limits. Result distinguishes accepted key/free-request counters from a completed model extraction. Error banners identify known throttling sources and keep unknown429 honest.

0.1.8 AI setup adds Recursive Flint1.1(free) in Free model. Changing the dropdown alone does not save preferences; blank key keeps the stored credential. No automatic fallback or model switch.

0.1.10 Compare Nemotron with dummy data closes secured key setup, opens a separate scrollable test page with fixed inputs, two model run buttons, progress/results and no record save/import actions. Back blocked during a bounded request; no auto retry.

0.1.11 entry renamed Compare models with dummy data; three explicit run buttons including GLM5.3. Page opens with no requests; one click means one attempt. NVIDIA results saved under docs/results/; user requested no further NVIDIA retries.

0.1.12 dummy comparison adds Gemma26B-A4B/31B buttons and explicit prompt-version note/results. No auto request/retry or selected household model change. SuperVLv2 is an offline revision, not a new measured result.

0.1.13 model comparison adds Handwriting image test: generated-fixture preview, explicit one-shot button, progress and scrollable actual response/checks. No automatic call or save/import. Crossout/abbreviation and multi-line groups are synthetic; current board is never read or sent.

0.1.14 supersedes model-test pages: AI settings show only SuperVL free model, key/on-off/remove/save controls; no dummy/image/quota/storage-test buttons. After local ML Kit read, preview recognized passages with provider notice and Cancel/Send text to Super VL. Returned review rows remain unchecked. Existing drafts use Organize with Super VL. Save selected stays the sole record-creation action.

0.1.15 Settings > App updates: repository field/Done IME, optional daily switch, separate Save/Check now, last successful check, errors, newer-version notes, Download/cancel and Android permission/Install. No automatic modal/download/installer; Photo Wall unaffected.

0.1.16 Settings > Backups: local display/USB folder picker, read-back verified first/manual archive, daily switch, latest real backup time/file, error state, Restore backup picker and counts-only destructive confirmation. API keys excluded; no backup appears in GitHub or on Mac. USB write/read-back must finish before disconnecting.

0.1.19 supersedes SuperVL controls: setup shows KimiK3.2Flash/Low/image disclosure/paid price ceilings and preserves stored key. Scribble Organize with Kimi re-reads pending source image batches; Review handwriting sends new/selected cropped strokes. No extra send modal; review rows remain unchecked, JSON stays behind UI, source/batch conflicts are actionable errors, and existing manual/grocery/day/duration editors remain.

0.1.21 AI-01/INK-01/03/UI-02/SYS-04: user-approved60min/next-occurrence defaults generated by Kimi with explicit local clock context; locally reject inconsistent defaults. Preselected review/Save all/subset, Select/Deselect all/direct row delete/Clear. Expanded original-coordinate pad scrolls with reserved-gutter draggable scrollbar, Move/Write and More space.66 host checks pass; current spec/evidence KIMI_IMAGE_REVIEW.md and RELEASE/status.

0.1.22 historical regression — REJECTED assistant assumption, superseded by explicit-save0.1.23: automatic result creation was removed. No prior claimed authorization in this historical entry is valid.

0.1.23 AI-01/INK-03/UI-02/SYS-04 correction: user requires explicit Save all/selected, not auto-save. Read/Organize prepares preselected drafts only. Valid items (including grocery arrays) need no extra review dialog. Existing saved records/ink/receipts unchanged. Current spec KIMI_IMAGE_REVIEW.md.

0.1.24: fixed seven-day date/count buttons stay visible during agenda scrolling. Selecting one updates the full focus agenda; all existing week events remain below. Browsing other days labels the current clock Now and the selected date Agenda. Edit controls sit above content, Settings offers a confirmed current-orientation content-focused preset, Photo Wall has Fit/Fill menu, and newer local builds are identified clearly by update checks. Partial-batch save and long-page selection guidance is inline; explicit save remains.

0.1.25: Calendar and Planner are distinct at the user’s explicit choice: month vs week. Calendar month arrows clamp dates across short/leap months; This month resets today, and date cells select the full adjacent/below agenda. Month summaries are counts; full appointment text/times remain in the agenda. Media selection opens Firefox only after choosing a service; Cancel sends nothing and a launch failure shows an actionable error. No embedded player, automatic sign-in or playback claim.
